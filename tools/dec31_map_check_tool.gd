extends RefCounted
## Dec 31 (Part F): every area's map (M), fully explored, with its markers - a picture of each and a check that nothing is cut off:
## every marker whole inside the visible map (not under the frame's lip, not off the picture), every written name whole inside it,
## the legend and the map inside the screen, and "Point me to..." still lists places and pulses the picked one.
##   bash tools/run_dec31_map_check.sh     Pictures: docs/critic/after/f_map_<area>.jpg. Windowed (1920x1080), under the save guard.
## MAP_CHECK_TAG=before names the pictures f_map_<area>_before.jpg (a run of the old screen).

const OUT: String = "res://docs/critic/after/"
const TAG: String = "map_check"
const AREAS: Array[String] = ["start", "town", "beefcake", "gourmand", "necrocrat", "refusemancer", "final"]

var tree: SceneTree
var root: Window
var failures: int = 0


func run(scene_tree: SceneTree) -> bool:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	SceneManager.show_loading_screens = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.flags[QuestDefinitions.LEGACY_FLAG] = true
	for zone_id: String in Gatekeepers.IDS:
		Session.set_flag(CorruptedNpcs.unlock_flag(zone_id))
	Session.set_flag(CapitalZone.FLAG_GATE_OPEN)
	Session.set_flag(CapitalZone.FLAG_INSIDE)
	Session.set_flag(CapitalZone.FLAG_HUB_KNOWN)
	Session.toasts.visible = false
	await _frames(5)
	var tag: String = OS.get_environment("MAP_CHECK_TAG")
	var done: int = 0
	var wanted: String = OS.get_environment("MAP_CHECK_AREAS")  # e.g. "beefcake,gourmand": only these
	var areas: Array[String] = []
	for area_id: String in AREAS:
		if wanted.is_empty() or wanted.split(",").has(area_id):
			areas.append(area_id)
	for area_id: String in areas:
		_step("%s: loading" % area_id)
		var previous: Node = tree.current_scene
		match area_id:
			"start":
				SceneManager.go_to_start_area()
			"town":
				SceneManager.go_to_town()
			_:
				Session.enter_zone(area_id)
		var scene: Node = await _wait_for_world(previous)
		if scene == null:
			_fail("%s did not load" % area_id)
			continue
		await _seconds(7.0)  # the area's name banner has left the screen by then
		Session.toasts.visible = false
		for layer: Node in root.find_children("*", "QuestNoticeLayer", true, false):
			(layer as CanvasLayer).visible = false
		# the whole area walked: every cell of its fog revealed
		var area: WalkableArea = CollisionProbe.area_of(scene)
		var bounds: Rect2 = area.map_bounds()
		var fog: FogOfWar = Session.fog_for(area_id, bounds)
		fog.reveal(bounds.get_center(), bounds.size.length())
		_step("%s: loaded" % area_id)
		await _clear_the_way(scene)
		_step("%s: opening the map" % area_id)
		scene.call("_open_full_map")
		await _seconds(1.5)
		var found: Array[Node] = root.find_children("*", "FullMapScreen", true, false)
		if found.is_empty():
			_fail("%s: the map did not open" % area_id)
			continue
		var screen: FullMapScreen = found[0] as FullMapScreen
		await _frames(6)
		var problems: PackedStringArray = _check(screen)
		var image: Image = root.get_texture().get_image()
		image.save_jpg("%sf_map_%s%s.jpg" % [OUT, area_id, "_" + tag if not tag.is_empty() else ""], 0.88)
		_step("%s: pictured" % area_id)
		var pointed: String = await _point_me(screen) if OS.get_environment("MAP_CHECK_NO_POINT").is_empty() else ""
		if not pointed.is_empty():
			problems.append(pointed)
		var report: Dictionary = screen.layout_report() if screen.has_method("layout_report") else {}
		print("%s: %s - %d markers, %d names, %s" % [TAG, area_id, (report.get("markers", []) as Array).size(), (report.get("names", []) as Array).size(),
			"OK" if problems.is_empty() else "%d problem(s)" % problems.size()])
		for problem: String in problems:
			_fail("%s: %s" % [area_id, problem])
		screen.request_close()
		_step("%s: closed" % area_id)
		await _seconds(0.6)
		done += 1
	print("%s: %s - %d of %d areas, %d failure(s)" % [TAG, "PASSED" if failures == 0 and done == areas.size() else "FAILED", done, areas.size(), failures])
	return failures == 0 and done == areas.size()


