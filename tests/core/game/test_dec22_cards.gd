extends CardTestBase
## Dec 22, Part B: five card changes from the owner.
##   GB-07  Bulking Program          no once-per-turn limit: every Ingredient used puts a buff on a unit you control
##   GRB-03 County Fairgrounds       one of each at the start of your turn (an Ingredient, a Garbage and an Iron)
##   NBR-06 Apocalypse Drill         the new name of "Zombie Apocalypse Drill" (same id, effect and art)
##   NBR-03 Demolition Permit        destroys a unit, a Wonder or a Tool
##   GRN-05 The Great Compost Cycle  costs 1(G)(R)(N), one less

const P := Affinity.Type


func before_each() -> void:
	CardSet.load_all()
	Session.save_enabled = false
	Session.new_game()


func after_all() -> void:
	Session.save_enabled = false
	Session.new_game()


func _buffs(units: Array[CardInstance]) -> int:
	var total: int = 0
	for unit: CardInstance in units:
		total += unit.buffs
	return total


func _answer(game: GameState, answer: int) -> bool:
	var action: GameAction = GameAction.make(GameAction.Type.CHOOSE, 0)
	action.target = answer
	return game.apply_action(action)


# ---- Bulking Program (GB-07) --------------------------------------------------------------------------------------------------------


func test_bulking_program_text_and_cost() -> void:
	var card: CardData = CardSet.card("GB-07")
	assert_eq(card.display_name, "Bulking Program")
	assert_eq(card.rules_text, "Whenever you use an Ingredient, put a buff on target unit you control.")
	assert_false(card.rules_text.contains("once"), "the once-per-turn limit is gone")
	assert_false(card.script_text.contains("once"), card.script_text)
	assert_eq(card.generic_cost, 2)
	assert_eq(card.colored_pips.size(), 2)
	for ability: CardAbility in ScriptCache.abilities(card):
		assert_false(ability.once, "no ability of it is once per turn")


func test_bulking_program_buffs_for_every_ingredient_in_a_turn() -> void:
	var game: GameState = _game()
	_field(game, 0, "GB-07")
	var units: Array[CardInstance] = [_unit(game, 0, 2, 2)]
	_give(game, 0, KIND.INGREDIENT, 4)
	for used: int in range(1, 4):
		assert_true(ResourceRules.use(game, 0, KIND.INGREDIENT, 1))
		assert_eq(_buffs(units), used, "Ingredient %d of the turn gives a buff too" % used)
	assert_eq(game.get_attack(units[0]), 5, "three buffs: +3/+3")
	assert_eq(game.get_defense(units[0]), 5)


func test_bulking_program_several_ingredients_at_once_each_give_a_buff() -> void:
	var game: GameState = _game()
	_field(game, 0, "GB-07")
	var units: Array[CardInstance] = [_unit(game, 0, 2, 2), _unit(game, 0, 1, 1)]
	_give(game, 0, KIND.INGREDIENT, 5)
	assert_true(ResourceRules.use(game, 0, KIND.INGREDIENT, 3), "three Ingredients for one cost")
	assert_eq(_buffs(units), 3, "one buff for each")
	assert_eq(_count(game, 0, KIND.INGREDIENT), 2)
	assert_true(ResourceRules.use(game, 0, KIND.INGREDIENT, 2))
	assert_eq(_buffs(units), 5)
	# nothing is left to use: it stops
	assert_eq(_count(game, 0, KIND.INGREDIENT), 0)
	assert_false(ResourceRules.use(game, 0, KIND.INGREDIENT, 1), "no Ingredient, no use")
	var events: int = game.events.size()
	GameFactory.pass_turn(game)
	GameFactory.pass_turn(game)
	assert_eq(_buffs(units), 5, "and no buff comes from nowhere on later turns")
	assert_gt(game.events.size(), events)


func test_bulking_program_only_counts_your_own_ingredients_and_only_ingredients() -> void:
	var game: GameState = _game()
	_field(game, 0, "GB-07")
	var units: Array[CardInstance] = [_unit(game, 0, 2, 2)]
	_give(game, 1, KIND.INGREDIENT, 2)
	_give(game, 0, KIND.GARBAGE, 2)
	assert_true(ResourceRules.use(game, 1, KIND.INGREDIENT, 2))
	assert_true(ResourceRules.use(game, 0, KIND.GARBAGE, 2))
	assert_eq(_buffs(units), 0)


