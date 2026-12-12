extends GutTest
## Dec 8 (Part D): Crosspath's early game - the well key's chest across town with no marker and a Maren who does not know where it is,
## the Forgotten Vault quest on the hand-in, the lever's line and the hidden vault's random Epic, Bertram's stock on a schedule.

const PATHS: Array[int] = [Affinity.Type.BEEFCAKE, Affinity.Type.GOURMAND, Affinity.Type.NECROCRAT, Affinity.Type.REFUSEMANCER]


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func _file(path: String) -> String:
	return FileAccess.get_file_as_string(path)


# ---- D1: the door under the well ---------------------------------------------------------------------------------------------------


func test_the_key_step_has_no_marker_and_reads_as_a_search() -> void:
	var quest: QuestData = QuestCatalog.find(ZoneQuestDefinitions.SIDE_TOWN)
	assert_not_null(quest)
	assert_eq(quest.objectives[0].text, "Find the key to the door under the well")
	assert_false(quest.summary.contains("beside the well"), quest.summary)
	assert_string_contains(quest.summary, "Find the key")
	Session.set_flag(&"trial_cleared")
	Session.start_quest(ZoneQuestDefinitions.SIDE_TOWN)
	assert_true(Session.quest_log.is_active(ZoneQuestDefinitions.SIDE_TOWN))
	assert_eq(quest.objectives[0].target_id, "", "the step names no spot")
	assert_true(quest.objectives[0].parts.is_empty(), "and has no marked parts")
	assert_true(quest.objectives[0].search_step, "on purpose: the quest audit knows it is a thing to find")
	assert_true(QuestMarkers.targets_for(quest, "town", Session.quest_log, Session.unlock_state()).is_empty(), "no chevron, arrow or map dot for it")
	for target: Dictionary in QuestMarkers.all_targets("town", Session.quest_log, Session.unlock_state()):
		assert_ne(str(target.get("spot", "")), ZoneQuestDefinitions.WELL_KEY_SPOT, "no map dot on the chest from any quest")
	assert_false(_file("res://core/quests/zone_quest_definitions.gd").contains("part(kind_spot, \"town\", WELL_KEY_SPOT"))


func test_maren_does_not_know_where_the_key_is() -> void:
	var lines: String = _file("res://data/dungeons/dungeon_content.json")
	assert_false(lines.contains("in the little chest beside the well itself"))
	assert_false(lines.contains("It's marked on your map"))
	assert_string_contains(lines, "I couldn't tell you where it got to, dearie")
	assert_string_contains(lines, "I still can't tell you where that key is, dearie")


func test_the_chest_stands_on_the_other_side_of_crosspath() -> void:
	var town: TownBuilder = TownBuilder.new()
	var root: Node3D = Node3D.new()
	add_child_autofree(root)
	town.build(root)
	var chest: Vector3 = town.anchors["well_key_chest"] as Vector3
	var well: Vector3 = town.anchors["well"] as Vector3
	var plaza: Vector3 = TownLayout.PLAZA
	assert_eq(chest, TownBuilder.WELL_KEY_CHEST_SPOT)
	assert_lt(well.x, plaza.x, "the well is west of the square")
	assert_gt(chest.x, plaza.x + 20.0, "the chest is well east of it")
	assert_gt(Vector2(chest.x - well.x, chest.z - well.z).length(), 45.0, "across town from the well")
	assert_true(town.is_floor_at(chest), "on the ground")
	assert_true(town.is_walkable(chest + Vector3(0.0, 0.0, 1.3)), "open ground in front of it")
	assert_false(TownBuilder.in_building(chest, 1.0), "behind no building")
	# off the main path, but in view of it: between 1 and 6 metres from the east road's paving
	var from_road: float = absf(chest.z - plaza.z) - TownLayout.ROAD_WIDTH * 0.5
	assert_between(from_road, 1.0, 6.0)
	for id: String in TownBuilder.HIDDEN_CHEST_CELLS.keys():
		var other: Vector3 = town.anchors["hidden_chest_%s" % id] as Vector3
		assert_gt(Vector2(other.x - chest.x, other.z - chest.z).length(), 5.0, "not on top of the hidden chest %s" % id)


func test_handing_in_the_key_gives_the_forgotten_vault_quest_once() -> void:
	Session.set_flag(&"trial_cleared")
	Session.offer_auto_quests()
	Session.start_quest(ZoneQuestDefinitions.SIDE_TOWN)
	Session.discover_secret(ZoneQuestDefinitions.WELL_KEY_SECRET)
	Session.refresh_quests()
	assert_true(Session.turn_in_quest(ZoneQuestDefinitions.SIDE_TOWN), "the key is handed to Maren")
	Session.offer_auto_quests()
	var vault_id: String = ZoneQuestDefinitions.way_in_id("S-TOWN")
	var vault: QuestData = QuestCatalog.find(vault_id)
	assert_eq(vault.title, "The Forgotten Vault")
	assert_true(Session.quest_log.is_active(vault_id), "it starts at the hand-in")
	assert_string_contains(vault.objectives[0].text, "clear the Forgotten Vault")
	assert_eq(vault.objectives[0].target_id, "well_door", "it points at the hatch")
	var named: int = 0
	for quest: QuestData in QuestCatalog.all():
		if quest.title == "The Forgotten Vault" or quest.title == "Under the Old Well":
			named += 1
	assert_eq(named, 1, "one quest for the vault, not two")
	assert_string_contains(_file("res://data/dungeons/dungeon_content.json"), "My grandmother called what's under it the Forgotten Vault")


