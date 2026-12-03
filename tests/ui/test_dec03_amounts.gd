extends GutTest
## Dec 3, Part A2: "use any number of ..." is a real choice. The player picks the amount in a pop-up (`AmountPicker`) before the
## card is played; Cancel takes the whole play back. "Use all your ..." (`use_all`) takes every one with no choice. A seat that
## answers by itself (the AI, auto-play, the sim player) chooses with `AmountPolicy`. The texts and the battle log say the amount.

const KIND := ResourceKind.Kind

var _screen: BattleScreen


func before_all() -> void:
	CardAudit.reload()


func _until(condition: Callable, limit: float) -> bool:
	var waited: float = 0.0
	while waited < limit:
		if bool(condition.call()):
			return true
		await get_tree().process_frame
		waited += get_process_delta_time()
	return bool(condition.call())


func _open_battle() -> void:
	Session.save_enabled = false
	Session.new_game()
	Keybinds.reset_all()
	InputDevice.set_kind(InputDevice.Kind.KEYBOARD)
	_screen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	_screen.screenshot_prepare({"no_tutorial": "true", "no_intro": "true", "fast": "true"})
	add_child_autofree(_screen)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MULLIGAN, 8.0)
	_screen._mulligan_choice(true)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MAIN and not _screen.busy and PadFocus.top_root(get_tree()) == null, 10.0)
	await get_tree().process_frame


## Energy of every Path, `count` of a resource, and the card in hand.
func _hold(id: String, kind: KIND, count: int) -> CardInstance:
	var game: GameState = _screen.game
	for path: Affinity.Type in Affinity.colored_types():
		GameFactory.add_infrastructure_cards(game, 0, 4, path)
	var have: int = game.players[0].count_resource(kind)
	if count > have:
		ResourceRules.create(game, 0, kind, count - have)
	elif count < have:
		ResourceRules.use(game, 0, kind, have - count)
	var held: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card(id))
	_screen._refresh_ui()
	await get_tree().process_frame
	return held


func after_each() -> void:
	InputDevice.set_kind(InputDevice.Kind.KEYBOARD)
	SceneManager.pause_allowed = false
	if SceneManager._pause_menu != null and SceneManager._pause_menu.visible:
		SceneManager._pause_menu.toggle()


func _card(id: String) -> CardData:
	return load("res://data/cards/%s.tres" % id) as CardData


func _run(id: String, case: Dictionary, seat: int = 0) -> Array[String]:
	return CardAudit.run_case(_card(id), CardAudit.expected()[id] as Dictionary, case, seat)


func _pad(button: JoyButton) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	return event


