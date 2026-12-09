extends SceneTree
## Dec 8 (Part D1): where can the well key's chest stand in Crosspath? Headless:
##   Godot --headless --path . -s res://tools/dec08_chest_probe.gd -- --at=44,8;46,14
## The work is in `tools/dec08_chest_probe_tool.gd`, loaded once the autoloads exist.


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec08_chest_probe_tool.gd") as GDScript
	var ok: bool = tool_script != null and bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
