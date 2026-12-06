extends GutTest
## Dec 5 night, Part D5: save safety. Every save slot keeps three rolling backups (made on each save, the oldest dropped); the
## load screen offers "Restore from backup" with clear dates and a confirm; a save that fails to load falls back to its newest
## good backup instead of failing, and the player is told. Everything here runs in test folders (SaveGuard: a test run can never
## write the player's real saves).

const DIR: String = "user://test_save_backups3"

var _content: ContentSet
var _old_dir: String
var _old_root: String
var _old_active: int
var _old_spacing: int
var path: String = DIR + "/slot_1.json"
var auto: String = DIR + "/autosave.json"


func before_all() -> void:
	_content = ContentLibrary.load_all()


func before_each() -> void:
	_old_dir = SaveSlots.dir
	_old_root = CampaignSlots.root
	_old_active = CampaignSlots.active
	_old_spacing = SaveSystem.autosave_spacing
	SaveSlots.dir = DIR + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_wipe()
	Session.save_enabled = false
	Session.new_game()
	Session.profile = CampaignStart.new_profile(_content, Affinity.Type.NECROCRAT)
	Session.deck = CampaignStart.starter_deck(_content, Affinity.Type.NECROCRAT)
	Session.set_flag(&"trial_cleared")


func after_each() -> void:
	_wipe()
	SaveSlots.dir = _old_dir
	CampaignSlots.root = _old_root
	CampaignSlots.active = _old_active
	SaveSystem.autosave_spacing = _old_spacing
	SaveSystem.last_fallback = {}
	Session.loaded_from_backup = {}
	Session.save_enabled = true


func _wipe() -> void:
	for folder: String in [DIR, DIR + "/campaign_2", DIR + "/campaign_3"]:
		var real: String = ProjectSettings.globalize_path(folder)
		if DirAccess.dir_exists_absolute(real):
			for file: String in DirAccess.get_files_at(real):
				DirAccess.remove_absolute("%s/%s" % [real, file])
	for folder: String in [DIR + "/campaign_2", DIR + "/campaign_3"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(folder))


func _gold(file: String) -> int:
	return int(SaveSystem._parse(file).get("gold", -1))


func _damage(file: String) -> void:
	var handle: FileAccess = FileAccess.open(file, FileAccess.WRITE)
	handle.store_string("{\"gold\": 7, \"cut off mid-wri")
	handle.close()


# ---- three rolling backups ------------------------------------------------------------------------------------------------------------


func test_a_slot_keeps_three_rolling_backups_and_drops_the_oldest() -> void:
	assert_eq(SaveSystem.BACKUP_COUNT, 3)
	for gold: int in range(1, 6):
		assert_true(SaveSystem.write({"gold": gold}, path))
	assert_eq(_gold(path), 5, "the save itself is the last one written")
	assert_eq(_gold(SaveSystem.backup_path(path, 1)), 4, "the newest backup is the save before it")
	assert_eq(_gold(SaveSystem.backup_path(path, 2)), 3)
	assert_eq(_gold(SaveSystem.backup_path(path, 3)), 2)
	assert_eq(SaveSystem.backup_path(path, 1), path + ".bak", "the newest backup keeps the name it always had")
	var files: PackedStringArray = DirAccess.get_files_at(ProjectSettings.globalize_path(DIR))
	assert_eq(files.size(), 4, "the save and three backups, nothing else (the first save was dropped, no temp file): %s" % ", ".join(files))


func test_the_first_saves_make_one_two_then_three_backups() -> void:
	SaveSystem.write({"gold": 1}, path)
	assert_eq(SaveSystem.backups(path).size(), 0, "nothing to back up the first time")
	SaveSystem.write({"gold": 2}, path)
	assert_eq(SaveSystem.backups(path).size(), 1)
	SaveSystem.write({"gold": 3}, path)
	assert_eq(SaveSystem.backups(path).size(), 2)
	SaveSystem.write({"gold": 4}, path)
	SaveSystem.write({"gold": 5}, path)
	var rows: Array[Dictionary] = SaveSystem.backups(path)
	assert_eq(rows.size(), 3)
	assert_eq([int((rows[0]["data"] as Dictionary)["gold"]), int((rows[1]["data"] as Dictionary)["gold"]), int((rows[2]["data"] as Dictionary)["gold"])], [4, 3, 2], "newest first")
	assert_eq([int(rows[0]["backup"]), int(rows[1]["backup"]), int(rows[2]["backup"])], [1, 2, 3])


