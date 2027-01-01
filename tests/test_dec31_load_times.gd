extends GutTest
## Dec 31 (Part D, load times and first-open stutters):
##  - AreaPrefetch: every area has a recorded list of the asset files its load reads; they are asked for on loader threads when the
##    journey starts and let go after the reveal
##  - the UI warm-up can hold its screens (pictures first, at the start of a build; screens at its end), and the town warms the
##    map and the quest log too
##  - a build step hands the frame back only after a frame's worth of work
##  - the Deck Station: the grid's filling no longer rebuilds the deck's side, and in play the list's rows come one frame after
##    the opening frame
## The measured times are in docs/overnight_report.md (tools/run_dec31_load_probe.sh measures them again).

const AREAS: Array[String] = ["town", "start", "gainlands", "buffet", "dna", "dump", "capital"]


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func after_each() -> void:
	AreaPrefetch.release()


func test_every_area_has_a_list_of_plain_asset_files_that_exist() -> void:
	for area: String in AREAS:
		var paths: PackedStringArray = AreaPrefetch.paths_for(area)
		assert_true(paths.size() >= 50, "%s: %d files recorded" % [area, paths.size()])
		assert_true(paths.size() <= AreaPrefetch.MAX_FILES, "%s fits one request list" % area)
		var bad: PackedStringArray = []
		var missing: int = 0
		for path: String in paths:
			if not AreaPrefetch.allowed(path):
				bad.append(path)
			elif not ResourceLoader.exists(path):
				missing += 1
		assert_eq(bad.size(), 0, "%s: only pictures, models, sounds and shaders are read on threads: %s" % [area, ", ".join(bad.slice(0, 4))])
		# a file removed since the recording is skipped at run time; a list that is mostly gone needs recording again
		assert_true(missing <= paths.size() / 10, "%s: %d of %d recorded files are gone (run tools/prefetch_record.sh)" % [area, missing, paths.size()])
	for key: Variant in AreaPrefetch.lists().keys():
		assert_true(AREAS.has(str(key)), "'%s' is an area key" % str(key))
	assert_true(Areas.TABLE.has("capital") and Areas.TABLE.has("town"), "the keys are the Areas keys")


func test_scripts_and_scenes_are_never_prefetched() -> void:
	for path: String in ["res://world/town_scene.gd", "res://scenes/town.tscn", "res://data/cards/x.tres", "user://a.png", "res://x.res"]:
		assert_false(AreaPrefetch.allowed(path), path)
	for path: String in ["res://assets/art/a.png", "res://assets/art/b.WEBP", "res://assets/m.glb", "res://assets/s.ogg", "res://shaders/toon.gdshader"]:
		assert_true(AreaPrefetch.allowed(path), path)


func test_a_journey_asks_for_the_areas_files_and_lets_them_go_after() -> void:
	assert_eq(AreaPrefetch.start(""), 0, "a scene that is no area asks for nothing")
	assert_eq(AreaPrefetch.start("no_such_area"), 0)
	if not SceneWarmup.threads_allowed():
		pass_test("loader threads are off in this run")
		return
	var asked: int = AreaPrefetch.start("start")
	assert_eq(AreaPrefetch.last_area, "start")
	assert_true(asked > 0, "the forest's files are asked for (%d)" % asked)
	assert_true(asked <= AreaPrefetch.paths_for("start").size())
	assert_true(AreaPrefetch.busy())
	var waited: int = 0
	while AreaPrefetch.pending() > 0 and waited < 1200:
		AreaPrefetch.tick()
		await get_tree().process_frame
		waited += 1
	assert_eq(AreaPrefetch.pending(), 0, "every file arrived")
	assert_true(AreaPrefetch.held() > 0, "and is held for the build")
	var sample: String = AreaPrefetch.paths_for("start")[0]
	assert_true(ResourceLoader.has_cached(sample), "a build's load() of %s is a cache hit now" % sample)
	assert_eq(AreaPrefetch.start("start"), 0, "asking again while they are in memory asks for nothing")
	AreaPrefetch.release()
	assert_false(AreaPrefetch.busy(), "let go after the reveal")


