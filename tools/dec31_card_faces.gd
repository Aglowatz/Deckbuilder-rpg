extends SceneTree
## Dec 31 (Part B): launcher of tools/dec31_card_faces_tool.gd. Windowed, under the save guard:
##   bash tools/run_dec31_card_faces.sh "The Big Unit" "Toro Toro" ...


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec31_card_faces_tool.gd") as GDScript
	var ok: bool = bool(await (tool_script.new() as RefCounted).call("run", self))
	quit(0 if ok else 1)
