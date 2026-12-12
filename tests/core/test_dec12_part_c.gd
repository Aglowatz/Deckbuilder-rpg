extends GutTest
## Dec 12 (Part C): High Alert. Once three zones are freed, the remaining zone's gatekeeper and main-dungeon fights get enemy units
## +1/+1; roamers and side dungeons do not; it ends when that zone is freed; the castle and the Capital never have it; a save that
## already has three zones free gets it from its state.

const ZONES: Array[String] = ["beefcake", "necrocrat", "gourmand", "refusemancer"]
const MAIN: Dictionary = {"beefcake": "beefcake", "necrocrat": "necrocrat", "gourmand": "gourmand", "refusemancer": "refusemancer"}  # a main dungeon's key is its zone id
const SIDE: Dictionary = {"beefcake": "S-IRON", "necrocrat": "S-NECRO", "gourmand": "S-GOUR", "refusemancer": "S-REF"}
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


func _free_all_but(last: String) -> void:
	for zone_id: String in ZONES:
		if zone_id != last:
			Session.complete_zone(zone_id)


func _badge(context: BattleContext, badge_name: String) -> RuleBadges.Badge:
	for badge: RuleBadges.Badge in context.rule_badges:
		if badge.name == badge_name:
			return badge
	return null


func _alert_bonus(context: BattleContext) -> Vector2i:
	var total: Vector2i = Vector2i.ZERO
	for modifier: Modifier in context.game.players[1].modifiers.modifiers:
		if modifier.kind == Modifier.Kind.STAT_CHANGE and modifier.label == HighAlert.LABEL:
			total += Vector2i(modifier.value, modifier.value2)
	return total


func _dungeon_fight(zone_id: String, key: String, side: bool) -> BattleContext:
	Session.zone_run = ZoneRun.enter(zone_id, Session.profile, Session.deck)
	Session.dungeon_key = key
	Session.dungeon_map = MainDungeons.build_map(key)
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.main_dungeon_active = not side
	Session.mini_active = side
	return Session.make_dungeon_battle(Session.dungeon_map.boss())


# ---- the rule ----

func test_it_starts_at_three_zones_freed_and_only_in_the_zone_that_is_left() -> void:
	for zone_id: String in ZONES:
		for freed: int in [0, 1, 2]:
			assert_false(HighAlert.applies(zone_id, freed), "%s with %d free" % [zone_id, freed])
			assert_null(HighAlert.badge(zone_id, freed))
			assert_eq(HighAlert.unit_bonus(zone_id, freed), Vector2i.ZERO)
		assert_true(HighAlert.applies(zone_id, 3), zone_id)
		assert_eq(HighAlert.unit_bonus(zone_id, 3), Vector2i(1, 1))
		assert_false(HighAlert.applies(zone_id, 3, true), "a freed zone is never on High Alert")
		assert_false(HighAlert.applies(zone_id, 4, true), "and it ends when the last zone is freed")
	for other: String in [CapitalZone.ID, "town", "forest", "final", ""]:
		assert_false(HighAlert.applies(other, 3), "not %s" % other)
		assert_false(HighAlert.applies(other, 4), "not %s" % other)


func test_the_badge_text_is_the_owners() -> void:
	var badge: RuleBadges.Badge = HighAlert.badge("refusemancer", 3)
	assert_not_null(badge)
	assert_eq(badge.name, "High Alert")
	assert_eq(badge.text, "Your exploits have the last zone on high alert.\nEnemy units: +1/+1.")
	assert_eq(badge.side, RuleBadges.SIDE_ENEMY)
	assert_false(badge.is_good(), "it hurts: not green")
	assert_eq(badge.color(), Color("e8625a"), "red, where Caught Unprepared is green")
	assert_ne(badge.color(), ZoneOrderEase.badge("refusemancer", 0).color())
	assert_true(IconArt.has(badge.icon) or ResourceLoader.exists("res://assets/icons/game-icons/%s.svg" % badge.icon), "its icon exists")


func test_the_before_the_fight_card_and_the_tooltip_show_every_line() -> void:
	var badge: RuleBadges.Badge = HighAlert.badge("gourmand", 3)
	var badges: Array[RuleBadges.Badge] = [badge]
	assert_true(ZoneOrderEase.is_ease_badge(HighAlert.BADGE_NAME), "a standing rule: its card shows every line")
	assert_eq(RulesBrief.rule_text(badge, badges), "Your exploits have the last zone on high alert.\nEnemy units: +1/+1.")
	assert_string_contains(badge.tooltip(), "Your exploits have the last zone on high alert.\nEnemy units: +1/+1.")
	assert_string_contains(badge.tooltip(), "Applies to the enemy only.")
	assert_true(RuleBadges.fight_specific(badges).is_empty(), "not a rule of one fight")


