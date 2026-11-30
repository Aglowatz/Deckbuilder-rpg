extends GutTest
## Nov 29: the owner's balance decisions.
##   - The Raccoon costs 1 + R; En Garde-Manger is 3/4; the Ancient Spotter's Ancient Form is +3/+3; the Echo of the Rotheart no
##     longer heals 2 a turn.
##   - A Classic Draft replay pays the same as the first full win.
##   - The Draft of the Day pays once per day, about +50 % gold and XP and one more pack than Classic; the menu says "Today's
##     prize claimed" and the draft stays playable for nothing; the clock cannot farm it.
##   - Nov 29 night (the owner): that prize is paid only for a winning run (three wins). A run that falls short keeps the plain
##     purse of its wins, does not claim the day, and the player can try again that day until they win.

const P := Affinity.Type
const ACCOUNT_PATH: String = "user://test_daily_account.json"
const DAY: int = 20786  # Nov 29 2026

var content: ContentSet


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game()
	Session.draft = null
	Session.pending_draft_result = {}
	Session.gold = 1000
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))
	Session.daily_day_override = DAY
	content = Session.content
	DraftRules.reload()
	DailyPrize.path = ACCOUNT_PATH
	DailyPrize.reset()
	if FileAccess.file_exists(ACCOUNT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ACCOUNT_PATH))


func after_each() -> void:
	Session.draft = null
	Session.pending_draft_result = {}
	Session.daily_day_override = -1
	Session.save_enabled = false
	if FileAccess.file_exists(ACCOUNT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ACCOUNT_PATH))
	DailyPrize.path = "user://daily_account.json"
	DailyPrize.reset()


# ---- the cards and the two postgame walls ----------------------------------------------------------------------------------------


func test_the_raccoon_costs_one_and_a_refusemancer_pip() -> void:
	var raccoon: CardData = CardSet.card("R-27")
	assert_eq(raccoon.generic_cost, 1, "1 generic")
	assert_eq(raccoon.colored_pips.size(), 1, "and one Refusemancer pip")
	assert_eq(raccoon.attack, 1)
	assert_eq(raccoon.defense, 2)


func test_en_garde_manger_is_three_four() -> void:
	var card: CardData = CardSet.card("G-23")
	assert_eq(card.attack, 3)
	assert_eq(card.defense, 4)
	assert_eq(card.generic_cost, 2, "its cost is unchanged")


func _rule(key: String, rule_name: String, kind: Modifier.Kind) -> Modifier:
	for rule: EncounterModifiers.Rule in EncounterModifiers.rules(key):
		if rule.name != rule_name:
			continue
		for modifier: Modifier in rule.modifiers:
			if modifier.kind == kind:
				return modifier
	return null


func test_the_ancient_spotters_ancient_form_is_plus_three_three() -> void:
	EncounterModifiers.reset()
	var form: Modifier = _rule("The Ancient Spotter", "Ancient Form", Modifier.Kind.STAT_CHANGE)
	assert_not_null(form)
	assert_eq(form.value, 3)
	assert_eq(form.value2, 3)
	for rule: EncounterModifiers.Rule in EncounterModifiers.rules("The Ancient Spotter"):
		if rule.name == "Ancient Form":
			assert_string_contains(rule.text, "+3/+3")


func test_the_echo_of_the_rotheart_no_longer_heals() -> void:
	EncounterModifiers.reset()
	var rules: Array[EncounterModifiers.Rule] = EncounterModifiers.rules("Echo of the Rotheart")
	assert_gt(rules.size(), 0)
	for rule: EncounterModifiers.Rule in rules:
		assert_false(rule.text.to_lower().contains("heals 2"), "no rule text promises a heal: %s" % rule.text)
		for modifier: Modifier in rule.modifiers:
			var heals: bool = modifier.kind == Modifier.Kind.START_OF_TURN_EFFECT and modifier.effect != null and modifier.effect.op == CardEnums.EffectOp.GAIN_HP
			assert_false(heals, "no start-of-turn heal")
	assert_not_null(_rule("Echo of the Rotheart", "Evergreen Glass", Modifier.Kind.STAT_CHANGE), "its +0/+1 stays")
	assert_not_null(_rule("Echo of the Rotheart", "Rot Takes Root, Reflected", Modifier.Kind.STAT_CHANGE), "and its +2/+2")


