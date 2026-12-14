extends GutTest
## Dec 5, Parts A and B: the trap tuning pass (the owner: a trap does noticeably more than a spell of its cost; a 4-cost trap
## essentially kills a unit), the two trap boots (the Tripwire Treads on Granny Gristle's shelf, the Snapback Sneakers from
## Octavia's first Puzzle Table), Unstable Rift at 4 damage, and Gym Rat's "eat garbage". What each trap DOES is checked by the
## card audit (tools/card_audit/expected/*.json, rewritten from the new texts); here: the numbers on the cards, the boots, and
## where they are found.

## id -> [total cost, a piece of its rules text]
const TRAPS: Dictionary = {
	"R-13": [2, "search your deck for an Infrastructure"], "R-14": [2, "deal 4 damage to it"], "R-15": [2, "gets +1/+1 until the end of the enemy's turn, then brawls it"],
	"R-16": [2, "destroy it and create two Garbage"], "R-24": [2, "return it to your hand and create two Garbage"], "R-31": [3, "destroy all Tools and Wonders"],
	"G-17": [2, "send it back to its owner's hand and create an Ingredient"], "G-24": [3, "create two Ingredients"],
	"N-11": [2, "they lose 3 HP and you create a Red Tape"], "N-12": [2, "Create a Red Tape"], "N-36": [2, "they lose 3 HP and you create a Red Tape"],
	"GR-05": [2, "plays a Tool or Wonder"], "GR-06": [2, "create two Garbage and two Ingredients"], "GR-14": [3, "Plate it and create a Garbage and an Ingredient"],
	"GN-05": [3, "defense 4 or less"], "GB-04": [3, "+2/+2"], "NR-06": [3, "four 1/1 Rat tokens"], "NR-07": [2, "they lose 3 HP and you create two Garbage"],
	"NR-08": [2, "two 1/1 Rat tokens and a Garbage"], "NB-11": [2, "loses HP equal to its attack"], "BR-07": [3, "+3/+3"], "BR-08": [2, "three buffs"],
	"BR-09": [4, "deal 6 damage to it"], "BR-15": [5, "deal 6 damage to each attacking unit"], "GRB-01": [3, "-4/-0"], "GRN-02": [4, "-4/-4 permanently"],
	"GRN-06": [4, "with two buffs"], "NBR-01": [3, "destroy it"], "C-16": [1, "prevent all combat damage"], "C-18": [1, "gain 5 HP"],
}
## The traps looked at and left as they were: id -> [total cost, a piece of the text].
const KEPT: Dictionary = {
	"R-12": [3, "destroy it and create Garbage equal to its defense"], "R-32": [4, "gain 5 HP"], "B-19": [3, "deal 5 damage to it"], "G-16": [2, "attack 3 or less"], "N-25": [2, "Reinstate it"],
	"GR-04": [2, "3/3 Compost Golem"], "NR-13": [5, "Reinstate it under your control"], "GRB-05": [5, "exhaust all units"], "NBR-06": [5, "three 1/1 Zombie Temp"],
	"C-17": [2, "two 1/1 Militia"], "C-27": [3, "destroy it"], "C-32": [4, "token copy"],
}

var content: ContentSet


func before_all() -> void:
	content = ContentLibrary.load_all()
	GearAudit.reload()


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.REFUSEMANCER)
	Session.pending_popups.clear()


func _trap_ids() -> Array[String]:
	var ids: Array[String] = []
	for entry: Variant in content.cards.values():
		var card: CardData = entry as CardData
		if card != null and card.type == CardEnums.CardType.TRAP:
			ids.append(card.id)
	for entry: Variant in content.multipath_cards.values():
		var card: CardData = entry as CardData
		if card != null and card.type == CardEnums.CardType.TRAP and not ids.has(card.id):
			ids.append(card.id)
	ids.sort()
	return ids


func test_every_trap_of_the_game_was_looked_at() -> void:
	var ids: Array[String] = _trap_ids()
	assert_eq(ids.size(), 42, "the game's traps")
	for id: String in ids:
		assert_true(TRAPS.has(id) or KEPT.has(id), "%s is in the tuning table or in the kept list" % id)
	assert_eq(TRAPS.size() + KEPT.size(), 42)


