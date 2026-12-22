extends CardTestBase
## Dec 22, Part C: the words that float over a unit when it is granted a keyword name the keyword it was given. Baron Quadzilla's
## "Never Skip Leg Day" said "Flying" over units that got Bulldoze: both places that grant a keyword put the keyword in the
## event's `amount`, the board read `value`, which was always 0, and keyword 0 is Flying. So every grant said "Flying".
## Each test runs a real grant and checks the readout against the keyword the unit actually has afterwards.

const KW := CardEnums.Keyword


## The KEYWORD_GRANTED events from event number `from` on.
func _grants(game: GameState, from: int) -> Array[GameEvent]:
	var result: Array[GameEvent] = []
	for index: int in range(from, game.events.size()):
		if game.events[index].type == GameEvent.Type.KEYWORD_GRANTED:
			result.append(game.events[index])
	return result


## Every grant since `from` names a keyword its unit really has, and `unit` got exactly `expected` (by name, in any order).
func _check(game: GameState, from: int, unit: CardInstance, expected: Array[CardEnums.Keyword], what: String) -> void:
	var got: Array[String] = []
	for event: GameEvent in _grants(game, from):
		var card: CardInstance = game.find_card(event.card)
		assert_not_null(card, "%s: the event names a card" % what)
		if card == null:
			continue
		var words: String = KeywordInfo.grant_readout(event)
		assert_ne(words, "", "%s: a readout" % what)
		var named: int = -1
		for keyword: Variant in KeywordInfo.KEYWORD_TEXT.keys():
			if KeywordInfo.keyword_name(keyword as CardEnums.Keyword) == words:
				named = int(keyword)
		assert_true(named >= 0 and card.has_keyword(named as CardEnums.Keyword), "%s: the readout '%s' is a keyword the unit was given" % [what, words])
		if card == unit:
			got.append(words)
	var want: Array[String] = []
	for keyword: CardEnums.Keyword in expected:
		want.append(KeywordInfo.keyword_name(keyword))
		assert_true(game.unit_has_keyword(unit, keyword), "%s: the unit has %s" % [what, KeywordInfo.keyword_name(keyword)])
	got.sort()
	want.sort()
	assert_eq(got, want, "%s: the readouts over the unit" % what)


func test_every_keyword_reads_as_itself_until_the_end_of_the_turn_and_for_good() -> void:
	for keyword: CardEnums.Keyword in KW.values():
		for temporary: bool in [true, false]:
			var game: GameState = _game()
			var unit: CardInstance = _unit(game, 0, 2, 2)
			var from: int = game.events.size()
			game.grant_keyword(unit, keyword, temporary, "a test")
			_check(game, from, unit, [keyword] as Array[CardEnums.Keyword], "%s (%s)" % [KW.keys()[keyword], "turn" if temporary else "for good"])


func test_every_keyword_reads_as_itself_from_an_item() -> void:
	# the items' own way of granting a keyword (the Ward Sigil's), tried with every keyword
	var sigil: ItemData = ProgressionContent.items()["ward_sigil"] as ItemData
	assert_not_null(sigil)
	assert_eq(sigil.effect.op, CardEnums.EffectOp.GRANT_KEYWORD)
	for keyword: CardEnums.Keyword in KW.values():
		var game: GameState = _game()
		var unit: CardInstance = _unit(game, 0, 2, 2)
		var item: ItemData = sigil.duplicate(true) as ItemData
		item.effect.keyword = keyword
		var from: int = game.events.size()
		assert_true(game.use_item(0, item, unit.uid), "the item is used (%s)" % KW.keys()[keyword])
		_check(game, from, unit, [keyword] as Array[CardEnums.Keyword], "item, %s" % KW.keys()[keyword])


func test_the_ward_sigil_says_untouchable() -> void:
	var game: GameState = _game()
	var unit: CardInstance = _unit(game, 0, 2, 2)
	var from: int = game.events.size()
	assert_true(game.use_item(0, ProgressionContent.items()["ward_sigil"] as ItemData, unit.uid))
	_check(game, from, unit, [KW.UNTOUCHABLE] as Array[CardEnums.Keyword], "Ward Sigil")


