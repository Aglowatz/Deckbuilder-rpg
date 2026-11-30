extends GutTest
## Nov 29 (Part B): the Shuffle House.
##   B.1 the Puzzle Tables' prizes: no "your Path's Pack" (table 2 pays one pack of each Path), rising table by table; and no other
##       reward in the game follows the Path the player chose at the start.
##   B.2 every small NPC icon is framed on the face (`PortraitFace`).
##   B.3 table 5, "All In": Hal destroys one non-Infrastructure card a turn by a fixed shuffle (`HousePick`); no fold, no sweep.

const P := Affinity.Type
const PATH_PACKS: Array[String] = ["path_beefcake", "path_gourmand", "path_necrocrat", "path_refusemancer"]

var content: ContentSet


func before_all() -> void:
	content = ContentLibrary.load_all()


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(P.GOURMAND)
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))


func after_each() -> void:
	# a finished puzzle bout leaves its result for the town to show: not for the next test's town
	Session.pending_arena_result = {}
	Session.pending_level_ups.clear()


# ---- B.1 the prizes -----------------------------------------------------------------------------------------------------------------


func _packs_of(reward: Dictionary) -> Array[String]:
	var packs: Array[String] = []
	if reward.has("pack"):
		packs.append(str(reward["pack"]))
	for pack: Variant in reward.get("packs", []) as Array:
		packs.append(str(pack))
	return packs


func _pack_value(reward: Dictionary) -> int:
	var total: int = 0
	for id: String in _packs_of(reward):
		total += PackCatalog.find(id).price
	return total


func test_no_puzzle_prize_follows_the_players_path() -> void:
	for id: String in DeckPuzzles.ids():
		var reward: Dictionary = DeckPuzzles.row(id)["reward"] as Dictionary
		for pack: String in _packs_of(reward):
			assert_ne(pack, "primary", "%s: no 'your Path's Pack'" % id)
			assert_not_null(PackCatalog.find(pack), "%s: %s is a real pack" % [id, pack])


func test_table_two_pays_one_pack_of_each_path() -> void:
	var reward: Dictionary = DeckPuzzles.row(DeckPuzzles.ids()[1])["reward"] as Dictionary
	var packs: Array[String] = _packs_of(reward)
	packs.sort()
	assert_eq(packs, PATH_PACKS, "four packs: one of each Path")
	assert_string_contains(", ".join(DraftHubScreen.pack_list_words(reward["packs"] as Array)), "one pack of each Path")


func test_the_prizes_rise_table_by_table_and_the_last_is_the_best() -> void:
	var last_gold: int = 0
	var last_xp: int = 0
	var last_value: int = 0
	for id: String in DeckPuzzles.ids():
		var reward: Dictionary = DeckPuzzles.row(id)["reward"] as Dictionary
		assert_gt(int(reward["gold"]), last_gold, "%s: more gold than the table before" % id)
		assert_gt(int(reward["xp"]), last_xp, "%s: more XP" % id)
		assert_gt(_pack_value(reward), last_value, "%s: packs worth more (%d gold at the shop)" % [id, _pack_value(reward)])
		last_gold = int(reward["gold"])
		last_xp = int(reward["xp"])
		last_value = _pack_value(reward)
	var best: Dictionary = DeckPuzzles.row(DeckPuzzles.ids()[4])["reward"] as Dictionary
	assert_true(_packs_of(best).has(PackRules.PRISMATIC_ID), "table 5 pays Prismatic Packs")


func test_winning_a_table_pays_every_pack_of_its_prize_whatever_the_players_path() -> void:
	for path: Affinity.Type in [P.GOURMAND, P.NECROCRAT]:
		Session.new_game()
		Session.ensure_game(path)
		Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))
		Session.set_flag(DeckPuzzles.won_flag(DeckPuzzles.ids()[0]))
		var id: String = DeckPuzzles.ids()[1]
		var before: Dictionary = {}
		for pack: String in PATH_PACKS:
			before[pack] = Session.profile.pack_count(pack)
		var context: BattleContext = Session.make_arena_battle(id)
		context.game._end_game(0, false)
		var result: Dictionary = Session.resolve_arena_battle(context)
		assert_true(bool(result["first_clear"]))
		for pack: String in PATH_PACKS:
			assert_eq(Session.profile.pack_count(pack), int(before[pack]) + 1, "%s: one %s" % [Affinity.display_name(path), pack])