func test_the_tuned_traps_carry_their_new_cost_and_text() -> void:
	for table: Dictionary in [TRAPS, KEPT]:
		for id: Variant in table.keys():
			var card: CardData = content.card(str(id))
			assert_not_null(card, str(id))
			if card == null:
				continue
			assert_eq(card.energy_value(), int((table[id] as Array)[0]), "%s (%s) costs %d" % [card.display_name, id, int((table[id] as Array)[0])])
			assert_string_contains(card.rules_text, str((table[id] as Array)[1]), "%s (%s)" % [card.display_name, id])


func test_the_owners_rule_of_thumb_for_damage_traps() -> void:
	# a damage trap deals more than the damage spell of its cost (Dropped Weights: 2 for 1; Let Them Eat Cake: 3 for 2)
	for row: Array in [["R-14", 2, 4], ["B-19", 3, 5], ["BR-09", 4, 6], ["BR-15", 5, 6]]:
		var card: CardData = content.card(str(row[0]))
		assert_eq(card.energy_value(), int(row[1]))
		assert_string_contains(card.rules_text, "deal %d damage" % int(row[2]))
	# and a 4-cost trap essentially kills what it catches: 6 damage or -4/-4 against units that are mostly 4 defense or less at that cost
	assert_string_contains(content.card("BR-09").rules_text, "deal 6 damage")
	assert_string_contains(content.card("GRN-02").rules_text, "-4/-4")


func test_unstable_rift_deals_four() -> void:
	var rift: CardData = content.card("C-33")
	assert_eq(rift.rules_text, "At the start of your turn, deal 4 damage to a random unit.")
	assert_eq(rift.energy_value(), 3, "the cost is as it was")


func test_gym_rat_eats_its_garbage() -> void:
	var rat: CardData = content.card("BR-01")
	assert_eq(rat.rules_text, "Exhaust, eat garbage: create an Iron.")
	assert_true(KeywordInfo.mentions(rat.rules_text, "Eat Garbage"), "the card's tooltip explains Eat Garbage")
	var found: bool = false
	for ability: CardAbility in rat.abilities():
		for cost: CardAbility.Cost in ability.costs:
			if cost.kind == "eat":
				found = true
			assert_ne(cost.kind, "use", "no plain 'use a Garbage' left on it")
	assert_true(found, "its ability's cost is the game's Eat (1 energy and a Garbage; the Raccoon makes the energy free)")


func test_no_card_says_use_a_garbage_in_an_exhaust_cost_but_the_listed_ones() -> void:
	# the cards that still write "use" for Garbage (a different cost from Eat: no energy). Listed in the report for the owner.
	var still: Array[String] = []
	for entry: Variant in content.cards.values() + content.multipath_cards.values():
		var card: CardData = entry as CardData
		if card != null and (card.rules_text.to_lower().contains("use a garbage") or card.rules_text.to_lower().contains("use two garbage")) and not still.has(card.id):
			still.append(card.id)
	still.sort()
	assert_eq(still, ["BR-14", "GR-08", "GR-09", "GR-13", "NR-04", "R-11", "R-26", "R-38"] as Array[String])


# ---- the two trap boots -------------------------------------------------------------------------------------------------------------


func _kinds(piece: EquipmentData) -> Array[int]:
	var result: Array[int] = []
	for modifier: Modifier in piece.modifiers:
		result.append(int(modifier.kind))
	return result


