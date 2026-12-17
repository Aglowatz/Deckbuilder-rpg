extends GutTest
## Dec 17, Part D: "You own 1/3" under an enlarged prize card (`OwnedLabel`, `OwnedCaption`, shown by `CardHoverZoom`): the
## words for a card not owned, owned and at its limit (the real deck limit of the card at the player's level), amber at the
## limit with what an extra copy becomes, for the mouse and for keyboard / controller focus, on every screen that offers a card.


func before_each() -> void:
	Settings.reduce_motion = true
	InputDevice.kind = InputDevice.Kind.KEYBOARD
	CardHoverZoom.Watcher.test_mouse = null
	CardHoverZoom.Watcher.active = null
	CardHoverZoom.active = null
	OwnedCaption.test_counts = {}
	CardSet.load_all()
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func after_each() -> void:
	OwnedCaption.test_counts = {}
	CardHoverZoom.active = null
	Settings.reduce_motion = false


func _of_rarity(rarity: CardEnums.Rarity, pathless: bool = false) -> CardData:
	for card: CardData in _all_cards():
		if card.rarity == rarity and not card.is_token and not card.is_unlimited() and card.paths().is_empty() == pathless:
			return card
	return null


func _all_cards() -> Array[CardData]:
	var ids: Array = Session.content.cards.keys()
	ids.sort()
	var result: Array[CardData] = []
	for id: Variant in ids:
		result.append(Session.content.cards[id] as CardData)
	return result


func _tile(card: CardData, at: Vector2 = Vector2(700, 300)) -> Button:
	var tile: Button = Button.new()
	tile.flat = true
	tile.focus_mode = Control.FOCUS_ALL
	tile.custom_minimum_size = CardView.SIZE * 0.5
	tile.size = CardView.SIZE * 0.5
	tile.position = at
	add_child_autofree(tile)
	var view: CardView = CardView.create(card, CardView.Mode.FULL)
	tile.add_child(view)
	CardView.fit(view, 0.5)
	CardHoverZoom.attach(tile)
	OwnedCaption.attach(tile, card)
	return tile


func test_the_words_for_a_card_not_owned_owned_and_at_its_limit() -> void:
	var common: CardData = _of_rarity(CardEnums.Rarity.COMMON)
	assert_eq(CopyCaps.for_card(common, 1), 3, "a Common's deck limit is 3")
	assert_eq(OwnedLabel.text(common, 0, 1), "You own 0/3")
	assert_eq(OwnedLabel.text(common, 1, 1), "You own 1/3")
	assert_false(OwnedLabel.is_max(common, 2, 1))
	assert_true(OwnedLabel.is_max(common, 3, 1))
	var maxed: String = OwnedLabel.text(common, 3, 1)
	assert_true(maxed.begins_with("You own 3/3: max."), maxed)
	assert_true(maxed.contains("An extra copy becomes") and maxed.contains("essence"), "it says what an extra copy becomes: %s" % maxed)
	assert_true(maxed.contains(str(int((Essence.conversion(common)["essence"] as Dictionary).values()[0]))), "with the real amount: %s" % maxed)


func test_a_legendary_uses_its_real_deck_limit() -> void:
	var legend: CardData = _of_rarity(CardEnums.Rarity.LEGENDARY)
	var limit: int = CopyCaps.for_card(legend, 1)
	assert_lt(limit, 3, "a Legendary starts under 3")
	assert_eq(OwnedLabel.text(legend, 0, 1), "You own 0/%d" % limit)
	var at_limit: String = OwnedLabel.text(legend, limit, 1)
	assert_true(OwnedLabel.is_max(legend, limit, 1), "at the deck limit the line is the amber one")
	assert_true(at_limit.begins_with("You own %d/%d: max." % [limit, limit]), at_limit)
	assert_true(at_limit.contains("kept"), "under 3 owned the extra copy is kept, and the line says so: %s" % at_limit)
	assert_false(at_limit.contains("essence"), at_limit)
	assert_true(OwnedLabel.text(legend, 3, 1).contains("essence"), "the 4th copy is the one that becomes essence")
	# the limit follows the level
	var top: int = CopyCaps.for_card(legend, 30)
	assert_eq(OwnedLabel.text(legend, 0, 30), "You own 0/%d" % top)


func test_a_pathless_card_at_three_names_gold_and_tokens_have_no_line() -> void:
	var plain: CardData = _of_rarity(CardEnums.Rarity.COMMON, true)
	if plain != null:
		assert_true(OwnedLabel.text(plain, 3, 30).contains("gold"), OwnedLabel.text(plain, 3, 30))
	for card: CardData in _all_cards():
		if card.is_unlimited():
			assert_eq(OwnedLabel.text(card, 5, 1), "", "basic Infrastructure has no count")
			break
	assert_eq(OwnedLabel.text(null, 1, 1), "")


