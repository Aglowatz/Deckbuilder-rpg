extends GutTest
## Jan 2 (trailer V6): the V6 cuts' claims and wording (docs/trailer/v6_brief.md), their length and their number of cuts.

const EDITS: String = "res://trailer/edits"
const MASTERS: Array[String] = ["v6_master_60s", "v6_master_60s_altmusic"]
const TEASER: String = "v6_teaser_30s"


func _edit(edit_name: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(EDITS.path_join(edit_name + ".json"))) as Dictionary


## Every word the cut puts on screen: its captions (text, the line under it, the words over it, a tagline's parts) and the end card.
func _words(edit: Dictionary) -> String:
	var block: Dictionary = edit["v6"] as Dictionary
	var words: PackedStringArray = []
	for caption: Variant in block.get("captions", []) as Array:
		var entry: Dictionary = caption as Dictionary
		var line: PackedStringArray = [str(entry.get("over", "")), str(entry["text"])]
		for part: Variant in entry.get("parts", []) as Array:
			line.append(str((part as Dictionary)["text"]))
		line.append(str(entry.get("sub", "")))
		words.append(" ".join(line).replace("\n", " ").strip_edges())
	var card: Dictionary = block.get("end_card", {}) as Dictionary
	words.append("%s %s %s" % [card.get("tagline", ""), card.get("cta", ""), card.get("note", "")])
	return "\n".join(words)


func _seconds(edit: Dictionary) -> float:
	return float((edit["v6"] as Dictionary)["frames"]) / float(edit["fps"])


func test_every_v6_cut_is_there_and_valid() -> void:
	for edit_name: String in MASTERS + [TEASER]:
		var path: String = EDITS.path_join(edit_name + ".json")
		assert_true(FileAccess.file_exists(path), "%s is written" % edit_name)
		var errors: PackedStringArray = TrailerSchema.check_edit(path, "res://trailer/shots/shots_v6.json")
		assert_eq(errors.size(), 0, "%s:\n%s" % [edit_name, "\n".join(errors)])


func test_the_card_claim_is_never_more_than_the_game_has() -> void:
	var collectible: int = 0
	for card: CardData in Session.content.all_collectible():
		if card.availability != 2:
			collectible += 1
	for edit_name: String in MASTERS + [TEASER]:
		var words: String = _words(_edit(edit_name))
		var found: RegExMatch = RegEx.create_from_string("(\\d+)\\+ cards").search(words)
		assert_not_null(found, "%s names a number of cards" % edit_name)
		if found != null:
			var claimed: int = int(found.get_string(1))
			assert_lte(claimed, collectible, "%s claims %d+ and the game has %d" % [edit_name, claimed, collectible])
			assert_gt(claimed + 10, collectible - collectible % 10, "%s rounds the real count (%d) down to the ten" % [edit_name, collectible])


func test_the_words_are_the_briefs() -> void:
	for edit_name: String in MASTERS:
		var words: String = _words(_edit(edit_name))
		for wanted: String in [
			"Welcome to The Wayward Path A single-player deckbuilding RPG adventure",
			"Pathordia has been divided.",
			"Only you can bring the Paths together and save the kingdom.",
			"Choose your starting Path. Unite the factions that govern Pathordia.",
			"Beefcakes Pump iron. Get stronger.",
			"Gourmands Create Ingredients. Cook up Golems.",
			"Refusemancers Recycle Garbage. Keep the kingdom running.",
			"Necrocrats File... paperwork?",
			"Open packs.", "Help the people of Pathordia.", "Defeat dungeons.", "Win drafts.",
			"Build your collection:",
			"Level up.", "Gear up.", "Combine Paths.",
			"Master the cards and save the kingdom.",
			"A single-player deckbuilding RPG adventure Wishlist now on Steam Coming soon to Steam",
		]:
			assert_true(words.contains(wanted), "%s says \"%s\"" % [edit_name, wanted])
	for edit_name: String in MASTERS + [TEASER]:
		var lower: String = _words(_edit(edit_name)).to_lower()
		for banned: String in ["primm", "puzzle", "free the four lands", "rogue", "multiplayer", "welcome to pathordia"]:
			assert_false(lower.contains(banned), "%s does not say \"%s\"" % [edit_name, banned])
		assert_true(lower.contains("the wayward path"), "%s names the game" % edit_name)


func test_no_stamp_graphic_and_few_cuts() -> void:
	for edit_name: String in MASTERS + [TEASER]:
		var edit: Dictionary = _edit(edit_name)
		for caption: Variant in (edit["v6"] as Dictionary)["captions"] as Array:
			assert_ne(str((caption as Dictionary).get("kind", "line")), "stamp", "%s has no stamped text graphic" % edit_name)
	for edit_name: String in MASTERS:
		var edit: Dictionary = _edit(edit_name)
		var hard: int = -1
		for clip: Variant in edit["timeline"] as Array:
			if str((clip as Dictionary).get("transition", "cut")) != "crossfade":
				hard += 1
		assert_lte(hard, 20, "%s has at most 20 hard cuts (it has %d)" % [edit_name, hard])
		assert_lte(_seconds(edit), 70.0, "%s is at most 70 s" % edit_name)
		assert_gte(_seconds(edit), 55.0, "%s is about a minute" % edit_name)
	assert_almost_eq(_seconds(_edit(TEASER)), 30.0, 2.0, "the teaser is about 30 s")


func test_the_two_masters_differ_only_in_the_score() -> void:
	var a: Dictionary = _edit(MASTERS[0])
	var b: Dictionary = _edit(MASTERS[1])
	assert_eq(JSON.stringify(a["timeline"]), JSON.stringify(b["timeline"]), "the same cut")
	assert_ne(str((a["v6"] as Dictionary)["score"]), str((b["v6"] as Dictionary)["score"]), "two scores")
