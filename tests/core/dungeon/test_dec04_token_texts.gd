extends GutTest
## Dec 4, Part E2: every token an encounter rule or a scripted event puts on the table has the stats its own text says. The Squat
## Rack Sentinel's "0/4 Safety Bar" was a 0/1 and the Antechamber Sentry's "0/4 Blast Doors" were 0/1 (the borrowed token's own size:
## the rule named a size and never set it). This reads every rule of data/encounters/modifiers.json and every effect of
## data/encounters/encounter_scripts.json that names a token, builds the token as the game does, and compares it with the "N/M Name"
## in the rule's words.


func _specs(value: Variant, key: String, found: Array[Array], text: String = "") -> void:
	if value is Dictionary:
		var spec: Dictionary = value as Dictionary
		var words: String = str(spec.get("text", text))
		if spec.has("token"):
			found.append([key, spec, words])
		for child: Variant in spec.values():
			_specs(child, key, found, words)
	elif value is Array:
		for child: Variant in value as Array:
			_specs(child, key, found, text)


## The "N/M" written just before the token's name in `text` (singular or plural), or [] when the text names no size for it.
func _stated(text: String, token_name: String) -> Array[int]:
	var regex: RegEx = RegEx.new()
	var bare: String = token_name
	regex.compile("(\\d+)/(\\d+) (?:[A-Za-z']+ )?%s" % bare)
	var hit: RegExMatch = regex.search(text)
	if hit == null and bare.ends_with("y"):
		regex.compile("(\\d+)/(\\d+) %sies" % bare.substr(0, bare.length() - 1))
		hit = regex.search(text)
	if hit == null:
		return []
	return [int(hit.get_string(1)), int(hit.get_string(2))]


func test_every_encounter_token_has_the_stats_its_text_says() -> void:
	var found: Array[Array] = []
	for path: String in ["res://data/encounters/modifiers.json", "res://data/encounters/encounter_scripts.json"]:
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary
		for key: Variant in data.keys():
			_specs(data[key], str(key), found)
	assert_gt(found.size(), 40, "the two files name many tokens")
	var checked: int = 0
	var wrong: Array[String] = []
	for entry: Array in found:
		var spec: Dictionary = entry[1] as Dictionary
		var token: CardData = EncounterModifiers._token_of(spec, str(entry[0]))
		if token == null:
			wrong.append("%s: unknown token %s" % [entry[0], spec.get("token")])
			continue
		var stated: Array[int] = _stated(str(entry[2]), token.display_name)
		if stated.is_empty():
			continue
		checked += 1
		if stated != ([token.attack, token.defense] as Array[int]):
			wrong.append("%s: \"%s\" is a %d/%d, its text says %d/%d (%s)" % [entry[0], token.display_name, token.attack, token.defense, stated[0], stated[1], str(entry[2]).substr(0, 90)])
	assert_gt(checked, 25, "most rules name their token's size (%d checked)" % checked)
	assert_eq(wrong, [] as Array[String], "\n".join(wrong))


func test_the_safety_bar_the_gym_golem_and_the_blast_door_are_their_own_tokens_with_a_picture() -> void:
	var expected: Dictionary = {"TOK-SAFETYBAR": ["Safety Bar", 0, 4], "TOK-GYMGOLEM": ["Gym Golem", 2, 2], "TOK-BLASTDOOR": ["Blast Door", 0, 4]}
	var found: Array[Array] = []
	_specs(JSON.parse_string(FileAccess.get_file_as_string("res://data/encounters/modifiers.json")), "", found)
	var seen: Array[String] = []
	for entry: Array in found:
		var spec: Dictionary = entry[1] as Dictionary
		var id: String = str(spec.get("token_id", ""))
		if not expected.has(id):
			continue
		seen.append(id)
		var token: CardData = EncounterModifiers._token_of(spec, "test")
		assert_eq([token.display_name, token.attack, token.defense], expected[id] as Array, id)
		assert_eq(token.id, id)
		assert_true(ResourceLoader.exists(token.art_override), "%s has its stand-in picture (%s)" % [id, token.art_override])
		assert_eq(token.art_override, "res://assets/art/cards/%s.webp" % id, "the painted one will take the same file name")
	for id: String in expected.keys():
		assert_has(seen, id)
	# the Safety Bar and the Blast Door keep Wallflower: they block, they never attack
	for entry: Array in found:
		var spec: Dictionary = entry[1] as Dictionary
		if str(spec.get("token_id", "")) in ["TOK-SAFETYBAR", "TOK-BLASTDOOR"]:
			assert_true(EncounterModifiers._token_of(spec, "test").keywords.has(CardEnums.Keyword.WALLFLOWER))


func test_the_squat_rack_sentinel_starts_with_a_zero_four_safety_bar_on_the_table() -> void:
	var rules: Array[EncounterModifiers.Rule] = EncounterModifiers.rules("Squat Rack Sentinel")
	var text: String = ""
	for rule: EncounterModifiers.Rule in rules:
		if rule.name == "Safety Bar":
			text = rule.text
	assert_true(text.contains("0/4 Safety Bar"), text)
	# the real fight in Swolympus: one Safety Bar on its side of the table, 0/4 as the rule says
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.profile.intro_dungeon_cleared = true
	Session.dungeon_key = "S-BEEF"
	Session.dungeon_map = MainDungeons.build_map("S-BEEF")
	Session.mini_active = true
	Session.run = DungeonRun.enter(Session.profile, Session.deck)
	var room: DungeonMap.MapNode = null
	for node: DungeonMap.MapNode in Session.dungeon_map.nodes:
		if node.enemy_name == "Squat Rack Sentinel":
			room = node
	assert_not_null(room)
	var game: GameState = Session.make_dungeon_battle(room).game
	for _seat: int in range(2):
		if game.stage == GameState.Stage.MULLIGAN:
			game.apply_action(GameAction.make(GameAction.Type.KEEP_HAND, game.awaiting_player()))
	var bars: Array[CardInstance] = []
	for card: CardInstance in game.players[1].field:
		if card.data.display_name == "Safety Bar":
			bars.append(card)
	assert_eq(bars.size(), 1)
	assert_eq([game.get_attack(bars[0]), game.get_defense(bars[0])], [0, 4], "0/4 on the table (it showed 0/1)")
	Session.mini_active = false
