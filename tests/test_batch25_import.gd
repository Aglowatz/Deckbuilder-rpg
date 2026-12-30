extends GutTest
## Dec 27, Part A: Batch 25 is in the game. Eighteen key-art pictures at their slots' sizes, the D.N.A.'s office map lined up with
## the level, five Verdant Dump kit pieces with their old footprints, the Steam hero left out of the game, and the one framing fix
## (STORY-SEVER raised so that the hands and the seed sit above the narration box).

const REQUESTS: String = "res://docs/art_requests/batch25.csv"
const WIDE: Array[String] = ["LOAD-DUMP", "LOAD-GAINLANDS", "TITLE-KEYART", "TITLE-KEYART-NIGHT"]
const STORY: Array[String] = ["STORY-CLENCH-THRONE", "STORY-PRIMM-FALL", "STORY-WONDER", "STORY-EPI-FILE-COMPLETE", "STORY-VACANCY",
	"STORY-EPI-TOGETHER", "STORY-EPI-DECREE", "STORY-WAKE-NIGHT", "STORY-RESCUE", "STORY-MEMORY-4", "STORY-MEMORY-2", "STORY-SEVER"]
## piece -> its width / height before the repaint (the cards stand by height, so this is the footprint)
## piece -> how many pixels of soft edge the old painting had under its lowest solid row
const OLD_GAP: Dictionary = {"DUMP-HERO-JUNK-MOUNTAIN": 21, "DUMP-HERO-THRONE-DUMPSTER": 5, "DUMP-PROP-TYRE": 11, "DUMP-TREE-BIRCH": 66, "DUMP-PROP-SCRAPPILE": 14}
const DUMP: Dictionary = {"DUMP-HERO-JUNK-MOUNTAIN": 0.995, "DUMP-HERO-THRONE-DUMPSTER": 1.195, "DUMP-PROP-TYRE": 1.064, "DUMP-TREE-BIRCH": 0.641,
	"DUMP-PROP-SCRAPPILE": 1.32}


func _image(path: String) -> Image:
	var texture: Texture2D = load(path) as Texture2D
	assert_not_null(texture, "%s loads" % path)
	var image: Image = texture.get_image() if texture != null else null
	if image != null and image.is_compressed():
		image.decompress()
	return image


func test_every_approved_row_is_marked_imported() -> void:
	var file: FileAccess = FileAccess.open(REQUESTS, FileAccess.READ)
	assert_not_null(file)
	var head: PackedStringArray = file.get_csv_line()
	var status: int = head.find("Status")
	assert_gt(status, 0, "the sheet has a Status column")
	var imported: Array[String] = []
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() <= status or row[0].is_empty():
			continue
		if row[0] == "STEAM-ACH-ICONS":
			assert_true(row[status].begins_with("On hold"), "the achievement icons still wait for the owner")
			continue
		assert_true(row[status].begins_with("imported"), "%s is marked imported" % row[0])
		imported.append(row[0])
	assert_eq(imported.size(), 25, "25 approved pictures")
	for id: String in WIDE + STORY + (DUMP.keys() as Array) + ["MAP-WORLD-DNA", "ZONE-TITLE-DUMP", "STORY-CREDITS-PANORAMA", "STEAM-HERO-4K"]:
		assert_has(imported, id)


func test_the_key_art_sits_in_its_slots_at_the_slots_sizes() -> void:
	var manifest: String = FileAccess.get_file_as_string("res://data/source/key_art_import_manifest.csv")
	for id: String in WIDE:
		assert_true(KeyArt.has(id), id)
		var image: Image = _image("res://assets/art/keyart/%s.webp" % id)
		if image != null:
			assert_eq(image.get_size(), Vector2i(1920, 1080), "%s is a full 1920 wide now" % id)
	for id: String in STORY:
		var image: Image = _image("res://assets/art/keyart/%s.webp" % id)
		if image != null:
			assert_eq(image.get_size(), Vector2i(1792, 1008), id)
	# thirteen came with a slightly see-through one-pixel border; the game's copies are fully opaque (batch25_import.py --flatten)
	for id: String in WIDE + STORY + ["STORY-CREDITS-PANORAMA"]:
		var image: Image = _image("res://assets/art/keyart/%s.webp" % id)
		if image != null:
			assert_eq(image.detect_alpha(), Image.ALPHA_NONE, "%s is opaque to its last pixel" % id)
	for id: String in WIDE + STORY + ["ZONE-TITLE-DUMP", "STORY-CREDITS-PANORAMA"]:
		assert_true(manifest.contains("\n%s,%s.png," % [id, id]), "%s is in the import record" % id)


