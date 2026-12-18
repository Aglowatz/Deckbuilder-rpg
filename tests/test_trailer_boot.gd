extends GutTest
## Dec 17 night (the trailer generator, Part E1): the capture mode can't start in an exported build, a shot can't run outside a
## capture folder, and the hand-like mouse never teleports.


func test_asked_needs_both_flags_with_values() -> void:
	assert_true(TrailerBoot.asked(PackedStringArray(["--no-save", "--trailer-shot=hook", "--trailer-list=C:/x/shots.json"])))
	assert_false(TrailerBoot.asked(PackedStringArray(["--trailer-shot=hook"])), "the list is missing")
	assert_false(TrailerBoot.asked(PackedStringArray(["--trailer-list=C:/x/shots.json"])), "the shot is missing")
	assert_false(TrailerBoot.asked(PackedStringArray(["--trailer-shot=", "--trailer-list=x"])), "an empty shot id")
	assert_false(TrailerBoot.asked(PackedStringArray([])))


func test_an_exported_build_never_starts_the_director() -> void:
	var args: PackedStringArray = PackedStringArray(["--trailer-shot=hook", "--trailer-list=shots.json"])
	assert_true(TrailerBoot.allowed(args, false, true), "the editor's game with the director on disk")
	assert_false(TrailerBoot.allowed(args, true, true), "an exported build, even with the director's file somehow in the pack")
	assert_false(TrailerBoot.allowed(args, false, false), "no director script (it is not in an export)")
	assert_false(TrailerBoot.allowed(PackedStringArray([]), false, true), "not asked for")


func test_this_test_run_did_not_start_one() -> void:
	assert_false(TrailerBoot.asked(OS.get_cmdline_args() + OS.get_cmdline_user_args()))
	assert_null(get_tree().root.get_node_or_null("TrailerDirector"))


func test_the_director_lives_under_tools_and_every_export_preset_leaves_tools_out() -> void:
	assert_true(TrailerBoot.DIRECTOR.begins_with("res://tools/trailer/"), "the director is a tool, not part of the game")
	assert_true(FileAccess.file_exists(TrailerBoot.DIRECTOR))
	var presets: ConfigFile = ConfigFile.new()
	assert_eq(presets.load("res://export_presets.cfg"), OK)
	var checked: int = 0
	for section: String in presets.get_sections():
		if not presets.has_section_key(section, "exclude_filter"):
			continue
		checked += 1
		var excluded: PackedStringArray = str(presets.get_value(section, "exclude_filter", "")).replace(" ", "").split(",")
		assert_true(excluded.has("tools/*"), "%s (%s) leaves tools/ out of the pack" % [section, str(presets.get_value(section, "name", ""))])
		assert_true(excluded.has("trailer/*"), "%s (%s) leaves trailer/ out of the pack" % [section, str(presets.get_value(section, "name", ""))])
		var included: String = str(presets.get_value(section, "include_filter", ""))
		assert_false(included.contains("tools/") or included.contains("trailer/"), "%s does not put tools/ or trailer/ back in" % section)
	assert_gt(checked, 0, "at least one export preset was checked")


func test_the_game_names_the_director_only_through_the_boot() -> void:
	# nothing the export keeps may reference the director's class: it would fail to compile in the exported game
	for folder: String in ["res://app", "res://core", "res://ui", "res://world", "res://scenes"]:
		for path: String in _scripts(folder):
			if path == "res://app/trailer_boot.gd":
				continue
			var text: String = FileAccess.get_file_as_string(path)
			assert_false(text.contains("TrailerDirector") or text.contains("TrailerMouse") or text.contains("TrailerSchema"), "%s does not name a trailer tool class" % path)


