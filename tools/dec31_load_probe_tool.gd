extends RefCounted
## Dec 31 (Part D): load times and first-open stutters, measured the way a player meets them: the real SceneManager (cover, loading
## screen, staged build, settle) in a window, so shader pipelines and texture uploads count.
##   1. title -> Crosspath (the first town load of the session), Crosspath -> the Capital, back, and again (warm)
##   2. in Crosspath: the map, the Deck Station and the quest log, each opened three times: the time from the key press to the
##      first drawn frame, and the longest frame of the next half second
## Saving is off and the wrapper sets the save guard. Output: "load_probe:" lines and _logs/dec31/load_probe_<run>.json.

var tree: SceneTree
var root: Window
var rows: Array[Dictionary] = []
var _revealed: bool = false


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	var run_name: String = "run"
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--run="):
			run_name = arg.substr(6)
	SceneManager.revealed.connect(func() -> void: _revealed = true)
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.set_flag(&"trial_cleared")
	DevActions.set_level(12, true)
	await _frames(5)
	await _go("title -> Crosspath (first)", func() -> void: SceneManager.go_to_town())
	await _wait_free()
	await _panels("first")
	await _deck_station_parts()
	await _go("Crosspath -> Capital (first)", func() -> void: DevActions.travel_zone("final"))
	await _go("Capital -> Crosspath (again)", func() -> void: DevActions.travel_town())
	await _wait_free()
	await _go("Crosspath -> Capital (again)", func() -> void: DevActions.travel_zone("final"))
	await _go("Capital -> Crosspath (third)", func() -> void: DevActions.travel_town())
	var file: FileAccess = FileAccess.open("res://_logs/dec31/load_probe_%s.json" % run_name, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(rows, "  "))
		file.close()
	print("load_probe: done")


func _frames(count: int) -> void:
	for i: int in count:
		await tree.process_frame


func _go(label: String, action: Callable) -> void:
	await _frames(3)
	_revealed = false
	var started: int = Time.get_ticks_usec()
	action.call()
	while not _revealed and float(Time.get_ticks_usec() - started) / 1000000.0 < 120.0:
		await tree.process_frame
	var wall: float = float(Time.get_ticks_usec() - started) / 1000.0
	await _frames(2)
	var slowest: Array = LoadTiming.slowest()
	rows.append({"kind": "load", "label": label, "wall_ms": wall, "load_ms": float(SceneManager.last_load.get("load_ms", -1.0)), "slowest": "%s %.0f" % [str(slowest[0]), float(slowest[1])], "steps": LoadTiming.steps()})
	print("load_probe: %-34s %6.0f ms   (load %6.0f ms; slowest step: %s %.0f ms)" % [label, wall, float(SceneManager.last_load.get("load_ms", -1.0)), str(slowest[0]), float(slowest[1])])


## Waits until the town takes input (arrival scenes over), closing whatever the arrival put up.
func _wait_free() -> void:
	var town: TownScene = tree.current_scene as TownScene
	var waited: int = 0
	while town == null and waited < 600:
		await tree.process_frame
		town = tree.current_scene as TownScene
		waited += 1
	if town == null:
		print("load_probe: no town scene")
		return
	waited = 0
	while (town._locked or town.dialogue.active or town.arrival_pending or town.arrival_active or town._overlay != null) and waited < 900:
		if town.dialogue.active:
			town.dialogue._skip_now()
		elif town._overlay != null and waited % 30 == 29:
			town._close_overlay()
		await tree.process_frame
		waited += 1
	await _frames(30)
	print("load_probe: town free after %d frame(s) (locked %s, dialogue %s)" % [waited, str(town._locked), str(town.dialogue.active)])


func _panels(pass_name: String) -> void:
	var town: TownScene = tree.current_scene as TownScene
	if town == null:
		return
	var panels: Array = [["map", town._open_map_travel], ["Deck Station", town._open_deck_builder_anywhere], ["quest log", town._open_quest_log]]
	for round_index: int in 3:
		for panel: Array in panels:
			await _frames(20)
			var started: int = Time.get_ticks_usec()
			(panel[1] as Callable).call()
			var built: float = float(Time.get_ticks_usec() - started) / 1000.0
			await RenderingServer.frame_post_draw
			var first: float = float(Time.get_ticks_usec() - started) / 1000.0
			var longest: float = 0.0
			var until: int = Time.get_ticks_usec() + 500000
			var last: int = Time.get_ticks_usec()
			while Time.get_ticks_usec() < until:
				await RenderingServer.frame_post_draw
				var now: int = Time.get_ticks_usec()
				longest = maxf(longest, float(now - last) / 1000.0)
				last = now
			var opened: bool = town._overlay != null
			rows.append({"kind": "panel", "label": str(panel[0]), "round": round_index + 1, "pass": pass_name, "build_ms": built, "first_frame_ms": first, "longest_after_ms": longest, "opened": opened})
			print("load_probe: open %-14s #%d  to first frame %5.0f ms  (build %5.0f ms; longest frame after %4.0f ms)%s" % [str(panel[0]), round_index + 1, first, built, longest, "" if opened else "  NOT OPENED"])
			town._close_overlay()
			await _frames(10)


## Where the Deck Station's opening time goes (ms): the build, one card tile, the refresh at the end of the fill.
func _deck_station_parts() -> void:
	var town: TownScene = tree.current_scene as TownScene
	if town == null:
		return
	for round_index: int in 2:
		var t0: int = Time.get_ticks_usec()
		var screen: DeckbuilderScreen = DeckbuilderScreen.new()
		var t1: int = Time.get_ticks_usec()
		town._open_overlay(screen)
		var t2: int = Time.get_ticks_usec()
		var tiles: int = screen._pending_tiles.size()
		var worst_tile: float = 0.0
		var tile_total: float = 0.0
		var t3: int = Time.get_ticks_usec()
		screen._refresh()
		var t4: int = Time.get_ticks_usec()
		screen._rebuild_list()
		var t5: int = Time.get_ticks_usec()
		screen._rebuild_rules()
		var t6: int = Time.get_ticks_usec()
		print("load_probe: Deck Station parts #%d: new %.1f, open (build) %.1f, %d tiles to fill, one tile avg %.1f worst %.1f, refresh %.1f (list %.1f, rules %.1f)" % [round_index + 1, float(t1 - t0) / 1000.0, float(t2 - t1) / 1000.0, tiles, tile_total, worst_tile, float(t4 - t3) / 1000.0, float(t5 - t4) / 1000.0, float(t6 - t5) / 1000.0])
		var names: Array[String] = ["_refresh_shape", "_refresh_deck_bar", "_refresh_rack", "save_block"]
		var line: String = ""
		for name: String in names:
			var b: int = Time.get_ticks_usec()
			screen.call(name)
			line += "%s %.1f  " % [name, float(Time.get_ticks_usec() - b) / 1000.0]
		print("load_probe: Deck Station refresh rest #%d: %s" % [round_index + 1, line])
		while screen.is_building():
			await tree.process_frame
		town._close_overlay()
		await _frames(10)
