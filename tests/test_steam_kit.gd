extends GutTest
## Dec 23 (the Steam kit): the trailer camera's full-screen option for store stills, the kit's extra shot list, and the two
## "Wishlist now on Steam" trailer edits. The kit itself (sizes, limits, videos) is checked by `python steam/tools/check_kit.py`.

const CAPTURE: String = "res://trailer/scripts/capture.mjs"
const STEAM_SHOTS: String = "res://steam/screenshots/steam_shots.json"
const EDITS: String = "res://trailer/edits/"


func test_a_preview_can_run_full_screen_and_a_film_never_does() -> void:
	# a window on a 1920x1080 screen is clamped under its title bar (stills came out 1886x1061); a store still needs 1920x1080
	var source: String = FileAccess.get_file_as_string(CAPTURE)
	assert_true(source.contains("if (preview && options.fullscreen) args.unshift('--fullscreen');"), "the option is there, for previews only")
	assert_eq(source.count("'--fullscreen'"), 1, "nothing else turns full screen on")


func test_the_kits_shot_list_is_valid_and_uses_fixtures_on_disk() -> void:
	var errors: PackedStringArray = TrailerSchema.check_shot_list(STEAM_SHOTS)
	assert_eq(errors.size(), 0, "\n".join(errors))
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(STEAM_SHOTS)) as Dictionary
	for entry: Variant in list["shots"] as Array:
		var shot: Dictionary = TrailerDirector.resolve(list, str((entry as Dictionary)["id"]))
		assert_false(shot.is_empty(), "%s resolves" % str((entry as Dictionary)["id"]))


func test_the_wishlist_edits_differ_from_their_originals_only_in_name_card_and_output() -> void:
	for base: String in ["v2_story_75s", "v2_teaser_30s"]:
		var original: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EDITS + base + ".json")) as Dictionary
		var wishlist: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EDITS + base + "_wishlist.json")) as Dictionary
		assert_eq(str((wishlist["end_card"] as Dictionary)["call_to_action"]), "Wishlist now on Steam")
		assert_true(str(wishlist["out"]).ends_with(base + "_wishlist"), "it never overwrites the original film")
		assert_ne(str(wishlist["out"]), str(original["out"]))
		assert_eq(JSON.stringify(wishlist["timeline"] if wishlist.has("timeline") else wishlist.get("shots")),
			JSON.stringify(original["timeline"] if original.has("timeline") else original.get("shots")), "%s: the same cut" % base)


## Dec 31 (Part B): the store screenshots come from real play. Every new battle take is the game's own fight from a seed, led in
## by the take bot, and uses no command that puts anything on the table.
func test_the_dec31_battle_takes_are_real_games() -> void:
	var path: String = "res://steam/screenshots/steam_shots_dec31.json"
	var errors: PackedStringArray = TrailerSchema.check_shot_list(path)
	assert_eq(errors.size(), 0, "\n".join(errors))
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary
	var allowed: PackedStringArray = ["nomusic", "rngseed", "encounter", "bossfight", "await_battle", "button", "takebot", "mouse", "wait"]
	var takes: int = 0
	for entry: Variant in list["shots"] as Array:
		var shot: Dictionary = entry as Dictionary
		if not str(shot["id"]).begins_with("d31_"):
			continue
		takes += 1
		var words: PackedStringArray = []
		for line: Variant in (shot["setup"] as Array) + (shot["script"] as Array):
			var word: String = str(line).get_slice(" ", 0)
			words.append(word)
			assert_true(allowed.has(word), "%s uses only the real-play commands (%s)" % [str(shot["id"]), str(line)])
		assert_true(words.has("rngseed") and words.has("takebot"), "%s: a seed and the take bot" % str(shot["id"]))
		assert_true(words.has("encounter") or words.has("bossfight"), "%s: the game's own fight" % str(shot["id"]))
		assert_true(str(shot.get("staged", "")).begins_with("nothing on the table"), "%s says what was staged" % str(shot["id"]))
	assert_true(takes >= 6, "%d new battle takes" % takes)


func test_a_boss_take_is_the_dungeons_own_boss_room() -> void:
	var source: String = FileAccess.get_file_as_string("res://tools/trailer/v4/v4_commands.gd")
	assert_true(source.contains("\"bossfight\":"))
	assert_true(source.contains("Session.make_dungeon_battle(Session.dungeon_map.boss())"), "so the fight carries its real rules")


func test_the_dec31_store_set_is_on_disk_and_the_old_one_is_kept() -> void:
	var shots: PackedStringArray = []
	for file: String in DirAccess.get_files_at("res://steam/screenshots"):
		if file.ends_with(".jpg") and file.substr(0, 2).is_valid_int():
			shots.append(file)
	assert_eq(shots.size(), 8, "eight numbered screenshots: %s" % ", ".join(shots))
	assert_true(FileAccess.file_exists("res://steam/screenshots/_dec23/01_battle_big_attack.jpg"), "the Dec 23 set is kept")
	for capsule: String in ["header_capsule_D_cards_right.png", "main_capsule_D_cards.png", "small_capsule_E_one_card.png", "vertical_capsule_D_cards.png"]:
		assert_true(FileAccess.file_exists("res://steam/assets/" + capsule), capsule)
	assert_true(FileAccess.file_exists("res://steam/assets/_dec23/header_capsule_A_wanderer.png"), "the Dec 23 capsules are kept")
