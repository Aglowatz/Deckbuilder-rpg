extends GutTest
## Dec 31 (Part E, the first hour): the gentler first duel, "Try again" on its defeat panel, the defeat recap's two new tips, the
## first boss's prize pick and the tips for the rules the early fights use.

var _screen: BattleScreen


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.profile.intro_dungeon_cleared = false
	Session.dungeon_map = TrialOfTheHollow.build_map()
	Session.run = DungeonRun.enter(Session.profile, Session.deck, [] as Array[ModifierSource])
	Session.main_dungeon_active = false
	Session.mini_active = false
	_screen = null


func after_all() -> void:
	Session.new_game()


func _until(condition: Callable, limit: float) -> bool:
	var waited: float = 0.0
	while waited < limit:
		if bool(condition.call()):
			return true
		await get_tree().process_frame
		waited += get_process_delta_time()
	return bool(condition.call())


func _first_node() -> DungeonMap.MapNode:
	for node: DungeonMap.MapNode in Session.dungeon_map.available():
		if node.tutorial:
			return node
	return null


func _lost_first_duel() -> BattleContext:
	var context: BattleContext = Session.make_dungeon_battle(_first_node())
	context.won = false
	return context


# ---- the first duel's deck -------------------------------------------------------------------------------------------------------


func test_the_first_duel_fields_two_fodder_and_two_pigeons() -> void:
	var recipe: Dictionary = TrialOfTheHollow.enemy_recipe("Cave Scavenger")
	assert_eq(int(recipe.get("C-01", 0)), 2, "two Cannon Fodder (three before)")
	assert_eq(int(recipe.get("C-04", 0)), 2, "two Courier Pigeons (three before)")
	var total: int = 0
	for count: Variant in recipe.values():
		total += int(count)
	assert_eq(total, 25, "still a 25-card deck")
	assert_eq(recipe.size(), 3, "and nothing else than its Infrastructure")


func test_the_sim_rows_are_on_file() -> void:
	var text: String = FileAccess.get_file_as_string("res://docs/design/sim/dec31/tutorial.md")
	assert_string_contains(text, "| before |")
	assert_string_contains(text, "| after |")
	assert_string_contains(text, "21 basics, 2 Cannon Fodder, 2 Courier Pigeon")


# ---- Try again -------------------------------------------------------------------------------------------------------------------


func test_only_a_lost_first_duel_can_be_tried_again() -> void:
	assert_not_null(_first_node(), "the cave's first room is the tutorial duel")
	var lost: BattleContext = _lost_first_duel()
	assert_true(lost.tutorial)
	assert_true(Session.can_retry_first_duel(lost))
	var won: BattleContext = _lost_first_duel()
	won.won = true
	assert_false(Session.can_retry_first_duel(won), "not a won one")
	var later: BattleContext = _lost_first_duel()
	later.tutorial = false
	assert_false(Session.can_retry_first_duel(later), "not the cave's other fights (the Nov 7 rule stands there)")
	var practice: BattleContext = _lost_first_duel()
	practice.practice = true
	assert_false(Session.can_retry_first_duel(practice))
	Session.run = null
	assert_false(Session.can_retry_first_duel(lost), "not without a live run")
	assert_false(Session.can_retry_first_duel(null))


func test_try_again_is_the_same_duel_at_full_hp_with_nothing_changed() -> void:
	var lost: BattleContext = _lost_first_duel()
	var gold: int = Session.gold
	var owned: int = Session.profile.owned_cards.size()
	Session.run.hp = 3
	Session.run.failed = true
	assert_true(Session.prepare_first_duel_retry(lost))
	assert_eq(Session.run.hp, Session.run.max_hp(), "full HP")
	assert_false(Session.run.failed)
	assert_eq(Session.gold, gold, "nothing won")
	assert_eq(Session.profile.owned_cards.size(), owned, "nothing lost")
	assert_false(Session.dungeon_map.is_cleared(lost.node_id), "the room is still to be won")
	assert_eq(Session.counter(Session.FIRST_DUEL_RETRIES), 1, "the retry is counted")
	var again: BattleContext = Session.make_dungeon_battle(Session.dungeon_map.node(lost.node_id))
	assert_true(again.tutorial, "the duel that starts is the first duel again")
	assert_eq(again.enemy_name, lost.enemy_name)
	assert_eq(again.game.players[0].hp, Session.run.max_hp())
	assert_eq(again.game.players[0].hand.size(), lost.game.players[0].hand.size(), "the same opening hand size")


