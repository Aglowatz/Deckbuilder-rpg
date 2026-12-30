extends GutTest
## Batch 26 (set up Dec 30, Part H2; nothing imported yet): the two repaints replace pictures that are in the game. Their rows
## are in docs/art_requests/batch26.csv and both slots are ready: an id of the key-art importer, a picture in the game of the
## slot's size, and the place in the game that shows it. `python tools/art/batch26_import.py --ready` checks the Drive side.

const SLOTS: Dictionary = {"STORY-WAKE-NIGHT": Vector2i(1792, 1008), "TITLE-KEYART-NIGHT": Vector2i(1920, 1080)}


func test_both_rows_are_in_the_request_file() -> void:
	var text: String = FileAccess.get_file_as_string("res://docs/art_requests/batch26.csv")
	assert_false(text.is_empty(), "docs/art_requests/batch26.csv is there")
	var lines: PackedStringArray = text.strip_edges().split("\n")
	assert_eq(lines.size(), 3, "a header and two rows")
	assert_string_contains(lines[0], "\"ID\",\"Asset\",\"Lock\",\"Image Description\"")
	for id: String in SLOTS:
		var found: bool = false
		for line: String in lines:
			if line.begins_with("\"%s\"," % id):
				found = true
				assert_string_contains(line, "\"REPAINT\"")
				assert_true(line.ends_with("\"Pending\"") or line.contains("\"imported"), id + ": waiting, or imported")
		assert_true(found, id)


func test_both_slots_are_in_the_game_and_are_importer_ids() -> void:
	var manifest: String = FileAccess.get_file_as_string("res://data/source/key_art_import_manifest.csv")
	for id: String in SLOTS:
		assert_string_contains(manifest, "\n%s," % id)
		assert_true(KeyArt.has(id), id + " is key art in the game")
		var texture: Texture2D = KeyArt.texture(id)
		assert_not_null(texture, id)
		if texture != null:
			assert_eq(Vector2i(texture.get_size()), SLOTS[id], id + ": the slot's size (the request asks for the same)")


func test_the_game_shows_both() -> void:
	assert_eq(StoryStills.WAKE_NIGHT, "STORY-WAKE-NIGHT")
	assert_eq(TitleScreen.NIGHT_ID, "TITLE-KEYART-NIGHT")
