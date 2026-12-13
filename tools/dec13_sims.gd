extends SceneTree
## Dec 13: the Warden's four Path trials, measured. Headless:
##   Godot --headless --path . -s res://tools/dec13_sims.gd -- --trial=beefcake [--decks=on,third,quarter,rebuilt] [--games=20]
## The work is in `tools/dec13_sims_tool.gd`, loaded once the autoloads exist (as tools/dec12_sims.gd does).


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec13_sims_tool.gd") as GDScript
	var ok: bool = bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
