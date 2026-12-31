extends SceneTree
## Dec 31 (Part C): launcher of tools/battle_layout_check_tool.gd. Windowed, under the save guard:
##   bash tools/run_battle_layout_check.sh


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/battle_layout_check_tool.gd") as GDScript
	var ok: bool = await (tool_script.new() as RefCounted).call("run", self)
	quit(0 if ok else 1)
