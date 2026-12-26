class_name SaveSystem
extends RefCounted
## JSON save/load. The save holds only plain data (ids and numbers); the Session turns ids back
## into cards through the content deck.
##
## Dec 5 night (Part D5): every save file keeps THREE rolling backups beside it (`<path>.bak` the newest, then `.bak2`, `.bak3`).
## Each write moves the save it replaces into the backups and drops the oldest. A file that fails to load falls back to its newest
## good backup (`last_fallback` says so, for the notice), and `restore` puts a chosen backup back as the save.

## The autosave (see SaveSlots). The pre-slots single save lived at user://save.json and is migrated into slot 1.
const PATH: String = "user://saves/autosave.json"
const VERSION: int = 1
## How many backups a save file keeps.
const BACKUP_COUNT: int = 3
## The autosave is written every few moments, so three plain rolling backups of it would all be less than a minute old. Its two
## older backups are therefore kept at least this far apart (seconds): the newest is always the save before this one, the second
## is at least ten minutes older, the third at least ten minutes older again. A manual slot rolls on every save (0 there).
static var autosave_spacing: int = 600
## Set by `read` when it had to use a backup: {"path", "backup" (1..3), "saved_at" (unix)}; {} after a clean read.
static var last_fallback: Dictionary = {}
## Dec 26 (Part F.2): why the last `write` failed, in plain words for the "Save failed" notice ("" after a good write).
static var last_error: String = ""
## Tests only: the next `write` fails with this reason (a full disk cannot be staged in a test).
static var test_fail_reason: String = ""


static func exists(path: String = PATH) -> bool:
	path = SaveGuard.safe(path)
	if FileAccess.file_exists(path):
		return true
	for number: int in range(1, BACKUP_COUNT + 1):
		if FileAccess.file_exists(backup_path(path, number)):
			return true
	return false


## Overnight Oct 18, Part 3: crash-safe. The new save is written to `<path>.tmp` first and read back; only a complete file replaces the
## old one, and the save it replaces is kept as a backup (what `read` falls back to when the main file is missing or corrupted).
static func write(data: Dictionary, path: String = PATH) -> bool:
	# Overnight Nov 16 (Part 3.1): in a test run a path into the player's save folder is redirected under user://test_saves/ (SaveGuard)
	path = SaveGuard.safe(path)
	last_error = ""
	if not test_fail_reason.is_empty():
		last_error = test_fail_reason
		test_fail_reason = ""
		return false
	if SaveGuard.test_mode() and SaveGuard.is_protected(path):
		push_error("SaveSystem: a test run tried to write the player's file %s" % path)
		last_error = "a test run may not write your saves"
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var temp: String = path + ".tmp"
	var file: FileAccess = FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		push_warning("SaveSystem: cannot write %s" % temp)
		last_error = "the save folder cannot be written to (%s)" % error_string(FileAccess.get_open_error()).to_lower()
		return false
	var payload: Dictionary = data.duplicate()
	payload["version"] = VERSION
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	if _parse(temp).is_empty():
		push_warning("SaveSystem: the new save %s did not read back; the old one is kept" % temp)
		DirAccess.remove_absolute(temp)
		last_error = "the new save did not read back from the disk (it may be full); your old save is kept"
		return false
	if FileAccess.file_exists(path):
		if _parse(path).is_empty():
			DirAccess.remove_absolute(path)  # a damaged file never replaces a good backup
		else:
			_roll_backups(path)
	var renamed: Error = DirAccess.rename_absolute(temp, path)
	if renamed != OK:
		last_error = "the save file could not be replaced (%s)" % error_string(renamed).to_lower()
	return renamed == OK


