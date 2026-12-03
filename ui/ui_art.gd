class_name UiArt
extends RefCounted
## The UI art kit (docs/art/art_pipeline.md, "import UI art"): `assets/art/ui/<UI ID>.webp`, e.g. UI-FRAME-B.webp. Every screen asks for an image by ID and
## keeps its code-drawn look when the image is missing (`texture` returns null), so any asset can arrive late.
## The importer copies from the read-only Drive folder in `art_config.cfg` (`ui_dir`), keeps transparency (or removes a plain flat background), trims the
## empty margin around sprites (never around frames, card backs, packs and backgrounds, whose full canvas is the layout), scales big images down and
## writes WebP with alpha. Nothing in the Drive folder is moved, renamed or deleted.

const OUT_DIR: String = "res://assets/art/ui"
const MANIFEST_PATH: String = "res://data/source/ui_import_manifest.csv"
const CONFIG_PATH: String = "res://data/source/art_config.cfg"
const KIT_PATHS: Array[String] = ["res://data/source/ui_art_kit.csv", "res://data/source/ui_art_kit.csv.csv"]
const STATUS_MARKER: String = "## UI art kit"
const QUALITY: float = 0.94
## Longest side of a stored sprite, frame, back or pack; backgrounds keep their 1536x1024.
const MAX_SIDE: int = 1024
const MAX_SIDE_BACKGROUND: int = 1536
const MAX_SIDE_CURSOR: int = 128
const INPUT_EXTENSIONS: Array[String] = ["png", "webp", "jpg", "jpeg"]
## Alpha at or below which a pixel counts as empty when trimming the margin around a sprite.
const TRIM_ALPHA: float = 0.06
const TRIM_PAD: int = 2
## Panels whose plain parchment centre is also saved darkened (<ID>-DARK.webp): the game text is light, so its big panels keep the brass and wood of the art but get a dark centre.
const DARK_IDS: Array[String] = ["UI-PANEL-MAIN", "UI-PANEL-POPUP"]

const UI_CONFIG_PATH: String = "res://data/ui_config.cfg"

static var _textures: Dictionary = {}
static var _frame_overlays: int = -1


## Whether cards draw the UI art kit frame overlays (`use_card_frame_overlays` in data/ui_config.cfg; false = the original full-art look).
static func use_card_frame_overlays() -> bool:
	if _frame_overlays < 0:
		var config: ConfigFile = ConfigFile.new()
		var enabled: bool = false
		if config.load(UI_CONFIG_PATH) == OK:
			enabled = bool(config.get_value("cards", "use_card_frame_overlays", false))
		_frame_overlays = 1 if enabled else 0
	return _frame_overlays == 1


## Overrides the config for this run (tests, comparison screenshots); null returns to the config file.
static func set_card_frame_overlays(enabled: Variant) -> void:
	_frame_overlays = -1 if enabled == null else (1 if bool(enabled) else 0)


class Result extends RefCounted:
	var added: Array[String] = []
	var replaced: Array[String] = []
	var unchanged: int = 0
	var background_removed: Array[String] = []
	var unknown: Array[String] = []
	var errors: Array[String] = []
	var have: Array[String] = []
	var missing: Array[String] = []


# ---- Loading --------------------------------------------------------------------------------


static func path_for(id: String) -> String:
	return OUT_DIR.path_join("%s.webp" % id)


## True when the image of `id` is in the game.
## Remembered per ID (a file check each time was a measurable part of building every card view).
static var _has_cache: Dictionary = {}


static func has(id: String) -> bool:
	var known: Variant = _has_cache.get(id)
	if known == null:
		known = ResourceLoader.exists(path_for(id))
		_has_cache[id] = known
	return bool(known)


## The texture of a UI ID; null when there is no image (the caller keeps its fallback look).
## Size pass Nov 3 (Part 5): the pictures live in the bounded `ArtCache` (group "ui"); `_textures` is kept as the legacy name for tests.
const CACHE_GROUP: StringName = &"ui"


static func texture(id: String) -> Texture2D:
	return ArtCache.fetch(CACHE_GROUP, id, func() -> Texture2D: return load(path_for(id)) as Texture2D if has(id) else null)


## Whether the picture is already held (the warmup skips what is there).
static func is_cached(id: String) -> bool:
	return ArtCache.known(CACHE_GROUP, id)


## A picture loaded elsewhere (the warmup's loader thread) handed to the cache.
static func store(id: String, loaded: Texture2D) -> void:
	if not ArtCache.known(CACHE_GROUP, id):
		ArtCache.put(CACHE_GROUP, id, loaded)