func test_a_shot_only_runs_in_a_capture_folder() -> void:
	var script: GDScript = load(TrailerBoot.DIRECTOR) as GDScript
	assert_not_null(script)
	assert_true(bool(script.call("is_capture_dir", "C:/Dev/Deckbuilder-rpg/trailer/_capture/userdata/Deckbuilder-RPG")))
	assert_true(bool(script.call("is_capture_dir", "C:\\Dev\\Deckbuilder-rpg\\trailer\\_capture\\userdata\\Deckbuilder-RPG")))
	assert_false(bool(script.call("is_capture_dir", "C:/Users/someone/AppData/Roaming/Deckbuilder-RPG")), "the player's real folder")
	assert_false(bool(script.call("is_capture_dir", OS.get_user_data_dir())), "this machine's real folder")


func test_scene_lines() -> void:
	var script: GDScript = load(TrailerBoot.DIRECTOR) as GDScript
	assert_eq(str(script.call("scene_line", "town")), "dev travel town")
	assert_eq(str(script.call("scene_line", "zone:beefcake@quiz")), "dev travel zone beefcake quiz")
	assert_eq(str(script.call("scene_line", "dungeon:D-PC@-2")), "dev travel dungeon D-PC -2")
	assert_eq(str(script.call("scene_line", "encounter:zone:beefcake")), "dev encounter zone:beefcake")
	assert_eq(str(script.call("scene_line", "puzzle:3")), "dev puzzle 3")
	assert_eq(str(script.call("scene_line", "resume")), "")


func test_shot_defaults_are_filled_in() -> void:
	var script: GDScript = load(TrailerBoot.DIRECTOR) as GDScript
	var list: Dictionary = {"defaults": {"cursor": "smooth", "warmup": 3.0}, "shots": [{"id": "a", "duration": 4.0, "warmup": 1.0}, {"id": "b", "duration": 2.0}]}
	var a: Dictionary = script.call("resolve", list, "a") as Dictionary
	assert_eq(str(a["cursor"]), "smooth", "the list's default")
	assert_eq(float(a["warmup"]), 1.0, "the shot's own value wins")
	assert_eq(int(a["speed"]), 0, "combat speed 1x unless the shot says so")
	assert_true((script.call("resolve", list, "nope") as Dictionary).is_empty())


func test_the_smooth_mouse_eases_and_never_teleports() -> void:
	var from: Vector2 = Vector2(200, 900)
	var to: Vector2 = Vector2(1500, 300)
	var distance: float = from.distance_to(to)
	var seconds: float = TrailerMouse.glide_seconds(distance)
	assert_between(seconds, 0.26, 0.85)
	var steps: int = int(round(seconds * TrailerMouse.FPS))
	var last: Vector2 = from
	var longest: float = 0.0
	var first_step: float = 0.0
	for step: int in range(1, steps + 1):
		var at: Vector2 = TrailerMouse.glide_point(from, to, float(step) / float(steps), 40.0, 10.0)
		var moved: float = at.distance_to(last)
		if step == 1:
			first_step = moved
		longest = maxf(longest, moved)
		last = at
	assert_lt(longest, distance * 0.12, "no single frame covers a big part of the way (%.0f px of %.0f)" % [longest, distance])
	assert_lt(first_step, longest * 0.2, "a slow start")
	assert_almost_eq(last.distance_to(to), 10.0, 0.5, "it ends a little past the target (the overshoot), then settles")
	assert_eq(TrailerMouse.glide_point(from, from, 0.5, 40.0, 10.0), from, "no move, no wobble")
	assert_lt(TrailerMouse.glide_seconds(60.0), TrailerMouse.glide_seconds(1200.0), "a longer way takes longer")


func _scripts(folder: String) -> PackedStringArray:
	var found: PackedStringArray = []
	var dir: DirAccess = DirAccess.open(folder)
	if dir == null:
		return found
	for file: String in dir.get_files():
		if file.ends_with(".gd"):
			found.append(folder.path_join(file))
	for sub: String in dir.get_directories():
		found.append_array(_scripts(folder.path_join(sub)))
	return found
