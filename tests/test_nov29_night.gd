extends GutTest
## Nov 29 night, Part B: the owner's decisions.
##   4. Card rewards by where you are: an offer after a fight leans to the enemy's Paths (the zone's Path in a Path zone), 70 % /
##      20 % Pathless / 10 % any other Path (`RewardPaths`); in drafts every offer comes only from the draft deck's Paths plus
##      Pathless; the Path chosen at the start decides the starting deck and nothing else.
##   5. Every pack of the level track above level 17 is a Gilded General Pack.
##   6. High Rollers' three-win prize is 600 gold and 300 XP.
## (Decision 2, the Draft of the Day, is in tests/test_nov29_decisions.gd.)

const P := Affinity.Type
const DRAWS: int = 400

var content: ContentSet


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(P.GOURMAND)
	Session.pending_popups.clear()
	Session.draft = null
	content = Session.content
	DraftRules.reload()


func after_each() -> void:
	# (not leave_zone(): it travels to the town scene, whose camera then stays in the tree for the tests that follow)
	Session.zone_run = null
	Session.pending_popups.clear()
	Session.draft = null
	Session.draft_dungeon_active = false
	Session.dungeon_key = ""


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _context(recipe: String, enemy: String = "A Test Foe") -> BattleContext:
	var context: BattleContext = BattleContext.new()
	context.game = GameFactory.new_game(5, null, ZoneDecks.from_recipe(Session.content, "foe", EnemyDecks.recipe(recipe, 16)))
	context.enemy_name = enemy
	context.won = true
	return context


## The shares of SOURCE / PATHLESS / OTHER over many offers made by `draw` (a Callable taking a seed, returning cards).
func _shares(draw: Callable, source: Array[Affinity.Type]) -> Array[float]:
	var counts: Array[int] = [0, 0, 0, 0]
	var total: int = 0
	for seed_value: int in range(1, DRAWS + 1):
		for card: CardData in draw.call(seed_value) as Array[CardData]:
			counts[RewardPaths.group_of(card, source)] += 1
			total += 1
	assert_gt(total, DRAWS, "cards were offered")
	return [float(counts[0]) / float(total), float(counts[1]) / float(total), float(counts[2]) / float(total), float(counts[3]) / float(total)]


func _assert_70_20_10(shares: Array[float], where: String) -> void:
	assert_almost_eq(shares[RewardPaths.Group.SOURCE], RewardPaths.SOURCE_SHARE, 0.06, "%s: about 70 %% the fight's Paths" % where)
	assert_almost_eq(shares[RewardPaths.Group.PATHLESS], RewardPaths.PATHLESS_SHARE, 0.06, "%s: about 20 %% Pathless" % where)
	assert_almost_eq(shares[RewardPaths.Group.OTHER], RewardPaths.ANY_SHARE, 0.05, "%s: about 10 %% any other Path" % where)
	assert_eq(shares[RewardPaths.Group.NONE], 0.0, "%s: no multi-Path card that is not the fight's" % where)


# ---- the weights themselves ------------------------------------------------------------------------------------------------------


func test_the_weights_are_seventy_twenty_ten() -> void:
	assert_eq(RewardPaths.SOURCE_SHARE, 0.70)
	assert_eq(RewardPaths.PATHLESS_SHARE, 0.20)
	assert_eq(RewardPaths.ANY_SHARE, 0.10)
	assert_almost_eq(RewardPaths.SOURCE_SHARE + RewardPaths.PATHLESS_SHARE + RewardPaths.ANY_SHARE, 1.0, 0.0001)


func test_the_source_is_the_zone_and_the_enemy_or_the_enemy_alone() -> void:
	var beef: Array[Affinity.Type] = [P.BEEFCAKE]
	var mixed: Array[Affinity.Type] = [P.GOURMAND, P.NECROCRAT]
	var none: Array[Affinity.Type] = []
	assert_eq(RewardPaths.source(beef, P.BEEFCAKE), [P.BEEFCAKE] as Array[Affinity.Type], "a Beefcake foe in the Beefcake zone")
	assert_eq(RewardPaths.source(none, P.BEEFCAKE), [P.BEEFCAKE] as Array[Affinity.Type], "a Pathless foe in the Beefcake zone: the zone's Path")
	assert_eq(RewardPaths.source([P.NECROCRAT] as Array[Affinity.Type], P.BEEFCAKE), [P.BEEFCAKE, P.NECROCRAT] as Array[Affinity.Type], "a visiting one-Path foe: the zone's Path and its own")
	assert_eq(RewardPaths.source(mixed, P.BEEFCAKE), mixed, "a mixed-Path foe: its own Paths, wherever it is")
	assert_eq(RewardPaths.source(mixed), mixed, "no zone Path (the Capital, the postgame): the enemy deck's Paths")
	assert_eq(RewardPaths.source(none), none)


