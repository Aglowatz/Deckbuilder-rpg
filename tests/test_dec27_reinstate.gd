extends CardTestBase
## Dec 27, Part B: Permission to Die - Denied (N-25), "When a unit you control dies, Reinstate it."
## The bug: a unit it brought back could die again at once. The cause was not kept damage. When two units were dying in one
## check and the first had a "when this dies" ability, that ability's own check killed the second unit early; the trap brought
## it back; and the outer loop, still holding its old list of dying units, destroyed the returned, unhurt unit a second time.
## Also here: the Reinstated unit is a fresh copy, the trap stays set when nothing can come back, and the other return effects.

const K := CardEnums.Keyword
const TRAP: String = "N-25"
const CLERK: String = "N-01"  # Skeleton Clerk 1/2, "When this unit dies, create a Red Tape."


func _trap(game: GameState, owner: int, id: String = TRAP) -> CardInstance:
	var card: CardInstance = game.create_instance(CardSet.card(id), owner)
	game.players[owner].traps.append(card)
	return card


func _deaths(game: GameState, uid: int) -> int:
	var count: int = 0
	for event: GameEvent in game.events:
		if event.type == GameEvent.Type.UNIT_DIED and event.card == uid:
			count += 1
	return count


func _on(game: GameState, owner: int, card: CardInstance) -> bool:
	return game.players[owner].field.has(card)


func _kill(game: GameState, card: CardInstance) -> void:
	game.deal_damage_to_unit(0, card, 50)
	game.check_state()


## The opponent attacks with one unit for each of `mine`; each of mine blocks one. Returns after the damage.
func _foe_attacks_into(game: GameState, mine: Array[CardInstance], attack: int = 5) -> void:
	var foes: Array[CardInstance] = []
	for unit: CardInstance in mine:
		foes.append(_unit(game, 1, attack, 9))
	GameFactory.pass_turn(game)
	var uids: Array[int] = []
	var blocks: Dictionary = {}
	for index: int in range(foes.size()):
		foes[index].just_arrived = false
		uids.append(foes[index].uid)
		blocks[foes[index].uid] = mine[index].uid
	game.advance_phase()
	assert_true(game.declare_attackers(uids), "the attack")
	assert_true(game.declare_blockers(blocks), "the blocks")


# ---- 1. the bug ---------------------------------------------------------------------------------------------------------------------


func test_a_unit_brought_back_in_the_same_combat_as_a_unit_with_a_death_ability_does_not_die_twice() -> void:
	var game: GameState = _game()
	var trap: CardInstance = _trap(game, 0)
	var clerk: CardInstance = _field(game, 0, CLERK)
	var plain: CardInstance = _unit(game, 0, 2, 2)
	_foe_attacks_into(game, [clerk, plain] as Array[CardInstance])
	assert_eq(_deaths(game, clerk.uid), 1, "the Clerk died")
	assert_eq(_deaths(game, plain.uid), 1, "the 2/2 died ONCE (it died twice: the outer check destroyed the returned unit again)")
	assert_true(_on(game, 0, plain), "and it is on the field: the trap brought it back")
	assert_eq(plain.damage, 0, "unhurt")
	assert_true(game.players[0].refuse_pile.has(trap), "the trap is spent")
	assert_true(game.players[0].refuse_pile.has(clerk), "the Clerk stays dead: its own death ability ran first, so the trap answered the 2/2")


func test_the_same_from_plain_damage_with_no_combat() -> void:
	var game: GameState = _game()
	_trap(game, 0)
	var clerk: CardInstance = _field(game, 0, CLERK)
	var plain: CardInstance = _unit(game, 0, 3, 3)
	game.deal_damage_to_unit(0, clerk, 9)
	game.deal_damage_to_unit(0, plain, 9)
	game.check_state()
	assert_eq(_deaths(game, plain.uid), 1)
	assert_true(_on(game, 0, plain))


func test_restless_dead_does_not_lose_its_returned_unit_to_the_same_stale_list() -> void:
	var game: GameState = _game()
	game.players[0].modifiers.add(CardBuilder.modifier(Modifier.Kind.GRAVEYARD_RETURN_CHANCE, 100))
	var clerk: CardInstance = _field(game, 0, CLERK)
	var plain: CardInstance = _unit(game, 0, 3, 3)
	game.deal_damage_to_unit(0, clerk, 9)
	game.deal_damage_to_unit(0, plain, 9)
	game.check_state()
	assert_eq(_deaths(game, plain.uid), 1, "the boss's revive rule had the same fault")
	assert_eq(_deaths(game, clerk.uid), 1)
	assert_true(_on(game, 0, plain) and _on(game, 0, clerk), "both climbed out once")


