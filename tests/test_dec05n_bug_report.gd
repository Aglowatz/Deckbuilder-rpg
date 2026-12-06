extends GutTest
## Dec 5 night, Part D1: the "Report a Bug" button for playtesters. One report is one zip in a clear folder
## (Documents/The Wayward Path/Bug Reports/; under user://test_saves/ in a test run) holding the note, the version and build date,
## the log, the screenshot taken before the menu opened, a copy of the current save slot and basic system info with nothing
## personal. The form then shows where the file is with a button that opens the folder. Nothing is sent anywhere and nothing runs
## while it is unused. The pause menu and the title screen both offer it and both show the version.

const TMP: String = "user://test_bug_reports"
const WHEN: Dictionary = {"year": 2026, "month": 12, "day": 5, "hour": 23, "minute": 4, "second": 9}

var _old_base: String


func before_each() -> void:
	_old_base = FeedbackReport.base
	Session.save_enabled = false
	Session.new_game()


func after_each() -> void:
	FeedbackReport.base = _old_base
	for folder: String in [TMP, FeedbackReport.TEST_DIR]:
		var real: String = ProjectSettings.globalize_path(folder)
		if DirAccess.dir_exists_absolute(real):
			for file: String in DirAccess.get_files_at(real):
				DirAccess.remove_absolute("%s/%s" % [real, file])
			DirAccess.remove_absolute(real)
	var form: Node = get_tree().root.get_node_or_null(^"FeedbackForm")
	if form != null:
		(form as FeedbackForm).close()
	get_tree().paused = false


func _picture() -> Image:
	var image: Image = Image.create(32, 18, false, Image.FORMAT_RGB8)
	image.fill(Color(0.2, 0.5, 0.3))
	return image


func test_a_report_is_one_zip_with_everything_in_it() -> void:
	Session.ensure_game(Affinity.Type.GOURMAND)
	# the current save slot (the save guard keeps a test run's saves under user://test_saves/)
	assert_true(SaveSlots.write(SaveSlots.AUTOSAVE, Session.to_dict(), null))
	var zip: String = FeedbackReport.write(0, "The pie shop sign floats.", _picture(), TMP, WHEN)
	SaveSlots.delete(SaveSlots.AUTOSAVE)
	assert_true(zip.ends_with(".zip"), "one zip: %s" % zip)
	assert_eq(zip.get_file(), "WaywardPath-bug-report_v%s_2026-12-05_23-04-09.zip" % FeedbackReport.version())
	var folder: String = ProjectSettings.globalize_path(TMP)
	assert_eq(DirAccess.get_files_at(folder).size(), 1, "one file, nothing beside it")
	assert_eq(DirAccess.get_directories_at(folder).size(), 0, "no folder is left behind")
	var entries: PackedStringArray = FeedbackReport.entries(zip)
	for wanted: String in [FeedbackReport.ENTRY_NOTE, FeedbackReport.ENTRY_REPORT, FeedbackReport.ENTRY_SYSTEM, FeedbackReport.ENTRY_SCREENSHOT]:
		assert_has(entries, wanted)
	assert_has(entries, "save/autosave.json", "a copy of the current save slot")
	var save: Variant = JSON.parse_string(FeedbackReport.entry_text(zip, "save/autosave.json"))
	assert_true(save is Dictionary and not (save as Dictionary).is_empty(), "the save copy is a whole save")
	var picture: Image = Image.new()
	assert_eq(picture.load_png_from_buffer(FeedbackReport.entry_bytes(zip, FeedbackReport.ENTRY_SCREENSHOT)), OK)
	assert_eq(Vector2i(picture.get_width(), picture.get_height()), Vector2i(32, 18), "the screenshot as it was handed in")


func test_the_note_carries_the_words_the_version_and_the_build_date() -> void:
	var zip: String = FeedbackReport.write(3, "Maren's marker points at a wall.", null, TMP, WHEN)
	var note: String = FeedbackReport.entry_text(zip, FeedbackReport.ENTRY_NOTE)
	assert_string_contains(note, "Maren's marker points at a wall.")
	assert_string_contains(note, "Version %s" % FeedbackReport.version())
	assert_string_contains(note, "built %s" % FeedbackReport.build_date())
	assert_string_contains(note, "Rating: 3 of 5")
	assert_string_contains(note, "2026-12-05 23:04:09")
	var data: Dictionary = JSON.parse_string(FeedbackReport.entry_text(zip, FeedbackReport.ENTRY_REPORT))
	assert_eq(str(data["version"]), FeedbackReport.version())
	assert_eq(str(data["build_date"]), FeedbackReport.build_date())
	assert_false(bool(data["has_screenshot"]), "a headless run has no screenshot and says so")
	assert_does_not_have(FeedbackReport.entries(zip), FeedbackReport.ENTRY_SCREENSHOT)


