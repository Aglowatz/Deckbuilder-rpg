extends GutTest
## Dec 4, Parts D2 and D3: back in the starting forest after the opening, every menu and option works as in any other area (the HUD's
## Menu button and the hotkeys); and every Rip station of the game is one size (the forest's was 0.62 of the others').

var _scene: StartingAreaScene
var _cover_before: bool = true


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	# the screens' backdrop reads the last drawn frame; a headless test run has no renderer to read from
	_cover_before = WorldCover.enabled
	WorldCover.enabled = false


func after_each() -> void:
	if _scene != null and is_instance_valid(_scene):
		_scene.queue_free()
	_scene = null
	await wait_process_frames(2)
	Session.new_game()
	WorldCover.enabled = _cover_before


func _open_forest(args: Dictionary) -> StartingAreaScene:
	_scene = (load("res://scenes/starting_area.tscn") as PackedScene).instantiate() as StartingAreaScene
	_scene.screenshot_prepare(args)
	add_child(_scene)
	await wait_process_frames(6)
	return _scene


func _press(action: StringName) -> InputEventAction:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


func _overlay_of(scene: StartingAreaScene, type_name: String) -> Node:
	for node: Node in scene._overlay_layer.get_children():
		var script: Script = node.get_script() as Script
		if script != null and str(script.get_global_name()) == type_name and not node.is_queued_for_deletion():
			return node
	return null


func test_the_opening_keeps_its_bare_hud() -> void:
	var scene: StartingAreaScene = await _open_forest({"fresh": "true"})
	assert_false(StartingAreaScene.opening_done())
	assert_null(scene.hud, "no Menu button before there is anything to open")
	assert_null(scene.find_child("MenuButton", true, false))


func test_after_the_opening_the_forest_has_the_full_menu() -> void:
	var scene: StartingAreaScene = await _open_forest({"postgame": "1", "plain_popups": "1"})
	assert_true(StartingAreaScene.opening_done())
	assert_not_null(scene.hud, "the same HUD as the town and the zones")
	var menu: Control = scene.find_child("MenuButton", true, false) as Control
	assert_not_null(menu, "the Menu button")
	assert_true(menu.is_visible_in_tree())
	for item: String in ["Menu_Character", "Menu_Deck", "Menu_Quests", "Menu_Wardrobe", "Menu_Packs", "Menu_Glossary", "Menu_Feats", "Menu_Settings"]:
		assert_not_null(scene.find_child(item, true, false), "the menu has %s" % item)
	# the bare HUD's own pieces are not doubled
	var hint_lines: int = 0
	for node: Node in scene.find_children("HintLine", "Label", true, false):
		if (node as Label).is_visible_in_tree():
			hint_lines += 1
	assert_eq(hint_lines, 1, "one line of key hints")
	assert_eq(scene.find_children("*", "QuestTracker", true, false).size(), 1, "one quest tracker")


func test_every_menu_entry_and_hotkey_opens_its_screen_in_the_forest() -> void:
	var scene: StartingAreaScene = await _open_forest({"postgame": "1"})
	Session.pending_popups.clear()
	await wait_process_frames(2)
	var cases: Array[Array] = [
		[&"open_character", "CharacterScreen"], [&"open_packs", "PacksScreen"], [&"open_wardrobe", "WardrobeScreen"],
		[&"open_deck", "DeckbuilderScreen"], [&"open_quests", "QuestLogScreen"],
	]
	for entry: Array in cases:
		scene._locked = false
		scene._popup_open = false
		scene._unhandled_input(_press(entry[0] as StringName))
		await wait_process_frames(2)
		var screen: Node = _overlay_of(scene, str(entry[1]))
		assert_not_null(screen, "%s opens the %s" % [entry[0], entry[1]])
		assert_true(scene._locked, "the hero stands still while it is open")
		if screen != null:
			screen.emit_signal(&"closed")
			await wait_process_frames(2)
			assert_false(scene._locked, "and walks again when it closes (%s)" % entry[1])
	# the Menu's own entries reach the same screens (the equipment is on the Character screen)
	for entry: Array in [["character_pressed", "CharacterScreen"], ["wardrobe_pressed", "WardrobeScreen"], ["packs_pressed", "PacksScreen"], ["deck_pressed", "DeckbuilderScreen"], ["quests_pressed", "QuestLogScreen"]]:
		scene._locked = false
		scene.hud.emit_signal(StringName(str(entry[0])))
		await wait_process_frames(2)
		var screen: Node = _overlay_of(scene, str(entry[1]))
		assert_not_null(screen, "Menu: %s opens the %s" % [entry[0], entry[1]])
		if screen != null:
			screen.emit_signal(&"closed")
			await wait_process_frames(2)
	assert_true(SceneManager.pause_allowed, "and Escape opens the pause menu, as before")


func test_the_forest_is_the_only_walkable_area_with_a_hud_of_its_own() -> void:
	# the town has its own TownHud, and the four zones and the Capital share ZoneScene's: only the forest had a cut-down one
	assert_true(FileAccess.get_file_as_string("res://world/zone/zone_scene.gd").contains("hud = TownHud.new()"))
	assert_true(FileAccess.get_file_as_string("res://world/town_scene.gd").contains("TownHud.new()"))
	assert_true(FileAccess.get_file_as_string("res://world/starting_area_scene.gd").contains("hud = TownHud.new()"))


func test_every_rip_station_is_built_at_the_one_size() -> void:
	var station: FastTravelStation = FastTravelStation.new()
	add_child_autofree(station)
	station.scale = Vector3.ONE * 0.62  # what the forest used to set
	station.build(["Test"] as Array[String], true)
	assert_eq(station.scale, Vector3.ONE * FastTravelStation.WORLD_SCALE, "build gives every station the one size")
	assert_eq(station.world_size(), Vector2(FastTravelStation.FRAME_WIDTH, FastTravelStation.FRAME_HEIGHT))
	for path: String in ["res://world/starting_area_scene.gd", "res://world/town_scene.gd", "res://world/zone/zone_scene.gd"]:
		var source: String = FileAccess.get_file_as_string(path)
		assert_true(source.contains("FastTravelStation.new()"), path)
		assert_false(source.contains("_station.scale"), "%s sets no size of its own" % path)


func test_the_forests_station_is_as_large_as_the_towns() -> void:
	var scene: StartingAreaScene = await _open_forest({"postgame": "1"})
	assert_not_null(scene._station)
	assert_eq(scene._station.world_size(), Vector2(2.5, 2.5), "full size (it was 1.55 m)")
	# Rip stands beside the frame, not inside it, and the hero can still reach the station's spot
	var station_at: Vector3 = scene._station.global_position
	var rip_at: Vector3 = scene._rip.global_position
	assert_true(absf(rip_at.x - station_at.x) > FastTravelStation.FRAME_WIDTH * 0.5 + 0.3, "Rip is outside the uprights")
	var spot: Vector3 = scene.area.anchors["station"] as Vector3
	assert_true(Vector2(spot.x - station_at.x, spot.z - station_at.z).length() < 1.7 + FastTravelStation.FOOTPRINT, "the spot is within reach from outside the station's footprint")
