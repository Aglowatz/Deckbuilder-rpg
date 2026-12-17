extends GutTest
## Dec 17, Part B: no pick screen takes input under a live dialogue box. The owner's case (Vivienne Quota's after-fight scene
## in a House of Gains draft, over "A champion's prize: take one of three") is replayed on the real dungeon map scene by the
## bot of tools/pick_dialogue_check.gd; `PickGuard` is checked by itself.

var _bot: RefCounted


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	PickGuard.held_count = 0
	_bot = (load("res://tools/pick_dialogue_check.gd") as GDScript).new() as RefCounted


func after_each() -> void:
	PickGuard.old_fault = false
	_bot.call("_leave")
	Session.save_enabled = false
	Session.new_game()


func _box() -> DialogueBox:
	var box: DialogueBox = DialogueBox.new()
	add_child_autofree(box)
	return box


func _lines(count: int) -> Array[String]:
	var lines: Array[String] = []
	for index: int in range(count):
		lines.append("Line %d." % index)
	return lines


func test_the_guard_names_a_pick_open_under_a_live_dialogue() -> void:
	var box: DialogueBox = _box()
	var pick: Control = Control.new()
	pick.name = "SomePick"
	add_child_autofree(pick)
	PickGuard.register(pick)
	await wait_process_frames(2)
	assert_eq(PickGuard.violation(get_tree()), "", "no dialogue: fine")
	box.start("Vivienne Quota", _lines(2))
	await wait_process_frames(2)
	assert_true(PickGuard.violation(get_tree()).contains("SomePick"), PickGuard.violation(get_tree()))
	pick.visible = false
	assert_eq(PickGuard.violation(get_tree()), "", "a hidden pick is not open")
	pick.visible = true
	box.close_now()
	await wait_process_frames(2)
	assert_eq(PickGuard.violation(get_tree()), "", "the dialogue closed")


func test_a_held_pick_stays_hidden_until_the_dialogue_closes() -> void:
	var box: DialogueBox = _box()
	box.start("Vivienne Quota", _lines(2))
	await wait_process_frames(2)
	var pick: Control = Control.new()
	pick.name = "HeldPick"
	PickGuard.register(pick, true)
	add_child_autofree(pick)
	await wait_process_frames(3)
	assert_false(pick.visible, "held: it takes no clicks, keys or focus")
	assert_eq(PickGuard.held_count, 1)
	assert_eq(PickGuard.violation(get_tree()), "")
	box.press()  # finishes typing
	box.press()  # next line
	await wait_process_frames(2)
	assert_false(pick.visible, "one line left: still held")
	box.close_now()
	await wait_process_frames(3)
	assert_true(pick.visible, "shown once the last box closed")


func test_a_screens_own_dialogue_does_not_count() -> void:
	var pick: Control = Control.new()
	pick.name = "TalkingPick"
	add_child_autofree(pick)
	var box: DialogueBox = DialogueBox.new()
	pick.add_child(box)
	PickGuard.register(pick, true)
	box.start("Octavia Eightfold", _lines(1))
	await wait_process_frames(3)
	assert_true(pick.visible)
	assert_eq(PickGuard.violation(get_tree()), "")


func test_viviennes_scene_closes_before_the_champions_prize_opens() -> void:
	assert_true(_bot.call("_enter", DraftArena.dungeon_id("beefcake")), "a House of Gains draft")
	var quota: DungeonMap.MapNode = null
	for node: DungeonMap.MapNode in Session.dungeon_map.nodes:
		if node.talk_after == "quota_checkpoint_after":
			quota = node
	assert_not_null(quota, "Vivienne Quota's room has her after-fight scene")
	if quota == null:
		return
	assert_eq(quota.kind, DungeonMap.Kind.ELITE, "a champion: her prize is the pick of three")
	for input: String in ["mouse", "esc", "pad"]:
		assert_true(_bot.call("_enter", DraftArena.dungeon_id("beefcake")))
		var room: DungeonMap.MapNode = Session.dungeon_map.node(quota.id)
		var problem: String = await _bot.call("run_case", get_tree(), room, input, input == "esc")
		assert_eq(problem, "", "with %s" % input)
	assert_eq(int(_bot.get("scenes_read")), 3, "the scene played every time")
	assert_eq(PickGuard.held_count, 0, "the map waited by itself; the guard never had to hold the prize")


func test_the_bot_catches_the_fault_as_the_owner_met_it() -> void:
	# the map as it was: the prize opens in the same frame as her scene. The bot must say so, and the click on the cards must
	# never reach her box.
	PickGuard.old_fault = true
	assert_true(_bot.call("_enter", DraftArena.dungeon_id("beefcake")))
	var quota: DungeonMap.MapNode = null
	for node: DungeonMap.MapNode in Session.dungeon_map.nodes:
		if node.talk_after == "quota_checkpoint_after":
			quota = node
	assert_not_null(quota)
	if quota == null:
		return
	var problem: String = await _bot.call("run_case", get_tree(), quota, "mouse", false)
	PickGuard.old_fault = false
	assert_true(problem.contains("DraftPick is open while a dialogue box is up"), "the check fails on the old fault: '%s'" % problem)
	assert_true(problem.contains("NPC-QUOTA") or problem.contains("narration") or problem.contains("("), problem)
	assert_gt((_bot.get("failures") as Array).size(), 0)


func test_the_map_gives_up_the_focus_while_it_tells_something() -> void:
	# the controller's half: a focused room button took the pad's A before the box could
	var source: String = FileAccess.get_file_as_string("res://ui/dungeon/dungeon_map_screen.gd")
	assert_true(source.contains("if _modal != null or story_busy():\n\t\treturn null"), "the pad does not focus a room while a scene plays")
	assert_true(source.contains("_keep_focus_off_the_map_while_telling()"))


func test_the_map_says_when_it_is_telling_something() -> void:
	var source: String = FileAccess.get_file_as_string("res://ui/dungeon/dungeon_map_screen.gd")
	assert_true(source.contains("func story_busy()"))
	assert_true(source.contains("_after_story(_show_draft_pick)"), "the prize waits for the story")
	assert_true(source.contains("_after_story(_offer_silver_reserve)"), "and so does the Gallery's offer")
