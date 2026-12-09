extends SceneTree
## Dec 9 (shots): launcher of tools/dec09_shots_tool.gd. Windowed, under the save guard:
##   bash tools/dec09_shots.sh


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec09_shots_tool.gd") as GDScript
	await (tool_script.new() as RefCounted).call("run", self)
	quit(0)
