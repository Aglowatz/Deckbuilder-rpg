extends GutTest
## Dec 17, Part C: Grandmaster Flex keeps his robes when he is first freed. The robed portrait (NPC-FLEX) for every line until
## the throne room, where he tears them off ("Stand back a little, son."); NPC-FLEX_REVEAL only from then on: on the map, at
## the castle, in the postgame. Checked against the story flags and the run in hand, for saves from either side of the reveal.


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.GOURMAND)
	DungeonCatalog.reset()
	MainDungeons.reset()


func after_each() -> void:
	Session.main_dungeon_active = false
	Session.mini_active = false
	Session.draft_dungeon_active = false
	Session.run = null
	Session.dungeon_map = null
	Session.new_game()


func _enter_house(replay: bool) -> void:
	if replay:
		Session.complete_zone("beefcake")
	Session.dungeon_key = "beefcake"
	Session.dungeon_map = MainDungeons.build_map("beefcake")
	Session.run = DungeonRun.enter(Session.profile, Session.deck, [] as Array[ModifierSource])
	Session.main_dungeon_active = true


func _free_flex() -> void:
	Session.run.dungeon_sources.append(MainDungeonDef.boon_source(HouseOfGainsDungeon.BOON_NAME, [] as Array[Modifier]))


func test_the_rule() -> void:
	assert_eq(Portraits.default_expression_for("NPC-FLEX", false), "", "zone not freed, outside a run: robes")
	assert_eq(Portraits.default_expression_for("NPC-FLEX", true), "reveal", "zone freed, outside a run: revealed")
	assert_eq(Portraits.default_expression_for("NPC-FLEX", true, true, false), "", "zone freed, inside the House again, before its throne room: robes")
	assert_eq(Portraits.default_expression_for("NPC-FLEX", false, true, true), "reveal", "inside the run, the throne room behind him: revealed")
	assert_eq(Portraits.default_expression_for("NPC-ELDER", true, true, true), "", "nobody else changes")


func test_first_time_through_he_is_robed_from_the_cell_to_the_throne_room() -> void:
	_enter_house(false)
	assert_eq(Portraits.default_expression("NPC-FLEX"), "", "in his cell")
	_free_flex()
	assert_true(HouseOfGainsDungeon.rescued(Session.run))
	assert_eq(Portraits.default_expression("NPC-FLEX"), "", "freed, walking with the player: still in his robes")
	var boss: DungeonMap.MapNode = Session.dungeon_map.boss()
	Session.dungeon_map.cleared.append(boss.id)
	assert_eq(Portraits.default_expression("NPC-FLEX"), "reveal", "the throne room is behind them: revealed")


func test_in_a_replay_or_a_draft_of_the_house_he_is_robed_again_until_that_runs_throne_room() -> void:
	# the owner's case: the zone is long freed (a replay, or the House played as a dungeon draft) and he is freed again
	_enter_house(true)
	assert_true(Session.is_zone_completed("beefcake"))
	_free_flex()
	assert_eq(Portraits.default_expression("NPC-FLEX"), "", "robes when he is freed, though the zone flag is set")
	Session.main_dungeon_active = false
	Session.draft_dungeon_active = true
	assert_eq(Portraits.default_expression("NPC-FLEX"), "", "the same in a dungeon draft")
	Session.dungeon_map.cleared.append(Session.dungeon_map.boss().id)
	assert_eq(Portraits.default_expression("NPC-FLEX"), "reveal")


func test_outside_the_house_the_zone_flag_decides_for_old_saves_of_either_side() -> void:
	assert_eq(Portraits.default_expression("NPC-FLEX"), "", "a save from before the House of Gains fell")
	Session.complete_zone("beefcake")
	assert_eq(Portraits.default_expression("NPC-FLEX"), "reveal", "a save from after it: the map, the castle, the postgame")
	# inside another dungeon (the castle, where he fights at the player's side) the flag still decides
	Session.dungeon_key = PrimmsCastleDungeon.ZONE_ID
	Session.dungeon_map = MainDungeons.build_map(PrimmsCastleDungeon.ZONE_ID)
	Session.run = DungeonRun.enter(Session.profile, Session.deck, [] as Array[ModifierSource])
	Session.main_dungeon_active = true
	assert_eq(Portraits.default_expression("NPC-FLEX"), "reveal", "the castle ally")


func test_old_saves_load_on_the_right_side() -> void:
	for file: String in ["nov30_beefcake_postgame.json", "nov30_gourmand_one_zone.json", "nov09_necrocrat_two_zones.json"]:
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/old_saves/" + file))
		Session.new_game()
		assert_true(Session.from_dict(parsed as Dictionary), "%s loads" % file)
		var freed: bool = Session.is_zone_completed("beefcake")
		assert_eq(Portraits.default_expression("NPC-FLEX"), "reveal" if freed else "", "%s (Gainlands freed: %s)" % [file, freed])


func test_the_reveal_line_is_in_the_throne_room_scene_and_the_dialogue_box_asks_the_rule() -> void:
	var story: ZoneStoryText = ZoneStoryText.for_zone("beefcake")
	var said: bool = false
	for line: String in story.get_lines("cutscene.flex.2") + story.get_lines("cutscene.flex.1") + story.get_lines("cutscene.flex.3"):
		said = said or line.contains("Stand back a little")
	assert_true(said, "the moment he tears off the robes is the throne room's cutscene")
	assert_true(FileAccess.get_file_as_string("res://ui/town/dialogue_box.gd").contains("Portraits.default_expression("), "the one place that picks his portrait")
	assert_not_null(Portraits.texture_for("NPC-FLEX", ""), "the robed portrait")
	assert_not_null(Portraits.texture_for("NPC-FLEX", "reveal"), "the revealed one")
