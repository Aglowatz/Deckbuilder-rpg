extends SceneTree
## Dec 10 (Part G): how much faster two-Path cards brew with a jar of 35 and a brew of 5 (was 18 and 6).
##   Godot --headless --path . -s res://tools/essence_sim_dec10.gd -- --out=res://docs/design/sim/essence_dec10.md
## The work is in `tools/essence_sim_dec10_tool.gd`, loaded once the autoloads exist.


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/essence_sim_dec10_tool.gd") as GDScript
	var ok: bool = bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