func test_two_units_that_die_together_still_both_die_when_nothing_brings_one_back() -> void:
	var game: GameState = _game()
	var clerk: CardInstance = _field(game, 0, CLERK)
	var plain: CardInstance = _unit(game, 0, 2, 2)
	_foe_attacks_into(game, [clerk, plain] as Array[CardInstance])
	assert_false(_on(game, 0, clerk) or _on(game, 0, plain), "no trap: both are dead")
	assert_eq(_deaths(game, clerk.uid) + _deaths(game, plain.uid), 2)


# ---- 2. a fresh copy ----------------------------------------------------------------------------------------------------------------


func test_the_reinstated_unit_is_a_fresh_copy() -> void:
	var game: GameState = _game()
	_trap(game, 0)
	var unit: CardInstance = _unit(game, 0, 2, 2)
	game.change_stats(unit, 2, 2, false)          # two buffs for good
	game.change_stats(unit, 1, 1, true)           # until end of turn
	game.change_stats_until_turn_of(unit, 1, 0, 1)  # a lingering change
	unit.granted_keywords.append(K.FLYING)
	unit.temp_keywords.append(K.HUSTLE)
	unit.keyword_sources[int(K.FLYING)] = "a test"
	unit.overgrowth_stacks = 2
	unit.exhausted = true
	unit.cannot_block = true
	unit.skip_refresh = 1
	assert_eq(game.get_defense(unit), 5)
	_kill(game, unit)
	assert_true(_on(game, 0, unit), "back")
	assert_eq(_deaths(game, unit.uid), 1)
	assert_eq(unit.damage, 0, "no damage")
	assert_eq([game.get_attack(unit), game.get_defense(unit)], [2, 2], "its printed 2/2: no buff of any kind came with it")
	assert_eq(unit.buffs, 0)
	assert_eq(unit.overgrowth_stacks, 0)
	assert_true(unit.lingering.is_empty() and unit.granted_keywords.is_empty() and unit.temp_keywords.is_empty() and unit.keyword_sources.is_empty(), "no keyword it was given")
	assert_false(unit.exhausted, "ready")
	assert_true(unit.just_arrived, "Just Arrived")
	assert_false(unit.cannot_block)
	assert_eq(unit.skip_refresh, 0)
	assert_false(unit.toxic_hit)
	assert_eq(unit.entered_turn, game.turn)


func test_it_cannot_attack_the_turn_it_comes_back_but_it_can_block() -> void:
	var game: GameState = _game()
	_trap(game, 0)
	var unit: CardInstance = _unit(game, 0, 2, 2)
	_kill(game, unit)
	assert_false(game.possible_attackers(0).has(unit), "Just Arrived: no attack this turn")
	var foe: CardInstance = _unit(game, 1, 1, 1)
	GameFactory.pass_turn(game)
	foe.just_arrived = false
	game.advance_phase()
	assert_true(game.declare_attackers([foe.uid] as Array[int]))
	assert_true(game.possible_blockers(0).has(unit), "it blocks on the opponent's turn")
	GameFactory.pass_turn(game)
	assert_true(game.possible_attackers(0).has(unit), "and attacks on my next turn")


func test_a_debuff_that_killed_it_does_not_come_back_with_it() -> void:
	for kind: int in range(3):
		var game: GameState = _game()
		_trap(game, 0)
		var unit: CardInstance = _unit(game, 0, 2, 2)
		match kind:
			0:
				game.change_stats(unit, -3, -3, true)
			1:
				game.change_stats_until_turn_of(unit, -3, -3, 1)
			2:
				game.change_stats(unit, -3, -3, false)
		game.check_state()
		assert_eq(_deaths(game, unit.uid), 1, "kind %d: it died of the debuff once" % kind)
		assert_true(_on(game, 0, unit), "kind %d: and stays back" % kind)
		assert_eq([game.get_attack(unit), game.get_defense(unit)], [2, 2])


