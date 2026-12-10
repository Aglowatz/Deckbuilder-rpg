extends GutTest
## Dec 9 night (Part A): the owner's decisions on "Dec 8 + Dec 9".
## 1. A zone's roaming enemies are Caught Unprepared again until the first zone is freed; side dungeons stay at full strength.
## 2. A side dungeon's door says "meant for later" until the first zone is freed, and no quest step points a new player at one.
## 3. The Test Kitchen keeps -1 attack on its units until two zones are freed, under its own badge.
## 4. Plume's broadcast keeps "start expecting visitors".

const ZONES: Array[String] = ["beefcake", "necrocrat", "gourmand", "refusemancer"]
const ROAMERS: Dictionary = {"beefcake": "golem", "necrocrat": "intern", "gourmand": "casserole", "refusemancer": "scarecrow"}


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.profile.intro_dungeon_cleared = true


func after_each() -> void:
	Session.main_dungeon_active = false
	Session.mini_active = false
	Session.zone_run = null
	Session.run = null


func _badge(context: BattleContext, badge_name: String) -> RuleBadges.Badge:
	for badge: RuleBadges.Badge in context.rule_badges:
		if badge.name == badge_name:
			return badge
	return null


func _eased_attack(context: BattleContext) -> int:
	var total: int = 0
	for modifier: Modifier in context.game.players[1].modifiers.modifiers:
		if modifier.kind == Modifier.Kind.STAT_CHANGE and modifier.label == ZoneOrderEase.LABEL:
			total += modifier.value
	return total


func _dungeon_fight(zone_id: String, key: String, side: bool) -> BattleContext:
	Session.zone_run = ZoneRun.enter(zone_id, Session.profile, Session.deck)
	Session.dungeon_key = key
	Session.dungeon_map = MainDungeons.build_map(key)
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.main_dungeon_active = not side
	Session.mini_active = side
	return Session.make_dungeon_battle(Session.dungeon_map.boss())


func _first_roamer(zone_id: String) -> String:
	return str(ROAMERS.get(zone_id, ""))


# ---- 1. roamers ----

func test_every_zones_roamers_are_caught_unprepared_until_the_first_zone_is_freed() -> void:
	for zone_id: String in ZONES:
		Session.begin_zone_visit(zone_id)
		var enemy_type: String = _first_roamer(zone_id)
		assert_ne(enemy_type, "", zone_id)
		var full: int = ZoneEnemies.info(zone_id, enemy_type).hp
		var context: BattleContext = Session.make_zone_battle(enemy_type, "test")
		var badge: RuleBadges.Badge = _badge(context, ZoneOrderEase.BADGE_NAME)
		assert_not_null(badge, "%s: the roamer's fight shows Caught Unprepared" % zone_id)
		assert_eq(context.game.players[1].hp, maxi(4, roundi(float(full) * ZoneOrderEase.hp_factor(zone_id, 0))), "%s: the gatekeeper's HP factor" % zone_id)
		assert_eq(_eased_attack(context), ZoneOrderEase.attack_ease(zone_id, 0), "%s: the gatekeeper's attack ease" % zone_id)
		if badge != null:
			assert_eq(badge.text, ZoneOrderEase.badge(zone_id, 0).text, "the same badge text as the gatekeeper's")
		Session.zone_run = null


func test_roamers_fight_at_full_strength_once_any_zone_is_free() -> void:
	Session.complete_zone("beefcake")
	for zone_id: String in ["necrocrat", "gourmand", "refusemancer"]:
		Session.begin_zone_visit(zone_id)
		var enemy_type: String = _first_roamer(zone_id)
		var context: BattleContext = Session.make_zone_battle(enemy_type, "test")
		assert_null(_badge(context, ZoneOrderEase.BADGE_NAME), "%s: no badge" % zone_id)
		assert_eq(context.game.players[1].hp, ZoneEnemies.info(zone_id, enemy_type).hp, "%s: full HP" % zone_id)
		assert_eq(_eased_attack(context), 0)
		Session.zone_run = null


func test_the_capitals_roamers_are_never_eased() -> void:
	assert_null(ZoneOrderEase.badge(CapitalZone.ID, 0))
	assert_eq(ZoneOrderEase.hp_factor(CapitalZone.ID, 0), 1.0)


func test_side_dungeons_stay_at_full_strength() -> void:
	var sides: Dictionary = {"necrocrat": "S-NECRO", "gourmand": "S-GOUR", "refusemancer": "S-REF"}
	for zone_id: String in sides.keys():
		var context: BattleContext = _dungeon_fight(zone_id, str(sides[zone_id]), true)
		assert_null(_badge(context, ZoneOrderEase.BADGE_NAME), zone_id)
		assert_null(_badge(context, ZoneOrderEase.KITCHEN_BADGE_NAME), zone_id)
		assert_eq(_eased_attack(context), 0, zone_id)
		assert_eq(context.game.players[1].hp, Session.dungeon_map.boss().enemy_hp, zone_id)


