extends SceneTree
## Dec 5 night (Part B, shots): launcher of tools/dec05n_shots_tool.gd. Windowed, under the save guard:
##   bash tools/dec05n_shots.sh


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec05n_shots_tool.gd") as GDScript
	await (tool_script.new() as RefCounted).call("run", self)
	quit(0)
