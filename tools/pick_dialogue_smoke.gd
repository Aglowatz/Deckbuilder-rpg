extends SceneTree
## Dec 17 (Part B): the pick-under-dialogue smoke (tools/pick_dialogue_check.gd). Exit 1 when a pick screen was ever open under a
## live dialogue box, a scene could not be finished, or a prize did not open.
##   Godot --headless --path . -s res://tools/pick_dialogue_smoke.gd [-- --keys=beefcake,capital] [--quick]


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var keys: Array[String] = []
	var quick: bool = false
	for raw: String in OS.get_cmdline_user_args():
		if raw.begins_with("--keys="):
			for key: String in raw.trim_prefix("--keys=").split(",", false):
				keys.append(key)
		if raw == "--quick":
			quick = true
		if raw == "--old-fault":
			# the game as it was before the fix: the run must FAIL (the reproduction). Loaded here, not named: a script started
			# with -s is compiled before the autoloads exist
			(load("res://ui/widgets/pick_guard.gd") as GDScript).set("old_fault", true)
	var bot: RefCounted = (load("res://tools/pick_dialogue_check.gd") as GDScript).new() as RefCounted
	var ok: bool = await bot.call("run_all", self, keys, quick)
	for line: String in bot.get("lines") as PackedStringArray:
		print("pick_dialogue: %s" % line)
	print(bot.call("summary"))
	print("pick_dialogue: %s" % ("OK" if ok else "FAILED"))
	quit(0 if ok else 1)
