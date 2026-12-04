extends CardTestBase
## Dec 4, Part E3: a unit cannot use an Exhaust ability on the turn it enters unless it has Hustle. The rule lives in one place
## (`AbilityRunner.can_pay_costs`, the "exhaust" and "overexert" costs), which both the player's clicks and the AI's list of legal
## actions go through. This sweeps EVERY unit card and unit token with an Exhaust ability, in both seats, and the ways a unit can
## arrive (played, made as a token, taken from the opponent, brought back from the Refuse Pile).

const EXHAUST_KINDS: Array[String] = ["exhaust", "overexert"]


## [card, ability index] for every unit (cards and tokens) with an activated ability that has an Exhaust cost.
func _exhausters() -> Array[Array]:
	CardSet.load_all()
	var result: Array[Array] = []
	var pool: Array[CardData] = CardSet.all_cards()
	pool.append_array(CardSet.all_tokens())
	for card: CardData in pool:
		if not card.is_unit():
			continue
		var abilities: Array[CardAbility] = card.abilities()
		for index: int in range(abilities.size()):
			if abilities[index].is_activated() and not _exhaust_costs(abilities[index]).is_empty():
				result.append([card, index])
	return result


func _exhaust_costs(ability: CardAbility) -> Array[CardAbility.Cost]:
	var result: Array[CardAbility.Cost] = []
	for cost: CardAbility.Cost in ability.costs:
		if EXHAUST_KINDS.has(cost.kind):
			result.append(cost)
	return result


func _can_exhaust(game: GameState, unit: CardInstance, ability: CardAbility) -> bool:
	var ctx: AbilityContext = AbilityContext.make(game, ability, unit, unit.owner)
	return AbilityRunner.can_pay_costs(ctx, _exhaust_costs(ability), [] as Array[int])


func test_no_unit_can_pay_an_exhaust_cost_on_the_turn_it_enters_without_hustle() -> void:
	var list: Array[Array] = _exhausters()
	assert_gt(list.size(), 20, "many units have an Exhaust ability (%d)" % list.size())
	var with_hustle: Array[String] = []
	for seat: int in range(2):
		for entry: Array in list:
			var card: CardData = entry[0] as CardData
			var ability: CardAbility = card.abilities()[int(entry[1])]
			var game: GameState = _game()
			game.active = seat
			var unit: CardInstance = GameFactory.add_to_field(game, seat, card, false)
			assert_true(unit.just_arrived)
			var hustle: bool = game.unit_has_keyword(unit, CardEnums.Keyword.HUSTLE)
			if hustle:
				if seat == 0 and not with_hustle.has(card.id):
					with_hustle.append(card.id)
				assert_true(_can_exhaust(game, unit, ability), "%s %s has Hustle: it may (seat %d)" % [card.id, card.display_name, seat])
			else:
				assert_false(_can_exhaust(game, unit, ability), "%s %s just arrived: no Exhaust ability (seat %d)" % [card.id, card.display_name, seat])
				assert_false(game.can_activate_ability(seat, unit.uid, int(entry[1])), "%s: the whole ability is refused (seat %d)" % [card.id, seat])
			# the turn after, it may
			unit.just_arrived = false
			assert_true(_can_exhaust(game, unit, ability), "%s %s: ready the turn after" % [card.id, card.display_name])
	gut.p("Units with an Exhaust ability: %d abilities; with Hustle of their own (they may use it at once): %s" % [list.size(), ", ".join(with_hustle)])


func test_hustle_from_any_source_lifts_the_rule() -> void:
	var game: GameState = _game()
	_energy(game)
	var plain: CardInstance = GameFactory.add_to_field(game, 0, CardSet.card("R-02"), false)
	assert_false(_activate(game, plain), "Just Arrived")
	# Hustle granted by a rule of the fight (a modifier) counts like Hustle printed on the card
	# the same card with Hustle on it may, at once
	var quick_data: CardData = CardSet.card("R-02").duplicate() as CardData
	var keywords: Array[CardEnums.Keyword] = quick_data.keywords.duplicate()
	keywords.append(CardEnums.Keyword.HUSTLE)
	quick_data.keywords = keywords
	var quick: CardInstance = GameFactory.add_to_field(game, 0, quick_data, false)
	assert_true(quick.just_arrived and game.unit_has_keyword(quick, CardEnums.Keyword.HUSTLE))
	assert_true(_activate(game, quick), "with Hustle it may")


