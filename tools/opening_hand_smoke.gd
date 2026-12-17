extends SceneTree
## Dec 17 day (Part B): the Opening-hand smoke (tools/opening_hand_check.gd). Exit 1 when anything ever sat over the Opening-hand
## box, or the hand could not be kept with the mouse, Space or the pad's A.
##   Godot --headless --path . -s res://tools/opening_hand_smoke.gd [-- --only=lab] [--quick] [--old-fault]


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var only: String = ""
	var quick: bool = false
	for raw: String in OS.get_cmdline_user_args():
		if raw.begins_with("--only="):
			only = raw.trim_prefix("--only=")
		if raw == "--quick":
			quick = true
		if raw == "--old-fault":
			# the game as it was before the fix: the run must FAIL. Loaded here, not named: a script started with -s is compiled
			# before the autoloads exist
			(load("res://ui/battle/opening_hand_guard.gd") as GDScript).set("old_fault", true)
	var bot: RefCounted = (load("res://tools/opening_hand_check.gd") as GDScript).new() as RefCounted
	var ok: bool = await bot.call("run_all", self, only, quick)
	for line: String in bot.get("lines") as PackedStringArray:
		print("opening_hand: %s" % line)
	print(bot.call("summary"))
	print("opening_hand: %s" % ("OK" if ok else "FAILED"))
	quit(0 if ok else 1)
