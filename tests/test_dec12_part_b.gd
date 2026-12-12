extends GutTest
## Dec 12 (Part B): the owner's answers to "Dec 10" and "Dec 9 night".


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game()


# ---- B1: Old Meatloaf looks mended once he is mended -------------------------------------------------------------------------------


func test_old_meatloaf_has_a_broken_and_a_mended_look() -> void:
	var golem: Node3D = BuffetProps.broken_golem(null)
	add_child_autofree(golem)
	assert_true(golem.is_in_group(BuffetProps.GOLEM_GROUP))
	var broken: Node3D = golem.get_node(BuffetProps.LOOK_BROKEN) as Node3D
	var mended: Node3D = golem.get_node(BuffetProps.LOOK_MENDED) as Node3D
	assert_true(broken.visible, "he starts broken")
	assert_false(mended.visible)
	assert_not_null(broken.get_node_or_null("Sparks"), "the sparks belong to the broken look")
	BuffetProps.set_mended(golem, true)
	assert_false(broken.visible, "no crossed-out eyes, no arms on the ground")
	assert_false((broken.get_node("Sparks") as CPUParticles3D).emitting, "no sparks")
	assert_true(mended.visible, "open eyes, a smile, his arms back on")
	assert_almost_eq((golem.get_node("Body") as Node3D).rotation_degrees.z, 0.0, 0.01, "upright")
	BuffetProps.set_mended(golem, false)
	assert_true(broken.visible)
	assert_almost_eq((golem.get_node("Body") as Node3D).rotation_degrees.z, BuffetProps.GOLEM_TILT, 0.01)


func test_old_meatloaf_is_called_old_meatloaf_once_mended() -> void:
	assert_eq(BuffetZone.MEATLOAF_NAME_BROKEN, "Old Meatloaf (Out of Order)")
	assert_eq(BuffetZone.MEATLOAF_NAME_MENDED, "Old Meatloaf")
	var source: String = FileAccess.get_file_as_string("res://world/buffet/buffet_scene.gd")
	assert_string_contains(source, "BuffetProps.set_mended(node as Node3D, mended)")
	assert_string_contains(source, "spot.title = BuffetZone.MEATLOAF_NAME_MENDED if mended else BuffetZone.MEATLOAF_NAME_BROKEN")


# ---- B3: the Forgotten Vault pays 20 essence of each Path ---------------------------------------------------------------------------


func test_the_forgotten_vault_pays_twenty_essence_of_each_path() -> void:
	assert_eq(VaultGuardian.REWARD_ESSENCE_PER_PATH, 20)
	assert_lt(VaultGuardian.REWARD_ESSENCE_PER_PATH, Alchemy.ESSENCE_CAP_PER_PATH, "it fits in an empty jar")


# ---- B9: one wording for a shop item that is not for sale yet ----------------------------------------------------------------------


func test_every_shop_says_not_in_stock_yet() -> void:
	for title: String in [ArmoryStock.COMING_SOON, ItemVendorScreen.LOCKED_TITLE, PackShopScreen.LOCKED_TITLE, TailorScreen.LOCKED_TITLE, VendorScreen.LOCKED_TITLE]:
		assert_eq(title, "Not in stock yet")
	assert_string_contains(EquipmentVendorScreen.locked_note({"a": true}), "\"Not in stock yet\"")
	for path: String in ["res://ui/town/equipment_vendor_screen.gd", "res://ui/town/item_vendor_screen.gd", "res://ui/town/pack_shop_screen.gd", "res://ui/town/tailor_screen.gd", "res://ui/town/vendor_screen.gd", "res://core/data/armory_stock.gd"]:
		var source: String = FileAccess.get_file_as_string(path)
		for line: String in source.split("\n"):
			if line.strip_edges().begins_with("#"):
				continue
			assert_false(line.contains("\"Coming soon\""), "%s: %s" % [path, line.strip_edges()])


# ---- B2, B4, B6, B7, B8: kept as they are ----------------------------------------------------------------------------------------------


func test_the_things_the_owner_kept_are_unchanged() -> void:
	assert_eq(GearLoadouts.MAX_NAME_LENGTH, 12, "loadout names stay at 12 letters")
	var tripwire: CardData = CardSet.card("C-16")
	assert_eq(tripwire.display_name, "Tripwire", "the fog trap keeps its name")
	assert_string_contains(tripwire.rules_text, "prevent all combat damage this turn")
	var fedora: EquipmentData = Session.content.equipment_piece("first_pick_fedora")
	assert_not_null(fedora)
	if fedora != null:
		assert_eq(fedora.modifiers[0].kind, Modifier.Kind.FIRST_CARD_OF_DUEL_COST_CHANGE)
		assert_eq(fedora.modifiers[0].value, -2, "the first card each duel costs 2 less")


# ---- B5: Compostella has 10% less HP (the confirming sim read 30% of the heroes who reach her as a second zone) -------------------


func test_compostella_has_ten_percent_less_hp() -> void:
	var map: DungeonMap = MainDungeons.build_map("refusemancer")
	assert_eq(map.boss().enemy_hp, 23, "26 x 0.9, rounded")
	assert_eq(MainDungeons.def("refusemancer").foe(map.boss().enemy_name).hp, 23)
	# severing the Heart Roots still takes its 6 off
	assert_eq(RotheartDungeon.SEVERED_HP_LOSS, 6)
