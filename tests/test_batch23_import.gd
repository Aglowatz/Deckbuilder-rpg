extends GutTest
## Batch 23 (Dec 5 night, Part B): the 22 approved pictures are imported and wired - the nine medallion sleeves and seven Full Art
## sleeves (no stand-in left; the Path-ology sleeve keeps its shimmer), the Blast Door, the Safety Bar and the Gym Golem, the
## Gainlands' loading screen with its hamsters drawn right, and the two trap boots' own icons.

const TOKENS: Dictionary = {"Blast Door": "TOK-BLASTDOOR", "Safety Bar": "TOK-SAFETYBAR", "Gym Golem": "TOK-GYMGOLEM"}
const AREA: String = Areas.GAINLANDS
const BOOTS: Dictionary = {"tripwire_treads": "ICON-EQ-TRIPWIRETREADS", "snapback_sneakers": "ICON-EQ-SNAPBACKSNEAKERS"}


func _image(path: String) -> Image:
	assert_true(ResourceLoader.exists(path), "%s is imported" % path)
	var texture: Texture2D = load(path) as Texture2D
	var image: Image = texture.get_image()
	if image.is_compressed():
		image.decompress()
	return image


func _opaque(image: Image) -> bool:
	if image.detect_alpha() == Image.ALPHA_NONE:
		return true
	for point: Vector2i in [Vector2i(0, 0), Vector2i(image.get_width() - 1, 0), Vector2i(0, image.get_height() - 1), Vector2i(image.get_width() - 1, image.get_height() - 1),
			Vector2i(image.get_width() / 2, 0), Vector2i(0, image.get_height() / 2)]:
		if image.get_pixelv(point).a < 0.999:
			return false
	return true