func test_two_bulking_programs_each_answer_every_ingredient() -> void:
	var game: GameState = _game()
	_field(game, 0, "GB-07")
	_field(game, 0, "GB-07")
	var units: Array[CardInstance] = [_unit(game, 0, 2, 2)]
	_give(game, 0, KIND.INGREDIENT, 3)
	assert_true(ResourceRules.use(game, 0, KIND.INGREDIENT, 3))
	assert_eq(_buffs(units), 6, "two Programs, three Ingredients")


func test_bulking_program_with_no_unit_does_nothing_and_does_not_wait() -> void:
	var game: GameState = _game()
	game.interactive_choices[0] = true
	_field(game, 0, "GB-07")
	_give(game, 0, KIND.INGREDIENT, 2)
	assert_true(ResourceRules.use(game, 0, KIND.INGREDIENT, 2))
	assert_true(game.choice_requests.is_empty(), "nothing to choose")
	assert_eq(_count(game, 0, KIND.INGREDIENT), 0)


func test_the_player_chooses_the_unit_for_each_ingredient() -> void:
	var game: GameState = _game()
	game.interactive_choices[0] = true
	_field(game, 0, "GB-07")
	var first: CardInstance = _unit(game, 0, 2, 2)
	var second: CardInstance = _unit(game, 0, 1, 1)
	_give(game, 0, KIND.INGREDIENT, 2)
	assert_true(ResourceRules.use(game, 0, KIND.INGREDIENT, 2))
	var asked: int = 0
	var guard: int = 0
	while not game.choice_requests.is_empty() and guard < 6:
		guard += 1
		asked += 1
		assert_eq(str(game.choice_requests[0]["kind"]), "pick")
		assert_true(_answer(game, first.uid if asked == 1 else second.uid))
	assert_eq(asked, 2, "one choice for each Ingredient")
	assert_eq(first.buffs, 1)
	assert_eq(second.buffs, 1)
	assert_true(game.choice_requests.is_empty(), "and then it is over")


func test_nothing_can_feed_bulking_program_for_ever() -> void:
	# A loop would need an Ingredient to be used by a trigger (no player paying for it). No card does that: every use of an
	# Ingredient is a cost a player pays or a play's own effect. If a card ever does, this test names it.
	var offenders: Array[String] = []
	for card: CardData in CardSet.all_cards():
		for ability: CardAbility in ScriptCache.abilities(card):
			if ability.kind != CardAbility.Kind.WHEN and ability.kind != CardAbility.Kind.TRAP:
				continue
			for fx_name: String in _fx_names(ability):
				if ability.event == "resource_used" and fx_name in ["use", "use_any", "use_all"]:
					offenders.append(card.id)
	assert_eq(offenders, [] as Array[String], "no card uses a resource in answer to a resource being used")
	# and in play: three Programs, many Ingredients, one cost - it ends, with exactly one buff per Program per Ingredient
	var game: GameState = _game()
	for index: int in range(3):
		_field(game, 0, "GB-07")
	var units: Array[CardInstance] = [_unit(game, 0, 2, 2), _unit(game, 0, 1, 1), _unit(game, 0, 3, 3)]
	_give(game, 0, KIND.INGREDIENT, 12)
	var before: int = game.events.size()
	assert_true(ResourceRules.use(game, 0, KIND.INGREDIENT, 12))
	assert_eq(_buffs(units), 36)
	assert_eq(_count(game, 0, KIND.INGREDIENT), 0, "it stops with no Ingredients left")
	assert_lt(game.events.size() - before, 400, "a bounded number of events")
	assert_false(game.is_over())


func _fx_names(ability: CardAbility) -> Array[String]:
	var names: Array[String] = []
	_collect(ability.effects, names)
	return names


func _collect(block: Variant, names: Array[String]) -> void:
	if block is CardAbility.FxBlock:
		for fx: CardAbility.Fx in (block as CardAbility.FxBlock).effects:
			_collect(fx, names)
	elif block is CardAbility.Fx:
		var fx: CardAbility.Fx = block as CardAbility.Fx
		names.append(fx.name)
		for arg: Variant in fx.args:
			_collect(arg, names)
	elif block is Array:
		for item: Variant in block as Array:
			_collect(item, names)


