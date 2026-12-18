extends GutTest
## Dec 18 (trailer v2): the v2 cuts' claims and wording, their grid, and the director's smooth walk.

const EDITS: String = "res://trailer/edits"
const V2: Array[String] = ["v2_story_75s", "v2_story_75s_alt_music", "v2_opening_a_combo", "v2_opening_b_explore", "v2_opening_c_character", "v2_teaser_30s"]


func _edit(edit_name: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(EDITS.path_join(edit_name + ".json"))) as Dictionary


func _words(edit: Dictionary) -> String:
	var words: PackedStringArray = [JSON.stringify(edit.get("end_card", {}))]
	for caption: Variant in edit.get("captions", []) as Array:
		words.append(str((caption as Dictionary)["text"]))
		words.append(str((caption as Dictionary).get("sub", "")))
	for clip: Variant in edit["timeline"] as Array:
		for caption: Variant in (clip as Dictionary).get("captions", []) as Array:
			words.append(str((caption as Dictionary)["text"]))
	return "\n".join(words)


func test_every_v2_cut_is_there_and_valid() -> void:
	for edit_name: String in V2:
		var path: String = EDITS.path_join(edit_name + ".json")
		assert_true(FileAccess.file_exists(path), "%s is written" % edit_name)
		var errors: PackedStringArray = TrailerSchema.check_edit(path, "res://trailer/shots/shots.json")
		assert_eq(errors.size(), 0, "%s:\n%s" % [edit_name, "\n".join(errors)])


func test_the_card_claim_is_the_counted_number_rounded_down() -> void:
	# 335 collectible: the card files, less the basic Infrastructure, less the foe-only cards
	var collectible: int = 0
	for card: CardData in Session.content.all_collectible():
		if card.availability != 2:
			collectible += 1
	assert_gte(collectible, 330, "the game has at least the 330 cards the trailer claims (it has %d)" % collectible)
	for edit_name: String in V2:
		var words: String = _words(_edit(edit_name))
		assert_true(words.contains("330+"), "%s says 330+" % edit_name)
		assert_false(words.contains("340"), "%s never claims 340" % edit_name)


func test_the_wording_is_the_games_own() -> void:
	for edit_name: String in V2:
		var words: String = _words(_edit(edit_name)).to_lower()
		for banned: String in ["rogue", "weights", "booster", "multiplayer", "pvp", "online", "live service"]:
			assert_false(words.contains(banned), "%s does not say \"%s\"" % [edit_name, banned])
		for wanted: String in ["gourmands", "beefcakes", "refusemancers", "necrocrats", "file paperwork", "single-player"]:
			assert_true(words.contains(wanted), "%s says \"%s\"" % [edit_name, wanted])
	assert_true(_words(_edit("v2_story_75s")).contains("Ingredients"), "the resource is named as the game names it")
	assert_eq(ResourceKind.NAMES[ResourceKind.Kind.IRON], "Iron", "the Beefcake resource is Iron, not Weights")


func test_every_cut_sits_on_the_music_grid_and_the_stamp_falls_in_the_gap() -> void:
	for edit_name: String in V2:
		var edit: Dictionary = _edit(edit_name)
		var time: float = 0.0
		for clip: Variant in edit["timeline"] as Array:
			var entry: Dictionary = clip as Dictionary
			time += float(entry["duration"]) if entry.has("card") else float(entry["out"]) - float(entry["in"])
			var beats: float = time / 0.4
			assert_almost_eq(beats, roundf(beats), 0.01, "%s: a cut at %.2f s is on a beat" % [edit_name, time])
		var teaser: bool = edit_name.contains("teaser")
		assert_almost_eq(time, 30.4 if teaser else 75.2, 0.01, "%s length" % edit_name)
		var sounds: Array = edit["sounds"] as Array
		assert_eq(sounds.size(), 1)
		assert_almost_eq(float((sounds[0] as Dictionary)["at"]), 18.4 if teaser else 47.2, 0.01, "the stamp sits in the music's gap")
		assert_true(str((sounds[0] as Dictionary)["file"]).contains("necro/stamp"), "it is the Necrocrats' own stamp")
		assert_true(FileAccess.file_exists(ProjectSettings.globalize_path("res://" + str((edit["music"] as Dictionary)["file"]))), "the music file is there")


func test_the_two_music_options_differ() -> void:
	assert_ne(str((_edit("v2_story_75s")["music"] as Dictionary)["file"]), str((_edit("v2_story_75s_alt_music")["music"] as Dictionary)["file"]))


func test_a_smooth_path_has_no_corner_in_it() -> void:
	var points: PackedVector2Array = [Vector2(7, 0), Vector2(10, -8), Vector2(4, -14), Vector2(-6, -14)]
	var path: PackedVector2Array = TrailerDirector.smooth_path(Vector2.ZERO, points)
	assert_gt(path.size(), 40, "the curve is made of many short steps")
	var worst_turn: float = 0.0
	var worst_step: float = 0.0
	for index: int in range(2, path.size()):
		var before: Vector2 = path[index - 1] - path[index - 2]
		var after: Vector2 = path[index] - path[index - 1]
		if before.length() > 0.001 and after.length() > 0.001:
			worst_turn = maxf(worst_turn, absf(rad_to_deg(before.angle_to(after))))
		worst_step = maxf(worst_step, after.length())
	assert_lt(worst_turn, 12.0, "no step turns more than a few degrees (the worst is %.1f)" % worst_turn)
	assert_lt(worst_step, 0.4, "no step is a jump (the longest is %.2f m)" % worst_step)
