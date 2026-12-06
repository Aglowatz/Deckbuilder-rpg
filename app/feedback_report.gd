class_name FeedbackReport
extends RefCounted
## The bug report (F8, "Report a Bug" in the pause menu and on the title screen). Dec 5 night (Part D1): one report is ONE ZIP in
## a folder a tester can find - Documents/The Wayward Path/Bug Reports/ - holding the note, the version and build date, the logs,
## a screenshot taken before the menu opened, a copy of the current save slot and basic system info (OS, GPU, screen size, settings;
## nothing personal: no user name, no computer name, and the user's home folder is cut out of every path in the texts).
## Nothing is sent anywhere: the tester sends the one file. It costs nothing when unused (no node, no per-frame work; the screenshot
## is read back only when the form or the pause menu opens).
##
## Before Dec 5 a report was a folder under user://feedback/ (report.json, screenshot.png, game.log, the save); the same files are
## now the zip's entries.

## Where reports go when set (a static var so tests and smoke runs can redirect it); "" = the Documents folder (see `reports_dir`).
static var base: String = ""
const GAME_FOLDER: String = "The Wayward Path"
const REPORTS_FOLDER: String = "Bug Reports"
## Where a test run's reports go (never the tester's Documents).
const TEST_DIR: String = "user://test_saves/bug_reports"
## Where reports go when the Documents folder cannot be used.
const FALLBACK_DIR: String = "user://bug_reports"
const LOG_PATH: String = "user://logs/godot.log"
const MAX_NOTES: int = 4000
## Written by tools/export_windows.sh at each export: [build] date="2026-12-05 23:10".
const BUILD_INFO: String = "res://data/build/build_info.cfg"
## The names of a report's entries.
const ENTRY_NOTE: String = "note.txt"
const ENTRY_REPORT: String = "report.json"
const ENTRY_SYSTEM: String = "system.txt"
const ENTRY_SCREENSHOT: String = "screenshot.png"
const ENTRY_LOG: String = "game.log"
const SAVE_FOLDER: String = "save/"


## The version string shown in menus and reports.
static func version() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "0.0.0"))


## When this build was made: the export's stamp; without one (a run from the editor) the game file's own date, else "unknown".
static func build_date() -> String:
	if FileAccess.file_exists(BUILD_INFO):
		var info: ConfigFile = ConfigFile.new()
		if info.load(BUILD_INFO) == OK and not str(info.get_value("build", "date", "")).is_empty():
			return str(info.get_value("build", "date", ""))
	if OS.has_feature("editor"):
		return "not exported (run from the project)"
	var modified: int = FileAccess.get_modified_time(OS.get_executable_path())
	return "%s (the game file's date)" % SaveSlots.format_date(modified) if modified > 0 else "unknown"


## The folder reports are written to, as a real path on disk (it is created when missing): `base` when a tool set it, a folder
## under user://test_saves/ in a test run, otherwise Documents/The Wayward Path/Bug Reports (user://bug_reports when Windows gives
## no Documents folder or it cannot be written).
static func reports_dir() -> String:
	var wanted: String = ""
	if not base.is_empty():
		wanted = ProjectSettings.globalize_path(base)
	elif SaveGuard.test_mode():
		wanted = ProjectSettings.globalize_path(TEST_DIR)
	else:
		var documents: String = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
		if not documents.is_empty() and DirAccess.dir_exists_absolute(documents):
			wanted = documents.path_join(GAME_FOLDER).path_join(REPORTS_FOLDER)
	if not wanted.is_empty() and DirAccess.make_dir_recursive_absolute(wanted) == OK:
		return wanted
	var fallback: String = ProjectSettings.globalize_path(FALLBACK_DIR)
	DirAccess.make_dir_recursive_absolute(fallback)
	return fallback


## The same folder (the older name, kept for the pause menu and the tools).
static func folder_path() -> String:
	return reports_dir()


## Opens the report folder in the system file browser.
static func open_folder() -> void:
	OS.shell_open(reports_dir())


