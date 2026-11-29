class_name PortraitFace
extends RefCounted
## Nov 29 (Part B.2): the face of a portrait, for every small NPC icon. A portrait is a 2:3 picture of a figure from the waist up; a
## small square icon showed its MIDDLE (the Shuffle House's "who might sit down" row: chests and collars, heads cut off) or its top
## square (hats and tall ears with the face at the bottom edge). `data/npcs/portrait_faces.json` holds one square per picture, round
## the head: measured by `tools/portrait_faces.py`, set by hand where the measurement missed (a "manual" entry). The tool also draws
## the contact sheet of every icon.
## A square is [left, top, side]: left and side as shares of the picture's width, top as a share of its height.

const PATH: String = "res://data/npcs/portrait_faces.json"
## A picture with no entry (new art before the tool ran): the top of the picture, a little narrower than its width.
const DEFAULT_SQUARE: Array[float] = [0.14, 0.0, 0.72]

static var _faces: Dictionary = {}
static var _loaded: bool = false


static func reset() -> void:
	_faces = {}
	_loaded = false


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if parsed is Dictionary and (parsed as Dictionary).get("faces") is Dictionary:
		_faces = (parsed as Dictionary)["faces"] as Dictionary


## Every picture with a square of its own (file names without the extension: "NPC-AGNES", "NPC-FLEX_REVEAL", "CUT-PRIMM").
static func ids() -> Array[String]:
	_load()
	var result: Array[String] = []
	for key: Variant in _faces.keys():
		result.append(str(key))
	result.sort()
	return result


static func has_square(portrait_id: String, expression: String = "") -> bool:
	_load()
	return _faces.has(_key(portrait_id, expression)) or _faces.has(portrait_id)


## The square as [left, top, side] (shares): the expression's own, else the base picture's, else the default.
static func square(portrait_id: String, expression: String = "") -> Array[float]:
	_load()
	var entry: Variant = _faces.get(_key(portrait_id, expression), _faces.get(portrait_id))
	var result: Array[float] = []
	if entry is Dictionary and (entry as Dictionary).get("square") is Array and ((entry as Dictionary)["square"] as Array).size() == 3:
		for value: Variant in (entry as Dictionary)["square"] as Array:
			result.append(float(value))
		return result
	result.assign(DEFAULT_SQUARE)
	return result


## The square in pixels of a picture `size` big, kept inside the picture.
static func region(portrait_id: String, size: Vector2, expression: String = "") -> Rect2:
	var shares: Array[float] = square(portrait_id, expression)
	var side: float = minf(shares[2] * size.x, minf(size.x, size.y))
	var left: float = clampf(shares[0] * size.x, 0.0, size.x - side)
	var top: float = clampf(shares[1] * size.y, 0.0, size.y - side)
	return Rect2(left, top, side, side)


## The face of `texture` (the portrait `portrait_id`) as a square texture; null for no picture.
static func crop(texture: Texture2D, portrait_id: String, expression: String = "") -> Texture2D:
	if texture == null:
		return null
	var face: AtlasTexture = AtlasTexture.new()
	face.atlas = texture
	face.region = region(portrait_id, Vector2(texture.get_width(), texture.get_height()), expression)
	return face


## The face of a portrait by its id: the icon every small NPC picture uses. Null when the portrait is not imported.
static func texture(portrait_id: String, expression: String = "") -> Texture2D:
	if portrait_id.is_empty() or not Portraits.has_portrait(portrait_id):
		return null
	return crop(Portraits.texture_for(portrait_id, expression), portrait_id, expression)


static func _key(portrait_id: String, expression: String) -> String:
	return portrait_id if expression.is_empty() else "%s_%s" % [portrait_id, expression.to_upper()]
