extends Node
## Dec 4 (Part D3): do the Rip stations (the Rift Express) have the same size everywhere? Loads one area (windowed, like a play
## session; the forest as it is after Primm), finds every `FastTravelStation` in it and prints its size in the world: the frame's
## width and height in metres and the scale it was built at. The runner compares the areas.
##   "rift_station: <label> width=2.50 height=2.50 scale=1.00"   then   "rift_station_summary: <label> stations=<n>"
##   Godot --path . res://tools/rift_station_probe.tscn -- --scene=res://scenes/town.tscn --label=town     (all: bash tools/run_rift_station_probe.sh)

var _args: Dictionary = {}
var _scene: Node
var _frames: int = 0
var _started: bool = false
var _done: bool = false


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--"):
			var parts: PackedStringArray = arg.substr(2).split("=", true, 1)
			_args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	get_tree().root.size = Vector2i(960, 540)


func _process(_delta: float) -> void:
	if _done:
		return
	if not _started:
		_started = true
		var session: Node = get_tree().root.get_node("Session")
		session.set("save_enabled", false)
		session.call("ensure_game")
		# the stations are open: Rip's network, and the forest's station (after Primm)
		for flag_name: String in ["primm_defeated", "rescuer_met", "rip_forest_tip", "rift_station_forest", "lab_revealed", "elder_greeted"]:
			(session.get("flags") as Dictionary)[flag_name] = true
		_scene = (load(str(_args.get("scene", "res://scenes/town.tscn"))) as PackedScene).instantiate()
		if _scene.has_method("screenshot_prepare"):
			_scene.call("screenshot_prepare", _args)
		get_tree().root.add_child(_scene)
		return
	_frames += 1
	var stations: Array[Node] = _stations()
	if _frames < 400 or (stations.is_empty() and _frames < 5000):
		return
	_done = true
	var label: String = str(_args.get("label", "area"))
	for node: Node in stations:
		var station: FastTravelStation = node as FastTravelStation
		var size: Vector2 = station.world_size()
		print("rift_station: %s width=%.2f height=%.2f scale=%.2f at (%.1f, %.1f)" % [label, size.x, size.y, station.global_transform.basis.get_scale().y, station.global_position.x, station.global_position.z])
	print("rift_station_summary: %s stations=%d" % [label, stations.size()])
	get_tree().quit(0 if not stations.is_empty() else 1)


func _stations() -> Array[Node]:
	var result: Array[Node] = []
	if _scene == null:
		return result
	for node: Node in _scene.find_children("*", "Node3D", true, false):
		if node is FastTravelStation:
			result.append(node)
	return result
