extends Node
## The body of the exported-pack release smoke (loaded by tools/release_smoke_exported.gd once the autoloads exist). Same checks as
## tools/release_smoke.gd; UiDriver's input helpers are inlined because the export leaves tools/ out.

const TMP: String = "user://release_smoke_exported"

var _failures: PackedStringArray = []
var _mouse: Vector2 = Vector2(960, 540)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	await get_tree().process_frame
	var session: Node = get_tree().root.get_node("Session")
	session.set("save_enabled", false)
	# Art import Oct 29: WAYWARD_SMOKE_QUALITY=0|1|2 runs the smoke at Low / Medium / High (applied, never saved: the player's settings stay).
	var quality: String = OS.get_environment("WAYWARD_SMOKE_QUALITY")
	if quality.is_valid_int():
		var settings: Node = get_tree().root.get_node("Settings")
		settings.set("graphics_quality", clampi(int(quality), 0, 2))
		settings.call("apply")
		settings.emit_signal("graphics_changed")
		print("release_smoke_exported: graphics quality %d" % int(settings.get("graphics_quality")))
	SaveSlots.dir = "%s/saves/" % TMP
	FeedbackReport.base = "%s/feedback" % TMP
	FeedbackForm.open_after_send = false
	var version: String = FeedbackReport.version()
	print("release_smoke_exported: pack version %s" % version)
	var scene_manager: Node = get_tree().root.get_node("SceneManager")
	scene_manager.set("show_loading_screens", false)
	scene_manager.call("go_to_title")
	await _seconds(2.5)
	var title: Node = get_tree().current_scene
	var label: Label = title.find_child("FooterLabel", true, false) as Label if title != null else null
	_check(label != null and label.text.contains(version), "title shows the version (%s)" % (label.text if label != null else "no label"))
	_check(title != null and title.scene_file_path == "res://scenes/title.tscn", "the game opens at the title screen")
	_check(_find_button("New Game") != null, "New Game button exists")
	await _click_button("New Game")
	await _seconds(0.8)
	# Oct 23: the campaign slot picker (with saving off, "Start Over" deletes nothing).
	if _find_button("Start here") != null:
		await _click_button("Start here")
	elif _find_button("Start over here") != null:
		await _click_button("Start over here")
		await _seconds(0.5)
	if _find_button("Start Over") != null:
		await _click_button("Start Over")
	await _seconds(3.0)
	_check(get_tree().current_scene is StartingAreaScene, "New Game lands in the starting area (%s)" % (get_tree().current_scene.name if get_tree().current_scene != null else "none"))
	await _tap_key(KEY_F8)
	await _frames(40)
	var form: FeedbackForm = get_tree().root.find_child("FeedbackForm", true, false) as FeedbackForm
	_check(form != null, "F8 opens the feedback form")
	if form != null:
		(form.find_child("Notes", true, false) as TextEdit).text = "release smoke (exported) note"
		var path: String = form.submit()
		# Dec 5 night: a report is one zip; its entries are the note, the report, the system info, the screenshot, the logs and the save
		var entries: PackedStringArray = FeedbackReport.entries(path)
		_check(path.ends_with(".zip") and FileAccess.file_exists(path), "the report is one zip (%s)" % path.get_file())
		_check(entries.has("report.json") and entries.has("note.txt") and entries.has("system.txt"), "report.json, note.txt and system.txt are in it")
		_check(FeedbackReport.entry_text(path, "note.txt").contains("release smoke"), "the note is in note.txt")
		_check(entries.has("screenshot.png"), "screenshot.png is in it")
		_check(entries.has("game.log"), "game.log is in it (engine file log)")
		_check(form.find_child("Status", true, false) != null and (form.find_child("Status", true, false) as Label).text.contains(path), "the form shows where the file is")
		_check(form.find_child("OpenFolderButton", true, false) != null, "and offers to open that folder")
		form.close()
		await _frames(5)
		_check(not get_tree().paused, "closing the form resumes the game")
	# Nov 11 (RC4): Esc closes the top pop-up or advances the open conversation first (Part 1, inbox 8) - the opening scene has one up - so
	# tap until the pause menu itself shows (at most 6 taps).
	var pause: Label = null
	var taps: int = 0
	while taps < 6 and (pause == null or not pause.is_visible_in_tree()):
		await _tap_key(KEY_ESCAPE)
		await _frames(40)
		taps += 1
		pause = get_tree().root.find_child("VersionLabel", true, false) as Label
	print("release_smoke_exported: pause menu after %d Esc tap(s)" % taps)
	_check(pause != null and pause.is_visible_in_tree() and pause.text.contains(version), "pause menu shows the version")
	_check(_find_button("Report a Bug (F8)") != null, "pause menu has Report a Bug")
	_check(_find_button("Open bug report folder") != null, "pause menu has Open bug report folder")
	await _tap_key(KEY_ESCAPE)
	await _frames(30)
	# Oct 20: no Dev Menu in a release build (F10 does nothing). The stock binary this smoke runs on is a debug build, so the check only
	# bites when OS.is_debug_build() is false; GUT covers the gate itself (tests/test_dev_menu.gd).
	await _tap_key(KEY_F10)
	await _frames(20)
	var dev: Node = get_tree().root.find_child("DevMenu", true, false)
	_check(OS.is_debug_build() or dev == null, "release build: no Dev Menu (debug binary: %s, menu: %s)" % [OS.is_debug_build(), dev != null])
	if dev != null and bool(dev.call("is_open")):
		await _tap_key(KEY_F10)
		await _frames(10)
	session.call("ensure_game")
	var gold: int = int(session.get("gold"))
	_check(bool(session.call("save_to_slot", 2, "release smoke")), "manual save to slot 2")
	session.set("gold", gold + 777)
	_check(bool(session.call("load_from_slot", 2)), "load slot 2")
	_check(int(session.get("gold")) == gold, "loaded gold is back to %d (got %d)" % [gold, int(session.get("gold"))])
	var abs_dir: String = ProjectSettings.globalize_path(TMP)
	if DirAccess.dir_exists_absolute(abs_dir):
		OS.move_to_trash(abs_dir)
	if _failures.is_empty():
		print("release_smoke_exported: PASSED (%s)" % version)
		get_tree().quit(0)
	else:
		print("release_smoke_exported: FAILED - %d checks" % _failures.size())
		get_tree().quit(1)


