extends GutTest
## Dec 10 (Part F): Gear Loadouts on the Character page. Five sets; each stores what is worn in all five equipment slots and has a
## typed name; Save current gear (asks before replacing), Equip in one click, Rename, Clear. A saved piece that is gone is left out
## and named. Kept in the save file; a save from before has five empty sets.

var _by_slot: Dictionary = {}


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.set_flag(&"armory_reported")
	Session.set_flag(&"armory_collected")
	Session._open_the_armory(false)
	Session.set_flag(Session.FLAG_ARMORY_EQUIPPED)
	_by_slot = {}
	for piece: Variant in Session.content.equipment.values():
		var gear: EquipmentData = piece as EquipmentData
		if not _by_slot.has(gear.slot):
			_by_slot[gear.slot] = [] as Array[EquipmentData]
		(_by_slot[gear.slot] as Array).append(gear)
		Session.grant_equipment(gear)


func _piece(slot: EquipmentData.Slot, which: int = 0) -> EquipmentData:
	return (_by_slot[slot] as Array)[which] as EquipmentData


func _wear_first_of_each() -> void:
	for slot: EquipmentData.Slot in GearLoadouts.SLOTS:
		assert_true(Session.equip_item(_piece(slot)), "wears %s" % _piece(slot).source_name)


func _screen() -> CharacterScreen:
	var screen: CharacterScreen = CharacterScreen.new()
	add_child_autofree(screen)
	await wait_frames(2)
	return screen


func test_the_set_up_has_gear_in_every_slot() -> void:
	assert_true(Session.gear_unlocked())
	for slot: EquipmentData.Slot in GearLoadouts.SLOTS:
		assert_true(_by_slot.has(slot), "a piece for %s" % EquipmentData.slot_name(slot))
		assert_gte((_by_slot[slot] as Array).size(), 2, "two pieces for %s" % EquipmentData.slot_name(slot))


func test_a_set_stores_all_five_slots_and_one_call_puts_it_on() -> void:
	_wear_first_of_each()
	assert_true(Session.save_gear_loadout(0))
	assert_true(Session.gear_loadouts.is_filled(0))
	assert_eq(Session.gear_loadouts.sets[0].pieces.size(), 5, "all five slots")
	for slot: EquipmentData.Slot in GearLoadouts.SLOTS:
		Session.equip_item(_piece(slot, 1))
	var outcome: GearLoadouts.Outcome = Session.equip_gear_loadout(0)
	assert_true(outcome.ok)
	assert_true(outcome.missing.is_empty())
	assert_eq(outcome.equipped.size(), 5)
	for slot: EquipmentData.Slot in GearLoadouts.SLOTS:
		assert_eq(Session.profile.equipped_in(slot), _piece(slot), EquipmentData.slot_name(slot))
	assert_eq(outcome.line("Loadout 1"), "Equipped \"Loadout 1\".")


func test_a_slot_saved_empty_is_emptied_again() -> void:
	Session.equip_item(_piece(EquipmentData.Slot.WEAPON))
	Session.unequip_slot(EquipmentData.Slot.HELM)
	Session.save_gear_loadout(1)
	Session.equip_item(_piece(EquipmentData.Slot.HELM))
	Session.equip_gear_loadout(1)
	assert_null(Session.profile.equipped_in(EquipmentData.Slot.HELM))
	assert_eq(Session.profile.equipped_in(EquipmentData.Slot.WEAPON), _piece(EquipmentData.Slot.WEAPON))


func test_a_piece_that_is_gone_is_left_out_and_named() -> void:
	_wear_first_of_each()
	Session.save_gear_loadout(2)
	Session.rename_gear_loadout(2, "Boss kit")
	for slot: EquipmentData.Slot in GearLoadouts.SLOTS:
		Session.equip_item(_piece(slot, 1))
	var gone: EquipmentData = _piece(EquipmentData.Slot.HELM)
	Session.profile.owned_equipment.erase(gone)
	var outcome: GearLoadouts.Outcome = Session.equip_gear_loadout(2)
	assert_true(outcome.ok)
	assert_eq(outcome.equipped.size(), 4, "the rest is put on")
	assert_eq(outcome.missing, [gone.source_name] as Array[String])
	assert_eq(Session.profile.equipped_in(EquipmentData.Slot.HELM), _piece(EquipmentData.Slot.HELM, 1), "that slot keeps what it wore")
	assert_eq(outcome.line("Boss kit"), "Equipped \"Boss kit\". Missing: %s (that slot kept what it wore)." % gone.source_name)
	# a piece the game no longer has at all is named by its id
	Session.gear_loadouts.sets[2].pieces[int(EquipmentData.Slot.BOOTS)] = "boots_of_yesteryear"
	assert_true(Session.equip_gear_loadout(2).missing.has("boots_of_yesteryear"))


