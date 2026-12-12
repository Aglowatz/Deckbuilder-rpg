extends GutTest
## Dec 12 (Part A): Grandmaster Flex. The player's equipment never touches him, his base is 2/5, and with the Gainlands' Pump It Up
## (+1 attack) he is the owner's 3/5 in the House of Gains. Other buffs in play (cards, Iron, the fight's rules, allies) still work.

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
	assert_eq([house.attack, house.defense], [2, 5])
	assert_string_contains(house.rules_text, EquipmentExempt.LINE)
	var castle: CardData = CastleAllies.flex_token()
	assert_eq([castle.attack, castle.defense], [2, 5], "the castle has no Pump It Up: the base")
	assert_string_contains(castle.rules_text, EquipmentExempt.LINE)
	assert_true(EquipmentExempt.is_exempt(house))
	assert_true(EquipmentExempt.is_exempt(castle), "the castle ally is the same token")
	assert_false(EquipmentExempt.is_exempt(CardSet.card("B-01")))
	assert_string_contains(CastleAllies.help_text("beefcake"), "Grandmaster Flex (2/5)")


func test_with_pump_it_up_he_is_a_three_five_in_the_house_of_gains() -> void:
	var zone: ModifierSource = ZoneEffects.source_for(GainlandsZone.ID)
	assert_eq(ZoneEffects.for_zone(GainlandsZone.ID).buff.value, 1, "Pump It Up: +1 attack")
	assert_eq(ZoneEffects.for_zone(GainlandsZone.ID).buff.value2, 0, "and no defense")
	var game: GameState = _game([zone] as Array[ModifierSource])
	var flex: CardInstance = HouseOfGainsDungeon.place_ally(game)
	assert_eq(_stats(game, flex), [3, 5])


func test_the_players_equipment_never_buffs_him() -> void:
	for gear: Array[String] in [USUAL_GEAR, WORST_GEAR]:
		var sources: Array[ModifierSource] = _pieces(gear)
		sources.append(ZoneEffects.source_for(GainlandsZone.ID))
		var game: GameState = _game(sources)
		var flex: CardInstance = HouseOfGainsDungeon.place_ally(game)
		assert_eq(_stats(game, flex), [3, 5], "3/5 whatever is worn: %s" % str(gear))
		assert_false(game.unit_has_keyword(flex, CardEnums.Keyword.HUSTLE), "no Hustle from the headband")
		# an ordinary Beefcake unit beside him still gets all of it
		var other: CardInstance = game.create_token(0, _beefcake_unit())
		var bonus: Vector2i = game.players[0].modifiers.stat_bonus_for(other.data)
		assert_gt(bonus.x, 1, "the gear still works for everyone else")


func test_what_the_owner_saw_before_today() -> void:
	# the old numbers, worked out from the same sources with the exemption left out: 3/5 base + Pump It Up + gear
	var usual: Vector2i = _gear_bonus(USUAL_GEAR) + Vector2i(1, 0) + Vector2i(3, 5)
	assert_eq(usual, Vector2i(6, 6), "Blade of Earned Reputation, Protein Shaker Bandolier: a 6/6 (with Hustle)")
	var worst: Vector2i = _gear_bonus(WORST_GEAR) + Vector2i(1, 0) + Vector2i(3, 5)
	assert_eq(worst, Vector2i(9, 6), "the most the gear could stack on him: a 9/6")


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
	assert_eq(copy.stat_bonus_for(_beefcake_unit()), Vector2i(2, 0), "zone and blade")


func test_his_battle_tooltip_says_so() -> void:
	var game: GameState = _game([] as Array[ModifierSource])
	var flex: CardInstance = HouseOfGainsDungeon.place_ally(game)
	var titles: Array[String] = []
	for entry: Array in StatusInfo.entries(game, flex):
		titles.append(str(entry[0]))
	assert_true(titles.has(EquipmentExempt.TOOLTIP_TITLE))
