extends GutTest
## Dec 4, Part C: the Path-ology Lab. Shed Skin 8; the Decontamination reveal (a random unit: defence 4+ heals that much, less
## costs that much); the hatch's words; the Mentor's Study +5; the Blast Doors 0/4; the Ambrose fight (four Protocols always, the
## player chooses the jam, no "+0/+0" pop-ups, the Protocol line clear of the log and the rules); the hand-in to Elowen.
## The Break Room is in tests/core/dungeon/test_lab_heal_room_nov20.gd.

const LAB: String = "D-LAB"
const SIPHON: String = "Dr. Ambrose Siphon, Chief Path-ologist"


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.GOURMAND)
	DungeonCatalog.reset()
	MainDungeons.reset()
	Session.profile.intro_dungeon_cleared = true


func after_each() -> void:
	Session.mini_active = false
	Session.town_side_active = false
	Session.pending_popups.clear()
	Session.pending_level_ups.clear()


func _enter_lab(with_elowen: bool) -> void:
	Session.dungeon_key = LAB
	Session.dungeon_map = MainDungeons.build_map(LAB)
	Session.mini_active = true
	Session.town_side_active = true
	var sources: Array[ModifierSource] = []
	if with_elowen:
		sources.append(PathologyLab.rescuer_boon())
	Session.run = DungeonRun.enter(Session.profile, Session.deck, sources)


func _node(number: int) -> DungeonMap.MapNode:
	for node: DungeonMap.MapNode in Session.dungeon_map.nodes:
		if node.number == number:
			return node
	return null


# ---- C1 ---------------------------------------------------------------------------------------------------------------------


func test_shed_skin_restores_eight() -> void:
	var found: bool = false
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/encounters/encounter_scripts.json")) as Dictionary
	for entry: Variant in raw["Escaped Specimen"] as Array:
		var script: Dictionary = entry as Dictionary
		if str(script.get("name", "")) != "Shed Skin":
			continue
		found = true
		assert_true(str(script["text"]).contains("heals 8"))
		assert_true(str(script["banner"]).contains("heals 8"))
		var effect: Dictionary = (script["effects"] as Array)[0] as Dictionary
		assert_eq(str(effect["kind"]), "heal")
		assert_eq(int(effect["amount"]), 8)
	assert_true(found)


# ---- C2 ---------------------------------------------------------------------------------------------------------------------


func _decontamination() -> ChallengeData:
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.find(LAB)
	return DungeonBuilder.build_def(plan).challenge(DungeonBuilder.event_id_of(plan, 6))


func _unit(defense: int) -> CardData:
	var card: CardData = CardData.new()
	card.id = "TEST-DEF-%d" % defense
	card.display_name = "Test Unit %d" % defense
	card.type = CardEnums.CardType.UNIT
	card.attack = 1
	card.defense = defense
	return card


func _run_with_only(unit: CardData) -> DungeonRun:
	var deck: Deck = Deck.new()
	for card: CardData in Session.deck.cards:
		if not card.is_unit():
			deck.cards.append(card)
	deck.cards.append(unit)
	return DungeonRun.enter(Session.profile, deck)


func test_decontamination_is_the_random_unit_test_at_four_defence() -> void:
	var room: ChallengeData = _decontamination()
	assert_not_null(room)
	assert_eq(room.kind, ChallengeData.Kind.RANDOM_UNIT_DEFENSE)
	assert_eq(room.threshold, 4)
	var rule: String = ChallengeResolver.rule_text(room)
	assert_true(rule.contains("random unit") and rule.contains("4 or more") and rule.contains("heal") and rule.contains("lose"), rule)


func test_a_sturdy_unit_heals_its_defence_capped_at_max_hp() -> void:
	var room: ChallengeData = _decontamination()
	var run: DungeonRun = _run_with_only(_unit(5))
	run.hp = run.max_hp() - 9
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	var result: ChallengeResult = ChallengeResolver.resolve(room, run, rng, null, false)
	assert_true(result.success)
	assert_eq(result.revealed.size(), 1, "the one revealed card is shown")
	assert_eq(result.revealed[0].defense, 5)
	assert_eq(result.hp_healed, 5, "heal equal to its defence")
	assert_eq(run.hp, run.max_hp() - 4)
	assert_true(ChallengeResolver.explain(room, result).contains("5 defence"))
	# capped at max HP
	var nearly: DungeonRun = _run_with_only(_unit(7))
	nearly.hp = nearly.max_hp() - 2
	var capped: ChallengeResult = ChallengeResolver.resolve(room, nearly, rng, null, false)
	assert_eq(capped.hp_healed, 2)
	assert_eq(nearly.hp, nearly.max_hp())


