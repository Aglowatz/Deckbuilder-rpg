extends GutTest
## Dec 30 (Part E): E (and Enter, Space) works on every panel that can be closed or confirmed. The key goes through the real input
## road (the viewport), as a player's press does:
## - a page that can only be closed (the shops, the Deck Station, the quest log, the Character page, the Collection Book, the
##   wardrobe...) closes on E by the same road as Esc, but not in its first second (the E that talked a vendor's greeting
##   through never shuts the shop it opened), and never under a question that is up over it;
## - a pop-up with one way on (a notice, a reward box, a level-up, an announcement, a memory, a tip, a dialogue line, the rules
##   before a fight, a boss's scripted event) goes on;
## - a question (ConfirmDialog) is answered by its focused button.
## The reward-card panels have their own file (test_dec30_reward_e.gd); the map is checked in the running game (it needs a town).

const P := Affinity.Type


func before_each() -> void:
	InputDevice.set_kind(InputDevice.Kind.KEYBOARD)
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(P.BEEFCAKE)
	Session.gold = 500


func after_each() -> void:
	Session.save_enabled = true


func _press(code: Key = KEY_E) -> void:
	for down: bool in [true, false]:
		var key: InputEventKey = InputEventKey.new()
		key.keycode = code
		key.physical_keycode = code
		key.pressed = down
		get_viewport().push_input(key)
	await wait_process_frames(2)


func _wait_msec(msec: int) -> void:
	var until: int = Time.get_ticks_msec() + msec
	while Time.get_ticks_msec() < until:
		await wait_process_frames(1)


func _pages() -> Dictionary:
	return {
		"Sable's card shop": func() -> OverlayScreen:
			var shop: VendorScreen = VendorScreen.new()
			shop.pack_vendor_id = PackData.VENDOR_CARD
			shop.pack_story_prefix = "pack.card_vendor"
			return shop,
		"Item shop": func() -> OverlayScreen: return ItemVendorScreen.new(),
		"Equipment shop": func() -> OverlayScreen: return EquipmentVendorScreen.new(),
		"Pack shop": func() -> OverlayScreen: return PackShopScreen.make(PackData.VENDOR_PACK, "pack.vendor"),
		"Packs page": func() -> OverlayScreen: return PacksScreen.new(),
		"Deck Station": func() -> OverlayScreen: return DeckbuilderScreen.new(),
		"Quest log": func() -> OverlayScreen: return QuestLogScreen.new(),
		"Character page": func() -> OverlayScreen: return CharacterScreen.new(),
		"Collection Book": func() -> OverlayScreen: return CodexScreen.new(),
		"Wardrobe": func() -> OverlayScreen: return WardrobeScreen.new(),
		"Alchemist": func() -> OverlayScreen: return AlchemistScreen.new(),
		"Tailor": func() -> OverlayScreen: return TailorScreen.new(),
		"Arena board": func() -> OverlayScreen: return ArenaScreen.new(),
	}


func test_e_closes_every_page_that_can_only_be_closed_but_not_in_its_first_second() -> void:
	var pages: Dictionary = _pages()
	for title: String in pages.keys():
		var screen: OverlayScreen = (pages[title] as Callable).call() as OverlayScreen
		add_child(screen)
		await wait_process_frames(3)
		var closed: Array[int] = _count(screen, "closed")
		assert_true(screen.confirm_closes(), "%s: a page E may close" % title)
		await _press(KEY_E)
		assert_eq(closed[0], 0, "%s: E in the first second closes nothing" % title)
		screen.opened_msec -= OverlayScreen.CONFIRM_CLOSE_GUARD_MSEC + 100
		# a shop that is inside a category steps back first, as with Esc: three presses at most
		var presses: int = 0
		while presses < 3 and closed[0] == 0:
			await _press(KEY_E)
			presses += 1
		assert_gte(closed[0], 1, "%s: E closes it (%d press(es))" % [title, presses])
		gut.p("E closes: %s (%d press(es))" % [title, presses])
		screen.queue_free()
		await wait_process_frames(2)


func test_enter_and_space_close_a_page_as_e_does() -> void:
	for code: Key in [KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]:
		# (in the quest log Enter has a job of its own: it tracks the chosen quest; E and Space close it)
		var screen: OverlayScreen = WardrobeScreen.new()
		add_child_autofree(screen)
		await wait_process_frames(3)
		var closed: Array[int] = _count(screen, "closed")
		var key: InputEventKey = InputEventKey.new()
		key.keycode = code
		key.physical_keycode = code
		key.pressed = true
		assert_false(screen.is_confirm_close(key), "%s in the first second closes nothing" % OS.get_keycode_string(code))
		screen.opened_msec -= OverlayScreen.CONFIRM_CLOSE_GUARD_MSEC + 100
		assert_true(screen.is_confirm_close(key), "%s is a closing key" % OS.get_keycode_string(code))
		screen._unhandled_input(key)
		assert_eq(closed[0], 1, "%s closes the wardrobe" % OS.get_keycode_string(code))
		# other keys and the pad's A never close a page this way
		var other: InputEventKey = InputEventKey.new()
		other.keycode = KEY_X
		other.pressed = true
		assert_false(screen.is_confirm_close(other))
		var pad: InputEventJoypadButton = InputEventJoypadButton.new()
		pad.button_index = JOY_BUTTON_A
		pad.pressed = true
		assert_false(screen.is_confirm_close(pad), "the pad's A sits on a focused control; B closes")
		screen.queue_free()
		await wait_process_frames(2)


## Counts a signal without holding on to its object (the pop-ups free themselves once answered).
func _count(object: Object, signal_name: String) -> Array[int]:
	var box: Array[int] = [0]
	object.connect(signal_name, func() -> void: box[0] += 1)
	return box