func test_a_group_with_no_cards_hands_its_share_to_the_others() -> void:
	var none: Array[Affinity.Type] = []
	var shares: Array[float] = _shares(func(seed_value: int) -> Array[CardData]:
		return RewardGenerator.card_choices(content, Session.profile, _rng(seed_value), 3, false, {}, none), none)
	assert_eq(shares[RewardPaths.Group.SOURCE], 0.0)
	assert_almost_eq(shares[RewardPaths.Group.PATHLESS], 2.0 / 3.0, 0.07, "two Pathless cards for every card of a Path")
	assert_almost_eq(shares[RewardPaths.Group.OTHER], 1.0 / 3.0, 0.07)


# ---- an ordinary fight's three cards and an elite's or boss's pick, by place ------------------------------------------------------


func test_in_a_zone_the_offer_is_mostly_the_zones_path() -> void:
	Session.begin_zone_visit(GainlandsZone.ID)
	assert_eq(Session.offer_zone_path(), P.BEEFCAKE)
	var context: BattleContext = _context("beefcake_rush")
	var source: Array[Affinity.Type] = Session.offer_paths(context)
	assert_eq(source, [P.BEEFCAKE] as Array[Affinity.Type], "in the Beefcake zone, Beefcake cards")
	_assert_70_20_10(_shares(func(seed_value: int) -> Array[CardData]:
		return RewardGenerator.card_choices(content, Session.profile, _rng(seed_value), 3, false, {}, source), source), "an ordinary fight in the Gainlands")
	_assert_70_20_10(_shares(func(seed_value: int) -> Array[CardData]:
		return RewardPicks.choose(content, _rng(seed_value), source, P.NEUTRAL, 12, false, false), source), "an elite's pick in the Gainlands")
	# the player's own Path (Gourmand here) weighs nothing: it shares the 10 % with the two other Paths
	var gourmand: int = 0
	var total: int = 0
	for seed_value: int in range(1, DRAWS + 1):
		for card: CardData in RewardGenerator.card_choices(content, Session.profile, _rng(seed_value), 3, false, {}, source):
			total += 1
			if card.is_on_path(P.GOURMAND):
				gourmand += 1
	assert_lt(float(gourmand) / float(total), 0.08, "the starting Path does not lean the offer")


func test_every_path_zone_offers_its_own_path() -> void:
	var expected: Dictionary = {GainlandsZone.ID: P.BEEFCAKE, BuffetZone.ID: P.GOURMAND, HeapZone.ID: P.REFUSEMANCER, DnaZone.ID: P.NECROCRAT}
	for zone_id: String in expected.keys():
		Session.begin_zone_visit(zone_id)
		assert_eq(Session.offer_zone_path(), expected[zone_id] as Affinity.Type, zone_id)
		Session.zone_run = null
	assert_eq(Session.offer_zone_path(), P.NEUTRAL, "Crosspath has no Path")


func test_in_the_capital_the_offer_follows_the_enemy_deck() -> void:
	Session.begin_zone_visit(CapitalZone.ID)
	assert_eq(Session.offer_zone_path(), P.NEUTRAL, "the Capital has no Path of its own")
	var context: BattleContext = _context("necro_control")
	var source: Array[Affinity.Type] = Session.offer_paths(context)
	assert_eq(source, RewardPicks.deck_paths(Session.foe_deck_of(context.game)), "the enemy deck's Paths")
	assert_true(source.has(P.NECROCRAT))
	_assert_70_20_10(_shares(func(seed_value: int) -> Array[CardData]:
		return RewardGenerator.card_choices(content, Session.profile, _rng(seed_value), 3, false, {}, source), source), "a fight in the Capital")
	_assert_70_20_10(_shares(func(seed_value: int) -> Array[CardData]:
		return RewardPicks.choose(content, _rng(seed_value), source, P.NEUTRAL, 22, true, false), source), "a boss's pick in the Capital")


