extends GutTest
## Dec 5 night, Part D4: small comforts in battle, with no change to combat pacing or the board layout.
## - "Why can't I play this?": GameState.why_not_playable names the real reason (the same checks as can_play_*), the hover on a hand
##   card shows it above the hand, and a click says the same.
## - The optional auto-end-turn (off by default, Settings > Battle) now waits through a visible 3-second countdown with a Cancel.
## - First-time hints for Exhaust, eat garbage, Plate, Reinstate, the "how many?" picker and sleeves, each once, all off with the
##   Settings switch "Tutorial tips".


func _game() -> GameState:
	return GameFactory.blank_game()


# ---- why not ------------------------------------------------------------------------------------------------------------------


func test_a_playable_card_has_no_reason() -> void:
	var game: GameState = _game()
	GameFactory.add_infrastructure_cards(game, 0, 3)
	var unit: CardInstance = GameFactory.add_to_hand(game, 0, GameFactory.vanilla(2, 2, 1))
	assert_true(game.can_play_card(0, unit.uid))
	assert_eq(game.why_not_playable(0, unit.uid), "")


func test_not_enough_energy_says_the_numbers() -> void:
	var game: GameState = _game()
	GameFactory.add_infrastructure_cards(game, 0, 2)
	var big: CardInstance = GameFactory.add_to_hand(game, 0, GameFactory.vanilla(6, 6, 5))
	var why: String = game.why_not_playable(0, big.uid)
	assert_string_contains(why, "Not enough energy")
	assert_string_contains(why, "needs 5")
	assert_string_contains(why, "have 2")


func test_a_missing_path_colour_names_the_path() -> void:
	var game: GameState = _game()
	GameFactory.add_infrastructure_cards(game, 0, 4, Affinity.Type.BEEFCAKE)
	var gourmand: CardData = CardBuilder.unit("g_test", "Gourmand Test", Affinity.Type.GOURMAND, 1, [Affinity.Type.GOURMAND] as Array[Affinity.Type], 2, 2)
	var card: CardInstance = GameFactory.add_to_hand(game, 0, gourmand)
	assert_false(game.can_play_card(0, card.uid))
	var why: String = game.why_not_playable(0, card.uid)
	assert_string_contains(why, "Gourmand", "it says which Path's energy is missing")


func test_a_second_infrastructure_and_the_wrong_turn_say_so() -> void:
	var game: GameState = _game()
	var first: CardInstance = GameFactory.add_to_hand(game, 0, GameFactory.infra())
	var second: CardInstance = GameFactory.add_to_hand(game, 0, GameFactory.infra())
	assert_true(game.play_infrastructure(0, first.uid))
	assert_string_contains(game.why_not_playable(0, second.uid), "One Infrastructure a turn")
	var theirs: CardInstance = GameFactory.add_to_hand(game, 1, GameFactory.vanilla(1, 1, 1))
	assert_eq(game.why_not_playable(1, theirs.uid), "Not your turn.")


func test_a_full_trap_row_says_so() -> void:
	var game: GameState = _game()
	GameFactory.add_infrastructure_cards(game, 0, 5)
	var trap_data: CardData = Session.card_by_id("C-16") if Session.content != null else ContentLibrary.load_all().card("C-16")
	for index: int in range(game.players[0].max_traps):
		game.players[0].traps.append(game.create_instance(trap_data, 0))
	var trap: CardInstance = GameFactory.add_to_hand(game, 0, trap_data)
	assert_string_contains(game.why_not_playable(0, trap.uid), "trap row is full")


func test_the_reason_follows_the_rules_engine_for_every_real_card() -> void:
	# every card of the game, in a hand with two Infrastructure: it has a reason exactly when it cannot be played
	var content: ContentSet = ContentLibrary.load_all()
	var checked: int = 0
	for entry: Variant in content.cards.values() + content.multipath_cards.values():
		var data: CardData = entry as CardData
		if data == null:
			continue
		var game: GameState = _game()
		GameFactory.add_infrastructure_cards(game, 0, 2)
		var card: CardInstance = GameFactory.add_to_hand(game, 0, data)
		var playable: bool = game.can_play_infrastructure(0, card.uid) if data.is_infrastructure() else game.can_play_card(0, card.uid)
		assert_eq(game.why_not_playable(0, card.uid).is_empty(), playable, "%s (%s)" % [data.display_name, data.id])
		checked += 1
	assert_gt(checked, 300)


func test_the_battle_screen_uses_the_engine_reason_for_hover_and_click() -> void:
	var code: String = FileAccess.get_file_as_string("res://ui/battle/battle_screen.gd")
	assert_string_contains(code, "return game.why_not_playable(0, card.uid)", "the hover note")
	assert_string_contains(code, "_reject(game.why_not_playable(0, uid))", "the click")
	assert_string_contains(code, "hud.show_reason(_hover_note(view), view)", "a hand card shows it on hover")
	assert_false(code.contains("func _why_not_castable"), "the older second copy of the reasons is gone")