func test_the_two_boots_exist_with_their_texts() -> void:
	var treads: EquipmentData = content.equipment_piece("tripwire_treads")
	var sneakers: EquipmentData = content.equipment_piece("snapback_sneakers")
	assert_not_null(treads)
	assert_not_null(sneakers)
	if treads == null or sneakers == null:
		return
	assert_eq(treads.slot, EquipmentData.Slot.BOOTS)
	assert_eq(sneakers.slot, EquipmentData.Slot.BOOTS)
	assert_eq(treads.source_name, "Tripwire Treads")
	assert_eq(sneakers.source_name, "Snapback Sneakers")
	assert_eq(treads.description, "You can have one more trap set at a time. The first trap you set each duel costs 1 less.")
	assert_eq(sneakers.description, "Whenever one of your traps springs, draw a card.")
	assert_eq(_kinds(treads), [int(Modifier.Kind.MAX_TRAPS), int(Modifier.Kind.FIRST_TRAP_COST_CHANGE)] as Array[int])
	assert_eq(_kinds(sneakers), [int(Modifier.Kind.ON_TRAP_SPRUNG_EFFECT)] as Array[int])
	assert_eq(int(treads.rarity), int(EquipmentData.Rarity.UNCOMMON))
	assert_eq(int(sneakers.rarity), int(EquipmentData.Rarity.UNCOMMON))
	for piece: EquipmentData in [treads, sneakers]:
		for modifier: Modifier in piece.modifiers:
			assert_false([int(Modifier.Kind.OVERWORLD_SPEED_PERCENT), int(Modifier.Kind.XP_BONUS_PERCENT), int(Modifier.Kind.WORLD_IMMUNITY)].has(int(modifier.kind)), "battle-only")
		assert_eq(IconArt.equipment_id(piece), IconArt.EQ_PREFIX + IconArt.id_slug(piece.id), "%s wears its own icon since Batch 23 was imported (Dec 5 night)" % piece.id)
		assert_not_null(IconArt.equipment_texture(piece, 64.0), "%s: the icon loads" % piece.id)


func test_the_new_kinds_are_the_last_two_so_saved_kinds_keep_their_numbers() -> void:
	var names: Array = Modifier.Kind.keys()
	# Dec 9 night (B4): the Fedora's kind was added after them, at the end again
	# Dec 13: the trials' kind (ONLY_PATH_PLAYS) was added after those, at the end again
	assert_eq(str(names[names.size() - 4]), "FIRST_TRAP_COST_CHANGE")
	assert_eq(str(names[names.size() - 3]), "ON_TRAP_SPRUNG_EFFECT")
	assert_eq(str(names[names.size() - 2]), "FIRST_CARD_OF_DUEL_COST_CHANGE")
	assert_eq(str(names[names.size() - 1]), "ONLY_PATH_PLAYS")
	assert_eq(int(Modifier.Kind.FIRST_INFRASTRUCTURE_EXTRA_RESOURCE), names.size() - 5, "yesterday's kind is where it was")


func test_the_treads_do_what_they_say() -> void:
	var entry: Dictionary = GearAudit.expected()["tripwire_treads"] as Dictionary
	for seat: int in [0, 1]:
		assert_eq(GearAudit.run_entry("tripwire_treads", entry, seat), [] as Array[String], "seat %d" % seat)
	# controls: the audit fails when the claim is wrong
	assert_ne(GearAudit.run_entry("tripwire_treads", {"cases": [{"do": ["= costfor me spell 0"]}]}, 0), [] as Array[String], "spells are not cheaper")
	assert_ne(GearAudit.run_entry("tripwire_treads", {"cases": [{"do": ["myplay card C-16 as T1", "= costfor me trap 0"]}]}, 0), [] as Array[String], "only the first trap of the duel")
	assert_ne(GearAudit.run_entry("tripwire_treads", {"cases": [{"setup": ["trap me card B-19 as T1", "trap me card G-17 as T2", "trap me card R-14 as T3", "trap me card C-17 as T4"], "do": ["myplay card C-16 as T5"]}]}, 0), [] as Array[String], "four is the limit with them")


func test_the_sneakers_do_what_they_say() -> void:
	var entry: Dictionary = GearAudit.expected()["snapback_sneakers"] as Dictionary
	for seat: int in [0, 1]:
		assert_eq(GearAudit.run_entry("snapback_sneakers", entry, seat), [] as Array[String], "seat %d" % seat)
	assert_ne(GearAudit.run_entry("snapback_sneakers", {"cases": [{"setup": ["trap me card C-17 as AP"], "do": ["endturn", "oppattack E1", "= hand me +2"]}]}, 0), [] as Array[String], "one card, not two")


func test_without_the_treads_three_traps_is_still_the_limit() -> void:
	assert_eq(GameState.MAX_TRAPS, 3)
	assert_eq(GearAudit.run_entry("lucky_sock", {"cases": [{"setup": ["trap me card B-19 as T1", "trap me card G-17 as T2", "trap me card R-14 as T3"], "do": ["mynoplay card C-16", "= traps me 3", "= costfor me trap 1"]}]}, 0), [] as Array[String])


