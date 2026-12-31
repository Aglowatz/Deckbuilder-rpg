extends SceneTree
## Dec 31 (Part E): launcher of tools/dec31_untaught_check_tool.gd (loaded once the autoloads exist). Headless:
##   bash tools/run_dec31_untaught_check.sh


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec31_untaught_check_tool.gd") as GDScript
	var ok: bool = bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
