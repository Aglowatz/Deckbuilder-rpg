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


## Nov 29 night (Part D.3): the soak bot's false alarm. Browsing the Shuffle House's mode tiles changes what the screen shows and
## not its buttons; the bot's fingerprint of a screen now sees that, so answered clicks no longer count as "nothing changing".
func test_browsing_the_shuffle_house_tiles_changes_the_bots_fingerprint() -> void:
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))
	var screen: DraftHubScreen = DraftHubScreen.for_state("", {}) as DraftHubScreen
	add_child_autofree(screen)
	await wait_frames(2)
	var seen: Dictionary = {}
	var last: String = SoakSignature.state_of(screen)
	for mode: String in [DraftArena.MODE_DUNGEON, DraftArena.MODE_MYSTERY, DraftArena.MODE_HIGH, DraftHubScreen.DAILY, DraftArena.MODE_CLASSIC]:
		screen._choose_mode(mode)
		await wait_frames(2)
		var now: String = SoakSignature.state_of(screen)
		assert_ne(now, last, "choosing %s changes what the screen shows" % mode)
		assert_false(seen.has(now), "and each mode shows something of its own")
		seen[now] = true
		last = now
	# the same tile again changes nothing: a screen that truly ignores its clicks is still caught
	screen._choose_mode(DraftArena.MODE_CLASSIC)
	await wait_frames(2)
	assert_eq(SoakSignature.state_of(screen), last, "a click that changes nothing leaves the fingerprint as it was")
	assert_eq(SoakSignature.state_of(null), "")
	assert_true(FileAccess.get_file_as_string("res://tools/soak_bot.gd").contains("SOAK_SIGNATURE.state_of(top)"), "the bot's signature uses it")
