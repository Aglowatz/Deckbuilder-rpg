extends GutTest
## The UI art kit (docs/art/ui_art_kit.md): the importer's trim, the kit IDs, the frame and back choice per card.


func test_the_kit_csv_lists_the_55_ui_ids() -> void:
	var known: Dictionary = UiArt.known_ids()
	assert_eq(known.size(), 129)  # Dec 17 (Part E): + UI-PACK-LOCKED-P, the locked Prismatic Pack (a row before its art). Batch 23 (Dec 5 night): + the 16 painted sleeves UI-SLEEVE-*. Batch 22 (Nov 29 night): + UI-DRAFT-BG-CLEAN (the painted clean baize). Batch 21 (Nov 25): + the four mode emblems UI-DRAFT-MODE-*. Batch 20 (Nov 23): + UI-DRAFT-HALL and one more draft piece. Batch 19 (Nov 22): + UI-ALEMBIC-BREW and UI-ALEMBIC-JAR. Batch 18 (Nov 20): + the 14 stained-glass pieces, - the 3 retired backgrounds (UI-BG-MENU, -WORLDMAP, -QUESTLOG). Batch 17 (Nov 18): + UI-PACK-GILDED-B and the 18 card-game pieces (MG-BG-PASS ... MG-PROP-STAMP-REJECTED). Batch 16: + the three gilded packs per Path. Batch 15: + the match table, Dex's card back, two battle item slots, four locked packs, the pop-up banner. Import Nov 8: + UI-BG-PACKS, UI-BG-WARDROBE, UI-CAULDRON, UI-PACK-SHELF, MG-BG-CLASSROOM, MG-BG-GYM
	assert_true(known.has("UI-FRAME-B"))
	assert_true(known.has("UI-PACK-GENERAL-2"))
	assert_true(known.has("MG-BG-CLASSROOM"), "minigame backgrounds go through the UI importer")


func test_trim_crops_to_the_visible_pixels_and_keeps_a_small_pad() -> void:
	var image: Image = Image.create(100, 80, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	image.fill_rect(Rect2i(30, 20, 20, 10), Color(1, 0, 0, 1))
	var cropped: Image = UiArt.trimmed(image)
	assert_eq(cropped.get_size(), Vector2i(20 + UiArt.TRIM_PAD * 2, 10 + UiArt.TRIM_PAD * 2))


func test_scaled_never_enlarges() -> void:
	var image: Image = Image.create(200, 100, false, Image.FORMAT_RGBA8)
	assert_eq(UiArt.scaled(image, 400).get_size(), Vector2i(200, 100))
	assert_eq(UiArt.scaled(image, 100).get_size(), Vector2i(100, 50))


func test_a_missing_id_has_no_texture() -> void:
	assert_false(UiArt.has("UI-DOES-NOT-EXIST"))
	assert_null(UiArt.texture("UI-DOES-NOT-EXIST"))


func test_frame_and_back_follow_the_card() -> void:
	var card: CardData = Session.content.card("C-01")
	var view: CardView = CardView.create(card)
	assert_eq(view.frame_id(), "UI-FRAME-C" if card.color == Affinity.Type.NEUTRAL else str(CardView.PATH_FRAMES[card.color]))
	view.set_meta("opponent_back", true)
	assert_eq(view.back_id(), "UI-CARDBACK-C")
	view.free()


func test_frame_corner_colours_split_by_path_count() -> void:
	var one: Array[Color] = CardView.frame_corner_colors([Affinity.Type.BEEFCAKE] as Array[Affinity.Type])
	assert_eq(one[0], one[3])
	var two: Array[Color] = CardView.frame_corner_colors([Affinity.Type.BEEFCAKE, Affinity.Type.NECROCRAT] as Array[Affinity.Type])
	assert_eq(two[0], two[2])
	assert_ne(two[0], two[1])
	var four: Array[Color] = CardView.frame_corner_colors(Affinity.colored_types())
	assert_eq(four.size(), 4)


func test_cards_use_the_original_full_art_face_unless_the_frame_overlays_are_on() -> void:
	assert_false(UiArt.use_card_frame_overlays(), "data/ui_config.cfg ships with use_card_frame_overlays=false")
	var card: CardData = Session.content.card("C-01")
	var plain: CardView = CardView.create(card)
	add_child_autofree(plain)
	assert_false(plain._framed)
	# Nov 25: the painting starts CardArt's shift lower (card names covered heads); the strip above it is its top edge
	assert_eq(plain.art_rect().size, CardView.SIZE - Vector2(10, 10 + plain.art_shift()), "full art fills the card inside its thin border, below the shift")
	UiArt.set_card_frame_overlays(true)
	var framed: CardView = CardView.create(card)
	add_child_autofree(framed)
	assert_true(framed._framed, "the overlays come back with the one setting")
	UiArt.set_card_frame_overlays(null)


func test_card_type_lines_name_every_card_type() -> void:
	var expected: Dictionary = {
		CardEnums.CardType.UNIT: "Unit", CardEnums.CardType.SPELL: "Spell", CardEnums.CardType.TRAP: "Trap",
		CardEnums.CardType.WONDER: "Wonder", CardEnums.CardType.TOOL: "Tool", CardEnums.CardType.RESOURCE: "Resource",
		CardEnums.CardType.TOKEN: "Token",
	}
	var every: Array = Session.content.cards.values() + Session.content.tokens.values() + Session.content.infrastructure.values()
	for card: CardData in every:
		var view: CardView = CardView.create(card)
		var kind: String = view._type_text().split("  -  ")[-1]
		if card.type == CardEnums.CardType.INFRASTRUCTURE:
			assert_true(kind.ends_with("Infrastructure"), card.id)
		else:
			assert_true(kind.ends_with(str(expected[card.type])), "%s (%s) says %s" % [card.id, card.display_name, kind])
		view.free()