func test_names_default_rename_and_clear() -> void:
	for index: int in range(GearLoadouts.MAX):
		assert_eq(Session.gear_loadouts.name_of(index), "Loadout %d" % (index + 1))
	assert_eq(GearLoadouts.MAX, 5)
	Session.rename_gear_loadout(3, "  Arena  ")
	assert_eq(Session.gear_loadouts.name_of(3), "Arena")
	Session.rename_gear_loadout(3, "A very long name indeed")
	assert_eq(Session.gear_loadouts.name_of(3).length(), GearLoadouts.MAX_NAME_LENGTH)
	Session.rename_gear_loadout(3, "   ")
	assert_eq(Session.gear_loadouts.name_of(3), "Loadout 4", "an empty name falls back")
	_wear_first_of_each()
	Session.save_gear_loadout(3)
	Session.rename_gear_loadout(3, "Arena")
	assert_true(Session.clear_gear_loadout(3))
	assert_false(Session.gear_loadouts.is_filled(3))
	assert_eq(Session.gear_loadouts.name_of(3), "Loadout 4")
	assert_false(Session.equip_gear_loadout(3).ok, "an empty set puts nothing on")
	assert_false(Session.save_gear_loadout(5), "there is no sixth set")


func test_sets_are_kept_in_the_save_and_old_saves_start_empty() -> void:
	_wear_first_of_each()
	Session.save_gear_loadout(4)
	Session.rename_gear_loadout(4, "Dungeon")
	var data: Dictionary = Session.to_dict()
	assert_true(data.has("gear_loadouts"))
	var text: String = JSON.stringify(data)
	Session.new_game()
	assert_false(Session.gear_loadouts.is_filled(4), "a new game starts empty")
	Session.from_dict(JSON.parse_string(text) as Dictionary)
	assert_true(Session.gear_loadouts.is_filled(4))
	assert_eq(Session.gear_loadouts.name_of(4), "Dungeon")
	assert_eq(Session.gear_loadouts.sets[4].pieces.size(), 5)
	assert_eq(str(Session.gear_loadouts.sets[4].pieces[int(EquipmentData.Slot.BOOTS)]), _piece(EquipmentData.Slot.BOOTS).id)
	# a save from before Dec 10 has no key
	var old: Dictionary = JSON.parse_string(text) as Dictionary
	old.erase("gear_loadouts")
	Session.from_dict(old)
	for index: int in range(GearLoadouts.MAX):
		assert_false(Session.gear_loadouts.is_filled(index))
		assert_eq(Session.gear_loadouts.name_of(index), "Loadout %d" % (index + 1))


func test_the_box_sits_under_the_silhouette_with_five_sets() -> void:
	var screen: CharacterScreen = await _screen()
	var box: Panel = screen.find_child("GearLoadouts", true, false) as Panel
	assert_not_null(box)
	assert_true(box.visible)
	var boots: Button = screen.find_child("EquipSlot_boots", true, false) as Button
	assert_gt(box.position.y, boots.position.y + boots.size.y, "under the figure")
	assert_lt(box.position.x + box.size.x, CharacterScreen.LEVEL_RECT.position.x, "left of the Level panel")
	assert_lte(box.position.y + box.size.y, 1028.0, "above the notice line")
	for index: int in range(5):
		var chip: Button = box.get_node("Loadout_%d" % index) as Button
		assert_eq(chip.text, "Loadout %d" % (index + 1))
		assert_gte(chip.get_theme_font_size(&"font_size"), 18)
		assert_not_null(box.get_node("LoadoutEquip_%d" % index))
		assert_true(Rect2(Vector2.ZERO, box.size).encloses(Rect2(chip.position, chip.size)))
	for node_name: String in ["LoadoutSave", "LoadoutRename", "LoadoutClear"]:
		var button: Button = box.get_node(node_name) as Button
		assert_gte(button.get_theme_font_size(&"font_size"), 18)
		assert_gte(button.size.x, button.get_minimum_size().x, "%s: the words fit" % node_name)
		assert_eq(button.focus_mode, Control.FOCUS_ALL, "a controller can reach it")
	# no two buttons of the box overlap
	var buttons: Array[Node] = box.find_children("*", "Button", false, false)
	assert_eq(buttons.size(), 13)
	for a: int in range(buttons.size()):
		for b: int in range(a + 1, buttons.size()):
			assert_false(Rect2((buttons[a] as Button).position, (buttons[a] as Button).size).intersects(Rect2((buttons[b] as Button).position, (buttons[b] as Button).size)), "%s / %s" % [buttons[a].name, buttons[b].name])


