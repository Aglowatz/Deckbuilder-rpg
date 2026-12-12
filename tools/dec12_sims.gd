extends SceneTree
## Dec 12: the Compostella check and High Alert as the fourth zone. Headless:
##   Godot --headless --path . -s res://tools/dec12_sims.gd -- --part=compost|alert --variant=before|after [--zone= --kind=gate|main]
## The work is in `tools/dec12_sims_tool.gd`, loaded once the autoloads exist (as tools/castle_runs_nov21.gd does).


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec12_sims_tool.gd") as GDScript
	var ok: bool = bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