## What the game knows about itself right now (also safe on the title screen, with no hero yet).
static func game_state() -> Dictionary:
	var state: Dictionary = {
		"version": version(),
		"build_date": build_date(),
		"save_format": Session.SAVE_FORMAT,
		"os": OS.get_name(),
		"godot": Engine.get_version_info().get("string", ""),
		"debug_build": OS.is_debug_build(),
		"gpu": RenderingServer.get_video_adapter_name(),
		"renderer": "%s / %s" % [RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_current_rendering_method()],
		"graphics": Settings.summary(),
		"safe_mode": GameLog.safe_mode_reason,
		"previous_launch_ended": GameLog.previous_stage,
		"window": str(DisplayServer.window_get_size()),
		"area": SceneManager.current_area,
		"has_hero": Session.has_profile(),
	}
	if Session.has_profile():
		state["session"] = Session.slot_meta()
		state["location_name"] = Session.location_name()
		state["campaign_slot"] = CampaignSlots.active  # Oct 23: which of the three campaigns (its saves are the ones copied below)
		state["quest"] = current_quest()
		# Daytime Oct 19: what a balance report needs at a glance (the save copy has the rest).
		state["path"] = Affinity.display_name(Session.profile.primary_affinity)
		state["deck_size"] = Session.deck.size() if Session.deck != null else 0
		state["duels_won"] = Session.counter("duels_won")
		state["zones_freed"] = ZoneCompletion.count(Session.flags)
	return state


## Basic system info, nothing personal: the OS, the processor, the memory, the graphics card and driver, the screen and window
## sizes, and the settings in one line. No user name, no computer name, no path.
static func system_info() -> Dictionary:
	var memory: Dictionary = OS.get_memory_info()
	var screen: int = DisplayServer.window_get_current_screen()
	return {
		"os": "%s %s" % [OS.get_name(), OS.get_version()],
		"processor": OS.get_processor_name(),
		"processor_threads": OS.get_processor_count(),
		"memory_mb": int(int(memory.get("physical", 0)) / 1048576),
		"gpu": RenderingServer.get_video_adapter_name(),
		"gpu_vendor": RenderingServer.get_video_adapter_vendor(),
		"gpu_driver": " ".join(OS.get_video_adapter_driver_info()),
		"renderer": "%s / %s" % [RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_current_rendering_method()],
		"screen_size": "%dx%d" % [DisplayServer.screen_get_size(screen).x, DisplayServer.screen_get_size(screen).y],
		"screen_refresh_hz": int(round(DisplayServer.screen_get_refresh_rate(screen))),
		"window_size": "%dx%d" % [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y],
		"window_mode": int(DisplayServer.window_get_mode()),
		"settings": Settings.summary(),
		"safe_mode": Settings.safe_mode,
	}


## The quest the HUD tracker shows and its current step ({} with none).
static func current_quest() -> Dictionary:
	var quest: QuestData = QuestCatalog.find(Session.quest_log.tracked_id())
	if quest == null or quest.objectives.is_empty():
		return {}
	var step: Dictionary = QuestTracker.current_objective(quest, Session.quest_log, Session.unlock_state())
	return {"id": quest.id, "title": quest.title, "step": str(step.get("text", "")), "progress": "%d/%d" % [int(step.get("have", 0)), int(step.get("need", 0))]}


## The current save slot's files as they go into a report (entry name -> path on disk): the active campaign's autosave, its
## newest backup, and the settings (camera, quality and text options change what the tester sees).
static func save_files() -> Dictionary:
	var found: Dictionary = {}
	for source: String in [SaveSlots.path_for(SaveSlots.AUTOSAVE), SaveSystem.backup_path(SaveSlots.path_for(SaveSlots.AUTOSAVE)), Settings.PATH]:
		if FileAccess.file_exists(source):
			found[SAVE_FOLDER + source.get_file()] = source
	return found


## `text` with the user's home folder cut out of every path (C:\Users\<name>\... and the same with forward slashes), so a log or
## a report never names the person.
static func scrub(text: String) -> String:
	var result: String = text
	for home: String in _home_folders():
		if home.length() < 4:
			continue
		result = result.replace(home, "<home>").replace(home.replace("\\", "/"), "<home>").replace(home.replace("/", "\\"), "<home>")
	return result


static func _home_folders() -> Array[String]:
	var homes: Array[String] = []
	for variable: String in ["USERPROFILE", "HOME"]:
		var value: String = OS.get_environment(variable)
		if not value.is_empty() and not homes.has(value):
			homes.append(value)
	return homes


