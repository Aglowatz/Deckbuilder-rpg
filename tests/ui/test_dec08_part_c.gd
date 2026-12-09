extends GutTest
## Dec 8 (Part C): the quest arrow and the other world-space guide markers hide while a conversation or a cutscene is open; a clickable
## tip shows in the centre of the screen first and then glides to its usual spot.

var _host: Control
var _busy: bool = false
var _talking: bool = false


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Settings.tutorial_tips = true
	Settings.tips_centre_first = true
	Settings.reduce_motion = false
	_busy = false
	_talking = false
	TipPanel.busy_override = func() -> bool: return _busy
	_host = Control.new()
	_host.size = Vector2(1920, 1080)
	add_child_autofree(_host)


func after_each() -> void:
	TipPanel.busy_override = Callable()
	Settings.tips_centre_first = true


# ---- C1 ---------------------------------------------------------------------------------------------------------------------------


func _layer() -> QuestMarkerLayer:
	var world: Node3D = Node3D.new()
	add_child_autofree(world)
	var camera: Camera3D = Camera3D.new()
	world.add_child(camera)
	var layer: QuestMarkerLayer = QuestMarkerLayer.install(world, "town", camera, func(_spot: String) -> Dictionary: return {}, _host)
	layer.hush = func() -> bool: return _talking
	return layer


func test_the_markers_and_arrows_hide_during_a_conversation_and_come_back() -> void:
	var layer: QuestMarkerLayer = _layer()
	layer.apply_hush()
	assert_true(layer.visible)
	assert_true(layer.pointer.visible and layer.side_pointer.visible and layer.where_pointer.visible)
	_talking = true
	layer.apply_hush()
	assert_true(layer.hushed)
	assert_false(layer.visible, "the chevrons, the rings and the marks over heads are children of the layer")
	assert_false(layer.pointer.visible, "the quest arrow")
	assert_false(layer.side_pointer.visible, "the side quest's arrow")
	assert_false(layer.where_pointer.visible, "the Where to? arrow")
	_talking = false
	layer.apply_hush()
	assert_false(layer.hushed)
	assert_true(layer.visible and layer.pointer.visible and layer.side_pointer.visible and layer.where_pointer.visible, "all back after it")


func test_the_layer_asks_every_frame() -> void:
	var layer: QuestMarkerLayer = _layer()
	_talking = true
	await wait_process_frames(4)
	assert_false(layer.visible)
	_talking = false
	await wait_process_frames(4)
	assert_true(layer.visible)


func test_a_layer_without_a_hush_rule_always_shows() -> void:
	var layer: QuestMarkerLayer = _layer()
	layer.hush = Callable()
	layer.apply_hush()
	assert_true(layer.visible)


func test_every_walkable_scene_gives_the_rule_for_all_kinds_of_talk() -> void:
	# NPC talk, hand-ins and shop greetings run in the scene's dialogue box; story scenes, notices and announcements lock the scene
	var rule: String = "hush = func() -> bool: return _locked or (dialogue != null and dialogue.active)"
	assert_string_contains(FileAccess.get_file_as_string("res://world/town_scene.gd"), "quest_markers." + rule)
	assert_string_contains(FileAccess.get_file_as_string("res://world/zone/zone_scene.gd"), "quest_markers." + rule, "the four zones and the Capital")
	var forest: String = FileAccess.get_file_as_string("res://world/starting_area_scene.gd")
	assert_string_contains(forest, "_beacon." + rule)
	assert_string_contains(forest, "_postgame_markers." + rule)


# ---- C2 ---------------------------------------------------------------------------------------------------------------------------


func _tip(flag: StringName = &"tip_test_dec08") -> TipPanel:
	Session.flags.erase(str(flag))
	return TipPanel.show_once(_host, flag, "A test tip", "Click [b]Got it[/b] when you have read this.")


func test_a_tip_shows_in_the_centre_first() -> void:
	var tip: TipPanel = _tip()
	await wait_process_frames(4)
	assert_eq(tip.phase(), TipPanel.Phase.CENTRE)
	assert_true(tip.visible)
	var middle: Vector2 = tip.position + tip.size * 0.5
	assert_almost_eq(middle.x, 960.0, 2.0)
	assert_almost_eq(middle.y, 540.0, 2.0)
	assert_gt(tip.scale.x, 1.0, "a little larger while it is in the centre")