# ---- County Fairgrounds (GRB-03) ----------------------------------------------------------------------------------------------------


func test_county_fairgrounds_text() -> void:
	var card: CardData = CardSet.card("GRB-03")
	assert_eq(card.rules_text, "At the start of your turn, create an Ingredient, a Garbage, and an Iron.")
	assert_false(card.script_text.contains("choose"), card.script_text)
	assert_eq(card.generic_cost, 1, "the cost stays 1(G)(R)(B)")
	assert_eq(card.colored_pips.size(), 3)


func test_county_fairgrounds_makes_one_of_each_at_the_start_of_your_turn() -> void:
	var game: GameState = _game()
	game.interactive_choices[0] = true
	_field(game, 0, "GRB-03")
	_until_turn_of(game, 0)
	assert_true(game.choice_requests.is_empty(), "nothing to choose any more")
	assert_eq(_count(game, 0, KIND.INGREDIENT), 1)
	assert_eq(_count(game, 0, KIND.GARBAGE), 1)
	assert_eq(_count(game, 0, KIND.IRON), 1)
	for kind: ResourceKind.Kind in [KIND.INGREDIENT, KIND.GARBAGE, KIND.IRON]:
		assert_eq(_count(game, 1, kind), 0, "nothing for the opponent")
	_until_turn_of(game, 0)
	assert_eq(_count(game, 0, KIND.INGREDIENT), 2, "and again next turn")
	assert_eq(_count(game, 0, KIND.GARBAGE), 2)
	assert_eq(_count(game, 0, KIND.IRON), 2)


func test_county_fairgrounds_does_nothing_on_the_opponents_turn() -> void:
	var game: GameState = _game()
	_field(game, 0, "GRB-03")
	GameFactory.pass_turn(game)
	assert_eq(game.active, 1)
	assert_eq(_count(game, 0, KIND.INGREDIENT) + _count(game, 0, KIND.GARBAGE) + _count(game, 0, KIND.IRON), 0)


# ---- Apocalypse Drill (NBR-06) ------------------------------------------------------------------------------------------------------


func test_the_drill_has_its_new_name_everywhere_a_name_comes_from() -> void:
	var card: CardData = CardSet.card("NBR-06")
	assert_eq(card.display_name, "Apocalypse Drill")
	assert_eq(card.id, "NBR-06", "the id stays")
	assert_eq(card.rules_text, "When an opposing unit attacks, create three 1/1 Zombie Temp tokens and three 1/1 Rat tokens.", "the effect stays")
	assert_eq(card.generic_cost, 2)
	assert_eq(card.type, CardEnums.CardType.TRAP)
	assert_true(ResourceLoader.exists("res://assets/art/cards/NBR-06.webp"), "the art stays")
	for other: CardData in CardSet.all_cards():
		assert_false(other.display_name.contains("Zombie Apocalypse"), "%s: no card carries the old name" % other.id)
		assert_false(other.rules_text.contains("Zombie Apocalypse Drill"), "%s: no text names it the old way" % other.id)
	assert_eq(Session.card_by_id("NBR-06").display_name, "Apocalypse Drill", "the codex and the collection read the same card")
	# the game's own data and words: decks, dialogue, quests, packs, the card list
	for path: String in ["res://data/source/card_list.csv", "res://data/scripts/cards_multi.txt", "res://data/arena/deck_puzzles.json"]:
		assert_false(FileAccess.get_file_as_string(path).contains("Zombie Apocalypse Drill"), path)