func test_nothing_happens_without_a_lost_first_duel() -> void:
	var won: BattleContext = _lost_first_duel()
	won.won = true
	Session.run.hp = 5
	assert_false(Session.prepare_first_duel_retry(won))
	assert_eq(Session.run.hp, 5)
	assert_eq(Session.counter(Session.FIRST_DUEL_RETRIES), 0)


func test_the_defeat_screen_words() -> void:
	assert_eq(BattleScreen.FIRST_DUEL_RETRY_LABEL, "Try again")
	assert_eq(BattleScreen.FIRST_DUEL_LEAVE_LABEL, "Leave the cave")
	var text: String = BattleScreen.first_duel_defeat_text()
	assert_string_contains(text, "Try again: the same duel from its first turn")
	assert_string_contains(text, "your HP full")
	assert_string_contains(text, "Leave the cave: you wake in the forest clearing")
	assert_string_contains(text, "the cave starts over")


func test_the_defeat_panel_offers_try_again_first() -> void:
	Session.pending_battle = Session.make_dungeon_battle(_first_node())
	_screen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	_screen.screenshot_prepare({"no_tutorial": "true", "no_intro": "true", "fast": "true"})
	add_child_autofree(_screen)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MULLIGAN, 8.0)
	_screen._mulligan_choice(true)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MAIN, 8.0)
	assert_true(_screen.context.tutorial)
	_screen.game.end_by_script(1)
	_screen._drive()
	assert_true(await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.OVER and _screen._result_panel != null, 12.0), "the defeat panel is up")
	var panel: Control = _screen._result_panel
	var again: BaseButton = panel.find_child("TryAgain", true, false) as BaseButton
	var leave: BaseButton = panel.find_child("LeaveCave", true, false) as BaseButton
	assert_not_null(again, "Try again")
	assert_not_null(leave, "Leave the cave")
	if again == null or leave == null:
		return
	assert_true(again.get_global_rect().position.x < leave.get_global_rect().position.x, "Try again is the first button")
	await get_tree().process_frame
	await get_tree().process_frame
	assert_true(again.has_focus(), "and the lit one, so E or Space tries again")
	var note: Label = panel.find_child("DefeatNote", true, false) as Label
	assert_not_null(note)
	assert_string_contains(note.text, "Try again: the same duel")
	assert_string_contains(note.text, "kept")
	assert_null(panel.find_child("FightAgain", true, false), "not Primm's buttons")
	var screen_rect: Rect2 = Rect2(Vector2.ZERO, _screen.get_viewport_rect().size)
	assert_true(screen_rect.encloses(panel.get_global_rect()), "the panel fits the screen")


func test_the_recap_names_never_attacking_and_never_blocking() -> void:
	Session.pending_battle = Session.make_dungeon_battle(_first_node())
	_screen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	_screen.screenshot_prepare({"no_tutorial": "true", "no_intro": "true", "fast": "true"})
	add_child_autofree(_screen)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MULLIGAN, 8.0)
	_screen._recap_player_turns = 6
	_screen._recap_attacks_made = 0
	_screen._recap_attacks_taken = 5
	_screen._recap_blocks_made = 0
	var lines: Array[String] = _screen.defeat_recap_lines()
	assert_string_contains(lines[lines.size() - 1], "You never attacked")
	assert_string_contains(lines[lines.size() - 1], "To Combat")
	_screen._recap_attacks_made = 2
	lines = _screen.defeat_recap_lines()
	assert_string_contains(lines[lines.size() - 1], "You blocked none of the 5 attacking units")
	assert_string_contains(lines[lines.size() - 1], "Confirm Blocks")
	_screen._recap_blocks_made = 1
	lines = _screen.defeat_recap_lines()
	assert_false(lines[lines.size() - 1].contains("blocked none"), "a player who blocked gets the older advice")
	assert_false(lines[lines.size() - 1].contains("never attacked"))