func test_a_prismatic_prize_before_primm_is_paid_gilded() -> void:
	# the last table opens after Primm; a save that reaches it another way still never gets a Prismatic Pack early
	var encounter: ArenaEncounter = DeckPuzzles.find(DeckPuzzles.ids()[4])
	var context: BattleContext = Session.make_arena_battle(encounter.id)
	context.game._end_game(0, false)
	var prismatic: int = Session.profile.pack_count(PackRules.PRISMATIC_ID)
	var result: Dictionary = Session.resolve_arena_battle(context)
	assert_eq(Session.profile.pack_count(PackRules.PRISMATIC_ID), prismatic, "no Prismatic Pack before Primm")
	assert_false(((result["reward"] as Dictionary)["packs"] as Array).has(PackRules.PRISMATIC_ID))


func test_no_reward_anywhere_names_the_players_own_path() -> void:
	# the Grand Clashatorium's prizes
	for encounter: ArenaEncounter in ArenaDefs.all():
		assert_ne(str(encounter.reward.get("pack", "")), "primary", "%s: no own-Path pack" % encounter.id)
		assert_false((encounter.reward.get("essence", {}) as Dictionary).has("primary"), "%s: no own-Path essence" % encounter.id)
		var beef: Dictionary = ArenaScenario.resolve_reward(encounter, P.BEEFCAKE, 0)
		var necro: Dictionary = ArenaScenario.resolve_reward(encounter, P.NECROCRAT, 0)
		assert_eq(str(beef), str(necro), "%s pays the same whatever the Path" % encounter.id)
	# the level track and the milestones
	for level: int in range(1, ProgressionTable.MAX_LEVEL + 1):
		for grant: Dictionary in ProgressionTable.row(level).grants:
			if str(grant.get("kind", "")) != "pack":
				continue
			assert_false(["path", "gilded", "primary"].has(str(grant["pack"])), "L%d names its pack outright (%s)" % [level, str(grant["pack"])])
			assert_eq(ProgressionTable.pack_id(grant, P.BEEFCAKE), ProgressionTable.pack_id(grant, P.REFUSEMANCER), "L%d: the same pack for every Path" % level)
			assert_not_null(PackCatalog.find(ProgressionTable.pack_id(grant, P.GOURMAND)))
	for milestone: Dictionary in Bestiary.MILESTONES + Session.COLLECTION_MILESTONES:
		if milestone.has("pack"):
			assert_false(["path", "gilded", "primary"].has(str(milestone["pack"])))
			assert_not_null(PackCatalog.find(str(milestone["pack"])), "%s is a real pack" % str(milestone["pack"]))
	assert_eq(ProgressionTable.pack_id({"pack": "path"}, P.NECROCRAT), PackRules.GENERAL_1_ID, "an old 'path' grant is a General Pack now")


# ---- B.2 faces --------------------------------------------------------------------------------------------------------------------


func test_every_portrait_has_a_face_square_inside_the_picture() -> void:
	var dir: DirAccess = DirAccess.open(Portraits.OUT_DIR)
	assert_not_null(dir)
	var pictures: int = 0
	for file: String in dir.get_files():
		if not file.ends_with(".webp.import"):
			continue
		var id: String = file.trim_suffix(".webp.import")
		pictures += 1
		assert_true(PortraitFace.has_square(id), "%s has its own face square (run tools/portrait_faces.py for new art)" % id)
		var square: Array[float] = PortraitFace.square(id)
		assert_between(square[2], 0.3, 1.0, "%s: a sensible size" % id)
		assert_gte(square[0], 0.0)
		assert_lte(square[0] + square[2], 1.001, "%s: inside the picture" % id)
		assert_lte(square[1] + square[2] * 2.0 / 3.0, 1.001, "%s: inside a 2:3 picture" % id)
		assert_lte(square[1], 0.3, "%s: the square starts in the top third, where the head is" % id)
	assert_gt(pictures, 100)


