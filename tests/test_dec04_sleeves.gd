extends GutTest
## Dec 4, Part A: sleeves reworked and extended. No "Your Path's back" (a new game's first deck wears its Path's sleeve, another
## new deck its main Path's or the last pick, an old save's decks the matching Path sleeve); the arena's sleeve is its walrus host
## and the Shuffle House's is Octavia; a Full Art sleeve for each of the seven characters, unlocked with the medallion one; Primm,
## Prismatic (defeat Primm) and Path-ology (clear the Lab), which shimmers; the picker in pairs. The Dec 3 file holds the rest.

var _toasts_before: ToastLayer


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.GOURMAND)
	_toasts_before = Session.toasts


func after_each() -> void:
	Session.toasts = _toasts_before
	Session.draft = null


func after_all() -> void:
	Session.save_enabled = false
	Session.new_game()


func _listen() -> ToastLayer:
	var layer: ToastLayer = ToastLayer.new()
	add_child_autofree(layer)
	Session.toasts = layer
	return layer


func _ids_on(path: Affinity.Type, count: int) -> Array[String]:
	var result: Array[String] = []
	var ids: Array = Session.content.cards.keys()
	ids.sort()
	for id: Variant in ids:
		var card: CardData = Session.content.cards[id] as CardData
		if card != null and result.size() < count and card.paths().size() == 1 and card.paths()[0] == path and not card.is_token:
			result.append(card.id)
	return result


# ---- A1: no "Your Path's back" ------------------------------------------------------------------------------------------------


func test_a_new_games_first_deck_starts_in_the_sleeve_of_the_chosen_path() -> void:
	for path: Affinity.Type in Affinity.colored_types():
		Session.new_game()
		Session.ensure_game(path)
		assert_eq(Session.deck_box.decks[0].sleeve, Sleeves.path_sleeve(path), Affinity.display_name(path))
		assert_eq(Session.player_sleeve(), Sleeves.path_sleeve(path))
		assert_eq(Sleeves.art_id(Session.player_sleeve()), CardView.player_back_id(), "the same picture the game always showed")


func test_another_new_deck_starts_in_its_main_paths_sleeve() -> void:
	var necro: Array[String] = _ids_on(Affinity.Type.NECROCRAT, 12)
	necro.append_array(_ids_on(Affinity.Type.BEEFCAKE, 5))
	var index: int = Session.new_saved_deck("Mostly Necrocrat", necro)
	assert_true(index > 0)
	assert_eq(Session.deck_box.decks[index].sleeve, "necrocrat", "the Path with the most cards, not the hero's (Gourmand)")
	assert_eq(Sleeves.main_path_sleeve([] as Array[CardData]), "", "an empty deck has no main Path")


func test_a_new_deck_with_no_clear_main_path_starts_in_the_last_sleeve_picked() -> void:
	assert_true(Session.set_deck_sleeve(0, "dex"))
	var level: Array[String] = _ids_on(Affinity.Type.NECROCRAT, 6)
	level.append_array(_ids_on(Affinity.Type.BEEFCAKE, 6))
	var tied: int = Session.new_saved_deck("Two Paths level", level)
	assert_eq(Session.deck_box.decks[tied].sleeve, "dex", "two Paths level at the top: the last pick")
	var empty: int = Session.new_saved_deck("Empty")
	assert_eq(Session.deck_box.decks[empty].sleeve, "dex", "an empty deck: the last pick")
	# with no pick ever made, the hero's Path sleeve
	Session.new_game()
	Session.ensure_game(Affinity.Type.REFUSEMANCER)
	var first: int = Session.new_saved_deck("Empty")
	assert_eq(Session.deck_box.decks[first].sleeve, "refusemancer")