# ---- Classic replays pay the full prize --------------------------------------------------------------------------------------------


func test_a_classic_replay_pays_the_same_as_the_first_win() -> void:
	var paths: Array[int] = [int(P.BEEFCAKE)]
	var first: Dictionary = DraftChallenges.reward(3, true, true, DraftArena.CLASSIC_ID, paths, true)
	var replay: Dictionary = DraftChallenges.reward(3, true, false, DraftArena.CLASSIC_ID, paths, true)
	assert_eq(int(replay["gold"]), int(first["gold"]))
	assert_eq(int(replay["xp"]), int(first["xp"]))
	assert_eq(replay["packs"], first["packs"])
	var bonus: Dictionary = DraftRules.first_win_bonus()
	assert_eq(int(replay["gold"]), int(DraftRules.replay_reward(3)["gold"]) + int(bonus["gold"]), "the win purse and the bonus")
	assert_eq((replay["packs"] as Array).size(), 2, "a Path Pack and a Gilded Pack")
	assert_true(bool(replay["keep_card"]))
	for pack: Variant in replay["packs"] as Array:
		assert_ne(str(pack), PackRules.PRISMATIC_ID, "Classic never pays a Prismatic Pack")
	# a run short of three wins pays its purse by wins, as before
	assert_eq(int(DraftChallenges.reward(2, false, false, DraftArena.CLASSIC_ID, paths, true)["gold"]), int(DraftRules.replay_reward(2)["gold"]))
	# High Rollers keeps its first-time bonus for the first time only
	var high_first: Dictionary = DraftChallenges.reward(3, true, true, DraftArena.HIGH_ID, paths, true)
	var high_replay: Dictionary = DraftChallenges.reward(3, true, false, DraftArena.HIGH_ID, paths, true)
	assert_gt(int(high_first["gold"]), int(high_replay["gold"]))


func _pick_all() -> void:
	var guard: int = 0
	while Session.draft != null and Session.draft.phase == DraftState.PHASE_PICK and guard < 100:
		Session.draft_pick(guard % 3)
		guard += 1


func _to_run(challenge_id: String, paths: Array[int]) -> void:
	assert_eq(Session.draft_start_problem(challenge_id, paths), "", "%s can start" % challenge_id)
	assert_true(Session.start_draft(challenge_id, paths))
	_pick_all()
	assert_true(Session.draft_begin_run())


func _finish_fight(won: bool) -> Dictionary:
	var real: PlayerProfile = Session.profile
	var context: BattleContext = Session.make_draft_battle()
	Session._draft_real_profile = real
	Session.profile = context.draft_profile
	context.game.winner = 0 if won else 1
	return Session.resolve_draft_battle(context)


func _play_table(challenge_id: String, paths: Array[int], wins: int) -> Dictionary:
	_to_run(challenge_id, paths)
	var last: Dictionary = {}
	for i: int in range(wins):
		last = _finish_fight(true)
	while not bool(last.get("over", false)):
		last = _finish_fight(false)
	return last


func test_two_classic_wins_in_a_row_pay_the_same_gold() -> void:
	var paths: Array[int] = [int(P.BEEFCAKE)]
	var before: int = Session.gold
	_play_table(DraftArena.CLASSIC_ID, paths, 3)
	var first_gain: int = Session.gold - before
	Session.close_draft()
	before = Session.gold
	var again: Dictionary = _play_table(DraftArena.CLASSIC_ID, paths, 3)
	assert_eq(Session.gold - before, first_gain, "the replay pays what the first win paid")
	assert_false(bool((again["reward"] as Dictionary).get("first_win", false)), "and is not announced as a first-win prize")
	Session.close_draft()


# ---- the Draft of the Day ----------------------------------------------------------------------------------------------------------