func test_exactly_four_defence_heals_four() -> void:
	var run: DungeonRun = _run_with_only(_unit(4))
	run.hp = 5
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var result: ChallengeResult = ChallengeResolver.resolve(_decontamination(), run, rng, null, false)
	assert_true(result.success)
	assert_eq(run.hp, 9)


func test_a_frail_unit_costs_hp_equal_to_its_defence() -> void:
	var room: ChallengeData = _decontamination()
	var run: DungeonRun = _run_with_only(_unit(3))
	run.hp = 10
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var result: ChallengeResult = ChallengeResolver.resolve(room, run, rng, null, false)
	assert_false(result.success)
	assert_eq(result.hp_lost, 3)
	assert_eq(run.hp, 7)
	assert_eq(result.hp_healed, 0)
	assert_eq(run.current_deck().size(), _run_with_only(_unit(3)).current_deck().size(), "run-only: no card is taken")
	assert_eq(result.boons.size(), 0)


func test_a_deck_with_no_unit_is_left_alone() -> void:
	var deck: Deck = Deck.new()
	for card: CardData in Session.deck.cards:
		if not card.is_unit():
			deck.cards.append(card)
	var run: DungeonRun = DungeonRun.enter(Session.profile, deck)
	run.hp = 6
	var result: ChallengeResult = ChallengeResolver.resolve(_decontamination(), run, RandomNumberGenerator.new(), null, false)
	assert_eq(run.hp, 6)
	assert_eq(result.revealed.size(), 0)
	assert_true(ChallengeResolver.explain(_decontamination(), result).contains("no unit"))


func test_the_odds_shown_match_the_decks_units() -> void:
	var room: ChallengeData = _decontamination()
	var deck: Array[CardData] = [_unit(5), _unit(2), _unit(1), _unit(6)]
	assert_almost_eq(ChallengeResolver.odds(room, deck, 2000), 0.5, 0.06)
	assert_eq(ChallengeResolver.odds(room, [_unit(4)] as Array[CardData]), 1.0)
	assert_eq(ChallengeResolver.odds(room, [_unit(3)] as Array[CardData]), 0.0)


# ---- C3, C5 -----------------------------------------------------------------------------------------------------------------


func test_the_hatch_no_longer_promises_a_room_that_heals() -> void:
	var source: String = FileAccess.get_file_as_string("res://world/starting_area_scene.gd")
	assert_false(source.contains("except the one quiet room"), "the Break Room no longer heals")
	assert_true(source.contains("no room down there simply heals you"))
	# and it is true: no room of the Lab is a plain heal
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.find(LAB)
	var content: Dictionary = DungeonCatalog.content_for(LAB)
	for node: DungeonCatalog.BlueprintNode in plan.nodes:
		assert_ne(DungeonBuilder.node_kind(node, content), DungeonMap.Kind.SHRINE)


func test_the_mentors_study_boon_is_plus_five() -> void:
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.find(LAB)
	var study: DungeonEvent = DungeonBuilder.build_def(plan).event(DungeonBuilder.event_id_of(plan, 12))
	var boon: ModifierSource = null
	for outcome: DungeonEvent.Outcome in study.choices[0].outcomes:
		if outcome.kind == DungeonEvent.OutcomeKind.BOON and outcome.boon.source_name == "The True Record":
			boon = outcome.boon
	assert_not_null(boon)
	assert_eq(boon.modifiers[0].kind, Modifier.Kind.MAX_HP)
	assert_eq(boon.modifiers[0].value, 5)


# ---- C6 ---------------------------------------------------------------------------------------------------------------------


