extends SceneTree
## Dec 17 day (Part C): Siphon's Lens before and after. Headless:
##   Godot --headless --path . -s res://tools/dec17d_lens_sims.gd -- --variant=none|before|after|model [--runs=6]
## The work is in `tools/dec17d_lens_sims_tool.gd`, loaded once the autoloads exist.


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec17d_lens_sims_tool.gd") as GDScript
	var ok: bool = bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
