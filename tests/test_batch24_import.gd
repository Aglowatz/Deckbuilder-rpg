extends GutTest
## Dec 17 day, Part A: Batch 24 is in the game. Agnes Overdue's ghost portrait and sprite set, the graveside and the redone throne
## room, the locked parcel on the fifth tile of Foil Fenwick's stall, Old Meatloaf's two paintings, the Gainlands' loading screen
## and the wheels' runner.

const REQUESTS: String = "res://docs/art_requests/batch24.csv"
const IDS: Array[String] = ["NPC-AGNES-GHOST", "AGNES-SPRITE-GHOST", "STORY-GRAVESIDE", "STORY-CLENCH-THRONE", "UI-PACK-LOCKED-P",
	"BUFF-NPC-OLD-MEATLOAF-BROKEN", "BUFF-NPC-OLD-MEATLOAF-MENDED", "CAP-WHEEL-RUNNER", "LOAD-GAINLANDS"]


func _image(path: String) -> Image:
	var texture: Texture2D = load(path) as Texture2D
	assert_not_null(texture, "%s loads" % path)
	return texture.get_image() if texture != null else null


func _clear_share(image: Image) -> float:
	if image.is_compressed():
		image.decompress()
	var clear: int = 0
	var seen: int = 0
	for y: int in range(0, image.get_height(), 4):
		for x: int in range(0, image.get_width(), 4):
			seen += 1
			if image.get_pixel(x, y).a < 0.05:
				clear += 1
	return float(clear) / float(maxi(seen, 1))


func test_every_row_of_the_request_sheet_is_marked_imported() -> void:
	var file: FileAccess = FileAccess.open(REQUESTS, FileAccess.READ)
	assert_not_null(file)
	var head: PackedStringArray = file.get_csv_line()
	var status: int = head.find("Status")
	assert_gt(status, 0, "the sheet has a Status column")
	var seen: Array[String] = []
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() <= status or row[0].is_empty():
			continue
		seen.append(row[0])
		assert_true(row[status].begins_with("imported"), "%s is marked imported" % row[0])
	for id: String in IDS:
		assert_has(seen, id)
	assert_eq(seen.size(), IDS.size(), "nine pictures, nine rows")


func test_agnes_speaks_as_her_painted_ghost_with_no_tint() -> void:
	assert_true(Portraits.has_portrait("NPC-AGNES-GHOST"))
	assert_eq(Portraits.shown_id("NPC-AGNES"), "NPC-AGNES-GHOST")
	assert_false(PortraitView.is_ghost("NPC-AGNES"), "the see-through tint in code is off")
	assert_true(Portraits.known_portraits().has("NPC-AGNES-GHOST"), "the portrait importer knows the id (a re-import keeps it)")
	var image: Image = _image("res://assets/art/portraits/NPC-AGNES-GHOST.webp")
	if image != null:
		assert_eq(image.get_height(), 768, "the height of every portrait")
		assert_gt(_clear_share(image), 0.2, "the background is clear")


func test_agnes_walks_the_world_as_her_painted_ghost() -> void:
	assert_true(SpriteLibrary.has_character("AGNES_GHOST"))
	assert_eq(NpcSprites.character_for("NPC-AGNES"), "AGNES_GHOST")
	var info: Dictionary = SpriteLibrary.info("AGNES_GHOST")
	for frame: String in ["FRONT_IDLE", "FRONT_TALK", "SIDE_IDLE", "BACK_IDLE", "FRONTSIDE_IDLE"]:
		assert_has(info["frames"] as Array, frame, "the frames of her living set, and the three-quarter view")
		assert_not_null(SpriteLibrary.frame("AGNES_GHOST", frame), frame)
	assert_almost_eq(float(info["rel_height"]), float(SpriteLibrary.info("AGNES")["rel_height"]), 0.001, "as tall as she was alive")
	var style: Dictionary = NpcSprites.ghost_style("AGNES_GHOST")
	assert_eq(float(style["alpha"]), 1.0, "the painting is the ghost: no 72 % in code")
	assert_gt(float(style["bob"]), 0.0, "she keeps her slow bob")
	assert_gt(float(style["hover"]), 0.0, "and floats")


func test_the_graveside_is_the_funerals_picture_and_the_old_still_stays() -> void:
	assert_true(KeyArt.has("STORY-GRAVESIDE"))
	var backdrop: StillBackdrop = StillBackdrop.make(StoryStills.scene_backdrop("royal_funeral"), false)
	assert_not_null(backdrop)
	if backdrop != null:
		assert_eq(backdrop.still_id, "STORY-GRAVESIDE")
		backdrop.free()
	assert_true(KeyArt.has("STORY-FUNERAL"), "kept in the repo: the scene falls back to it if the graveside file is ever missing")
	var image: Image = _image("res://assets/art/keyart/STORY-GRAVESIDE.webp")
	if image != null:
		assert_almost_eq(float(image.get_width()) / float(image.get_height()), 16.0 / 9.0, 0.01)


func test_the_throne_room_and_the_loading_screen_are_the_new_files() -> void:
	var manifest: String = FileAccess.get_file_as_string("res://data/source/key_art_import_manifest.csv")
	assert_true(manifest.contains("STORY-CLENCH-THRONE,STORY-CLENCH-THRONE.png,5019177,"), "the Batch 25 redo, by its size on the Drive")
	assert_true(manifest.contains("LOAD-GAINLANDS,LOAD-GAINLANDS.png,6139532,"))
	assert_eq(StoryStills.cutscene_backdrop("flex", 1), "STORY-CLENCH-THRONE")
	assert_eq(StoryStills.cutscene_backdrop("flex", 2), "STORY-CLENCH-THRONE")
	assert_eq(Areas.loading_id(Areas.GAINLANDS), "LOAD-GAINLANDS")
	for path: String in ["res://assets/art/keyart/STORY-CLENCH-THRONE.webp", "res://assets/art/keyart/LOAD-GAINLANDS.webp"]:
		var image: Image = _image(path)
		if image != null:
			assert_almost_eq(float(image.get_width()) / float(image.get_height()), 16.0 / 9.0, 0.01, path)
			assert_lt(_clear_share(image), 0.001, "%s is opaque" % path)


