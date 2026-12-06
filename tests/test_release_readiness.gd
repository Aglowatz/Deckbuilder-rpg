extends GutTest
## Playtest release checks: one version everywhere, the game starts at the title, debug content is off in a release build,
## and the feedback report is written with its notes and state.

const TMP: String = "user://test_feedback"


func after_each() -> void:
	var abs_root: String = ProjectSettings.globalize_path(TMP)
	if DirAccess.dir_exists_absolute(abs_root):
		for zip: String in DirAccess.get_files_at(abs_root):
			DirAccess.remove_absolute("%s/%s" % [abs_root, zip])
		for sub: String in DirAccess.get_directories_at(abs_root):
			for file: String in DirAccess.get_files_at("%s/%s" % [abs_root, sub]):
				DirAccess.remove_absolute("%s/%s/%s" % [abs_root, sub, file])
			DirAccess.remove_absolute("%s/%s" % [abs_root, sub])
		DirAccess.remove_absolute(abs_root)


func test_export_presets_carry_the_project_version() -> void:
	var version: String = FeedbackReport.version()
	assert_ne(version, "0.0.0")
	# Overnight Nov 9: a pre-release version (1.0.0-rc2) keeps its numeric part in the presets - the Windows file version must be numbers only
	version = version.get_slice("-", 0)
	var text: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	assert_true(text.contains("application/version=\"%s\"" % version), "mac export version matches")
	assert_true(text.contains("application/short_version=\"%s\"" % version), "mac short version matches")
	assert_true(text.contains("application/file_version=\"%s.0\"" % version), "windows file version matches")


func test_game_starts_at_the_title_screen() -> void:
	assert_eq(str(ProjectSettings.get_setting("application/run/main_scene")), "res://scenes/title.tscn")


func test_release_build_has_no_dev_content() -> void:
	assert_false(DevTools.shrine_enabled(false))
	assert_false(bool(ProjectSettings.get_setting(DevTools.SETTING_PATH, false)), "no project override for the dev shrine")
	var filter: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	assert_true(filter.contains("tests/*"), "test scenes (camera tuning panel, F1-F6 presets) are not exported")


func test_report_is_written_with_rating_notes_and_state() -> void:
	var image: Image = Image.create(8, 8, false, Image.FORMAT_RGB8)
	var when: Dictionary = {"year": 2026, "month": 10, "day": 13, "hour": 9, "minute": 5, "second": 7}
	# Dec 5 night (Part D1): a report is one zip; what were files of a folder are its entries
	var zip: String = FeedbackReport.write(4, "the vendor sign is blurry", image, TMP, when)
	assert_false(zip.is_empty())
	assert_true(zip.ends_with(".zip") and FileAccess.file_exists(zip))
	var entries: PackedStringArray = FeedbackReport.entries(zip)
	assert_has(entries, "report.json")
	assert_has(entries, "screenshot.png")
	var data: Dictionary = JSON.parse_string(FeedbackReport.entry_text(zip, "report.json"))
	assert_eq(int(data["rating"]), 4)
	assert_eq(str(data["notes"]), "the vendor sign is blurry")
	assert_eq(str((data["state"] as Dictionary)["version"]), FeedbackReport.version())
	if FileAccess.file_exists(Settings.PATH):
		assert_has(entries, "save/settings.cfg", "the player's settings go with the report")
	var second: String = FeedbackReport.write(1, "", null, TMP, when)
	assert_ne(second, zip, "two reports in the same second never overwrite each other")


## Daytime Oct 19: a report names the hero's Path, deck size, fights won and zones freed (what a balance report needs at a glance).
func test_report_state_names_the_hero() -> void:
	Session.ensure_game(Affinity.Type.NECROCRAT)
	var state: Dictionary = FeedbackReport.game_state()
	assert_eq(str(state.get("path", "")), "Necrocrat")
	assert_gt(int(state.get("deck_size", 0)), 0)
	assert_true(state.has("duels_won") and state.has("zones_freed"))
