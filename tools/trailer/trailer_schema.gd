class_name TrailerSchema
extends RefCounted
## Dec 17 night (the trailer generator): checks a shot list or an edit file against its JSON schema (`trailer/schema/*.schema.json`) and
## says what is wrong in plain words ("shots[3].cursor: must be one of hidden, smooth (got \"fancy\")"). The part of JSON Schema the two
## files use: type, enum, required, properties, additionalProperties: false, items, minItems, minimum, maximum, minLength, pattern.
## The Node side (`trailer/scripts/validate.mjs`) reads the same schema files, so the two can't drift apart.

const SHOTS_SCHEMA: String = "res://trailer/schema/shots.schema.json"
const EDIT_SCHEMA: String = "res://trailer/schema/edit.schema.json"


## Every problem of `value` against `schema`, one line each; empty when it is valid.
static func check(value: Variant, schema: Dictionary, at: String = "") -> PackedStringArray:
	var errors: PackedStringArray = []
	_check(value, schema, at, errors)
	return errors


## The parsed JSON file, or null with a line in `errors` (missing file, broken JSON).
static func read_json(path: String, errors: PackedStringArray) -> Variant:
	if not FileAccess.file_exists(path):
		errors.append("%s: no such file" % path)
		return null
	var parser: JSON = JSON.new()
	var error: Error = parser.parse(FileAccess.get_file_as_string(path))
	if error != OK:
		errors.append("%s: not valid JSON (line %d: %s)" % [path, parser.get_error_line(), parser.get_error_message()])
		return null
	return parser.data


## A shot list file: the schema, then what a schema can't say (ids used once, every fixture on disk).
static func check_shot_list(path: String, fixtures_dir: String = "res://trailer/fixtures/") -> PackedStringArray:
	var errors: PackedStringArray = []
	var data: Variant = read_json(path, errors)
	var schema: Variant = read_json(SHOTS_SCHEMA, errors)
	if data == null or schema == null:
		return errors
	errors.append_array(check(data, schema as Dictionary))
	if not errors.is_empty() or not (data is Dictionary):
		return errors
	var seen: Dictionary = {}
	var index: int = 0
	for entry: Variant in (data as Dictionary).get("shots", []) as Array:
		var shot: Dictionary = entry as Dictionary
		var id: String = str(shot.get("id", ""))
		if seen.has(id):
			errors.append("shots[%d].id: \"%s\" is used twice (also shots[%d])" % [index, id, int(seen[id])])
		seen[id] = index
		var fixture: String = str(shot.get("fixture", ""))
		if not fixture.is_empty() and not FileAccess.file_exists(fixtures_dir.path_join(fixture + ".json")):
			errors.append("shots[%d].fixture: no fixture \"%s\" in %s (bash trailer/rebuild_fixtures.sh builds them)" % [index, fixture, fixtures_dir])
		index += 1
	return errors


## An edit file: the schema, then that every shot it names is in the shot list and every trim is inside the shot.
static func check_edit(path: String, shots_path: String) -> PackedStringArray:
	var errors: PackedStringArray = []
	var data: Variant = read_json(path, errors)
	var schema: Variant = read_json(EDIT_SCHEMA, errors)
	var list: Variant = read_json(shots_path, errors)
	if data == null or schema == null or list == null:
		return errors
	errors.append_array(check(data, schema as Dictionary))
	if not errors.is_empty():
		return errors
	var durations: Dictionary = {}
	var defaults: Dictionary = (list as Dictionary).get("defaults", {}) as Dictionary
	for entry: Variant in (list as Dictionary).get("shots", []) as Array:
		durations[str((entry as Dictionary).get("id", ""))] = float((entry as Dictionary).get("duration", defaults.get("duration", 0.0)))
	var index: int = 0
	for entry: Variant in (data as Dictionary).get("timeline", []) as Array:
		var clip: Dictionary = entry as Dictionary
		if clip.has("shot"):
			var id: String = str(clip["shot"])
			if not durations.has(id):
				errors.append("timeline[%d].shot: \"%s\" is not in the shot list (%s)" % [index, id, shots_path])
			else:
				var from: float = float(clip.get("in", 0.0))
				var to: float = float(clip.get("out", durations[id]))
				if to <= from:
					errors.append("timeline[%d]: out (%.2f) must be after in (%.2f)" % [index, to, from])
				if to > float(durations[id]) + 0.001:
					errors.append("timeline[%d]: out (%.2f) is past the end of shot \"%s\" (%.2f s long)" % [index, to, id, float(durations[id])])
		index += 1
	return errors