func test_the_drill_still_springs_and_the_readout_says_its_new_name() -> void:
	var game: GameState = _game()
	_energy(game, 1)
	var trap: CardInstance = game.create_instance(CardSet.card("NBR-06"), 1)
	trap.face_down = true
	game.players[1].traps.append(trap)
	var attacker: CardInstance = _unit(game, 0, 2, 2)
	while game.phase != GameState.Phase.COMBAT and not game.is_over():
		game.advance_phase()
	assert_true(game.declare_attackers([attacker.uid] as Array[int]), "the attack is declared")
	assert_eq(_on_field(game, 1, "T-10").size(), 3, "three Zombie Temps")
	assert_eq(_on_field(game, 1, "T-02").size(), 3, "three Rats")
	var sprang: GameEvent = null
	for event: GameEvent in game.events:
		if event.type == GameEvent.Type.TRAP_TRIGGERED:
			sprang = event
	assert_not_null(sprang, "the trap sprang")
	var log: BattleLog = BattleLog.new()
	add_child_autofree(log)
	log.setup(game, "Foe", {})
	var line: String = log.describe(sprang)
	assert_true(line.contains("Apocalypse Drill"), line)
	assert_false(line.contains("Zombie Apocalypse"), line)


func test_a_save_keeps_its_drills_under_the_new_name() -> void:
	# saves hold card ids, never names: copies, the deck in use and saved decks come back, named the new way
	var drill: CardData = CardSet.card("NBR-06")
	Session.ensure_game()
	Session.add_cards([drill, drill] as Array[CardData])
	Session.deck.cards.append(drill)
	var owned: int = Session.profile.owned_copies("NBR-06")
	assert_gt(owned, 0)
	var saved: Dictionary = Session.to_dict()
	var text: String = JSON.stringify(saved)
	assert_true(text.contains("NBR-06"), "the save stores the id")
	assert_false(text.contains("Apocalypse Drill"), "and never the name, old or new")
	# the same save as an older build wrote it (the id is all there is of the card)
	Session.new_game()
	assert_true(Session.from_dict(JSON.parse_string(text) as Dictionary), "the save loads")
	assert_eq(Session.profile.owned_copies("NBR-06"), owned, "the owned copies are kept")
	var in_deck: int = 0
	for card: CardData in Session.deck.cards:
		if card.id == "NBR-06":
			in_deck += 1
			assert_eq(card.display_name, "Apocalypse Drill")
	assert_eq(in_deck, 1, "the deck still holds it")


# ---- Demolition Permit (NBR-03) -----------------------------------------------------------------------------------------------------


func _permit_game() -> GameState:
	var game: GameState = _game()
	_energy(game, 0)
	_energy(game, 1)
	return game


func test_demolition_permit_text() -> void:
	var card: CardData = CardSet.card("NBR-03")
	assert_eq(card.rules_text, "Destroy target unit, Wonder or Tool. Its controller creates a Garbage. You create an Iron and a Red Tape.")
	assert_eq(card.generic_cost, 2, "the cost stays 2(N)(B)(R)")
	assert_eq(card.colored_pips.size(), 3)


func test_demolition_permit_can_target_units_wonders_and_tools_and_nothing_else() -> void:
	var game: GameState = _permit_game()
	var foe_unit: CardInstance = _unit(game, 1, 4, 4)
	var my_unit: CardInstance = _unit(game, 0, 1, 1)
	var foe_wonder: CardInstance = _field(game, 1, "GRB-03")
	var my_wonder: CardInstance = _field(game, 0, "GB-07")
	var foe_tool: CardInstance = _field(game, 1, "B-18")
	game.attach_tool(foe_tool, foe_unit)
	var loose_tool: CardInstance = _field(game, 1, "B-17")
	_give(game, 1, KIND.GARBAGE, 1)
	var trap: CardInstance = game.create_instance(CardSet.card("NBR-06"), 1)
	trap.face_down = true
	game.players[1].traps.append(trap)
	var permit: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card("NBR-03"))
	var targets: Array[int] = game.legal_play_targets(0, permit.uid, 0)
	for card: CardInstance in [foe_unit, my_unit, foe_wonder, my_wonder, foe_tool, loose_tool]:
		assert_true(targets.has(card.uid), "%s can be targeted" % card.data.display_name)
	assert_false(targets.has(trap.uid), "a set trap cannot")
	for infra: CardInstance in game.players[1].infrastructure:
		assert_false(targets.has(infra.uid), "Infrastructure cannot")
	for resource: CardInstance in game.players[1].resources:
		assert_false(targets.has(resource.uid), "a resource cannot")
	assert_eq(targets.size(), 6)


