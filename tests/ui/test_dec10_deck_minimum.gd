extends GutTest
## Dec 10 (Part A): a deck needs at least 45 cards (with its Infrastructure) to be saved or to be the battle deck. The Deck Station
## shows the count against the rule and says why Save is off. A save that already holds a shorter deck keeps it, marked "Needs 45
## cards"; when that deck was the battle deck, another one takes its place and the player is told once. Drafts keep their own 35.

const P := Affinity.Type


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(P.BEEFCAKE)
	Session.profile.level = 30
	Session.town_notice = ""


func _station() -> DeckbuilderScreen:
	var screen: DeckbuilderScreen = DeckbuilderScreen.new()
	add_child_autofree(screen)
	await wait_frames(2)
	return screen


func _free_slot() -> int:
	for candidate: int in range(1, DeckSlots.SLOT_COUNT):
		if Session.slot_open(candidate) and Session.deck_box.index_in_slot(candidate) < 0:
			return candidate
	return -1


func _short_ids(count: int) -> Array[String]:
	var ids: Array[String] = []
	for index: int in range(count):
		ids.append("BAS-B")
	return ids


# ---- The rule -------------------------------------------------------------------------------------------------------------------------


func test_the_words_of_the_rule() -> void:
	assert_eq(DeckValidator.MIN_DECK_SIZE, 45)
	assert_eq(DeckValidator.count_line(38), "45 cards needed: 38 / 45")
	assert_eq(DeckValidator.needs_label(), "Needs 45 cards")
	assert_eq(DeckValidator.save_block(38), "A deck needs at least 45 cards to be saved: add 7 more.")
	assert_eq(DeckValidator.save_block(45), "")
	assert_true(DeckValidator.too_small(44))
	assert_false(DeckValidator.too_small(45))


func test_the_starting_decks_are_not_smaller_than_the_rule() -> void:
	# "the tutorial deck is exempt if it is scripted smaller": what the game deals a new hero, on every Path
	for path: Affinity.Type in Affinity.colored_types():
		Session.new_game()
		Session.choose_starting_path(path)
		assert_gte(Session.deck.size(), DeckValidator.MIN_DECK_SIZE, "%s: the deck dealt at the Path choice" % Affinity.display_name(path))
		assert_false(Session.deck_needs_cards(Session.deck_box.active))


func test_the_session_refuses_to_save_or_use_a_short_deck() -> void:
	var short: Deck = Deck.new()
	for index: int in range(44):
		short.cards.append(Session.card_by_id("BAS-B"))
	var slot: int = _free_slot()
	assert_eq(Session.save_deck_to_slot(slot, short, "Short"), -1, "44 cards: not saved")
	assert_eq(Session.deck_box.index_in_slot(slot), -1)
	short.cards.append(Session.card_by_id("BAS-B"))
	assert_gte(Session.save_deck_to_slot(slot, short, "Enough"), 0, "45 cards: saved")
	# a short deck that is already in the box (an older save) cannot be made the battle deck
	var old: int = Session.new_saved_deck("Old short deck", _short_ids(30))
	assert_gte(old, 0)
	assert_true(Session.deck_needs_cards(old))
	var before: int = Session.deck_box.active
	assert_false(Session.use_deck(old))
	assert_eq(Session.deck_box.active, before)


# ---- The Deck Station -----------------------------------------------------------------------------------------------------------------


func test_the_station_shows_the_count_and_why_save_is_off() -> void:
	var screen: DeckbuilderScreen = await _station()
	var need: Label = screen.find_child("CardsNeeded", true, false) as Label
	var block: Label = screen.find_child("SaveBlocked", true, false) as Label
	var save: Button = screen.find_child("SaveDeck", true, false) as Button
	var save_new: Button = screen.find_child("SaveAsNewSlot", true, false) as Button
	assert_not_null(need)
	assert_eq(need.text, "%d cards (45 needed)" % screen.editor.deck.size())
	assert_false(block.visible)
	# take cards out until it is under the rule
	while screen.editor.deck.size() > 38:
		screen.editor.deck.cards.pop_back()
	screen._dirty = true
	screen._refresh()
	assert_eq(need.text, "45 cards needed: 38 / 45")
	assert_true(block.visible)
	assert_eq(block.text, "A deck needs at least 45 cards to be saved: add 7 more.")
	assert_true(save.disabled, "Save Deck is off")
	assert_eq(save.tooltip_text, block.text, "and its tooltip says why")
	assert_true(save_new.disabled, "so is Save as new slot")
	assert_gte(need.get_theme_font_size(&"font_size"), 18)
	assert_gte(block.get_theme_font_size(&"font_size"), 16)
	# no way round the button
	assert_false(screen.save_to_slot(screen._editing_slot()))
	screen._save()
	screen.open_save_picker()
	assert_false(screen.in_save_mode())
	assert_gte(Session.deck_box.build(Session.deck_box.active, Session.deck_lookup()).size(), 45, "the saved deck is untouched")
	# back at 45 it can be saved again
	var basic: CardData = Session.card_by_id("BAS-B")
	while screen.editor.deck.size() < 45:
		screen.editor.deck.cards.append(basic)
	screen._refresh()
	assert_false(save.disabled)
	assert_false(block.visible)
	assert_eq(need.text, "45 cards (45 needed)")
	assert_true(screen.save_to_slot(screen._editing_slot()))