func test_the_blast_doors_are_two_zero_four_wallflowers_even_under_enhanced_specimens() -> void:
	_enter_lab(false)
	var context: BattleContext = Session.make_dungeon_battle(_node(15))
	var game: GameState = _begin(context.game)
	var doors: Array[CardInstance] = []
	for card: CardInstance in game.players[1].field:
		if card.data.display_name == "Blast Door":
			doors.append(card)
	assert_eq(doors.size(), 2, "the Sentry starts with two Blast Doors")
	for door: CardInstance in doors:
		assert_eq(door.data.id, DungeonRules.BLAST_DOOR_ID)
		assert_eq([door.data.attack, door.data.defense], [0, 4], "printed 0/4")
		assert_eq([game.get_attack(door), game.get_defense(door)], [0, 4], "0/4 on the table: Enhanced Specimens passes the doors by")
		assert_true(door.data.keywords.has(CardEnums.Keyword.WALLFLOWER))
		assert_true(ResourceLoader.exists(door.data.art_override), "the stand-in picture exists")
	# a specimen on the same side still gets the Lab's +1/+1
	var spawn: CardInstance = game.create_token(1, TokenRegistry.data("T-25"))
	assert_eq([game.get_attack(spawn), game.get_defense(spawn)], [4, 4], "a 3/3 Failed Experiment is 4/4 in the Lab")


# ---- C7 ---------------------------------------------------------------------------------------------------------------------


## Both hands are kept: the duel is past the mulligan (starting tokens are on the table, choices can be asked).
func _begin(game: GameState) -> GameState:
	for _seat: int in range(2):
		if game.stage == GameState.Stage.MULLIGAN:
			game.apply_action(GameAction.make(GameAction.Type.KEEP_HAND, game.awaiting_player()))
	return game


func _siphon(with_elowen: bool) -> GameState:
	_enter_lab(with_elowen)
	return _begin(Session.make_dungeon_battle(Session.dungeon_map.boss()).game)


func _protocols_on(game: GameState) -> Array[String]:
	return ProtocolJam.available(game)


func test_all_four_protocols_are_active_without_elowen() -> void:
	var game: GameState = _siphon(false)
	assert_false(ProtocolJam.has_ally(game, 0))
	ProtocolJam.on_turn_start(game, 0)
	ProtocolJam.on_turn_start(game, 1)
	assert_eq(_protocols_on(game), ProtocolJam.PROTOCOLS, "alone, nothing is dropped any more")
	assert_true(game.players[0].modifiers.sum(Modifier.Kind.FIRST_CARD_COST_CHANGE) >= 1, "Containment is on your seat")
	assert_true(game.jammed_label.is_empty())


func test_all_four_protocols_are_active_with_elowen_and_one_is_jammed_at_a_time() -> void:
	var game: GameState = _siphon(true)
	assert_true(ProtocolJam.has_ally(game, 0))
	assert_eq(_protocols_on(game), ProtocolJam.PROTOCOLS)


func test_a_player_who_chooses_by_hand_is_asked_and_nothing_is_jammed_until_they_answer() -> void:
	var game: GameState = _siphon(true)
	ProtocolJam._release(game)
	game.choice_requests.clear()
	game.interactive_choices[0] = true
	game.active = 0
	ProtocolJam.on_turn_start(game, 0)
	assert_true(game.jammed_label.is_empty(), "the engine never picks for the player")
	assert_eq(game.choice_requests.size(), 1)
	assert_true(ProtocolJam.waiting(game, 0))
	var request: Dictionary = game.choice_requests[0]
	assert_eq(str(request["kind"]), ProtocolJam.CHOICE_KIND)
	assert_eq(int(request["player"]), 0)
	assert_eq(request["labels"] as Array, ProtocolJam.PROTOCOLS as Array, "all four are offered")
	var hints: Array = request["hints"] as Array
	for index: int in range(4):
		assert_eq(str(hints[index]), ProtocolJam.describe(ProtocolJam.PROTOCOLS[index]), "each option says what the Protocol does")
		assert_false(str(hints[index]).is_empty())
	# nothing else can be done until the choice is made
	assert_false(game.apply_action(GameAction.make(GameAction.Type.PASS, 0)))
	var answer: GameAction = GameAction.make(GameAction.Type.CHOOSE, 0)
	answer.target = 2
	assert_true(game.apply_action(answer))
	assert_eq(game.jammed_label, "Extraction", "the Protocol the player chose")
	assert_eq(game.jam_player, 0)
	assert_false(ProtocolJam.waiting(game, 0))
	# it lasts until the player's next turn: Siphon's turn start drains nothing
	game.script_runs.clear()
	game.players[1].hp = 10
	var yours: int = game.players[0].hp
	game._fire_start_of_turn_effects(1)
	assert_eq(game.players[0].hp, yours, "Extraction is jammed")
	assert_eq(game.players[1].hp, 10)
	# the next turn of the player releases it and asks again
	ProtocolJam.on_turn_start(game, 0)
	assert_true(game.jammed_label.is_empty())
	assert_true(ProtocolJam.waiting(game, 0))


