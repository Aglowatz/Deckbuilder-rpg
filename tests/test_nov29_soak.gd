extends GutTest
## Nov 29 (Part D): what the 25-minute soak (seed 6, 1920x1080) found, fixed. The Character page can be opened in the opening forest
## before a Path is chosen, when the hero has no sheet yet: clicking an item slot or an equipment slot then raised a script error
## ("Invalid access to property 'item_slots' on Nil", "Nonexistent function 'has_equipment_slot' in base Nil").

var _profile: PlayerProfile


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	_profile = Session.profile


func after_each() -> void:
	Session.profile = _profile


func test_slots_on_the_character_page_do_nothing_harmful_without_a_hero_sheet() -> void:
	var screen: CharacterScreen = CharacterScreen.new()
	add_child_autofree(screen)
	await wait_frames(2)
	Session.profile = null
	screen._on_item_slot_pressed(0)
	assert_eq(screen._toast.text, CharacterScreen.NO_PROFILE_TEXT, "an item slot says why nothing happens")
	screen._toast.text = ""
	screen._on_equipment_slot_pressed(EquipmentData.Slot.WEAPON)
	assert_eq(screen._toast.text, CharacterScreen.NO_PROFILE_TEXT, "and so does an equipment slot")
	screen._refresh()
	assert_true(is_instance_valid(screen), "the page is still standing")