## Writes a report and returns the zip it went into ("" when it could not be written).
## `screenshot` may be null (headless runs); `root` is another folder to write to (tests); `when` is injectable for tests.
static func write(rating: int, notes: String, screenshot: Image, root: String = "", when: Dictionary = {}) -> String:
	var folder: String = reports_dir() if root.is_empty() else ProjectSettings.globalize_path(root)
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		return ""
	var stamp: Dictionary = when if not when.is_empty() else Time.get_datetime_dict_from_system()
	var created: String = "%04d-%02d-%02d %02d:%02d:%02d" % [stamp.year, stamp.month, stamp.day, stamp.hour, stamp.minute, stamp.second]
	var name: String = "WaywardPath-bug-report_v%s_%04d-%02d-%02d_%02d-%02d-%02d" % [version(), stamp.year, stamp.month, stamp.day, stamp.hour, stamp.minute, stamp.second]
	var path: String = "%s/%s.zip" % [folder, name]
	var suffix: int = 2
	while FileAccess.file_exists(path):
		path = "%s/%s_%d.zip" % [folder, name, suffix]
		suffix += 1
	# the save as it is now (in a test run the save system writes under user://test_saves/)
	if Session.has_profile():
		Session.save_game()
	var note: String = notes.substr(0, MAX_NOTES)
	var has_picture: bool = screenshot != null and not screenshot.is_empty()
	var report: Dictionary = {
		"rating": clampi(rating, 0, 5),
		"notes": note,
		"created": created,
		"version": version(),
		"build_date": build_date(),
		"state": game_state(),
		"system": system_info(),
		"has_screenshot": has_picture,
	}
	var zip: ZIPPacker = ZIPPacker.new()
	if zip.open(path) != OK:
		return ""
	var ok: bool = _add_text(zip, ENTRY_NOTE, _note_text(note, clampi(rating, 0, 5), created))
	ok = _add_text(zip, ENTRY_REPORT, scrub(JSON.stringify(report, "\t"))) and ok
	ok = _add_text(zip, ENTRY_SYSTEM, _system_text(created)) and ok
	if has_picture:
		ok = _add_bytes(zip, ENTRY_SCREENSHOT, screenshot.save_png_to_buffer()) and ok
	_add_log(zip, LOG_PATH, ENTRY_LOG)
	# Overnight Oct 20: the game's own log (this run and the one before) and the boot stages.
	_add_log(zip, "%s/%s.log" % [GameLog.DIR, GameLog.FILE_NAME], "wayward.log")
	_add_log(zip, "%s/%s.1.log" % [GameLog.DIR, GameLog.FILE_NAME], "wayward_previous_run.log")
	_add_log(zip, BootGuard.path, "boot_state.cfg")
	var saves: Dictionary = save_files()
	for entry: Variant in saves.keys():
		_add_bytes(zip, str(entry), FileAccess.get_file_as_bytes(str(saves[entry])))
	zip.close()
	if not ok:
		DirAccess.remove_absolute(path)
		return ""
	return path


static func _note_text(note: String, rating: int, created: String) -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("The Wayward Path - bug report")
	lines.append("Version %s, built %s" % [version(), build_date()])
	lines.append("Written %s" % created)
	if rating > 0:
		lines.append("Rating: %d of 5" % rating)
	lines.append("")
	lines.append(note if not note.strip_edges().is_empty() else "(no note was written)")
	return "\r\n".join(lines) + "\r\n"


static func _system_text(created: String) -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("The Wayward Path %s, built %s" % [version(), build_date()])
	lines.append("Report written %s" % created)
	var info: Dictionary = system_info()
	for key: Variant in info.keys():
		lines.append("%s: %s" % [str(key), str(info[key])])
	return scrub("\r\n".join(lines) + "\r\n")


static func _add_text(zip: ZIPPacker, entry: String, text: String) -> bool:
	return _add_bytes(zip, entry, text.to_utf8_buffer())


static func _add_bytes(zip: ZIPPacker, entry: String, bytes: PackedByteArray) -> bool:
	if zip.start_file(entry) != OK:
		return false
	var written: bool = zip.write_file(bytes) == OK
	zip.close_file()
	return written


## A log goes in as text with the home folder cut out of its paths; a missing log is simply left out.
static func _add_log(zip: ZIPPacker, source_path: String, entry: String) -> void:
	if not FileAccess.file_exists(source_path):
		return
	var source: FileAccess = FileAccess.open(source_path, FileAccess.READ)
	if source == null:
		return
	var text: String = source.get_as_text()
	source.close()
	_add_text(zip, entry, scrub(text))


## The entry names of a report zip ([] when it cannot be opened). For the tests and the smokes.
static func entries(zip_path: String) -> PackedStringArray:
	var reader: ZIPReader = ZIPReader.new()
	if reader.open(zip_path) != OK:
		return PackedStringArray()
	var files: PackedStringArray = reader.get_files()
	reader.close()
	return files


## One entry of a report zip as text ("" when missing).
static func entry_text(zip_path: String, entry: String) -> String:
	return entry_bytes(zip_path, entry).get_string_from_utf8()


static func entry_bytes(zip_path: String, entry: String) -> PackedByteArray:
	var reader: ZIPReader = ZIPReader.new()
	if reader.open(zip_path) != OK:
		return PackedByteArray()
	var bytes: PackedByteArray = reader.read_file(entry) if reader.file_exists(entry) else PackedByteArray()
	reader.close()
	return bytes
