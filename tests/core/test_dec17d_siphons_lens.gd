extends GutTest
## Dec 17 day, Part C: Siphon's Lens also gives 1 energy of any Path each turn. It keeps the extra card and Max HP -2. The energy
## is the game's own "energy of any Path" (the floating pool an "add one energy of any Path" ability fills): spent like any
## energy on any pip or generic cost, gone at the end of the turn, never piling up.

const TEXT: String = "You draw an extra card each turn and gain 1 energy of any Path each turn. Max HP -2."


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game()


func _lens() -> EquipmentData:
	return Session.content.equipment_piece("siphons_lens")


func _source(piece: EquipmentData) -> ModifierSource:
	return CardBuilder.modifier_source(piece.source_name, ModifierSource.SourceKind.EQUIPMENT, piece.modifiers)


func _game(p0_gear: Array[ModifierSource], p1_gear: Array[ModifierSource] = []) -> GameState:
	var options: GameOptions = GameOptions.new()
	options.rng_seed = 5
	options.first_player = 0
	var game: GameState = GameState.new(options)
	game.add_player(PlayerSetup.create(GameFactory.make_deck(), null, p0_gear, "P0"))
	game.add_player(PlayerSetup.create(GameFactory.make_deck(), null, p1_gear, "P1"))
	game.start()
	while game.stage == GameState.Stage.MULLIGAN:
		game.keep_hand(game.awaiting_player())
	return game


func _end_turn(game: GameState) -> void:
	GameFactory.pass_turn(game)


func test_the_piece_says_and_holds_the_new_effect() -> void:
	var lens: EquipmentData = _lens()
	assert_eq(lens.description, TEXT, "the owner's text")
	assert_eq(GearText.effect(lens), TEXT, "the tooltip, the compare panel, the loadouts box and the battle's gear readout all show this line")
	assert_string_contains(GearText.tooltip(lens), TEXT)
	assert_string_contains(EquipmentCompare.tooltip(lens, null), TEXT)
	var kinds: Dictionary = {}
	for modifier: Modifier in lens.modifiers:
		kinds[modifier.kind] = modifier
	assert_eq((kinds[Modifier.Kind.MAX_HP] as Modifier).value, -2, "Max HP -2 stays")
	assert_eq((kinds[Modifier.Kind.EXTRA_DRAWS] as Modifier).value, 1, "the extra card stays")
	var each_turn: Modifier = kinds.get(Modifier.Kind.START_OF_TURN_EFFECT) as Modifier
	assert_not_null(each_turn, "and the energy is a start-of-turn effect")
	if each_turn != null:
		assert_eq(each_turn.effect.op, CardEnums.EffectOp.ADD_ENERGY)
		assert_eq(each_turn.effect.target, CardEnums.TargetKind.CONTROLLER)
		assert_eq(each_turn.effect.amount, 1)
	assert_eq(lens.modifiers.size(), 3)
	assert_eq(lens.slot, EquipmentData.Slot.RELIC, "one relic slot: it cannot be worn twice")
	# the piece written in code (the generator's source) says the same
	var built: EquipmentData = ProgressionContent.zone_equipment().get("siphons_lens") as EquipmentData
	if built != null:
		assert_string_contains(built.description, TEXT)
		assert_eq(built.modifiers.size(), 3)


func test_one_energy_of_any_path_on_each_of_the_wearers_turns() -> void:
	var game: GameState = _game([_source(_lens())] as Array[ModifierSource])
	var me: PlayerState = game.players[0]
	assert_eq(game.active, 0)
	assert_eq(me.pool, [PlayerState.POOL_ANY] as Array[int], "turn 1: one energy of any Path")
	assert_eq(game.players[1].pool.size(), 0, "the opponent gets none")
	assert_eq(game.energy_available(0), 1, "with no Infrastructure out it is 1 energy to spend")
	for path: Affinity.Type in [Affinity.Type.BEEFCAKE, Affinity.Type.GOURMAND, Affinity.Type.NECROCRAT, Affinity.Type.REFUSEMANCER]:
		assert_true(game.can_pay_energy(0, 0, [path] as Array[Affinity.Type]), "it pays a %s pip" % Affinity.display_name(path))
	assert_true(game.can_pay_energy(0, 1, [] as Array[Affinity.Type]), "or a generic cost")
	assert_false(game.can_pay_energy(0, 1, [Affinity.Type.BEEFCAKE] as Array[Affinity.Type]), "one energy, not two")
	_end_turn(game)
	assert_eq(game.active, 1)
	assert_eq(me.pool.size(), 0, "unspent, it is gone at the end of the turn")
	assert_eq(game.players[1].pool.size(), 0, "and the opponent's turn gives nobody any")
	_end_turn(game)
	assert_eq(game.active, 0)
	assert_eq(me.pool, [PlayerState.POOL_ANY] as Array[int], "the next turn: one again, never two")


func test_the_extra_card_and_the_max_hp_are_as_before() -> void:
	var with: GameState = _game([_source(_lens())] as Array[ModifierSource])
	var bare: GameState = _game([] as Array[ModifierSource])
	assert_eq(with.players[0].max_hp - bare.players[0].max_hp, -2)
	_end_turn(with)
	_end_turn(bare)
	var deck_with: int = with.players[0].deck.size()
	var deck_bare: int = bare.players[0].deck.size()
	_end_turn(with)
	_end_turn(bare)
	assert_eq((deck_with - with.players[0].deck.size()) - (deck_bare - bare.players[0].deck.size()), 1, "one extra card at the start of the wearer's turn")


func test_it_adds_to_other_energy_and_stacks_plainly() -> void:
	# with an "add one energy of any Path" already floating: both are there
	var game: GameState = _game([_source(_lens())] as Array[ModifierSource])
	game.players[0].pool.append(int(Affinity.Type.GOURMAND))
	assert_eq(game.energy_available(0), 2)
	assert_true(game.can_pay_energy(0, 0, [Affinity.Type.GOURMAND, Affinity.Type.NECROCRAT] as Array[Affinity.Type]), "a Path energy and the Lens's any-Path energy pay two different pips")
	# two sources of the effect (it cannot happen with one relic slot; a rule or a second piece with the same effect would add up)
	var twice: GameState = _game([_source(_lens()), _source(_lens())] as Array[ModifierSource])
	assert_eq(twice.players[0].pool.size(), 2, "the effect has no hidden cap: each source gives its own energy")
	# the Phial of First Water's cost cut and the Lens's energy are different things and both apply
	var phial: EquipmentData = Session.content.equipment_piece("first_water_phial")
	var both: GameState = _game([_source(_lens()), _source(phial)] as Array[ModifierSource])
	assert_eq(both.players[0].pool.size(), 1)
	assert_eq(both.players[0].max_hp - _game([] as Array[ModifierSource]).players[0].max_hp, 1, "-2 and +3")


func test_an_effect_with_no_amount_or_aimed_at_a_unit_gives_nothing() -> void:
	var game: GameState = _game([] as Array[ModifierSource])
	var none: EffectData = EffectData.new()
	none.op = CardEnums.EffectOp.ADD_ENERGY
	none.target = CardEnums.TargetKind.CONTROLLER
	none.amount = 0
	EffectResolver.resolve(game, none, EffectContext.make(0, 0))
	assert_eq(game.players[0].pool.size(), 0)
	none.amount = 2
	EffectResolver.resolve(game, none, EffectContext.make(0, 1))
	assert_eq(game.players[1].pool, [PlayerState.POOL_ANY, PlayerState.POOL_ANY] as Array[int], "the controller of the effect gets it")
	assert_eq(game.players[0].pool.size(), 0)
