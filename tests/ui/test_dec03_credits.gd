extends GutTest
## Dec 3, Part C.3 (release readiness): the credits and the licences. The in-game Credits name the creator and carry every notice
## a licence asks for; every icon author whose pictures are in the game is named (two were missing); the licence page that ships
## with the build names every third-party pack in `assets/`.


func _credits_text() -> String:
	var lines: PackedStringArray = []
	for paragraph: Array in CreditsPanel.paragraphs():
		lines.append(str(paragraph[1]) if paragraph.size() > 1 else str(paragraph[0]))
	return "\n".join(lines)


func test_the_credits_name_the_creator() -> void:
	assert_eq(CreditsPanel.creator(), "Alex Glowatz", "data/credits/credits.cfg")
	var text: String = _credits_text()
	assert_true(text.contains("A game by Alex Glowatz") or text.contains("Alex Glowatz"), "the Credits screen says who made the game")
	assert_true(text.contains("Game design, direction and production: Alex Glowatz"), "and what he did")


func test_the_credits_carry_the_notices_the_licences_ask_for() -> void:
	var text: String = _credits_text()
	assert_true(text.contains("Copyright (c) 2014-present Godot Engine contributors"), "the engine's copyright line")
	assert_true(text.contains("Permission is hereby granted, free of charge"), "the MIT text")
	assert_true(text.contains("FluidR3_GM by Frank Wen - MIT License"), "the soundfont's notice")
	assert_true(text.contains("Cinzel by Natanael Gama - SIL Open Font License 1.1"), "the title font")
	assert_true(text.contains("Alegreya Sans") and text.contains("SIL Open Font License 1.1"), "the body font")
	assert_true(text.contains("game-icons.net") and text.contains("CC BY 3.0"), "the icons' licence")
	assert_gt(Engine.get_copyright_info().size(), 20, "the engine's own third-party list is there to be shown")


func test_every_icon_author_in_the_game_is_named() -> void:
	# CC BY 3.0 asks for the author's name. One folder per author under assets/icons/game-icons.
	var text: String = _credits_text().to_lower()
	var folders: PackedStringArray = DirAccess.get_directories_at("res://assets/icons/game-icons/")
	assert_gte(folders.size(), 9, "author folders (%s)" % str(folders))
	for folder: String in folders:
		var name: String = folder.replace("-", " ")
		assert_true(text.contains(name), "the Credits name %s (icons under CC BY 3.0)" % name)


func test_the_licence_page_names_every_third_party_pack() -> void:
	var page: String = FileAccess.get_file_as_string("res://docs/release/THIRD_PARTY_LICENSES.md")
	if page.is_empty():
		pending("docs/ is not part of an exported build")
		return
	for word: String in ["Godot Engine", "MIT", "Cinzel", "Alegreya Sans", "SIL Open Font Licen", "game-icons.net", "CC BY 3.0", "KayKit", "Kenney", "Freesound", "CC0",
			"FluidR3_GM", "Frank Wen", "Caro Asercion", "Darkzaitzev", "Alex Glowatz"]:
		assert_true(page.contains(word), "the licence page names %s" % word)
	for folder: String in DirAccess.get_directories_at("res://assets/"):
		if folder.to_lower().begins_with("kaykit"):
			assert_true(page.contains("KayKit"), folder)
		elif folder.to_lower().begins_with("kenney"):
			assert_true(page.contains("Kenney"), folder)
		else:
			assert_true(["art", "audio", "fonts", "icon", "icons", "shaders"].has(folder), "assets/%s is a third-party pack the licence page does not know" % folder)
	for font_folder: String in DirAccess.get_directories_at("res://assets/fonts/"):
		assert_true(FileAccess.file_exists("res://assets/fonts/%s/OFL.txt" % font_folder), "%s keeps its licence file" % font_folder)
	assert_true(FileAccess.get_file_as_string("res://tools/export_windows.sh").contains("THIRD_PARTY_LICENSES.txt"), "the export ships the notices beside the game")
