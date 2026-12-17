extends GutTest
## Dec 16 night: the Seasoning Station pumps every token (Part B), the loop limit on one chain of abilities (Part C4), and the
## turn / action cap with its state dump that every fight of the smokes and sims runs under (Part C1).

const DUMP_DIR: String = "user://test_hang_dumps"


func before_each() -> void:
	CardSet.load_all()
	FightCap.dump_dir = DUMP_DIR
	FightCap.capped.clear()
	FightCap.dump_paths.clear()
	FightCap.dumps_written = 0


func after_each() -> void:
	FightCap.dump_dir = "res://_logs/hang"
	FightCap.capped.clear()
	FightCap.dump_paths.clear()
	FightCap.dumps_written = 0
	if DirAccess.dir_exists_absolute(DUMP_DIR):
		for file: String in DirAccess.get_files_at(DUMP_DIR):
			DirAccess.remove_absolute(DUMP_DIR.path_join(file))
		DirAccess.remove_absolute(DUMP_DIR)


# ---- Part B: Seasoning Station (G-14) -----------------------------------------------------

func test_the_station_reads_tokens_you_control() -> void:
	var station: CardData = CardSet.card("G-14")
	assert_true(station.rules_text.contains("Tokens you control get +1/+1."), station.rules_text)
	assert_false(station.rules_text.contains("Golem tokens"), station.rules_text)


func test_every_token_of_yours_gets_plus_one_plus_one_and_only_yours() -> void:
	var game: GameState = GameFactory.blank_game()
	var golem: CardInstance = game.create_token(0, CardSet.card("T-05"))
	var rat: CardInstance = game.create_token(0, CardSet.card("T-02"))
	var theirs: CardInstance = game.create_token(1, CardSet.card("T-02"))
	var plain: CardInstance = GameFactory.add_to_field(game, 0, GameFactory.vanilla(3, 3))
	assert_eq([game.get_attack(rat), game.get_defense(rat)], [1, 1])
	GameFactory.add_to_field(game, 0, CardSet.card("G-14"))
	assert_eq([game.get_attack(golem), game.get_defense(golem)], [4, 4], "a Golem token, as before")
	assert_eq([game.get_attack(rat), game.get_defense(rat)], [2, 2], "and now a Rat too")
	assert_eq([game.get_attack(theirs), game.get_defense(theirs)], [1, 1], "not the opponent's tokens")
	assert_eq([game.get_attack(plain), game.get_defense(plain)], [3, 3], "not a unit that is no token")


func test_tokens_made_later_get_it_and_it_stops_when_the_station_leaves() -> void:
	var game: GameState = GameFactory.blank_game()
	var station: CardInstance = GameFactory.add_to_field(game, 0, CardSet.card("G-14"))
	var later: CardInstance = game.create_token(0, CardSet.card("T-02"))
	assert_eq([game.get_attack(later), game.get_defense(later)], [2, 2], "a token created after the Station")
	# a copy of a unit made as a token counts as a token as well
	var copy: CardInstance = game.create_token(0, GameFactory.vanilla(2, 2), true)
	assert_eq([game.get_attack(copy), game.get_defense(copy)], [3, 3], "a token copy of a unit")
	# two Stations stack
	var second: CardInstance = GameFactory.add_to_field(game, 0, CardSet.card("G-14"))
	assert_eq([game.get_attack(later), game.get_defense(later)], [3, 3], "two Stations: +2/+2")
	assert_true(game.destroy_permanent(second))
	assert_true(game.destroy_permanent(station))
	game.check_state()
	assert_true(game.players[0].units().has(later), "the Rat lives on at 1/1 (it took no damage)")
	assert_eq([game.get_attack(later), game.get_defense(later)], [1, 1], "the bonus ends when the Station leaves play")
	assert_eq([game.get_attack(copy), game.get_defense(copy)], [2, 2])


