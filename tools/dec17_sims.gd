extends SceneTree
## Dec 16 night and Dec 17: the sims (see tools/dec17_sims_tool.gd). Headless:
##   Godot --headless --path . -s res://tools/dec16_sims.gd -- --part=mimic --variant=before|after [--games=20]
##   Godot --headless --path . -s res://tools/dec16_sims.gd -- --part=primm --variant=before|after [--games=10] [--setup=...]
## The work is in `tools/dec17_sims_tool.gd`, loaded once the autoloads exist (as tools/dec13_sims.gd does).


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec17_sims_tool.gd") as GDScript
	var ok: bool = bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