func test_a_deck_saved_into_a_new_slot_gets_its_main_paths_sleeve_and_an_old_one_keeps_its_own() -> void:
	var edited: Deck = Deck.new()
	for id: String in _ids_on(Affinity.Type.BEEFCAKE, 10):
		edited.cards.append(Session.card_by_id(id))
	var slot: int = Session.deck_box.free_slot(DeckSlots.SLOT_COUNT)
	var index: int = Session.save_deck_to_slot(slot, edited, "Beef")
	assert_true(index >= 0)
	assert_eq(Session.deck_box.decks[index].sleeve, "beefcake")
	assert_true(Session.set_deck_sleeve(index, "pathless"))
	for id: String in _ids_on(Affinity.Type.NECROCRAT, 30):
		edited.cards.append(Session.card_by_id(id))
	Session.save_deck_to_slot(slot, edited, "Beef")
	assert_eq(Session.deck_box.decks[index].sleeve, "pathless", "a sleeve the player chose is never changed for them")


func test_an_old_saves_decks_on_your_paths_back_get_the_matching_path_sleeve() -> void:
	Session.new_saved_deck("Second", _ids_on(Affinity.Type.NECROCRAT, 12))
	var data: Dictionary = JSON.parse_string(JSON.stringify(Session.to_dict())) as Dictionary
	for row: Variant in data["decks"] as Array:
		(row as Dictionary)["sleeve"] = ""  # what "Your Path's back" was in a Dec 3 save
	(data["sleeves"] as Dictionary)["last"] = ""
	Session.new_game()
	assert_true(Session.from_dict(data))
	assert_eq(Session.deck_box.decks.size(), 2)
	for saved: DeckBox.SavedDeck in Session.deck_box.decks:
		assert_eq(saved.sleeve, "gourmand", "the hero's Path sleeve: the deck looks the same as before")
	assert_eq(UiArt.texture(Sleeves.art_id("gourmand")), UiArt.texture(CardView.player_back_id()))
	# and a save from before sleeves altogether (no "sleeve" key at all)
	for row: Variant in data["decks"] as Array:
		(row as Dictionary).erase("sleeve")
	data.erase("sleeves")
	Session.new_game()
	assert_true(Session.from_dict(data))
	assert_eq(Session.deck_box.decks[0].sleeve, "gourmand")


func test_no_deck_is_ever_saved_without_a_sleeve() -> void:
	Session.deck_box.decks[0].sleeve = Sleeves.DEFAULT
	var data: Dictionary = Session.to_dict()
	Session.dress_decks()
	assert_eq(Session.deck_box.decks[0].sleeve, "gourmand")
	assert_true(data.has("decks"))
	assert_false(Sleeves.is_unlocked(Sleeves.DEFAULT, Session.flags), "\"not set\" is not a sleeve")
	assert_false(Sleeves.ids().has(Sleeves.DEFAULT))


func test_the_draft_deck_keeps_defaulting_to_the_last_pick_and_is_never_bare() -> void:
	Session.gold = 5000
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))
	assert_true(Session.start_draft(DraftArena.CLASSIC_ID, [int(Affinity.Type.GOURMAND)] as Array[int]))
	assert_eq(Session.draft.sleeve, "gourmand", "no pick yet: the hero's Path sleeve")
	Session.draft = null
	Session.set_deck_sleeve(0, "dex")
	assert_true(Session.start_draft(DraftArena.CLASSIC_ID, [int(Affinity.Type.GOURMAND)] as Array[int]))
	assert_eq(Session.draft.sleeve, "dex", "the last pick")


func test_the_words_your_paths_back_are_gone_from_the_game() -> void:
	for path: String in ["res://core/data/sleeves.gd", "res://ui/widgets/sleeve_picker.gd", "res://ui/town/deckbuilder_screen.gd", "res://ui/draft/draft_screen.gd"]:
		var text: String = FileAccess.get_file_as_string(path)
		for line: String in text.split("\n"):
			if line.strip_edges().begins_with("#"):
				continue
			assert_false(line.contains("Your Path's back") or line.contains("Path's own back"), "%s: %s" % [path, line.strip_edges()])


# ---- A2: the two hosts --------------------------------------------------------------------------------------------------------