func test_the_credits_panorama_keeps_its_exact_shape_so_the_pan_is_unchanged() -> void:
	var image: Image = _image("res://assets/art/keyart/STORY-CREDITS-PANORAMA.webp")
	if image != null:
		assert_eq(image.get_size(), Vector2i(3072, 1024), "3:1, never cropped or shrunk")
	assert_has(KeyArt.UNCROPPED, "STORY-CREDITS-PANORAMA")


func test_the_dump_banner_keeps_its_clear_background_and_empty_middle() -> void:
	var image: Image = _image("res://assets/art/keyart/ZONE-TITLE-DUMP.webp")
	if image == null:
		return
	assert_eq(image.get_size(), Vector2i(1920, 640))
	assert_lt(image.get_pixel(8, 8).a, 0.05, "the corner is clear")
	assert_lt(image.get_pixel(1912, 632).a, 0.05)
	assert_gt(image.get_pixel(960, 320).a, 0.95, "the ribbon's middle is there for the zone's name")


func test_the_steam_hero_is_store_art_and_is_not_in_the_game() -> void:
	assert_false(KeyArt.has("STEAM-HERO-4K"))
	assert_false(FileAccess.file_exists("res://assets/art/keyart/STEAM-HERO-4K.webp"))
	assert_eq(KeyArt.kind_of("STEAM-HERO-4K"), KeyArt.Kind.STORE)


## The painting was made over the layout overlay: the red runner is on the building's axis from the lobby to the Executive Floor,
## every room's middle is painted floor, and the parchment begins where the level ends.
func test_the_dna_map_is_the_office_and_lines_up_with_the_level() -> void:
	var spec: Dictionary = FullMapScreen.PAINTED_MAPS["necrocrat"] as Dictionary
	var rect: Rect2 = spec["rect"] as Rect2
	assert_eq(rect, Rect2(-2.62, -11.88, 95.24, 94.77), "the same world rectangle as the map it replaced: no marker moved")
	var image: Image = _image(str(spec["path"]))
	if image == null:
		return
	assert_eq(image.get_size(), Vector2i(1536, 1536), "the slot's size")
	var at: Callable = func(x: float, z: float) -> Color:
		return image.get_pixel(int((x - rect.position.x) / rect.size.x * 1536.0), int((z - rect.position.y) / rect.size.y * 1536.0))
	var parchment: Callable = func(c: Color) -> bool:
		return c.r > 0.78 and c.g > 0.62 and c.r - c.b > 0.3
	for z: float in [8.0, 24.0, 30.0, 40.0, 50.0, 56.0]:
		var c: Color = at.call(45.5, z) as Color
		assert_true(c.r > 0.35 and c.r > c.g * 1.8 and c.r > c.b * 1.8, "the red runner at z %.0f (%s)" % [z, str(c)])
	for point: Vector2 in [Vector2(8, 64), Vector2(80, 66), Vector2(70, 64), Vector2(20, 72)]:
		assert_true(parchment.call(at.call(point.x, point.y)), "bare parchment outside the building at %s" % str(point))
	var layout: DnaLayout = DnaLayout.new()
	layout.build()
	assert_eq(layout.rooms.size(), 9)
	for room: DnaLayout.Room in layout.rooms:
		var a: Vector3 = DnaLayout.cell_center(room.rect.position.x, room.rect.position.y)
		var b: Vector3 = DnaLayout.cell_center(room.rect.end.x - 1, room.rect.end.y - 1)
		var inside: int = 0
		for i: int in range(1, 6):
			for j: int in range(1, 6):
				if not parchment.call(at.call(lerpf(a.x, b.x, float(i) / 6.0), lerpf(a.z, b.z, float(j) / 6.0))):
					inside += 1
		assert_gt(inside, 14, "%s is painted where the room is (%d of 25 points on painted floor; pale tiles can read as parchment)" % [room.title, inside])


