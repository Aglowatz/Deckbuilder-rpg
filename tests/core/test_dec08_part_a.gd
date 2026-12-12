extends GutTest
## Dec 8 (Part A): Caught Unprepared reworked. Only a zone's gatekeeper fight and its main-dungeon fights are eased, and only until the
## player frees their first zone; then Primm is on alert. Side dungeons always fight at full strength. (Dec 9 night: roamers are eased again.)
## The numbers are the old ones (the owner's rule).

const ZONES: Array[String] = ["beefcake", "necrocrat", "gourmand", "refusemancer"]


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


func _badge(context: BattleContext) -> RuleBadges.Badge:
	for badge: RuleBadges.Badge in context.rule_badges:
		if badge.name == ZoneOrderEase.BADGE_NAME:
			return badge
	return null


func _eased_attack(context: BattleContext) -> int:
	var total: int = 0
	for modifier: Modifier in context.game.players[1].modifiers.modifiers:
		if modifier.kind == Modifier.Kind.STAT_CHANGE and modifier.label == ZoneOrderEase.LABEL:
			total += modifier.value
	return total


func _dungeon_boss(zone_id: String, key: String, side: bool) -> BattleContext:
	Session.zone_run = ZoneRun.enter(zone_id, Session.profile, Session.deck)
	Session.dungeon_key = key
	Session.dungeon_map = MainDungeons.build_map(key)
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.main_dungeon_active = not side
	Session.mini_active = side
	return Session.make_dungeon_battle(Session.dungeon_map.boss())


func test_the_numbers_are_the_old_ones() -> void:
	assert_almost_eq(ZoneOrderEase.hp_factor("beefcake", 0), 0.85, 0.0001)
	assert_almost_eq(ZoneOrderEase.hp_factor("necrocrat", 0), 0.95 * 0.85, 0.0001)
	assert_almost_eq(ZoneOrderEase.hp_factor("gourmand", 0), 0.94 * 0.85, 0.0001)
	assert_almost_eq(ZoneOrderEase.hp_factor("refusemancer", 0), 0.65, 0.0001, "the floor")
	assert_eq([ZoneOrderEase.attack_ease("beefcake", 0), ZoneOrderEase.attack_ease("necrocrat", 0), ZoneOrderEase.attack_ease("gourmand", 0), ZoneOrderEase.attack_ease("refusemancer", 0)], [0, -1, -1, -2])


func test_it_stops_for_every_zone_once_any_zone_is_freed() -> void:
	for zone_id: String in ZONES:
		for freed: int in [1, 2, 3, 4]:
			assert_eq(ZoneOrderEase.hp_factor(zone_id, freed), 1.0, "%s with %d freed" % [zone_id, freed])
			assert_eq(ZoneOrderEase.attack_ease(zone_id, freed), 0)
			assert_null(ZoneOrderEase.badge(zone_id, freed))
	assert_eq(ZoneOrderEase.hp_factor(CapitalZone.ID, 0), 1.0, "the Capital is never eased")
	assert_null(ZoneOrderEase.badge(CapitalZone.ID, 0))


func test_the_badge_text_is_the_owners_three_lines() -> void:
	var dump: RuleBadges.Badge = ZoneOrderEase.badge("refusemancer", 0)
	assert_eq(dump.name, "Caught Unprepared")
	assert_eq(dump.text, "The enemies are caught off guard.\nEnemy HP: about 35% lower. Enemy units: -2 attack.\nLasts until you free your first zone; then Primm is on alert.")
	var buffet: RuleBadges.Badge = ZoneOrderEase.badge("gourmand", 0)
	assert_eq(buffet.text, "The enemies are caught off guard.\nEnemy HP: about 20% lower. Enemy units: -1 attack.\nLasts until you free your first zone; then Primm is on alert.")
	var gainlands: RuleBadges.Badge = ZoneOrderEase.badge("beefcake", 0)
	assert_eq(gainlands.text, "The enemies are caught off guard.\nEnemy HP: about 15% lower.\nLasts until you free your first zone; then Primm is on alert.", "no attack line when it is 0")
	assert_true(gainlands.good)


func test_every_gatekeeper_is_eased_until_the_first_zone_is_freed() -> void:
	for zone_id: String in ZONES:
		var plain: int = CorruptedNpcs.enemy_setup(Session.content, zone_id).starting_hp
		var context: BattleContext = Session.make_npc_challenge_battle(zone_id)
		assert_not_null(_badge(context), "%s: the badge shows" % zone_id)
		assert_eq(context.game.players[1].hp, maxi(4, roundi(float(plain) * ZoneOrderEase.hp_factor(zone_id, 0))), zone_id)
		assert_eq(_eased_attack(context), ZoneOrderEase.attack_ease(zone_id, 0), zone_id)
	Session.complete_zone("beefcake")
	for zone_id: String in ["necrocrat", "gourmand", "refusemancer"]:
		var plain: int = CorruptedNpcs.enemy_setup(Session.content, zone_id).starting_hp
		var context: BattleContext = Session.make_npc_challenge_battle(zone_id)
		assert_null(_badge(context), "%s: no badge after the first zone is freed" % zone_id)
		assert_eq(context.game.players[1].hp, plain, "%s: full HP" % zone_id)
		assert_eq(_eased_attack(context), 0)