func test_it_glides_to_its_usual_spot_after_a_few_seconds_and_stays_clickable() -> void:
	var tip: TipPanel = _tip()
	await wait_process_frames(4)
	assert_between(TipPanel.CENTRE_SECONDS, 2.0, 3.0)
	tip._centre_tick(TipPanel.CENTRE_SECONDS)
	assert_eq(tip.phase(), TipPanel.Phase.MOVING)
	await wait_seconds(TipPanel.GLIDE_SECONDS + 0.3)
	assert_eq(tip.phase(), TipPanel.Phase.HOME)
	assert_eq(tip.position, tip.home(), "at its usual spot at the bottom")
	assert_gt(tip.position.y, 700.0)
	assert_eq(tip.scale, Vector2.ONE)
	assert_eq(tip.mouse_filter, Control.MOUSE_FILTER_STOP, "still takes clicks")
	tip.collapse()
	assert_true(tip.is_collapsed(), "and folds to its pill as before")


func test_a_click_or_a_key_sends_it_down_early_without_folding_it() -> void:
	var tip: TipPanel = _tip()
	await wait_process_frames(4)
	tip._age = 1.0
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.global_position = Vector2(40, 40)
	tip._input(click)
	assert_eq(tip.phase(), TipPanel.Phase.MOVING)
	assert_false(tip.is_collapsed())
	var other: TipPanel = _tip(&"tip_test_dec08_b")
	await wait_process_frames(4)
	other._age = 1.0
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	other._input(key)
	assert_eq(other.phase(), TipPanel.Phase.MOVING, "moving the hero counts")


func test_got_it_works_in_the_centre() -> void:
	var tip: TipPanel = _tip()
	await wait_process_frames(4)
	tip.dismiss()
	await wait_seconds(0.4)
	assert_false(is_instance_valid(tip))


func test_it_waits_unseen_through_a_battle_or_a_conversation() -> void:
	_busy = true
	var tip: TipPanel = _tip()
	await wait_process_frames(4)
	assert_eq(tip.phase(), TipPanel.Phase.WAITING)
	assert_false(tip.visible, "nothing in the centre over a battle or a conversation")
	_busy = false
	await wait_process_frames(4)
	assert_eq(tip.phase(), TipPanel.Phase.CENTRE, "queued until it ends")
	assert_true(tip.visible)


func test_a_battle_and_an_open_dialogue_count_as_busy() -> void:
	var source: String = FileAccess.get_file_as_string("res://ui/widgets/tip_panel.gd")
	assert_string_contains(source, "if scene is BattleScreen:")
	assert_string_contains(source, "return box != null and box.active")


func test_the_setting_turns_it_off() -> void:
	Settings.tips_centre_first = false
	var tip: TipPanel = _tip()
	await wait_process_frames(4)
	assert_eq(tip.phase(), TipPanel.Phase.HOME)
	assert_eq(tip.position, tip.home())
	assert_eq(tip.scale, Vector2.ONE)
	assert_string_contains(FileAccess.get_file_as_string("res://ui/screens/settings_panel.gd"), "Show a new tip in the centre of the screen first")


func test_the_setting_is_saved_and_reset() -> void:
	var path: String = "user://test_saves/dec08_settings.cfg"
	DirAccess.make_dir_recursive_absolute("user://test_saves")
	Settings.tips_centre_first = false
	Settings.save_settings(path)
	Settings.tips_centre_first = true
	var config: ConfigFile = ConfigFile.new()
	assert_eq(config.load(path), OK)
	assert_eq(config.get_value("battle", "tips_centre_first", true), false)


func test_reduced_motion_skips_the_glide() -> void:
	Settings.reduce_motion = true
	var tip: TipPanel = _tip()
	await wait_process_frames(4)
	tip.settle()
	assert_eq(tip.phase(), TipPanel.Phase.HOME)
	assert_eq(tip.position, tip.home())
	Settings.reduce_motion = false