func test_the_reason_label_sits_above_the_card_and_never_takes_the_mouse() -> void:
	var hud: BattleHud = BattleHud.new()
	add_child_autofree(hud)
	hud.size = Vector2(1920, 1080)
	var card: Control = Control.new()
	hud.add_child(card)
	card.position = Vector2(900, 800)
	card.size = Vector2(160, 240)
	await wait_process_frames(1)
	hud.show_reason("Not enough energy: it needs 3 and you have 1.", card)
	await wait_process_frames(2)
	assert_eq(hud.reason_text(), "Not enough energy: it needs 3 and you have 1.")
	var tip: Control = hud.find_child("WhyNotTip", true, false) as Control
	assert_eq(tip.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_lt(tip.get_global_rect().end.y, card.get_global_rect().position.y + 1.0, "above the card, not over it")
	# a hand card grows and rises on hover: the label follows its drawn top edge
	card.pivot_offset = card.size / 2.0
	card.scale = Vector2(1.6, 1.6)
	card.position.y -= 60.0
	await wait_process_frames(2)
	var xf: Transform2D = card.get_global_transform()
	assert_lt(tip.get_global_rect().end.y, (xf * Vector2.ZERO).y + 1.0, "still above the grown card")
	hud.show_reason("", card)
	assert_eq(hud.reason_text(), "", "a playable card shows nothing")
	hud.show_reason("x", card)
	hud.hide_reason()
	assert_eq(hud.reason_text(), "")


# ---- auto-end -----------------------------------------------------------------------------------------------------------------


func test_auto_end_is_off_by_default_and_counts_down_with_a_cancel() -> void:
	assert_string_contains(FileAccess.get_file_as_string("res://app/settings.gd"), "var auto_end_turn: bool = false", "off by default")
	assert_eq(BattleScreen.AUTO_END_SECONDS, 3)
	var code: String = FileAccess.get_file_as_string("res://ui/battle/battle_screen.gd")
	assert_string_contains(code, "_start_auto_end_countdown()")
	assert_false(code.contains('_toast("Nothing left to play: turn ended")'), "the turn no longer ends the instant nothing is left")
	assert_string_contains(code, "if busy or not (mode == Mode.MAIN or mode == Mode.ATTACK) or not should_auto_end_turn():", "it ends only if there is still nothing to do")
	assert_string_contains(code, "human_bot != null", "bots never use it")


# ---- first-time hints ---------------------------------------------------------------------------------------------------------


func test_every_mechanic_has_a_once_ever_hint() -> void:
	var ids: Array[String] = []
	for step: Dictionary in TutorialLayer.STEPS:
		ids.append(str(step["id"]))
	for id: String in ["trap", "exhaust", "eat_garbage", "plate", "reinstate", "amount"]:
		assert_has(ids, id, "a hint about %s" % id)
	for id: String in TutorialLayer.MECHANIC_WORDS.keys():
		var word: String = str(TutorialLayer.MECHANIC_WORDS[id])
		assert_true(KeywordInfo.GLOSSARY.has(word), "%s is a glossary word (the hint matches the tooltip)" % word)


func test_the_mechanic_hints_find_the_cards_that_use_them() -> void:
	var content: ContentSet = ContentLibrary.load_all()
	var found: Dictionary = {}
	for entry: Variant in content.cards.values() + content.multipath_cards.values():
		var data: CardData = entry as CardData
		if data == null:
			continue
		var low: String = data.rules_text.to_lower()
		if low.contains("eat garbage"):
			found["eat_garbage"] = true
		if low.contains("any number"):
			found["amount"] = true
		for id: String in TutorialLayer.MECHANIC_WORDS.keys():  # Dec 31: every word of the table (six more words that day)
			if KeywordInfo.mentions(data.rules_text, str(TutorialLayer.MECHANIC_WORDS[id])):
				found[id] = true
	for id: String in TutorialLayer.MECHANIC_WORDS.keys():
		assert_true(found.has(id), "some card uses %s, so its hint can come up" % id)


func test_the_sleeve_hint_shows_once_and_respects_the_setting() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	var old: bool = Settings.tutorial_tips
	Settings.tutorial_tips = true
	Session.flags.erase(String(SleevePicker.SLEEVE_TIP_FLAG))
	var host: Control = Control.new()
	add_child_autofree(host)
	host.size = Vector2(1920, 1080)
	var first: TipPanel = TipPanel.show_once(host, SleevePicker.SLEEVE_TIP_FLAG, "Card sleeves", SleevePicker.SLEEVE_TIP_TEXT)
	assert_not_null(first, "the first time")
	assert_null(TipPanel.show_once(host, SleevePicker.SLEEVE_TIP_FLAG, "Card sleeves", SleevePicker.SLEEVE_TIP_TEXT), "never again")
	Session.flags.erase(String(SleevePicker.SLEEVE_TIP_FLAG))
	Settings.tutorial_tips = false
	assert_null(TipPanel.show_once(host, SleevePicker.SLEEVE_TIP_FLAG, "Card sleeves", SleevePicker.SLEEVE_TIP_TEXT), "the Settings switch turns hints off")
	Settings.tutorial_tips = old
	assert_string_contains(FileAccess.get_file_as_string("res://ui/widgets/sleeve_picker.gd"), "_show_sleeve_tip.call_deferred()")
