extends GutTest
## Dec 9 night (Part A9): the game exits cleanly from everywhere. Quitting from inside an area ended the process abnormally because
## stray nodes (built, then dropped without being freed) still held renderer objects when the engine shut down: Crosspath's stone lever
## (replaced by the painted one), the vendors' locked-tile icons (replaced by the padlock) and the ambience emitters of three particle
## kinds the emitter builder does not draw (the Verdant Dump, the Capital). The whole-game check is `bash tools/run_quit_check.sh`.


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func _orphans() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


func test_an_unknown_particle_kind_leaves_no_emitter_behind() -> void:
	var ambience: StyleAmbience = StyleAmbience.new()
	add_child_autofree(ambience)
	var before: int = _orphans()
	for kind: String in ["flies", "spores", "rift", "no_such_kind"]:
		assert_null(ambience._make_emitter(kind, Color.WHITE, 4), "%s is not drawn" % kind)
	assert_eq(_orphans(), before, "and nothing is left behind")
	var motes: GPUParticles3D = ambience._make_emitter("motes", Color.WHITE, 4)
	assert_not_null(motes, "a kind it draws still gets its emitter")
	motes.free()


func test_the_zone_presets_leave_no_stray_emitters() -> void:
	for zone_id: String in ["refusemancer", CapitalZone.ID, "gourmand"]:
		var ambience: StyleAmbience = StyleAmbience.new()
		add_child(ambience)
		# by id, not by count: in a full shard, strays of earlier scripts may be freed while this waits
		var before: Array = Node.get_orphan_node_ids()
		ambience.configure(StylePresets.get_preset(StylePresets.for_zone(zone_id)), 2)
		ambience.configure(StylePresets.get_preset(StylePresets.for_zone(zone_id)), 0)
		await wait_frames(2)
		assert_eq(", ".join(_new_orphans(before)), "", "%s: configuring the ambience twice leaves no stray node" % zone_id)
		ambience.free()


func _new_orphans(before: Array) -> PackedStringArray:
	var found: PackedStringArray = []
	for id: int in Node.get_orphan_node_ids():
		if not before.has(id):
			var node: Node = instance_from_id(id) as Node
			found.append("%s '%s'" % [node.get_class(), node.name] if node != null else str(id))
	return found


func test_a_vendors_locked_tiles_build_one_icon_each() -> void:
	var before: Array = Node.get_orphan_node_ids()
	var items: ItemVendorScreen = ItemVendorScreen.new()
	add_child(items)
	await wait_frames(2)
	items.free()
	var gear: EquipmentVendorScreen = EquipmentVendorScreen.new()
	add_child(gear)
	await wait_frames(2)
	gear.free()
	await wait_frames(2)
	assert_eq(_new_orphans(before), PackedStringArray(), "the item and equipment stalls (with their locked shelves) leave no stray icon")
	for path: String in ["res://ui/town/item_vendor_screen.gd", "res://ui/town/equipment_vendor_screen.gd"]:
		var source: String = FileAccess.get_file_as_string(path)
		assert_false(source.contains("		icon = IconArt.rect(\"ICON-PADLOCK\""), "%s: the padlock no longer replaces an icon already built" % path)


func test_crosspath_builds_one_lever_model() -> void:
	var source: String = FileAccess.get_file_as_string("res://world/town_builder.gd")
	assert_false(source.contains("var lever_model: Node3D = HubRelics.lever() if hub_land"), "the stone lever is not built before the painted one any more")
	assert_string_contains(source, "lever_model = HubRelics.lever() if hub_land else ModelKit.prop(\"ladder\")")


func test_the_cleanup_frees_everything_but_the_autoloads() -> void:
	var keep: Dictionary = ExitCleanup.autoload_names()
	for autoload: String in ["GameLog", "Settings", "Session", "SceneManager", "Audio"]:
		assert_true(keep.has(autoload), "%s stays to the end" % autoload)
	# on a little tree of its own shape: every window-level node not kept is queued to go (never run on the real root in a test)
	var stray: Node = Node.new()
	stray.name = "Dec09nLeftover"
	get_tree().root.add_child(stray)
	var everything: Dictionary = {}
	for child: Node in get_tree().root.get_children():
		everything[str(child.name)] = true
	everything.erase("Dec09nLeftover")
	assert_eq(ExitCleanup.free_scenes(get_tree(), everything), 1, "only the node that is not kept")
	await wait_frames(2)
	assert_false(is_instance_valid(stray), "and it is freed")
	assert_eq(ExitCleanup.SETTLE_FRAMES, 2)


func test_quit_game_and_the_close_button_take_the_clean_way_out() -> void:
	var source: String = FileAccess.get_file_as_string("res://app/scene_manager.gd").replace(char(13), "")
	assert_string_contains(source, "ExitCleanup.run(get_tree())")
	assert_string_contains(source, "set_auto_accept_quit(false)")
	assert_string_contains(source, "if what == NOTIFICATION_WM_CLOSE_REQUEST:\n\t\tquit_game()")
	assert_false(source.contains("GameLog.clean_exit()\n\tget_tree().quit()"), "no bare quit with the area still loaded")
	assert_true(FileAccess.file_exists("res://tools/run_quit_check.sh"), "the whole-game check exists")