func test_the_autosave_rolls_like_a_slot_when_no_spacing_is_asked() -> void:
	SaveSystem.autosave_spacing = 0
	for gold: int in range(1, 6):
		SaveSystem.write({"gold": gold}, auto)
	assert_eq([_gold(auto), _gold(SaveSystem.backup_path(auto, 1)), _gold(SaveSystem.backup_path(auto, 2)), _gold(SaveSystem.backup_path(auto, 3))], [5, 4, 3, 2])


func test_the_autosaves_older_backups_are_kept_apart_in_time() -> void:
	# the autosave is written every few moments: its newest backup is always the save before, the older ones are spaced out
	assert_true(SaveSystem.is_autosave(auto) and not SaveSystem.is_autosave(path))
	assert_eq(SaveSystem.autosave_spacing, 600, "ten minutes in the game")
	for gold: int in range(1, 7):
		SaveSystem.write({"gold": gold}, auto)
	assert_eq(_gold(auto), 6)
	assert_eq(_gold(SaveSystem.backup_path(auto, 1)), 5, "the newest backup is always the save before this one")
	assert_eq(_gold(SaveSystem.backup_path(auto, 2)), 1, "the second backup is not overwritten by saves made seconds later")
	assert_false(FileAccess.file_exists(SaveSystem.backup_path(auto, 3)), "and nothing rolls into the third yet")
	# with the spacing passed, the next save rolls the backups on
	SaveSystem.autosave_spacing = 2
	await wait_seconds(3.2)
	SaveSystem.write({"gold": 7}, auto)  # save 6 (made before the wait) becomes the newest backup
	SaveSystem.write({"gold": 8}, auto)  # save 7 (made after the wait) becomes the newest backup
	SaveSystem.write({"gold": 9}, auto)  # ...and this write finds that backup more than 2 s newer than the second: all three roll
	assert_eq(_gold(auto), 9)
	assert_eq(_gold(SaveSystem.backup_path(auto, 1)), 8)
	assert_eq(_gold(SaveSystem.backup_path(auto, 2)), 7, "the save made after the wait took the second place")
	assert_eq(_gold(SaveSystem.backup_path(auto, 3)), 1, "the old second backup moved to the third place")


# ---- falling back ---------------------------------------------------------------------------------------------------------------------


func test_a_damaged_save_falls_back_to_the_newest_good_backup() -> void:
	for gold: int in range(1, 5):
		SaveSystem.write({"gold": gold}, path)
	assert_eq(int(SaveSystem.read(path).get("gold", 0)), 4)
	assert_true(SaveSystem.last_fallback.is_empty(), "a clean read says nothing")
	_damage(path)
	assert_true(SaveSystem.is_damaged(path))
	assert_eq(int(SaveSystem.read(path).get("gold", 0)), 3, "the newest backup")
	assert_eq(int(SaveSystem.last_fallback.get("backup", 0)), 1)
	_damage(SaveSystem.backup_path(path, 1))
	assert_eq(int(SaveSystem.read(path).get("gold", 0)), 2, "the newest GOOD backup: a damaged one is skipped")
	assert_eq(int(SaveSystem.last_fallback.get("backup", 0)), 2)
	_damage(SaveSystem.backup_path(path, 2))
	assert_eq(int(SaveSystem.read(path).get("gold", 0)), 1)
	_damage(SaveSystem.backup_path(path, 3))
	assert_true(SaveSystem.read(path).is_empty(), "with nothing readable left the read fails")
	assert_true(SaveSystem.last_fallback.is_empty())


func test_a_write_over_a_damaged_save_keeps_the_good_backups() -> void:
	for gold: int in range(1, 4):
		SaveSystem.write({"gold": gold}, path)
	_damage(path)
	assert_true(SaveSystem.write({"gold": 9}, path), "the next write still works")
	assert_eq(_gold(path), 9)
	assert_eq(_gold(SaveSystem.backup_path(path, 1)), 2, "a damaged file never replaces a good backup")
	assert_eq(_gold(SaveSystem.backup_path(path, 2)), 1)


func test_restore_puts_a_backup_back_and_keeps_the_save_it_replaces() -> void:
	for gold: int in range(1, 6):
		SaveSystem.write({"gold": gold}, path)
	assert_true(SaveSystem.restore(path, 3))
	assert_eq(_gold(path), 2, "the oldest backup is the save again")
	assert_eq(_gold(SaveSystem.backup_path(path, 1)), 5, "the save it replaced is the newest backup: a restore can be undone")
	assert_true(SaveSystem.restore(path, 1))
	assert_eq(_gold(path), 5)
	assert_false(SaveSystem.restore(path + ".none", 1), "no such backup")
	SaveSystem.delete(path)
	assert_false(SaveSystem.exists(path), "delete removes all three backups too")
	assert_eq(DirAccess.get_files_at(ProjectSettings.globalize_path(DIR)).size(), 0)