func test_every_main_dungeon_is_eased_until_the_first_zone_is_freed() -> void:
	for zone_id: String in ZONES:
		var context: BattleContext = _dungeon_boss(zone_id, zone_id, false)
		var boss: DungeonMap.MapNode = Session.dungeon_map.boss()
		assert_not_null(_badge(context), "%s: the badge shows in its main dungeon" % zone_id)
		assert_lt(context.game.players[1].hp, boss.enemy_hp, zone_id)
		assert_eq(_eased_attack(context), ZoneOrderEase.attack_ease(zone_id, 0), zone_id)
	Session.complete_zone("necrocrat")
	for zone_id: String in ["beefcake", "gourmand", "refusemancer"]:
		var context: BattleContext = _dungeon_boss(zone_id, zone_id, false)
		assert_null(_badge(context), "%s: not eased once a zone is free" % zone_id)
		assert_eq(_eased_attack(context), ZoneOrderEase.kitchen_attack_ease(zone_id, 1), "only the Test Kitchen keeps -1, until two zones are free (Dec 9 night)")


func test_a_side_dungeon_is_never_eased() -> void:
	var sides: Dictionary = {"beefcake": "S-BEEF", "necrocrat": "S-NECRO", "gourmand": "S-GOUR", "refusemancer": "S-REF"}
	for zone_id: String in ZONES:
		var context: BattleContext = _dungeon_boss(zone_id, str(sides[zone_id]), true)
		var boss: DungeonMap.MapNode = Session.dungeon_map.boss()
		assert_null(_badge(context), "%s: no badge in the side dungeon" % zone_id)
		assert_eq(_eased_attack(context), 0, zone_id)
		assert_eq(context.game.players[1].hp, boss.enemy_hp, "%s: the side dungeon's boss has its full HP" % zone_id)


func test_a_roamer_is_eased_again_until_the_first_zone_is_freed() -> void:
	# Dec 9 night (Part A1): the owner gave roamers Caught Unprepared back (Dec 8 had them at full strength)
	Session.begin_zone_visit(BuffetZone.ID)
	var context: BattleContext = Session.make_zone_battle("casserole", BuffetGates.INSTANCE_BATTLE)
	assert_not_null(_badge(context), "the badge shows on a roamer while no zone is freed")
	assert_eq(_eased_attack(context), -1)
	assert_lt(context.game.players[1].hp, ZoneEnemies.info(BuffetZone.ID, "casserole").hp, "less HP")
	assert_eq(Session.completed_zone_count(), 0)


func test_primm_goes_on_alert_once_after_the_first_zone() -> void:
	assert_false(Session.take_primm_alert(), "not before a zone is free")
	Session.complete_zone("gourmand")
	assert_true(Session.take_primm_alert(), "right after the first zone")
	assert_false(Session.take_primm_alert(), "only once")
	Session.complete_zone("beefcake")
	assert_false(Session.take_primm_alert())
	var story: StoryText = StoryText.shared()
	assert_eq(story.text("zone.primm_alert.title"), "PRIMM IS ON ALERT")
	assert_string_contains(story.text("zone.primm_alert.body"), "Deputy Minister of Good News")
	assert_false(story.text("zone.primm_alert.body").contains("{"), "the villain's title is filled in")
	assert_string_contains(story.text("zone.primm_alert.line"), "Nobody is Caught Unprepared from now on")


func test_an_old_save_with_zones_already_free_gets_no_alert() -> void:
	Session.flags[str(ZoneCompletion.flag_name("beefcake"))] = true
	Session.flags[str(ZoneCompletion.flag_name("necrocrat"))] = true
	assert_false(Session.take_primm_alert(), "two zones free: the moment has passed")
	assert_null(_badge(Session.make_npc_challenge_battle("gourmand")), "and it follows the rule from its current state")


func test_the_zone_scene_shows_the_alert_after_the_freed_announcement() -> void:
	var source: String = FileAccess.get_file_as_string("res://world/zone/zone_scene.gd")
	assert_string_contains(source, "_show_primm_alert()")  # Dec 12: followed by `_show_high_alert())`
	assert_string_contains(source, "Session.take_primm_alert()")


func test_the_before_the_fight_card_shows_all_three_lines() -> void:
	var badges: Array[RuleBadges.Badge] = [ZoneOrderEase.badge("refusemancer", 0)]
	var text: String = RulesBrief.rule_text(badges[0], badges)
	assert_string_contains(text, "Enemy HP: about 35% lower. Enemy units: -2 attack.")
	assert_string_contains(text, "Lasts until you free your first zone; then Primm is on alert.")
	assert_eq(text.split("\n").size(), 3)
	assert_string_contains(badges[0].tooltip(), "Enemy units: -2 attack.", "and so does the badge's tooltip in the fight")
