class_name Portraits
extends RefCounted
## NPC dialogue portraits (docs/art/art_pipeline.md, "import portraits"): `assets/art/portraits/<Portrait Image ID>.webp`, e.g. NPC-ELDER.webp, with optional
## expression variants `NPC-ELDER_HAPPY.webp` (a missing expression falls back to the base portrait; a missing base means "no portrait" and the dialogue box
## shows no image). The importer copies from the read-only Drive folder in `art_config.cfg` (`portrait_dir`), keeps the transparent background (or removes a
## plain flat one), scales to HEIGHT px tall and writes lossy WebP with alpha. Nothing in the Drive folder is moved, renamed or deleted.

const OUT_DIR: String = "res://assets/art/portraits"
const MANIFEST_PATH: String = "res://data/source/portrait_import_manifest.csv"
const CONFIG_PATH: String = "res://data/source/art_config.cfg"
const STATUS_MARKER: String = "## Portraits"
const HEIGHT: int = 768
## An entrance cut-out (CUT-*) is shown about 940 px tall on the battle board, so it keeps more height than a dialogue portrait.
const CUTOUT_HEIGHT: int = 1080
const QUALITY: float = 0.92
const INPUT_EXTENSIONS: Array[String] = ["png", "webp", "jpg", "jpeg"]
## A pixel whose largest channel differs from the flat background colour by at most this (0-1) is background.
const FLAT_TOLERANCE: float = 0.07

static var _textures: Dictionary = {}


## What an import run did.
class Result extends RefCounted:
	var added: Array[String] = []
	var replaced: Array[String] = []
	var unchanged: int = 0
	## Files (by name) whose flat background was removed.
	var background_removed: Array[String] = []
	## Image files whose name is not a Portrait Image ID (plus optional _EXPRESSION) of the NPC list.
	var unknown: Array[String] = []
	var errors: Array[String] = []
	## Portrait Image IDs of the list with a base image / without one.
	var have: Array[String] = []
	var missing: Array[String] = []


# ---- Loading --------------------------------------------------------------------------------


## The portrait texture for a Portrait Image ID and an optional expression ("happy"); the base portrait when the expression has no image; null when the
## NPC has no portrait at all.
static func texture_for(portrait_id: String, expression: String = "") -> Texture2D:
	if portrait_id.is_empty():
		return null
	portrait_id = shown_id(portrait_id)
	var key: String = _key(portrait_id, expression)
	# Size pass Nov 3 (Part 5): held by the bounded ArtCache (group "portraits") instead of for the whole session
	return ArtCache.fetch(CACHE_GROUP, key, func() -> Texture2D: return _load_any(portrait_id, expression))


const CACHE_GROUP: StringName = &"portraits"


## Overnight Nov 8-9 (art audit, FIX IN CODE): expression variants that do not match their base portrait are never shown - the dialogue
## keeps the base picture. Fable Nov 9 (Batch 14): every held set was repainted on-species (Brannoch the bear, Sable the fox, Tonic the
## frog, Fenwick the magpie, Pip the mouse) and imported, so the table is empty. Add "<PORTRAIT ID>": true to hold a set again.
const HELD_EXPRESSIONS: Dictionary = {}


## A speaker with no portrait of their own yet borrows another picture in the dialogue box (`has_portrait` stays false for these, so a
## boss intro shows the Bestiary square). Empty since Batch 16 (Nov 16): Sergeant Scuff has NPC-SCUFF.
const STAND_INS: Dictionary = {}


static func _load_any(portrait_id: String, expression: String) -> Texture2D:
	var texture: Texture2D = null
	if HELD_EXPRESSIONS.has(portrait_id):
		expression = ""
	if not expression.is_empty():
		texture = _load(_path(portrait_id, expression))
	if texture == null:
		texture = _load(_path(portrait_id, ""))
	if texture == null and STAND_INS.has(portrait_id):
		texture = _load(str(STAND_INS[portrait_id]))
	if texture == null and PortraitPlaceholders.has(portrait_id):
		texture = PortraitPlaceholders.texture(portrait_id)
	if texture != null and EDGE_FEATHER.has(portrait_id):
		texture = feathered(texture, float(EDGE_FEATHER[portrait_id]))
	return texture