func test_demolition_permit_on_a_unit_works_as_before() -> void:
	var game: GameState = _permit_game()
	var foe: CardInstance = _unit(game, 1, 4, 4)
	_play(game, "NBR-03", [foe.uid] as Array[int])
	assert_false(game.players[1].field.has(foe))
	assert_true(game.players[1].refuse_pile.has(foe), "the unit is in its owner's Refuse Pile")
	assert_eq(_count(game, 1, KIND.GARBAGE), 1, "its controller creates a Garbage")
	assert_eq(_count(game, 0, KIND.GARBAGE), 0)
	assert_eq(_count(game, 0, KIND.IRON), 1)
	assert_eq(_count(game, 0, KIND.RED_TAPE), 1)
	assert_true(_refuse_ids(game, 0).has("NBR-03"), "the Permit itself is in my Refuse Pile")


func test_demolition_permit_destroys_a_wonder() -> void:
	var game: GameState = _permit_game()
	var wonder: CardInstance = _field(game, 1, "GRB-03")
	_play(game, "NBR-03", [wonder.uid] as Array[int])
	assert_false(game.players[1].field.has(wonder), "the Wonder left the field")
	assert_true(game.players[1].refuse_pile.has(wonder), "and lies in its owner's Refuse Pile")
	assert_eq(_count(game, 1, KIND.GARBAGE), 1, "the Wonder's controller creates a Garbage")
	assert_eq(_count(game, 0, KIND.IRON), 1)
	assert_eq(_count(game, 0, KIND.RED_TAPE), 1)
	# the Wonder no longer works
	_until_turn_of(game, 1)
	assert_eq(_count(game, 1, KIND.INGREDIENT), 0, "County Fairgrounds is gone: nothing at the start of its owner's turn")
	assert_eq(_count(game, 1, KIND.GARBAGE), 1)


func test_demolition_permit_destroys_an_attached_tool_and_the_unit_stays() -> void:
	var game: GameState = _permit_game()
	var unit: CardInstance = _unit(game, 1, 2, 2)
	var tool: CardInstance = _field(game, 1, "B-18")
	assert_true(game.attach_tool(tool, unit))
	assert_eq(game.get_attack(unit), 4, "the Sledgehammer: +2/+1")
	_play(game, "NBR-03", [tool.uid] as Array[int])
	assert_false(game.players[1].field.has(tool))
	assert_true(game.players[1].refuse_pile.has(tool), "the Tool is in its owner's Refuse Pile")
	assert_true(game.players[1].field.has(unit), "the unit it was on stays")
	assert_eq(game.get_attack(unit), 2, "without the Tool's bonus")
	assert_eq(game.get_defense(unit), 2)
	assert_eq(_count(game, 1, KIND.GARBAGE), 1)
	assert_eq(_count(game, 0, KIND.IRON), 1)
	assert_eq(_count(game, 0, KIND.RED_TAPE), 1)


func test_demolition_permit_on_my_own_card_gives_me_the_garbage() -> void:
	var game: GameState = _permit_game()
	var mine: CardInstance = _field(game, 0, "B-17")
	_play(game, "NBR-03", [mine.uid] as Array[int])
	assert_true(game.players[0].refuse_pile.has(mine))
	assert_eq(_count(game, 0, KIND.GARBAGE), 1, "I controlled it: I create the Garbage")
	assert_eq(_count(game, 1, KIND.GARBAGE), 0)
	assert_eq(_count(game, 0, KIND.IRON), 1)
	assert_eq(_count(game, 0, KIND.RED_TAPE), 1)


func test_demolition_permit_on_a_token_leaves_no_card_behind() -> void:
	var game: GameState = _permit_game()
	var token: CardInstance = GameFactory.add_to_field(game, 1, CardSet.card("T-02"))
	_play(game, "NBR-03", [token.uid] as Array[int])
	assert_false(game.players[1].field.has(token))
	assert_false(game.players[1].refuse_pile.has(token), "a token goes nowhere")
	assert_eq(_count(game, 1, KIND.GARBAGE), 1)


func test_demolition_permit_cannot_be_played_with_nothing_to_destroy() -> void:
	var game: GameState = _permit_game()
	var permit: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card("NBR-03"))
	assert_true(game.legal_play_targets(0, permit.uid, 0).is_empty())
	assert_false(game.play_card(0, permit.uid), "no target, no play")
	assert_eq(_count(game, 0, KIND.IRON), 0)