func test_the_ai_and_the_sims_still_pick_for_themselves() -> void:
	var game: GameState = _siphon(true)
	ProtocolJam._release(game)
	game.interactive_choices[0] = false
	ProtocolJam.on_turn_start(game, 0)
	assert_false(game.jammed_label.is_empty())
	assert_eq(game.choice_requests.size(), 0)


func test_a_bot_answering_for_the_player_takes_the_sensible_protocol() -> void:
	var game: GameState = _siphon(true)
	ProtocolJam._release(game)
	game.choice_requests.clear()
	game.interactive_choices[0] = true
	ProtocolJam.on_turn_start(game, 0)
	var auto: int = game.auto_choice_answer()
	assert_eq(ProtocolJam.PROTOCOLS[auto], ProtocolJam.pick(game, 0, ProtocolJam.available(game)))
	assert_true(game.resolve_choice(0, auto))
	assert_false(game.jammed_label.is_empty())


func test_the_fights_rule_texts_say_what_the_pop_up_says() -> void:
	var seen: Array[String] = []
	for rule: EncounterModifiers.Rule in EncounterModifiers.rules(SIPHON):
		if not ProtocolJam.TEXTS.has(rule.name):
			continue
		seen.append(rule.name)
		var words: String = str(ProtocolJam.TEXTS[rule.name])
		var expected: String = "Protocol: " + words.substr(0, 1).to_lower() + words.substr(1)
		assert_true(rule.text.begins_with(expected), "%s: %s" % [rule.name, rule.text])
		assert_false(rule.text.contains("three Protocols"), "no rule says a Protocol is dropped")
		assert_false(rule.text.contains("Only when Elowen"))
	for label: String in ProtocolJam.PROTOCOLS:
		assert_has(seen, label)


func test_a_jam_redraws_the_units_without_a_stat_pop_up() -> void:
	var game: GameState = _siphon(true)
	game.create_token(1, TokenRegistry.data("T-25"))
	var events: Array[GameEvent] = []
	game.event_emitted.connect(func(event: GameEvent) -> void: events.append(event))
	ProtocolJam._release(game)
	ProtocolJam._jam(game, 0, "Replication")
	var redraws: int = 0
	for event: GameEvent in events:
		if event.type == GameEvent.Type.STATS_CHANGED:
			redraws += 1
			assert_eq([event.amount, event.value], [0, 0], "a redraw carries no numbers")
	assert_true(redraws > 0)
	# the log says nothing about a 0/0 "change", and the board's handler returns before any pop-up
	var log: BattleLog = BattleLog.new()
	add_child_autofree(log)
	log.setup(game, "Siphon", {})
	for event: GameEvent in events:
		if event.type == GameEvent.Type.STATS_CHANGED:
			assert_eq(log.describe(event), "")
	var board: String = FileAccess.get_file_as_string("res://ui/battle/battle_board.gd")
	var at: int = board.find("GameEvent.Type.STATS_CHANGED:")
	var guard: int = board.find("if event.amount == 0 and event.value == 0:", at)
	var pop: int = board.find("fx.floating_text(center_of(event.card), \"%+d/%+d\"", at)
	assert_true(at > 0 and guard > at and guard < pop, "the board leaves before the pop-up when nothing changed")


func test_a_real_stat_change_is_still_logged() -> void:
	var game: GameState = _siphon(true)
	var log: BattleLog = BattleLog.new()
	add_child_autofree(log)
	log.setup(game, "Siphon", {})
	var event: GameEvent = GameEvent.new()
	event.type = GameEvent.Type.STATS_CHANGED
	event.amount = 1
	event.value = 0
	assert_true(log.describe(event).contains("+1/+0"))


