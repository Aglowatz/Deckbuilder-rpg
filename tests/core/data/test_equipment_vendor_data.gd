extends GutTest
## New brief, Part C: EquipmentVendorData/EquipmentVendorEntry - the equipment equivalent of
## ItemVendorData (Part F), mirrored test-for-test against tests/core/data/test_vendor_data.gd's
## VendorData coverage.

var content: ContentSet


func before_all() -> void:
	content = ContentLibrary.load_all()


func test_add_and_availability() -> void:
	var vendor: EquipmentVendorData = EquipmentVendorData.new()
	vendor.add("wicked_dagger", 100)
	vendor.add("flamethrower", 300, Condition.player_level(10))
	var state: UnlockState = UnlockState.new()
	assert_eq(vendor.available_equipment_ids(state), ["wicked_dagger"] as Array[String])
	assert_eq(vendor.locked_equipment_ids(state), ["flamethrower"] as Array[String])
	state.player_level = 10
	assert_eq(vendor.available_equipment_ids(state).size(), 2)
	assert_true(vendor.locked_equipment_ids(state).is_empty())


func test_teaser_for_locked_and_unknown_equipment() -> void:
	var vendor: EquipmentVendorData = EquipmentVendorData.new()
	vendor.add("flamethrower", 300, Condition.player_level(10))
	assert_eq(vendor.teaser_for("flamethrower"), "Reach level 10 to unlock.")
	assert_eq(vendor.teaser_for("not_in_stock"), "")


func test_price_for() -> void:
	var vendor: EquipmentVendorData = EquipmentVendorData.new()
	vendor.add("wicked_dagger", 100)
	assert_eq(vendor.price_for("wicked_dagger"), 100)
	assert_eq(vendor.price_for("not_in_stock"), 0)


func test_vendor_appears_when_gated() -> void:
	var vendor: EquipmentVendorData = EquipmentVendorData.new()
	vendor.appears_when = Condition.secret_found("hidden_path")
	var state: UnlockState = UnlockState.new()
	assert_false(vendor.is_open(state))
	state.found_secrets.append("hidden_path")
	assert_true(vendor.is_open(state))


## Part C: the real default stock - 5 basic pieces always for sale, 5 advanced locked behind the
## same level-up reward Part D announces.
func test_default_stock_has_five_basic_and_five_advanced() -> void:
	var vendor: EquipmentVendorData = EquipmentVendorScreen.default_stock()
	assert_eq(vendor.entries.size(), 13 + DraftGear.VENDOR_PIECES.size(), "Fable big pass Nov 23: + the modest draft pieces, cheap and there from the start. the original ten plus two cheap early pieces (Oct 16) plus the Blade of Earned Reputation (Oct 29)")
	var closed: UnlockState = UnlockState.new()
	var available: Array[String] = vendor.available_equipment_ids(closed)
	var locked: Array[String] = vendor.locked_equipment_ids(closed)
	assert_eq(available.size(), 12, "Dec 8 (Part D3): 12 pieces from the start (2 helms, 3 weapons, 2 armors, 2 boots, 3 relics)")
	assert_eq(locked.size(), 6 + 8, "6 advanced pieces (Oct 29: the Blade) and the 8 basics that wait for the first and second freed zone")
	for id: String in available:
		assert_false((content.equipment_piece(id) as EquipmentData).advanced, "%s should be basic" % id)
	for id: String in locked:
		assert_true((content.equipment_piece(id) as EquipmentData).advanced or ArmoryStock.zones_needed(id) > 0, "%s should be advanced, or a basic that waits for a freed zone" % id)
	var opened: UnlockState = UnlockState.new()
	opened.player_level = ProgressionTable.EQUIPMENT_VENDOR_UNLOCK_LEVEL
	assert_eq(vendor.available_equipment_ids(opened).size(), 12 + 6, "levelling up unlocks the advanced rack (the other basics wait for freed zones: Dec 8, Part D3)")