func _check(ok: bool, what: String) -> void:
	if ok:
		print("release_smoke_exported: ok    %s" % what)
	else:
		_failures.append(what)
		print("release_smoke_exported: FAIL  %s" % what)


# ---- Input, as UiDriver does it -------------------------------------------------------------------


func _frames(count: int) -> void:
	for _i: int in range(count):
		await get_tree().process_frame


func _seconds(duration: float) -> void:
	await get_tree().create_timer(duration, false).timeout


func _win(pos: Vector2) -> Vector2:
	return get_tree().root.get_final_transform() * pos


func _mouse_event(pos: Vector2, pressed_now: bool) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.position = _win(pos)
	event.global_position = _win(pos)
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed_now
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed_now else 0
	Input.parse_input_event(event)
	await get_tree().process_frame


func _click(pos: Vector2) -> void:
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	motion.position = _win(pos)
	motion.global_position = _win(pos)
	motion.relative = _win(pos) - _win(_mouse)
	_mouse = pos
	Input.parse_input_event(motion)
	await get_tree().process_frame
	await _mouse_event(pos, true)
	await _mouse_event(pos, false)


func _tap_key(keycode: Key) -> void:
	for down: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		event.pressed = down
		Input.parse_input_event(event)
		await get_tree().process_frame


func _find_button(text: String) -> Button:
	for node: Node in get_tree().root.find_children("*", "Button", true, false):
		var button: Button = node as Button
		if button.is_visible_in_tree() and not button.disabled and button.text.contains(text):
			return button
	return null


func _click_button(text: String) -> bool:
	var button: Button = _find_button(text)
	if button == null:
		return false
	await _click(button.get_global_rect().get_center())
	return true