func test_the_arena_sleeve_is_its_walrus_host_and_the_shuffle_house_sleeve_is_octavia() -> void:
	assert_eq(Sleeves.display_name("clashatorium"), "Announcer Grand Bellows")
	assert_eq(Sleeves.display_name("shuffle_house"), "Octavia Eightfold")
	# Bellows is the Grand Clashatorium's own host, and a walrus (not Maurice of the Shuffled Halls)
	var npcs: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/npcs/npcs.json")) as Array
	var found: bool = false
	for entry: Variant in npcs:
		var npc: Dictionary = entry as Dictionary
		if str(npc.get("id", "")) == "NPC-BELLOWS":
			found = true
			assert_eq(str(npc["name"]), "Announcer Grand Bellows")
			assert_eq(str(npc["species"]), "walrus")
			assert_true(str(npc["location"]).contains("Arena"))
	assert_true(found)
	# the same unlocks as before
	assert_eq(str(Sleeves.row("clashatorium")["unlock"]), Sleeves.ARENA)
	assert_eq(str(Sleeves.row("shuffle_house")["unlock"]), Sleeves.HALLS)
	var builder: String = FileAccess.get_file_as_string("res://tools/build_temp_sleeves.py")
	assert_true(builder.contains("\"UI-SLEEVE-CLASHATORIUM\": (\"UI-CARDBACK-C\", 0.0, 0.25, 0.80, (\"portrait\", \"NPC-BELLOWS\")"), "the stand-in shows Bellows")
	assert_true(builder.contains("(\"portrait\", \"NPC-OCTAVIA\")"), "the stand-in shows Octavia")


# ---- A3: Full Art -------------------------------------------------------------------------------------------------------------


func test_every_character_sleeve_has_a_full_art_twin_with_the_same_unlock() -> void:
	var characters: Array[String] = Sleeves.character_sleeves()
	assert_eq(characters.size(), 7, "Flex, the Grand Chef, Agnes, Compostella, the walrus, Octavia and Primm")
	for id: String in characters:
		var full: String = Sleeves.full_of(id)
		assert_true(Sleeves.exists(full), "%s has a Full Art sleeve" % id)
		assert_true(Sleeves.is_full_art(full))
		assert_eq(Sleeves.medallion_of(full), id)
		assert_eq(Sleeves.display_name(full), "%s (Full Art)" % Sleeves.display_name(id))
		assert_eq(Sleeves.unlock_flags(full), Sleeves.unlock_flags(id), "%s unlocks at the same time" % full)
		assert_eq(Sleeves.source(full), Sleeves.source(id))
		assert_true(UiArt.has(Sleeves.art_id(full)), "%s has a picture" % full)
		assert_ne(Sleeves.art_id(full), Sleeves.art_id(id))
		var picture: Texture2D = UiArt.texture(Sleeves.art_id(full))
		assert_almost_eq(float(picture.get_width()) / float(picture.get_height()), 683.0 / 1024.0, 0.01, "a card back's shape")
		# unlocking: neither before, both after
		var flags: Dictionary = {}
		assert_false(Sleeves.is_unlocked(id, flags) or Sleeves.is_unlocked(full, flags))
		for flag_name: String in Sleeves.unlock_flags(id):
			flags[flag_name] = true
		assert_true(Sleeves.is_unlocked(id, flags) and Sleeves.is_unlocked(full, flags))
	for id: String in ["beefcake", "dex", "prismatic", "pathology"]:
		assert_eq(Sleeves.full_of(id), "", "%s is no character" % id)


# ---- A4: Primm, Prismatic, Path-ology ----------------------------------------------------------------------------------------