func test_the_dump_pieces_keep_their_footprints() -> void:
	for id: String in DUMP.keys():
		assert_true(EnvKit.has(id) and EnvKit.has_art(id), id)
		assert_almost_eq(EnvKit.aspect(id), float(DUMP[id]), float(DUMP[id]) * 0.012, "%s: as wide as it was, within about 1 per cent" % id)
		var pivot: Array = EnvKit.entry(id).get("pivot", []) as Array
		assert_eq(float(pivot[1]), 1.0, "%s stands on its lower edge" % id)
		var image: Image = _image("res://assets/art/zone_kits/heap/%s.webp" % id)
		if image == null:
			continue
		# the lowest row with paint across a twentieth of the width: how far the piece hangs over the ground
		var gap: int = -1
		for y: int in range(image.get_height() - 1, image.get_height() - 120, -1):
			var filled: int = 0
			for x: int in range(0, image.get_width(), 2):
				if image.get_pixel(x, y).a > 0.5:
					filled += 1
			if float(filled) * 2.0 >= float(image.get_width()) * 0.05:
				gap = image.get_height() - 1 - y
				break
		assert_between(gap, 0, int(OLD_GAP[id]) + 2, "%s: no further off the ground than the piece it replaces (%d px, was %d)" % [id, gap, int(OLD_GAP[id])])


func test_the_seed_picture_is_raised_above_the_narration_box_and_no_other_is() -> void:
	assert_almost_eq(StoryStills.lift("STORY-SEVER"), 0.16, 0.001)
	# Dec 30 (Part H1): the ending's File Complete picture is raised too (the stamp and "HEIR: ALIVE" above the box)
	assert_almost_eq(StoryStills.lift("STORY-EPI-FILE-COMPLETE"), 0.2, 0.001)
	for id: String in StoryStills.BACKDROP_IDS:
		if id != "STORY-SEVER" and id != "STORY-EPI-FILE-COMPLETE":
			assert_eq(StoryStills.lift(id), 0.0, id)
	var raised: StillBackdrop = StillBackdrop.make("STORY-SEVER")
	add_child_autofree(raised)
	var picture: TextureRect = raised.get_node("StillArt") as TextureRect
	assert_almost_eq(picture.anchor_top, -0.16, 0.001)
	assert_almost_eq(picture.anchor_bottom, 0.84, 0.001, "the same height: nothing is squeezed")
	assert_true((raised.get_node("LiftFade") as Control).visible, "its lower edge fades into the dark under the box")
	var plain: StillBackdrop = StillBackdrop.make("STORY-VACANCY")
	add_child_autofree(plain)
	assert_eq((plain.get_node("StillArt") as TextureRect).anchor_top, 0.0)
	assert_eq((plain.get_node("StillArt") as TextureRect).anchor_bottom, 1.0)
	assert_false((plain.get_node("LiftFade") as Control).visible)
	plain.show_still("STORY-SEVER")
	assert_almost_eq((plain.get_node("StillArt") as TextureRect).anchor_top, -0.16, 0.001, "a swapped-in picture is framed too")


func test_the_opening_stills_three_captions_match_the_picture_with_the_rescuer() -> void:
	assert_eq(StoryStills.opening_wake(), "STORY-WAKE-NIGHT")
	var lines: Array[String] = StoryStills.captions("STORY-WAKE-NIGHT")
	assert_eq(lines.size(), 3)
	assert_string_contains(lines[0], "leaves in your hair")
	assert_string_contains(lines[1], "four colours")
	assert_string_contains(lines[2], "in a hood is kneeling beside you")


func test_the_replaced_stills_are_still_wired_to_their_scenes() -> void:
	assert_eq(StoryStills.cutscene_backdrop("flex", 1), "STORY-CLENCH-THRONE")
	assert_eq(StoryStills.cutscene_backdrop("primm_end"), "STORY-PRIMM-FALL")
	assert_eq(StoryStills.cutscene_backdrop("rescue"), "STORY-RESCUE")
	assert_eq(StoryStills.cutscene_backdrop("wonder"), "STORY-WONDER")
	assert_eq(StoryStills.cutscene_backdrop("vacancy"), "STORY-VACANCY")
	assert_eq(StoryStills.cutscene_backdrop("sever"), "STORY-SEVER")
	assert_eq(StoryStills.ending_backdrop("unite"), "STORY-EPI-TOGETHER")
	assert_eq(StoryStills.ending_backdrop("dove"), "STORY-EPI-DECREE")
	assert_eq(StoryStills.ending_backdrop("stamp"), "STORY-EPI-FILE-COMPLETE")
	assert_eq(Areas.TABLE[Areas.DUMP]["loading"], "LOAD-DUMP")
	assert_eq(Areas.TABLE[Areas.DUMP]["banner"], "ZONE-TITLE-DUMP")
