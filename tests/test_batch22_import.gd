extends GutTest
## Batch 22 (Nov 29 night, Part A): the 14 approved pictures are imported and wired - five cards' own art, five tokens' own art,
## the painted Cracked Mirror at the top of Grave Row, the clean draft baize, the Buffet's candy sky and its silver cutlery.

const CARDS: Array[String] = ["B-39", "N-39", "R-38", "G-36", "C-41"]
## what each card's art was a copy of until tonight
const TEMPORARY: Dictionary = {"B-39": "B-35", "N-39": "N-06", "R-38": "R-10", "G-36": "G-06", "C-41": "C-12"}
const TOKENS: Dictionary = {"Tea Sprout": "TOK-TEASPROUT", "Painted Pony": "TOK-PAINTEDPONY", "Pit Boss": "TOK-PITBOSS", "Crow": "TOK-CROW", "Mutant Bee": "TOK-MUTANTBEE"}


func test_the_five_cards_have_art_of_their_own_at_both_sizes() -> void:
	for id: String in CARDS:
		for folder: String in ["cards", "cards_thumb"]:
			var path: String = "res://assets/art/%s/%s.webp" % [folder, id]
			assert_true(ResourceLoader.exists(path), path)
			var own: Image = (load(path) as Texture2D).get_image()
			var borrowed: Image = (load("res://assets/art/%s/%s.webp" % [folder, str(TEMPORARY[id])]) as Texture2D).get_image()
			assert_ne(own.get_data().hex_encode().md5_text(), borrowed.get_data().hex_encode().md5_text(), "%s (%s) is no longer the copy of %s" % [id, folder, str(TEMPORARY[id])])
		assert_not_null(Session.card_by_id(id), "%s is a card of the game" % id)


func test_the_five_tokens_wear_their_own_art_everywhere_they_are_made() -> void:
	var found: Dictionary = {}
	for path: String in ["res://data/encounters/modifiers.json", "res://data/encounters/encounter_scripts.json"]:
		_collect(JSON.parse_string(FileAccess.get_file_as_string(path)), found)
	for token_name: String in TOKENS.keys():
		var want: String = "res://assets/art/cards/%s.webp" % str(TOKENS[token_name])
		assert_true(ResourceLoader.exists(want), "%s is imported" % want)
		assert_true(found.has(token_name), "%s is made by some rule" % token_name)
		for art: Variant in found.get(token_name, []) as Array:
			assert_eq(str(art), want, "%s wears its own picture in every rule that makes it" % token_name)


func test_the_crow_has_no_grey_tint_left() -> void:
	var seen: bool = false
	for rule: EncounterModifiers.Rule in EncounterModifiers.rules("Overgrown Scarecrow"):
		for modifier: Modifier in rule.modifiers:
			for token: CardData in modifier.tokens:
				if token.display_name == "Crow":
					seen = true
					assert_eq(token.art_tint, Color.WHITE, "painted black already: the grey over the pigeon is gone")
			if modifier.effect != null and modifier.effect.token != null and modifier.effect.token.display_name == "Crow":
				seen = true
				assert_eq(modifier.effect.token.art_tint, Color.WHITE, "painted black already: the grey over the pigeon is gone")
	assert_true(seen, "the Overgrown Scarecrow still summons Crows")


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


func test_the_painted_mirror_stands_four_metres_tall_with_a_glow() -> void:
	assert_true(EnvKit.has(CapitalProps.MIRROR_ART) and EnvKit.has_art(CapitalProps.MIRROR_ART), "the cut-out is imported")
	assert_almost_eq(CapitalProps.MIRROR_ART_HEIGHT, 4.0, 0.3, "about 4 m tall")
	assert_eq(CapitalScene.GALLERY_MIRROR_SPOT, Vector3(34.5, 0.0, 9.5), "the same spot")
	var mirror: Node3D = CapitalProps.gallery_mirror()
	add_child_autofree(mirror)
	var painted: Node3D = mirror.find_child("PaintedMirror", true, false) as Node3D
	assert_not_null(painted, "the painted prop, not the built one")
	assert_null(mirror.find_child("MirrorGlass", true, false), "the built pane is gone")
	assert_almost_eq(painted.position.y, 0.0, 0.001, "its plinth stands on the ground")
	var body: MeshInstance3D = painted.get_node("Body") as MeshInstance3D
	assert_almost_eq(body.scale.y, CapitalProps.MIRROR_ART_HEIGHT, 0.001)
	assert_between(body.scale.x, 1.6, 2.4, "the picture's own proportions")
	var glow: MeshInstance3D = mirror.find_child("CrackGlow", true, false) as MeshInstance3D
	assert_not_null(glow, "a soft glow over the cracks")
	assert_gt(glow.position.z, 0.0, "in front of the glass")
	assert_between(glow.position.y, 1.5, 3.0, "at the painted impact point")
	assert_gt(glow.position.x, 0.0, "a little right of centre")
	assert_not_null(mirror.find_child("MirrorGlow", true, false), "and a pale light on the yard")


