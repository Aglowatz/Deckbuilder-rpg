extends Node
## Dec 4 (Part D1): the arrow sign audit. Loads one zone (windowed, like a play session), waits for it to aim its arrow signs
## (`ZoneScene._aim_arrow_signs`), and prints what became of each: "right" or "left" (the arrow points at its place: the angle
## between the arrow on the board and the way to the place is printed), "none" (the board shows the map, no arrow), or "missing"
## (a listed sign's board was never found: a problem). Any board that still shows the arrow without having been aimed is a problem too.
##   Godot --path . res://tools/arrow_sign_probe.tscn -- --scene=res://scenes/buffet_zone.tscn --label=buffet   (all: bash tools/run_arrow_sign_probe.sh)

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
		get_tree().root.get_node("Session").set("save_enabled", false)
		_scene = (load(str(_args.get("scene", "res://scenes/buffet_zone.tscn"))) as PackedScene).instantiate()
		if _scene.has_method("screenshot_prepare"):
			_scene.call("screenshot_prepare", _args)
		get_tree().root.add_child(_scene)
		return
	_frames += 1
	var zone: Node = _zone()
	if _frames < 600 or (zone != null and int(zone.get("_arrow_tries")) > 0 and _frames < 6000):
		return
	_done = true
	var label: String = str(_args.get("label", "zone"))
	var problems: int = 0
	var count: int = 0
	if zone == null:
		print("arrow_sign: %s no zone scene found" % label)
		problems += 1
	else:
		for entry: Variant in zone.get("arrow_sign_report") as Array:
			var row: Dictionary = entry as Dictionary
			count += 1
			var verdict: String = str(row["verdict"])
			var note: String = ""
			if verdict == "missing":
				problems += 1
			var at: Vector3 = row["pos"] as Vector3
			if verdict == IconSign.ARROW_RIGHT or verdict == IconSign.ARROW_LEFT:
				note = " -> %s at (%.1f, %.1f)" % [str(row["name"]), (row["target"] as Vector3).x, (row["target"] as Vector3).z]
			print("arrow_sign: %s %s %s at (%.1f, %.1f)%s" % [label, verdict, str(row["key"]) if str(row["key"]) != "" else "(a board with no place)", at.x, at.z, note])
		# every picture that still shows the arrow must have been aimed, and must point within the allowed angle
		for picture: MeshInstance3D in zone.call("arrow_pictures") as Array[MeshInstance3D]:
			var shown: String = str(picture.get_meta(IconSign.META_ARROW, ""))
			if shown == "":
				problems += 1
				print("arrow_sign: %s UNAIMED arrow at %s" % [label, str(picture.global_position)])
			elif shown != IconSign.ARROW_NONE:
				var target: Vector3 = picture.get_meta(&"arrow_target") as Vector3
				var right: Vector3 = picture.global_transform.basis.x * (1.0 if shown == IconSign.ARROW_RIGHT else -1.0)
				var to: Vector3 = Vector3(target.x - picture.global_position.x, 0.0, target.z - picture.global_position.z).normalized()
				var angle: float = rad_to_deg(acos(clampf(Vector3(right.x, 0.0, right.z).normalized().dot(to), -1.0, 1.0)))
				print("arrow_sign: %s arrow at (%.1f, %.1f) is %.0f degrees off the way to its place" % [label, picture.global_position.x, picture.global_position.z, angle])
				if angle > 56.0:
					problems += 1
	print("arrow_sign_summary: %s signs=%d problems=%d" % [label, count, problems])
	get_tree().quit(0 if problems == 0 else 1)


func _zone() -> Node:
	if _scene == null:
		return null
	if _scene.get("arrow_sign_report") != null:
		return _scene
	for node: Node in _scene.find_children("*", "Node", true, false):
		if node.get("arrow_sign_report") != null:
			return node
	return null