func _ai_play(game: GameState) -> GameAction:
	var ai: AIPlayer = AIPlayer.new(AIPersonality.balanced())
	var guard: int = 0
	while guard < 6:
		guard += 1
		var action: GameAction = ai.choose_action(game)
		if action == null or action.type == GameAction.Type.PLAY:
			return action
		if action.type == GameAction.Type.PASS or not game.apply_action(action):
			return action
	return null


func test_the_ai_spends_the_permit_on_a_wonder_or_a_tool_when_that_is_what_there_is() -> void:
	# a foe with no unit but a working Wonder: the Permit is worth playing on it
	var game: GameState = _permit_game()
	var wonder: CardInstance = _field(game, 1, "GRB-03")
	GameFactory.add_to_hand(game, 0, CardSet.card("NBR-03"))
	var action: GameAction = _ai_play(game)
	assert_not_null(action)
	if action != null:
		assert_eq(action.type, GameAction.Type.PLAY, "the AI plays the Permit")
		assert_eq(action.target, wonder.uid, "on the Wonder")
	# and a Tool on a unit, with no better target
	game = _permit_game()
	var tool: CardInstance = _field(game, 1, "B-18")
	GameFactory.add_to_hand(game, 0, CardSet.card("NBR-03"))
	action = _ai_play(game)
	assert_not_null(action)
	if action != null:
		assert_eq(action.type, GameAction.Type.PLAY)
		assert_eq(action.target, tool.uid, "on the Tool")


func test_the_ai_still_prefers_the_big_unit_and_never_its_own_cards() -> void:
	var game: GameState = _permit_game()
	var big: CardInstance = _unit(game, 1, 6, 6)
	_field(game, 1, "B-17")
	_field(game, 0, "GB-07")
	_unit(game, 0, 2, 2)
	GameFactory.add_to_hand(game, 0, CardSet.card("NBR-03"))
	var action: GameAction = _ai_play(game)
	assert_not_null(action)
	if action != null:
		assert_eq(action.type, GameAction.Type.PLAY)
		assert_eq(action.target, big.uid, "the 6/6, not the loose Tool and not its own Wonder")


# ---- The Great Compost Cycle (GRN-05) -----------------------------------------------------------------------------------------------


func test_the_great_compost_cycle_costs_one_less() -> void:
	var card: CardData = CardSet.card("GRN-05")
	assert_eq(card.generic_cost, 1, "1(G)(R)(N)")
	var pips: Array[int] = []
	pips.assign(card.colored_pips)
	pips.sort()
	assert_eq(pips, [int(P.GOURMAND), int(P.REFUSEMANCER), int(P.NECROCRAT)] as Array[int], "one pip each of Gourmand, Refusemancer and Necrocrat")
	assert_eq(card.generic_cost + card.colored_pips.size(), 4, "four energy in all (it was five)")
	assert_eq(card.rules_text, "At the end of your turn, Bury 1. If a unit card was buried this way, create a Garbage, an Ingredient, and a Red Tape.", "the text stays")


func test_the_great_compost_cycle_is_playable_with_four_energy_and_still_works() -> void:
	var game: GameState = _game()
	for path: Affinity.Type in [P.GOURMAND, P.REFUSEMANCER, P.NECROCRAT]:
		GameFactory.add_infrastructure_cards(game, 0, 1, path)
	var cycle: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card("GRN-05"))
	assert_false(game.can_play_card(0, cycle.uid), "three energy is not enough")
	GameFactory.add_infrastructure_cards(game, 0, 1, P.GOURMAND)
	assert_true(game.can_play_card(0, cycle.uid), "four is")
	assert_true(game.play_card(0, cycle.uid))
	# a unit card on top of the deck is buried at the end of the turn
	var top: CardInstance = game.create_instance(GameFactory.vanilla(2, 2), 0)
	game.players[0].deck.push_back(top)  # the top of the deck is the end of the array
	GameFactory.pass_turn(game)
	if game.players[0].refuse_pile.has(top):
		assert_eq(_count(game, 0, KIND.GARBAGE), 1)
		assert_eq(_count(game, 0, KIND.INGREDIENT), 1)
		assert_eq(_count(game, 0, KIND.RED_TAPE), 1)
	else:
		fail_test("the top card of the deck was not buried")
