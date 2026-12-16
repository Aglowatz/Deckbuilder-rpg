extends GutTest
## Dec 16 (Part B4): what buffs the player's units in Primm's fight. The owner, with Compostella at his side and the Stolen Seasoning,
## read "+4/+1" on his units and expected +2/+1; his save wears the Crown of Mild Hubris and the Curve-Topper Boots (+1 attack each).
## Each source counts once, in every phase; nothing of Primm's reaches the player's seat; no rule of the fight buffs the player's units
## turn by turn (the Archdruid Compostella CARD does, by its own text, for whoever controls it); the tooltip names every source.

const OWNER_GEAR: Array[String] = ["hubris_crown", "curve_topper_boots"]
const SEASONING: String = "Stolen Seasoning"
const EARTH: String = "Compostella's Handful of Earth"


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.REFUSEMANCER)
	DungeonCatalog.reset()
	MainDungeons.reset()


func after_each() -> void:
	Session.main_dungeon_active = false
	Session.run = null
	Session.zone_run = null
	Session.boss_phase = 0


## A castle run at Primm's door with Compostella won over (room 14) and the Stolen Seasoning taken from the Mimic's hoard.
func _start(gear: Array[String], allies: Array[int] = [14] as Array[int], seasoning: bool = true) -> void:
	Session.profile.intro_dungeon_cleared = true
	for flag_name: StringName in [&"armory_reported", &"armory_collected", &"armory_gear_equipped"]:
		Session.set_flag(flag_name)
	Session._open_the_armory(false)
	for id: String in gear:
		var piece: EquipmentData = Session.content.equipment_piece(id)
		Session.grant_equipment(piece)
		assert_true(Session.equip_item(piece), "%s is on" % id)
	for zone_id: String in CastleAllies.ZONES:
		Session.complete_zone(zone_id)
	Session.begin_zone_visit(CapitalZone.ID)
	Session.dungeon_key = CapitalZone.ID
	Session.dungeon_map = MainDungeons.build_map(CapitalZone.ID)
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.main_dungeon_active = true
	Session.boss_phase = 0
	Session.boss_phase_pending = false
	Session.boss_boons_given = false
	for number: int in allies:
		CastleAllies.win_room(Session.run, Session.flags, "final", number)
	if seasoning:
		var spoils: DungeonEvent = MainDungeons.def(PrimmsCastleDungeon.ZONE_ID).event(CastleAllies.SPOILS_EVENT)
		assert_true(Session.resolve_dungeon_event(spoils, 1).ok, "the Stolen Seasoning is taken")


func _phase(index: int) -> BattleContext:
	Session.boss_phase = index
	return Session.make_dungeon_battle(Session.dungeon_map.boss())


func _plain() -> CardData:
	return GameFactory.vanilla(2, 2, 1, Affinity.Type.REFUSEMANCER)


func _names(lines: Array[Dictionary]) -> Array[String]:
	var names: Array[String] = []
	for line: Dictionary in lines:
		names.append(str(line["name"]))
	return names


func _entry(entries: Array[Array], title: String) -> String:
	for entry: Array in entries:
		if str(entry[0]) == title:
			return str(entry[1])
	return ""


func test_compostella_and_the_seasoning_give_two_one_in_every_phase_each_counted_once() -> void:
	_start([] as Array[String])
	for index: int in range(PrimmBoss.PHASES):
		var mine: ModifierSet = _phase(index).game.players[0].modifiers
		assert_eq(mine.stat_bonus_for(_plain()), Vector2i(2, 1), "phase %d: +2/+1, the owner's expectation" % (index + 1))
		var lines: Array[Dictionary] = mine.stat_breakdown_for(_plain())
		assert_eq(_names(lines), [SEASONING, EARTH] as Array[String], "phase %d: two sources, each once" % (index + 1))
		assert_eq(lines[0]["bonus"], Vector2i(1, 0), "the Stolen Seasoning is +1/+0")
		assert_eq(lines[1]["bonus"], Vector2i(1, 1), "Compostella's Handful of Earth is +1/+1")
		var stat_rules: int = 0
		for modifier: Modifier in mine.modifiers:
			if modifier.kind == Modifier.Kind.STAT_CHANGE:
				stat_rules += 1
		assert_eq(stat_rules, 2, "phase %d: no stat rule is on the seat twice" % (index + 1))