# ---- D2: the lever and the hidden vault -------------------------------------------------------------------------------------------


func test_the_lever_says_the_hidden_vault_unlocks() -> void:
	assert_eq(HiddenVault.LEVER_TEXT, "The hidden vault unlocks.")
	var town: String = _file("res://world/town_scene.gd")
	assert_string_contains(town, "hud.toast(HiddenVault.LEVER_TEXT, UIStyle.GOLD)")
	assert_false(town.contains("\"Something deep in the vault unlocks.\", UIStyle.GOLD"))


func test_every_path_has_epics_of_its_own_for_the_vault() -> void:
	for path: int in PATHS:
		var pool: Array[CardData] = HiddenVault.epic_pool(Session.content, path as Affinity.Type)
		assert_gt(pool.size(), 0, "%s has a pool" % Affinity.display_name(path as Affinity.Type))
		for card: CardData in pool:
			assert_eq(card.rarity, CardEnums.Rarity.EPIC, card.id)
			assert_eq(card.paths().size(), 1, card.id)
			assert_true(card.is_on_path(path as Affinity.Type), card.id)
			assert_false(card.is_token, card.id)
			assert_eq(CardAvailability.kind_of(card), CardAvailability.Kind.GENERAL, "%s: nothing enemy-only or reward-locked" % card.id)


func test_the_vault_pays_one_epic_of_the_starting_path_once() -> void:
	for path: int in PATHS:
		Session.new_game()
		Session.ensure_game(path as Affinity.Type)
		var reward: CardData = Session.open_hidden_vault()
		assert_not_null(reward)
		assert_eq(reward.rarity, CardEnums.Rarity.EPIC)
		assert_true(reward.is_on_path(Session.profile.primary_affinity), "%s for a %s hero" % [reward.id, Affinity.display_name(path as Affinity.Type)])
		assert_gt(Session.owned_count(reward.id), 0, "it is in the collection")
		assert_true(Session.flag(HiddenVault.FLAG_OPENED), "saved with the flags")
		assert_true(Session.flag(StringName("vault_card_" + reward.id)))
		var owned: int = Session.owned_count(reward.id)
		assert_null(Session.open_hidden_vault(), "only once")
		assert_eq(Session.owned_count(reward.id), owned)


func test_an_old_save_that_opened_the_vault_is_not_paid_again() -> void:
	Session.set_flag(HiddenVault.FLAG_OPENED)
	var before: Dictionary = {}
	for card: CardData in HiddenVault.epic_pool(Session.content, Session.profile.primary_affinity):
		before[card.id] = Session.owned_count(card.id)
	assert_null(Session.open_hidden_vault())
	for id: Variant in before.keys():
		assert_eq(Session.owned_count(str(id)), int(before[id]))


func test_the_pick_is_random_and_prefers_a_card_not_owned() -> void:
	var seen: Dictionary = {}
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for seed_value: int in range(40):
		rng.seed = seed_value + 1
		seen[HiddenVault.pick(Session.content, Affinity.Type.BEEFCAKE, rng).id] = true
	assert_gt(seen.size(), 1, "more than one card comes out")
	var pool: Array[CardData] = HiddenVault.epic_pool(Session.content, Affinity.Type.BEEFCAKE)
	var owned: Dictionary = {}
	for index: int in range(1, pool.size()):
		owned[pool[index].id] = 1
	for seed_value: int in range(10):
		rng.seed = seed_value + 1
		assert_eq(HiddenVault.pick(Session.content, Affinity.Type.BEEFCAKE, rng, owned).id, pool[0].id, "the one not owned")


func test_the_vault_shows_its_card_in_a_reward_box() -> void:
	var town: String = _file("res://world/town_scene.gd")
	assert_string_contains(town, "var reward: CardData = Session.open_hidden_vault()")
	assert_string_contains(town, "Session.queue_reward_box(\"The Sealed Vault\", \"The vault opens.\", 0, 0, [reward.id] as Array[String], \"VAULT OPENED\")")


# ---- D3: Bertram's stock ----------------------------------------------------------------------------------------------------------


func _for_sale(zones: int, level: int = 5) -> Dictionary:
	var state: UnlockState = UnlockState.new()
	state.zones_completed = zones
	state.player_level = level
	var by_slot: Dictionary = {}
	var stock: EquipmentVendorData = EquipmentVendorScreen.default_stock()
	for id: String in stock.available_equipment_ids(state):
		var piece: EquipmentData = Session.content.equipment_piece(id)
		by_slot[int(piece.slot)] = int(by_slot.get(int(piece.slot), 0)) + 1
	return by_slot