func test_baron_quadzilla_says_bulldoze_not_flying() -> void:
	var game: GameState = _game()
	game.interactive_choices[0] = true
	var baron: CardInstance = _field(game, 0, "B-37")
	var first: CardInstance = _unit(game, 0, 2, 2)
	var second: CardInstance = _unit(game, 0, 1, 3)
	_give(game, 0, KIND.IRON, 1)
	var from: int = game.events.size()
	var guard: int = 0
	while game.phase != GameState.Phase.COMBAT and game.choice_requests.is_empty() and guard < 6:
		guard += 1
		game.advance_phase()
	assert_eq(game.choice_requests.size(), 1, "Never Skip Leg Day asks")
	assert_eq(str(game.choice_requests[0]["kind"]), "may")
	var action: GameAction = GameAction.make(GameAction.Type.CHOOSE, 0)
	action.target = 1
	assert_true(game.apply_action(action), "use the Iron")
	assert_eq(_count(game, 0, KIND.IRON), 0)
	for unit: CardInstance in [first, second]:
		_check(game, from, unit, [KW.BULLDOZE] as Array[CardEnums.Keyword], "Never Skip Leg Day")
	assert_eq(game.get_attack(first), 3, "+1/+0")
	for event: GameEvent in _grants(game, from):
		assert_ne(event.card, baron.uid, "other units only")
		assert_eq(KeywordInfo.grant_readout(event), "Bulldoze")
		assert_ne(KeywordInfo.grant_readout(event), "Flying")
	assert_eq(_grants(game, from).size(), 2)


func test_the_beefcake_alarm_clock_says_hustle_and_bulldoze() -> void:
	var heads: int = 0
	for seed_value: int in range(1, 25):
		var game: GameState = GameFactory.blank_game(seed_value)
		var unit: CardInstance = GameFactory.add_to_field(game, 0, GameFactory.vanilla(3, 3))
		var tool: CardInstance = GameFactory.add_to_field(game, 0, CardSet.card("B-22"))
		game.attach_tool(tool, unit)
		var from: int = game.events.size()
		while game.phase != GameState.Phase.COMBAT and not game.is_over():
			game.advance_phase()
		if unit.exhausted:
			assert_eq(_grants(game, from).size(), 0, "tails: nothing granted")
			continue
		heads += 1
		_check(game, from, unit, [KW.HUSTLE, KW.BULLDOZE] as Array[CardEnums.Keyword], "Alarm Clock, heads (seed %d)" % seed_value)
	assert_gt(heads, 2, "heads came up")


func test_the_pre_workout_canister_and_dry_scoop_say_hustle() -> void:
	var game: GameState = _game()
	_energy(game)
	var unit: CardInstance = _unit(game, 0, 2, 2)
	var canister: CardInstance = _field(game, 0, "B-17")
	var from: int = game.events.size()
	assert_true(_activate(game, canister, 0, [unit.uid] as Array[int]), "the Canister is used")
	_check(game, from, unit, [KW.HUSTLE] as Array[CardEnums.Keyword], "Pre-Workout Canister")
	var other: CardInstance = _unit(game, 0, 1, 1)
	from = game.events.size()
	_play(game, "B-20", [other.uid] as Array[int])
	_check(game, from, other, [KW.HUSTLE] as Array[CardEnums.Keyword], "Dry Scoop")


func test_stampede_says_bulldoze_over_every_unit() -> void:
	var game: GameState = _game()
	_energy(game)
	var units: Array[CardInstance] = [_unit(game, 0, 2, 2), _unit(game, 0, 1, 4), _unit(game, 0, 3, 1)]
	var from: int = game.events.size()
	_play(game, "BR-11")
	for unit: CardInstance in units:
		_check(game, from, unit, [KW.BULLDOZE] as Array[CardEnums.Keyword], "Stampede")
	assert_eq(_grants(game, from).size(), 3)