func test_defeating_primm_unlocks_primm_its_full_art_and_prismatic_with_one_notice() -> void:
	var toasts: ToastLayer = _listen()
	for id: String in ["primm", "primm_full", "prismatic"]:
		assert_false(Session.sleeve_unlocked(id))
	Session.set_flag(&"primm_defeated")
	for id: String in ["primm", "primm_full", "prismatic"]:
		assert_true(Session.sleeve_unlocked(id), id)
		assert_true(Session.sleeves_known.has(id))
	assert_false(Session.sleeve_unlocked("pathology"), "the Lab is another matter")
	var notices: Array[String] = []
	for words: String in toasts.history:
		if words.begins_with("New card sleeve"):
			notices.append(words)
	assert_eq(notices.size(), 1, "one notice for the three: %s" % str(notices))
	assert_true(notices[0].contains("Primm, with its Full Art") and notices[0].contains("Prismatic"), notices[0])
	Session.check_feats()
	Session.set_flag(&"another_flag")
	assert_eq(toasts.history.count(notices[0]), 1, "shown once")


func test_clearing_the_lab_unlocks_the_pathology_sleeve() -> void:
	var toasts: ToastLayer = _listen()
	assert_false(Session.sleeve_unlocked("pathology"))
	Session.set_flag(PathologyLab.FLAG_CLEARED)
	assert_true(Session.sleeve_unlocked("pathology"))
	assert_true(toasts.history.has(Sleeves.unlock_notice("pathology")))
	assert_eq(Sleeves.FLAG_LAB, str(PathologyLab.FLAG_CLEARED))
	assert_true(Session.set_deck_sleeve(0, "pathology"))
	assert_eq(CardView.player_sleeve_back_id(), "UI-SLEEVE-PATHOLOGY")


func test_an_old_save_that_already_meets_a_condition_has_the_sleeves_on_load_without_notices() -> void:
	var data: Dictionary = JSON.parse_string(JSON.stringify(Session.to_dict())) as Dictionary
	var flags: Dictionary = data["flags"] as Dictionary
	flags["primm_defeated"] = true
	flags[str(PathologyLab.FLAG_CLEARED)] = true
	flags[str(ZoneCompletion.flag_name(GainlandsZone.ID))] = true
	data["sleeves"] = {"known": ["flex"], "last": ""}  # a Dec 3 save: it knew the medallion sleeve only
	var toasts: ToastLayer = _listen()
	Session.new_game()
	Session.toasts = toasts
	assert_true(Session.from_dict(data))
	for id: String in ["flex", "flex_full", "primm", "primm_full", "prismatic", "pathology"]:
		assert_true(Session.sleeve_unlocked(id), id)
		assert_true(Session.sleeves_known.has(id), id)
		assert_true(Session.set_deck_sleeve(0, id), "%s can be worn" % id)
	for words: String in toasts.history:
		assert_false(words.begins_with("New card sleeve"), "a loading save takes them quietly: %s" % words)


func test_only_the_pathology_sleeve_shimmers_in_the_picker_and_on_the_draw_pile() -> void:
	for id: String in Sleeves.ids():
		assert_eq(Sleeves.has_shimmer(id), id == "pathology", id)
	assert_true(ResourceLoader.exists(SleeveShimmer.SHADER))
	var plain: TextureRect = SleevePicker.thumb("dex", 100.0)
	add_child_autofree(plain)
	assert_false(SleeveShimmer.is_on(plain))
	var holo: TextureRect = SleevePicker.thumb("pathology", 100.0)
	add_child_autofree(holo)
	assert_true(SleeveShimmer.is_on(holo), "the picture of the Path-ology sleeve shimmers")
	assert_eq(holo.material, SleeveShimmer.material(), "one shared material: no cost per picture")
	# cheap: one texture read, no screen texture, no loops
	var code: String = FileAccess.get_file_as_string(SleeveShimmer.SHADER)
	assert_eq(code.count("texture("), 1)
	assert_false(code.contains("hint_screen_texture") or code.contains("for (") or code.contains("for("))
	# Reduce motion holds it still
	var before: bool = Settings.reduce_motion
	Settings.reduce_motion = true
	assert_eq(float(SleeveShimmer.material().get_shader_parameter("speed")), 0.0)
	Settings.reduce_motion = false
	assert_eq(float(SleeveShimmer.material().get_shader_parameter("speed")), 1.0)
	Settings.reduce_motion = before
	# the draw pile: the human's top back shimmers when the deck wears it, and only then
	Session.set_flag(PathologyLab.FLAG_CLEARED)
	Session.set_deck_sleeve(0, "pathology")
	var pile_code: String = FileAccess.get_file_as_string("res://ui/battle/deck_pile.gd")
	assert_true(pile_code.contains("SleeveShimmer.apply(picture, CardView.player_sleeve_id())"))
	assert_eq(CardView.player_sleeve_id(), "pathology")
	var top: TextureRect = TextureRect.new()
	add_child_autofree(top)
	assert_true(SleeveShimmer.apply(top, CardView.player_sleeve_id()))
	Session.set_deck_sleeve(0, "dex")
	assert_false(SleeveShimmer.apply(top, CardView.player_sleeve_id()))
	assert_null(top.material)


