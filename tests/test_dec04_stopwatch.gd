extends CardTestBase
## Dec 4, Part B: Quota's Stopwatch - "You always go first. Restore 1 HP at the start of each of your turns. The first
## Infrastructure you play each duel gives one extra resource."

const ID: String = "quotas_stopwatch"


func _piece() -> EquipmentData:
	return GearAudit.pieces()[ID] as EquipmentData


func _kinds() -> Array[int]:
	var result: Array[int] = []
	for modifier: Modifier in _piece().modifiers:
		result.append(int(modifier.kind))
	return result


func test_the_text_is_the_owners() -> void:
	assert_eq(_piece().description, "You always go first. Restore 1 HP at the start of each of your turns. The first Infrastructure you play each duel gives one extra resource.")
	var kinds: Array[int] = _kinds()
	assert_eq(kinds.size(), 3)
	assert_has(kinds, int(Modifier.Kind.ALWAYS_FIRST))
	assert_has(kinds, int(Modifier.Kind.START_OF_TURN_EFFECT))
	assert_has(kinds, int(Modifier.Kind.FIRST_INFRASTRUCTURE_EXTRA_RESOURCE))
	assert_does_not_have(kinds, int(Modifier.Kind.MAX_HP), "no Max HP any more")
	assert_does_not_have(kinds, int(Modifier.Kind.FIRST_TURN_EXTRA_DRAW), "no extra card any more")
	# the generated resource file says the same
	var saved: EquipmentData = Session.content.equipment_piece(ID) if Session.content != null else null
	if saved != null:
		assert_eq(saved.description, _piece().description)


func _duel(forced_first: int, mine: bool, theirs: bool) -> GameState:
	var options: GameOptions = GameOptions.new()
	options.rng_seed = 11
	options.first_player = forced_first
	options.free_mulligan = false
	var game: GameState = GameState.new(options)
	for seat: int in range(2):
		var deck: Deck = Deck.new()
		for _copy: int in range(30):
			deck.cards.append(ContentLibrary.load_all().infrastructure[int(Affinity.Type.BEEFCAKE)] as CardData)
		var sources: Array[ModifierSource] = []
		if (seat == 0 and mine) or (seat == 1 and theirs):
			sources.append(_piece())
		var profile: PlayerProfile = PlayerProfile.new()
		game.add_player(PlayerSetup.create(deck, profile, sources, "P%d" % seat))
	game.start()
	return game


func test_the_wearer_goes_first_with_no_coin_flip() -> void:
	for seed_value: int in range(6):
		assert_eq(_duel(-1, true, false).first_player, 0)
		assert_eq(_duel(-1, false, true).first_player, 1)


func test_the_wearer_goes_first_in_a_puzzle_or_a_scripted_fight_that_put_the_opponent_first() -> void:
	assert_eq(_duel(1, false, false).first_player, 1, "the fight's own order without the Stopwatch")
	assert_eq(_duel(1, true, false).first_player, 0, "the player who always goes first goes first there too")
	assert_eq(_duel(0, true, false).first_player, 0)


func test_when_both_sides_go_first_the_old_rule_stands() -> void:
	# a fixed order stays as the fight fixed it; with none it is the coin flip it always was (D92)
	assert_eq(_duel(1, true, true).first_player, 1)
	assert_eq(_duel(0, true, true).first_player, 0)
	var seen: Dictionary = {}
	for seed_value: int in range(24):
		var options: GameOptions = GameOptions.new()
		options.rng_seed = seed_value + 1
		options.first_player = -1
		options.free_mulligan = false
		var game: GameState = GameState.new(options)
		for seat: int in range(2):
			var deck: Deck = Deck.new()
			for _copy: int in range(30):
				deck.cards.append(ContentLibrary.load_all().infrastructure[int(Affinity.Type.BEEFCAKE)] as CardData)
			game.add_player(PlayerSetup.create(deck, PlayerProfile.new(), [_piece()] as Array[ModifierSource], "P%d" % seat))
		game.start()
		seen[game.first_player] = true
	assert_eq(seen.size(), 2, "a coin flip: both seats come up")


func test_one_hp_comes_back_at_the_start_of_each_of_the_wearers_turns_only() -> void:
	var game: GameState = _duel(-1, true, false)
	game.players[0].hp -= 5
	game.players[1].hp -= 5
	var mine: int = game.players[0].hp
	var theirs: int = game.players[1].hp
	game._fire_start_of_turn_effects(1)
	assert_eq(game.players[0].hp, mine, "not on the opponent's turn")
	assert_eq(game.players[1].hp, theirs, "and the opponent gets nothing")
	game._fire_start_of_turn_effects(0)
	assert_eq(game.players[0].hp, mine + 1)
	game._fire_start_of_turn_effects(0)
	assert_eq(game.players[0].hp, mine + 2)
	# never over the maximum
	game.players[0].hp = game.players[0].max_hp
	game._fire_start_of_turn_effects(0)
	assert_eq(game.players[0].hp, game.players[0].max_hp)


func _iron(game: GameState, seat: int) -> int:
	return ResourceRules.of_player(game, seat, [ResourceKind.Kind.IRON] as Array[ResourceKind.Kind]).size()


func test_the_first_infrastructure_of_the_duel_gives_one_extra_of_what_it_makes_once() -> void:
	var game: GameState = _duel(-1, true, false)
	assert_eq(game.active, 0)
	assert_eq(_iron(game, 0), 0)
	assert_true(game.play_infrastructure(0, game.players[0].hand[0].uid))
	assert_eq(_iron(game, 0), 2, "a Powerhouse makes one Iron; the first one makes two")
	# without the Stopwatch: the usual one
	var plain: GameState = _duel(0, false, false)
	assert_true(plain.play_infrastructure(0, plain.players[0].hand[0].uid))
	assert_eq(_iron(plain, 0), 1)
	# once per duel: a wearer whose first Infrastructure is already down gets the usual one from the next
	# (the gear audit plays the real second Infrastructure a turn later: tools/card_audit/gear.json)
	var entry: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(GearAudit.EXPECTED)) as Dictionary)[ID] as Dictionary
	var steps: Array = ((entry["cases"] as Array)[1] as Dictionary)["do"] as Array
	assert_eq(steps, ["myplay infra B", "= res me iron +2", "nextturn", "myplay infra B", "= res me iron +3", "= res me garbage +0"], "two from the first, one from the second")


func test_the_opponent_gets_no_extra_from_my_stopwatch() -> void:
	var game: GameState = _duel(-1, false, true)
	assert_eq(game.active, 1, "the wearer is seat 1 here")
	assert_true(game.play_infrastructure(1, game.players[1].hand[0].uid))
	assert_eq(_iron(game, 1), 2)
	assert_eq(_iron(game, 0), 0)


func test_the_gear_audit_expects_the_new_text() -> void:
	var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(GearAudit.EXPECTED)) as Dictionary
	var entry: Dictionary = expected[ID] as Dictionary
	assert_has(entry["start"] as Array, "first")
	assert_has(entry["start"] as Array, "maxhp +0")
	assert_eq((entry["cases"] as Array).size(), 2)
