extends SceneTree
## Dec 31 (Part D): launcher of tools/prefetch_record_tool.gd. Windowed, under the save guard:
##   bash tools/prefetch_record.sh


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/prefetch_record_tool.gd") as GDScript
	await (tool_script.new() as RefCounted).call("run", self)
	quit(0)