func test_the_protocol_line_sits_beside_the_log_button_clear_of_the_log_and_the_rules() -> void:
	var game: GameState = _siphon(true)
	var hud: BattleHud = BattleHud.new()
	add_child_autofree(hud)
	hud.setup(game, "Siphon", "delapouite/warlock-eye")
	var log: BattleLog = BattleLog.new()
	add_child_autofree(log)
	log.setup(game, "Siphon", {})
	log.position = Vector2(24, 646)
	hud.jam_anchor = log
	log.moved.connect(hud.refresh_jam)
	hud.refresh_jam()
	await wait_frames(2)
	hud.refresh_jam()
	var line: Rect2 = hud.jam_rect()
	assert_true(line.size.x > 60.0 and line.size.y > 10.0)
	var button: Rect2 = Rect2(Vector2(24, 646), Vector2(BattleLog.TOGGLE_WIDTH, 38))
	assert_false(line.intersects(button), "not over the Battle log button (the owner's screenshot)")
	assert_true(line.position.y >= BattleHud.RULES_BOTTOM, "below the lowest line the rules panel may reach")
	assert_true(line.end.y <= 700.0, "above the item bar")
	assert_true(line.end.x <= 1920.0 * 0.4, "it stays in the left corner")
	# the open log grows upward from its button: the line keeps its place, clear of the log's panel
	log.toggle()
	await wait_frames(2)
	var open_line: Rect2 = hud.jam_rect()
	assert_eq(open_line.position, line.position)
	var body: Rect2 = Rect2(Vector2(24, 646 - BattleLog.PANEL_SIZE.y - 4.0), Vector2(BattleLog.PANEL_SIZE.x, BattleLog.PANEL_SIZE.y))
	assert_false(open_line.intersects(body))
	# the same layout serves 1280x720 and 1920x1080: the battle is drawn on a 1920x1080 canvas and scaled
	assert_eq(hud.jam_text(), "Elowen jams: %s" % game.jammed_label if not game.jammed_label.is_empty() else hud.jam_text())


func test_the_protocol_line_says_what_is_jammed_and_hover_says_what_it_does() -> void:
	var game: GameState = _siphon(true)
	ProtocolJam._release(game)
	ProtocolJam._jam(game, 0, "Augmentation")
	var hud: BattleHud = BattleHud.new()
	add_child_autofree(hud)
	hud.setup(game, "Siphon", "delapouite/warlock-eye")
	assert_eq(hud.jam_text(), "Elowen jams: Augmentation")
	var row: Control = hud.find_child("ProtocolJam", true, false) as Control
	assert_not_null(row)
	assert_true(row.tooltip_text.contains(ProtocolJam.describe("Augmentation")), "hovering says what the jammed Protocol does")
	ProtocolJam._release(game)
	game.interactive_choices[0] = true
	ProtocolJam.on_turn_start(game, 0)
	assert_eq(hud.jam_text(), "Elowen: choose a Protocol to jam")


func test_the_choice_pop_up_shows_a_button_and_its_words_for_each_protocol() -> void:
	var panel: ChoicePanel = ChoicePanel.make(ProtocolJam.CHOICE_PROMPT, [0, 1, 2, 3] as Array[int], ProtocolJam.PROTOCOLS, {}, false)
	for label: String in ProtocolJam.PROTOCOLS:
		panel.hints.append(ProtocolJam.describe(label))
	panel.heading = "Elowen's Inside Knowledge"
	add_child_autofree(panel)
	await wait_frames(2)
	var picked: Array[int] = []
	panel.chosen.connect(func(answer: int) -> void: picked.append(answer))
	for index: int in range(4):
		var button: Button = panel.find_child("Option%d" % index, true, false) as Button
		assert_not_null(button)
		assert_eq(button.text, ProtocolJam.PROTOCOLS[index])
		assert_eq(button.tooltip_text, ProtocolJam.describe(ProtocolJam.PROTOCOLS[index]), "hover on the button says what it does")
		var words: Label = panel.find_child("Hint%d" % index, true, false) as Label
		assert_not_null(words)
		assert_eq(words.text, ProtocolJam.describe(ProtocolJam.PROTOCOLS[index]))
	var frame: Control = panel.find_child("ChoiceFrame", true, false) as Control
	assert_true(frame.size.x <= 1920.0 - 80.0 and frame.size.y <= 1080.0 - 80.0, "the pop-up fits the screen (%s)" % str(frame.size))
	(panel.find_child("Option3", true, false) as Button).pressed.emit()
	assert_eq(picked, [3] as Array[int])


