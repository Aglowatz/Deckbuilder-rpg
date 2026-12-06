class_name SaveSlots
extends RefCounted
## Brief 16, Group E: manual save slots and the autosave. Slot 0 is the autosave (written by `Session.save_game()` all the time), slots 1..SLOT_COUNT are
## manual saves made from the pause menu. Each slot is `<dir>/slot_N.json` (the whole campaign plus a `meta` block: name, date, playtime, level, location,
## gold) with an optional `slot_N.png` screenshot thumbnail. The old single save (`user://save.json`) is moved into slot 1 the first time the game starts.

const SLOT_COUNT: int = 5
const AUTOSAVE: int = 0
const LEGACY_PATH: String = "user://save.json"
const THUMB_SIZE: Vector2i = Vector2i(320, 180)

## The folder the slots live in (tests point it somewhere else).
static var dir: String = "user://saves/"


static func path_for(slot: int) -> String:
	return SaveGuard.safe(dir.path_join("autosave.json" if slot == AUTOSAVE else "slot_%d.json" % slot))


static func thumb_path(slot: int) -> String:
	return SaveGuard.safe(dir.path_join("autosave.png" if slot == AUTOSAVE else "slot_%d.png" % slot))


static func is_valid_slot(slot: int) -> bool:
	return slot >= AUTOSAVE and slot <= SLOT_COUNT


static func exists(slot: int) -> bool:
	return SaveSystem.exists(path_for(slot))


static func slot_label(slot: int) -> String:
	return "Autosave" if slot == AUTOSAVE else "Slot %d" % slot


## What the slot list shows: {} for an empty slot, else {slot, name, saved_at (unix), playtime (seconds), level, location, gold, thumbnail (bool), compatible (bool), postgame (bool)}.
static func info(slot: int) -> Dictionary:
	if not exists(slot):
		return {}
	var data: Dictionary = SaveSystem.read(path_for(slot))
	if data.is_empty():
		return {}
	# Dec 5 night (Part D5): a slot whose own file is damaged shows its newest good backup, and says so
	var damaged: bool = not SaveSystem.last_fallback.is_empty()
	var found: Dictionary = describe(slot, data, SaveSystem.backup_path(path_for(slot), int(SaveSystem.last_fallback.get("backup", 1))) if damaged else path_for(slot))
	found["damaged"] = damaged
	if damaged:
		found["saved_at"] = int(SaveSystem.last_fallback.get("saved_at", found["saved_at"]))
	found["thumbnail"] = FileAccess.file_exists(thumb_path(slot))
	return found


## What a save says about itself (the slot list's fields), for the save in a slot or one of its backups.
static func describe(slot: int, data: Dictionary, file: String) -> Dictionary:
	var meta: Dictionary = data.get("meta", {}) as Dictionary
	return {
		"slot": slot,
		"name": str(meta.get("name", "")) if not str(meta.get("name", "")).is_empty() else slot_label(slot),
		"saved_at": int(meta["saved_at"]) if meta.has("saved_at") else (int(FileAccess.get_modified_time(file)) if FileAccess.file_exists(file) else 0),
		"playtime": float(meta.get("playtime", data.get("playtime", 0.0))),
		"level": int(meta.get("level", data.get("level", 1))),
		"location": str(meta.get("location", "Unknown")),
		"scene": str(meta.get("scene", "town")),
		"gold": int(meta.get("gold", data.get("gold", 0))),
		"postgame": bool(data.get("postgame", false)),
		"thumbnail": false,
		"compatible": int(data.get("save_format", 1)) == Session.SAVE_FORMAT,
	}


## Dec 5 night (Part D5): the good backups of a slot, newest first, each described like a slot (plus "backup": 1..3). A backup
## from an older version of the game is listed too ("compatible" false) and cannot be restored.
static func backups(slot: int) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if not is_valid_slot(slot):
		return found
	for entry: Dictionary in SaveSystem.backups(path_for(slot)):
		var row: Dictionary = describe(slot, entry["data"] as Dictionary, str(entry["path"]))
		row["backup"] = int(entry["backup"])
		found.append(row)
	return found


## Puts backup `number` (1 = the newest) back as the slot's save. The save it replaces becomes the newest backup. False when
## that backup is missing, damaged or from an older version of the game.
static func restore(slot: int, number: int) -> bool:
	for row: Dictionary in backups(slot):
		if int(row["backup"]) == number:
			return bool(row["compatible"]) and SaveSystem.restore(path_for(slot), number)
	return false