# ---- the scope, in real fights ----

func test_the_last_zones_gatekeeper_is_on_high_alert() -> void:
	for last: String in ZONES:
		Session.new_game()
		Session.ensure_game(Affinity.Type.BEEFCAKE)
		_free_all_but(last)
		assert_eq(Session.completed_zone_count(), 3)
		var context: BattleContext = Session.make_npc_challenge_battle(last)
		assert_not_null(_badge(context, HighAlert.BADGE_NAME), "%s: the badge" % last)
		assert_null(_badge(context, ZoneOrderEase.BADGE_NAME), "%s: never both" % last)
		assert_eq(_alert_bonus(context), Vector2i(1, 1), last)
		# an enemy unit on the board is one bigger on both numbers
		var unit: CardData = TokenRegistry.data("T-01")
		var token: CardInstance = context.game.create_token(1, unit)
		assert_not_null(token)
		var plain: ModifierSet = ModifierSet.new()
		for modifier: Modifier in context.game.players[1].modifiers.modifiers:
			if modifier.label != HighAlert.LABEL:
				plain.add(modifier)
		assert_eq(_bonus_of(context.game, 1, unit) - plain.stat_bonus_for(unit), Vector2i(1, 1), "%s: an enemy unit is +1/+1 bigger than without the rule" % last)
		for modifier: Modifier in context.game.players[0].modifiers.modifiers:
			assert_ne(modifier.label, HighAlert.LABEL, "%s: nothing on the player's side" % last)


func _bonus_of(game: GameState, seat: int, unit: CardData) -> Vector2i:
	return game.players[seat].modifiers.stat_bonus_for(unit)


func test_every_fight_of_the_last_zones_main_dungeon_is_on_high_alert() -> void:
	for last: String in ZONES:
		Session.new_game()
		Session.ensure_game(Affinity.Type.BEEFCAKE)
		Session.profile.intro_dungeon_cleared = true
		_free_all_but(last)
		Session.zone_run = ZoneRun.enter(last, Session.profile, Session.deck)
		Session.dungeon_key = str(MAIN[last])
		Session.dungeon_map = MainDungeons.build_map(Session.dungeon_key)
		Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
		Session.main_dungeon_active = true
		Session.mini_active = false
		var fights: int = 0
		for node: DungeonMap.MapNode in Session.dungeon_map.nodes:
			if node.enemy_name.is_empty():
				continue
			var context: BattleContext = Session.make_dungeon_battle(node)
			fights += 1
			assert_not_null(_badge(context, HighAlert.BADGE_NAME), "%s: %s" % [last, node.enemy_name])
			assert_eq(_alert_bonus(context), Vector2i(1, 1), "%s: %s" % [last, node.enemy_name])
		assert_gt(fights, 3, "%s: every fight of the dungeon was checked" % last)
		after_each()


func test_roamers_and_side_dungeons_are_unaffected() -> void:
	for last: String in ZONES:
		Session.new_game()
		Session.ensure_game(Affinity.Type.BEEFCAKE)
		Session.profile.intro_dungeon_cleared = true
		_free_all_but(last)
		Session.begin_zone_visit(last)
		var roamer: BattleContext = Session.make_zone_battle(str(ROAMERS[last]), "test")
		assert_null(_badge(roamer, HighAlert.BADGE_NAME), "%s: a roamer has no badge" % last)
		assert_eq(_alert_bonus(roamer), Vector2i.ZERO, "%s: and no bonus" % last)
		Session.zone_run = null
		var side: BattleContext = _dungeon_fight(last, str(SIDE[last]), true)
		assert_null(_badge(side, HighAlert.BADGE_NAME), "%s: its side dungeon has no badge" % last)
		assert_eq(_alert_bonus(side), Vector2i.ZERO, "%s: and no bonus" % last)
		after_each()