func test_the_scene_manager_starts_the_prefetch_for_a_new_area_only() -> void:
	var source: String = FileAccess.get_file_as_string("res://app/scene_manager.gd")
	var request: int = source.find("ResourceLoader.load_threaded_request(path, \"PackedScene\", true)")
	var prefetch: int = source.find("AreaPrefetch.start(area)")
	assert_true(request > 0 and prefetch > request, "the scene's own files are asked for first, then the area's")
	assert_true(source.contains("if not resume and area != current_area and current_area.is_empty():\n\t\tAreaPrefetch.start(area)"),
		"not for a parked scene coming back, not inside one area, and only on the way in from the title")
	assert_true(source.contains("AreaPrefetch.release()"))


## Found by the map check (Part F): town, the Gainlands, then the Buffet hung for good - the next scene was built, and the area
## left behind let go of its art, while the prefetch's loader threads were still reading.
func test_the_next_scene_is_built_only_after_the_loader_threads_are_done() -> void:
	var source: String = FileAccess.get_file_as_string("res://app/scene_manager.gd")
	var wait: int = source.find("while AreaPrefetch.loading() > 0 and Time.get_ticks_msec() - prefetch_from < AreaPrefetch.WAIT_LIMIT_MS:")
	var build: int = source.find("error = get_tree().change_scene_to_packed(packed)")
	var release: int = source.find("AreaCaches.release()")
	assert_true(wait > 0, "the transition waits for the prefetch")
	assert_true(build > wait, "before it builds the scene")
	assert_true(release > wait, "and before the old area's art is let go")
	var prefetch: String = FileAccess.get_file_as_string("res://app/area_prefetch.gd")
	var collect: String = prefetch.substr(prefetch.find("static func _collect("), 900)
	assert_true(collect.contains("if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:\n\t\t\tif all:\n\t\t\t\t_late.append(path)"), "a file still loading is given up, never waited for")
	assert_eq(collect.count("load_threaded_get(path)"), 1, "the only get is of a file that has arrived")


func test_files_given_up_are_closed_when_they_arrive() -> void:
	if not SceneWarmup.threads_allowed():
		pass_test("loader threads are off in this run")
		return
	AreaPrefetch.release()
	var asked: int = AreaPrefetch.start("start")
	AreaPrefetch.release()  # at once: whatever is still loading is given up
	assert_eq(AreaPrefetch.pending(), 0)
	assert_eq(AreaPrefetch.held(), 0)
	var waited: int = 0
	while AreaPrefetch.loading() > 0 and waited < 1200:
		await get_tree().process_frame
		waited += 1
	assert_eq(AreaPrefetch.loading(), 0, "the %d asked-for files were all closed (%d frames)" % [asked, waited])
	assert_false(AreaPrefetch.busy())


class CountingScreen:
	extends OverlayScreen
	static var built: int = 0

	func _build() -> void:
		CountingScreen.built += 1


func test_a_held_warm_up_asks_for_pictures_at_once_and_builds_its_screens_on_release() -> void:
	CountingScreen.built = 0
	var warmup: UiArtWarmup = UiArtWarmup.make([] as Array[String], [func() -> OverlayScreen: return CountingScreen.new()] as Array[Callable])
	warmup.hold_screens = true
	warmup.start_now()
	add_child_autofree(warmup)
	for i: int in 12:
		await get_tree().process_frame
	assert_false(warmup.screens_done(), "the screens wait")
	assert_eq(CountingScreen.built, 0)
	assert_false(warmup.behind_cover)
	warmup.release_screens()
	assert_true(warmup.behind_cover, "let go behind the loading screen")
	var waited: int = 0
	while not warmup.screens_done() and waited < 600:
		await get_tree().process_frame
		waited += 1
	assert_true(warmup.screens_done(), "then they are built")
	assert_false(get_viewport().disable_3d, "the world is drawn again after the screens")
	assert_false(get_viewport().gui_disable_input)


func test_the_town_warms_the_map_and_the_quest_log_with_the_first_screens() -> void:
	var source: String = FileAccess.get_file_as_string("res://world/town_scene.gd")
	var maker: String = source.substr(source.find("func _make_ui_warmup()"), 600)
	for wanted: String in ["DeckbuilderScreen.new()", "QuestLogScreen.new()", "_new_map_screen", "ItemVendorScreen.new()", "_new_card_vendor_screen"]:
		assert_true(maker.contains(wanted), "%s is built once behind the loading screen" % wanted)
	assert_true(source.contains("_start_ui_warmup()\n\tawait _stage(\"town: session + music\")"), "its pictures are asked for at the start of the build")
	assert_true(source.contains("_warmup.release_screens()"))