func test_the_note_is_optional() -> void:
	var zip: String = FeedbackReport.write(0, "", null, TMP, WHEN)
	assert_false(zip.is_empty(), "a report with no note is still written")
	assert_string_contains(FeedbackReport.entry_text(zip, FeedbackReport.ENTRY_NOTE), "(no note was written)")
	var again: String = FeedbackReport.write(0, "", null, TMP, WHEN)
	assert_ne(again, zip, "two reports in the same second never overwrite each other")
	assert_true(FileAccess.file_exists(zip) and FileAccess.file_exists(again))


func test_the_build_date_comes_from_the_exports_stamp() -> void:
	var real: String = ProjectSettings.globalize_path(FeedbackReport.BUILD_INFO)
	var had: bool = FileAccess.file_exists(real)
	var before: String = FileAccess.get_file_as_string(real) if had else ""
	if not had:
		assert_string_contains(FeedbackReport.build_date(), "not exported", "a run from the project says so")
	DirAccess.make_dir_recursive_absolute(real.get_base_dir())
	var file: FileAccess = FileAccess.open(real, FileAccess.WRITE)
	file.store_string("[build]\ndate=\"2026-12-05 23:10\"\nversion=\"1.0.0\"\n")
	file.close()
	assert_eq(FeedbackReport.build_date(), "2026-12-05 23:10")
	if had:
		file = FileAccess.open(real, FileAccess.WRITE)
		file.store_string(before)
		file.close()
	else:
		DirAccess.remove_absolute(real)
	var script: String = FileAccess.get_file_as_string("res://tools/export_windows.sh")
	assert_string_contains(script, "data/build/build_info.cfg", "the export writes the stamp")
	assert_string_contains(FileAccess.get_file_as_string("res://export_presets.cfg"), "data/build/*", "and ships it")


func test_the_system_info_is_basic_and_names_nobody() -> void:
	var info: Dictionary = FeedbackReport.system_info()
	for key: String in ["os", "gpu", "screen_size", "window_size", "settings", "processor", "memory_mb"]:
		assert_true(info.has(key), "system info has %s" % key)
	assert_string_contains(str(info["os"]), OS.get_name())
	assert_true(str(info["screen_size"]).contains("x"))
	var zip: String = FeedbackReport.write(0, "", null, TMP, WHEN)
	var text: String = FeedbackReport.entry_text(zip, FeedbackReport.ENTRY_SYSTEM)
	assert_string_contains(text, "gpu:")
	assert_string_contains(text, "screen_size:")
	assert_string_contains(text, "built %s" % FeedbackReport.build_date())
	var home: String = OS.get_environment("USERPROFILE")
	if not home.is_empty():
		for entry: String in FeedbackReport.entries(zip):
			if entry.ends_with(".txt") or entry.ends_with(".json") or entry.ends_with(".log") or entry.ends_with(".cfg"):
				var body: String = FeedbackReport.entry_text(zip, entry)
				assert_false(body.contains(home), "%s does not hold the home folder's path" % entry)
				assert_false(body.contains(home.replace("\\", "/")), "%s does not hold the home folder's path (forward slashes)" % entry)
		var computer: String = OS.get_environment("COMPUTERNAME")
		if computer.length() > 3:
			assert_false(text.to_lower().contains(computer.to_lower()), "the computer's name is not in the system info")


func test_paths_are_scrubbed_of_the_home_folder() -> void:
	var home: String = OS.get_environment("USERPROFILE")
	if home.is_empty():
		pass_test("no USERPROFILE on this machine")
		return
	var line: String = "opened %s\\AppData\\Roaming\\Deckbuilder-RPG\\logs\\wayward.log and %s/Documents/x" % [home, home.replace("\\", "/")]
	var clean: String = FeedbackReport.scrub(line)
	assert_false(clean.contains(home))
	assert_false(clean.contains(home.replace("\\", "/")))
	assert_string_contains(clean, "<home>\\AppData\\Roaming\\Deckbuilder-RPG\\logs\\wayward.log", "the rest of the path stays readable")


func test_reports_go_to_a_clear_folder_and_never_to_documents_in_a_test_run() -> void:
	assert_eq(FeedbackReport.GAME_FOLDER, "The Wayward Path")
	assert_eq(FeedbackReport.REPORTS_FOLDER, "Bug Reports")
	FeedbackReport.base = ""
	assert_true(SaveGuard.test_mode())
	var folder: String = FeedbackReport.reports_dir().replace("\\", "/")
	assert_eq(folder, ProjectSettings.globalize_path(FeedbackReport.TEST_DIR).replace("\\", "/"), "a test run writes under user://test_saves/")
	var documents: String = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS).replace("\\", "/")
	if not documents.is_empty():
		assert_false(folder.begins_with(documents), "never the tester's Documents in a test run")
	assert_true(DirAccess.dir_exists_absolute(folder), "the folder is made when asked for")
	FeedbackReport.base = TMP
	assert_eq(FeedbackReport.reports_dir().replace("\\", "/"), ProjectSettings.globalize_path(TMP).replace("\\", "/"), "a tool can point it elsewhere")