func test_in_the_postgame_the_offer_follows_the_enemy_deck_even_inside_a_zone() -> void:
	Session.begin_zone_visit(GainlandsZone.ID)
	Session.run = DungeonRun.new()
	Session.dungeon_map = DungeonMap.new()
	Session.dungeon_key = "S-BEEF"  # Swolympus: a postgame dungeon that stands in the Gainlands
	assert_true(Session.in_dungeon())
	assert_eq(Session.offer_zone_path(), P.NEUTRAL, "a postgame dungeon uses the enemy deck's Paths, not the zone's")
	var context: BattleContext = _context("necro_control")
	var source: Array[Affinity.Type] = Session.offer_paths(context)
	assert_false(source.has(P.BEEFCAKE), "no Beefcake lean in Swolympus against a Necrocrat deck")
	assert_true(source.has(P.NECROCRAT))
	_assert_70_20_10(_shares(func(seed_value: int) -> Array[CardData]:
		return RewardPicks.choose(content, _rng(seed_value), source, P.NEUTRAL, 26, true, false), source), "a postgame boss's pick")
	# the zone's own dungeon does lean to the zone
	Session.dungeon_key = GainlandsZone.ID
	assert_eq(Session.offer_zone_path(), P.BEEFCAKE, "the House of Gains is the Gainlands")
	Session.run = null
	Session.dungeon_map = null


func test_a_mixed_path_enemy_offers_its_own_paths_and_its_two_path_cards() -> void:
	var mixed: Array[Affinity.Type] = [P.BEEFCAKE, P.GOURMAND]
	var source: Array[Affinity.Type] = RewardPaths.source(mixed, P.NECROCRAT)
	assert_eq(source, mixed, "not the zone's Path")
	var two_path: int = 0
	for seed_value: int in range(1, DRAWS + 1):
		var owned: Dictionary = {}
		for card: CardData in RewardPicks.choose(content, _rng(seed_value), source, P.NEUTRAL, 20, true, false, owned):
			var paths: Array[Affinity.Type] = card.paths()
			if paths.size() > 1:
				two_path += 1
				for path: Affinity.Type in paths:
					assert_true(mixed.has(path), "%s: a multi-Path card is offered only when all its Paths are the foe's" % card.id)
	assert_gt(two_path, 0, "a two-Path foe offers its two-Path cards")


func test_the_world_pick_after_an_elite_uses_the_rule() -> void:
	Session.begin_zone_visit(HeapZone.ID)
	var counts: Array[int] = [0, 0, 0, 0]
	var source: Array[Affinity.Type] = [P.REFUSEMANCER]
	for round_index: int in range(60):
		var context: BattleContext = _context("refuse_rats", "Elite %d" % round_index)
		context.is_graveyard_boss = true  # a world boss: the pick of three
		Session.pending_popups.clear()
		Session.queue_world_pick(context)
		assert_eq(Session.offer_paths(context), source, "the Dump's Path (and the foe's)")
		for card: CardData in (Session.pending_popups[0] as RewardSummary).card_choices:
			counts[RewardPaths.group_of(card, source)] += 1
	var total: float = float(counts[0] + counts[1] + counts[2] + counts[3])
	assert_gt(float(counts[RewardPaths.Group.SOURCE]) / total, 0.55, "mostly Refusemancer cards in the Verdant Dump, for a Gourmand hero")


# ---- drafts ---------------------------------------------------------------------------------------------------------------------


func _draft(paths: Array[int], picks: Array[String]) -> DraftState:
	var state: DraftState = DraftState.new()
	state.challenge_id = DraftArena.CLASSIC_ID
	state.paths = paths.duplicate()
	state.seed = 77
	state.two_path_ok = true
	state.multi_path_ok = true
	for id: String in picks:
		state.cards.append(id)
	return state


func _first_of(path: Affinity.Type, count: int) -> Array[String]:
	var result: Array[String] = []
	var ids: Array = content.cards.keys()
	ids.sort()
	for id: Variant in ids:
		var card: CardData = content.cards[id] as CardData
		if result.size() < count and RewardPicks.is_pure_path(card, path) and DraftEngine.card_allowed(card, [int(path)] as Array[int], true, true):
			result.append(str(id))
	return result