func test_a_build_step_hands_the_frame_back_only_after_a_frames_worth_of_work() -> void:
	assert_true(TownScene.stage_yields(0, 5000000), "the first step always does")
	assert_false(TownScene.stage_yields(1000000, 1000000 + 3000), "3 ms of work: on to the next step")
	assert_false(TownScene.stage_yields(1000000, 1000000 + int(TownScene.STAGE_YIELD_MS * 1000.0) - 1000))
	assert_true(TownScene.stage_yields(1000000, 1000000 + int(TownScene.STAGE_YIELD_MS * 1000.0) + 1000), "a long step: the loading screen gets its frame")
	assert_true(TownScene.STAGE_YIELD_MS <= 34.0, "the loading screen still moves at 30 frames a second or better between steps")


func test_the_loading_screen_fades_are_short() -> void:
	assert_true(LoadingScreen.FADE_IN <= 0.2)
	assert_true(LoadingScreen.FADE_OUT <= 0.3)
	assert_true(LoadingScreen.FADE_IN >= 0.1 and LoadingScreen.FADE_OUT >= 0.15, "but still fades, never a cut")


func _open_station(deferred: bool) -> DeckbuilderScreen:
	var screen: DeckbuilderScreen = DeckbuilderScreen.new()
	screen.defer_list = deferred
	add_child_autofree(screen)
	return screen


func test_filling_the_station_grid_does_not_rebuild_the_decks_side() -> void:
	var screen: DeckbuilderScreen = _open_station(false)
	assert_eq(screen.deck_side_refreshes, 1, "built once at the opening")
	assert_true(screen._list_box.get_child_count() > 0, "the list is there in the opening frame")
	var waited: int = 0
	while screen.is_building() and waited < 600:
		await get_tree().process_frame
		waited += 1
	assert_false(screen.is_building())
	assert_eq(screen.deck_side_refreshes, 1, "the end of the filling refreshes the tiles only")
	assert_true(screen._grid.get_child_count() > 0)
	# the tiles' lines were written
	var written: int = 0
	for id: Variant in screen._badges.keys():
		if not (screen._badges[id] as Label).text.is_empty():
			written += 1
	assert_eq(written, screen._badges.size(), "every tile has its line")


func test_opened_in_play_the_lists_rows_come_in_the_next_frame() -> void:
	var screen: DeckbuilderScreen = _open_station(true)
	assert_eq(screen._list_box.get_child_count(), 0, "not in the opening frame")
	assert_true(screen.is_building(), "bots and tests wait for it")
	await get_tree().process_frame
	await get_tree().process_frame
	assert_true(screen._list_box.get_child_count() > 0, "one frame later")
	var plain: DeckbuilderScreen = _open_station(false)
	assert_eq(screen._list_box.get_child_count(), plain._list_box.get_child_count(), "the same list either way")
	var waited: int = 0
	while screen.is_building() and waited < 600:
		await get_tree().process_frame
		waited += 1
	assert_false(screen.is_building())
	# a change while the screen is open rebuilds the list at once, as before
	var before: int = screen.deck_side_refreshes
	screen._refresh()
	assert_eq(screen.deck_side_refreshes, before + 1)
	assert_true(screen._list_box.get_child_count() > 0)
	var town: String = FileAccess.get_file_as_string("res://world/town_scene.gd")
	assert_true(town.contains("screen.defer_list = true"), "the town opens it that way")


## The lists are a JSON file, not a resource: the export has to be told to take it, or a build's first load reads every file on
## the main thread again and nobody notices.
func test_the_windows_build_ships_the_prefetch_lists() -> void:
	var presets: ConfigFile = ConfigFile.new()
	assert_eq(presets.load("res://export_presets.cfg"), OK)
	assert_true(str(presets.get_value("preset.0", "include_filter", "")).contains("data/loading/*"), "preset.0 includes data/loading/*")
	assert_true(FileAccess.file_exists(AreaPrefetch.PATH))