func test_a_second_fight_of_the_run_and_a_retry_add_nothing() -> void:
	_start([] as Array[String])
	# every phase is a new duel built from the same run: building them again (a lost phase fought again) never stacks a source
	for attempt: int in range(3):
		for index: int in range(PrimmBoss.PHASES):
			assert_eq(_phase(index).game.players[0].modifiers.stat_bonus_for(_plain()), Vector2i(2, 1), "attempt %d, phase %d" % [attempt + 1, index + 1])
	var lost: BattleContext = _phase(1)
	Session.prepare_primm_retry(lost)
	assert_eq(_phase(Session.boss_phase).game.players[0].modifiers.stat_bonus_for(_plain()), Vector2i(2, 1), "after a retry")


func test_what_the_owner_saw_was_his_own_equipment_on_top() -> void:
	_start(OWNER_GEAR)
	var context: BattleContext = _phase(0)
	var mine: ModifierSet = context.game.players[0].modifiers
	assert_eq(mine.stat_bonus_for(_plain()), Vector2i(4, 1), "the +4/+1 he read: +2/+1 from the two boons and +2/+0 from a crown and a pair of boots")
	var gear: Vector2i = Vector2i.ZERO
	var rules: Vector2i = Vector2i.ZERO
	for line: Dictionary in mine.stat_breakdown_for(_plain()):
		if bool(line["gear"]):
			gear += line["bonus"] as Vector2i
		else:
			rules += line["bonus"] as Vector2i
	assert_eq(rules, Vector2i(2, 1), "the fight's rules")
	assert_eq(gear, Vector2i(2, 0), "his equipment")


func test_the_tooltip_names_every_source_and_keeps_equipment_apart() -> void:
	_start(OWNER_GEAR)
	var game: GameState = _phase(1).game
	var unit: CardInstance = GameFactory.add_to_field(game, 0, _plain())
	var entries: Array[Array] = StatusInfo.entries(game, unit)
	var rules: String = _entry(entries, StatusInfo.RULES_TITLE)
	assert_string_starts_with(rules, "+2/+1 from the rules of this fight")
	assert_string_contains(rules, "Compostella's Handful of Earth +1/+1")
	assert_string_contains(rules, "Stolen Seasoning +1/+0")
	assert_false(rules.contains("Crown"), "equipment is not called a rule of the fight")
	var gear: String = _entry(entries, StatusInfo.GEAR_TITLE)
	assert_string_starts_with(gear, "+2/+0 from equipment")
	assert_string_contains(gear, "Crown of Mild Hubris +1/+0")
	assert_string_contains(gear, "Curve-Topper Boots +1/+0")
	# an enemy unit names its own side's rules, and none of the player's
	Session.boss_phase = 2
	var last: GameState = _phase(2).game
	var theirs: CardInstance = GameFactory.add_to_field(last, 1, _plain())
	var foe_rules: String = _entry(StatusInfo.entries(last, theirs), StatusInfo.RULES_TITLE)
	assert_string_contains(foe_rules, "Everything He Cannot Control +2/+2")
	assert_false(foe_rules.contains("Seasoning"))
	assert_eq(_entry(StatusInfo.entries(last, theirs), StatusInfo.FOE_GEAR_TITLE), "", "Primm wears no equipment")


func test_the_breakdown_always_adds_up_to_the_total() -> void:
	_start(["glass_jaw_gauntlets", "elastic_waistband", "hubris_crown"] as Array[String], [2, 8, 11, 14] as Array[int])
	for index: int in range(PrimmBoss.PHASES):
		var game: GameState = _phase(index).game
		for seat: int in range(2):
			var set: ModifierSet = game.players[seat].modifiers
			var sum: Vector2i = Vector2i.ZERO
			for line: Dictionary in set.stat_breakdown_for(_plain()):
				sum += line["bonus"] as Vector2i
			assert_eq(sum, set.stat_bonus_for(_plain()), "phase %d, seat %d" % [index + 1, seat])