## Batch 15 pass (Part 3.4): portraits whose figure is cut off by the right edge of the picture (a hard vertical line beside the dialogue
## box) fade out over this fraction of their width at that edge instead. The art is untouched; remove an entry once a redo lands.
const EDGE_FEATHER: Dictionary = {"NPC-PLAYER": 0.11}


## `texture` with its right edge faded to transparent over `fraction` of the width (a new ImageTexture; the same texture if it cannot be read).
static func feathered(texture: Texture2D, fraction: float) -> Texture2D:
	var image: Image = texture.get_image()
	if image == null or image.is_empty():
		return texture
	image = image.duplicate() as Image
	if image.is_compressed() and image.decompress() != OK:
		return texture
	image.convert(Image.FORMAT_RGBA8)
	feather_right(image, fraction)
	return ImageTexture.create_from_image(image)


## Fades the right `fraction` of `image` to transparent (a smooth ramp: untouched at its start, fully clear at the edge).
static func feather_right(image: Image, fraction: float) -> void:
	var width: int = image.get_width()
	var band: int = clampi(int(round(float(width) * fraction)), 1, width)
	for x: int in range(width - band, width):
		var t: float = float(width - 1 - x) / float(band)
		var keep: float = t * t * (3.0 - 2.0 * t)
		for y: int in range(image.get_height()):
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a > 0.0:
				pixel.a *= keep
				image.set_pixel(x, y, pixel)


## True when the base portrait of `portrait_id` exists.
static func has_portrait(portrait_id: String) -> bool:
	return not portrait_id.is_empty() and ResourceLoader.exists(_path(portrait_id, ""))


## Dec 17 (Part E): a ghost whose portrait was redrawn as a ghost (Batch 24: NPC-AGNES-GHOST). Until the picture is imported the
## living portrait is shown with a tint in code (`PortraitView.GHOST_IDS`); once it is in, it is shown instead and the tint is off.
const GHOST_ART: Dictionary = {"NPC-AGNES": "NPC-AGNES-GHOST"}


## The portrait actually drawn for `portrait_id`: its ghost redraw when that is imported, else itself. `has`: (id) -> bool, the
## import check (tests pass their own; default `has_portrait`).
static func shown_id(portrait_id: String, has: Callable = Callable()) -> String:
	var redraw: String = str(GHOST_ART.get(portrait_id, ""))
	if redraw.is_empty():
		return portrait_id
	var present: bool = bool(has.call(redraw)) if has.is_valid() else has_portrait(redraw)
	return redraw if present else portrait_id


static func has_ghost_art(portrait_id: String, has: Callable = Callable()) -> bool:
	return shown_id(portrait_id, has) != portrait_id


## True when the exact expression image exists (not the fallback).
static func has_expression(portrait_id: String, expression: String) -> bool:
	return not HELD_EXPRESSIONS.has(portrait_id) and not expression.is_empty() and ResourceLoader.exists(_path(portrait_id, expression))


static func reset() -> void:
	_textures = {}
	ArtCache.forget_group(CACHE_GROUP)


static func _key(portrait_id: String, expression: String) -> String:
	return "%s|%s" % [portrait_id, expression.to_lower()]


static func _path(portrait_id: String, expression: String) -> String:
	var suffix: String = "" if expression.is_empty() else "_" + expression.to_upper()
	return OUT_DIR.path_join("%s%s.webp" % [portrait_id, suffix])