func test_the_recap_counts_attacks_and_blocks_from_the_events() -> void:
	var source: String = FileAccess.get_file_as_string("res://ui/battle/battle_screen.gd")
	assert_true(source.contains("_recap_attacks_made += 1"))
	assert_true(source.contains("_recap_attacks_taken += 1"))
	assert_true(source.contains("_recap_blocks_made += 1"))
	assert_true(source.contains("try_again.pressed.connect(_retry_first_duel)"), "the first button tries again")
	assert_true(source.contains("leave_cave.pressed.connect(_continue)"), "the second is the ordinary lost cave")


# ---- the first boss's prize ------------------------------------------------------------------------------------------------------


func test_the_first_boss_prize_is_uncommon_or_better_with_one_epic() -> void:
	var content: ContentSet = Session.content
	for path: Affinity.Type in [Affinity.Type.BEEFCAKE, Affinity.Type.NECROCRAT, Affinity.Type.GOURMAND, Affinity.Type.REFUSEMANCER]:
		for seed_value: int in range(25):
			var rng: RandomNumberGenerator = RandomNumberGenerator.new()
			rng.seed = 1000 + seed_value
			var cards: Array[CardData] = RewardGenerator.first_boss_prize(content, path, rng, 3, {})
			assert_eq(cards.size(), 3)
			var epics: int = 0
			var ids: Dictionary = {}
			for card: CardData in cards:
				ids[card.id] = true
				if not card.is_on_path(path):
					fail_test("%s is not a card of the hero's own Path" % card.display_name)
				if int(card.rarity) < int(CardEnums.Rarity.UNCOMMON) or card.rarity == CardEnums.Rarity.LEGENDARY:
					fail_test("%s is neither Uncommon nor Epic" % card.display_name)
				if card.rarity == CardEnums.Rarity.EPIC:
					epics += 1
			if epics != 1 or ids.size() != 3 or cards[1].rarity != CardEnums.Rarity.EPIC:
				fail_test("Path %d seed %d: %d Epic, %d different cards, the Epic in the middle: %s" % [int(path), seed_value, epics, ids.size(), str(cards[1].rarity == CardEnums.Rarity.EPIC)])
	pass_test("100 prizes: three different on-Path cards, two Uncommon round one Epic")


func test_the_prize_never_offers_a_card_at_its_cap() -> void:
	var content: ContentSet = Session.content
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var first: Array[CardData] = RewardGenerator.first_boss_prize(content, Affinity.Type.BEEFCAKE, rng, 3, {})
	var banned: Dictionary = {}
	for card: CardData in first:
		banned[card.id] = true
	for seed_value: int in range(40):
		rng.seed = seed_value
		for card: CardData in RewardGenerator.first_boss_prize(content, Affinity.Type.BEEFCAKE, rng, 3, {}, func(candidate: CardData) -> bool: return banned.has(candidate.id)):
			if banned.has(card.id):
				fail_test("%s was left out and still offered" % card.display_name)
	pass_test("a card the player owns to its cap is never in the prize")
	var source: String = FileAccess.get_file_as_string("res://app/game_session.gd")
	assert_true(source.contains("RewardGenerator.first_boss_prize(content, profile.primary_affinity, rng, context.card_choices, earned_cards_map(), at_copy_cap)"))
	assert_true(source.contains("if not profile.intro_dungeon_cleared and context.is_boss and context.card_choices > 0:"), "only the first cave run's boss")


func test_the_prize_is_better_than_the_old_pick() -> void:
	# the old pick (the boss weights over every rarity): how often it held an Epic or better, and how often a Common
	var content: ContentSet = Session.content
	var old_epic: int = 0
	var old_common: int = 0
	for seed_value: int in range(200):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_value
		var cards: Array[CardData] = RewardGenerator.card_choices_for_color(content, Affinity.Type.GOURMAND, rng, 3, true, {})
		if RewardGenerator.has_rarity(cards, CardEnums.Rarity.EPIC):
			old_epic += 1
		for card: CardData in cards:
			if card.rarity == CardEnums.Rarity.COMMON:
				old_common += 1
				break
	gut.p("old boss pick, 200 draws: an Epic or better in %d, a Common in %d" % [old_epic, old_common])
	assert_true(old_epic < 200, "the old pick did not always hold an Epic")
	assert_true(old_common > 0, "and it could hold Commons")


