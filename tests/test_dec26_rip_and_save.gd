extends GutTest
## Dec 26. Part A.2: the Portal Ripper to Delt Deck is a man in his portrait and art; he is "Rip" and "he" everywhere.
## Part F: the map legend's talk line, and the "Game saved" / "Save failed" notices.

const DIR: String = "user://test_dec26_saves"

var _old_dir: String
var _old_path: String


func before_each() -> void:
	_old_dir = SaveSlots.dir
	SaveSlots.dir = DIR + "/"
	_old_path = Session.save_path
	Session.save_path = DIR + "/auto.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.toasts.history.clear()
	SaveSystem.test_fail_reason = ""


func after_each() -> void:
	for file: String in DirAccess.get_files_at(ProjectSettings.globalize_path(DIR)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + "/" + file))
	SaveSlots.dir = _old_dir
	Session.save_path = _old_path
	SaveSystem.test_fail_reason = ""
	Session.save_enabled = false


func test_the_portal_ripper_is_rip() -> void:
	var point: GainlandsTravel.Point = GainlandsTravel.find("ripper_delt")
	assert_eq(point.title, "Rip, Portal Ripper")
	assert_eq(point.speaker, "Rip")
	assert_eq(NpcRegistry.resolve_speaker("Rip"), "NPC-RIP", "his portrait is Rip Tearson's")
	for other: GainlandsTravel.Point in GainlandsTravel.points():
		assert_false(other.title.contains("Rita") or other.speaker == "Rita", other.id)


func test_no_line_calls_him_rita_or_she() -> void:
	var text: String = FileAccess.get_file_as_string("res://data/story/gainlands_story.tres")
	assert_false(text.contains("Rita"), "no line says Rita")
	for key: String in ["travel.ripper_delt.intro", "travel.ripper_delt.locked", "fx.wheel_run"]:
		var start: int = text.find("\"%s\"" % key)
		assert_gt(start, -1, key)
		var line: String = " " + text.substr(start, text.find("\n", start) - start).to_lower()
		for word: String in [" she ", " she's ", " her ", " hers ", " herself "]:
			assert_false(line.contains(word), "%s has no \"%s\"" % [key, word.strip_edges()])
	assert_string_contains(text, "Rip flexes both hands like he's about to open")
	assert_string_contains(text, "a portal ripper rolls up his sleeves")
	for folder: String in ["res://data/npcs/npc_game_map.json", "res://core/zone/gainlands_travel.gd"]:
		assert_false(FileAccess.get_file_as_string(folder).contains("Rita"), folder)


func test_a_save_made_under_the_old_name_still_loads() -> void:
	# names are not stored: a save holds the travel point's id and the flags
	Session.set_flag(GainlandsZone.FLAG_WHEEL_POWERED)
	var data: Dictionary = Session.to_dict()
	assert_false(JSON.stringify(data).contains("Rita"))
	assert_false(JSON.stringify(data).contains("Rip,"))
	Session.new_game()
	assert_true(Session.from_dict(data))
	assert_true(GainlandsTravel.is_unlocked(GainlandsTravel.find("ripper_delt"), Session.unlock_state()))


func test_the_map_legend_says_someone_to_talk_to() -> void:
	assert_eq(FullMapScreen.TALK_LEGEND, "Someone to talk to")
	var source: String = FileAccess.get_file_as_string("res://ui/minimap/full_map_screen.gd")
	assert_false(source.contains("bright: news"))
	assert_true(source.contains("TalkBubbles.bubble_texture()"), "the bubble marker itself stays in the legend")


func test_a_manual_save_says_game_saved_for_two_seconds() -> void:
	assert_true(Session.save_to_slot(2, "By hand"))
	assert_eq(Session.toasts.history.size(), 1)
	assert_eq(Session.toasts.history[0], "Game saved")
	assert_almost_eq(Session.SAVED_SECONDS, 2.0, 0.01)
	# an overwrite says it again
	assert_true(Session.save_to_slot(2, "Again"))
	assert_eq(Session.toasts.history.size(), 2)
	assert_eq(Session.toasts.history[1], "Game saved")
	var toast: Control = Session.toasts.find_child("Toast", true, false) as Control
	assert_not_null(toast, "it is a toast on the global layer (above the pause menu)")


func test_an_autosave_shows_no_toast() -> void:
	Session.save_enabled = true
	Session.save_game()
	assert_true(SaveSystem.exists(DIR + "/auto.json"), "the autosave was written (into the test folder)")
	assert_eq(Session.toasts.history.size(), 0)


func test_a_failed_save_says_why_and_logs_it() -> void:
	SaveSystem.test_fail_reason = "the disk is full"
	assert_false(Session.save_to_slot(3, "No room"))
	assert_eq(Session.toasts.history.size(), 1)
	assert_eq(Session.toasts.history[0], "Save failed: the disk is full.")
	assert_true(SaveSlots.info(3).is_empty(), "nothing was written")
	assert_eq(Session.last_save_failure, "Save failed: the disk is full.", "the line that went to the log")
	# the next save works and says so
	assert_true(Session.save_to_slot(3, "Room now"))
	assert_eq(Session.toasts.history[1], "Game saved")
	assert_eq(SaveSystem.last_error, "")
	# a failed autosave says so too
	Session.save_enabled = true
	SaveSystem.test_fail_reason = "the save folder cannot be written to (file: access denied)"
	Session.save_game()
	assert_string_contains(Session.toasts.history[2], "Save failed: the save folder cannot be written to")