func _check(screen: FullMapScreen) -> PackedStringArray:
	var problems: PackedStringArray = []
	if not screen.has_method("layout_report"):
		return problems
	var report: Dictionary = screen.layout_report()
	var to_screen: Transform2D = report["to_screen"] as Transform2D
	var main: Rect2 = report["main"] as Rect2
	var inset: Rect2 = report["inset"] as Rect2
	var window: Rect2 = Rect2(Vector2.ZERO, Vector2(root.get_visible_rect().size))
	var on_screen: Rect2 = to_screen * main
	if not window.encloses(on_screen):
		problems.append("the map %s is not whole on the screen" % str(on_screen))
	for marker: Dictionary in report["markers"] as Array:
		var at: Vector2 = marker["at"] as Vector2
		var radius: float = float(marker["radius"])
		var box: Rect2 = Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2.0)
		if not (main.encloses(box) or (inset.size.x > 0.0 and inset.grow(1.0).encloses(box))):
			problems.append("the marker of \"%s\" is cut off at %s" % [str(marker["label"]), str(at.round())])
	for entry: Dictionary in report["names"] as Array:
		var name_box: Rect2 = entry["box"] as Rect2
		if not (main.encloses(name_box) or (inset.size.x > 0.0 and inset.grow(1.0).encloses(name_box))):
			problems.append("the name \"%s\" is cut off at %s" % [str(entry["text"]), str(name_box)])
	var names: Array = report["names"] as Array
	for first: int in range(names.size()):
		for second: int in range(first + 1, names.size()):
			if ((names[first] as Dictionary)["box"] as Rect2).grow(-1.0).intersects(((names[second] as Dictionary)["box"] as Rect2).grow(-1.0)):
				problems.append("the names \"%s\" and \"%s\" are written over each other" % [str((names[first] as Dictionary)["text"]), str((names[second] as Dictionary)["text"])])
	for panel: Node in screen.find_children("*", "PanelContainer", true, false):
		var rect: Rect2 = (panel as Control).get_global_rect()
		if (panel as Control).is_visible_in_tree() and rect.has_area() and not window.grow(1.0).encloses(rect):
			problems.append("a panel (%s) reaches off the screen: %s" % [panel.name, str(rect)])
	return problems


## "Point me to...": the list opens with places in it, a pick closes it and pulses that place on the map. "" when it works.
func _point_me(screen: FullMapScreen) -> String:
	var places: Array[MapPoi] = FullMapScreen.where_to_entries(screen._pois)
	if places.is_empty():
		return ""  # nowhere to point at here (the forest before any place is known)
	screen._toggle_where_list()
	await _frames(4)
	if not screen.where_list_open():
		return "\"Point me to...\" did not open its list"
	if screen._where_list.item_count == 0:
		return "\"Point me to...\" opened an empty list"
	screen._hide_where_list()
	screen.ping(places[0])
	await _frames(4)
	if screen._ping != places[0] or screen._ping_left <= 0.0:
		return "\"Point me to...\" did not pulse %s" % places[0].label
	return ""


## An arrival scene (a first talk, a tip) holds the map shut: its lines are skipped and the lock is let go.
func _clear_the_way(scene: Node) -> void:
	for attempt: int in range(60):
		var box: DialogueBox = scene.get("dialogue") as DialogueBox
		var busy: bool = box != null and box.active
		if busy:
			box.close_now()
		for tip: Node in root.find_children("*", "TipPanel", true, false):
			tip.queue_free()
			busy = true
		if not busy and not bool(scene.get("_locked")):
			break
		if not busy and attempt > 20:
			scene.set("_locked", false)
		await _frames(6)
	await _frames(6)


func _step(text: String) -> void:
	if not OS.get_environment("MAP_CHECK_TRACE").is_empty():
		print("%s: .. %s" % [TAG, text])


func _fail(text: String) -> void:
	failures += 1
	print("%s: FAIL  %s" % [TAG, text])


func _frames(count: int) -> void:
	for index: int in count:
		await tree.process_frame


func _seconds(seconds: float) -> void:
	await tree.create_timer(seconds).timeout


func _wait_for_world(previous: Node) -> Node:
	var started: int = Time.get_ticks_msec()
	await _frames(10)
	while Time.get_ticks_msec() - started < 90000:
		var scene: Node = tree.current_scene
		if scene != null and scene != previous and not SceneManager.busy and scene.get("player") != null:
			return scene
		await _frames(5)
	return null