func test_a_draft_offer_comes_only_from_the_draft_decks_paths() -> void:
	# a four-Path draft whose deck holds Gourmand and Refusemancer cards only
	var picks: Array[String] = _first_of(P.GOURMAND, 10) + _first_of(P.REFUSEMANCER, 10)
	var state: DraftState = _draft([int(P.BEEFCAKE), int(P.GOURMAND), int(P.NECROCRAT), int(P.REFUSEMANCER)] as Array[int], picks)
	var deck_paths: Array[int] = DraftEngine.deck_paths(content, state)
	assert_eq(deck_paths, [int(P.GOURMAND), int(P.REFUSEMANCER)] as Array[int], "the Paths of the deck as it stands")
	var seen: int = 0
	for room: int in range(1, 31):
		for high: bool in [false, true]:
			DraftEngine.make_dungeon_offer(content, state, room, high)
			for id: Variant in state.offer.get("options", []) as Array:
				seen += 1
				for path: Affinity.Type in content.card(str(id)).paths():
					assert_true(deck_paths.has(int(path)), "the pick after a fight: %s is of the deck's Paths or Pathless" % str(id))
		DraftEngine.make_trade_offer(content, state, room)
		for id: Variant in state.offer.get("options", []) as Array:
			seen += 1
			for path: Affinity.Type in content.card(str(id)).paths():
				assert_true(deck_paths.has(int(path)), "the Trade Counter: %s is of the deck's Paths or Pathless" % str(id))
	assert_gt(seen, 100)
	# benched picks do not count; a deck of Pathless cards alone keeps the draft's Paths
	state.bench.append(0)
	assert_eq(DraftEngine.deck_paths(content, state), deck_paths)
	var bare: DraftState = _draft([int(P.BEEFCAKE)] as Array[int], [] as Array[String])
	assert_eq(DraftEngine.deck_paths(content, bare), [int(P.BEEFCAKE)] as Array[int])


func test_the_draft_table_itself_only_ever_shows_the_drafts_paths() -> void:
	var state: DraftState = _draft([int(P.NECROCRAT)] as Array[int], [] as Array[String])
	for step: int in range(40):
		state.step = step
		for id: String in DraftEngine.card_offer(content, state, step % 5 == 0):
			for path: Affinity.Type in content.card(id).paths():
				assert_eq(path, P.NECROCRAT, "%s: Necrocrat or Pathless" % id)


func test_no_zone_path_leans_an_offer_during_a_draft() -> void:
	Session.begin_zone_visit(GainlandsZone.ID)
	Session.draft_dungeon_active = true
	assert_eq(Session.offer_zone_path(), P.NEUTRAL, "a draft at Trey's cart in the Gainlands is not a Gainlands offer")
	Session.draft_dungeon_active = false
	assert_eq(DraftHubScreen.default_path(), int(DraftKit.PATH_ORDER[0]), "the Path lit in the draft menu turns with the runs finished, not with the starting Path")
	Session.bump_counter("draft_runs_finished")
	assert_eq(DraftHubScreen.default_path(), int(DraftKit.PATH_ORDER[1]))


# ---- the starting Path decides the starting deck and nothing else ----------------------------------------------------------------


func test_the_same_fight_offers_the_same_cards_whatever_path_the_hero_started_on() -> void:
	var source: Array[Affinity.Type] = [P.REFUSEMANCER]
	var offers: Array = []
	for start: Affinity.Type in [P.BEEFCAKE, P.GOURMAND, P.NECROCRAT, P.REFUSEMANCER]:
		Session.new_game()
		Session.ensure_game(start)
		assert_eq(Session.profile.primary_affinity, start)
		var ids: Array[String] = []
		for card: CardData in RewardGenerator.card_choices(Session.content, Session.profile, _rng(31), 3, false, {}, source):
			ids.append(card.id)
		for card: CardData in RewardPicks.choose(Session.content, _rng(31), source, start, 12, true, false):
			ids.append(card.id)
		offers.append(ids)
	for index: int in range(1, offers.size()):
		assert_eq(offers[index], offers[0], "the starting Path changes nothing in the offer")


func test_sable_stocks_the_same_number_of_every_path() -> void:
	var gate: Condition = Condition.dungeon_cleared(TrialOfTheHollow.DUNGEON_NAME)
	var stocks: Array = []
	for own: Affinity.Type in [P.BEEFCAKE, P.NECROCRAT]:
		var stock: VendorData = VendorStocks.sable_sample(content, Session.unlock_state(), gate, ProgressionTable.BONUS_VENDOR_UNLOCK_LEVELS, own)
		var by_path: Dictionary = {}
		var ids: Array[String] = []
		for entry: Variant in stock.entries:
			var card: CardData = content.card(str(entry.card_id))
			ids.append(card.id)
			if card.rarity == CardEnums.Rarity.COMMON and card.paths().size() == 1:
				by_path[card.paths()[0]] = int(by_path.get(card.paths()[0], 0)) + 1
		for path: Affinity.Type in Affinity.colored_types():
			assert_eq(int(by_path.get(path, 0)), VendorStocks.PATH_COMMONS, "%s Commons on her stall" % Affinity.display_name(path))
		stocks.append(ids)
	assert_eq(VendorStocks.PATH_COMMONS, 6)
	assert_eq(stocks[0], stocks[1], "the same stall for a Beefcake hero and a Necrocrat hero")


