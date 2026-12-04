extends SceneTree
## Dec 4 (Part D4, the shot): launcher of tools/dec04_shop_shots_tool.gd. Windowed, under the save guard:
##   bash tools/dec04_shots.sh d4_


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec04_shop_shots_tool.gd") as GDScript
	await (tool_script.new() as RefCounted).call("run", self)
	quit(0)
