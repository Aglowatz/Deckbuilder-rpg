extends GutTest
## Dec 17 night (the trailer generator, Part E1): the shot list and the edit files are valid, a mistake in one is reported in
## plain words with its place, every fixture a shot names is on disk and is a save, and reading them never touches a real save.

const SHOTS: String = "res://trailer/shots/shots.json"
const EDITS: String = "res://trailer/edits/"
const SCRATCH: String = "user://trailer_test/"

var _real_before: Dictionary = {}


func before_all() -> void:
	_real_before = SaveGuard.real_fingerprint()
	DirAccess.make_dir_recursive_absolute(SCRATCH)


func after_all() -> void:
	for file: String in DirAccess.get_files_at(SCRATCH):
		DirAccess.remove_absolute(SCRATCH.path_join(file))
	DirAccess.remove_absolute(SCRATCH)


func _shots() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(SHOTS)) as Dictionary


func _write(name: String, data: Dictionary) -> String:
	var path: String = SCRATCH.path_join(name)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	return path


func _edit_files() -> Array[String]:
	var found: Array[String] = []
	for file: String in DirAccess.get_files_at(EDITS):
		if file.ends_with(".json"):
			found.append(EDITS.path_join(file))
	return found


func _has(errors: PackedStringArray, part: String) -> bool:
	for line: String in errors:
		if line.contains(part):
			return true
	return false


func test_the_shot_list_is_valid() -> void:
	var errors: PackedStringArray = TrailerSchema.check_shot_list(SHOTS)
	assert_eq(errors.size(), 0, "\n".join(errors))
	assert_gte((_shots()["shots"] as Array).size(), 30, "30 to 40 candidate shots")


func test_every_shot_resolves_with_a_scene_line_and_says_what_it_staged() -> void:
	var list: Dictionary = _shots()
	for entry: Variant in list["shots"] as Array:
		var id: String = str((entry as Dictionary)["id"])
		var shot: Dictionary = TrailerDirector.resolve(list, id)
		assert_false(shot.is_empty(), id)
		assert_gt(float(shot["duration"]), 0.0, id)
		assert_true(["hidden", "smooth"].has(str(shot["cursor"])), id)
		# a shot that deals itself cards or units says so, for the review file
		var prepared: bool = false
		for line: Variant in (shot.get("setup", []) as Array) + (shot.get("script", []) as Array):
			if str(line).begins_with("put ") or str(line).begins_with("give "):
				prepared = true
		if prepared:
			assert_false(str(shot.get("staged", "")).is_empty(), "%s deals cards with a dev command: say so in `staged`" % id)


func test_every_fixture_is_a_save_the_game_reads() -> void:
	var seen: Dictionary = {}
	for entry: Variant in _shots()["shots"] as Array:
		var fixture: String = str((entry as Dictionary).get("fixture", ""))
		if fixture.is_empty() or seen.has(fixture):
			continue
		seen[fixture] = true
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://trailer/fixtures/%s.json" % fixture))
		assert_true(data is Dictionary, fixture)
		if data is Dictionary:
			assert_true((data as Dictionary).has("profile") or (data as Dictionary).has("session") or (data as Dictionary).has("meta"), "%s looks like a save" % fixture)
	assert_gt(seen.size(), 0)


func test_every_edit_is_valid_against_the_shot_list() -> void:
	var edits: Array[String] = _edit_files()
	assert_gt(edits.size(), 0, "there is at least one edit")
	for path: String in edits:
		# an edit that names its own shot list (Trailer V4: trailer/shots/shots_v4.json) is checked against that one
		var own: String = str((JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary).get("shots", ""))
		var errors: PackedStringArray = TrailerSchema.check_edit(path, SHOTS if own.is_empty() else "res://" + own)
		assert_eq(errors.size(), 0, "%s:\n%s" % [path, "\n".join(errors)])


func test_the_story_cut_has_its_claims_and_no_wording_the_brief_rules_out() -> void:
	var path: String = EDITS.path_join("v1_story_75s.json")
	if not FileAccess.file_exists(path):
		pending("v1_story_75s is not written yet")
		return
	var text: String = FileAccess.get_file_as_string(path)
	for wanted: String in ["A DECKBUILDER RPG", "STORY-DRIVEN CAMPAIGN", "BEEFCAKE", "GOURMAND", "REFUSEMANCER", "NECROCRAT", "DRAFT AND PUZZLE MODES", "BUILD YOUR COLLECTION", "Coming to Steam"]:
		assert_true(text.contains(wanted), "the cut says \"%s\"" % wanted)
	assert_false(text.to_lower().contains("draft your way"), "never \"draft your way through dungeons\"")
	var edit: Dictionary = JSON.parse_string(text) as Dictionary
	assert_true(str((edit["music"] as Dictionary)["track"]).begins_with("MUS-"), "the game's own soundtrack")
	assert_true(FileAccess.file_exists("res://assets/audio/music/%s.ogg" % str((edit["music"] as Dictionary)["track"])))


func test_no_edit_uses_an_ending_picture() -> void:
	# the last story pictures and reveals stay out of every cut (the brief's spoiler rule)
	var banned: Array[String] = ["GRAVESIDE", "FUNERAL", "EPI-", "REUNION", "STORY-HOME", "CELL-4", "MEMORY-3", "MEMORY-4", "CREDITS", "PRIMM-FALL", "CAPTURE"]
	var list: Dictionary = _shots()
	var by_id: Dictionary = {}
	for entry: Variant in list["shots"] as Array:
		by_id[str((entry as Dictionary)["id"])] = entry
	for path: String in _edit_files():
		var edit: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary
		for clip: Variant in edit["timeline"] as Array:
			var id: String = str((clip as Dictionary).get("shot", ""))
			if id.is_empty() or not by_id.has(id):
				continue
			var lines: String = JSON.stringify((by_id[id] as Dictionary).get("script", [])) + JSON.stringify((by_id[id] as Dictionary).get("setup", []))
			for word: String in banned:
				assert_false(lines.to_upper().contains(word), "%s uses shot %s, which shows %s" % [path.get_file(), id, word])