func test_the_painted_cut_outs_are_truly_transparent() -> void:
	for id: String in [CapitalProps.MIRROR_ART, "BUFF-PROP-CUTLERY"]:
		var image: Image = EnvKit.texture(id).get_image()
		if image.is_compressed():
			image.decompress()
		assert_lt(image.get_pixel(1, 1).a, 0.02, "%s: a clear corner" % id)
		assert_lt(image.get_pixel(image.get_width() - 2, 1).a, 0.02, "%s: a clear corner" % id)
		var solid: int = 0
		for x: int in range(0, image.get_width(), 4):
			if image.get_pixel(x, image.get_height() * 3 / 4).a > 0.9:
				solid += 1
		assert_gt(solid, 20, "%s: solid paint across the middle" % id)


func test_the_draft_table_is_the_painted_clean_baize() -> void:
	assert_eq(DraftScreen.BAIZE_CLEAN_ID, "UI-DRAFT-BG-CLEAN")
	assert_true(UiArt.has("UI-DRAFT-BG-CLEAN"))
	var picture: Texture2D = UiArt.texture("UI-DRAFT-BG-CLEAN")
	assert_almost_eq(float(picture.get_width()) / float(picture.get_height()), 16.0 / 9.0, 0.01, "the whole 16:9 canvas")
	assert_true(FileAccess.get_file_as_string("res://data/source/ui_import_manifest.csv").contains("UI-DRAFT-BG-CLEAN,"), "it came through the importer (the script-cleaned stand-in did not)")
	var image: Image = picture.get_image()
	if image.is_compressed():
		image.decompress()
	assert_gt(image.get_pixel(0, 0).a, 0.99, "opaque to the corners")


func test_the_buffet_sky_is_the_candy_panorama_wrapped_once_round() -> void:
	var sky: Dictionary = (WorldLookRig.mood_for(&"buffet").get("sky", {}) as Dictionary)
	assert_eq(str(sky.get("panorama", "")), "BUFF-SKY-CANDY")
	assert_true(bool(sky.get("panorama_wrap", false)), "painted to wrap left to right: once round, not mirrored")
	assert_gte(float(sky.get("panorama_mix", 0.0)), 0.7, "it reads bright: the painting, not a wash")
	var image: Image = EnvKit.texture("BUFF-SKY-CANDY").get_image()
	if image.is_compressed():
		image.decompress()
	# the seam: the left and right edge columns match; the top row matches the rows under it
	var seam: float = 0.0
	var top: float = 0.0
	for y: int in range(0, image.get_height(), 8):
		var left: Color = image.get_pixel(0, y)
		var right: Color = image.get_pixel(image.get_width() - 1, y)
		seam = maxf(seam, absf(left.r - right.r) + absf(left.g - right.g) + absf(left.b - right.b))
	for x: int in range(0, image.get_width(), 16):
		var a: Color = image.get_pixel(x, 0)
		var b: Color = image.get_pixel(x, 2)
		top = maxf(top, absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b))
	assert_lt(seam, 0.12, "no visible seam where it wraps")
	assert_lt(top, 0.15, "the off-colour top row is gone (it drew an arc overhead)")
	assert_true(FileAccess.get_file_as_string("res://world/look/world_sky.gdshader").contains("panorama_wrap"))
	assert_almost_eq(BuffetZone.build_def().gloom_strength, 0.3, 0.001, "the Buffet keeps its 30 % oppressed look before it is freed")


func test_the_silver_cutlery_keeps_its_colour_and_its_twinkles() -> void:
	var before: String = ZoneStyles.current
	ZoneStyles.current = "buffet"
	assert_true(ZoneStyles.plain_card("BUFF-PROP-CUTLERY"), "listed as a plain card")
	var material: ShaderMaterial = KitFoliage.card_material("BUFF-PROP-CUTLERY", true)
	assert_eq(material.get_shader_parameter("mood_tint") as Color, Color.WHITE, "no tree-green over the silver")
	var other: ShaderMaterial = KitFoliage.card_material("BUFF-TREE-BROCCOLI", false)
	assert_ne(other.get_shader_parameter("mood_tint") as Color, Color.WHITE, "the trees keep the zone's tint")
	KitFoliage.retint()
	assert_eq(material.get_shader_parameter("mood_tint") as Color, Color.WHITE, "and a re-tint leaves it alone")
	assert_true(FileAccess.get_file_as_string("res://world/buffet/buffet_dressing.gd").contains("_cutlery_glints.append"), "the twinkles are still set")
	ZoneStyles.current = before


func test_batch_22_is_marked_imported() -> void:
	var text: String = FileAccess.get_file_as_string("res://docs/art/batch22.csv")
	var ids: Array = CARDS + TOKENS.values() + ["CAP-PROP-CRACKED-MIRROR", "UI-DRAFT-BG-CLEAN", "BUFF-SKY-CANDY", "BUFF-PROP-CUTLERY"]
	for id: Variant in ids:
		var found: bool = false
		for line: String in text.split("\n"):
			if line.begins_with(str(id) + ","):
				found = true
				assert_true(line.contains("In Game (Batch 22"), "%s is marked In Game" % str(id))
		assert_true(found, str(id))
	for line: String in text.split("\n"):
		if line.begins_with("NPC-OCTAVIA-FULL,"):
			assert_true(line.contains(",Optional,"), "the full-body Octavia was not made: still Optional")
