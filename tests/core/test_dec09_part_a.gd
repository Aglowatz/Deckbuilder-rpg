extends GutTest
## Dec 9 (Part A): the first line of Caught Unprepared is "The enemies are caught off guard." (the foes were not expecting anything; the
## old "They weren't expecting you this soon." implied an order of zones). The name stays, the two other lines stay, and the one text
## feeds the battle's rule badge, its tooltip and the "Before the fight" card.

const FIRST: String = "The enemies are caught off guard."
const OLD: String = "weren't expecting you"
const ZONES: Array[String] = ["beefcake", "necrocrat", "gourmand", "refusemancer"]


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.REFUSEMANCER)
	Session.set_flag(&"trial_cleared")


func test_the_name_stays_and_the_first_line_is_the_owners() -> void:
	assert_eq(ZoneOrderEase.BADGE_NAME, "Caught Unprepared")
	assert_eq(ZoneOrderEase.BADGE_INTRO, FIRST)
	for zone_id: String in ZONES:
		var badge: RuleBadges.Badge = ZoneOrderEase.badge(zone_id, 0)
		var lines: PackedStringArray = badge.text.split("\n")
		assert_eq(lines.size(), 3, "%s: three lines" % zone_id)
		assert_eq(lines[0], FIRST)
		assert_true(lines[1].begins_with("Enemy HP: about "), lines[1])
		assert_eq(lines[2], "Lasts until you free your first zone; then Primm is on alert.")
		assert_false(badge.text.contains(OLD))


func test_a_line_that_does_not_apply_is_left_out() -> void:
	assert_false(ZoneOrderEase.badge("beefcake", 0).text.contains("attack"), "the Gainlands have no attack ease")
	assert_eq(ZoneOrderEase.badge_text(1.0, -1), FIRST + "\nEnemy units: -1 attack.\n" + ZoneOrderEase.BADGE_ENDS, "no HP part when HP is whole")
	assert_eq(ZoneOrderEase.badge_text(1.0, 0), FIRST + "\n" + ZoneOrderEase.BADGE_ENDS, "no numbers line at all")


func test_the_gatekeepers_fight_carries_it_to_the_badge_the_tooltip_and_the_card() -> void:
	for zone_id: String in ZONES:
		var context: BattleContext = Session.make_npc_challenge_battle(zone_id)
		var found: RuleBadges.Badge = null
		for badge: RuleBadges.Badge in context.rule_badges:
			if badge.name == "Caught Unprepared":
				found = badge
		assert_not_null(found, "%s: the gatekeeper's fight shows the badge" % zone_id)
		if found == null:
			continue
		assert_true(found.text.begins_with(FIRST))
		assert_true(found.tooltip().begins_with(FIRST), "the tooltip starts with the same line")
		assert_eq(RulesBrief.rule_text(found, context.rule_badges).split("\n").size(), 3, "the Before the fight card keeps all three lines")
		assert_true(RulesBrief.rule_text(found, context.rule_badges).begins_with(FIRST))


func test_the_old_wording_is_gone_from_the_game() -> void:
	for path: String in ["res://core/zone/zone_order_ease.gd", "res://core/dungeon/rule_badges.gd", "res://ui/widgets/rules_brief.gd", "res://ui/widgets/rule_icon_row.gd", "res://data/story/intro_story.tres", "res://data/story/capital_story.tres", "res://ui/battle/tutorial_layer.gd"]:
		var source: String = FileAccess.get_file_as_string(path)
		assert_false(source.is_empty(), path)
		assert_false(source.contains(OLD), "%s still says the old line" % path)
		assert_false(source.contains("this soon"), "%s still implies an order" % path)


func test_the_alert_reads_next_to_it() -> void:
	var story: StoryText = StoryText.shared()
	assert_string_contains(story.text("zone.primm_alert.body"), "double its guard")
	assert_string_contains(story.text("zone.primm_alert.line"), "Caught Unprepared")