static func _load(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


# ---- Import ---------------------------------------------------------------------------------


## The configured Drive folder (env PORTRAIT_SOURCE_DIR wins), "" when unset.
static func source_dir() -> String:
	var dir: String = OS.get_environment("PORTRAIT_SOURCE_DIR")
	if dir.is_empty():
		var config: ConfigFile = ConfigFile.new()
		if config.load(CONFIG_PATH) == OK:
			dir = str(config.get_value("art", "portrait_dir", ""))
	return dir.replace("\\", "/").rstrip("/")


## Batch 12 (Nov 6): portraits that change for good once a zone is cleared. A line with no [expression] tag shows this expression
## (Grandmaster Flex: the worn-out, tired prisoner in bulky robes until the House of Gains falls, his revealed lion self, NPC-FLEX_REVEAL, after it).
## Dec 17 (Part C, the owner: "when the player first frees Flex he talks to them already shirtless"): `in_run_until` names the run
## in which the change happens on stage. Inside a run of that dungeon (the story's, a replay or a dungeon draft) the zone flag
## does not decide: he is in his robes from the cell to the throne room, in every run, and revealed only once that run's boss
## room is behind him with him at the player's side ("Stand back a little, son..."). Outside such a run the zone flag decides,
## so a save from before the reveal shows the robes and a save from after it (the map, the castle, the postgame) the reveal.
const AFTER_ZONE_EXPRESSIONS: Dictionary = {"NPC-FLEX": {"zone": "beefcake", "expression": "reveal", "in_run_until": "boss_with_flex"}}


## The expression a line without its own tag shows for `portrait_id`: "" (the base picture) unless an AFTER_ZONE_EXPRESSIONS zone is cleared.
static func default_expression(portrait_id: String) -> String:
	var rule: Dictionary = AFTER_ZONE_EXPRESSIONS.get(portrait_id, {}) as Dictionary
	if rule.is_empty():
		return ""
	# The Session autoload is looked up at run time: importer scripts (-s) compile this class without autoloads.
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var session: Node = tree.root.get_node_or_null("Session") if tree != null else null
	if session == null:
		return ""
	var in_run: bool = rule.has("in_run_until") and bool(session.call("in_zone_main_dungeon_run", str(rule["zone"])))
	var shown_in_run: bool = in_run and bool(session.call("run_reveal_shown", str(rule["in_run_until"])))
	return default_expression_for(portrait_id, bool(session.call("is_zone_completed", str(rule["zone"]))), in_run, shown_in_run)


## The rule itself (pure, for tests). `in_run`: the player is inside a run of the dungeon where the change happens on stage;
## `shown_in_run`: that run's reveal is behind them. Outside such a run only the zone flag counts.
static func default_expression_for(portrait_id: String, zone_cleared: bool, in_run: bool = false, shown_in_run: bool = false) -> String:
	var rule: Dictionary = AFTER_ZONE_EXPRESSIONS.get(portrait_id, {}) as Dictionary
	if rule.is_empty():
		return ""
	if in_run and rule.has("in_run_until"):
		return str(rule.get("expression", "")) if shown_in_run else ""
	return str(rule.get("expression", "")) if zone_cleared else ""


## {Portrait Image ID -> NPC name} of the list (several NPCs never share an image).
## Portrait Image IDs the importer knows that are not an NPC of their own (Apparel Part 4: the Rescuer's disguise is a second picture of NPC-ELOWEN).
## Overnight Nov 4-5, Part 7: plus the portraits of docs/art/art_needed_nov4.csv that no NPC list row names yet (so the importer takes them).
const EXTRA_PORTRAITS: Dictionary = {
	"NPC-RESCUER": "The Rescuer (disguised)", "CUT-FLEX": "Entrance cut-out: Grandmaster Flex, freed", "NPC-TOWNSFOLK": "Crosspath villager",
	"NPC-TOWNSFOLK-A": "Townsfolk A", "NPC-TOWNSFOLK-B": "Townsfolk B", "NPC-TOWNSFOLK-C": "Townsfolk C", "NPC-GYM-ATTENDANT": "Gym attendant",
	"NPC-BRISKET": "Brisket", "NPC-SIR-LOIN": "Sir Loin", "NPC-CAPITAL-GUARD": "Capital guard",
	# Dec 17 day (Batch 24): Agnes Overdue redrawn as a ghost (`GHOST_ART`)
	"NPC-AGNES-GHOST": "Agnes Overdue (ghost)",
}


static func known_portraits() -> Dictionary:
	var known: Dictionary = EXTRA_PORTRAITS.duplicate()
	for entry: NpcRegistry.Entry in NpcRegistry.all():
		known[entry.portrait_id] = entry.plate_name()
	# Overnight Oct 28: the boss / lieutenant / gatekeeper entrance cut-outs (CUT-<key>) travel through the same folder and importer.
	for id: String in Bestiary.cutout_ids():
		known[id] = "Entrance cut-out"
	return known


## Splits "NPC-ELDER_HAPPY" into ["NPC-ELDER", "happy"] (the expression is "" for a base portrait).
static func split_name(base_name: String) -> PackedStringArray:
	var at: int = base_name.find("_")
	if at < 0:
		return PackedStringArray([base_name, ""])
	return PackedStringArray([base_name.substr(0, at), base_name.substr(at + 1).to_lower()])


## Copies `<ID>.png` and `<ID>_<EXPRESSION>.png` files from `source` (read-only) to `out_dir` as WebP. A file is re-imported when its MD5 differs from
## the manifest. One image is in memory at a time.
static func import_from_source(source: String, out_dir: String, manifest_path: String, known: Dictionary) -> Result:
	var result: Result = Result.new()
	DirAccess.make_dir_recursive_absolute(_real(out_dir))
	var manifest: Dictionary = ArtImporter.read_manifest(_real(manifest_path))
	var rows: Dictionary = {}
	var files: Array[String] = []
	for file_name: String in DirAccess.get_files_at(source):
		files.append(file_name)
	files.sort()
	for file_name: String in files:
		if not INPUT_EXTENSIONS.has(file_name.get_extension().to_lower()):
			continue
		var parts: PackedStringArray = split_name(file_name.get_basename())
		if not known.has(parts[0]):
			result.unknown.append(file_name)
			continue
		var key: String = file_name.get_basename()
		var full_path: String = source.path_join(file_name)
		var hash: String = FileAccess.get_md5(full_path)
		var target: String = _real(out_dir.path_join("%s%s.webp" % [parts[0], "" if parts[1].is_empty() else "_" + parts[1].to_upper()]))
		var had: bool = FileAccess.file_exists(target)
		rows[key] = PackedStringArray([key, file_name, str(_size(full_path)), hash])
		if had and str(manifest.get(key, "")) == hash:
			result.unchanged += 1
			continue
		var image: Image = Image.load_from_file(full_path)
		if image == null or image.is_empty():
			result.errors.append("%s: not a readable image" % file_name)
			rows.erase(key)
			continue
		image.convert(Image.FORMAT_RGBA8)
		if remove_flat_background(image):
			result.background_removed.append(file_name)
		var error: Error = scaled(image, CUTOUT_HEIGHT if parts[0].begins_with(Bestiary.CUTOUT_PREFIX) else HEIGHT).save_webp(target, true, QUALITY)
		if error != OK:
			result.errors.append("%s: could not write (error %d)" % [file_name, error])
			rows.erase(key)
			continue
		result.added.append(key)
		if had:
			result.replaced.append(key)
	_write_manifest(_real(manifest_path), rows)
	var ids: Array = known.keys()
	ids.sort()
	for id: Variant in ids:
		if FileAccess.file_exists(_real(out_dir.path_join("%s.webp" % str(id)))):
			result.have.append(str(id))
		else:
			result.missing.append(str(id))
	reset()
	return result


## `image` scaled to HEIGHT px tall (never enlarged), colours bled into the transparent pixels first so the resize leaves no dark or light fringe.
static func scaled(image: Image, limit: int = HEIGHT) -> Image:
	var result: Image = image.duplicate() as Image
	if result.get_height() <= limit:
		return result
	result.fix_alpha_edges()
	var width: int = int(round(float(result.get_width()) * float(limit) / float(result.get_height())))
	result.resize(width, limit, Image.INTERPOLATE_LANCZOS)
	return result


## If `image` has a plain flat background (its border is opaque and one solid colour, e.g. light gray) instead of transparency, makes that background
## transparent: an edge-aware flood fill from the border with a soft alpha ramp, and the background colour un-mixed from the edge pixels so there is no halo.
## Returns true when it changed the image. Images that already have a transparent border are left alone.
static func remove_flat_background(image: Image) -> bool:
	var width: int = image.get_width()
	var height: int = image.get_height()
	var border: Array[Vector2i] = []
	for x: int in range(width):
		border.append(Vector2i(x, 0))
		border.append(Vector2i(x, height - 1))
	for y: int in range(1, height - 1):
		border.append(Vector2i(0, y))
		border.append(Vector2i(width - 1, y))
	var transparent: int = 0
	for point: Vector2i in border:
		if image.get_pixelv(point).a < 0.1:
			transparent += 1
	if float(transparent) / float(border.size()) > 0.5:
		return false
	var background: Color = _flat_colour(image, border)
	if background.a < 0.0:
		return false
	var data: PackedByteArray = image.get_data()
	var count: int = width * height
	# 1 = background: a flood fill from the border over pixels that match the flat colour.
	var mask: PackedByteArray = PackedByteArray()
	mask.resize(count)
	var stack: Array[int] = []
	for point: Vector2i in border:
		var index: int = point.y * width + point.x
		if mask[index] == 0 and _distance(data, index, background) <= FLAT_TOLERANCE:
			mask[index] = 1
			stack.append(index)
	while not stack.is_empty():
		var index: int = stack.pop_back()
		for next: int in _neighbours(index, width, height):
			if mask[next] == 0 and _distance(data, next, background) <= FLAT_TOLERANCE:
				mask[next] = 1
				stack.append(next)
	# 2 = edge band: the two rings of subject pixels next to the background (the antialiased edge).
	var frontier: Array[int] = []
	for index: int in range(count):
		if mask[index] != 1:
			continue
		for next: int in _neighbours(index, width, height):
			if mask[next] == 0:
				mask[next] = 2
				frontier.append(next)
	var second: Array[int] = []
	for index: int in frontier:
		for next: int in _neighbours(index, width, height):
			if mask[next] == 0:
				mask[next] = 2
				second.append(next)
	frontier.append_array(second)
	# Edge pixels: alpha from how far the pixel is from the background towards the nearby subject colour, then the background un-mixed.
	var edge: Array[int] = frontier
	var results: Dictionary = {}
	for index: int in edge:
		var x: int = index % width
		var y: int = index / width
		var sum: Vector3 = Vector3.ZERO
		var seen: int = 0
		for dy: int in range(-4, 5):
			for dx: int in range(-4, 5):
				var nx: int = x + dx
				var ny: int = y + dy
				if nx < 0 or ny < 0 or nx >= width or ny >= height:
					continue
				var neighbour: int = ny * width + nx
				if mask[neighbour] == 0:
					var offset: int = neighbour * 4
					sum += Vector3(data[offset], data[offset + 1], data[offset + 2]) / 255.0
					seen += 1
		var offset: int = index * 4
		var pixel: Vector3 = Vector3(data[offset], data[offset + 1], data[offset + 2]) / 255.0
		if seen == 0:
			results[index] = [pixel, 1.0]
			continue
		var subject: Vector3 = sum / float(seen)
		var base: Vector3 = Vector3(background.r, background.g, background.b)
		var span: Vector3 = subject - base
		var length_squared: float = span.length_squared()
		if length_squared < 0.0004:
			results[index] = [pixel, 1.0]
			continue
		var alpha: float = clampf((pixel - base).dot(span) / length_squared, 0.0, 1.0)
		if alpha < 0.02:
			results[index] = [pixel, 0.0]
			continue
		var colour: Vector3 = ((pixel - (1.0 - alpha) * base) / alpha).clamp(Vector3.ZERO, Vector3.ONE)
		results[index] = [colour, alpha]
	for index: int in results.keys():
		var offset: int = index * 4
		var entry: Array = results[index] as Array
		var colour: Vector3 = entry[0] as Vector3
		data[offset] = int(round(colour.x * 255.0))
		data[offset + 1] = int(round(colour.y * 255.0))
		data[offset + 2] = int(round(colour.z * 255.0))
		data[offset + 3] = int(round(float(entry[1]) * 255.0))
	for index: int in range(count):
		if mask[index] == 1:
			data[index * 4 + 3] = 0
	image.set_data(width, height, false, Image.FORMAT_RGBA8, data)
	return true


static func _neighbours(index: int, width: int, height: int) -> Array[int]:
	var result: Array[int] = []
	var x: int = index % width
	var y: int = index / width
	if x > 0:
		result.append(index - 1)
	if x < width - 1:
		result.append(index + 1)
	if y > 0:
		result.append(index - width)
	if y < height - 1:
		result.append(index + width)
	return result


## The flat colour of the border (the median of its opaque pixels) when at least 85% of the border is within tolerance of it; alpha -1 otherwise.
static func _flat_colour(image: Image, border: Array[Vector2i]) -> Color:
	var reds: Array[float] = []
	var greens: Array[float] = []
	var blues: Array[float] = []
	var stride: int = maxi(1, border.size() / 400)
	for index: int in range(0, border.size(), stride):
		var pixel: Color = image.get_pixelv(border[index])
		reds.append(pixel.r)
		greens.append(pixel.g)
		blues.append(pixel.b)
	reds.sort()
	greens.sort()
	blues.sort()
	var middle: int = reds.size() / 2
	var colour: Color = Color(reds[middle], greens[middle], blues[middle], 1.0)
	var close: int = 0
	for index: int in range(0, border.size(), stride):
		var pixel: Color = image.get_pixelv(border[index])
		if pixel.a > 0.9 and _colour_distance(pixel, colour) <= FLAT_TOLERANCE:
			close += 1
	if float(close) / float(reds.size()) < 0.85:
		return Color(0, 0, 0, -1.0)
	return colour


static func _colour_distance(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))