func test_leaving_with_save_does_not_write_a_short_deck() -> void:
	var screen: DeckbuilderScreen = await _station()
	var saved_size: int = Session.deck.size()
	while screen.editor.deck.size() > 40:
		screen.editor.deck.cards.pop_back()
	screen._dirty = true
	var closed: Array[bool] = [false]
	screen.closed.connect(func() -> void: closed[0] = true)
	screen.save_and_close()
	assert_false(closed[0], "the station stays open")
	assert_eq(Session.deck.size(), saved_size)


func test_a_new_deck_cannot_be_saved_until_it_has_45() -> void:
	var screen: DeckbuilderScreen = await _station()
	var slot: int = _free_slot()
	screen._start_new_deck(slot)
	assert_false(screen.save_to_slot(slot), "an empty new deck is not saved")
	assert_eq(Session.deck_box.index_in_slot(slot), -1)
	assert_eq((screen.find_child("CardsNeeded", true, false) as Label).text, "45 cards needed: 0 / 45")


# ---- Older saves ----------------------------------------------------------------------------------------------------------------------


func test_an_old_save_keeps_its_short_deck_marked_and_out_of_fights() -> void:
	var legal_index: int = Session.deck_box.active
	var legal_name: String = Session.deck_box.decks[legal_index].name
	var short_index: int = Session.new_saved_deck("Half-built", _short_ids(30))
	var data: Dictionary = Session.to_dict()
	data["active_deck"] = short_index  # the save had the short deck in use
	assert_true(Session.from_dict(data))
	assert_eq(Session.deck_box.size(), 2, "the short deck is kept")
	assert_eq(Session.deck_box.decks[short_index].card_ids.size(), 30, "with its cards")
	assert_eq(Session.deck_box.active, legal_index, "the legal deck is the battle deck")
	assert_gte(Session.deck.size(), 45)
	assert_true(Session.deck_needs_cards(short_index))
	assert_string_contains(Session.town_notice, "\"Half-built\" has 30 cards and a deck needs 45")
	assert_string_contains(Session.town_notice, "\"%s\" is your battle deck for now" % legal_name)
	# told once: the next load has nothing to say
	Session.town_notice = ""
	assert_true(Session.from_dict(Session.to_dict()))
	assert_eq(Session.town_notice, "")
	# the mark: on the rack tile, in the deck picker, on the Use button
	var screen: DeckbuilderScreen = await _station()
	var tile: FancyButton = screen.rack_tile(Session.deck_box.decks[short_index].slot)
	assert_not_null(tile.find_child("NeedsCards", true, false), "the rack tile says Needs 45 cards")
	assert_eq((tile.find_child("NeedsCards", true, false) as Label).text, "Needs 45 cards")
	screen._edit_deck(short_index)
	assert_true((screen.find_child("UseDeck", true, false) as Button).disabled)
	screen._on_use_deck()
	assert_eq(Session.deck_box.active, legal_index)
	var picker: DeckPicker = DeckPicker.new()
	add_child_autofree(picker)
	await wait_frames(2)
	assert_true((picker.find_child("UseButton%d" % short_index, true, false) as Button).disabled)
	assert_not_null(picker.find_child("Deck%d" % short_index, true, false).find_child("NeedsCards", true, false))


func test_with_no_other_deck_the_starter_deck_steps_in() -> void:
	var data: Dictionary = Session.to_dict()
	var only: Dictionary = (data["decks"] as Array)[0] as Dictionary
	only["cards"] = _short_ids(20)
	only["name"] = "Tiny"
	data["decks"] = [only]
	data["active_deck"] = 0
	data["deck"] = _short_ids(20)
	assert_true(Session.from_dict(data))
	assert_eq(Session.deck_box.size(), 2, "the short deck stays, a starter deck joins it")
	assert_eq(Session.deck_box.decks[0].card_ids.size(), 20)
	assert_eq(Session.deck_box.decks[Session.deck_box.active].name, "Starter Deck")
	assert_gte(Session.deck.size(), 45)
	assert_true(Session.deck_issues().is_empty(), "and it is legal")
	assert_string_contains(Session.town_notice, "\"Starter Deck\" is your battle deck for now")


# ---- Drafts ---------------------------------------------------------------------------------------------------------------------------


func test_drafts_keep_their_own_minimum() -> void:
	assert_eq(DraftRules.deck_min(), 35)
	assert_string_contains(FileAccess.get_file_as_string("res://core/draft/draft_engine.gd"), "deck_size(state) >= DraftRules.deck_min()")
	assert_false(FileAccess.get_file_as_string("res://core/draft/draft_engine.gd").contains("MIN_DECK_SIZE"), "the draft never reads the 45")