func test_the_face_icon_is_a_square_cut_from_the_top_of_the_portrait() -> void:
	var face: AtlasTexture = PortraitFace.texture("NPC-AGNES") as AtlasTexture
	assert_not_null(face)
	assert_almost_eq(face.region.size.x, face.region.size.y, 0.01, "a square")
	var full: Texture2D = Portraits.texture_for("NPC-AGNES")
	assert_lt(face.region.size.x, float(full.get_width()) * 0.8, "tighter than the whole width: the head fills the icon")
	assert_lt(face.region.position.y + face.region.size.y * 0.5, float(full.get_height()) * 0.35, "its middle is in the top third (the old icon showed the picture's middle)")
	assert_null(PortraitFace.texture("NPC-NOBODY-AT-ALL"))
	# an expression without a square of its own uses the base picture's
	assert_eq(PortraitFace.square("NPC-AGNES", "nosuch"), PortraitFace.square("NPC-AGNES"))


func test_the_crowd_row_shows_faces() -> void:
	var screen: DraftHubScreen = DraftHubScreen.for_state("", {}) as DraftHubScreen
	add_child_autofree(screen)
	await wait_frames(2)
	screen._choose_mode(DraftHubScreen.DAILY)
	await wait_frames(2)
	var row: Node = screen.find_child("Faces", true, false)
	assert_not_null(row)
	assert_gt(row.get_child_count(), 4)
	for frame: Node in row.get_children():
		var picture: TextureRect = frame.get_child(0) as TextureRect
		assert_true(picture.texture is AtlasTexture, "%s is cut to the face" % picture.name)
		var region: Rect2 = (picture.texture as AtlasTexture).region
		var id: String = str(picture.name).trim_prefix("Face_")
		assert_eq(region, PortraitFace.region(id, Vector2((picture.texture as AtlasTexture).atlas.get_width(), (picture.texture as AtlasTexture).atlas.get_height())))


# ---- B.3 Hal's pick ---------------------------------------------------------------------------------------------------------------


func _game(cards: Dictionary = {"BAS-B": 45}, seed_value: int = 11) -> GameState:
	var encounter: ArenaEncounter = DeckPuzzles.find("deckpuzzle_all_in")
	var profile: PlayerProfile = PlayerSpec.make(ZoneDecks.from_recipe(content, "test", cards), DeckPuzzles.level_of(encounter.id)).profile(content)
	return ArenaScenario.build_game(content, encounter, profile, ZoneDecks.from_recipe(content, "test", cards), seed_value)


func _hal_modifier(game: GameState) -> Modifier:
	for modifier: Modifier in game.players[1].modifiers.modifiers:
		if modifier.kind == Modifier.Kind.HOUSE_PICK_DESTROY:
			return modifier
	return null


func test_the_shuffle_is_fixed_and_spreads_over_the_table() -> void:
	var first: Array[int] = []
	for turn: int in range(1, 13):
		first.append(HousePick.index(52, turn, 6))
	var again: Array[int] = []
	for turn: int in range(1, 13):
		again.append(HousePick.index(52, turn, 6))
	assert_eq(first, again, "the same seed, turn and count: the same place, every time")
	var seen: Dictionary = {}
	for turn: int in range(1, 200):
		var at: int = HousePick.index(52, turn, 6)
		assert_between(at, 0, 5)
		seen[at] = true
	assert_eq(seen.size(), 6, "every place comes up over a long bout")
	assert_eq(HousePick.index(52, 3, 0), -1, "an empty table loses nothing")
	assert_eq(HousePick.index(52, 3, 1), 0, "a lone card is always the one")