## Moves the save at `path` (a good file) into the backups: it becomes `.bak`; what was `.bak` moves to `.bak2` and that to `.bak3`
## (the oldest is dropped). For the autosave the older two only take a new file when it is `autosave_spacing` newer than the one
## they hold (see the note there); otherwise the old `.bak` is simply replaced, as before Dec 5.
static func _roll_backups(path: String) -> void:
	var newest: String = backup_path(path, 1)
	if FileAccess.file_exists(newest):
		var second: String = backup_path(path, 2)
		var spacing: int = autosave_spacing if is_autosave(path) else 0
		var keep_older: bool = spacing <= 0 or not FileAccess.file_exists(second) \
				or int(FileAccess.get_modified_time(newest)) - int(FileAccess.get_modified_time(second)) >= spacing
		if keep_older and not _parse(newest).is_empty():
			for number: int in range(BACKUP_COUNT, 1, -1):
				var from: String = backup_path(path, number - 1)
				var to: String = backup_path(path, number)
				if FileAccess.file_exists(from):
					if FileAccess.file_exists(to):
						DirAccess.remove_absolute(to)
					DirAccess.rename_absolute(from, to)
		else:
			DirAccess.remove_absolute(newest)
	DirAccess.rename_absolute(path, newest)


## True for an autosave file (every campaign's `autosave.json`).
static func is_autosave(path: String) -> bool:
	return path.get_file() == "autosave.json"


## Where a backup of `path` is kept: 1 is the newest (`.bak`, the name it always had), then `.bak2`, `.bak3`.
static func backup_path(path: String = PATH, number: int = 1) -> String:
	return path + ".bak" if number <= 1 else "%s.bak%d" % [path, number]


## The good backups of `path`, newest first: [{"backup" (1..3), "path", "saved_at" (unix), "data" (the save)}]. A damaged or
## missing backup is left out.
static func backups(path: String = PATH) -> Array[Dictionary]:
	path = SaveGuard.safe(path)
	var found: Array[Dictionary] = []
	for number: int in range(1, BACKUP_COUNT + 1):
		var file: String = backup_path(path, number)
		var data: Dictionary = _parse(file)
		if data.is_empty():
			continue
		found.append({"backup": number, "path": file, "saved_at": saved_time(data, file), "data": data})
	return found


## When a save was made (unix): its own `meta.saved_at`, else the file's date.
static func saved_time(data: Dictionary, file: String) -> int:
	var meta: Dictionary = data.get("meta", {}) as Dictionary if data.get("meta", {}) is Dictionary else {}
	var stamp: int = int(meta.get("saved_at", 0))
	return stamp if stamp > 0 else int(FileAccess.get_modified_time(file))


## Puts backup `number` back as the save at `path`. The save it replaces (when it is a good file) becomes the newest backup, so a
## restore can itself be undone. False when that backup is missing or damaged.
static func restore(path: String, number: int) -> bool:
	path = SaveGuard.safe(path)
	var data: Dictionary = _parse(backup_path(path, number))
	if data.is_empty():
		return false
	return write(data, path)


## Returns the saved dictionary, or an empty one when there is no (valid) save. A missing or corrupted file falls back to its
## newest good backup; `last_fallback` then says which one.
static func read(path: String = PATH) -> Dictionary:
	path = SaveGuard.safe(path)
	last_fallback = {}
	var data: Dictionary = _parse(path)
	if not data.is_empty():
		return data
	for entry: Dictionary in backups(path):
		last_fallback = {"path": path, "backup": int(entry["backup"]), "saved_at": int(entry["saved_at"])}
		print("SaveSystem: %s is missing or damaged; loaded its backup %d" % [path, int(entry["backup"])])
		return entry["data"] as Dictionary
	return {}


## True when the file at `path` itself cannot be read but a backup can (the load screen says so on that row).
static func is_damaged(path: String) -> bool:
	path = SaveGuard.safe(path)
	return _parse(path).is_empty() and not backups(path).is_empty()


static func _parse(path: String) -> Dictionary:
	path = SaveGuard.safe(path)
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	# JSON.new().parse fails quietly on a damaged file (JSON.parse_string logs an engine error).
	var json: JSON = JSON.new()
	if json.parse(file.get_as_text()) != OK:
		return {}
	if json.data is Dictionary:
		return json.data as Dictionary
	return {}


static func delete(path: String = PATH) -> void:
	path = SaveGuard.safe(path)
	var files: Array[String] = [path, path + ".tmp"]
	for number: int in range(1, BACKUP_COUNT + 1):
		files.append(backup_path(path, number))
	for each: String in files:
		if FileAccess.file_exists(each):
			DirAccess.remove_absolute(each)
