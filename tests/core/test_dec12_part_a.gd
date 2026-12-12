extends GutTest
## Dec 12 (Part A): Grandmaster Flex. The player's equipment never touches him. His token's base is 1/5, and in the House of Gains
## boss fight (the only place the token stands) the zone's Pump It Up and the dungeon's Home Gym, +1 attack each, make him the
## owner's 3/5. The castle ally is 2/5. Other buffs in play (cards, Iron, the fight's rules, allies) still work.

const WORST_GEAR: Array[String] = ["glass_jaw_gauntlets", "elastic_waistband", "hubris_crown", "curve_topper_boots"]
const USUAL_GEAR: Array[String] = ["earned_blade", "protein_bandolier", "hustle_headband"]


func _pieces(ids: Array[String]) -> Array[ModifierSource]:
	var result: Array[ModifierSource] = []
	for id: String in ids:
		var piece: EquipmentData = Session.content.equipment_piece(id)
		assert_not_null(piece, id)
		if piece != null:
			result.append(piece)
	return result


func _game(sources: Array[ModifierSource]) -> GameState:
	var options: GameOptions = GameOptions.new()
	options.rng_seed = 5
	options.first_player = 0
	var game: GameState = GameState.new(options)
	game.add_player(PlayerSetup.create(GameFactory.make_deck(), null, sources, "P0"))
	game.add_player(PlayerSetup.create(GameFactory.make_deck(), null, [] as Array[ModifierSource], "P1"))
	game.start()
	while game.stage == GameState.Stage.MULLIGAN:
		game.keep_hand(game.awaiting_player())
	return game


func _stats(game: GameState, card: CardInstance) -> Array[int]:
	return [game.get_attack(card), game.get_defense(card)]


func test_his_base_is_two_five_and_his_card_says_equipment_passes_him_by() -> void:
	var house: CardData = TokenRegistry.data(HouseOfGainsDungeon.ALLY_TOKEN_ID)
	assert_eq([house.attack, house.defense], [1, 5])
	assert_string_contains(house.rules_text, EquipmentExempt.LINE)
	var castle: CardData = CastleAllies.flex_token()
	assert_eq([castle.attack, castle.defense], [2, 5], "the castle has no Beefcake buff: one step under 3/5")
	assert_string_contains(castle.rules_text, EquipmentExempt.LINE)
	assert_true(EquipmentExempt.is_exempt(house))
	assert_true(EquipmentExempt.is_exempt(castle), "the castle ally is the same token")
	assert_false(EquipmentExempt.is_exempt(CardSet.card("B-01")))
	assert_string_contains(CastleAllies.help_text("beefcake"), "Grandmaster Flex (2/5)")


func _house_sources() -> Array[ModifierSource]:
	# what the House of Gains puts on the player's seat: the zone's effects and the dungeon's own rules for the player
	var sources: Array[ModifierSource] = [ZoneEffects.source_for(GainlandsZone.ID)]
	var home_gym: Array[Modifier] = []
	for rule: Dictionary in DungeonRules._entries("D-HOG"):
		if str(rule.get("name", "")) == "Home Gym":
			home_gym.append_array(rule.get("modifiers", []) as Array)
	assert_eq(home_gym.size(), 1, "Home Gym is one modifier")
	sources.append(CardBuilder.modifier_source("Home Gym", ModifierSource.SourceKind.DUNGEON, home_gym))
	return sources


func test_the_house_of_gains_gives_beefcake_units_two_attack_in_all() -> void:
	assert_eq([ZoneEffects.for_zone(GainlandsZone.ID).buff.value, ZoneEffects.for_zone(GainlandsZone.ID).buff.value2], [1, 0], "Pump It Up: +1 attack")
	var set: ModifierSet = ModifierSet.new()
	set.add_sources(_house_sources())
	assert_eq(set.stat_bonus_for(TokenRegistry.data("T-15")), Vector2i(2, 0), "Pump It Up and Home Gym")


func test_he_is_a_three_five_in_the_house_of_gains() -> void:
	var game: GameState = _game(_house_sources())
	var flex: CardInstance = HouseOfGainsDungeon.place_ally(game)
	assert_eq(_stats(game, flex), [3, 5])


func test_the_players_equipment_never_buffs_him() -> void:
	for gear: Array[String] in [USUAL_GEAR, WORST_GEAR]:
		var sources: Array[ModifierSource] = _pieces(gear)
		sources.append_array(_house_sources())
		var game: GameState = _game(sources)
		var flex: CardInstance = HouseOfGainsDungeon.place_ally(game)
		assert_eq(_stats(game, flex), [3, 5], "3/5 whatever is worn: %s" % str(gear))
		assert_false(game.unit_has_keyword(flex, CardEnums.Keyword.HUSTLE), "no Hustle from the headband")
		# an ordinary Beefcake unit beside him still gets all of it
		var other: CardInstance = game.create_token(0, _beefcake_unit())
		var bonus: Vector2i = game.players[0].modifiers.stat_bonus_for(other.data)
		assert_gt(bonus.x, 2, "the gear still works for everyone else")


