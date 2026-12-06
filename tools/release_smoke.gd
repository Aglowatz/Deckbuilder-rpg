extends Node
## Playtest release smoke (windowed, injected input): title with the version, New Game goes straight to the starting area (no character screen),
## F8 opens the feedback form and writes a report with a screenshot, the pause menu shows the version, and a manual save loads back.
##   Godot --path . res://tools/release_smoke.tscn        (run alone, windowed)

var driver: UiDriver
var _failures: PackedStringArray = []
const TMP: String = "user://release_smoke"


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	Session.save_enabled = false
	SaveSlots.dir = "%s/saves/" % TMP
	FeedbackReport.base = "%s/feedback" % TMP
	FeedbackForm.open_after_send = false
	driver = UiDriver.new(get_tree())
	var version: String = FeedbackReport.version()
	SceneManager.show_loading_screens = false
	# The smoke node must outlive scene changes: it is no longer the current scene.
	get_tree().current_scene = null
	SceneManager.go_to_title()
	await driver.seconds(2.5)
	var title: Node = get_tree().current_scene
	var label: Label = title.find_child("FooterLabel", true, false) as Label
	_check(label != null and label.text.contains(version), "title shows the version (%s)" % (label.text if label != null else "no label"))
	_check(get_tree().current_scene.scene_file_path == "res://scenes/title.tscn", "the game opens at the title screen")
	_check(driver.find_button("New Game") != null, "New Game button exists")
	await driver.click_button("New Game")
	await driver.seconds(0.8)
	# Oct 23: New Game picks one of three campaign slots first (a used one asks; with saving off nothing is deleted).
	if driver.find_button("Start here") != null:
		await driver.click_button("Start here")
	elif driver.find_button("Start over here") != null:
		await driver.click_button("Start over here")
		await driver.seconds(0.5)
		await driver.click_button("Start Over")
	await driver.seconds(3.0)
	var scene: Node = get_tree().current_scene
	_check(scene is StartingAreaScene, "New Game lands in the starting area with no character screen (%s)" % scene.name)
	# feedback form
	await driver.tap_key(KEY_F8)
	await driver.frames(40)
	var form: FeedbackForm = get_tree().root.find_child("FeedbackForm", true, false) as FeedbackForm
	_check(form != null, "F8 opens the feedback form")
	if form != null:
		(form.find_child("Notes", true, false) as TextEdit).text = "release smoke note"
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
		await driver.frames(5)
		_check(not get_tree().paused, "closing the form resumes the game")
	# pause menu
	# Dec 5 night: as in the exported smoke since Nov 11 - Esc closes the top pop-up or advances the opening conversation first, so tap
	# until the pause menu itself shows (at most 6 taps).
	var pause: Label = null
	var taps: int = 0
	while taps < 6 and (pause == null or not pause.is_visible_in_tree()):
		await driver.tap_key(KEY_ESCAPE)
		await driver.frames(40)
		taps += 1
		pause = get_tree().root.find_child("VersionLabel", true, false) as Label
	_check(pause != null and pause.is_visible_in_tree() and pause.text.contains(version), "pause menu shows the version")
	_check(driver.find_button("Report a Bug (F8)") != null, "pause menu has Report a Bug")
	_check(driver.find_button("Open bug report folder") != null, "pause menu has Open bug report folder")
	await driver.tap_key(KEY_ESCAPE)
	await driver.frames(30)
	# Oct 20: the Dev Menu (F10) - this smoke runs a debug build, so it exists, opens, pauses, closes (the exported smoke checks it is gone)
	var dev: DevMenu = get_tree().root.find_child("DevMenu", true, false) as DevMenu
	_check(dev != null, "debug build: the Dev Menu is installed")
	await driver.tap_key(KEY_F10)
	await driver.frames(20)
	_check(dev != null and dev.is_open() and get_tree().paused, "F10 opens the Dev Menu and pauses the world")
	await driver.tap_key(KEY_F10)
	await driver.frames(20)
	_check(dev != null and not dev.is_open() and not get_tree().paused, "F10 closes it again")
	# save and load round trip (a slot in a throwaway folder)
	Session.ensure_game()
	var gold: int = Session.gold
	_check(Session.save_to_slot(2, "release smoke"), "manual save to slot 2")
	Session.gold = gold + 777
	_check(Session.load_from_slot(2), "load slot 2")
	_check(Session.gold == gold, "loaded gold is back to %d (got %d)" % [gold, Session.gold])
	_finish()


func _check(ok: bool, what: String) -> void:
	if ok:
		print("release_smoke: ok    %s" % what)
	else:
		_failures.append(what)
		print("release_smoke: FAIL  %s" % what)
		push_error("release_smoke: %s" % what)


func _finish() -> void:
	var abs_dir: String = ProjectSettings.globalize_path(TMP)
	if DirAccess.dir_exists_absolute(abs_dir):
		OS.move_to_trash(abs_dir)
	if _failures.is_empty():
		print("release_smoke: PASSED")
		get_tree().quit(0)
	else:
		print("release_smoke: FAILED - %d checks" % _failures.size())
		get_tree().quit(1)
