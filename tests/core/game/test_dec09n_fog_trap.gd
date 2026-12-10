extends CardTestBase
## Dec 9 night (Part B2): Tripwire is the fog trap. Old text: "When an opposing unit attacks, it gets -3/-0 until the end of the
## enemy's turn." New text: "When an opposing unit attacks, prevent all combat damage this turn." Same cost (1), same art, same name.
## No combat damage at all is dealt that turn, to players or units, by attackers or blockers; nothing that follows from damage
## happens (no Bulldoze excess, no Toxic kill, no Nourish heal); other damage (a spell, a trap) is not combat damage and still lands.

const KW: Array[CardEnums.Keyword] = []


func _attack(game: GameState, seat: int, units: Array[CardInstance], blocks: Dictionary = {}) -> void:
	_until_turn_of(game, seat)
	game.advance_phase()
	assert_eq(game.phase, GameState.Phase.COMBAT)
	var uids: Array[int] = []
	for unit: CardInstance in units:
		uids.append(unit.uid)
	assert_true(game.declare_attackers(uids))
	if not game.is_over() and game.combat_step == GameState.CombatStep.DECLARE_BLOCKERS:
		assert_true(game.declare_blockers(blocks))


func _set_trap(game: GameState, seat: int) -> CardInstance:
	_until_turn_of(game, seat)
	_energy(game, seat)
	return _play(game, "C-16", [] as Array[int], seat)


func test_the_card_reads_as_the_fog() -> void:
	var card: CardData = CardSet.card("C-16")
	assert_eq(card.display_name, "Tripwire")
	assert_eq(card.rules_text, "When an opposing unit attacks, prevent all combat damage this turn.")
	assert_eq(card.energy_value(), 1)
	assert_eq(card.script_text, "trap(attacks:opp) => fog()")
	assert_true(AbilityOps.OP_NAMES.has("fog"))


func test_an_unblocked_attack_deals_nothing_for_either_seat() -> void:
	for seat: int in [0, 1]:
		var game: GameState = _game()
		var trap: CardInstance = _set_trap(game, seat)
		var one: CardInstance = _unit(game, 1 - seat, 4, 4)
		var two: CardInstance = _unit(game, 1 - seat, 3, 3)
		var hp: int = game.players[seat].hp
		_attack(game, 1 - seat, [one, two] as Array[CardInstance])
		assert_eq(game.players[seat].hp, hp, "seat %d: no damage from either attacker (the whole turn, not one unit)" % seat)
		assert_true(_refuse_ids(game, seat).has("C-16"), "the sprung trap goes to the Refuse Pile")
		assert_false(game.players[seat].traps.has(trap))


func test_blockers_and_attackers_deal_nothing_to_each_other() -> void:
	var game: GameState = _game()
	_set_trap(game, 0)
	var blocker: CardInstance = _unit(game, 0, 5, 1)
	var attacker: CardInstance = _unit(game, 1, 5, 1)
	_attack(game, 1, [attacker] as Array[CardInstance], {attacker.uid: blocker.uid})
	assert_not_null(game.find_permanent(blocker.uid), "the blocker lives")
	assert_not_null(game.find_permanent(attacker.uid), "the attacker lives")
	assert_eq(blocker.damage, 0)
	assert_eq(attacker.damage, 0)


func test_bulldoze_toxic_and_nourish_get_nothing_from_prevented_damage() -> void:
	var game: GameState = _game()
	_set_trap(game, 0)
	var blocker: CardInstance = _unit(game, 0, 1, 1)
	var bull: CardInstance = _unit(game, 1, 9, 9, [CardEnums.Keyword.BULLDOZE, CardEnums.Keyword.TOXIC, CardEnums.Keyword.NOURISH] as Array[CardEnums.Keyword])
	game.players[1].hp = 10
	var hp: int = game.players[0].hp
	_attack(game, 1, [bull] as Array[CardInstance], {bull.uid: blocker.uid})
	assert_eq(game.players[0].hp, hp, "no Bulldoze excess")
	assert_not_null(game.find_permanent(blocker.uid), "no Toxic kill")
	assert_eq(game.players[1].hp, 10, "no Nourish heal")


func test_it_lasts_the_turn_and_no_longer() -> void:
	var game: GameState = _game()
	_set_trap(game, 0)
	var attacker: CardInstance = _unit(game, 1, 4, 4)
	var hp: int = game.players[0].hp
	_attack(game, 1, [attacker] as Array[CardInstance])
	assert_true(game.is_fogged())
	assert_eq(game.players[0].hp, hp)
	_until_turn_of(game, 0)
	assert_false(game.is_fogged(), "over at the end of that turn")
	_attack(game, 1, [attacker] as Array[CardInstance])
	assert_eq(game.players[0].hp, hp - 4, "the next attack lands")


func test_damage_that_is_not_combat_damage_still_lands() -> void:
	var game: GameState = _game()
	_set_trap(game, 0)
	var attacker: CardInstance = _unit(game, 1, 4, 6)
	_attack(game, 1, [attacker] as Array[CardInstance])
	assert_true(game.is_fogged())
	assert_gt(game.deal_damage_to_unit(0, attacker, 2), 0, "a spell's damage is not prevented")
	assert_eq(attacker.damage, 2)
	var hp: int = game.players[0].hp
	game.deal_damage_to_player(0, 0, 3)
	assert_eq(game.players[0].hp, hp - 3)


func test_it_does_not_spring_on_its_owners_attack_and_a_copy_keeps_the_fog() -> void:
	var game: GameState = _game()
	var trap: CardInstance = _set_trap(game, 0)
	var mine: CardInstance = _unit(game, 0, 3, 3)
	var foe_hp: int = game.players[1].hp
	_attack(game, 0, [mine] as Array[CardInstance])
	assert_true(game.players[0].traps.has(trap), "still set")
	assert_eq(game.players[1].hp, foe_hp - 3, "my own attack lands")
	game.fog_turn = game.turn
	assert_true(game.clone().is_fogged(), "the AI's look-ahead copy knows about the fog")


func test_the_log_says_it() -> void:
	var game: GameState = _game()
	game.options.record_events = true
	var seen: Array[GameEvent.Type] = []
	game.event_emitted.connect(func(event: GameEvent) -> void: seen.append(event.type))
	_set_trap(game, 0)
	_attack(game, 1, [_unit(game, 1, 2, 2)] as Array[CardInstance])
	assert_true(seen.has(GameEvent.Type.COMBAT_FOGGED))
