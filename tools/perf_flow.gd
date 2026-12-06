extends PlayScript
## Dec 5 night (Part C): the play-script driver with three measuring commands, for the EXPORTED pack (tools/perf_flow_exported.sh
## copies this file beside the pack, so the same measuring code reads an older pack and a newer one):
##   uncap                      vsync off and no frame cap, so frame times show the real headroom (never saved)
##   frames <seconds> <label> [walk]
##                              samples every frame for that long - average, the 1 % low (99th percentile frame), the five worst
##                              frames and how many ran over 33 / 50 / 100 ms - with the draw calls and the memory. With `walk` the
##                              hero walks a square (W, D, S, A) meanwhile, which is when new things first come into view.
##   loadtime <label>           the last scene change as the game timed it (LoadTiming: from the request to the reveal)
## Every other line is a play-script command (tools/play_script.gd).

const WALK_KEYS: Array[Key] = [KEY_W, KEY_D, KEY_S, KEY_A]


func _run_line(line: String) -> void:
	var parts: PackedStringArray = line.split(" ", false)
	match parts[0].to_lower():
		"uncap":
			if DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 0
			Settings.set("vsync", false)
			Settings.set("max_fps", 0)
		"frames":
			await _frames(float(parts[1]) if parts.size() > 1 else 6.0, parts[2] if parts.size() > 2 else "here", parts.size() > 3 and parts[3] == "walk")
		"loadtime":
			_say("  loadtime %s: %s" % [parts[1] if parts.size() > 1 else "-", LoadTiming.summary_line()])
		_:
			await super._run_line(line)


func _frames(seconds: float, label: String, walk: bool) -> void:
	# only when needed: setting the vsync mode again rebuilds the swap chain (a 50 to 100 ms frame of the tool's own making)
	if DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		await driver.frames(20)
	Engine.max_fps = 0
	await driver.frames(3)
	var samples: PackedFloat32Array = PackedFloat32Array()
	var started: int = Time.get_ticks_usec()
	var last: int = started
	var leg: int = -1
	var leg_length: float = seconds / 4.0
	while Time.get_ticks_usec() - started < int(seconds * 1000000.0):
		if walk:
			var now_leg: int = mini(3, int(float(Time.get_ticks_usec() - started) / 1000000.0 / leg_length))
			if now_leg != leg:
				if leg >= 0:
					Input.parse_input_event(_key_event(WALK_KEYS[leg], false))
				leg = now_leg
				Input.parse_input_event(_key_event(WALK_KEYS[leg], true))
		await get_tree().process_frame
		var now: int = Time.get_ticks_usec()
		samples.append(float(now - last) / 1000.0)
		last = now
	if walk and leg >= 0:
		Input.parse_input_event(_key_event(WALK_KEYS[leg], false))
	var sorted: Array = Array(samples)
	sorted.sort()
	var total: float = 0.0
	var over33: int = 0
	var over50: int = 0
	var over100: int = 0
	for value: float in samples:
		total += value
		over33 += 1 if value > 33.4 else 0
		over50 += 1 if value > 50.0 else 0
		over100 += 1 if value > 100.0 else 0
	var count: int = maxi(1, samples.size())
	var average: float = total / float(count)
	var p99: float = float(sorted[mini(sorted.size() - 1, int(float(sorted.size()) * 0.99))]) if not sorted.is_empty() else 0.0
	var worst: PackedStringArray = PackedStringArray()
	for index: int in range(mini(5, sorted.size())):
		worst.append("%.0f" % float(sorted[sorted.size() - 1 - index]))
	var out: Array = []
	OS.execute("tasklist", ["/FI", "PID eq %d" % OS.get_process_id(), "/FO", "CSV", "/NH"], out)
	var working_set: String = str(out[0]).strip_edges().split("\",\"")[-1].replace("\"", "").replace(",", "").replace(".", "").replace(" K", "") if out.size() > 0 else "0"
	_say("  frames label=%s walk=%s seconds=%.1f frames=%d avg_ms=%.2f avg_fps=%.1f p99_ms=%.2f low1_fps=%.1f worst_ms=%s over33=%d over50=%d over100=%d draw_calls=%d static_mb=%.0f vram_mb=%.0f ram_mb=%.0f" % [
		label, "yes" if walk else "no", seconds, samples.size(), average, 1000.0 / maxf(0.001, average), p99, 1000.0 / maxf(0.001, p99), "/".join(worst), over33, over50, over100,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), float(OS.get_static_memory_usage()) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, float(int(working_set)) / 1024.0])


func _key_event(code: Key, pressed: bool) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	return event