static func _check(value: Variant, schema: Dictionary, at: String, errors: PackedStringArray) -> void:
	var where: String = at if not at.is_empty() else "(the file)"
	if schema.has("type") and not _is_type(value, schema["type"]):
		errors.append("%s: must be %s (got %s)" % [where, _type_words(schema["type"]), _show(value)])
		return
	if schema.has("enum") and not (schema["enum"] as Array).has(value):
		var names: PackedStringArray = []
		for option: Variant in schema["enum"] as Array:
			names.append(str(option))
		errors.append("%s: must be one of %s (got %s)" % [where, ", ".join(names), _show(value)])
	if value is String:
		var text: String = value as String
		if schema.has("minLength") and text.length() < int(schema["minLength"]):
			errors.append("%s: must not be empty" % where if int(schema["minLength"]) == 1 else "%s: must be at least %d characters" % [where, int(schema["minLength"])])
		if schema.has("pattern"):
			var regex: RegEx = RegEx.new()
			if regex.compile(str(schema["pattern"])) == OK and regex.search(text) == null:
				errors.append("%s: \"%s\" does not look right (%s)" % [where, text, str(schema.get("description", "pattern " + str(schema["pattern"])))])
	if value is float or value is int:
		if schema.has("minimum") and float(value) < float(schema["minimum"]):
			errors.append("%s: must be at least %s (got %s)" % [where, str(schema["minimum"]), str(value)])
		if schema.has("maximum") and float(value) > float(schema["maximum"]):
			errors.append("%s: must be at most %s (got %s)" % [where, str(schema["maximum"]), str(value)])
	if value is Array:
		var list: Array = value as Array
		if schema.has("minItems") and list.size() < int(schema["minItems"]):
			errors.append("%s: needs at least %d entries (has %d)" % [where, int(schema["minItems"]), list.size()])
		if schema.has("maxItems") and list.size() > int(schema["maxItems"]):
			errors.append("%s: takes at most %d entries (has %d)" % [where, int(schema["maxItems"]), list.size()])
		if schema.has("items"):
			for index: int in range(list.size()):
				_check(list[index], schema["items"] as Dictionary, "%s[%d]" % [at, index], errors)
	if value is Dictionary:
		var object: Dictionary = value as Dictionary
		var properties: Dictionary = schema.get("properties", {}) as Dictionary
		for key: Variant in schema.get("required", []) as Array:
			if not object.has(key):
				errors.append("%s: \"%s\" is missing" % [where, str(key)])
		for key: Variant in object.keys():
			var child: String = str(key) if at.is_empty() else "%s.%s" % [at, str(key)]
			if properties.has(key):
				_check(object[key], properties[key] as Dictionary, child, errors)
			elif schema.get("additionalProperties", true) is bool and not bool(schema.get("additionalProperties", true)):
				var known: PackedStringArray = []
				for name: Variant in properties.keys():
					known.append(str(name))
				errors.append("%s: unknown field (the fields here are: %s)" % [child, ", ".join(known)])
			elif schema.get("additionalProperties", true) is Dictionary:
				_check(object[key], schema["additionalProperties"] as Dictionary, child, errors)


static func _is_type(value: Variant, wanted: Variant) -> bool:
	if wanted is Array:
		for one: Variant in wanted as Array:
			if _is_type(value, one):
				return true
		return false
	match str(wanted):
		"string":
			return value is String
		"number":
			return value is float or value is int
		"integer":
			return (value is int) or (value is float and float(value) == floorf(float(value)))
		"boolean":
			return value is bool
		"array":
			return value is Array
		"object":
			return value is Dictionary
		"null":
			return value == null
	return true


static func _type_words(wanted: Variant) -> String:
	var names: Dictionary = {"string": "text", "number": "a number", "integer": "a whole number", "boolean": "true or false", "array": "a list", "object": "an object { }", "null": "null"}
	if wanted is Array:
		var parts: PackedStringArray = []
		for one: Variant in wanted as Array:
			parts.append(str(names.get(str(one), str(one))))
		return " or ".join(parts)
	return str(names.get(str(wanted), str(wanted)))


static func _show(value: Variant) -> String:
	if value is String:
		return "\"%s\"" % (value as String)
	if value is Dictionary:
		return "an object"
	if value is Array:
		return "a list"
	return str(value)