func test_a_damaged_token_dies_when_the_station_that_kept_it_up_leaves() -> void:
	var game: GameState = GameFactory.blank_game()
	var station: CardInstance = GameFactory.add_to_field(game, 0, CardSet.card("G-14"))
	var rat: CardInstance = game.create_token(0, CardSet.card("T-02"))
	game.deal_damage_to_unit(0, rat, 1)
	game.check_state()
	assert_true(game.players[0].units().has(rat), "2 defense, 1 damage: alive")
	game.destroy_permanent(station)
	game.check_state()
	assert_false(game.players[0].units().has(rat), "1 defense, 1 damage: gone, as any +1/+1 that ends")


# ---- Part C4: the loop limit ---------------------------------------------------------------

func test_a_normal_play_is_far_under_the_loop_limit() -> void:
	assert_gte(AbilityRunner.MAX_CHAIN, 1000, "generous: no legal play comes near it")
	var game: GameState = GameFactory.blank_game()
	GameFactory.add_infrastructure_cards(game, 0, 6)
	game.players[0].hp = 5
	var hauler: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card("B-13"))
	var before: int = game.players[0].hp
	assert_true(game.play_card(0, hauler.uid))
	assert_ne(game.players[0].hp, before, "its enter effect ran")
	assert_lt(game.chain_count, 10)
	assert_eq(game.chain_cuts, 0)


func test_a_chain_past_the_limit_is_cut_and_the_game_goes_on() -> void:
	var game: GameState = GameFactory.blank_game()
	GameFactory.add_infrastructure_cards(game, 0, 30)
	game.players[0].hp = 5
	# as if a runaway chain were in hand: one more ability is refused, counted once, and nothing else breaks
	game.trigger_depth = 1
	game.chain_count = AbilityRunner.MAX_CHAIN
	var first: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card("B-13"))
	var before: int = game.players[0].hp
	assert_true(game.play_card(0, first.uid), "the card is still played")
	assert_eq(game.players[0].hp, before, "but the chain's next ability is dropped")
	assert_eq(game.chain_cuts, 1)
	var again: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card("B-13"))
	game.play_card(0, again.uid)
	assert_eq(game.chain_cuts, 1, "one cut per chain, however long it would have run")
	# the chain ends; the next one starts from zero and resolves as usual
	game.trigger_depth = 0
	var next: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card("B-13"))
	before = game.players[0].hp
	assert_true(game.play_card(0, next.uid))
	assert_ne(game.players[0].hp, before, "a new chain runs")
	assert_false(game.is_over())


# ---- Part C1: the fight cap -----------------------------------------------------------------

func test_a_fight_past_the_action_cap_fails_with_a_state_dump() -> void:
	var game: GameState = GameFactory.new_game(77)
	var cap: FightCap = FightCap.begin(game, "test fight seed 77")
	var allowed: int = 0
	while cap.step("pass"):
		allowed += 1
		if allowed > FightCap.MAX_ACTIONS + 5:
			break
	assert_eq(allowed, FightCap.MAX_ACTIONS, "5,000 actions, then it stops")
	assert_true(cap.over)
	assert_eq(FightCap.capped.size(), 1)
	assert_eq(FightCap.dump_paths.size(), 1)
	var text: String = FileAccess.get_file_as_string(FightCap.dump_paths[0])
	for needed: String in ["test fight seed 77", "seed ", "turn ", "hand (", "field (", "rules:", "the last 50 actions"]:
		assert_true(text.contains(needed), "the dump has '%s'" % needed)
	cap.end()


func test_a_fight_past_the_turn_cap_fails() -> void:
	var game: GameState = GameFactory.new_game(5)
	var cap: FightCap = FightCap.begin(game, "long fight")
	game.turn = FightCap.MAX_TURNS + 1
	assert_false(cap.step("end turn"), "over 60 turns: stopped")
	assert_true(cap.why.contains("turn"), cap.why)
	assert_eq(FightCap.capped.size(), 1)
	cap.end()