static func _distance(data: PackedByteArray, index: int, background: Color) -> float:
	var offset: int = index * 4
	return maxf(absf(float(data[offset]) / 255.0 - background.r), maxf(absf(float(data[offset + 1]) / 255.0 - background.g), absf(float(data[offset + 2]) / 255.0 - background.b)))


static func _size(path: String) -> int:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	return 0 if file == null else file.get_length()


static func _write_manifest(path: String, rows: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	file.store_csv_line(PackedStringArray(["Portrait Image ID", "file", "bytes", "md5"]))
	var keys: Array = rows.keys()
	keys.sort()
	for key: Variant in keys:
		file.store_csv_line(rows[key] as PackedStringArray)
	file.close()


static func _real(path: String) -> String:
	return ProjectSettings.globalize_path(path)


# ---- Status ---------------------------------------------------------------------------------


## The "Portraits" section of docs/art/art_status.md: every NPC of the list, its Portrait Image ID, whether the base image exists and which expressions do.
static func status_markdown(out_dir: String = OUT_DIR) -> String:
	var rows: Array[String] = []
	var have: int = 0
	var entries: Array[NpcRegistry.Entry] = NpcRegistry.all()
	var variants: Dictionary = {}
	for file_name: String in DirAccess.get_files_at(_real(out_dir)):
		if file_name.get_extension().to_lower() == "webp":
			var parts: PackedStringArray = split_name(file_name.get_basename())
			if not parts[1].is_empty():
				variants[parts[0]] = (variants.get(parts[0], []) as Array) + [parts[1]]
	for entry: NpcRegistry.Entry in entries:
		var present: bool = FileAccess.file_exists(_real(out_dir.path_join("%s.webp" % entry.portrait_id)))
		have += 1 if present else 0
		var extra: Array = variants.get(entry.portrait_id, []) as Array
		extra.sort()
		rows.append("| %s | %s | %s | %s |" % [entry.portrait_id, entry.plate_name().replace("|", "/"), "yes" if present else "MISSING", ", ".join(extra) if not extra.is_empty() else ""])
	var lines: Array[String] = [
		STATUS_MARKER,
		"",
		"Generated by `tools/import_portraits`. Portraits load from `assets/art/portraits/<Portrait Image ID>.webp` (768 px tall, transparent background); an expression variant is `<ID>_<EXPRESSION>.webp`",
		"and falls back to the base portrait. An NPC without a portrait shows the dialogue box with no image.",
		"",
		"**%d of %d** NPCs have a portrait." % [have, entries.size()],
		"",
		"| Portrait Image ID | NPC | Image | Expressions in the game |",
		"|-------------------|-----|-------|-------------------------|",
	]
	lines.append_array(rows)
	return "\n".join(lines) + "\n"


## Replaces the section that starts with `marker` (up to the next "## " heading) in `text`; appends it when absent. Other sections stay as they are.
static func replace_section(text: String, marker: String, section: String) -> String:
	var start: int = -1
	if text.begins_with(marker + "\n"):
		start = 0
	else:
		var found: int = text.find("\n" + marker + "\n")
		if found >= 0:
			start = found + 1
	if start < 0:
		var base: String = text
		if not base.is_empty() and not base.ends_with("\n\n"):
			base += "\n" if base.ends_with("\n") else "\n\n"
		return base + section
	var next: int = text.find("\n## ", start + marker.length())
	var tail: String = "" if next < 0 else text.substr(next + 1)
	return text.substr(0, start) + section + ("\n" + tail if not tail.is_empty() else "")


## Rewrites the Portraits section of `status_path` (keeps every other section).
static func write_status(status_path: String) -> void:
	var text: String = FileAccess.get_file_as_string(status_path) if FileAccess.file_exists(status_path) else ""
	var file: FileAccess = FileAccess.open(status_path, FileAccess.WRITE)
	file.store_string(replace_section(text, STATUS_MARKER, status_markdown()))
	file.close()