func test_nothing_of_primms_and_no_enemy_only_rule_is_on_the_players_seat() -> void:
	_start([] as Array[String], [2, 8, 11, 14] as Array[int])
	for index: int in range(PrimmBoss.PHASES):
		var context: BattleContext = _phase(index)
		var mine: ModifierSet = context.game.players[0].modifiers
		var theirs: ModifierSet = context.game.players[1].modifiers
		var enemy_only: Dictionary = {}
		for modifier: Modifier in PrimmBoss.phase(index).enemy_modifiers:
			enemy_only[modifier.label] = true
		for origin: Dictionary in mine.origins:
			var source: String = str(origin["name"])
			assert_ne(source, HighAlert.BADGE_NAME, "High Alert never reaches the player")
			assert_ne(source, CapitalRifts.EMPOWER_NAME)
			assert_false(source.contains("Caught Unprepared"))
			for entry: Variant in origin["modifiers"] as Array:
				var modifier: Modifier = entry as Modifier
				assert_false(modifier.label != "" and enemy_only.has(modifier.label), "phase %d: his rule '%s' is not on the player's seat" % [index + 1, modifier.label])
				assert_false(theirs.modifiers.has(modifier) and modifier.kind == Modifier.Kind.STAT_CHANGE, "phase %d: no stat rule object sits on both seats" % (index + 1))
		assert_eq(mine.stat_bonus_for(_plain()), Vector2i(2, 1), "phase %d: with all four leaders the stats are still the two boons'" % (index + 1))
		# the Capital is no Path zone: neither the early ease nor High Alert is in this fight at all
		for badge: RuleBadges.Badge in context.rule_badges:
			assert_ne(badge.name, HighAlert.BADGE_NAME)
			assert_false(badge.name.contains("Caught Unprepared"))


func test_no_rule_of_the_fight_buffs_the_players_units_turn_by_turn() -> void:
	_start(OWNER_GEAR, [2, 8, 11, 14] as Array[int])
	for index: int in range(PrimmBoss.PHASES):
		var game: GameState = _phase(index).game
		while game.stage == GameState.Stage.MULLIGAN:
			game.keep_hand(game.awaiting_player())
		game.players[0].hand.clear()
		game.players[1].hand.clear()
		game.players[0].deck.clear()
		game.players[1].deck.clear()
		for filler: int in range(30):
			game.players[0].deck.append(game.create_instance(GameFactory.infra(Affinity.Type.REFUSEMANCER), 0))
			game.players[1].deck.append(game.create_instance(GameFactory.infra(Affinity.Type.REFUSEMANCER), 1))
		var unit: CardInstance = GameFactory.add_to_field(game, 0, GameFactory.vanilla(2, 9, 1, Affinity.Type.REFUSEMANCER))
		var attack: int = game.get_attack(unit)
		var defense: int = game.get_defense(unit)
		for turn: int in range(8):
			if game.is_over():
				break
			game.players[game.active].hand.clear()
			GameFactory.pass_turn(game)
			if not game.players[0].field.has(unit):
				break
			assert_eq(unit.buffs, 0, "phase %d, turn %d: no buff put on it" % [index + 1, turn + 1])
			assert_eq(Vector2i(unit.attack_bonus, unit.defense_bonus), Vector2i.ZERO, "phase %d, turn %d: nothing changed for good" % [index + 1, turn + 1])
			assert_eq(Vector2i(unit.temp_attack, unit.temp_defense), Vector2i.ZERO, "phase %d, turn %d: nothing until the end of the turn either (Grandmaster Flex's old pump)" % [index + 1, turn + 1])
			assert_eq(game.get_attack(unit), attack, "phase %d, turn %d: the same attack" % [index + 1, turn + 1])
			assert_eq(game.get_defense(unit), defense, "phase %d, turn %d: the same defense" % [index + 1, turn + 1])