static func reset() -> void:
	_textures = {}
	ArtCache.forget_group(CACHE_GROUP)


## `id` as a texture drawn at `factor` times its stored size (cached): 9-slice art is shrunk this way so its corners are as big as the game wants them, never stretched.
static func scaled_texture(id: String, factor: float, grey: float = 0.0) -> Texture2D:
	var key: String = "%s|%.3f|%.2f" % [id, factor, grey]
	return ArtCache.fetch(CACHE_GROUP, key, func() -> Texture2D: return _make_scaled(id, factor, grey))


static func _make_scaled(id: String, factor: float, grey: float) -> Texture2D:
	var source: Texture2D = texture(id)
	if source == null:
		return null
	var image: Image = source.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	if not is_equal_approx(factor, 1.0):
		image.fix_alpha_edges()
		image.resize(maxi(2, int(round(image.get_width() * factor))), maxi(2, int(round(image.get_height() * factor))), Image.INTERPOLATE_LANCZOS)
	if grey > 0.0:
		for y: int in range(image.get_height()):
			for x: int in range(image.get_width()):
				var pixel: Color = image.get_pixel(x, y)
				if pixel.a > 0.0:
					var luma: float = pixel.get_luminance()
					image.set_pixel(x, y, Color(lerpf(pixel.r, luma, grey), lerpf(pixel.g, luma, grey), lerpf(pixel.b, luma, grey), pixel.a))
	return ImageTexture.create_from_image(image)


## A 9-slice StyleBoxTexture of `id` drawn at `factor` times its size. `margin` is (left, top, right, bottom) as fractions of the stored image (so the corners and edges
## the art decorates stay out of the stretched middle), `content` the inner padding in pixels, `tint` multiplies the colour (hover, pressed), `grey` desaturates.
## Null when there is no image.
static func nine(id: String, margin: Vector4, factor: float, content: Vector4 = Vector4(-1, -1, -1, -1), tint: Color = Color.WHITE, grey: float = 0.0) -> StyleBoxTexture:
	var image: Texture2D = scaled_texture(id, factor, grey)
	if image == null:
		return null
	var style: StyleBoxTexture = StyleBoxTexture.new()
	style.texture = image
	style.texture_margin_left = round(margin.x * image.get_width())
	style.texture_margin_top = round(margin.y * image.get_height())
	style.texture_margin_right = round(margin.z * image.get_width())
	style.texture_margin_bottom = round(margin.w * image.get_height())
	style.modulate_color = tint
	if content.x >= 0.0:
		style.content_margin_left = content.x
		style.content_margin_top = content.y
		style.content_margin_right = content.z
		style.content_margin_bottom = content.w
	return style


# ---- Import ---------------------------------------------------------------------------------


static func source_dir() -> String:
	var dir: String = OS.get_environment("UI_SOURCE_DIR")
	if dir.is_empty():
		var config: ConfigFile = ConfigFile.new()
		if config.load(CONFIG_PATH) == OK:
			dir = str(config.get_value("art", "ui_dir", ""))
	return dir.replace("\\", "/").rstrip("/")


## {UI ID -> asset name} from the designer's kit CSV (rows whose first column starts with "UI-").
static func known_ids() -> Dictionary:
	var known: Dictionary = {}
	for path: String in KIT_PATHS:
		if not FileAccess.file_exists(path):
			continue
		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		while not file.eof_reached():
			var row: PackedStringArray = file.get_csv_line()
			if row.size() >= 2 and (row[0].begins_with("UI-") or row[0].begins_with("MG-")) and not RETIRED_IDS.has(row[0].strip_edges()):  # Import Nov 8: MG-BG-* minigame backgrounds
				known[row[0].strip_edges()] = row[1].strip_edges()
		break
	return known


## Batch 18 (Nov 20): the stained-glass info-screen set. The quest marks are three cells on one strip and the map frame's middle is
## empty on purpose: both keep their canvas. The page and the map frame are drawn large, so they keep 1536 px.
const KEEP_CANVAS_IDS: Array[String] = ["UI-QUEST-MARKS", "UI-MAP-FRAME", "UI-DRAFT-BG", "UI-DRAFT-BG-CLEAN", "UI-DRAFT-HALL"]  # Batch 20: full-screen backdrops
## Pictures the game no longer shows since the info screens are stained glass (their Drive files stay): never imported again. The
## parchment sheet behind the pause menu, the parchment map sheet and the painted quest book.
const RETIRED_IDS: Array[String] = ["UI-BG-MENU", "UI-BG-WORLDMAP", "UI-BG-QUESTLOG"]
const LARGE_IDS: Array[String] = ["UI-INFO-PAGE", "UI-MAP-FRAME", "UI-GLASS-STRIP", "UI-DRAFT-BG", "UI-DRAFT-BG-CLEAN", "UI-DRAFT-HALL"]