func test_the_daily_prize_is_half_again_classic_plus_a_pack() -> void:
	var paths: Array[int] = [int(P.GOURMAND)]
	var classic: Dictionary = DraftChallenges.reward(3, true, false, DraftArena.CLASSIC_ID, paths, true)
	var daily: Dictionary = DraftChallenges.reward(3, true, false, DraftArena.daily_id(), paths, true)
	assert_eq(int(daily["gold"]), roundi(int(classic["gold"]) * 1.5))
	assert_eq(int(daily["xp"]), roundi(int(classic["xp"]) * 1.5))
	assert_eq((daily["packs"] as Array).size(), (classic["packs"] as Array).size() + 1, "one extra pack")
	for pack: Variant in daily["packs"] as Array:
		assert_not_null(PackCatalog.find(str(pack)), "%s is a real pack" % str(pack))
		assert_ne(str(pack), PackRules.PRISMATIC_ID)
	for wins: int in range(3):
		var short: Dictionary = DraftChallenges.reward(wins, false, false, DraftArena.daily_id(), paths, true)
		assert_eq(int(short["gold"]), int(DraftRules.replay_reward(wins)["gold"]), "%d wins: the plain purse, not half again (Nov 29 night)" % wins)
		assert_eq(int(short["xp"]), int(DraftRules.replay_reward(wins)["xp"]), "%d wins" % wins)
		assert_true((short["packs"] as Array).is_empty())
		assert_false(bool(short.get("keep_card", false)), "no card to keep")


func test_the_daily_pays_once_a_day_then_plays_for_nothing() -> void:
	var id: String = DraftArena.daily_id()
	assert_false(Session.daily_prize_claimed())
	var gold: int = Session.gold
	var first: Dictionary = _play_table(id, [] as Array[int], 3)
	var pay: Dictionary = first["reward"] as Dictionary
	assert_gt(int(pay["gold"]), 0)
	assert_eq(int(pay["gold"]), roundi((int(DraftRules.replay_reward(3)["gold"]) + int(DraftRules.first_win_bonus()["gold"])) * 1.5))
	assert_gte(Session.gold - gold, int(pay["gold"]), "paid (a draft quest may pay on top)")
	assert_true(bool(pay.get("daily_prize", false)))
	assert_true(Session.daily_prize_claimed(), "claimed for today")
	assert_eq(Session.counter(Session.DAILY_CLAIM_COUNTER), DAY, "the save remembers the day")
	Session.close_draft()
	# the same day again: it can be started and won, and pays nothing - no gold, XP, pack or card to keep
	gold = Session.gold
	var xp: int = Session.profile.xp
	var packs: int = Session.total_unopened_packs() if Session.has_method("total_unopened_packs") else 0
	assert_eq(Session.draft_start_problem(id, [] as Array[int]), "", "still playable")
	var again: Dictionary = _play_table(id, [] as Array[int], 3)
	var none: Dictionary = again["reward"] as Dictionary
	assert_true(bool(none.get("no_prize", false)))
	assert_eq(Session.gold, gold)
	assert_eq(Session.profile.xp, xp)
	if Session.has_method("total_unopened_packs"):
		assert_eq(Session.total_unopened_packs(), packs)
	assert_false(DraftHubScreen.needs_keep(Session.draft), "no card to keep")
	assert_false(Session.draft_keep(Session.draft.cards[0]), "and none can be kept")
	assert_string_contains(DraftHubScreen.result_summary(Session.draft).subtitle, DraftHubScreen.DAILY_CLAIMED)
	Session.close_draft()


## Nov 29 night (the owner): only a winning run is paid the day's prize and claims the day.
func test_a_lost_daily_run_keeps_its_purse_and_does_not_spend_the_day() -> void:
	var id: String = DraftArena.daily_id()
	var gold: int = Session.gold
	var xp: int = Session.profile.xp
	var lost: Dictionary = _play_table(id, [] as Array[int], 1)
	var pay: Dictionary = lost["reward"] as Dictionary
	assert_eq(int(pay["gold"]), int(DraftRules.replay_reward(1)["gold"]), "one win: its plain purse")
	assert_gte(Session.gold - gold, int(pay["gold"]), "it is paid (a draft quest may pay on top)")
	assert_true(Session.profile.xp != xp or not Session.pending_level_ups.is_empty(), "and its XP")
	assert_false(bool(pay.get("daily_prize", false)), "that was not the day's prize")
	assert_true(bool(pay.get("daily_open", false)))
	assert_true((pay["packs"] as Array).is_empty(), "no pack")
	assert_false(Session.daily_prize_claimed(), "the day is not claimed")
	assert_eq(Session.counter(Session.DAILY_CLAIM_COUNTER), 0, "nothing is written in the save")
	assert_false(DraftHubScreen.needs_keep(Session.draft), "no card to keep")
	assert_string_contains(DraftHubScreen.result_summary(Session.draft).subtitle, DraftHubScreen.DAILY_OPEN)
	Session.close_draft()