func test_granny_gristle_sells_the_treads_from_the_first_visit() -> void:
	var shelf: EquipmentVendorData = ExpansionGear.zone_vendor_stock("refusemancer")
	var ids: Array[String] = shelf.available_equipment_ids(Session.unlock_state())
	assert_has(ids, "tripwire_treads", "on the shelf before the Dump is freed")
	assert_eq(shelf.price_for("tripwire_treads"), Economy.gear_price(EquipmentData.Rarity.UNCOMMON, 2), "an Uncommon's price")
	assert_eq(shelf.price_for("tripwire_treads"), ExpansionGear.zone_vendor_stock("gourmand").price_for("hall_pass_slippers"), "the same as the Hall Pass Slippers at the Buffet")
	for zone: String in ["beefcake", "gourmand", "necrocrat"]:
		assert_does_not_have(ExpansionGear.zone_vendor_stock(zone).available_equipment_ids(Session.unlock_state()), "tripwire_treads", "only in the Verdant Dump")
	assert_string_contains(content.equipment_piece("tripwire_treads").source, "Granny Gristle")


func test_the_dump_is_the_zone_that_sets_the_most_traps() -> void:
	# why Granny Gristle: count the traps in every enemy deck by Path, and the trap cards of each Path
	var in_decks: Dictionary = {}
	for key: Variant in EnemyDecks.ARCHETYPES.keys():
		var archetype: Dictionary = EnemyDecks.ARCHETYPES[key] as Dictionary
		var traps: int = 0
		for id: Variant in (archetype["cards"] as Dictionary).keys():
			var card: CardData = content.card(str(id))
			if card != null and card.type == CardEnums.CardType.TRAP:
				traps += int((archetype["cards"] as Dictionary)[id])
		for path: Variant in archetype["paths"] as Array:
			in_decks[int(path)] = int(in_decks.get(int(path), 0)) + traps
	var most: int = int(Affinity.Type.REFUSEMANCER)
	for path: Variant in in_decks.keys():
		if int(path) != most:
			assert_gt(int(in_decks[most]), int(in_decks[path]), "the Refusemancer enemy decks hold the most traps (%s)" % str(in_decks))
	var own: Dictionary = {}
	for id: String in _trap_ids():
		for path: Affinity.Type in content.card(id).paths():
			own[int(path)] = int(own.get(int(path), 0)) + 1
	for path: Variant in own.keys():
		if int(path) != most:
			assert_gt(int(own[most]), int(own[path]), "and the Path has the most trap cards (%s)" % str(own))


func test_the_tea_garden_pays_the_sneakers_once() -> void:
	var id: String = "deckpuzzle_tea_garden"
	var reward: Dictionary = DeckPuzzles.row(id).get("reward", {}) as Dictionary
	assert_eq(str(reward.get("equipment", "")), "snapback_sneakers")
	assert_eq(int(reward.get("gold", 0)), 150, "the gold, XP and pack are as they were")
	for other: String in DeckPuzzles.ids():
		if other != id:
			assert_false((DeckPuzzles.row(other).get("reward", {}) as Dictionary).has("equipment"), "%s pays no equipment" % other)
	var piece: EquipmentData = content.equipment_piece("snapback_sneakers")
	assert_false(Session.profile.owned_equipment.has(Session.content.equipment_piece("snapback_sneakers")))
	Session._grant_arena_reward(reward.duplicate())
	assert_true(Session.profile.owned_equipment.has(Session.content.equipment_piece("snapback_sneakers")), "the prize is in the equipment")
	assert_string_contains(piece.source, "The Tea Garden Grows")
	# the table's row names it
	var hub: DraftHubScreen = autofree(DraftHubScreen.new()) as DraftHubScreen
	assert_string_contains(hub._puzzle_prize_words(reward, false), "Snapback Sneakers (Boots)", "the reward text on the table's row")
	assert_string_contains(hub._puzzle_prize_words(reward, false), "150 gold")
	assert_eq(hub._puzzle_prize_words(reward, true), "Prize collected")


