extends CardTestBase
## Nov 28 (Part D): Royal Audit costs 3, the Overgrown Scarecrow's Crow looks like a bird, and the Raccoon bug (every eat needs and spends a
## real Garbage; "free" means no energy and no extra cost).


func _blocked_garbage(game: GameState) -> void:
	game.players[1].modifiers.add(CardBuilder.modifier(Modifier.Kind.BLOCK_RESOURCE_USE, ResourceKind.Kind.GARBAGE))


func _ready_energy(game: GameState, owner: int = 0) -> int:
	return game.players[owner].ready_infrastructure().size()


## Pumps the Possum Prowler as often as the engine lets it (at most `tries`); returns how many pumps happened.
func _pump_all(game: GameState, prowler: CardInstance, tries: int = 10) -> int:
	var pumps: int = 0
	for i: int in range(tries):
		if not _activate(game, prowler):
			break
		pumps += 1
	return pumps


# ---- D.1 Royal Audit ---------------------------------------------------------------------------------------------------------


func test_royal_audit_costs_three() -> void:
	CardSet.load_all()
	var audit: CardData = CardSet.card("C-30")
	assert_eq(audit.display_name, "Royal Audit")
	assert_eq(audit.generic_cost, 3, "the owner's Nov 28 change (was 5)")
	assert_eq(audit.rules_text, "Shred target unit or Wonder.", "the rules text is unchanged")
	var row: String = ""
	for line: String in FileAccess.get_file_as_string("res://data/source/card_list.csv").split("\n"):
		if line.contains("Royal Audit"):
			row = line
	assert_true(row.contains(",Royal Audit,3,"), "the card list's cost column says 3")


func test_royal_audit_is_playable_with_three_energy() -> void:
	var game: GameState = _game()
	GameFactory.add_infrastructure_cards(game, 0, 3, Affinity.Type.BEEFCAKE)
	var foe: CardInstance = _unit(game, 1, 3, 3)
	var audit: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card("C-30"))
	assert_true(game.play_card(0, audit.uid, foe.uid), "three energy pays for it")
	assert_false(game.players[1].field.has(foe), "the unit is shredded")


# ---- D.2 the Crow token --------------------------------------------------------------------------------------------------------


func test_the_scarecrows_crow_shows_a_bird() -> void:
	var crow: CardData = null
	for rule: EncounterModifiers.Rule in EncounterModifiers.rules("Overgrown Scarecrow"):
		for modifier: Modifier in rule.modifiers:
			for token: CardData in modifier.tokens:
				if token.display_name == "Crow":
					crow = token
			if modifier.effect != null and modifier.effect.token != null and modifier.effect.token.display_name == "Crow":
				crow = modifier.effect.token
	assert_not_null(crow, "the Overgrown Scarecrow summons Crows")
	assert_eq(crow.art_override, "res://assets/art/cards/TOK-CROW.webp", "its own picture (Batch 22; the tinted Courier Pigeon stood in before)")
	assert_true(ResourceLoader.exists(crow.art_override))
	assert_true(crow.keywords.has(CardEnums.Keyword.FLYING))
	assert_true(FileAccess.get_file_as_string("res://docs/art/batch22.csv").contains("TOK-CROW,"), "a Batch 22 row asks for the real crow")


# ---- D.3 the Raccoon bug -------------------------------------------------------------------------------------------------------


## Without a Raccoon: every pump spends one energy and one Garbage, and stops when the Garbage runs out (0, 1 and 3 Garbage).
func test_without_the_raccoon_each_eat_costs_energy_and_a_garbage() -> void:
	for garbage: int in [0, 1, 3]:
		var game: GameState = _game()
		_energy(game)
		var prowler: CardInstance = _field(game, 0, "R-08")
		_give(game, 0, KIND.GARBAGE, garbage)
		var energy_before: int = _ready_energy(game)
		var pumps: int = _pump_all(game, prowler)
		assert_eq(pumps, garbage, "%d Garbage: %d pumps" % [garbage, garbage])
		assert_eq(_count(game, 0, KIND.GARBAGE), 0, "every Garbage used")
		assert_eq(energy_before - _ready_energy(game), garbage, "one energy each")
		assert_eq(game.get_attack(prowler), 2 + 2 * garbage)


## With a Raccoon: no energy and no HP, but still one real Garbage per eat (0, 1 and 3 Garbage).
func test_with_the_raccoon_eating_is_free_but_still_uses_garbage() -> void:
	for garbage: int in [0, 1, 3]:
		var game: GameState = _game()
		_energy(game)
		_field(game, 0, "R-27")
		var prowler: CardInstance = _field(game, 0, "R-08")
		_give(game, 0, KIND.GARBAGE, garbage)
		var energy_before: int = _ready_energy(game)
		var hp: int = game.players[0].hp
		var pumps: int = _pump_all(game, prowler)
		assert_eq(pumps, garbage, "%d Garbage: %d pumps, never more" % [garbage, garbage])
		assert_eq(_count(game, 0, KIND.GARBAGE), 0)
		assert_eq(_ready_energy(game), energy_before, "no energy")
		assert_eq(game.players[0].hp, hp, "no HP")


## The owner's bug: a rule that blocks Garbage (the Rotheart's Rot Tunnel Horror, "Bad Air") let a Raccoon's Possum Prowler pump without end:
## the eat check ignored the block, the eat then failed at the Garbage step and the failure was ignored. Now no eat at all.
func test_a_garbage_block_stops_every_eat_with_or_without_the_raccoon() -> void:
	for raccoon: bool in [true, false]:
		var game: GameState = _game()
		_energy(game)
		if raccoon:
			_field(game, 0, "R-27")
		var prowler: CardInstance = _field(game, 0, "R-08")
		_give(game, 0, KIND.GARBAGE, 2)
		_blocked_garbage(game)
		var energy_before: int = _ready_energy(game)
		assert_false(ResourceRules.can_eat(game, 0), "no eating while Garbage is blocked")
		assert_eq(_pump_all(game, prowler), 0, "no pump (Raccoon %s)" % raccoon)
		assert_eq(game.get_attack(prowler), 2, "the Prowler stays 2/2")
		assert_eq(_count(game, 0, KIND.GARBAGE), 2, "nothing used")
		assert_eq(_ready_energy(game), energy_before, "and no energy lost")