func test_the_player_can_try_again_the_same_day_until_they_win() -> void:
	var id: String = DraftArena.daily_id()
	for attempt: int in range(3):
		var lost: Dictionary = _play_table(id, [] as Array[int], attempt)
		assert_true(bool((lost["reward"] as Dictionary).get("daily_open", false)), "attempt %d fell short" % attempt)
		assert_false(Session.daily_prize_claimed())
		Session.close_draft()
		assert_eq(Session.draft_start_problem(id, [] as Array[int]), "", "and can be tried again")
	var gold: int = Session.gold
	var won: Dictionary = _play_table(id, [] as Array[int], 3)
	var pay: Dictionary = won["reward"] as Dictionary
	assert_true(bool(pay.get("daily_prize", false)), "the winning run is paid the day's prize")
	assert_eq(int(pay["gold"]), roundi((int(DraftRules.replay_reward(3)["gold"]) + int(DraftRules.first_win_bonus()["gold"])) * 1.5), "150 % of Classic's")
	assert_eq((pay["packs"] as Array).size(), 3, "its packs, the extra Gilded Pack among them")
	assert_gte(Session.gold - gold, int(pay["gold"]))
	assert_true(Session.daily_prize_claimed(), "and now the day is claimed")
	assert_eq(Session.counter(Session.DAILY_CLAIM_COUNTER), DAY)
	Session.close_draft()
	# after the claim a short run pays nothing either
	gold = Session.gold
	var after: Dictionary = _play_table(id, [] as Array[int], 2)
	assert_true(bool((after["reward"] as Dictionary).get("no_prize", false)))
	assert_eq(Session.gold, gold, "nothing more today, win or lose")
	Session.close_draft()


func test_losing_runs_cannot_farm_more_than_classic_pays() -> void:
	for wins: int in range(3):
		var daily: Dictionary = DraftChallenges.reward(wins, false, false, DraftArena.daily_id(), [] as Array[int], true)
		var classic: Dictionary = DraftChallenges.reward(wins, false, false, DraftArena.CLASSIC_ID, [] as Array[int], true)
		assert_eq(int(daily["gold"]), int(classic["gold"]), "%d wins: what a Classic Draft pays" % wins)
		assert_eq(int(daily["xp"]), int(classic["xp"]))


func test_a_clock_set_back_does_not_reopen_the_day_for_a_short_run() -> void:
	_play_table(DraftArena.daily_id(), [] as Array[int], 3)
	Session.close_draft()
	Session.daily_day_override = DAY - 1
	var gold: int = Session.gold
	var short: Dictionary = _play_table(DraftArena.daily_id(), [] as Array[int], 2)
	assert_true(bool((short["reward"] as Dictionary).get("no_prize", false)), "the once-a-day guard stands for every run")
	assert_eq(Session.gold, gold)
	Session.close_draft()


func test_the_daily_prize_resets_the_next_day() -> void:
	_play_table(DraftArena.daily_id(), [] as Array[int], 3)
	Session.close_draft()
	assert_true(Session.daily_prize_claimed())
	Session.daily_day_override = DAY + 1
	assert_false(Session.daily_prize_claimed(), "a new day, a new prize")
	var gold: int = Session.gold
	_play_table(DraftArena.daily_id(), [] as Array[int], 3)
	assert_gt(Session.gold, gold)
	assert_true(Session.daily_prize_claimed())
	Session.close_draft()


func test_day_numbers_follow_the_calendar() -> void:
	assert_eq(DailyPrize.day_number({"year": 2026, "month": 11, "day": 29}), DAY)
	assert_eq(DailyPrize.day_number({"year": 2026, "month": 11, "day": 30}), DAY + 1)
	assert_eq(DailyPrize.day_number({"year": 2026, "month": 12, "day": 1}), DAY + 2)
	assert_eq(DailyPrize.day_number({"year": 2027, "month": 1, "day": 1}), DAY + 33)
	assert_gt(DailyPrize.day_number(), 20000, "today, by the system clock")