func _prize_screen(with_prize: bool) -> RewardsScreen:
	var offer: RewardOffer = RewardOffer.new()
	offer.gold = 60
	offer.xp = 30
	offer.is_boss = true
	offer.enemy_name = "Hollow Warden"
	offer.cards = RewardGenerator.first_boss_prize(Session.content, Affinity.Type.BEEFCAKE, Session.rng, 3, {})
	if with_prize:
		offer.prize_title = Session.FIRST_BOSS_PRIZE_TITLE
		offer.prize_note = Session.FIRST_BOSS_PRIZE_NOTE
	Session.pending_reward = offer
	Session.trial_finished = true
	var screen: RewardsScreen = (load("res://scenes/rewards.tscn") as PackedScene).instantiate() as RewardsScreen
	add_child_autofree(screen)
	return screen


func test_the_reward_screen_says_it_is_a_prize_and_fits() -> void:
	var screen: RewardsScreen = _prize_screen(true)
	await get_tree().process_frame
	await get_tree().process_frame
	var line: Label = screen._column.get_node_or_null("PrizeLine") as Label
	assert_not_null(line, "the gold prize line")
	if line == null:
		return
	assert_eq(line.text, "First boss prize: choose a card for your deck")
	var note: Label = screen._column.get_node_or_null("PrizeNote") as Label
	assert_not_null(note)
	assert_string_contains(note.text, "one is Epic")
	assert_true(note.get_global_rect().size.x < 900.0, "the note is one short line: it does not widen the panel")
	assert_true(screen.prize_celebrated, "the short moment played")
	assert_true(line.get_index() < screen._card_row.get_parent().get_index(), "over the cards")
	await get_tree().create_timer(1.6).timeout
	for view: CardView in screen._cards:
		assert_almost_eq(view.modulate.a, 1.0, 0.01, "every card has arrived within a second and a half")
		assert_almost_eq(view.modulate.r, 1.0, 0.01, "and the Epic's glow is over")
	var screen_rect: Rect2 = Rect2(Vector2.ZERO, screen.get_viewport_rect().size)
	assert_true(screen_rect.encloses(screen._panel.get_global_rect()), "the panel still fits the screen: %s in %s" % [str(screen._panel.get_global_rect()), str(screen_rect)])


func test_an_ordinary_reward_has_no_prize_line() -> void:
	var screen: RewardsScreen = _prize_screen(false)
	await get_tree().process_frame
	assert_null(screen._column.get_node_or_null("PrizeLine"))
	assert_null(screen._column.get_node_or_null("PrizeNote"))
	assert_false(screen.prize_celebrated)
	for view: CardView in screen._cards:
		assert_almost_eq(view.modulate.a, 1.0, 0.01, "the cards are simply there")


# ---- the rules the early fights use ----------------------------------------------------------------------------------------------


func test_the_early_rules_have_tips() -> void:
	var ids: Array[String] = []
	for step: Dictionary in TutorialLayer.STEPS:
		ids.append(str(step["id"]))
	for id: String in ["enemy_keyword", "wonder", "peek", "buff", "shred", "send_back", "brawl", "processing"]:
		assert_has(ids, id, "a tip about %s" % id)
	for id: String in ["peek", "buff", "shred", "send_back", "brawl", "processing"]:
		assert_true(TutorialLayer.MECHANIC_WORDS.has(id), "%s shows the first time a card of yours uses the word" % id)
	assert_eq(ids.size(), 35, "27 tips before, 8 more")


func test_the_new_tips_read_as_plain_words_in_the_tips_page() -> void:
	for entry: Array in TutorialLayer.catalogue():
		assert_false(str(entry[0]).contains("{"), "no unfilled word in the title: %s" % str(entry[0]))
		assert_false(str(entry[1]).contains("{"), "no unfilled word in the text: %s" % str(entry[1]))
	var titles: Array[String] = []
	for entry: Array in TutorialLayer.catalogue():
		titles.append(str(entry[0]))
	assert_has(titles, "The enemy's keywords")
	assert_has(titles, "Wonders")


func test_the_check_of_the_early_fights_is_on_file_and_clean() -> void:
	var text: String = FileAccess.get_file_as_string("res://docs/design/first_zone_rules_dec31.md")
	assert_string_contains(text, "Words with only a tooltip: none.")
	assert_false(text.contains("tooltip only"), "every rule of the early fights names its tip")