func test_hals_pick_is_the_same_whatever_the_games_dice_do() -> void:
	var lost: Array[String] = []
	for seed_value: int in [11, 222, 3333]:
		var game: GameState = _game({"BAS-B": 45}, seed_value)
		var made: Array[CardInstance] = []
		for index: int in range(5):
			made.append(game.create_token(0, TokenRegistry.data("T-16")))
		var modifier: Modifier = _hal_modifier(game)
		assert_not_null(modifier)
		game.players[1].turns_taken = 1
		var picked: CardInstance = HousePick.pick(game, 0, modifier.value2, 1)
		lost.append(str(made.find(picked)))
	assert_eq(lost[0], lost[1], "the same place in three bouts with different seeds")
	assert_eq(lost[1], lost[2])


func test_hal_takes_units_tools_wonders_and_traps_but_never_infrastructure() -> void:
	var game: GameState = _game()
	var me: PlayerState = game.players[0]
	var infrastructure: int = me.infrastructure.size()
	assert_true(HousePick.pool(me).is_empty(), "nothing in play: nothing to take")
	var unit: CardInstance = game.create_token(0, TokenRegistry.data("T-16"))
	assert_eq(HousePick.pool(me).size(), 1)
	for card: CardInstance in me.infrastructure:
		assert_false(HousePick.pool(me).has(card), "Infrastructure is never in the count")
	# a set trap counts, after the cards on the field, and goes to the Refuse Pile unsprung
	var trap: CardInstance = null
	for card: CardInstance in me.deck + me.hand:
		if trap == null:
			trap = card
	me.deck.erase(trap)
	me.hand.erase(trap)
	me.traps.append(trap)
	var pool: Array[CardInstance] = HousePick.pool(me)
	assert_eq(pool, [unit, trap] as Array[CardInstance], "counted in the order they came into play, traps last")
	assert_true(game.destroy_controlled(trap))
	assert_false(me.traps.has(trap))
	assert_true(game.destroy_controlled(unit))
	assert_true(HousePick.pool(me).is_empty())
	assert_eq(me.infrastructure.size(), infrastructure)


func test_the_panel_says_how_hal_picks() -> void:
	var text: String = ""
	for rule: EncounterModifiers.Rule in EncounterModifiers.rules("arena:deckpuzzle_all_in"):
		if rule.name == "The House Collects":
			text = rule.text
			assert_eq(rule.modifiers.size(), 1)
			assert_eq(rule.modifiers[0].kind, Modifier.Kind.HOUSE_PICK_DESTROY)
			assert_eq(rule.modifiers[0].value, 1, "one card a turn")
	assert_string_contains(text, "never Infrastructure")
	assert_string_contains(text, "order they came into play")
	assert_string_contains(text, "same turn with the same number of cards")
	assert_true(EncounterModifiers.problems().is_empty(), "the rules load cleanly: %s" % str(EncounterModifiers.problems()))
	var hint: String = DeckPuzzles.hint("deckpuzzle_all_in")
	assert_false(hint.to_lower().contains("crowded") or hint.to_lower().contains("full table"), "the hint no longer points at the fold")


# ---- Part C.1: the Mutant Bee token shows bees --------------------------------------------------------------------------------------


func test_the_mutant_bee_token_wears_the_hives_own_picture() -> void:
	var found: bool = false
	for trigger: EncounterScripts.Trigger in EncounterScripts.triggers("Hive of Mutant Bees"):
		for effect: Dictionary in trigger.effects:
			if str(effect.get("kind", "")) != "summon":
				continue
			found = true
			var token: CardData = EncounterModifiers._token_of(effect, "Hive of Mutant Bees")
			assert_eq(token.display_name, "Mutant Bee")
			assert_eq(token.art_override, "res://assets/art/cards/TOK-MUTANTBEE.webp", "its own picture (Batch 22; the hive's Bestiary picture stood in before)")
			assert_true(ResourceLoader.exists(token.art_override), "the picture is in the game")
	assert_true(found, "the hive still swarms")
	assert_string_contains(FileAccess.get_file_as_string("res://docs/art/batch22.csv"), "TOK-MUTANTBEE")