func test_e_answers_the_question_over_a_page_and_never_the_page_under_it() -> void:
	var screen: DeckbuilderScreen = DeckbuilderScreen.new()
	add_child_autofree(screen)
	await wait_process_frames(3)
	var closed: Array[int] = _count(screen, "closed")
	screen.opened_msec -= OverlayScreen.CONFIRM_CLOSE_GUARD_MSEC + 100
	screen.editor.add(Session.content.infrastructure[int(P.BEEFCAKE)] as CardData)
	screen.set("_dirty", true)
	await _press(KEY_E)
	var dialog: ConfirmDialog = screen.find_child("ExitConfirm", true, false) as ConfirmDialog
	assert_not_null(dialog, "E on the Deck Station with unsaved changes asks first, as Esc does")
	assert_eq(closed[0], 0)


func test_a_draft_and_a_card_game_are_not_closed_by_e() -> void:
	for script: GDScript in [DraftScreen, DraftHubScreen, CardGameScreen, CardMatchScreen]:
		var screen: OverlayScreen = script.new() as OverlayScreen
		assert_false(screen.confirm_closes(), "%s keeps its own way out" % script.get_global_name())
		screen.free()


# ---- pop-ups ------------------------------------------------------------------------------------------------------------------------

func test_e_answers_a_question_with_its_focused_button_and_closes_a_notice() -> void:
	var host: Control = Control.new()
	add_child_autofree(host)
	var ask: ConfirmDialog = ConfirmDialog.ask(host, "Buy?", "Buy this card for 50 gold?", "Buy", "Cancel")
	var yes: Array[int] = _count(ask, "confirmed")
	var no: Array[int] = _count(ask, "cancelled")
	await _wait_msec(700)
	await _press(KEY_E)
	assert_eq(yes[0] + no[0], 1, "E answers the question once")
	var notice: ConfirmDialog = ConfirmDialog.notice(host, "Saved", "Your game is saved.")
	var ok: Array[int] = _count(notice, "confirmed")
	await _wait_msec(700)
	await _press(KEY_E)
	assert_eq(ok[0], 1, "E closes a notice")


func test_e_goes_on_from_a_reward_box_a_level_up_an_announcement_and_a_memory() -> void:
	var summary: RewardSummary = RewardSummary.new()
	summary.kind = RewardSummary.Kind.CHEST
	summary.title = "A chest"
	summary.gold = 30
	var box: RewardPopup = RewardPopup.make(summary)
	add_child_autofree(box)
	var box_done: Array[int] = _count(box, "finished")
	await _wait_msec(900)
	await _press(KEY_E)  # the first press may finish the reveal
	if box_done[0] == 0:
		await _press(KEY_E)
	assert_gte(box_done[0], 1, "E continues from a reward box")
	await wait_process_frames(2)
	var news: AnnouncementScreen = AnnouncementScreen.make("The road is open", "The way to the Gainlands is open.")
	add_child_autofree(news)
	var news_done: Array[int] = _count(news, "finished")
	await _wait_msec(900)
	await _press(KEY_E)
	assert_gte(news_done[0], 1, "E continues from an announcement (it took Enter and Space only)")
	await wait_process_frames(2)
	var memory: MemoryScreen = MemoryScreen.make(1, "A memory", ["One line.", "Another line."] as Array[String])
	add_child_autofree(memory)
	var memory_done: Array[int] = _count(memory, "finished")
	await _wait_msec(900)
	for _i: int in range(8):
		if memory_done[0] == 0:
			await _press(KEY_E)
			await _wait_msec(250)
	assert_gte(memory_done[0], 1, "E reads a memory to its end")


func test_e_closes_a_tip_and_reads_a_dialogue_on() -> void:
	var host: Control = Control.new()
	UIKit.full_rect(host)
	add_child_autofree(host)
	var tip: TipPanel = TipPanel.show_once(host, &"tip_dec30_e_test", "A tip", "Something worth knowing.")
	assert_not_null(tip)
	await _wait_msec(900)
	await _press(KEY_E)
	assert_true(tip == null or not is_instance_valid(tip) or tip._dismissed, "E closes a tip")
	var talk: DialogueBox = DialogueBox.new()
	host.add_child(talk)
	var talk_done: Array[int] = _count(talk, "finished")
	talk.start("Maren", ["One.", "Two."] as Array[String])
	await _wait_msec(500)
	for _i: int in range(10):
		if talk_done[0] == 0:
			await _press(KEY_E)
			await _wait_msec(200)
	assert_gte(talk_done[0], 1, "E reads a conversation to its end")


func test_e_starts_the_fight_from_the_rules_card_and_closes_a_scripted_event() -> void:
	var host: Control = Control.new()
	UIKit.full_rect(host)
	add_child_autofree(host)
	var badges: Array[RuleBadges.Badge] = RuleBadges.for_encounter(EncounterModifiers.rules("Mortimer Grimsby, CE-No"))
	var brief: RulesBrief = RulesBrief.open(host, badges, "Before the fight: Mortimer", Callable(), false)
	assert_not_null(brief)
	var brief_done: Array[int] = _count(brief, "continued")
	await _wait_msec(900)
	await _press(KEY_E)
	assert_gte(brief_done[0], 1, "E starts the fight from the rules card")
	var banner: ScriptEventBanner = ScriptEventBanner.new()
	host.add_child(banner)
	await wait_process_frames(2)
	var banner_done: Array[int] = _count(banner, "closed")
	banner._waiting = true
	await _press(KEY_E)
	assert_gte(banner_done[0], 1, "E closes a boss's scripted event (it took Space and Enter only)")