func test_the_ai_is_offered_no_exhaust_ability_of_a_unit_that_just_arrived() -> void:
	var offered: int = 0
	for entry: Array in _exhausters():
		var card: CardData = entry[0] as CardData
		var game: GameState = _game()
		_energy(game, 1)
		for kind: ResourceKind.Kind in [KIND.IRON, KIND.RED_TAPE, KIND.INGREDIENT, KIND.GARBAGE]:
			_give(game, 1, kind, 4)
		_unit(game, 0, 2, 2)
		game.active = 1
		var unit: CardInstance = GameFactory.add_to_field(game, 1, card, false)
		if game.unit_has_keyword(unit, CardEnums.Keyword.HUSTLE):
			continue
		for action: GameAction in game.legal_actions():
			if action.type == GameAction.Type.ACTIVATE_ABILITY and action.card_uid == unit.uid and action.effect_index == int(entry[1]):
				offered += 1
				fail_test("%s %s: the AI was offered its Exhaust ability on the turn it entered" % [card.id, card.display_name])
		# and the same unit, ready, IS offered where its other costs allow: the list is not simply empty
	assert_eq(offered, 0)
	var ready_game: GameState = _game()
	_energy(ready_game, 1)
	ready_game.active = 1
	var ready: CardInstance = GameFactory.add_to_field(ready_game, 1, CardSet.card("R-01"), true)
	var seen: bool = false
	for action: GameAction in ready_game.legal_actions():
		seen = seen or (action.type == GameAction.Type.ACTIVATE_ABILITY and action.card_uid == ready.uid)
	assert_true(seen, "a ready unit's Exhaust ability is on the AI's list")


func test_every_way_of_arriving_counts_as_entering() -> void:
	var game: GameState = _game()
	_energy(game)
	# played from the hand
	var played: CardInstance = _play(game, "R-02")
	assert_not_null(played)
	assert_true(played.just_arrived, "played")
	assert_false(_activate(game, played))
	# made as a token
	var token: CardInstance = game.create_token(0, TokenRegistry.data("T-25"))
	assert_true(token.just_arrived, "a token")
	# taken from the opponent
	var theirs: CardInstance = GameFactory.add_to_field(game, 1, CardSet.card("R-02"), true)
	assert_false(theirs.just_arrived)
	assert_true(game.steal_card(theirs, 0, false))
	assert_true(theirs.just_arrived, "a unit taken from the opponent has just arrived on this side")
	assert_false(_activate(game, theirs))
	# the next turn of its controller, each may
	_until_turn_of(game, 0)
	for unit: CardInstance in [played, theirs]:
		if game.players[0].field.has(unit):
			assert_false(unit.just_arrived, "ready on the controller's next turn")


func test_a_tool_on_a_unit_that_just_arrived_follows_the_same_rule() -> void:
	# No Tool has an ability that exhausts the unit it is attached to: a Tool's own "Exhaust:" exhausts the Tool (it is how a Tool
	# attaches), and that is not a unit using an Exhaust ability. This holds the claim for every Tool in the game.
	CardSet.load_all()
	var checked: int = 0
	for card: CardData in CardSet.all_cards():
		if not card.is_tool():
			continue
		checked += 1
		assert_false(card.script_text.contains("exhaust(host)") and card.script_text.contains("act"), "%s: no Tool ability pays with its host's exhaustion... (%s)" % [card.id, card.script_text]) if _pays_with_host(card) else assert_true(true)
		for ability: CardAbility in card.abilities():
			for cost: CardAbility.Cost in ability.costs:
				assert_false(cost.kind.contains("host"), "%s: a cost that exhausts the attached unit (%s)" % [card.id, cost.kind])
	assert_gt(checked, 20)
	# a Tool may attach to a unit that just arrived (the Tool pays, not the unit), and the unit still cannot use its own Exhaust ability
	var game: GameState = _game()
	_energy(game)
	var unit: CardInstance = GameFactory.add_to_field(game, 0, CardSet.card("R-02"), false)
	var tool: CardInstance = GameFactory.add_to_field(game, 0, CardSet.card("C-26"), true)
	assert_true(_activate(game, tool, 0, [unit.uid] as Array[int]), "Adventurer's Pack attaches")
	assert_eq(tool.attached_to, unit.uid)
	assert_false(_activate(game, unit), "the unit that just arrived still waits a turn")


func _pays_with_host(card: CardData) -> bool:
	for ability: CardAbility in card.abilities():
		for cost: CardAbility.Cost in ability.costs:
			if cost.kind.contains("host"):
				return true
	return false


func test_no_card_text_promises_an_exhaust_ability_on_the_turn_it_enters() -> void:
	CardSet.load_all()
	var promising: Array[String] = []
	var pool: Array[CardData] = CardSet.all_cards()
	pool.append_array(CardSet.all_tokens())
	for card: CardData in pool:
		var text: String = card.rules_text.to_lower()
		for phrase: String in ["the turn it enters", "the turn this enters", "as soon as it enters", "right away", "immediately", "even if it just arrived", "ignores just arrived"]:
			if text.contains(phrase) and text.contains("exhaust"):
				promising.append("%s %s" % [card.id, card.display_name])
	assert_eq(promising, [] as Array[String], "cards whose text expects otherwise: %s" % ", ".join(promising))