# ---- the slots ------------------------------------------------------------------------------------------------------------------------


func _save_four_times() -> void:
	for step: int in range(1, 5):
		Session.gold = step * 100
		Session.profile.level = step
		Session.last_location = "Crosspath"
		assert_true(Session.save_to_slot(2, "Step %d" % step))


func test_a_slots_backups_are_listed_newest_first_with_their_dates() -> void:
	_save_four_times()
	var rows: Array[Dictionary] = SaveSlots.backups(2)
	assert_eq(rows.size(), 3)
	assert_eq([int(rows[0]["gold"]), int(rows[1]["gold"]), int(rows[2]["gold"])], [300, 200, 100])
	assert_eq([int(rows[0]["level"]), int(rows[1]["level"]), int(rows[2]["level"])], [3, 2, 1])
	for row: Dictionary in rows:
		assert_gt(int(row["saved_at"]), 1700000000, "a real date")
		assert_true(bool(row["compatible"]))
		var line: String = SaveSlots.backup_line(row)
		assert_string_contains(line, SaveSlots.format_date(int(row["saved_at"])), "the line starts with the date and time")
		assert_string_contains(line, "Level %d" % int(row["level"]))
	assert_true(SaveSlots.backups(5).is_empty(), "an empty slot has none")


func test_restoring_a_slots_backup_brings_that_game_back() -> void:
	_save_four_times()
	assert_true(SaveSlots.restore(2, 2))
	Session.new_game()
	assert_true(Session.load_from_slot(2))
	assert_eq(Session.gold, 200)
	assert_eq(Session.profile.level, 2)
	assert_true(Session.loaded_from_backup.is_empty(), "a restored save is a clean save")
	assert_eq(int(SaveSlots.backups(2)[0]["gold"]), 400, "what the slot held before the restore is its newest backup")
	assert_false(SaveSlots.restore(2, 9), "no such backup")
	SaveSlots.delete(2)
	assert_false(SaveSlots.exists(2))
	assert_true(SaveSlots.backups(2).is_empty())


func test_a_damaged_slot_loads_its_backup_and_tells_the_player() -> void:
	_save_four_times()
	_damage(SaveSlots.path_for(2))
	var info: Dictionary = SaveSlots.info(2)
	assert_false(info.is_empty(), "the slot is still listed")
	assert_true(bool(info["damaged"]), "and marked as damaged")
	assert_eq(int(info["gold"]), 300, "it shows what its newest good backup holds")
	Session.new_game()
	assert_true(Session.load_from_slot(2), "loading does not fail: the newest good backup is used")
	assert_eq(Session.gold, 300)
	assert_eq(int(Session.loaded_from_backup.get("backup", 0)), 1)
	assert_string_contains(Session.backup_notice(), "damaged")
	assert_string_contains(Session.backup_notice(), SaveSlots.format_date(int(Session.loaded_from_backup["saved_at"])), "the notice names the backup's date")
	# a clean load afterwards says nothing
	Session.gold = 555
	Session.save_to_slot(3, "Clean")
	Session.new_game()
	assert_true(Session.load_from_slot(3))
	assert_eq(Session.backup_notice(), "")
	assert_false(bool(SaveSlots.info(3)["damaged"]))


func test_the_backups_follow_their_campaign() -> void:
	CampaignSlots.root = DIR + "/"
	CampaignSlots.activate(1)
	_save_four_times()
	var files: Array[String] = CampaignSlots.files_of(1)
	for wanted: String in ["slot_2.json", "slot_2.json.bak", "slot_2.json.bak2", "slot_2.json.bak3"]:
		assert_has(files, wanted)
	assert_true(CampaignSlots.copy(1, 2), "a copied campaign carries its backups")
	for wanted: String in ["slot_2.json", "slot_2.json.bak", "slot_2.json.bak2", "slot_2.json.bak3"]:
		assert_has(CampaignSlots.files_of(2), wanted)
	CampaignSlots.delete(2)
	assert_eq(CampaignSlots.files_of(2).size(), 0, "a deleted campaign leaves no backup behind")
	assert_eq(SaveSlots.backups(2).size(), 3, "campaign 1 is untouched")