func test_toxic_does_not_follow_it_back() -> void:
	var game: GameState = _game()
	_trap(game, 0)
	var unit: CardInstance = _unit(game, 0, 2, 6)
	var foe: CardInstance = _unit(game, 1, 1, 1, [K.TOXIC] as Array[K])
	GameFactory.pass_turn(game)
	foe.just_arrived = false
	game.advance_phase()
	assert_true(game.declare_attackers([foe.uid] as Array[int]))
	assert_true(game.declare_blockers({foe.uid: unit.uid}))
	assert_eq(_deaths(game, unit.uid), 1)
	assert_true(_on(game, 0, unit))
	GameFactory.pass_turn(game)
	assert_true(_on(game, 0, unit), "still there a turn later")


func test_an_effect_that_is_still_in_force_can_kill_it_again_and_that_is_right() -> void:
	# the opponent's Garbage Pit (R-12) destroys a unit of mine that enters: the Reinstated unit enters
	var game: GameState = _game()
	_trap(game, 0)
	var pit: CardInstance = _trap(game, 1, "R-12")
	var unit: CardInstance = _unit(game, 0, 2, 2)
	_kill(game, unit)
	assert_eq(_deaths(game, unit.uid), 2, "it came back, entered, and the opponent's own trap answered that")
	assert_true(game.players[1].refuse_pile.has(pit), "the Pit is spent on it")
	assert_false(_on(game, 0, unit))


# ---- 3. when and how it dies --------------------------------------------------------------------------------------------------------


func test_death_in_combat_on_the_opponents_turn_and_on_my_own() -> void:
	var game: GameState = _game()
	_trap(game, 0)
	var blocker: CardInstance = _unit(game, 0, 2, 2)
	_foe_attacks_into(game, [blocker] as Array[CardInstance])
	assert_eq(_deaths(game, blocker.uid), 1)
	assert_true(_on(game, 0, blocker), "my blocker, the opponent's turn")
	assert_false(game.blocks.values().has(blocker.uid), "it is out of the fight")
	var mine: GameState = _game()
	_trap(mine, 0)
	var attacker: CardInstance = _unit(mine, 0, 2, 2)
	var wall: CardInstance = _unit(mine, 1, 4, 4)
	mine.advance_phase()
	assert_true(mine.declare_attackers([attacker.uid] as Array[int]))
	assert_true(mine.declare_blockers({attacker.uid: wall.uid}))
	assert_eq(_deaths(mine, attacker.uid), 1)
	assert_true(_on(mine, 0, attacker), "my attacker, my own turn")
	assert_false(mine.attackers.has(attacker.uid), "it is not attacking any more")
	assert_eq(wall.damage, 2, "it dealt its damage before it died")


func test_death_through_both_damage_steps() -> void:
	for keywords: Array in [[K.SUCKER_PUNCH], [K.ONE_TWO_PUNCH], [K.ONE_TWO_PUNCH, K.BULLDOZE], [K.BULLDOZE]]:
		var typed: Array[CardEnums.Keyword] = []
		typed.assign(keywords)
		var game: GameState = _game()
		_trap(game, 0)
		var unit: CardInstance = _unit(game, 0, 2, 2)
		var foe: CardInstance = _unit(game, 1, 4, 4, typed)
		GameFactory.pass_turn(game)
		foe.just_arrived = false
		game.advance_phase()
		assert_true(game.declare_attackers([foe.uid] as Array[int]))
		assert_true(game.declare_blockers({foe.uid: unit.uid}))
		assert_eq(_deaths(game, unit.uid), 1, "against %s: once" % str(keywords))
		assert_true(_on(game, 0, unit))
		assert_eq(unit.damage, 0, "the second damage step does not reach the returned unit")


func test_death_from_a_spell_on_either_turn() -> void:
	# Pink Slip (N-15): destroy target unit with attack 3 or less
	var game: GameState = _game()
	_trap(game, 0)
	_energy(game, 0)
	var unit: CardInstance = _unit(game, 0, 2, 2)
	_play(game, "N-15", [unit.uid] as Array[int], 0)
	assert_eq(_deaths(game, unit.uid), 1)
	assert_true(_on(game, 0, unit), "my own spell, my turn")
	var theirs: GameState = _game()
	_trap(theirs, 0)
	_energy(theirs, 1)
	var target: CardInstance = _unit(theirs, 0, 2, 2)
	GameFactory.pass_turn(theirs)
	_play(theirs, "N-15", [target.uid] as Array[int], 1)
	assert_eq(_deaths(theirs, target.uid), 1)
	assert_true(_on(theirs, 0, target), "the opponent's spell, the opponent's turn")
	assert_eq(target.owner, 0, "under my control")


