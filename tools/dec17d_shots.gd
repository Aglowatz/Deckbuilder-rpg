extends SceneTree
## Dec 17 day (shots): launcher of tools/dec17d_shots_tool.gd. Windowed, under the save guard:
##   bash tools/dec17d_shots.sh


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec17d_shots_tool.gd") as GDScript
	await (tool_script.new() as RefCounted).call("run", self)
	quit(0)