func test_a_save_that_had_won_the_tea_garden_gets_the_sneakers() -> void:
	Session.set_flag(DeckPuzzles.won_flag("deckpuzzle_tea_garden"))
	var owned_before: int = Session.profile.owned_equipment.size()
	var late: PackedStringArray = Session.deck_puzzle_late_prizes()
	assert_eq(Array(late), ["Snapback Sneakers"])
	assert_eq(Session.profile.owned_equipment.size(), owned_before + 1)
	assert_eq(Session.deck_puzzle_late_prizes().size(), 0, "once")


func test_a_save_that_has_not_won_it_gets_nothing_early() -> void:
	assert_eq(Session.deck_puzzle_late_prizes().size(), 0)


func test_both_boots_are_in_the_draft_pool() -> void:
	var ids: Array[String] = []
	for piece: EquipmentData in DraftEngine.equipment_pool(content, int(EquipmentData.Slot.BOOTS)):
		ids.append(piece.id)
	assert_has(ids, "tripwire_treads")
	assert_has(ids, "snapback_sneakers")
	assert_does_not_have(ids, "hall_pass_slippers", "the overworld boots stay out")


func test_the_collection_book_lists_them_with_where_they_come_from() -> void:
	var seen: Dictionary = {}
	for piece: EquipmentData in GearCatalog.all_pieces(content):
		seen[piece.id] = piece
	assert_true(seen.has("tripwire_treads") and seen.has("snapback_sneakers"))
	assert_false(GearCatalog.secret_piece_ids().has("snapback_sneakers"))


func test_their_icons_are_asked_for_in_batch_23_under_the_names_the_game_will_look_for() -> void:
	var text: String = FileAccess.get_file_as_string("res://docs/art/batch23.csv")
	var ids: Array[String] = []
	for line: String in text.split("
"):
		if not line.strip_edges().is_empty() and not line.begins_with("id,"):
			ids.append(line.get_slice(",", 0))
	for id: String in ["tripwire_treads", "snapback_sneakers"]:
		var icon: String = IconArt.EQ_PREFIX + IconArt.id_slug(id)
		assert_has(ids, icon, "%s is a row of the Batch 23 list" % icon)
		# when the painted icon is imported it is used at once; today the stand-in shows
		assert_eq(IconArt.equipment_id(Session.content.equipment_piece(id)), icon if IconArt.has(icon) else str(IconArt.PLACEHOLDER_GEAR[id]))
	assert_has(ids, "LOAD-GAINLANDS", "the loading screen with the hamsters is asked for again")
	var sleeves: int = 0
	var tokens: int = 0
	for id: String in ids:
		sleeves += 1 if id.begins_with("UI-SLEEVE-") else 0
		tokens += 1 if id.begins_with("TOK-") else 0
	assert_eq([sleeves, tokens, ids.size()], [16, 3, 22], "16 sleeves, 3 tokens, the loading screen and the 2 boot icons")
	var shown: bool = false
	for key: Variant in Areas.TABLE.keys():
		shown = shown or Areas.loading_id(str(key)) == "LOAD-GAINLANDS"
	assert_true(shown, "LOAD-GAINLANDS is the id of the picture the Gainlands load under")


# ---- the AI and traps ---------------------------------------------------------------------------------------------------------------


func test_the_ai_values_a_dear_trap_above_a_cheap_one() -> void:
	assert_gt(AIEvaluator.trap_worth(content.card("BR-09")), AIEvaluator.trap_worth(content.card("C-16")), "Trash Can Lid Slam over Tripwire")
	assert_almost_eq(AIEvaluator.trap_worth(content.card("R-14")), AIEvaluator.TRAP_VALUE, 0.01, "a 2-cost trap is worth what every trap was")
	assert_lte(AIEvaluator.trap_worth(content.card("NR-13")), AIEvaluator.TRAP_VALUE * 2.0, "bounded")


func test_the_ai_reads_an_attack_limit_from_the_trap() -> void:
	var filters: Array[String] = ["opp", "atk<=3"]
	assert_eq(AIEvaluator.attack_limit(filters), 3)
	assert_eq(AIEvaluator.attack_limit(["opp", "atk<=5"] as Array[String]), 5, "read from the card, whatever the number")
	assert_eq(AIEvaluator.attack_limit(["opp"] as Array[String]), -1, "no limit")