## Two Raccoons are no freer than one; a Raccoon arriving mid-turn makes the next eats free (still one Garbage each).
func test_two_raccoons_and_a_raccoon_entering_mid_turn() -> void:
	var game: GameState = _game()
	_energy(game)
	_field(game, 0, "R-27")
	_field(game, 0, "R-27")
	var prowler: CardInstance = _field(game, 0, "R-08")
	_give(game, 0, KIND.GARBAGE, 2)
	assert_eq(_pump_all(game, prowler), 2, "two Raccoons, two Garbage: two pumps")
	var game2: GameState = _game()
	_energy(game2)
	var prowler2: CardInstance = _field(game2, 0, "R-08")
	_give(game2, 0, KIND.GARBAGE, 3)
	var before: int = _ready_energy(game2)
	assert_true(_activate(game2, prowler2))
	assert_eq(before - _ready_energy(game2), 1, "before the Raccoon: one energy")
	_field(game2, 0, "R-27")
	var mid: int = _ready_energy(game2)
	assert_eq(_pump_all(game2, prowler2), 2, "the two Garbage left: two more pumps")
	assert_eq(_ready_energy(game2), mid, "free once the Raccoon is out")
	assert_eq(_count(game2, 0, KIND.GARBAGE), 0)


## An eat with other costs: its Garbage counts with the ability's other Garbage, and its energy with the other energy.
func test_an_eat_shares_its_garbage_and_energy_with_the_other_costs() -> void:
	var game: GameState = _game()
	GameFactory.add_infrastructure_cards(game, 0, 1, Affinity.Type.REFUSEMANCER)
	var prowler: CardInstance = _field(game, 0, "R-08")
	_give(game, 0, KIND.GARBAGE, 1)
	var ctx: AbilityContext = AbilityContext.make(game, prowler.data.abilities()[0], prowler, 0)
	var costs: Array[CardAbility.Cost] = []
	costs.append_array(prowler.data.abilities()[0].costs)
	var pay: CardAbility.Cost = CardAbility.Cost.new()
	pay.kind = "pay"
	pay.generic = 1
	costs.append(pay)
	assert_false(AbilityRunner.can_pay_costs(ctx, costs, [] as Array[int]), "pay(1) + eat needs two energy; one is not enough")
	var use: CardAbility.Cost = CardAbility.Cost.new()
	use.kind = "use"
	use.count = 1
	use.resource_kinds = [ResourceKind.Kind.GARBAGE] as Array[ResourceKind.Kind]
	var eat_and_use: Array[CardAbility.Cost] = []
	eat_and_use.append_array(prowler.data.abilities()[0].costs)
	eat_and_use.append(use)
	_field(game, 0, "R-27")
	assert_false(AbilityRunner.can_pay_costs(ctx, eat_and_use, [] as Array[int]), "eat + use(garbage) needs two Garbage; one is not enough")
	_give(game, 0, KIND.GARBAGE, 1)
	assert_true(AbilityRunner.can_pay_costs(ctx, eat_and_use, [] as Array[int]), "with two it can")


## Other eaters (the Landfill Ox, the Poo-uid) and the AI follow the same rule.
func test_other_eaters_need_a_real_garbage_too() -> void:
	var game: GameState = _game()
	_energy(game)
	_field(game, 0, "R-27")
	var ox: CardInstance = _field(game, 0, "R-03")
	var pooid: CardInstance = _field(game, 0, "R-28")
	assert_false(_activate(game, ox), "the Ox cannot eat with no Garbage, Raccoon or not")
	assert_false(_activate(game, pooid), "nor the Poo-uid")
	_give(game, 0, KIND.GARBAGE, 1)
	assert_true(_activate(game, ox), "one Garbage: one eat")
	assert_eq(_count(game, 0, KIND.GARBAGE), 0)
	assert_false(_activate(game, pooid), "and none left for the Poo-uid")


## The AI with a Raccoon, a Possum Prowler and Garbage under a block, then with one Garbage: it never pumps for nothing.
func test_the_ai_never_pumps_for_free() -> void:
	for blocked: bool in [true, false]:
		var game: GameState = _game()
		_energy(game, 1)
		_field(game, 1, "R-27")
		var prowler: CardInstance = _field(game, 1, "R-08")
		_give(game, 1, KIND.GARBAGE, 1)
		if blocked:
			game.players[0].modifiers.add(CardBuilder.modifier(Modifier.Kind.BLOCK_RESOURCE_USE, ResourceKind.Kind.GARBAGE))
		game.active = 1
		var ai: AIPlayer = AIPlayer.new()
		var guard: int = 0
		while game.active == 1 and not game.is_over() and guard < 40 and game.phase != GameState.Phase.COMBAT:
			guard += 1
			var action: GameAction = ai.choose_action(game)
			if not game.apply_action(action):
				game.apply_action(GameAction.pass_phase(1))
		var most: int = 2 if blocked else 4
		assert_lte(game.get_attack(prowler), most, "blocked %s: at most %d attack (one pump per real Garbage)" % [blocked, most])
		assert_eq(_count(game, 1, KIND.GARBAGE), 1 if blocked else (0 if game.get_attack(prowler) == 4 else 1))
