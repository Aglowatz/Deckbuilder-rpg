extends SceneTree
## Dec 5 (Part A): launcher of tools/trap_sim_tool.gd (the trap sims; flags in that file). Headless, one Godot process:
##   Godot --headless --path . -s res://tools/trap_sim.gd -- --what=cards --cards=R-14,B-19 --out=res://docs/design/sim/dec05/x.md


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/trap_sim_tool.gd") as GDScript
	var ok: bool = bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
