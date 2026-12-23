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