func test_save_equip_rename_and_clear_from_the_page() -> void:
	_wear_first_of_each()
	var screen: CharacterScreen = await _screen()
	var box: Panel = screen.find_child("GearLoadouts", true, false) as Panel
	(box.get_node("Loadout_1") as Button).pressed.emit()
	(box.get_node("LoadoutSave") as Button).pressed.emit()
	assert_true(Session.gear_loadouts.is_filled(1), "an empty set is saved at once")
	assert_null(screen.find_child("LoadoutConfirm", true, false))
	assert_eq(screen._toast.text, "Saved the gear you are wearing as \"Loadout 2\".")
	# saving over it asks first
	Session.equip_item(_piece(EquipmentData.Slot.HELM, 1))
	(box.get_node("LoadoutSave") as Button).pressed.emit()
	await wait_frames(2)
	var confirm: ConfirmDialog = screen.find_child("LoadoutConfirm", true, false) as ConfirmDialog
	assert_not_null(confirm, "asks before replacing")
	assert_eq(str(Session.gear_loadouts.sets[1].pieces[int(EquipmentData.Slot.HELM)]), _piece(EquipmentData.Slot.HELM).id, "not replaced yet")
	confirm.confirmed.emit()
	assert_eq(str(Session.gear_loadouts.sets[1].pieces[int(EquipmentData.Slot.HELM)]), _piece(EquipmentData.Slot.HELM, 1).id)
	confirm.queue_free()
	# one click equips
	Session.equip_item(_piece(EquipmentData.Slot.HELM))
	(box.get_node("LoadoutEquip_1") as Button).pressed.emit()
	assert_eq(Session.profile.equipped_in(EquipmentData.Slot.HELM), _piece(EquipmentData.Slot.HELM, 1))
	assert_eq(screen._toast.text, "Equipped \"Loadout 2\".")
	# an empty set says so
	(box.get_node("LoadoutEquip_4") as Button).pressed.emit()
	assert_string_contains(screen._toast.text, "No gear is saved in \"Loadout 5\" yet")
	# rename with the keyboard
	(box.get_node("Loadout_1") as Button).pressed.emit()
	(box.get_node("LoadoutRename") as Button).pressed.emit()
	await wait_frames(2)
	var edit: LineEdit = screen.find_child("NameEdit", true, false) as LineEdit
	assert_not_null(edit)
	assert_eq(edit.max_length, GearLoadouts.MAX_NAME_LENGTH)
	edit.text = "Boss kit"
	edit.text_submitted.emit(edit.text)
	await wait_frames(2)
	assert_eq((box.get_node("Loadout_1") as Button).text, "Boss kit")
	assert_null(screen.find_child("LoadoutRenamePrompt", true, false))
	# clear asks, then empties
	(box.get_node("LoadoutClear") as Button).pressed.emit()
	await wait_frames(2)
	confirm = screen.find_child("LoadoutConfirm", true, false) as ConfirmDialog
	assert_not_null(confirm)
	confirm.confirmed.emit()
	assert_false(Session.gear_loadouts.is_filled(1))
	assert_eq((box.get_node("Loadout_1") as Button).text, "Loadout 2")


func test_the_box_waits_for_the_armory() -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	assert_false(Session.gear_unlocked())
	var screen: CharacterScreen = await _screen()
	assert_false((screen.find_child("GearLoadouts", true, false) as Panel).visible, "the 'Equipment unlocks' pill stands there until gear opens")
	assert_true((screen.find_child("UnlockPill", true, false) as Control).visible)
	assert_false(Session.save_gear_loadout(0))


func _walk(screen: CharacterScreen, from: Control, direction: Vector2, steps: int) -> Array[String]:
	var names: Array[String] = []
	var at: Control = from
	for _step: int in range(steps):
		at = PadFocus.neighbor(at, direction, screen)
		if at == null:
			break
		names.append(str(at.name))
	return names


func test_a_controller_reaches_the_box_and_every_button_in_it() -> void:
	var screen: CharacterScreen = await _screen()
	var box: Panel = screen.find_child("GearLoadouts", true, false) as Panel
	var boots: Button = screen.find_child("EquipSlot_boots", true, false) as Button
	var down: Array[String] = _walk(screen, boots, Vector2.DOWN, 3)
	assert_gte(down.size(), 2, "down from the Boots: into the box (%s)" % str(down))
	assert_true(box.is_ancestor_of(PadFocus.neighbor(boots, Vector2.DOWN, screen)), "the box is the next stop under the Boots")
	# from the first item slot, left and down lands in the box within a few steps
	var slot: Control = screen.find_child("ItemSlot_0", true, false) as Control
	var at: Control = slot
	var reached: bool = false
	for _step: int in range(12):
		var next: Control = PadFocus.neighbor(at, Vector2.DOWN, screen)
		if next == null:
			break
		at = next
	for _step: int in range(12):
		if box.is_ancestor_of(at):
			reached = true
			break
		var next: Control = PadFocus.neighbor(at, Vector2.LEFT, screen)
		if next == null:
			break
		at = next
	assert_true(reached or box.is_ancestor_of(at), "down, then left from the Items panel reaches the box (stopped on %s)" % str(at.name))
	# inside: every button can be reached from the first chip
	var seen: Dictionary = {}
	var queue: Array[Control] = [box.get_node("Loadout_0") as Control]
	while not queue.is_empty():
		var here: Control = queue.pop_back()
		if seen.has(here.name) or not box.is_ancestor_of(here):
			continue
		seen[here.name] = true
		for direction: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			var next: Control = PadFocus.neighbor(here, direction, screen)
			if next != null:
				queue.append(next)
	assert_eq(seen.size(), 13, "all thirteen buttons: %s" % str(seen.keys()))
	assert_eq(str(PadFocus.neighbor(box.get_node("Loadout_2") as Control, Vector2.DOWN, screen).name), "LoadoutEquip_2", "a set's Equip button is right under its name")