func test_all_of_this_stays_out_of_the_players_real_saves() -> void:
	assert_true(SaveGuard.test_mode())
	for file: String in [SaveSystem.backup_path(SaveSystem.PATH, 1), SaveSystem.backup_path(SaveSystem.PATH, 2), SaveSystem.backup_path(SaveSystem.PATH, 3)]:
		assert_true(SaveGuard.is_protected(file), "%s is one of the player's files" % file)
		assert_true(SaveGuard.safe(file).begins_with(SaveGuard.TEST_DIR), "and a test run is sent to %s instead" % SaveGuard.TEST_DIR)
	assert_true(SaveGuard.changed_files(SaveGuard.startup_fingerprint, SaveGuard.real_fingerprint()).is_empty(), "the real files are as they were when the run began")


# ---- the load screen ------------------------------------------------------------------------------------------------------------------


func _screen(mode: SaveSlotsScreen.Mode) -> SaveSlotsScreen:
	var screen: SaveSlotsScreen = SaveSlotsScreen.make(mode, null)
	add_child_autofree(screen)
	return screen


func test_the_load_screen_offers_restore_from_backup() -> void:
	_save_four_times()
	Session.save_to_slot(4, "Only once")
	var screen: SaveSlotsScreen = _screen(SaveSlotsScreen.Mode.LOAD)
	await wait_process_frames(2)
	var button: Button = screen.find_child("Slot2", true, false).find_child("RestoreButton", true, false) as Button
	assert_not_null(button, "a slot with backups has the button")
	assert_eq(button.text, "Restore from backup")
	assert_null(screen.find_child("Slot4", true, false).find_child("RestoreButton", true, false), "a slot saved once has no backup to offer")
	assert_null(screen.find_child("Slot5", true, false).find_child("RestoreButton", true, false), "an empty slot has none")
	button.pressed.emit()
	await wait_process_frames(2)
	var panel: Control = screen.find_child("BackupsPanel", true, false) as Control
	assert_not_null(panel)
	var rows: Array[Dictionary] = SaveSlots.backups(2)
	for index: int in rows.size():
		var row: Control = panel.find_child("Backup%d" % int(rows[index]["backup"]), true, false) as Control
		assert_not_null(row, "backup %d is listed" % (index + 1))
		var line: Label = row.find_child("BackupLine", true, false) as Label
		assert_string_contains(line.text, SaveSlots.format_date(int(rows[index]["saved_at"])), "with a clear date")
		assert_not_null(row.find_child("RestoreBackupButton", true, false))
	# Restore asks first
	(panel.find_child("Backup2", true, false).find_child("RestoreBackupButton", true, false) as Button).pressed.emit()
	await wait_process_frames(2)
	var dialog: ConfirmDialog = screen.get_node_or_null("ConfirmDialog") as ConfirmDialog
	assert_not_null(dialog, "a confirm box before anything changes")
	assert_eq(int(SaveSystem._parse(SaveSlots.path_for(2)).get("gold", 0)), 400, "nothing has changed yet")
	dialog.cancelled.emit()
	dialog.queue_free()
	await wait_process_frames(2)
	assert_eq(int(SaveSystem._parse(SaveSlots.path_for(2)).get("gold", 0)), 400, "Cancel changes nothing")
	# confirming restores and says so
	screen._do_restore(2, 2, SaveSlots.format_date(int(rows[1]["saved_at"])))
	await wait_process_frames(2)
	assert_eq(int(SaveSystem._parse(SaveSlots.path_for(2)).get("gold", 0)), 200)
	assert_string_contains(screen._status.text, "restored")
	assert_null(screen.find_child("BackupsPanel", true, false) if screen._backups_panel != null else null, "the list closes")


func test_the_save_screen_has_no_restore_button() -> void:
	_save_four_times()
	var screen: SaveSlotsScreen = _screen(SaveSlotsScreen.Mode.SAVE)
	await wait_process_frames(2)
	assert_null(screen.find_child("RestoreButton", true, false), "restoring belongs to the load screen")


func test_a_damaged_slot_says_so_on_the_load_screen() -> void:
	_save_four_times()
	_damage(SaveSlots.path_for(2))
	var screen: SaveSlotsScreen = _screen(SaveSlotsScreen.Mode.LOAD)
	await wait_process_frames(2)
	var row: Control = screen.find_child("Slot2", true, false) as Control
	var note: Label = row.find_child("DamagedNote", true, false) as Label
	assert_not_null(note)
	assert_string_contains(note.text, "newest good backup")
	var load_button: Button = row.find_child("LoadButton", true, false) as Button
	assert_false(load_button.disabled, "it can still be loaded: the backup is offered instead of a failure")