static func _keeps_canvas(id: String) -> bool:
	if KEEP_CANVAS_IDS.has(id) or id.begins_with(MODE_EMBLEM_PREFIX):
		return true
	if id == "UI-PACK-SHELF":
		return false  # Import Nov 8: the shelf board is a strip in a 3:2 canvas - trimmed to the board
	if id == "UI-NODE-BANNER":
		return true  # Batch 15: an opaque painted alcove, kept whole
	return id.begins_with("UI-FRAME-") or id.begins_with("UI-CARDBACK-") or id.begins_with("UI-SLEEVE-") or id.begins_with("UI-PACK-") or id.begins_with("UI-BG-") or id.begins_with("MG-BG-")


## Batch 21 (Nov 25): the four mode emblems of the Shuffle House menu keep their 3:2 canvas (one framing for all four, so the
## tiles line up) and are stored at the size asked for.
const MODE_EMBLEM_PREFIX: String = "UI-DRAFT-MODE-"
const MAX_SIDE_EMBLEM: int = 768


static func _max_side(id: String) -> int:
	if id.begins_with(MODE_EMBLEM_PREFIX):
		return MAX_SIDE_EMBLEM
	if LARGE_IDS.has(id):
		return MAX_SIDE_BACKGROUND
	if id.begins_with("UI-BG-") or id.begins_with("MG-BG-") or id == "UI-PACK-SHELF" or id == "UI-NODE-BANNER":
		return MAX_SIDE_BACKGROUND
	if id.begins_with("UI-CURSOR"):
		return MAX_SIDE_CURSOR
	return MAX_SIDE


static func import_from_source(source: String, out_dir: String, manifest_path: String, known: Dictionary) -> Result:
	var result: Result = Result.new()
	DirAccess.make_dir_recursive_absolute(_real(out_dir))
	var manifest: Dictionary = ArtImporter.read_manifest(_real(manifest_path))
	var rows: Dictionary = {}
	var files: Array[String] = []
	for file_name: String in DirAccess.get_files_at(source):
		files.append(file_name)
	files.sort()
	# A newer revision sits beside the first one as "<ID>-v2" (the Drive keeps both): the highest revision of an ID is the one imported.
	var revision_re: RegEx = RegEx.create_from_string("^(.+)-[vV](\\d+)$")
	var chosen: Dictionary = {}
	var chosen_rev: Dictionary = {}
	for file_name: String in files:
		if not INPUT_EXTENSIONS.has(file_name.get_extension().to_lower()):
			continue
		var base: String = file_name.get_basename()
		var rev: int = 1
		var m: RegExMatch = revision_re.search(base)
		if not known.has(base) and m != null and known.has(m.get_string(1)):
			base = m.get_string(1)
			rev = m.get_string(2).to_int()
		if not known.has(base):
			result.unknown.append(file_name)
			continue
		if rev >= int(chosen_rev.get(base, 0)):
			chosen[base] = file_name
			chosen_rev[base] = rev
	for id: String in chosen:
		var file_name: String = str(chosen[id])
		var full_path: String = source.path_join(file_name)
		var hash: String = FileAccess.get_md5(full_path)
		var target: String = _real(out_dir.path_join("%s.webp" % id))
		var had: bool = FileAccess.file_exists(target)
		rows[id] = PackedStringArray([id, file_name, str(_size(full_path)), hash])
		if had and str(manifest.get(id, "")) == hash and (not DARK_IDS.has(id) or FileAccess.file_exists(_real(out_dir.path_join("%s-DARK.webp" % id)))):
			result.unchanged += 1
			continue
		var image: Image = Image.load_from_file(full_path)
		if image == null or image.is_empty():
			result.errors.append("%s: not a readable image" % file_name)
			rows.erase(id)
			continue
		image.convert(Image.FORMAT_RGBA8)
		if not id.begins_with("UI-BG-") and not id.begins_with("MG-BG-") and not id.begins_with("UI-CARDBACK-") and not id.begins_with("UI-SLEEVE-") and id != "UI-NODE-BANNER" and Portraits.remove_flat_background(image):
			result.background_removed.append(file_name)
		if not _keeps_canvas(id):
			image = trimmed(image)
		image = scaled(image, _max_side(id))
		var error: Error = image.save_webp(target, false, QUALITY) if id.begins_with("UI-CURSOR") else image.save_webp(target, true, QUALITY)
		if error != OK:
			result.errors.append("%s: could not write (error %d)" % [file_name, error])
			rows.erase(id)
			continue
		if DARK_IDS.has(id):
			darken_parchment(image).save_webp(_real(out_dir.path_join("%s-DARK.webp" % id)), true, QUALITY)
		result.added.append(id)
		if had:
			result.replaced.append(id)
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


