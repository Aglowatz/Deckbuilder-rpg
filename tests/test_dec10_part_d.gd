extends GutTest
## Dec 10 (Part D1): the Dungeon Draft's dungeon list shows every slot. A dungeon not cleared yet is a dark tile with a padlock that
## says what opens it and cannot be chosen; Random draws only from the cleared ones.


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game()
	Session.draft = null
	Session.gold = 1000
	DraftRules.reload()
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))


func _menu() -> DraftHubScreen:
	var screen: DraftHubScreen = DraftHubScreen.new()
	add_child_autofree(screen)
	await wait_frames(2)
	screen._mode = DraftArena.MODE_DUNGEON
	screen._refresh()
	await wait_frames(2)
	return screen


func test_every_slot_is_listed_with_what_opens_it() -> void:
	var slots: Array[Dictionary] = Session.draft_dungeon_slots()
	var names: Array[String] = []
	for slot: Dictionary in slots:
		names.append(str(slot["name"]))
		assert_false(bool(slot["unlocked"]), "%s: nothing is cleared yet" % str(slot["name"]))
	for wanted: String in ["The House of Gains", "The Test Kitchen", "The Hall of Final Approvals", "The Rotheart", "Primm's Castle", "The Path-ology Lab"]:
		assert_true(names.has(wanted), "%s has a slot" % wanted)
	assert_gte(slots.size(), 7)
	var kitchen: Dictionary = slots[names.find("The Test Kitchen")]
	assert_eq(str(kitchen["how"]), "Clear the Test Kitchen once")
	assert_eq(str(slots[names.find("Primm's Castle")]["how"]), "Clear Primm's Castle once")
	assert_true(Session.draft_dungeon_keys().is_empty())
	assert_eq(Session.draft_random_dungeon(), "")


func test_the_list_follows_what_is_cleared() -> void:
	Session.flags[str(ZoneCompletion.flag_name("gourmand"))] = true
	assert_eq(Session.draft_dungeon_keys(), ["gourmand"] as Array[String])
	for attempt: int in range(20):
		assert_eq(Session.draft_random_dungeon(), "gourmand", "Random draws only from the cleared dungeons")
	var open: int = 0
	for slot: Dictionary in Session.draft_dungeon_slots():
		open += 1 if bool(slot["unlocked"]) else 0
	assert_eq(open, 1)


func test_the_menu_shows_locked_dungeons_dark_with_a_padlock_and_they_cannot_be_chosen() -> void:
	Session.flags[str(ZoneCompletion.flag_name("gourmand"))] = true
	var screen: DraftHubScreen = await _menu()
	var slots: Array[Dictionary] = Session.draft_dungeon_slots()
	var locked: Array[Node] = screen.find_children("LockedDungeon_*", "Button", true, false)
	assert_eq(locked.size(), slots.size() - 1, "every slot but the cleared one is shown locked")
	assert_not_null(screen.find_child("Dungeon_gourmand", true, false), "the cleared dungeon can be chosen")
	assert_not_null(screen.find_child("Dungeon_random", true, false))
	var tile: Button = screen.find_child("LockedDungeon_beefcake", true, false) as Button
	assert_not_null(tile)
	assert_not_null(tile.find_child("Lock", true, false), "a padlock")
	assert_eq((tile.find_child("DungeonName", true, false) as Label).text, "The House of Gains")
	assert_eq((tile.find_child("HowToUnlock", true, false) as Label).text, "Clear the House of Gains once")
	assert_gte((tile.find_child("HowToUnlock", true, false) as Label).get_theme_font_size(&"font_size"), 18)
	assert_string_contains(tile.tooltip_text, "Clear the House of Gains once")
	# pressing it chooses nothing and says why
	tile.pressed.emit()
	await wait_frames(2)
	assert_eq(screen.selected_challenge(), DraftHubScreen.RANDOM, "still on Random")
	var notice: Label = screen.find_child("Notice", true, false) as Label
	assert_not_null(notice)
	assert_string_contains(notice.text, "The House of Gains is locked. Clear the House of Gains once")
	assert_false(Session.start_draft(DraftArena.dungeon_id("beefcake"), [1] as Array[int]), "and the session refuses it too")


func test_with_nothing_cleared_every_slot_is_still_shown() -> void:
	var screen: DraftHubScreen = await _menu()
	assert_not_null(screen.find_child("NoDungeons", true, false))
	assert_null(screen.find_child("Dungeon_random", true, false), "no Random with nothing to draw from")
	assert_eq(screen.find_children("LockedDungeon_*", "Button", true, false).size(), Session.draft_dungeon_slots().size())
	assert_eq(screen.selected_challenge(), "")