func test_every_row_of_the_batch_is_marked_in_game() -> void:
	var rows: int = 0
	var file: FileAccess = FileAccess.open("res://docs/art/batch23.csv", FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() < 7:
			continue
		rows += 1
		assert_true(row[6].begins_with("In Game"), "%s is marked In Game" % row[0])
		assert_true(row[2].ends_with("%s.png" % row[0]), "%s names its approved file" % row[0])
	assert_eq(rows, 22)


func test_no_sleeve_wears_a_stand_in_and_each_is_a_whole_opaque_card_back() -> void:
	var painted: int = 0
	for id: String in Sleeves.unlockable():
		assert_false(Sleeves.is_temporary_art(id), "%s wears its painted picture" % id)
		var art: String = Sleeves.art_id(id)
		assert_true(UiArt.has(art), "%s has a picture" % art)
		var image: Image = _image("res://assets/art/ui/%s.webp" % art)
		assert_almost_eq(float(image.get_width()) / float(image.get_height()), 2.0 / 3.0, 0.01, "%s is an upright 2:3 card back" % art)
		assert_true(_opaque(image), "%s fills its whole canvas (no transparent corners)" % art)
		painted += 1
	assert_eq(painted, 16, "nine medallion sleeves and seven Full Art sleeves")
	for line: String in FileAccess.get_file_as_string(Sleeves.TEMP_LIST).split("\n"):
		assert_true(line.strip_edges().is_empty() or line.begins_with("#"), "the stand-in list is empty: %s" % line)


func test_a_medallion_sleeve_and_its_full_art_twin_are_different_pictures() -> void:
	for id: String in Sleeves.character_sleeves():
		var plain: Image = _image("res://assets/art/ui/%s.webp" % Sleeves.art_id(id))
		var full: Image = _image("res://assets/art/ui/%s.webp" % Sleeves.art_id(Sleeves.full_of(id)))
		assert_ne(plain.get_data().hex_encode().md5_text(), full.get_data().hex_encode().md5_text(), "%s and its Full Art" % id)


func test_the_pathology_sleeve_keeps_its_shimmer_and_only_it() -> void:
	assert_true(Sleeves.has_shimmer("pathology"))
	var picture: TextureRect = TextureRect.new()
	add_child_autofree(picture)
	picture.texture = UiArt.texture(Sleeves.art_id("pathology"))
	SleeveShimmer.apply(picture, "pathology")
	assert_true(picture.material is ShaderMaterial, "the moving holo shimmer is laid over the painted sleeve")
	var still: TextureRect = TextureRect.new()
	add_child_autofree(still)
	SleeveShimmer.apply(still, "prismatic")
	assert_null(still.material, "the Prismatic sleeve is painted only")


func test_the_three_tokens_wear_their_painted_art_at_both_sizes() -> void:
	var found: Dictionary = {}
	_collect(JSON.parse_string(FileAccess.get_file_as_string("res://data/encounters/modifiers.json")), found)
	for token_name: String in TOKENS.keys():
		var want: String = "res://assets/art/cards/%s.webp" % str(TOKENS[token_name])
		var image: Image = _image(want)
		assert_almost_eq(float(image.get_width()) / float(image.get_height()), 2.0 / 3.0, 0.01, "%s has the token card art shape" % token_name)
		assert_true(_opaque(image), "%s is opaque (the picture's soft one-pixel border is gone)" % token_name)
		assert_true(ResourceLoader.exists("res://assets/art/cards_thumb/%s.webp" % str(TOKENS[token_name])), "%s has its thumbnail" % token_name)
		assert_true(found.has(token_name), "%s is made by a fight rule" % token_name)
		for art: Variant in found.get(token_name, []) as Array:
			assert_eq(str(art), want, "%s wears its own picture in every rule that makes it" % token_name)
	assert_false(FileAccess.file_exists("res://tools/art/build_temp_tokens.py"), "the stand-in builder is retired")


func test_the_gainlands_loading_screen_is_the_new_painting_and_keeps_its_shape() -> void:
	var image: Image = _image("res://assets/art/keyart/LOAD-GAINLANDS.webp")
	assert_almost_eq(float(image.get_width()) / float(image.get_height()), 16.0 / 9.0, 0.01, "16:9, the framing of the one it replaces")
	assert_true(_opaque(image))
	assert_eq(Areas.loading_id(AREA), "LOAD-GAINLANDS")
	var manifest: String = FileAccess.get_file_as_string("res://data/source/key_art_import_manifest.csv")
	assert_false(manifest.contains("332d40bcfbfa131eca89a86039cdad6d"), "the picture with the extra-legged hamsters is no longer the imported one")


func test_the_loading_screen_keeps_the_dark_band_for_the_tip() -> void:
	var screen: LoadingScreen = LoadingScreen.make(AREA)
	assert_not_null(screen, "the Gainlands have a loading screen")
	add_child_autofree(screen)
	await get_tree().process_frame
	assert_eq(screen.loading_id, "LOAD-GAINLANDS")
	var band: TextureRect = screen.find_child("TipBand", true, false) as TextureRect
	assert_not_null(band, "a soft dark band lies under the tip text")
	assert_gt((band.texture as GradientTexture2D).gradient.colors[1].a, 0.7, "dark at the bottom edge")
	var tip_label: Label = screen.find_child("TipText", true, false) as Label
	assert_not_null(tip_label)
	assert_false(tip_label.text.is_empty(), "a tip is written over it")
	assert_gt(band.size.y, tip_label.size.y, "the band is taller than the text it carries")


func test_the_two_boots_show_their_own_icons_everywhere() -> void:
	for id: String in BOOTS.keys():
		var icon: String = str(BOOTS[id])
		assert_true(IconArt.has(icon), "%s is imported" % icon)
		var piece: EquipmentData = ContentLibrary.load_all().equipment_piece(id)
		assert_eq(IconArt.equipment_id(piece), icon, "%s wears its own icon (vendor, rewards, character page, Collection Book, draft picks all ask IconArt)" % id)
		assert_false(IconArt.PLACEHOLDER_GEAR.has(id), "no stand-in is listed for %s" % id)
		var image: Image = _image("res://assets/art/icons/%s.webp" % icon)
		assert_eq(Vector2i(image.get_width(), image.get_height()), Vector2i(256, 256))
		for corner: Vector2i in [Vector2i(0, 0), Vector2i(255, 0), Vector2i(0, 255), Vector2i(255, 255)]:
			assert_lt(image.get_pixelv(corner).a, 0.02, "%s has real transparency at its corners" % icon)
		assert_gt(image.get_pixel(128, 128).a, 0.9, "and a solid middle")
		for px: int in [24, 32, 48, 64, 96, 128]:
			assert_true(ResourceLoader.exists("res://assets/art/icons/%s_%d.webp" % [icon, px]), "%s at %d px" % [icon, px])


func _collect(value: Variant, found: Dictionary) -> void:
	if value is Dictionary:
		var entry: Dictionary = value as Dictionary
		var token_name: String = str(entry.get("token_name", ""))
		if TOKENS.has(token_name):
			if not found.has(token_name):
				found[token_name] = []
			(found[token_name] as Array).append(str(entry.get("token_art", "")))
		for child: Variant in entry.values():
			_collect(child, found)
	elif value is Array:
		for child: Variant in value as Array:
			_collect(child, found)