func test_the_archdruid_compostella_card_buffs_only_her_controllers_units() -> void:
	# the owner's deck holds three Archdruid Compostella (R-33): "At the start of your turn ... put a buff on each other unit you control."
	# In phase 2 Primm plays a copy of that deck: his Compostella buffs his units, never the player's.
	_start([] as Array[String])
	var card: CardData = Session.content.card("R-33")
	assert_not_null(card)
	assert_string_contains(card.rules_text, "At the start of your turn")
	assert_string_contains(card.rules_text, "each other unit you control")
	var game: GameState = _phase(1).game
	while game.stage == GameState.Stage.MULLIGAN:
		game.keep_hand(game.awaiting_player())
	var mine: CardInstance = GameFactory.add_to_field(game, 0, GameFactory.vanilla(2, 9, 1, Affinity.Type.REFUSEMANCER))
	var theirs: CardInstance = GameFactory.add_to_field(game, 1, GameFactory.vanilla(2, 9, 1, Affinity.Type.REFUSEMANCER))
	GameFactory.add_to_field(game, 1, card)
	if game.active == 1:
		GameFactory.pass_turn(game)
	game.players[0].hand.clear()
	GameFactory.pass_turn(game)  # his turn starts
	assert_eq(theirs.buffs, 1, "his Compostella buffs his own unit")
	assert_eq(mine.buffs, 0, "and never the player's")
	# the player's own copy does buff the player's units every turn: that is the card's text, not a rule of the fight
	GameFactory.add_to_field(game, 0, card)
	game.players[1].hand.clear()
	GameFactory.pass_turn(game)  # the player's turn starts
	assert_eq(mine.buffs, 1, "the player's Compostella: one buff at the start of the player's turn")
	game.players[0].hand.clear()
	GameFactory.pass_turn(game)
	game.players[1].hand.clear()
	GameFactory.pass_turn(game)
	assert_eq(mine.buffs, 2, "and one more each turn after")


func test_the_fight_starts_with_one_leader_who_is_not_flex() -> void:
	# found on the way: with a leader other than Grandmaster Flex alone, Primm posts no guard and the plan's badge got an untyped empty
	# list, a script error that left the fight without its battle
	_start([] as Array[String], [14] as Array[int], false)
	assert_null(PrimmBoss.plan_source(CastleAllies.earned(Session.run)))
	for index: int in range(PrimmBoss.PHASES):
		var context: BattleContext = _phase(index)
		assert_not_null(context, "phase %d is built" % (index + 1))
		var names: Array[String] = []
		for badge: RuleBadges.Badge in context.rule_badges:
			names.append(badge.name)
		assert_has(names, PrimmBoss.PLAN_RULE_NAME)
		assert_has(names, EARTH)


func test_flex_at_the_castle_stands_and_fights_and_pumps_nobody() -> void:
	var flex: CardData = CastleAllies.flex_token()
	assert_eq(flex.script_text, CastleAllies.FLEX_SCRIPT)
	assert_false(flex.script_text.contains("pump"), "no turn-start +1/+1 for the others: nothing in Primm's fight named it")
	assert_true(flex.keywords.has(CardEnums.Keyword.OVERTIME), "he keeps Overtime")
	assert_eq([flex.attack, flex.defense], [CastleAllies.FLEX_ATTACK, CastleAllies.FLEX_DEFENSE])
	# the House of Gains token is untouched: it pumps, and its card says so
	var house: CardData = TokenRegistry.data(CastleAllies.FLEX_TOKEN)
	assert_string_contains(house.script_text, "pump(all(unit.mine.other),1,1,eot)")
	assert_string_contains(house.rules_text, "other units you control get +1/+1")


func test_the_tooltip_says_that_standardization_makes_every_unit_three_three_first() -> void:
	# the owner's 0/2 Mulch Mole read 7/4 in phase one: 3/3 by Standardization, +2/+1 by the two rules, +2/+0 by his equipment
	_start(OWNER_GEAR)
	var game: GameState = _phase(0).game
	var mole: CardInstance = GameFactory.add_to_field(game, 0, Session.content.card("R-01"))
	assert_eq(Vector2i(game.get_attack(mole), game.get_defense(mole)), Vector2i(7, 4))
	var lines: Array[Array] = StatusInfo.stat_sources(game, mole)
	assert_eq(lines.size(), 3)
	assert_string_contains(str(lines[0][1]), "Every unit counts as 3/3 in this fight")
	assert_string_contains(str(lines[1][1]), "+2/+1 from the rules of this fight")
	assert_string_contains(str(lines[2][1]), "+2/+0 from equipment")
