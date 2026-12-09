extends SceneTree
## Dec 9 (Part B): a zone met as the first to fourth zone, before and after Caught Unprepared was reworked. Headless:
##   Godot --headless --path . -s res://tools/dec09_zone_fights.gd -- --zone=gourmand --place=2 --part=gate|roam|side|main
## The work is in `tools/dec09_zone_fights_tool.gd`, loaded once the autoloads exist (as tools/castle_runs_nov21.gd does).


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec09_zone_fights_tool.gd") as GDScript
	var ok: bool = bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