# ---- A5: the picker -----------------------------------------------------------------------------------------------------------


func test_the_picker_shows_every_sleeve_with_each_full_art_beside_its_medallion() -> void:
	var ids: Array[String] = Sleeves.ids()
	for id: String in Sleeves.character_sleeves():
		var at: int = ids.find(id)
		assert_eq(ids[at + 1], Sleeves.full_of(id), "%s: its Full Art is the next tile" % id)
		assert_eq(at / Sleeves.PICKER_COLUMNS, (at + 1) / Sleeves.PICKER_COLUMNS, "%s and its Full Art are in the same row" % id)
	var host: Control = Control.new()
	host.size = Vector2(1920, 1080)
	add_child_autofree(host)
	var picker: SleevePicker = SleevePicker.open(host, "Test", Session.shown_sleeve(""), Session.flags)
	await wait_process_frames(3)
	assert_eq(picker.tiles.size(), 22)
	assert_eq((picker.find_child("Grid", true, false) as GridContainer).columns, 8)
	var panel: Control = picker.find_child("Panel", true, false) as Control
	assert_true(panel.size.x <= 1920.0 - 40.0 and panel.size.y <= 1080.0 - 40.0, "the grown picker fits a 1920x1080 screen (%s)" % str(panel.size))
	assert_true(panel.size.y * (720.0 / 1080.0) <= 720.0, "and the same layout scaled to 1280x720")
	# the tile of the deck's own sleeve is marked, and there is one
	assert_not_null((picker.tiles["gourmand"] as Control).find_child("InUse", true, false))
	# side by side on the screen, the Full Art named by a chip
	var left: Control = picker.tiles["flex"] as Control
	var right: Control = picker.tiles["flex_full"] as Control
	assert_almost_eq(left.global_position.y, right.global_position.y, 1.0)
	assert_true(right.global_position.x > left.global_position.x and right.global_position.x - left.global_position.x < SleevePicker.TILE.x + 20.0)
	assert_not_null(right.find_child("FullArt", true, false))
	assert_null(left.find_child("FullArt", true, false))
	# a locked one keeps its "how to unlock" words, in the tile's hover and in the line under the grid
	var locked: FancyButton = picker.tiles["primm_full"] as FancyButton
	assert_true(bool(locked.get_meta(&"locked")))
	assert_not_null(locked.find_child("Padlock", true, false))
	assert_true(locked.tooltip_text.contains("Defeat Primm."))
	locked.mouse_entered.emit()
	assert_eq(picker.info.text, "Primm (Full Art)  -  Locked. Defeat Primm.")
	(picker.tiles["pathology"] as FancyButton).mouse_entered.emit()
	assert_eq(picker.info.text, "Path-ology  -  Locked. Clear the Path-ology Lab.")
	assert_false(picker.choose("pathology"), "and cannot be chosen")
	# the count in the subtitle
	assert_true((picker.find_child("Subtitle", true, false) as Label).text.contains("6 of 22 sleeves unlocked"))
	picker.close()


