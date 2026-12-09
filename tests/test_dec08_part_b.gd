extends GutTest
## Dec 8 (Part B): text and dialogue fixes - the Garbage text without the Raccoon, Maren's first meeting without water, Bertram's cut line
## and unlock notice, a respawn notice that names the place the hero wakes in, Brother Bramble's outdoor greeting.


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func after_each() -> void:
	Session.main_dungeon_active = false
	Session.mini_active = false
	Session.town_side_active = false
	Session.zone_run = null
	Session.run = null
	Session.dungeon_key = ""


func _file(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func test_the_eat_garbage_texts_do_not_mention_the_raccoon() -> void:
	assert_false(str(KeywordInfo.GLOSSARY["Eat Garbage"]).contains("Raccoon"), "the Glossary, tooltips and the Collection Book read this entry")
	assert_string_contains(str(KeywordInfo.GLOSSARY["Eat Garbage"]), "pay 1 energy and use a Garbage")
	for step: Dictionary in TutorialLayer.STEPS:
		assert_false(str(step.get("text", "")).contains("Raccoon"), "hint %s" % str(step.get("id", "")))
	for kind: Variant in ResourceKind.DESCRIPTIONS.keys():
		assert_false(str(ResourceKind.DESCRIPTIONS[kind]).contains("Raccoon"))
	for path: String in ["res://data/loading/loading_tips.txt", "res://data/story/intro_story.tres", "res://data/story/refusemancer_story.tres"]:
		for line: String in _file(path).split("\n"):
			assert_false(line.contains("Raccoon makes") or (line.contains("accoon") and line.contains("for free")), path)
	var raccoon: CardData = Session.content.card("R-27")
	assert_string_contains(raccoon.rules_text, "eat garbage for free", "the Raccoon's own card still says what it does")


func test_maren_does_not_call_the_hero_half_drowned() -> void:
	var story: String = _file("res://data/story/intro_story.tres")
	assert_false(story.contains("half-drowned"))
	assert_string_contains(story, "take in a stray who can barely stand")
	assert_false(_file("res://data/dungeons/dungeon_content.json").contains("dripping on anybody"))


func test_bertram_no_longer_announces_the_five_slots() -> void:
	assert_false(_file("res://data/story/intro_story.tres").contains("all five equipment slots are yours"))
	assert_false(_file("res://app/game_session.gd").contains("unlocks.append(\"All five equipment slots\")"))


func test_the_first_cave_still_wakes_in_the_forest_clearing() -> void:
	Session.flags.erase("trial_cleared")
	assert_eq(Session.loss_wake_place(), "the forest clearing")
	assert_eq(Session.loss_wake_notice(), Session.CAVE_LOSS_NOTICE)


func test_a_lost_crosspath_dungeon_wakes_in_the_town_square() -> void:
	Session.set_flag(&"trial_cleared")
	assert_eq(Session.loss_wake_place(), "Crosspath's town square", "the cave replayed from the town")
	Session.mini_active = true
	Session.town_side_active = true
	Session.dungeon_key = DungeonCatalog.side_for_zone("town").id
	assert_eq(Session.loss_wake_notice(), "You come round in Crosspath's town square at full HP. The dungeon starts over; the cards and gold you won are kept.")
	assert_true(Session.wakes_in_town_square())
	assert_false(Session.loss_wake_notice().contains("forest"))


func test_a_lost_zone_dungeon_names_the_zone_hub_in_every_zone() -> void:
	Session.set_flag(&"trial_cleared")
	var ids: Array[String] = ["beefcake", "necrocrat", "gourmand", "refusemancer", CapitalZone.ID]
	for zone_id: String in ids:
		Session.zone_run = ZoneRun.enter(zone_id, Session.profile, Session.deck)
		for main: bool in [true, false]:
			Session.main_dungeon_active = main
			Session.mini_active = not main
			Session.town_side_active = false
			var place: String = Session.loss_wake_place()
			assert_true(place.begins_with("the hub of "), "%s: %s" % [zone_id, place])
			assert_false(place.contains("The "), "no capital in the middle of the sentence: %s" % place)
			assert_string_contains(Session.loss_wake_notice(), place)
			assert_false(Session.loss_wake_notice().contains("forest clearing"), zone_id)


func test_the_lab_wakes_in_the_forest_and_a_draft_dungeon_has_no_notice() -> void:
	Session.set_flag(&"trial_cleared")
	Session.mini_active = true
	Session.town_side_active = true
	Session.dungeon_key = PathologyLab.DUNGEON_ID
	assert_eq(Session.loss_wake_place(), "the forest clearing")
	Session.dungeon_key = ""
	Session.mini_active = false
	Session.town_side_active = false
	Session.draft_dungeon_active = true
	assert_eq(Session.loss_wake_notice(), "")
	Session.draft_dungeon_active = false


func test_the_loss_toast_is_the_place_aware_notice() -> void:
	var source: String = _file("res://app/game_session.gd")
	assert_false(source.contains("abandon_run(CAVE_LOSS_NOTICE)"))
	assert_string_contains(source, "var loss_notice: String = loss_wake_notice()")
	assert_string_contains(_file("res://ui/battle/battle_screen.gd"), "Session.loss_wake_place()")


func test_brother_bramble_greets_outdoors() -> void:
	var story: String = _file("res://data/story/refusemancer_story.tres")
	assert_false(story.contains("closing the door behind you"))
	assert_string_contains(story, "Welcome to the Compost Grange. I'm Brother Bramble, Warden of the Stream, and would you mind standing a little nearer the greenhouse")
	assert_string_contains(story, "The vines have started trying people's ankles.")