func test_in_the_real_boss_fight_with_gear_on_he_is_a_three_five() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.profile.intro_dungeon_cleared = true
	for flag_name: StringName in [&"armory_reported", &"armory_collected", &"armory_gear_equipped"]:
		Session.set_flag(flag_name)
	Session._open_the_armory(false)
	for id: String in USUAL_GEAR:
		var piece: EquipmentData = Session.content.equipment_piece(id)
		Session.grant_equipment(piece)
		assert_true(Session.equip_item(piece), "%s is on" % id)
	Session.zone_run = ZoneRun.enter("beefcake", Session.profile, Session.deck)
	Session.dungeon_key = "beefcake"
	Session.dungeon_map = MainDungeons.build_map("beefcake")
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.run.dungeon_sources.append(HouseOfGainsDungeon.heartlift_boon())
	Session.main_dungeon_active = true
	var context: BattleContext = Session.make_dungeon_battle(Session.dungeon_map.boss())
	var flex: CardInstance = null
	for unit: CardInstance in context.game.players[0].units():
		if unit.data.id == "T-15":
			flex = unit
	assert_not_null(flex, "he stands on your field")
	if flex != null:
		assert_eq(_stats(context.game, flex), [3, 5], "the owner's 3/5, with a blade, a bandolier and a headband on the hero")
		assert_false(context.game.unit_has_keyword(flex, CardEnums.Keyword.HUSTLE))
	var gear_bonus: Vector2i = Session.profile.gear_modifiers().stat_bonus_for(_beefcake_unit())
	assert_eq(gear_bonus, Vector2i(2, 1), "the same gear gives any other Beefcake unit +2/+1")
	Session.main_dungeon_active = false
	Session.zone_run = null
	Session.run = null


func test_what_the_owner_saw_before_today() -> void:
	# the old numbers, worked out from the same sources with the exemption left out: 3/5 base + Pump It Up + Home Gym + gear
	var house: Vector2i = Vector2i(3, 5) + Vector2i(2, 0)
	assert_eq(house, Vector2i(5, 5), "with no gear at all he was already a 5/5")
	assert_eq(house + _gear_bonus(USUAL_GEAR), Vector2i(7, 6), "Blade of Earned Reputation, Protein Shaker Bandolier: a 7/6 (with Hustle)")
	assert_eq(house + _gear_bonus(WORST_GEAR), Vector2i(10, 6), "the most the gear could stack on him: a 10/6")


func _gear_bonus(ids: Array[String]) -> Vector2i:
	var set: ModifierSet = ModifierSet.new()
	set.add_sources(_pieces(ids))
	return set.stat_bonus_for(_beefcake_unit())


func _beefcake_unit() -> CardData:
	var unit: CardData = TokenRegistry.data("T-15").duplicate() as CardData
	unit.id = "TEST-B"
	return unit


func test_hover_boots_do_not_stop_him_blocking() -> void:
	var game: GameState = _game(_pieces(["hover_boots"] as Array[String]))
	var flex: CardInstance = HouseOfGainsDungeon.place_ally(game)
	assert_false(flex.cannot_block)
	assert_false(game.unit_has_keyword(flex, CardEnums.Keyword.FLYING))
	var other: CardInstance = game.create_token(0, _beefcake_unit())
	assert_true(other.cannot_block, "everyone else wears the boots")


func test_other_buffs_still_reach_him() -> void:
	# an ally's help (Compostella: all your units +1/+1), a dungeon rule and a pump from a card
	var help: ModifierSource = CastleAllies.help_source(["refusemancer"] as Array[String])
	var game: GameState = _game([help] as Array[ModifierSource])
	var flex: CardInstance = game.create_token(0, CastleAllies.flex_token())
	assert_eq(_stats(game, flex), [3, 6], "Compostella's handful of earth reaches him")
	flex.temp_attack += 1
	flex.temp_defense += 1
	assert_eq(_stats(game, flex), [4, 7], "Iron and card pumps work as on any unit")


func test_an_enemy_seats_equipment_is_marked_as_gear_too_and_the_mark_survives_a_copy() -> void:
	var set: ModifierSet = ModifierSet.new()
	set.add_sources(_pieces(["earned_blade"] as Array[String]))
	set.add_source(ZoneEffects.source_for(GainlandsZone.ID))
	var copy: ModifierSet = set.clone()
	var flex: CardData = TokenRegistry.data("T-15")
	assert_eq(copy.stat_bonus_for(flex), Vector2i(1, 0), "the zone only")
	assert_true(copy.is_gear(Session.content.equipment_piece("earned_blade").modifiers[0]))
	assert_eq(copy.stat_bonus_for(_beefcake_unit()), Vector2i(2, 0), "zone and blade")


func test_his_battle_tooltip_says_so() -> void:
	var game: GameState = _game([] as Array[ModifierSource])
	var flex: CardInstance = HouseOfGainsDungeon.place_ally(game)
	var titles: Array[String] = []
	for entry: Array in StatusInfo.entries(game, flex):
		titles.append(str(entry[0]))
	assert_true(titles.has(EquipmentExempt.TOOLTIP_TITLE))