func test_a_fight_that_stops_without_ending_is_a_failure_too() -> void:
	var game: GameState = GameFactory.new_game(5)
	var cap: FightCap = FightCap.begin(game, "stuck fight")
	assert_true(cap.step("something"))
	cap.finish()  # the caller's loop gave up with the game still going
	assert_eq(FightCap.capped.size(), 1)
	assert_eq(FightCap.dump_paths.size(), 1)


func test_a_fight_that_ends_writes_nothing() -> void:
	var game: GameState = GameFactory.new_game(5)
	var cap: FightCap = FightCap.begin(game, "short fight")
	for _i: int in range(20):
		assert_true(cap.step("something"))
	cap.end()
	assert_eq(FightCap.capped.size(), 0)
	assert_eq(FightCap.dump_paths.size(), 0)


func test_the_sims_report_a_capped_game_as_capped() -> void:
	var source: String = FileAccess.get_file_as_string("res://core/sim/balance_sim.gd")
	assert_true(source.contains("FightCap.begin("), "every simulated game runs under the cap")
	assert_true(FileAccess.get_file_as_string("res://tools/draft_smoke_tool.gd").contains("FightCap.begin("), "and every fight of the draft smoke")


# ---- Part C3: the slow fight the hunt caught (seed 9003, game 22: 30 units against 19, 25 s a step) -----------------------------------


func _wide_board(mine: int, theirs: int) -> GameState:
	var game: GameState = GameFactory.blank_game(9003022)
	for index: int in range(mine):
		GameFactory.add_to_field(game, 0, GameFactory.vanilla(4 + index % 5, 2 + index % 5))
	for index: int in range(theirs):
		GameFactory.add_to_field(game, 1, GameFactory.vanilla(3 + index % 4, 4 + index % 4))
	return game


func test_scoring_a_board_of_thirty_units_against_nineteen_stays_cheap() -> void:
	var game: GameState = _wide_board(30, 19)
	var scorer: AIEvaluator = AIEvaluator.new(AIPersonality.new())
	scorer.package_sims = 0
	var started: int = Time.get_ticks_usec()
	scorer.evaluate(game, 0)
	var took_ms: float = float(Time.get_ticks_usec() - started) / 1000.0
	# before: up to 1 + 30 + 29 + ... packages for each of the two estimates (hundreds); now 1 + 6 rounds of 10 at most, each
	assert_lt(scorer.package_sims, 2 * (1 + AIEvaluator.WIDE_ROUNDS * AIEvaluator.WIDE_CANDIDATES) + 1, "the work of one score is bounded (%d packages)" % scorer.package_sims)
	assert_lt(took_ms, 40.0, "and one score takes a few milliseconds, not 150 (%.1f ms)" % took_ms)


func test_a_whole_decision_on_that_board_takes_no_longer_than_a_breath() -> void:
	var game: GameState = _wide_board(30, 19)
	var personality: AIPersonality = AIPersonality.new()
	personality.skill = 2
	var ai: AIPlayer = AIPlayer.new(personality)
	ai.deterministic = true
	var started: int = Time.get_ticks_msec()
	var action: GameAction = ai.choose_action(game)
	var took: float = float(Time.get_ticks_msec() - started) / 1000.0
	assert_not_null(action)
	assert_lt(took, 8.0, "a Boss-skill decision counted by nodes (it took 42 s): %.1f s" % took)


func test_an_ordinary_board_is_scored_as_before() -> void:
	# up to WIDE_PACKAGE attackers the estimate tries every attacker in every round, as it always did
	var game: GameState = _wide_board(AIEvaluator.WIDE_PACKAGE, 6)
	var scorer: AIEvaluator = AIEvaluator.new(AIPersonality.new())
	var attackers: Array[CardInstance] = game.players[0].units()
	var blockers: Array[CardInstance] = game.players[1].units()
	scorer.package_sims = 0
	var estimate: Dictionary = scorer.attack_estimate(game, 0, attackers, blockers, -1, 200)
	assert_gt(scorer.package_sims, AIEvaluator.WIDE_PACKAGE, "the full search ran: every attacker tried out of the package (%d packages)" % scorer.package_sims)
	assert_true(estimate.has("face") and estimate.has("raw_face"))
