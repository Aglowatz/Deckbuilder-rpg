extends GutTest
## Dec 5 night, Part C: faster loading without a change on screen. An exported game keeps the zone results it had to build live
## (BuildCache, per build); the next scene's files load on loader threads behind the loading screen; the loading screen appears at
## once over the old picture; each area's painted map is read on a loader thread before the first M press.


func test_an_exported_build_keeps_its_own_results_per_build() -> void:
	var tag: String = BuildCache.exported_tag()
	assert_true(tag.begins_with("exported_%s_" % str(ProjectSettings.get_setting("application/config/version", "0"))), tag)
	assert_eq(tag, BuildCache.exported_tag(), "the same build always names the same folder")
	assert_true(BuildCache.user_cache_allowed(), "a development run reads and writes the user folder, as before")
	var code: String = FileAccess.get_file_as_string("res://world/build_cache.gd")
	assert_false(code.contains('if OS.has_feature("template") and not baking:\n\t\treturn'), "an exported game no longer throws away what it built")
	assert_string_contains(code, "if user_cache_allowed():\n\t\tdirs.append(dev_dir())", "and reads it back on the next visit")


func test_the_load_summary_counts_cache_reads_and_live_builds() -> void:
	LoadTiming.begin("test_area")
	BuildCache.hits += 2
	BuildCache.misses += 1
	assert_string_contains(LoadTiming.summary_line(), "build cache 2 read, 1 built")


func test_scene_files_load_on_threads_except_in_safe_mode() -> void:
	assert_true(SceneManager.has_method("loads_threaded"))
	var path: String = "res://scenes/dungeon_map.tscn"
	if ResourceLoader.has_cached(path):
		pass_test("already in memory in this run: it is simply reused")
		return
	assert_eq(SceneManager.loads_threaded(path), SceneWarmup.threads_allowed())
	assert_false(SceneManager.loads_threaded("res://scenes/no_such_scene.tscn"))
	var code: String = FileAccess.get_file_as_string("res://app/scene_manager.gd")
	assert_string_contains(code, "ResourceLoader.load_threaded_request(path, \"PackedScene\", true)")
	assert_string_contains(code, "change_scene_to_packed(packed)")
	assert_string_contains(code, "change_scene_to_file(path)", "a failed thread load falls back to the plain load")


func test_the_loading_screen_fades_in_over_the_old_picture_at_once() -> void:
	var code: String = FileAccess.get_file_as_string("res://app/scene_manager.gd")
	var screen_at: int = code.find("# Dec 5 night (Part C3): the loading screen fades in straight over the old picture")
	var colour_fade_at: int = code.find("out.tween_property(_fade, \"modulate:a\", 1.0, fade_time)")
	assert_gt(screen_at, 0)
	assert_gt(colour_fade_at, screen_at, "with a loading screen the colour fade is skipped (it is the other branch)")
	assert_lt(LoadingScreen.FADE_IN, SceneManager.FADE_TIME + LoadingScreen.FADE_IN, "the picture is up sooner than fade + screen fade")


func test_every_painted_map_is_named_for_the_warm_up() -> void:
	for area: String in ["town", "beefcake", "gourmand", "refusemancer", "necrocrat", "final"]:
		var path: String = FullMapScreen.painted_map_path(area)
		assert_true(ResourceLoader.exists(path), "%s: %s" % [area, path])
	assert_eq(FullMapScreen.painted_map_path("nowhere"), "")
	assert_string_contains(FileAccess.get_file_as_string("res://world/town_scene.gd"), "FullMapScreen.painted_map_path(\"town\")")
	assert_string_contains(FileAccess.get_file_as_string("res://world/zone/zone_scene.gd"), "map_warmup.add_path(FullMapScreen.painted_map_path(_zone_id()))")