func test_fenwicks_fifth_tile_wears_the_four_colour_parcel() -> void:
	assert_true(UiArt.has("UI-PACK-LOCKED-P"))
	var fifth: PackData = null
	var locked: Array[String] = []
	for pack: PackData in PackShop.listing(PackData.VENDOR_PACK):
		if pack.id == PackArt.LOCKED_FOUR_ZONES_PACK:
			fifth = pack
		if not PackArt.locked_id(pack).is_empty():
			locked.append(pack.id)
	assert_not_null(fifth, "the pack stocked once all four zones are free is on Fenwick's list")
	if fifth == null:
		return
	assert_eq(PackArt.locked_id(fifth), "UI-PACK-LOCKED-P")
	var picture: TextureRect = PackArt.locked_picture(fifth, PackArt.SIZE)
	assert_not_null(picture, "its locked tile is the painted parcel, not the dimmed pack under a padlock")
	if picture != null:
		assert_null(picture.material, "its seal is painted in four colours: no tint")
		picture.free()
	for pack: PackData in PackDefinitions.all():
		if pack.kind == PackData.Kind.PRISMATIC:
			assert_eq(PackArt.locked_id(pack), "UI-PACK-LOCKED-P", "the Prismatic Pack itself wears it too wherever it is shown locked")
		if pack.kind == PackData.Kind.GILDED:
			assert_eq(PackArt.locked_id(pack), "", "a Gilded Path Pack has no parcel")


func test_old_meatloaf_is_painted_in_both_states_at_the_owners_size() -> void:
	assert_true(BuffetProps.has_painted_golem())
	var golem: Node3D = BuffetProps.broken_golem(null)
	add_child_autofree(golem)
	assert_true(bool(golem.get_meta(&"painted", false)))
	assert_false((golem.get_node("Body") as Node3D).visible, "the code-built loaf is hidden")
	for look: String in [BuffetProps.LOOK_BROKEN, BuffetProps.LOOK_MENDED]:
		var painting: Node3D = golem.get_node(look).get_node_or_null(BuffetProps.PAINTED_NODE) as Node3D
		assert_not_null(painting, "%s has its painting" % look)
		if painting != null:
			assert_almost_eq(painting.position.y, 0.0, 0.001, "its base on the ground")
	assert_between(BuffetProps.PAINTED_HEIGHT, 2.5, 3.0, "about 2.5 m of loaf (the picture also holds his spatula)")
	BuffetProps.set_mended(golem, true)
	assert_true((golem.get_node(BuffetProps.LOOK_MENDED) as Node3D).visible)
	assert_false((golem.get_node(BuffetProps.LOOK_BROKEN) as Node3D).visible)
	# the two pictures are one figure at one scale: trimmed heights within a few pixels of each other
	var broken: Image = _image("res://assets/art/zone_kits/buffet/BUFF-NPC-OLD-MEATLOAF-BROKEN.webp")
	var mended: Image = _image("res://assets/art/zone_kits/buffet/BUFF-NPC-OLD-MEATLOAF-MENDED.webp")
	if broken != null and mended != null:
		assert_almost_eq(float(broken.get_height()), float(mended.get_height()), 12.0)


func test_the_wheels_crews_are_the_painted_runner_and_the_childrens_wheel_keeps_its_villager() -> void:
	assert_true(SpriteLibrary.has_character("WHEEL_RUNNER"))
	var info: Dictionary = SpriteLibrary.info("WHEEL_RUNNER")
	assert_eq(info["walk_dirs"] as Array, ["SIDE"], "one painted direction; the game mirrors it")
	for n: int in range(1, 5):
		assert_not_null(SpriteLibrary.frame("WHEEL_RUNNER", "SIDE_WALK%d" % n), "run frame %d" % n)
	assert_not_null(SpriteLibrary.frame("WHEEL_RUNNER", "SIDE_IDLE"))
	assert_eq(CapitalBuilder.wheel_runner_set("CITIZEN"), "WHEEL_RUNNER")
	assert_eq(CapitalBuilder.WHEEL_CHILDREN, [3] as Array[int])
	assert_eq(str((CapitalBuilder.WHEEL_RUNNERS[3] as Array)[0]), "VILLAGER", "the children's wheel: the smaller villager")
	assert_lt(float(SpriteLibrary.info("VILLAGER")["rel_height"]), 1.0)
	# the frames stand on one ground line: three of the four touch it, the flight frame is off it
	var grounded: int = 0
	for n: int in range(1, 5):
		var image: Image = SpriteLibrary.frame("WHEEL_RUNNER", "SIDE_WALK%d" % n).get_image()
		if image.is_compressed():
			image.decompress()
		var line: int = image.get_height() - int(info["bottom_pad"]) - 2
		var touches: bool = false
		for y: int in range(line - 6, line + 2):
			for x: int in range(0, image.get_width(), 2):
				if image.get_pixel(x, y).a > 0.5:
					touches = true
		if touches:
			grounded += 1
	assert_eq(grounded, 3, "contact, push-off and landing touch the floor of the drum; the flight frame does not")
