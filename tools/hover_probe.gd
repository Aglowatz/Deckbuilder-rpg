extends SceneTree
## Dec 5 (Part C): launcher of tools/hover_probe_tool.gd, the hover-zoom probe. Windowed, under the save guard:
##   bash tools/run_hover_probe.sh            (1920x1080, 1280x720 and the owner's 1515x809 window)


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/hover_probe_tool.gd") as GDScript
	var problems: int = int(await (tool_script.new() as RefCounted).call("run", self))
	quit(0 if problems == 0 else 1)