# ---- 2. side dungeon doors and quests ----

func test_the_door_note_shows_only_until_the_first_zone_is_freed() -> void:
	for zone_id: String in ZONES:
		assert_eq(LevelHints.later_note(zone_id, 0), "This place is meant for later: its foes are at full strength.", zone_id)
		assert_eq(LevelHints.later_note(zone_id, 1), "", zone_id)
	assert_eq(LevelHints.later_note("town", 0), "", "the Forgotten Vault is meant for the start")
	assert_eq(LevelHints.later_note(CapitalZone.ID, 0), "")


func test_the_zone_door_dialog_carries_the_note() -> void:
	var source: String = FileAccess.get_file_as_string("res://world/zone/zone_scene.gd")
	assert_string_contains(source, "dialog.add_note(LevelHints.later_note(def.id, Session.completed_zone_count()), LevelHints.AMBER)")
	var dialog: ConfirmDialog = ConfirmDialog.ask(self, "The Raw Deal", "A walk-in freezer.", "Enter", "Not yet")
	dialog.add_note(LevelHints.later_note("gourmand", 0), LevelHints.AMBER)
	var note: Label = dialog.find_child("Note", true, false) as Label
	assert_not_null(note, "the note is on the dialog")
	if note != null:
		assert_eq(note.text, LevelHints.LATER_NOTE)
	dialog.queue_free()
	var later: ConfirmDialog = ConfirmDialog.ask(self, "The Raw Deal", "A walk-in freezer.", "Enter", "Not yet")
	later.add_note(LevelHints.later_note("gourmand", 1), LevelHints.AMBER)
	assert_null(later.find_child("Note", true, false), "and gone once a zone is free")
	later.queue_free()


func test_no_clear_it_step_points_at_an_early_wall_before_the_first_freed_zone() -> void:
	var state: UnlockState = Session.unlock_state()
	for dungeon_id: String in ["S-REF", "S-GOUR"]:
		var side: String = str(ZoneQuestDefinitions.SIDE_QUESTS[dungeon_id])
		Session.quest_log.completed.append(side)
		var way_in: QuestData = QuestCatalog.find(ZoneQuestDefinitions.way_in_id(dungeon_id))
		assert_not_null(way_in, dungeon_id)
		assert_false(Condition.met(way_in.prerequisite, Session.unlock_state()), "%s: its way-in quest waits for a freed zone" % dungeon_id)
	var number: QuestData = QuestCatalog.find(ZoneQuestDefinitions.SIDE_NECRO)
	assert_false(Condition.met(number.prerequisite, state), "Take a Number (clear the Waiting Room) waits too")
	Session.complete_zone("beefcake")
	for dungeon_id: String in ["S-REF", "S-GOUR"]:
		var way_in: QuestData = QuestCatalog.find(ZoneQuestDefinitions.way_in_id(dungeon_id))
		assert_true(Condition.met(way_in.prerequisite, Session.unlock_state()), "%s: given once a zone is free" % dungeon_id)
	assert_true(Condition.met(number.prerequisite, Session.unlock_state()))


func test_the_other_way_in_quests_are_not_held_back() -> void:
	for dungeon_id: String in ["S-TOWN", "S-CAP", "S-BEEF"]:
		var way_in: QuestData = QuestCatalog.find(ZoneQuestDefinitions.way_in_id(dungeon_id))
		assert_eq(way_in.prerequisite.kind, Condition.Kind.QUEST_COMPLETED, dungeon_id)


# ---- 3. the Test Kitchen ----

func test_the_kitchen_ease_is_one_attack_with_exactly_one_zone_free() -> void:
	assert_eq(ZoneOrderEase.kitchen_attack_ease("gourmand", 0), 0, "none free: Caught Unprepared already takes the 1")
	assert_eq(ZoneOrderEase.kitchen_attack_ease("gourmand", 1), -1)
	assert_eq(ZoneOrderEase.kitchen_attack_ease("gourmand", 2), 0, "over once two zones are free")
	assert_eq(ZoneOrderEase.kitchen_attack_ease("gourmand", 3), 0)
	assert_eq(ZoneOrderEase.kitchen_attack_ease("gourmand", 1, true), 0, "not in a freed Buffet")
	for zone_id: String in ["beefcake", "necrocrat", "refusemancer", CapitalZone.ID]:
		assert_eq(ZoneOrderEase.kitchen_attack_ease(zone_id, 1), 0, zone_id)
		assert_null(ZoneOrderEase.kitchen_badge(zone_id, 1))