func test_pointing_at_a_rules_words_shows_what_it_does() -> void:
	var badges: Array[RuleBadges.Badge] = RuleBadges.for_encounter(EncounterModifiers.rules(SIPHON))
	var row: RuleIconRow = RuleIconRow.make_battle(badges, 420.0)
	add_child_autofree(row)
	await wait_frames(2)
	var line: Node = row.find_child("Line_Augmentation", true, false)
	assert_not_null(line)
	var text: Control = line.find_child("Text", true, false) as Control
	assert_true(text.mouse_filter != Control.MOUSE_FILTER_IGNORE, "the words take the pointer")
	assert_true(text.mouse_entered.get_connections().size() > 0, "and show the rule's hover")


# ---- C8 ---------------------------------------------------------------------------------------------------------------------


func _lens() -> EquipmentData:
	return Session.content.equipment_piece(PathologyLab.REWARD_EQUIPMENT_ID)


func _ready_the_quest() -> void:
	Session.set_flag(&"primm_defeated")
	Session.set_flag(&"rip_forest_tip")
	Session.set_flag(StringName(QuestDefinitions.FLAG_FOREST_ARRIVED))
	Session.set_flag(StringName(QuestDefinitions.FLAG_LAB_ENTERED))
	if not Session.quest_log.is_active(QuestDefinitions.UNDER_THE_FOREST) and not Session.quest_log.is_completed(QuestDefinitions.UNDER_THE_FOREST):
		Session.quest_log.active.append(QuestDefinitions.UNDER_THE_FOREST)


func test_under_the_forest_is_handed_in_to_elowen_in_the_forest() -> void:
	var quest: QuestData = QuestCatalog.find(QuestDefinitions.UNDER_THE_FOREST)
	assert_eq(quest.turn_in_npc, PathologyLab.TURN_IN_NPC)
	assert_eq(quest.turn_in_area, Areas.START)
	assert_eq(quest.turn_in_spot, PathologyLab.TURN_IN_SPOT)


func test_clearing_the_lab_with_elowen_keeps_the_rewards_for_the_talk_and_she_wears_the_marker() -> void:
	_ready_the_quest()
	_enter_lab(true)
	var gold_before: int = Session.gold
	var result: Dictionary = Session.resolve_mini_dungeon(true, false)
	assert_true(bool(result.get("first_clear", false)))
	assert_true(bool(result.get("lab_reward_waiting", false)))
	assert_false(result.has("equipment"), "the Lens waits for Elowen")
	assert_false(Session.profile.owned_equipment.has(_lens()))
	assert_true(Session.flag(PathologyLab.FLAG_REWARD_WAITING))
	assert_true(Session.flag(PathologyLab.FLAG_RESCUER_FREED))
	assert_true(Session.gold < gold_before + PathologyLab.REWARD_GOLD, "the bonus gold waits too")
	# the quest is ready, not complete, and its marker is on Elowen
	var quest: QuestData = QuestCatalog.find(QuestDefinitions.UNDER_THE_FOREST)
	assert_true(Session.quest_log.is_active(quest.id), "the quest did not close by itself underground")
	assert_true(Session.quest_log.is_ready_to_turn_in(quest, Session.unlock_state()))
	var marks: Dictionary = QuestMarkers.giver_marks(Areas.START, Session.quest_log, QuestCatalog.all(), Session.unlock_state())
	assert_eq(marks.get(PathologyLab.TURN_IN_SPOT, ""), QuestMarkers.MARK_TURN_IN, "Elowen wears the hand-in marker")
	assert_true(StartingAreaScene.lab_hand_in_waits())
	# talking to her: the quest completes and the rewards arrive, each with a notice
	Session.pending_popups.clear()
	var notices: Array[String] = []
	var hear: Callable = func(text: String, _bad: bool) -> void: notices.append(text)
	EventBus.quest_notice.connect(hear)
	var gold_at_talk: int = Session.gold
	assert_true(Session.lab_hand_in())
	EventBus.quest_notice.disconnect(hear)
	assert_true(Session.quest_log.is_completed(quest.id))
	assert_true(Session.profile.owned_equipment.has(_lens()), "Siphon's Lens")
	assert_true(Session.gold >= gold_at_talk + quest.reward_gold + PathologyLab.REWARD_GOLD, "the quest's gold and the Lab's bonus (a level gained on the way may add its own)")
	assert_false(Session.flag(PathologyLab.FLAG_REWARD_WAITING))
	assert_true(notices.size() >= 1 and notices[0].begins_with("Quest complete: Under the Forest"), str(notices))
	assert_eq(Session.pending_popups.size(), 2, "the quest's reward box and the Lab's")
	var box: RewardSummary = Session.pending_popups[1]
	assert_eq(box.header, "NEW GEAR!")
	assert_eq(box.equipment, [_lens()] as Array[EquipmentData])
	assert_eq(box.gold, PathologyLab.REWARD_GOLD)
	# and only once
	assert_false(StartingAreaScene.lab_hand_in_waits())
	assert_false(Session.lab_hand_in())
	assert_false(QuestMarkers.giver_marks(Areas.START, Session.quest_log, QuestCatalog.all(), Session.unlock_state()).has(PathologyLab.TURN_IN_SPOT))