## `image` cropped to the bounding box of its visible pixels (plus TRIM_PAD) so layout code can rely on the sprite touching its own bounds.
static func trimmed(image: Image) -> Image:
	var width: int = image.get_width()
	var height: int = image.get_height()
	var data: PackedByteArray = image.get_data()
	var threshold: int = int(TRIM_ALPHA * 255.0)
	var left: int = width
	var right: int = -1
	var top: int = height
	var bottom: int = -1
	for y: int in range(height):
		for x: int in range(width):
			if data[(y * width + x) * 4 + 3] > threshold:
				left = mini(left, x)
				right = maxi(right, x)
				top = mini(top, y)
				bottom = maxi(bottom, y)
	if right < 0:
		return image
	left = maxi(0, left - TRIM_PAD)
	top = maxi(0, top - TRIM_PAD)
	right = mini(width - 1, right + TRIM_PAD)
	bottom = mini(height - 1, bottom + TRIM_PAD)
	return image.get_region(Rect2i(left, top, right - left + 1, bottom - top + 1))


## A copy of `image` whose parchment (light, low-saturation, warm) pixels are a dark plum with the paper grain kept; brass, wood and ribbons are untouched.
static func darken_parchment(image: Image) -> Image:
	var result: Image = image.duplicate() as Image
	for y: int in range(result.get_height()):
		for x: int in range(result.get_width()):
			var pixel: Color = result.get_pixel(x, y)
			if pixel.a < 0.05:
				continue
			var weight: float = clampf((pixel.v - 0.46) / 0.1, 0.0, 1.0) * clampf((0.52 - pixel.s) / 0.1, 0.0, 1.0)
			if weight <= 0.0:
				continue
			var dark: Color = Color.from_hsv(0.74, 0.3, 0.17 + (pixel.v - 0.6) * 0.3 if pixel.v > 0.6 else 0.15)
			dark.a = pixel.a
			result.set_pixel(x, y, pixel.lerp(dark, weight))
	return result


static func scaled(image: Image, max_side: int) -> Image:
	var longest: int = maxi(image.get_width(), image.get_height())
	if longest <= max_side:
		return image
	var factor: float = float(max_side) / float(longest)
	var result: Image = image.duplicate() as Image
	result.fix_alpha_edges()
	result.resize(maxi(1, int(round(image.get_width() * factor))), maxi(1, int(round(image.get_height() * factor))), Image.INTERPOLATE_LANCZOS)
	return result


static func _size(path: String) -> int:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	return 0 if file == null else file.get_length()


static func _write_manifest(path: String, rows: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	file.store_csv_line(PackedStringArray(["UI ID", "file", "bytes", "md5"]))
	var keys: Array = rows.keys()
	keys.sort()
	for key: Variant in keys:
		file.store_csv_line(rows[key] as PackedStringArray)
	file.close()


static func _real(path: String) -> String:
	return ProjectSettings.globalize_path(path)


# ---- Status ---------------------------------------------------------------------------------


static func status_markdown(out_dir: String = OUT_DIR) -> String:
	var known: Dictionary = known_ids()
	var ids: Array = known.keys()
	ids.sort()
	var rows: Array[String] = []
	var have: int = 0
	for id: Variant in ids:
		var present: bool = FileAccess.file_exists(_real(out_dir.path_join("%s.webp" % str(id))))
		have += 1 if present else 0
		rows.append("| %s | %s | %s |" % [id, str(known[id]).replace("|", "/"), "yes" if present else "MISSING"])
	var lines: Array[String] = [
		STATUS_MARKER,
		"",
		"Generated by `tools/import_ui_art`. UI art loads from `assets/art/ui/<UI ID>.webp` (`UiArt.texture`); every screen keeps its code-drawn look when an image is missing.",
		"",
		"**%d of %d** kit assets are in the game." % [have, ids.size()],
		"",
		"| UI ID | Asset | Image |",
		"|-------|-------|-------|",
	]
	lines.append_array(rows)
	return "\n".join(lines) + "\n"


static func write_status(status_path: String) -> void:
	var text: String = FileAccess.get_file_as_string(status_path) if FileAccess.file_exists(status_path) else ""
	var file: FileAccess = FileAccess.open(status_path, FileAccess.WRITE)
	file.store_string(Portraits.replace_section(text, STATUS_MARKER, status_markdown()))
	file.close()