func test_the_kitchen_badge_reads_like_caught_unprepared() -> void:
	var badge: RuleBadges.Badge = ZoneOrderEase.kitchen_badge("gourmand", 1)
	assert_eq(badge.name, "Half-Built Arsenal")
	assert_eq(badge.text, "The Test Kitchen's war machines are not finished yet.\nEnemy units: -1 attack.\nLasts until you free two zones.")
	assert_true(badge.good, "a rule that helps the player")
	assert_true(ZoneOrderEase.is_ease_badge(badge.name))
	assert_eq(RulesBrief.rule_text(badge, [badge] as Array[RuleBadges.Badge]).split("\n").size(), 3, "the Before the fight card shows all three lines")
	assert_true(RuleBadges.fight_specific([badge] as Array[RuleBadges.Badge]).is_empty(), "a standing rule, not one of this fight")


func test_the_test_kitchen_fights_with_one_less_attack_as_a_second_zone() -> void:
	Session.complete_zone("beefcake")
	var context: BattleContext = _dungeon_fight("gourmand", "gourmand", false)
	assert_not_null(_badge(context, ZoneOrderEase.KITCHEN_BADGE_NAME), "the badge shows")
	assert_null(_badge(context, ZoneOrderEase.BADGE_NAME), "and it is not Caught Unprepared")
	assert_eq(_eased_attack(context), -1)
	assert_eq(context.game.players[1].hp, Session.dungeon_map.boss().enemy_hp, "HP is whole")
	Session.complete_zone("necrocrat")
	context = _dungeon_fight("gourmand", "gourmand", false)
	assert_null(_badge(context, ZoneOrderEase.KITCHEN_BADGE_NAME), "gone as a third zone")
	assert_eq(_eased_attack(context), 0)


func test_as_a_first_zone_the_kitchen_has_only_caught_unprepared() -> void:
	var context: BattleContext = _dungeon_fight("gourmand", "gourmand", false)
	assert_not_null(_badge(context, ZoneOrderEase.BADGE_NAME))
	assert_null(_badge(context, ZoneOrderEase.KITCHEN_BADGE_NAME))
	assert_eq(_eased_attack(context), -1, "one, not two")


func test_the_buffets_gatekeeper_roamers_and_side_dungeon_do_not_get_the_kitchen_ease() -> void:
	Session.complete_zone("beefcake")
	var gate: BattleContext = Session.make_npc_challenge_battle("gourmand")
	assert_null(_badge(gate, ZoneOrderEase.KITCHEN_BADGE_NAME))
	assert_eq(_eased_attack(gate), 0)
	Session.begin_zone_visit(BuffetZone.ID)
	var roamer: BattleContext = Session.make_zone_battle("casserole", BuffetGates.INSTANCE_BATTLE)
	assert_null(_badge(roamer, ZoneOrderEase.KITCHEN_BADGE_NAME))
	assert_eq(_eased_attack(roamer), 0)
	var side: BattleContext = _dungeon_fight("gourmand", "S-GOUR", true)
	assert_null(_badge(side, ZoneOrderEase.KITCHEN_BADGE_NAME))
	assert_eq(_eased_attack(side), 0)


# ---- 4. Plume ----

func test_plume_still_says_start_expecting_visitors() -> void:
	var story: StoryText = StoryText.shared()
	assert_string_contains(story.text("zone.primm_alert.body"), "to start expecting visitors")
	assert_eq(story.text("zone.primm_alert.line"), "Nobody is Caught Unprepared from now on: gatekeepers, roaming enemies and main dungeons are ready for you.")


# ---- 10. the two old smokes ----

func test_the_two_failing_old_smokes_are_retired() -> void:
	for gone: String in ["res://tools/battle_human_turns_smoke.gd", "res://tools/battle_human_turns_smoke.tscn", "res://tools/run_battle_human_smoke.sh",
			"res://tools/card_games_smoke.gd", "res://tools/card_games_smoke_launcher.gd", "res://tools/card_games_smoke_launcher.tscn", "res://tools/run_card_games_smoke.sh"]:
		assert_false(FileAccess.file_exists(gone), "%s is retired" % gone)
	var readme: String = FileAccess.get_file_as_string("res://README.md")
	assert_false(readme.contains("run_battle_human_smoke") or readme.contains("run_card_games_smoke"), "the read-me no longer lists them")
	for kept: String in ["res://tools/run_gamepad_smoke.sh", "res://tools/run_hover_probe.sh", "res://tools/run_capital_walk_smoke.sh"]:
		assert_true(FileAccess.file_exists(kept), "%s stays" % kept)
