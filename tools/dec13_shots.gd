extends SceneTree
## Dec 13 (shots): launcher of tools/dec13_shots_tool.gd. Windowed, under the save guard:
##   bash tools/dec13_shots.sh


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec13_shots_tool.gd") as GDScript
	await (tool_script.new() as RefCounted).call("run", self)
	quit(0)