func test_nothing_before_three_zones_and_nothing_in_a_freed_zone() -> void:
	Session.complete_zone("beefcake")
	Session.complete_zone("necrocrat")
	for zone_id: String in ["gourmand", "refusemancer"]:
		assert_null(_badge(Session.make_npc_challenge_battle(zone_id), HighAlert.BADGE_NAME), "two free: %s" % zone_id)
		assert_null(_badge(_dungeon_fight(zone_id, str(MAIN[zone_id]), false), HighAlert.BADGE_NAME), "two free: %s" % zone_id)
		after_each()
	Session.complete_zone("gourmand")
	# a freed zone's dungeon, replayed, is not on High Alert; the last one is
	assert_null(_badge(_dungeon_fight("gourmand", "gourmand", false), HighAlert.BADGE_NAME))
	after_each()
	assert_not_null(_badge(_dungeon_fight("refusemancer", "refusemancer", false), HighAlert.BADGE_NAME))
	after_each()
	Session.complete_zone("refusemancer")
	assert_null(_badge(_dungeon_fight("refusemancer", "refusemancer", false), HighAlert.BADGE_NAME), "it ends when that zone is freed")
	assert_eq(HighAlert.zone_on_alert(Session.flags), "")


func test_the_castle_is_never_on_high_alert() -> void:
	for zone_id: String in ZONES:
		Session.complete_zone(zone_id)
	assert_eq(HighAlert.zone_on_alert(Session.flags), "")
	assert_false(HighAlert.applies("final", Session.completed_zone_count()))
	assert_false(HighAlert.applies(CapitalZone.ID, 3))


# ---- old saves and the notice ----

func test_an_old_save_with_three_zones_free_is_on_high_alert_from_its_state() -> void:
	# an old save: three completion flags and nothing else (no notice flag, no High Alert data of any kind)
	for zone_id: String in ["beefcake", "necrocrat", "gourmand"]:
		Session.flags[str(ZoneCompletion.flag_name(zone_id))] = true
	assert_false(Session.flag(HighAlert.NOTICE_FLAG))
	assert_eq(HighAlert.zone_on_alert(Session.flags), "refusemancer")
	var context: BattleContext = Session.make_npc_challenge_battle("refusemancer")
	assert_not_null(_badge(context, HighAlert.BADGE_NAME))
	assert_eq(_alert_bonus(context), Vector2i(1, 1))
	assert_true(Session.take_high_alert(), "and it is told once")
	assert_false(Session.take_high_alert(), "only once")


func test_the_notice_comes_once_when_the_third_zone_is_freed() -> void:
	assert_false(Session.take_high_alert(), "nothing with no zone free")
	Session.complete_zone("beefcake")
	Session.complete_zone("necrocrat")
	assert_false(Session.take_high_alert(), "nothing with two free")
	assert_eq(HighAlert.zone_on_alert(Session.flags), "")
	Session.complete_zone("gourmand")
	assert_eq(HighAlert.zone_on_alert(Session.flags), "refusemancer")
	assert_true(Session.take_high_alert())
	assert_false(Session.take_high_alert())
	var story: StoryText = StoryText.shared()
	assert_eq(story.text("zone.high_alert.title"), "THE LAST ZONE IS ON HIGH ALERT")
	assert_string_contains(story.text("zone.high_alert.body"), "to full readiness")
	assert_string_contains(story.text("zone.high_alert.body"), "Deputy Minister of Good News")
	assert_false(story.text("zone.high_alert.body").contains("{villain_title}"), "the title is filled in")
	assert_string_contains(story.text("zone.high_alert.line"), "enemy units +1/+1")


func test_no_notice_after_primm_or_with_all_four_free() -> void:
	for zone_id: String in ZONES:
		Session.complete_zone(zone_id)
	assert_false(Session.take_high_alert())


func test_the_zone_scene_shows_the_broadcast_after_the_freed_screen_and_tells_old_saves() -> void:
	var source: String = FileAccess.get_file_as_string("res://world/zone/zone_scene.gd").replace("\r\n", "\n")
	assert_string_contains(source, "\t\t_show_primm_alert()\n\t\t_show_high_alert())")
	assert_string_contains(source, "\t\t_warn_rival_path()\n\t\t_tell_high_alert()")


func test_the_rule_audit_finds_the_alert_covered_by_its_badge() -> void:
	_free_all_but("necrocrat")
	var context: BattleContext = Session.make_npc_challenge_battle("necrocrat")
	assert_eq(RuleAudit.unshown(context), [] as Array[String], "every modifier on the foe's seat is covered by a shown badge")