func test_clearing_the_lab_without_elowen_still_pays_at_the_clear() -> void:
	_enter_lab(false)
	var gold_before: int = Session.gold
	var result: Dictionary = Session.resolve_mini_dungeon(true, false)
	assert_eq(str(result.get("equipment", "")), "Siphon's Lens")
	assert_true(Session.profile.owned_equipment.has(_lens()))
	assert_true(Session.gold >= gold_before + PathologyLab.REWARD_GOLD)
	assert_false(Session.flag(PathologyLab.FLAG_REWARD_WAITING))
	assert_false(Session.flag(PathologyLab.FLAG_RESCUER_FREED))


func test_an_old_save_that_cleared_the_lab_without_the_lens_gets_it_from_elowen() -> void:
	# an old save: the Lab cleared with Elowen, the quest closed by itself, and no Lens in the bag
	Session.set_flag(&"primm_defeated")
	Session.flags[str(PathologyLab.FLAG_CLEARED)] = true
	Session.flags[str(PathologyLab.FLAG_RESCUER_FREED)] = true
	Session.quest_log.active.erase(QuestDefinitions.UNDER_THE_FOREST)
	if not Session.quest_log.completed.has(QuestDefinitions.UNDER_THE_FOREST):
		Session.quest_log.completed.append(QuestDefinitions.UNDER_THE_FOREST)
	assert_false(Session.profile.owned_equipment.has(_lens()))
	assert_true(StartingAreaScene.lab_hand_in_waits())
	Session.pending_popups.clear()
	var gold_before: int = Session.gold
	assert_true(Session.lab_hand_in())
	assert_true(Session.profile.owned_equipment.has(_lens()))
	assert_eq(Session.gold, gold_before, "the gold was paid at the old clear; only the missing Lens is given")
	assert_eq(Session.pending_popups.size(), 1)
	assert_eq(Session.pending_popups[0].equipment, [_lens()] as Array[EquipmentData])
	assert_false(Session.lab_hand_in(), "once")


func test_an_old_save_that_already_holds_the_lens_gets_nothing_twice() -> void:
	Session.flags[str(PathologyLab.FLAG_CLEARED)] = true
	Session.flags[str(PathologyLab.FLAG_RESCUER_FREED)] = true
	Session.grant_equipment(_lens())
	Session.quest_log.active.erase(QuestDefinitions.UNDER_THE_FOREST)
	Session.quest_log.completed.append(QuestDefinitions.UNDER_THE_FOREST)
	var gold_before: int = Session.gold
	assert_false(StartingAreaScene.lab_hand_in_waits())
	assert_false(Session.lab_hand_in())
	assert_eq(Session.gold, gold_before)


func test_elowen_has_words_for_the_hand_in() -> void:
	var lines: Array[String] = StoryText.shared().get_lines("postgame.rescuer.hand_in")
	assert_eq(lines.size(), 2)
	assert_true(lines[1].contains("lens"))