func test_the_clock_cannot_farm_the_daily_prize() -> void:
	# back in time: nothing
	assert_true(DailyPrize.claim(1, DAY))
	assert_false(DailyPrize.available(1, DAY - 1), "the clock set back a day")
	assert_false(DailyPrize.available(1, DAY - 400), "or a year")
	assert_false(DailyPrize.claim(1, DAY), "the same day twice")
	# forward to claim early: paid once, and then every campaign waits until the real date has passed the claimed day
	assert_true(DailyPrize.claim(1, DAY + 10), "clock set ten days ahead")
	assert_false(DailyPrize.available(1, DAY + 1), "back at the real date: locked")
	assert_false(DailyPrize.available(2, DAY + 1), "for the other campaigns too")
	assert_false(DailyPrize.available(1, DAY + 10))
	assert_true(DailyPrize.available(1, DAY + 11), "until the real date passes it")
	assert_true(DailyPrize.available(2, DAY + 10), "another campaign may claim on the latest day itself")


func test_an_older_save_or_a_deleted_file_cannot_bring_the_prize_back() -> void:
	Session.save_enabled = true  # the account file is written (under the test save folder)
	var saved_path: String = Session.save_path
	Session.save_path = "user://test_saves/nov29_daily_save.json"
	var before_claim: Dictionary = Session.counters.duplicate(true)
	_play_table(DraftArena.daily_id(), [] as Array[int], 3)
	Session.close_draft()
	assert_true(FileAccess.file_exists(SaveGuard.safe(ACCOUNT_PATH)), "the account record is on disk")
	# an older save of the campaign (its counters from before the claim), the file still there
	var after_claim: Dictionary = Session.counters.duplicate(true)
	Session.counters = before_claim
	DailyPrize.reset()
	assert_true(Session.daily_prize_claimed(), "the account file remembers")
	# the file deleted, the save as it is now
	Session.counters = after_claim
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGuard.safe(ACCOUNT_PATH)))
	DailyPrize.reset()
	assert_true(Session.daily_prize_claimed(), "the save remembers")
	Session.save_enabled = false
	Session.save_path = saved_path


func test_the_account_file_is_one_of_the_guarded_files() -> void:
	assert_true(SaveGuard.REAL_FILES.has("user://daily_account.json"))
	assert_eq(SaveGuard.redirected("user://daily_account.json"), "user://test_saves/daily_account.json")


# ---- the menu ---------------------------------------------------------------------------------------------------------------------


func _find(root: Node, node_name: String) -> Node:
	return root.find_child(node_name, true, false)


func test_the_menu_says_todays_prize_claimed() -> void:
	var screen: DraftHubScreen = DraftHubScreen.for_state("", {}) as DraftHubScreen
	add_child_autofree(screen)
	await wait_frames(2)
	var tile: Node = _find(screen, "Mode_daily")
	assert_not_null(tile)
	assert_null(tile.find_child("PrizeClaimed", true, false), "not claimed yet")
	screen._choose_mode(DraftHubScreen.DAILY)
	await wait_frames(2)
	assert_not_null(_find(screen, "RewardChips"), "the prize is shown")
	var line: Label = _find(screen, "RewardLine") as Label
	assert_string_contains(line.text, "once a day")
	assert_string_contains(line.text, "three wins", "Nov 29 night: the prize is for a winning run")
	assert_string_contains(line.text, "try again today")
	assert_true(DailyPrize.claim(CampaignSlots.active, DAY, 0, false))
	screen._refresh()
	await wait_frames(2)
	tile = _find(screen, "Mode_daily")
	var claimed: Label = tile.find_child("PrizeClaimed", true, false) as Label
	assert_not_null(claimed, "the tile says so")
	assert_eq(claimed.text, "Today's prize claimed")
	var details: Node = _find(screen, "Details")
	assert_not_null(details.find_child("PrizeClaimed", true, false), "and so does the Rewards strip")
	assert_null(details.find_child("RewardChips", true, false), "which shows no prize")
	var start: BaseButton = details.find_child("Start", true, false) as BaseButton
	assert_false(start.disabled, "it can still be played")