func test_two_units_dying_at_once_the_first_comes_back() -> void:
	var game: GameState = _game()
	var trap: CardInstance = _trap(game, 0)
	var first: CardInstance = _unit(game, 0, 2, 2)
	var second: CardInstance = _unit(game, 0, 3, 3)
	_foe_attacks_into(game, [first, second] as Array[CardInstance])
	assert_true(_on(game, 0, first), "the first to die is back")
	assert_false(_on(game, 0, second), "one trap, one unit: the second stays dead")
	assert_true(game.players[0].refuse_pile.has(second))
	assert_eq(_deaths(game, first.uid), 1)
	assert_eq(_deaths(game, second.uid), 1)
	assert_true(game.players[0].refuse_pile.has(trap))


func test_a_stolen_unit_comes_back_to_the_player_who_set_the_trap() -> void:
	var game: GameState = _game()
	_trap(game, 0)
	var theirs: CardInstance = _unit(game, 1, 2, 2)
	assert_true(game.steal_card(theirs, 0, false))
	_kill(game, theirs)
	assert_true(_on(game, 0, theirs), "it died under my control: it is Reinstated under my control")
	assert_eq(_deaths(game, theirs.uid), 1)


# ---- 4. nothing to bring back: the trap stays set -------------------------------------------------------------------------------------


func test_a_token_does_not_spring_the_trap() -> void:
	var game: GameState = _game()
	var trap: CardInstance = _trap(game, 0)
	var rat: CardInstance = game.create_token(0, TokenRegistry.data("T-02"))
	assert_true(rat.is_token() and _on(game, 0, rat))
	_kill(game, rat)
	assert_false(_on(game, 0, rat), "a token never reaches a Refuse Pile, so it cannot be Reinstated")
	assert_true(game.players[0].traps.has(trap), "the trap is still set (it was spent on the token for nothing)")
	var unit: CardInstance = _unit(game, 0, 2, 2)
	_kill(game, unit)
	assert_true(_on(game, 0, unit), "and it answers the next real unit")
	assert_false(game.players[0].traps.has(trap))


func test_two_copies_answer_two_deaths_not_one() -> void:
	var game: GameState = _game()
	var one: CardInstance = _trap(game, 0)
	var two: CardInstance = _trap(game, 0)
	var unit: CardInstance = _unit(game, 0, 2, 2)
	_kill(game, unit)
	assert_true(_on(game, 0, unit))
	assert_eq(game.players[0].traps.size(), 1, "one copy sprang; the other is still set (both sprang, the second for nothing)")
	assert_true(game.players[0].refuse_pile.has(one) and game.players[0].traps.has(two))
	_kill(game, unit)
	assert_true(_on(game, 0, unit), "the second copy answers the second death")
	assert_eq(_deaths(game, unit.uid), 2)
	assert_true(game.players[0].traps.is_empty())


func test_a_unit_that_returns_to_the_hand_by_itself_leaves_the_trap_set() -> void:
	# Necro Cat (NR-15): "When this unit dies, return it to your hand."
	var game: GameState = _game()
	var trap: CardInstance = _trap(game, 0)
	var cat: CardInstance = _field(game, 0, "NR-15")
	_kill(game, cat)
	assert_true(game.players[0].hand.has(cat), "the Cat is in the hand")
	assert_true(game.players[0].traps.has(trap), "nothing to Reinstate: the trap waits")


func test_the_trap_with_the_exoskeleton_brings_the_unit_back_once() -> void:
	assert_eq(CardAudit.run_case(load("res://data/cards/NBR-05.tres") as CardData, {"kw": []}, {"setup": ["trap me card N-25 as PD"],
		"do": ["play", "attach M2", "kill M2", "= onfield M2 me", "= units me +0", "= intrap PD me", "= notover"]}, 0), [] as Array[String],
		"Salvaged Exoskeleton Reinstates its unit; the trap has nothing left to do and stays set")


# ---- 5. the other return effects ------------------------------------------------------------------------------------------------------


func test_second_hand_life_returns_the_card_clean() -> void:
	var game: GameState = _game()
	_trap(game, 0, "R-24")
	var clerk: CardInstance = _field(game, 0, CLERK)
	var unit: CardInstance = _unit(game, 0, 2, 2)
	game.change_stats(unit, 2, 2, false)
	_foe_attacks_into(game, [clerk, unit] as Array[CardInstance], 9)
	assert_true(game.players[0].hand.has(unit), "Second-Hand Life: back in the hand")
	assert_eq(unit.damage, 0)
	assert_eq(unit.attack_bonus + unit.defense_bonus, 0, "without its buffs")
	assert_eq(_deaths(game, unit.uid), 1)