func _total(by_slot: Dictionary) -> int:
	var total: int = 0
	for count: Variant in by_slot.values():
		total += int(count)
	return total


func test_only_two_or_three_pieces_per_slot_at_the_start() -> void:
	var start: Dictionary = _for_sale(0)
	assert_eq(start.size(), 5, "every slot has something")
	for slot: Variant in start.keys():
		assert_between(int(start[slot]), 2, 3, "slot %s" % EquipmentData.slot_name(slot as EquipmentData.Slot))
	assert_eq(_total(start), 12)


func test_the_rest_comes_on_an_even_schedule() -> void:
	var one: Dictionary = _for_sale(1)
	var start: Dictionary = _for_sale(0)
	for slot: Variant in start.keys():
		assert_eq(int(one[slot]), int(start[slot]) + 1, "one more per slot after the first zone")
	assert_eq(_total(_for_sale(2)), 20, "the last three basics after the second zone")
	assert_eq(_total(_for_sale(4)), 20, "nothing more from zones")
	assert_eq(_total(_for_sale(2, ProgressionTable.EQUIPMENT_VENDOR_UNLOCK_LEVEL)), 26, "the advanced rack at its level: the whole stock")
	assert_eq(EquipmentVendorScreen.default_stock().entries.size(), 26, "nothing left the stock")


func test_every_basic_piece_is_on_the_schedule_and_prices_are_unchanged() -> void:
	var stock: EquipmentVendorData = EquipmentVendorScreen.default_stock()
	for entry: EquipmentVendorEntry in stock.entries:
		var piece: EquipmentData = Session.content.equipment_piece(entry.equipment_id)
		if piece.advanced:
			assert_eq(entry.unlock.kind, Condition.Kind.PLAYER_LEVEL, entry.equipment_id)
		else:
			assert_true(ArmoryStock.ZONES_NEEDED.has(entry.equipment_id), "%s is on the schedule" % entry.equipment_id)
	assert_eq(stock.price_for("wicked_dagger"), Economy.gear_price(EquipmentData.Rarity.UNCOMMON, 1))
	assert_eq(stock.price_for("practice_foil"), int(DraftGear.VENDOR_PIECES["practice_foil"]))


func test_the_balance_models_gear_is_for_sale_when_the_model_wears_it() -> void:
	for id: String in ProgressionModel.equipment_for(8):
		if ArmoryStock.ZONES_NEEDED.has(id):
			assert_eq(ArmoryStock.zones_needed(id), 0, "%s is worn in the first zone" % id)
	for id: String in ProgressionModel.equipment_for(11):
		if ArmoryStock.ZONES_NEEDED.has(id):
			assert_lte(ArmoryStock.zones_needed(id), 1, "%s is worn in the second zone" % id)


func test_a_locked_piece_says_coming_soon_and_when() -> void:
	assert_eq(ArmoryStock.when_text(Condition.zones_completed(1)), "After you free your first zone")
	assert_eq(ArmoryStock.when_text(Condition.zones_completed(2)), "After you free 2 zones")
	assert_eq(ArmoryStock.when_text(Condition.player_level(13)), "At level 13")
	Session.set_flag(&"trial_cleared")
	var screen: EquipmentVendorScreen = EquipmentVendorScreen.new()
	add_child_autofree(screen)
	await wait_process_frames(3)
	var seen: Dictionary = {}
	for tile: Node in screen.find_children("*", "PanelContainer", true, false):
		if not tile.has_meta("equipment_id"):
			continue
		var id: String = str(tile.get_meta("equipment_id"))
		var title: Label = tile.find_child("TileTitle", true, false) as Label
		var text: Label = tile.find_child("TileText", true, false) as Label
		seen[id] = [title.text, text.text]
	assert_eq(seen.size(), 26)
	assert_eq((seen["solid_plate"] as Array)[0], "Not in stock yet")  # Dec 12: one wording in every shop
	assert_eq((seen["solid_plate"] as Array)[1], "After you free your first zone")
	assert_eq((seen["xray_goggles"] as Array)[1], "After you free 2 zones")
	assert_eq((seen["flamethrower"] as Array)[1], "At level %d" % ProgressionTable.EQUIPMENT_VENDOR_UNLOCK_LEVEL)
	assert_eq((seen["thinking_cap"] as Array)[0], "Thinking Cap", "a piece for sale shows its name")
	assert_string_contains(EquipmentVendorScreen.locked_note({"a": true, "b": true}), "Not in stock yet")


func test_a_piece_already_owned_is_never_hidden() -> void:
	Session.set_flag(&"trial_cleared")
	var plate: EquipmentData = Session.content.equipment_piece("solid_plate")
	Session.grant_equipment(plate)
	var screen: EquipmentVendorScreen = EquipmentVendorScreen.new()
	add_child_autofree(screen)
	await wait_process_frames(3)
	for tile: Node in screen.find_children("*", "PanelContainer", true, false):
		if tile.has_meta("equipment_id") and str(tile.get_meta("equipment_id")) == "solid_plate":
			assert_eq((tile.find_child("TileTitle", true, false) as Label).text, plate.source_name, "an old save sees what it bought")