func test_the_line_shows_while_the_card_is_enlarged_and_goes_with_it() -> void:
	var card: CardData = _of_rarity(CardEnums.Rarity.COMMON)
	var tile: Button = _tile(card)
	await wait_process_frames(2)
	assert_eq(OwnedCaption.shown_text(tile), "", "nothing while the card rests")
	OwnedCaption.test_counts = {"owned": 1, "level": 1}
	CardHoverZoom.zoom_in(tile)
	await wait_process_frames(3)
	assert_eq(OwnedCaption.shown_text(tile), "You own 1/3")
	assert_false(OwnedCaption.shown_max(tile))
	var plate: Control = OwnedCaption.plate_of(tile)
	var grown: Rect2 = tile.get_global_rect()
	assert_almost_eq(plate.global_position.y, grown.end.y + OwnedCaption.GAP, 2.0, "just below the enlarged card")
	assert_almost_eq(plate.global_position.x + plate.size.x * 0.5, grown.get_center().x, 2.0, "centred under it")
	assert_eq(plate.mouse_filter, Control.MOUSE_FILTER_IGNORE, "it never takes a click")
	CardHoverZoom.zoom_out(tile)
	await wait_process_frames(3)
	assert_eq(OwnedCaption.shown_text(tile), "", "gone when the card shrinks")


func test_at_the_limit_the_line_is_amber() -> void:
	var card: CardData = _of_rarity(CardEnums.Rarity.COMMON)
	var tile: Button = _tile(card)
	await wait_process_frames(2)
	OwnedCaption.test_counts = {"owned": 3, "level": 1}
	CardHoverZoom.zoom_in(tile)
	await wait_process_frames(2)
	assert_true(OwnedCaption.shown_max(tile))
	assert_true(OwnedCaption.shown_text(tile).begins_with("You own 3/3: max"))
	var label: Label = OwnedCaption.plate_of(tile).get_node(^"Words") as Label
	assert_eq(label.get_theme_color("font_color"), OwnedCaption.AMBER)


func test_keyboard_and_controller_focus_show_the_line_too() -> void:
	var card: CardData = _of_rarity(CardEnums.Rarity.COMMON)
	var first: Button = _tile(card, Vector2(500, 300))
	var second: Button = _tile(card, Vector2(900, 300))
	await wait_process_frames(2)
	OwnedCaption.test_counts = {"owned": 2, "level": 1}
	# the keyboard: the focus itself grows the card
	first.grab_focus()
	await wait_process_frames(3)
	assert_eq(OwnedCaption.shown_text(first), "You own 2/3", "keyboard focus shows it")
	second.grab_focus()
	await wait_process_frames(3)
	assert_eq(OwnedCaption.shown_text(first), "", "and it leaves with the focus")
	assert_eq(OwnedCaption.shown_text(second), "You own 2/3")
	second.release_focus()
	await wait_process_frames(3)
	assert_eq(OwnedCaption.shown_text(second), "")
	# the controller: PadFocus moves the hover with the focus (the hidden mouse is somewhere else)
	InputDevice.kind = InputDevice.Kind.PAD
	CardHoverZoom.Watcher.test_mouse = Vector2(1500, 900)
	first.mouse_entered.emit()
	await wait_process_frames(3)
	assert_eq(OwnedCaption.shown_text(first), "You own 2/3", "the controller's card shows it")
	first.mouse_exited.emit()
	second.mouse_entered.emit()
	await wait_process_frames(3)
	assert_eq(OwnedCaption.shown_text(first), "")
	assert_eq(OwnedCaption.shown_text(second), "You own 2/3")
	second.mouse_exited.emit()
	await wait_process_frames(3)
	CardHoverZoom.Watcher.test_mouse = null


func test_the_count_is_the_real_collections_also_under_a_drafts_stand_in() -> void:
	var card: CardData = _of_rarity(CardEnums.Rarity.COMMON)
	var before: int = Session.collection_count(card.id)
	Session.profile.owned_cards.append(card)
	assert_eq(Session.collection_count(card.id), before + 1)
	assert_eq(OwnedCaption.words_for(card), OwnedLabel.text(card, before + 1, Session.profile.level))
	# a draft fight swaps in a stand-in profile that owns nothing: the line still counts the player's own collection
	var real: PlayerProfile = Session.profile
	Session._draft_real_profile = real
	Session.profile = PlayerProfile.new()
	assert_eq(Session.collection_count(card.id), before + 1)
	assert_eq(Session.collection_level(), real.level)
	Session.profile = real
	Session._draft_real_profile = null


func test_every_screen_that_offers_a_card_carries_the_line() -> void:
	# source check: each pick screen marks its tiles beside the zoom (the screens themselves are opened by the shot tool and smokes)
	var expected: Dictionary = {
		"res://ui/draft/draft_screen.gd": 3,  # the pick, the keep-one screen, the champion's prize / Trade Counter / Vault
		"res://ui/dungeon/rewards_screen.gd": 1,  # a fight's reward
		"res://ui/screens/reward_popup.gd": 2,  # quest rewards and every other "choose a card" pop-up
		"res://ui/town/alchemist_screen.gd": 2,  # Auntie Alembic's brews
	}
	for path: String in expected.keys():
		var source: String = FileAccess.get_file_as_string(path)
		assert_gte(source.count("OwnedCaption.attach("), int(expected[path]), path)