func test_recycled_remains_brings_it_back_next_turn_with_two_buffs_and_nothing_else() -> void:
	var game: GameState = _game()
	_trap(game, 0, "GRN-06")
	var unit: CardInstance = _unit(game, 0, 2, 2)
	game.change_stats(unit, 3, 3, false)
	_kill(game, unit)
	assert_true(game.players[0].refuse_pile.has(unit), "dead for now")
	_until_turn_of(game, 0)
	assert_true(_on(game, 0, unit), "back at the start of my next turn")
	assert_eq([game.get_attack(unit), game.get_defense(unit)], [4, 4], "2/2 with the trap's two buffs; the old +3/+3 is gone")
	assert_eq(unit.damage, 0)
	assert_eq(_deaths(game, unit.uid), 1)


func test_the_reinstate_spells_bring_back_a_clean_unit() -> void:
	for id: String in ["GN-11", "NB-03"]:  # Reheated Leftovers; Vigor Mortis
		var game: GameState = _game()
		_energy(game, 0)
		var unit: CardInstance = _unit(game, 0, 3, 3)
		game.change_stats(unit, 2, 2, false)
		game.deal_damage_to_unit(0, unit, 4)
		_kill(game, unit)
		assert_true(game.players[0].refuse_pile.has(unit))
		_play(game, id, [unit.uid] as Array[int], 0)
		assert_true(_on(game, 0, unit), "%s Reinstates it" % id)
		assert_eq(unit.damage, 0, id)
		assert_eq([game.get_attack(unit), game.get_defense(unit)], [3, 3], id)
		assert_true(unit.just_arrived and not unit.exhausted, id)


func test_back_from_the_heap_and_leftovers_do_not_touch_units() -> void:
	# named in the brief: neither returns a unit. Back From the Heap (R-32) answers the player's HP; Leftovers (GR-06) creates resources.
	assert_false((CardSet.card("R-32").script_text as String).contains("reinstate"))
	assert_eq(CardSet.card("GR-06").script_text, "trap(unit_dies:mine) => create(garbage,2); create(ingredient,2)")
	var game: GameState = _game()
	var leftovers: CardInstance = _trap(game, 0, "GR-06")
	var unit: CardInstance = _unit(game, 0, 2, 2)
	_kill(game, unit)
	assert_true(game.players[0].refuse_pile.has(unit), "Leftovers leaves the unit dead")
	assert_true(game.players[0].refuse_pile.has(leftovers))
	assert_eq(_count(game, 0, KIND.GARBAGE), 2)


# ---- 6. words, copies, the AI ---------------------------------------------------------------------------------------------------------


func test_the_glossary_says_what_reinstate_does() -> void:
	var text: String = str(KeywordInfo.GLOSSARY["Reinstate"])
	for part: String in ["fresh copy", "no damage", "no buffs", "ready", "Just Arrived", "Tokens cannot be Reinstated"]:
		assert_string_contains(text, part)
	assert_eq(CardSet.card(TRAP).rules_text, "When a unit you control dies, Reinstate it.", "the card's text is unchanged")


func test_a_copy_of_the_game_keeps_the_arrival_count() -> void:
	var game: GameState = _game()
	_trap(game, 0)
	var unit: CardInstance = _unit(game, 0, 2, 2)
	_kill(game, unit)
	assert_eq(unit.arrival, 1, "it entered once, through the trap (the test put it on the field by hand)")
	assert_eq(unit.clone().arrival, 1)


func test_the_ai_sets_the_trap_and_it_works_for_the_ai() -> void:
	var game: GameState = _game()
	_energy(game, 0)
	var mine: CardInstance = _unit(game, 0, 3, 3)
	_unit(game, 1, 4, 4)
	var trap: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card(TRAP))
	var ai: AIPlayer = AIPlayer.new(AIPersonality.balanced())
	var guard: int = 0
	while game.active == 0 and not game.is_over() and guard < 30 and not game.players[0].traps.has(trap):
		guard += 1
		var action: GameAction = ai.choose_action(game)
		if not game.apply_action(action):
			break
	assert_true(game.players[0].traps.has(trap), "the AI set Permission to Die - Denied")
	_kill(game, mine)
	assert_true(_on(game, 0, mine), "and its unit came back")
	assert_eq(_deaths(game, mine.uid), 1)