func test_every_new_sleeve_has_a_stand_in_picture_and_a_batch_23_row() -> void:
	var rows: PackedStringArray = FileAccess.get_file_as_string("res://docs/art/batch23.csv").split("\n")
	var requested: Array[String] = []
	for line: String in rows:
		requested.append(line.split(",")[0])
	for id: String in Sleeves.unlockable():
		assert_true(UiArt.has(Sleeves.art_id(id)), "%s has a picture" % id)
		assert_true(Sleeves.is_temporary_art(id), "%s is a stand-in until Batch 23" % id)
		assert_has(requested, Sleeves.art_id(id), "%s is asked for in Batch 23" % id)
	for token: String in ["TOK-BLASTDOOR", "TOK-SAFETYBAR", "TOK-GYMGOLEM"]:
		assert_has(requested, token)
	assert_eq(requested.count("UI-SLEEVE-FLEX"), 1)


# ---- The owner's rule: the starting Path decides only the starting deck -------------------------------------------------------


func test_what_follows_your_path_reads_the_deck_in_use_not_the_starting_path() -> void:
	# the hero started on Gourmand; the deck in use is rebuilt as mostly Necrocrat
	assert_eq(Session.profile.primary_affinity, Affinity.Type.GOURMAND)
	assert_eq(Session.deck_main_path(), Affinity.Type.GOURMAND, "the starter deck is its own Path's")
	var rebuilt: Deck = Deck.new()
	for id: String in _ids_on(Affinity.Type.NECROCRAT, 14):
		rebuilt.cards.append(Session.card_by_id(id))
	for id: String in _ids_on(Affinity.Type.GOURMAND, 4):
		rebuilt.cards.append(Session.card_by_id(id))
	Session.deck = rebuilt
	assert_eq(Session.deck_main_path(), Affinity.Type.NECROCRAT)
	# the zone that works against Necrocrat warns this deck; the one that works against Gourmand no longer does
	var warned: Array[String] = []
	for zone_id: String in Gatekeepers.IDS:
		if not ZoneEffects.rival_warning(zone_id, Session.deck_main_path()).is_empty():
			warned.append(zone_id)
		if ZoneEffects.for_zone(zone_id).rival == Affinity.Type.GOURMAND:
			assert_eq(ZoneEffects.rival_warning(zone_id, Session.deck_main_path()), "", "the starting Path is not what is warned about")
	assert_eq(warned.size(), 1)
	assert_eq(ZoneEffects.for_zone(warned[0]).rival, Affinity.Type.NECROCRAT)
	# a deck with no clear main Path is on no Path
	var level: Deck = Deck.new()
	for id: String in _ids_on(Affinity.Type.NECROCRAT, 5):
		level.cards.append(Session.card_by_id(id))
	for id: String in _ids_on(Affinity.Type.BEEFCAKE, 5):
		level.cards.append(Session.card_by_id(id))
	Session.deck = level
	assert_eq(Session.deck_main_path(), Affinity.Type.NEUTRAL)


func test_no_scene_reads_the_starting_path_for_the_warning_the_outline_or_the_well() -> void:
	for path: String in ["res://world/zone/zone_scene.gd", "res://world/style/occlusion_fader.gd"]:
		assert_false(FileAccess.get_file_as_string(path).contains("primary_affinity"), path)
	var town: String = FileAccess.get_file_as_string("res://world/town_scene.gd")
	var at: int = town.find("func _use_well()")
	assert_true(town.substr(at, 200).contains("Session.deck_main_path()"))


func test_every_face_down_card_of_the_player_wears_the_sleeve_of_the_deck_in_use() -> void:
	assert_true(Session.set_deck_sleeve(0, "dex"))
	var view: CardView = CardView.new()
	add_child_autofree(view)
	assert_eq(view.back_id(), "UI-CARDBACK-DEX", "not the back of the Path chosen at the start")
	view.set_meta("opponent_back", true)
	assert_eq(view.back_id(), "UI-CARDBACK-C", "the opponent's cards keep their own")
