extends CardTestBase
## Dec 9 night (Part B4): the First-Pick Fedora and the Thinking Cap did nearly the same thing (one more card in the opening hand;
## one more card on the first turn). The Fedora changed: "The first card you play each duel costs 2 less." (your first pick comes
## down early). Same slot (helm), same rarity (Uncommon), same tier (2), still Trey Pickett's reward for Pick of Three.


func _wear(game: GameState, seat: int = 0) -> void:
	game.players[seat].modifiers.add(CardBuilder.modifier(Modifier.Kind.FIRST_CARD_OF_DUEL_COST_CHANGE, -2))


func _probe(type: CardEnums.CardType, cost: int) -> CardData:
	var data: CardData = GameFactory.vanilla(2, 2, cost, Affinity.Type.NEUTRAL)
	data.type = type
	return data


func test_the_piece_reads_as_changed_and_differs_from_the_cap() -> void:
	var content: ContentSet = ContentLibrary.load_all()
	var fedora: EquipmentData = content.equipment_piece("first_pick_fedora")
	var cap: EquipmentData = content.equipment_piece("thinking_cap")
	assert_eq(fedora.description, "The first card you play each duel costs 2 less.")
	assert_eq(fedora.modifiers.size(), 1)
	assert_eq([fedora.modifiers[0].kind, fedora.modifiers[0].value], [Modifier.Kind.FIRST_CARD_OF_DUEL_COST_CHANGE, -2])
	assert_eq(fedora.slot, cap.slot, "the same slot as before: a helm")
	assert_eq(fedora.tier, 2)
	assert_ne(fedora.modifiers[0].kind, cap.modifiers[0].kind, "no longer the Thinking Cap's kind of effect")
	assert_false(fedora.description.contains("opening hand") or fedora.description.contains("extra card"))
	assert_eq(DraftGear.INTRO_REWARD, "first_pick_fedora")


func test_the_first_card_of_the_duel_costs_two_less_and_only_that_one() -> void:
	var game: GameState = _game()
	_wear(game)
	_energy(game)
	var three: CardData = _probe(CardEnums.CardType.UNIT, 3)
	assert_eq(game.generic_cost_for(0, three), 1, "3 -> 1")
	assert_eq(game.generic_cost_for(0, _probe(CardEnums.CardType.SPELL, 1)), 0, "never below 0")
	assert_eq(game.generic_cost_for(1, three), 3, "the opponent pays in full")
	_play(game, "C-01")
	assert_eq(game.players[0].non_infrastructure_plays_this_duel, 1)
	assert_eq(game.generic_cost_for(0, three), 3, "the second card costs its price")
	_until_turn_of(game, 0)
	assert_eq(game.generic_cost_for(0, three), 3, "and it does not come back on a later turn")


func test_infrastructure_neither_gets_it_nor_uses_it_up() -> void:
	var game: GameState = _game()
	_wear(game)
	var land: CardData = CardSet.card("BAS-B")
	var before: int = game.generic_cost_for(0, land)
	GameFactory.add_infrastructure_cards(game, 0, 2, Affinity.Type.BEEFCAKE)
	assert_eq(game.players[0].non_infrastructure_plays_this_duel, 0)
	assert_eq(game.generic_cost_for(0, land), before, "Infrastructure is not discounted")
	assert_eq(game.generic_cost_for(0, _probe(CardEnums.CardType.UNIT, 3)), 1, "the discount is still waiting")


func test_a_look_ahead_copy_keeps_the_count_and_the_text_reads_right() -> void:
	var game: GameState = _game()
	_wear(game)
	_energy(game)
	_play(game, "C-01")
	assert_eq(game.clone().players[0].non_infrastructure_plays_this_duel, 1)
	assert_eq(game.clone().generic_cost_for(0, _probe(CardEnums.CardType.UNIT, 3)), 3)
	assert_eq(BoonText.modifier_text(CardBuilder.modifier(Modifier.Kind.FIRST_CARD_OF_DUEL_COST_CHANGE, -2)), "the first card you play each duel costs 2 less")