## One backup in words, for the list and the confirm box: "2026-12-05 21:14  |  Playtime 3h 02m  |  Level 9  |  Crosspath  |  240 gold".
static func backup_line(row: Dictionary) -> String:
	return "%s  |  Playtime %s  |  Level %d  |  %s  |  %d gold" % [format_date(int(row["saved_at"])), format_playtime(float(row["playtime"])), int(row["level"]), str(row["location"]), int(row["gold"])]


static func load_data(slot: int) -> Dictionary:
	return SaveSystem.read(path_for(slot))


## Writes `data` (a `Session.to_dict()`) to the slot with its thumbnail (an Image or null).
static func write(slot: int, data: Dictionary, thumbnail: Image) -> bool:
	if not is_valid_slot(slot):
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path_for(slot).get_base_dir()))
	if not SaveSystem.write(data, path_for(slot)):
		return false
	if thumbnail != null:
		var small: Image = thumbnail.duplicate() as Image
		small.resize(THUMB_SIZE.x, THUMB_SIZE.y, Image.INTERPOLATE_BILINEAR)
		small.save_png(ProjectSettings.globalize_path(thumb_path(slot)))
	return true


static func delete(slot: int) -> void:
	SaveSystem.delete(path_for(slot))
	SaveSystem.delete(thumb_path(slot))


static func thumbnail(slot: int) -> Texture2D:
	var path: String = thumb_path(slot)
	if not FileAccess.file_exists(path):
		return null
	var image: Image = Image.load_from_file(path)
	return ImageTexture.create_from_image(image) if image != null else null


## The slot (autosave included) saved most recently, or -1 when there are no saves.
static func latest_slot() -> int:
	var best: int = -1
	var best_time: int = -1
	for slot: int in range(AUTOSAVE, SLOT_COUNT + 1):
		var found: Dictionary = info(slot)
		if found.is_empty() or not bool(found["compatible"]):
			continue
		if int(found["saved_at"]) > best_time:
			best_time = int(found["saved_at"])
			best = slot
	return best


static func any_save() -> bool:
	return latest_slot() >= 0


## Moves the old single save into slot 1 (and keeps it as the autosave so Continue still works). Nothing is lost: the old file is renamed `save.json.migrated`.
## Returns true when a save was migrated.
static func migrate_legacy() -> bool:
	var legacy: String = SaveGuard.safe(LEGACY_PATH)  # a test run never renames the player's old save
	if not FileAccess.file_exists(legacy):
		return false
	var data: Dictionary = SaveSystem.read(legacy)
	if data.is_empty():
		return false
	if not exists(1):
		var migrated: Dictionary = data.duplicate(true)
		var meta: Dictionary = (migrated.get("meta", {}) as Dictionary).duplicate()
		meta["name"] = "Earlier save"
		meta["saved_at"] = FileAccess.get_modified_time(legacy)
		meta["level"] = int(data.get("level", 1))
		meta["gold"] = int(data.get("gold", 0))
		if not meta.has("location"):
			meta["location"] = "Unknown"
		migrated["meta"] = meta
		write(1, migrated, null)
	if not exists(AUTOSAVE):
		write(AUTOSAVE, data, null)
	var backup: String = legacy + ".migrated"
	if FileAccess.file_exists(backup):
		DirAccess.remove_absolute(backup)
	DirAccess.rename_absolute(legacy, backup)
	return true


static func format_playtime(seconds: float) -> String:
	var total: int = int(seconds)
	var hours: int = total / 3600
	var minutes: int = (total % 3600) / 60
	return "%dh %02dm" % [hours, minutes] if hours > 0 else "%dm %02ds" % [minutes, total % 60]


static func format_date(unix: int) -> String:
	# Oct 23: in local time (the unix time is UTC; the bias is in minutes).
	var parts: Dictionary = Time.get_datetime_dict_from_unix_time(unix + int(Time.get_time_zone_from_system().get("bias", 0)) * 60)
	return "%04d-%02d-%02d %02d:%02d" % [int(parts["year"]), int(parts["month"]), int(parts["day"]), int(parts["hour"]), int(parts["minute"])]