func test_a_wrong_shot_list_is_explained_in_plain_words() -> void:
	var list: Dictionary = _shots()
	var shots: Array = list["shots"] as Array
	(shots[0] as Dictionary)["cursor"] = "fancy"
	(shots[1] as Dictionary)["durration"] = 3
	(shots[2] as Dictionary).erase("scene")
	(shots[3] as Dictionary)["duration"] = "long"
	(shots[4] as Dictionary)["scene"] = "the moon"
	var errors: PackedStringArray = TrailerSchema.check_shot_list(_write("bad_shots.json", list))
	assert_true(_has(errors, "shots[0].cursor: must be one of hidden, smooth (got \"fancy\")"), "\n".join(errors))
	assert_true(_has(errors, "shots[1].durration: unknown field"), "\n".join(errors))
	assert_true(_has(errors, "shots[2]: \"scene\" is missing"), "\n".join(errors))
	assert_true(_has(errors, "shots[3].duration: must be a number"), "\n".join(errors))
	assert_true(_has(errors, "shots[4].scene: \"the moon\" does not look right"), "\n".join(errors))


func test_a_repeated_id_and_a_missing_fixture_are_named() -> void:
	var list: Dictionary = _shots()
	var shots: Array = list["shots"] as Array
	(shots[3] as Dictionary)["id"] = str((shots[0] as Dictionary)["id"])
	(shots[5] as Dictionary)["fixture"] = "no_such_save"
	var errors: PackedStringArray = TrailerSchema.check_shot_list(_write("bad_shots2.json", list))
	assert_true(_has(errors, "is used twice (also shots[0])"), "\n".join(errors))
	assert_true(_has(errors, "shots[5].fixture: no fixture \"no_such_save\""), "\n".join(errors))


func test_a_broken_file_says_where_it_breaks() -> void:
	var path: String = SCRATCH.path_join("broken.json")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{\n  \"version\": 1,\n  \"shots\": [ { \"id\": \"a\" \"scene\": \"town\" } ]\n}\n")
	file.close()
	var errors: PackedStringArray = TrailerSchema.check_shot_list(path)
	assert_eq(errors.size(), 1)
	assert_true(errors[0].contains("not valid JSON (line "), errors[0])
	errors = TrailerSchema.check_shot_list(SCRATCH.path_join("nowhere.json"))
	assert_eq(errors.size(), 1)


func test_a_wrong_edit_is_explained_in_plain_words() -> void:
	var first: String = str(((_shots()["shots"] as Array)[0] as Dictionary)["id"])
	var edit: Dictionary = {
		"name": "bad_edit", "fps": 60, "snap": true,
		"music": {"track": "MUS-TOWN-BATTLE", "start": 0, "bpm": 132, "beat_offset": 0},
		"timeline": [
			{"shot": "no_such_shot"},
			{"shot": first, "in": 4.0, "out": 2.0},
			{"shot": first, "out": 999.0},
		],
	}
	var errors: PackedStringArray = TrailerSchema.check_edit(_write("bad_edit.json", edit), SHOTS)
	assert_true(_has(errors, "timeline[0].shot: \"no_such_shot\" is not in the shot list"), "\n".join(errors))
	assert_true(_has(errors, "timeline[1]: out (2.00) must be after in (4.00)"), "\n".join(errors))
	assert_true(_has(errors, "timeline[2]: out (999.00) is past the end of shot"), "\n".join(errors))
	edit["music"] = {"track": "some song.mp3", "start": 0, "bpm": 132, "beat_offset": 0}
	edit["timeline"] = [{"card": "title", "duration": 3, "captions": [{"text": "HELLO", "style": "huge"}]}]
	errors = TrailerSchema.check_edit(_write("bad_edit2.json", edit), SHOTS)
	assert_true(_has(errors, "music.track: \"some song.mp3\" does not look right"), "\n".join(errors))
	assert_true(_has(errors, "timeline[0].captions[0].style: must be one of big, path, story, small, stamp, title (got \"huge\")"), "\n".join(errors))


func test_the_real_saves_are_as_they_were() -> void:
	# everything above read fixtures and wrote scratch files; none of it may have touched a real save
	assert_true(SaveGuard.test_mode(), "the tests run in save-guard test mode")
	var changed: Array[String] = SaveGuard.changed_files(_real_before, SaveGuard.real_fingerprint())
	assert_eq(changed.size(), 0, "real saves changed: %s" % ", ".join(changed))
	assert_false(SaveGuard.redirected(DevActions.snapshot_path("trailer_x")).begins_with(SaveGuard.REAL_SAVES), "a fixture copy never lands in the real save folder")


func test_movie_runs_film_at_full_hd() -> void:
	# Godot's movie writer takes its size from the project's window setting and ignores --resolution, so the 1600x900 window
	# the game opens in needs a movie-only override or every film comes out at 1600x900 (Dec 18).
	var cfg := ConfigFile.new()
	assert_eq(cfg.load("res://project.godot"), OK)
	assert_eq(int(cfg.get_value("display", "window/size/window_width_override.movie", 0)), 1920)
	assert_eq(int(cfg.get_value("display", "window/size/window_height_override.movie", 0)), 1080)
	assert_eq(int(cfg.get_value("display", "window/size/window_width_override", 0)), 1600, "the game's own window is unchanged")
