extends RefCounted
## Dec 31 (Part D): records the files one area's load reads, for AreaPrefetch (`data/loading/prefetch.json`). The project's asset
## files that are in memory after the area has been revealed and were not before it started are that area's list. One area per
## run, in a fresh process (see tools/prefetch_record.sh).   --area=town|start|gainlands|buffet|dna|dump|capital

const SKIP_DIRS: PackedStringArray = [".godot", ".git", "addons", "tests", "tools", "builds", "docs", "trailer", "steam", "marketing", "node_modules", "build_cache"]
const ZONE_OF: Dictionary = {"gainlands": "beefcake", "buffet": "gourmand", "dna": "necrocrat", "dump": "refusemancer", "capital": "final"}

var tree: SceneTree
var _revealed: bool = false


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	var area: String = "town"
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--area="):
			area = arg.substr(7)
	SceneManager.revealed.connect(func() -> void: _revealed = true)
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.set_flag(&"trial_cleared")
	DevActions.set_level(12, true)
	for i: int in 5:
		await tree.process_frame
	var files: PackedStringArray = []
	_walk("res://", files)
	var before: Dictionary = {}
	for path: String in files:
		if ResourceLoader.has_cached(path):
			before[path] = true
	if area == "town":
		SceneManager.go_to_town()
	elif area == "start":
		DevActions.travel_forest()
	else:
		DevActions.travel_zone(str(ZONE_OF.get(area, area)))
	var started: int = Time.get_ticks_msec()
	while not _revealed and Time.get_ticks_msec() - started < 120000:
		await tree.process_frame
	await tree.create_timer(2.5).timeout
	var found: Array[String] = []
	for path: String in files:
		if not before.has(path) and ResourceLoader.has_cached(path):
			found.append(path)
	found.sort()
	var key: String = SceneManager.current_area
	if key != area:
		print("prefetch_record: asked for %s but arrived in '%s'; nothing written" % [area, key])
		return
	var all: Dictionary = {}
	if FileAccess.file_exists(AreaPrefetch.PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(AreaPrefetch.PATH))
		if parsed is Dictionary:
			all = parsed as Dictionary
	all[key] = found
	var ordered: Dictionary = {}
	var keys: Array = all.keys()
	keys.sort()
	for name: Variant in keys:
		ordered[name] = all[name]
	var file: FileAccess = FileAccess.open(AreaPrefetch.PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(ordered, " ") + "\n")
	file.close()
	print("prefetch_record: %s: %d file(s) read by the load (%d asset files in the project, %d in memory before)" % [key, found.size(), files.size(), before.size()])


func _walk(dir_path: String, into: PackedStringArray) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name: String = dir.get_next()
	while not name.is_empty():
		if dir.current_is_dir():
			if not name.begins_with("_") and not SKIP_DIRS.has(name) and not (dir_path == "res://scenes/" and name == "dev"):
				_walk(dir_path + name + "/", into)
		elif AreaPrefetch.allowed(dir_path + name):
			into.append(dir_path + name)
		name = dir.get_next()
	dir.list_dir_end()