func test_ghost_pepper_says_flying() -> void:
	var game: GameState = _game()
	_energy(game)
	var unit: CardInstance = _unit(game, 0, 2, 2)
	var pepper: CardInstance = _field(game, 0, "GN-04")
	var from: int = game.events.size()
	assert_true(_activate(game, pepper, 0, [unit.uid] as Array[int]), "the Pepper is used")
	_check(game, from, unit, [KW.FLYING] as Array[CardEnums.Keyword], "Ghost Pepper")


func test_shredded_spectre_says_elusive() -> void:
	var game: GameState = _game()
	_energy(game)
	var spectre: CardInstance = _field(game, 0, "NB-01")
	var friend: CardInstance = _unit(game, 0, 2, 2)
	_give(game, 0, KIND.IRON, 1)
	var from: int = game.events.size()
	assert_true(game.use_resource(0, KIND.IRON, friend.uid), "an Iron is used")
	_check(game, from, spectre, [KW.ELUSIVE] as Array[CardEnums.Keyword], "Shredded Spectre")


func test_swat_says_swat() -> void:
	# no card in the set hands out Swat today (the scan below says which keywords cards do hand out); the grant itself is checked
	var game: GameState = _game()
	var unit: CardInstance = _unit(game, 0, 2, 2)
	var from: int = game.events.size()
	game.grant_keyword(unit, KW.SWAT, true, "a test")
	_check(game, from, unit, [KW.SWAT] as Array[CardEnums.Keyword], "Swat")
	assert_eq(KeywordInfo.grant_readout(_grants(game, from)[0]), "Swat")


func test_every_keyword_a_card_script_grants_is_a_real_keyword_with_a_name() -> void:
	CardSet.load_all()
	var pattern: RegEx = RegEx.new()
	pattern.compile("kw_grant\\((?:[^(),]|\\([^()]*\\))*,\\s*([a-z_0-9]+)")
	var seen: Dictionary = {}
	var cards: int = 0
	for card: CardData in CardSet.all_cards():
		var found: Array[RegExMatch] = pattern.search_all(card.script_text)
		if found.is_empty():
			continue
		cards += 1
		for hit: RegExMatch in found:
			var word: String = hit.get_string(1)
			var keyword: int = ScriptParser.keyword_from_word(word)
			assert_true(keyword >= 0, "%s grants '%s', a real keyword" % [card.id, word])
			if keyword < 0:
				continue
			seen[keyword] = true
			var event: GameEvent = GameEvent.new()
			event.type = GameEvent.Type.KEYWORD_GRANTED
			event.value = keyword
			assert_eq(KeywordInfo.grant_readout(event), KeywordInfo.keyword_name(keyword as CardEnums.Keyword), card.id)
			assert_true(card.rules_text.contains(KeywordInfo.keyword_name(keyword as CardEnums.Keyword)), "%s: its text names %s" % [card.id, KeywordInfo.keyword_name(keyword as CardEnums.Keyword)])
	assert_gt(cards, 15, "the scan found the granting cards (%d)" % cards)
	for keyword: CardEnums.Keyword in [KW.HUSTLE, KW.BULLDOZE, KW.FLYING, KW.ELUSIVE]:
		assert_true(seen.has(int(keyword)), "a card grants %s" % KeywordInfo.keyword_name(keyword))


func test_the_readout_is_empty_for_anything_that_is_not_a_grant() -> void:
	var event: GameEvent = GameEvent.new()
	event.type = GameEvent.Type.STATS_CHANGED
	assert_eq(KeywordInfo.grant_readout(event), "")
	event.type = GameEvent.Type.KEYWORD_GRANTED
	event.value = 999
	assert_eq(KeywordInfo.grant_readout(event), "")
	assert_eq(KeywordInfo.grant_readout(null), "")


func test_the_board_shows_the_readout_of_the_event() -> void:
	var board: String = FileAccess.get_file_as_string("res://ui/battle/battle_board.gd")
	assert_true(board.contains("KeywordInfo.grant_readout(event)"), "the board floats the event's own keyword")
	assert_false(board.contains("keyword_name(event.value"), "and no longer reads the number itself")