func test_nothing_is_sent_and_nothing_runs_while_unused() -> void:
	for path: String in ["res://app/feedback_report.gd", "res://ui/screens/feedback_form.gd"]:
		var code: String = FileAccess.get_file_as_string(path)
		for network: String in ["HTTPRequest", "HTTPClient", "StreamPeer", "WebSocket", "ENetConnection", "http://", "https://"]:
			assert_false(code.contains(network), "%s holds no %s" % [path, network])
	var report: String = FileAccess.get_file_as_string("res://app/feedback_report.gd")
	assert_false(report.contains("func _process") or report.contains("func _physics_process"), "the report code has no per-frame work")
	assert_true(report.contains("extends RefCounted"), "it is not a node: nothing of it exists until F8 is pressed")
	assert_null(get_tree().root.get_node_or_null(^"FeedbackForm"), "no form exists until it is opened")
	assert_false(FeedbackForm.open_after_send, "the folder is not thrown open by itself")


func test_the_form_saves_and_then_shows_where_the_file_is() -> void:
	FeedbackReport.base = TMP
	var before: Image = _picture()
	var form: FeedbackForm = FeedbackForm.open(self, before)
	assert_not_null(form)
	await wait_frames(3)
	assert_true(get_tree().paused, "the game waits while the form is open")
	assert_null(FeedbackForm.open(self), "one form at a time")
	var about: Label = form.find_child("About", true, false) as Label
	assert_string_contains(about.text, "Nothing is sent over the internet")
	var notes: TextEdit = form.find_child("Notes", true, false) as TextEdit
	assert_string_contains(notes.placeholder_text, "optional")
	notes.text = "Written in the form."
	var folder_button: Button = form.find_child("OpenFolderButton", true, false) as Button
	assert_not_null(folder_button, "a button opens the folder")
	var path: String = form.submit()
	assert_true(path.ends_with(".zip") and FileAccess.file_exists(path))
	assert_eq(form.saved_path, path)
	var status: Label = form.find_child("Status", true, false) as Label
	assert_string_contains(status.text, path, "the form shows where the file is")
	assert_string_contains(FeedbackReport.entry_text(path, FeedbackReport.ENTRY_NOTE), "Written in the form.")
	var shot: Image = Image.new()
	shot.load_png_from_buffer(FeedbackReport.entry_bytes(path, FeedbackReport.ENTRY_SCREENSHOT))
	assert_eq(Vector2i(shot.get_width(), shot.get_height()), Vector2i(32, 18), "the screenshot is the one taken before the menu opened")
	assert_eq(form.submit(), "", "a second press writes no second file")
	assert_eq(DirAccess.get_files_at(ProjectSettings.globalize_path(TMP)).size(), 1)
	form.close()
	await wait_frames(2)
	assert_false(get_tree().paused, "closing the form resumes the game")


func test_the_pause_menu_offers_it_and_shows_the_version() -> void:
	var menu: PauseMenu = PauseMenu.new()
	add_child_autofree(menu)
	await get_tree().process_frame
	menu.toggle()
	await wait_frames(2)
	var button: Button = menu.find_child("FeedbackButton", true, false) as Button
	assert_not_null(button)
	assert_string_contains(button.text, "Report a Bug")
	assert_not_null(menu.find_child("OpenFeedbackFolderButton", true, false))
	var version: Label = menu.find_child("VersionLabel", true, false) as Label
	assert_not_null(version)
	assert_string_contains(version.text, "v%s" % FeedbackReport.version())
	assert_true(menu.has_method("snapshot"), "the menu hands its screenshot (taken before it opened) to the report")
	menu.toggle()
	get_tree().paused = false


func test_the_title_screen_offers_it_and_shows_the_version() -> void:
	var title: TitleScreen = TitleScreen.new()
	title.screenshot_prepare({"postgame": "false"})
	add_child_autofree(title)
	await wait_frames(2)
	var button: Button = title.find_child("ReportBugButton", true, false) as Button
	assert_not_null(button, "the title screen has a Report a Bug button")
	assert_eq(button.text, "Report a Bug")
	var shown: bool = false
	for name: String in ["VersionLabel", "FooterLabel"]:
		var label: Label = title.find_child(name, true, false) as Label
		if label != null and label.is_inside_tree() and label.text.contains("v%s" % FeedbackReport.version()):
			shown = true
	assert_true(shown, "the version number is on the title screen")


func test_f8_is_the_hotkey() -> void:
	var code: String = FileAccess.get_file_as_string("res://app/scene_manager.gd")
	assert_string_contains(code, "key.keycode == KEY_F8")
	assert_string_contains(code, "open_feedback()")
	assert_string_contains(code, "_pause_menu.snapshot()", "from the pause menu the screenshot is the one from before the menu")