func test_no_game_code_reads_the_starting_path_to_make_an_offer() -> void:
	for path: String in ["res://core/dungeon/reward_generator.gd", "res://core/dungeon/reward_picks.gd", "res://core/dungeon/reward_paths.gd",
			"res://core/data/vendor_stocks.gd", "res://core/draft/draft_engine.gd", "res://core/data/pack_roller.gd"]:
		var text: String = FileAccess.get_file_as_string(path)
		assert_false(text.contains("primary_affinity"), "%s does not read the starting Path" % path)
	var session: String = FileAccess.get_file_as_string("res://app/game_session.gd")
	assert_false(session.contains("RewardPicks.choose(content, rng, RewardPicks.deck_paths(foe_deck_of(context.game)), profile.primary_affinity"))
	assert_true(session.contains("offer_paths(context)"))


# ---- decision 5: the level track ---------------------------------------------------------------------------------------------------


func test_every_pack_of_the_level_track_above_level_17_is_a_gilded_general_pack() -> void:
	var late: int = 0
	var early: int = 0
	for level: int in range(1, ProgressionTable.MAX_LEVEL + 1):
		for grant: Variant in LevelTrack.level_entry(level).get("grants", []) as Array:
			if str((grant as Dictionary).get("kind", "")) != "pack":
				continue
			var id: String = ProgressionTable.pack_id(grant as Dictionary, P.GOURMAND)
			assert_not_null(PackCatalog.find(id), "level %d: %s is a real pack" % [level, id])
			if level == ProgressionTable.MAX_LEVEL:
				assert_eq(id, PackRules.PRISMATIC_ID, "level 30 keeps its Prismatic Pack (better than Gilded; logged in the inbox)")
			elif level > 17:
				late += 1
				assert_eq(id, "gilded_general", "level %d pays a Gilded General Pack" % level)
			else:
				early += 1
				assert_true(id == PackRules.GENERAL_1_ID or id == PackRules.GENERAL_2_ID, "level %d and below keep their General Packs (%s)" % [level, id])
	assert_gte(late, 10, "ten pack levels from 18 to 29")
	assert_gte(early, 6)


func test_the_level_track_display_names_the_gilded_general_pack() -> void:
	var table: Array[LevelData] = ProgressionTable.build()
	var gilded: PackData = PackCatalog.find("gilded_general")
	for level: int in [20, 21, 23, 24, 26, 28]:
		var lines: Array[String] = ProgressionTable.reward_lines(table[level - 1], table[level - 2], P.BEEFCAKE)
		var found: bool = false
		for line: String in lines:
			if line.contains(gilded.display_name):
				found = true
		assert_true(found, "level %d's rewards name the %s: %s" % [level, gilded.display_name, str(lines)])


# ---- decision 6: High Rollers ---------------------------------------------------------------------------------------------------------


func test_high_rollers_three_wins_pay_600_gold_and_300_xp() -> void:
	var pay: Dictionary = DraftRules.replay_reward(3, DraftArena.KIND_HIGH)
	assert_eq(int(pay["gold"]), 600)
	assert_eq(int(pay["xp"]), 300)
	var two: Dictionary = DraftRules.replay_reward(2, DraftArena.KIND_HIGH)
	assert_eq(int(two["gold"]), 260, "fewer wins pay what they did")
	assert_eq(int(two["xp"]), 80)
	var replay: Dictionary = DraftChallenges.reward(3, true, false, DraftArena.HIGH_ID, [int(P.BEEFCAKE)] as Array[int], true)
	assert_eq(int(replay["gold"]), 600, "a three-win replay")
	assert_eq(int(replay["xp"]), 300)
	var classic: Dictionary = DraftChallenges.reward(3, true, false, DraftArena.CLASSIC_ID, [int(P.BEEFCAKE)] as Array[int], true)
	assert_gt(int(replay["gold"]) - DraftRules.entry_fee_for(DraftArena.KIND_HIGH), int(classic["gold"]), "after its fee it still pays more gold than Classic")
	assert_gt(int(replay["xp"]), int(classic["xp"]), "and more XP")