func _key(code: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	return event


# ---- which cards, and what their text says ----------------------------------------------------------------------------------------


func test_the_cards_that_use_any_number_are_the_three_known_ones() -> void:
	var found: Dictionary = {}
	for data: CardData in CardAudit.all_data():
		var spec: Dictionary = AmountPolicy.spec(data)
		if not spec.is_empty():
			found[data.id] = "x" if bool(spec["x"]) else "any"
		var low: String = data.rules_text.to_lower()
		if low.contains("any number of") or low.contains("any amount of") or low.contains("as many"):
			assert_true(not spec.is_empty() or data.id == "GB-09", "%s says 'any number' and has no amount to choose" % data.id)
	assert_eq(found, {"G-33": "x", "GB-13": "any", "R-29": "any"}, "Escoffina's X, Sir Loin and Mount Trashmore")


func test_their_text_says_the_player_chooses_and_the_tooltip_explains_it() -> void:
	assert_true(_card("GB-13").rules_text.contains("use any number of Ingredients"), _card("GB-13").rules_text)
	assert_true(_card("R-29").rules_text.contains("use any number of Garbage"), _card("R-29").rules_text)
	assert_true(_card("G-33").rules_text.contains("use X Ingredients"), _card("G-33").rules_text)
	for id: String in ["GB-13", "R-29", "G-33"]:
		var names: Array[String] = []
		for entry: Array in KeywordInfo.entries_for(_card(id)):
			names.append(str(entry[0]))
		assert_true(names.has("Any number"), "%s explains the choice on hover (%s)" % [id, str(names)])
	assert_true(str(KeywordInfo.GLOSSARY["Any number"]).contains("You choose how many"), "the Glossary's Terms page has the entry")
	assert_true(str(KeywordInfo.GLOSSARY["Any number"]).contains("use all your"), "and says what 'use all' means")
	assert_false(KeywordInfo.chooses_amount(_card("GN-14").rules_text), "'for each Ingredient you control' is not a choice")


# ---- the picker -------------------------------------------------------------------------------------------------------------------


func test_the_picker_runs_from_its_least_to_its_most_and_the_preview_follows() -> void:
	var ability: CardAbility = _card("GB-13").abilities()[int(AmountPolicy.spec(_card("GB-13"))["ability"])]
	var picker: AmountPicker = AmountPicker.make("Sir Loin", "How many?", 0, 5, 5, func(amount: int) -> String: return AmountPolicy.preview(ability, KIND.INGREDIENT, amount))
	add_child_autofree(picker)
	await get_tree().process_frame
	assert_eq(picker.value, 5, "it opens on all of them")
	assert_eq((picker.find_child("Preview", true, false) as Label).text, "Deal 10 damage", "the effect of 5")
	picker.set_amount(3)
	assert_eq((picker.find_child("Number", true, false) as Label).text, "3")
	assert_eq((picker.find_child("Preview", true, false) as Label).text, "Deal 6 damage", "the preview updates")
	picker.set_amount(-4)
	assert_eq(picker.value, 0, "never under the least")
	assert_true((picker.find_child("Minus", true, false) as BaseButton).disabled, "- is off at the least")
	assert_eq((picker.find_child("Preview", true, false) as Label).text, "Deal 0 damage")
	picker.set_amount(99)
	assert_eq(picker.value, 5, "never over the most")
	assert_true((picker.find_child("Plus", true, false) as BaseButton).disabled, "+ is off at the most")
	(picker.find_child("Minus", true, false) as BaseButton).pressed.emit()
	assert_eq(picker.value, 4, "the - button")
	(picker.find_child("Plus", true, false) as BaseButton).pressed.emit()
	assert_eq(picker.value, 5, "the + button")
	(picker.find_child("Slider", true, false) as HSlider).value = 2
	assert_eq(picker.value, 2, "the slider")
	assert_not_null(picker.find_child("Cancel", true, false), "Cancel is there")
	assert_not_null(picker.find_child("Confirm", true, false), "and Confirm")
	# the frame is a small pop-up in the middle of the 1920 x 1080 screen (a wrapped label with no width once made it 3,000 px tall)
	var frame: Control = picker.find_child("AmountFrame", true, false) as Control
	await get_tree().process_frame
	assert_lt(frame.size.y, 520.0, "a small pop-up (%s)" % str(frame.size))
	assert_lt(frame.size.x, 760.0, "not wide")
	assert_true(Rect2(Vector2.ZERO, Vector2(1920, 1080)).encloses(Rect2(frame.position, frame.size)), "wholly on the screen (%s)" % str(Rect2(frame.position, frame.size)))
	assert_almost_eq(frame.position.x + frame.size.x * 0.5, 960.0, 4.0, "centred")


func test_the_pickers_range_with_none_one_and_many_available() -> void:
	await _open_battle()
	var held: CardInstance = await _hold("GB-13", KIND.INGREDIENT, 0)
	assert_eq(_screen._amount_step(held), {}, "no Ingredients: nothing to ask (the amount can only be 0)")
	ResourceRules.create(_screen.game, 0, KIND.INGREDIENT, 1)
	var one: Dictionary = _screen._amount_step(held)
	assert_eq([int(one["min"]), int(one["max"])], [0, 1], "one Ingredient: 0 or 1")
	ResourceRules.create(_screen.game, 0, KIND.INGREDIENT, 6)
	var many: Dictionary = _screen._amount_step(held)
	assert_eq([int(many["min"]), int(many["max"]), int(many["value"])], [0, 7, 7], "seven: 0 to 7, opening on 7")
	# Escoffina's X needs at least one
	var chef: CardInstance = GameFactory.add_to_field(_screen.game, 0, CardSet.card("G-33"))
	chef.just_arrived = false
	_screen._begin_ability(chef, _screen._usable_abilities(chef)[0])
	await get_tree().process_frame
	assert_not_null(_screen.amount_picker, "the X pop-up opens")
	assert_eq([_screen.amount_picker.low, _screen.amount_picker.high], [1, 7], "X: 1 to 7")
	assert_eq(_screen.amount_picker.preview_text(), "Create a 1/1 Golem token", "the preview of X = 1")
	_screen.amount_picker.set_amount(4)
	assert_eq(_screen.amount_picker.preview_text(), "Create a 4/4 Golem token")
	_screen.amount_picker.confirm()
	await _until(func() -> bool: return not _screen.busy and _screen.amount_picker == null, 6.0)
	assert_eq(_screen.game.players[0].count_resource(KIND.INGREDIENT), 3, "four of seven Ingredients were used")


func test_playing_sir_loin_asks_how_many_and_the_chosen_amount_is_what_happens() -> void:
	await _open_battle()
	var held: CardInstance = await _hold("GB-13", KIND.INGREDIENT, 5)
	var hp_before: int = _screen.game.players[1].hp
	_screen._try_play(held.uid)
	await get_tree().process_frame
	assert_not_null(_screen.amount_picker, "the pop-up opens before the card is played")
	assert_not_null(_screen.game.players[0].find_hand(held.uid), "the card is still in hand")
	assert_eq([_screen.amount_picker.low, _screen.amount_picker.high], [0, 5], "0 to 5")
	_screen.amount_picker.set_amount(2)
	assert_eq(_screen.amount_picker.preview_text(), "Deal 4 damage")
	_screen.amount_picker.confirm()
	await get_tree().process_frame
	assert_eq(_screen.mode, BattleScreen.Mode.TARGETING, "then the target is asked for")
	_screen._finish_targeting(Targets.player(1))
	await _until(func() -> bool: return not _screen.busy and _screen.game.players[0].find_hand(held.uid) == null, 6.0)
	assert_eq(_screen.game.players[0].count_resource(KIND.INGREDIENT), 3, "two of five used")
	assert_eq(_screen.game.players[1].hp, hp_before - 4, "2 damage each")
	assert_true(_screen.game.choice_requests.is_empty(), "nothing more is asked")
	var said: bool = false
	for line: String in _screen.battle_log.lines:
		said = said or (line.contains("You used 2 Ingredients for") and line.contains("Sir Loin") and line.contains("Deal 4 damage"))
	assert_true(said, "the battle log says the amount (%s)" % str(_screen.battle_log.lines.slice(-4)))


func test_cancel_takes_the_whole_play_back() -> void:
	await _open_battle()
	var held: CardInstance = await _hold("R-29", KIND.GARBAGE, 4)
	var ready_before: int = _screen.game.players[0].ready_infrastructure().size()
	_screen._try_play(held.uid)
	await get_tree().process_frame
	assert_not_null(_screen.amount_picker, "Mount Trashmore asks how many Garbage")
	SceneManager.pause_allowed = true
	get_viewport().push_input(_key(KEY_ESCAPE))
	await get_tree().process_frame
	await get_tree().process_frame
	assert_null(_screen.amount_picker, "Escape closed the pop-up")
	assert_false(SceneManager._pause_menu.visible, "and did not open the pause menu")
	assert_eq(_screen.mode, BattleScreen.Mode.MAIN, "back to the main phase")
	assert_not_null(_screen.game.players[0].find_hand(held.uid), "the card is back in hand")
	assert_eq(_screen.game.players[0].ready_infrastructure().size(), ready_before, "no energy was spent")
	assert_eq(_screen.game.players[0].count_resource(KIND.GARBAGE), 4, "no Garbage was used")
	assert_false(_screen._chain_active, "no choice is left half made")
	# the Cancel button does the same
	_screen._try_play(held.uid)
	await get_tree().process_frame
	(_screen.amount_picker.find_child("Cancel", true, false) as BaseButton).pressed.emit()
	await get_tree().process_frame
	assert_null(_screen.amount_picker)
	assert_not_null(_screen.game.players[0].find_hand(held.uid), "the card is back in hand again")
	assert_eq(_screen.game.players[0].count_resource(KIND.GARBAGE), 4)
	# and the card can still be played afterwards
	_screen._try_play(held.uid)
	await get_tree().process_frame
	_screen.amount_picker.set_amount(1)
	_screen.amount_picker.confirm()
	await _until(func() -> bool: return not _screen.busy and _screen.game.players[0].find_hand(held.uid) == null, 6.0)
	assert_eq(_screen.game.players[0].count_resource(KIND.GARBAGE), 3, "one Garbage used")
	var trashmore: CardInstance = _screen.game.find_permanent(held.uid)
	assert_eq(trashmore.buffs, 1, "one buff")


func test_a_controller_sets_the_amount_and_confirms_and_b_cancels() -> void:
	await _open_battle()
	var held: CardInstance = await _hold("R-29", KIND.GARBAGE, 4)
	InputDevice.set_kind(InputDevice.Kind.PAD)
	_screen._try_play(held.uid)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_not_null(_screen.amount_picker)
	assert_eq(PadFocus.top_root(get_tree()), _screen.amount_picker, "the pop-up holds the pad")
	assert_eq(_screen.amount_picker.value, 4)
	get_viewport().push_input(_pad(JOY_BUTTON_DPAD_LEFT))
	get_viewport().push_input(_pad(JOY_BUTTON_DPAD_LEFT))
	await get_tree().process_frame
	assert_eq(_screen.amount_picker.value, 2, "D-pad left twice: 4 to 2")
	get_viewport().push_input(_pad(JOY_BUTTON_DPAD_RIGHT))
	await get_tree().process_frame
	assert_eq(_screen.amount_picker.value, 3, "D-pad right: 3")
	get_viewport().push_input(_pad(JOY_BUTTON_B))
	await get_tree().process_frame
	await get_tree().process_frame
	assert_null(_screen.amount_picker, "B cancels")
	assert_not_null(_screen.game.players[0].find_hand(held.uid), "the card is back in hand")
	assert_eq(_screen.game.players[0].count_resource(KIND.GARBAGE), 4, "nothing was used")
	_screen._try_play(held.uid)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().push_input(_pad(JOY_BUTTON_DPAD_LEFT))
	await get_tree().process_frame
	get_viewport().push_input(_pad(JOY_BUTTON_A))
	await _until(func() -> bool: return not _screen.busy and _screen.game.players[0].find_hand(held.uid) == null, 6.0)
	assert_eq(_screen.game.players[0].count_resource(KIND.GARBAGE), 1, "A confirmed three of four")
	assert_eq(_screen.game.find_permanent(held.uid).buffs, 3, "three buffs")


func test_the_keyboard_changes_the_amount() -> void:
	var picker: AmountPicker = AmountPicker.make("Test", "How many?", 0, 4, 4, func(amount: int) -> String: return str(amount))
	add_child_autofree(picker)
	await get_tree().process_frame
	var got: Array[int] = []
	picker.confirmed.connect(func(amount: int) -> void: got.append(amount))
	get_viewport().push_input(_key(KEY_LEFT))
	get_viewport().push_input(_key(KEY_MINUS))
	await get_tree().process_frame
	assert_eq(picker.value, 2, "the left arrow and the - key")
	get_viewport().push_input(_key(KEY_RIGHT))
	await get_tree().process_frame
	assert_eq(picker.value, 3, "the right arrow")
	get_viewport().push_input(_key(KEY_HOME))
	await get_tree().process_frame
	assert_eq(picker.value, 0, "Home: the least")
	get_viewport().push_input(_key(KEY_END))
	get_viewport().push_input(_key(KEY_LEFT))
	get_viewport().push_input(_key(KEY_ENTER))
	await get_tree().process_frame
	assert_eq(got, [3] as Array[int], "Enter confirms the amount shown")


# ---- the effect follows the amount; "use all" takes all ----------------------------------------------------------------------------


func test_the_effect_scales_with_the_chosen_amount() -> void:
	for amount: int in [0, 1, 2, 3]:
		assert_eq(_run("GB-13", {"do": ["play OPP amount=%d" % amount, "= res me ingredient -%d" % amount, "= hp opp -%d" % (2 * amount)]}), [] as Array[String],
			"Sir Loin with %d" % amount)
		assert_eq(_run("R-29", {"do": ["play amount=%d" % amount, "= res me garbage -%d" % amount, "= buffs SELF %d" % amount]}), [] as Array[String],
			"Mount Trashmore with %d" % amount)
	assert_eq(_run("GB-13", {"do": ["play OPP amount=9", "= res me ingredient -3", "= hp opp -6"]}), [] as Array[String], "more than there are is all of them")


func test_a_use_all_card_spends_all_with_no_choice() -> void:
	# no card of the set says "use all your ..." today; a copy of Mount Trashmore written that way shows the second behaviour
	var all_in: CardData = _card("R-29").duplicate() as CardData
	all_in.id = "TEST-USE-ALL"
	all_in.rules_text = "Bulldoze.\n\nWhen this unit enters, use all your Garbage. Put a buff on it for each Garbage used."
	all_in.script_text = "kw bulldoze\nenter => use_all(garbage); buff(self,$used)"
	assert_true(AmountPolicy.spec(all_in).is_empty(), "a 'use all' card has no amount to choose: no pop-up")
	assert_false(KeywordInfo.chooses_amount(all_in.rules_text))
	var run: CardAudit.Run = CardAudit.board(0)
	run.game.interactive_choices[0] = true
	var held: CardInstance = GameFactory.add_to_hand(run.game, 0, all_in)
	assert_true(run.game.play_card(0, held.uid, 0, [] as Array[int], [] as Array[int], [] as Array[int], 1), "played (an amount given is ignored)")
	assert_true(run.game.choice_requests.is_empty(), "nothing is asked")
	assert_eq(run.game.players[0].count_resource(KIND.GARBAGE), 0, "all three Garbage were used")
	assert_eq(held.buffs, 3, "three buffs")


func test_entering_without_being_played_asks_the_player_and_zero_declines() -> void:
	var run: CardAudit.Run = CardAudit.board(0)
	run.game.interactive_choices[0] = true
	var trashmore: CardInstance = run.game.create_instance(_card("R-29"), 0)
	run.game.players[0].refuse_pile.append(trashmore)
	assert_true(run.game.reinstate_card(trashmore, 0), "Reinstated")
	assert_eq(run.game.choice_requests.size(), 1, "the game asks how many")
	var request: Dictionary = run.game.choice_requests[0]
	assert_eq(str(request["kind"]), "amount")
	assert_eq(request["options"] as Array[int], [0, 1, 2, 3] as Array[int], "0 to the three Garbage on the table")
	assert_true(run.game.resolve_choice(0, 0), "0 is an answer")
	assert_eq(run.game.players[0].count_resource(KIND.GARBAGE), 3, "nothing used")
	assert_eq(trashmore.buffs, 0, "no buff")


# ---- a seat that answers by itself ------------------------------------------------------------------------------------------------


func test_the_ai_usually_uses_all() -> void:
	assert_eq(_run("R-29", {"do": ["play", "= res me garbage -3", "= buffs SELF 3"]}, 1), [] as Array[String], "Mount Trashmore: all three")
	assert_eq(_run("GB-13", {"do": ["play OPP", "= res me ingredient -3", "= hp opp -6"]}, 1), [] as Array[String], "Sir Loin at the opponent: all three")


func test_the_ai_uses_no_more_than_kills_its_target() -> void:
	assert_eq(_run("GB-13", {"do": ["play E1", "= dead E1", "= res me ingredient -1"]}, 1), [] as Array[String], "a 2/2 needs one Ingredient")
	assert_eq(_run("GB-13", {"do": ["play E2", "= dead E2", "= res me ingredient -2"]}, 1), [] as Array[String], "a 3/3 needs two")


func test_the_ai_takes_exactly_what_finishes_the_opponent() -> void:
	assert_eq(_run("GB-13", {"setup": ["hp opp 3", "res me ingredient 6"], "do": ["play OPP", "= over", "= res me ingredient -2"]}, 1), [] as Array[String], "3 HP: two Ingredients")


func test_the_ai_keeps_back_what_a_card_it_can_still_use_needs() -> void:
	# Meatloaf Mold on the table ("use two Ingredients: create a 3/3 Golem", once a turn) wants two of the three Ingredients
	assert_eq(_run("GB-13", {"setup": ["field me card G-12 as MOLD"], "do": ["play OPP", "= res me ingredient -1", "= hp opp -2"]}, 1), [] as Array[String], "one used, two kept")
	var run: CardAudit.Run = CardAudit.board(1)
	assert_eq(AmountPolicy.reserve(run.game, 1, KIND.INGREDIENT), 0, "nothing on the table spends Ingredients: nothing kept")
	GameFactory.add_to_field(run.game, 1, _card("G-12"))
	assert_eq(AmountPolicy.reserve(run.game, 1, KIND.INGREDIENT), 2, "the Mold's two")
	assert_eq(AmountPolicy.reserve(run.game, 1, KIND.GARBAGE), 0, "it does not spend Garbage")
	assert_eq(AmountPolicy.reserve(run.game, 0, KIND.INGREDIENT), 0, "and nothing is kept on the other player's turn")


func test_auto_play_answers_a_waiting_amount_with_the_same_logic() -> void:
	var run: CardAudit.Run = CardAudit.board(0)
	run.game.interactive_choices[0] = true
	GameFactory.add_to_field(run.game, 0, _card("G-12"))
	var held: CardInstance = GameFactory.add_to_hand(run.game, 0, _card("GB-13"))
	assert_true(run.game.play_card(0, held.uid, Targets.player(1)), "played with no amount picked")
	assert_eq(str(run.game.choice_requests[0]["kind"]), "amount", "the game asks")
	assert_eq(run.game.auto_choice_answer(), 1, "the automatic answer keeps the Mold's two Ingredients")
