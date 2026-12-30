extends GutTest
## Dec 30 (Part E): on every panel that offers a card as a reward (the fight's rewards, the reward pop-up's pick, the draft's
## dungeon pick) a card is only taken by clicking it (or choosing it with the pad) and confirming, or left with "No reward". The
## confirm key with no card picked warns first ("You haven't picked a card. Press E again to leave with no reward.", the pad's
## button named on a pad); a second press leaves with no reward; any other input takes the warning back. No stray key takes or
## discards a card. Each panel with the mouse, the keyboard and the pad.

const P := Affinity.Type

var _device: InputDevice.Kind


func before_each() -> void:
	_device = InputDevice.kind
	InputDevice.set_kind(InputDevice.Kind.KEYBOARD)
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(P.BEEFCAKE)
	Session.pending_popups.clear()
	SceneManager.busy = true  # a confirmed reward never changes the scene under the test


func after_each() -> void:
	SceneManager.busy = false
	InputDevice.set_kind(_device)
	Session.pending_popups.clear()
	Session.pending_reward = null
	Session.draft_dungeon_active = false
	Session.close_draft()
	Session.save_enabled = true


func _key(code: Key) -> InputEventKey:
	var key: InputEventKey = InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = true
	return key


func _pad(button: JoyButton = JOY_BUTTON_A) -> InputEventJoypadButton:
	var press: InputEventJoypadButton = InputEventJoypadButton.new()
	press.button_index = button
	press.pressed = true
	return press


func _click() -> InputEventMouseButton:
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	return click


func _gap() -> void:
	var until: int = Time.get_ticks_msec() + NoPickWarning.SECOND_PRESS_GAP_MSEC + 80
	while Time.get_ticks_msec() < until:
		await wait_process_frames(1)


# ---- the warning itself ---------------------------------------------------------------------------------------------------------

func test_the_warning_names_the_key_or_the_pads_button_and_any_other_input_takes_it_back() -> void:
	var warning: NoPickWarning = NoPickWarning.make()
	add_child_autofree(warning)
	assert_false(warning.visible)
	assert_eq(NoPickWarning.TEXT, "You haven't picked a card. Press {confirm} again to leave with no reward.")
	assert_false(warning.confirm_pressed(), "the first press only warns")
	assert_true(warning.visible and warning.armed)
	assert_eq(warning.text, "You haven't picked a card. Press E again to leave with no reward.", "the brief's own words")
	assert_eq(NoPickWarning.words(_key(KEY_ENTER)), "You haven't picked a card. Press Enter again to leave with no reward.")
	assert_eq(NoPickWarning.words(_key(KEY_SPACE)), "You haven't picked a card. Press Space again to leave with no reward.")
	assert_false(warning.confirm_pressed(), "a bounce of the same press is no answer")
	await _gap()
	assert_true(warning.confirm_pressed(), "the second press leaves")
	assert_false(warning.visible or warning.armed)
	# any other input cancels: a key, a click, a pad button; the confirm key itself does not
	for other: InputEvent in [_key(KEY_X), _key(KEY_ESCAPE), _click(), _pad(JOY_BUTTON_B)]:
		warning.confirm_pressed()
		assert_true(warning.armed)
		warning._input(other)
		assert_false(warning.armed, "%s takes the warning back" % other.as_text())
		assert_false(warning.visible)
	warning.confirm_pressed()
	warning._input(_key(KEY_E))
	assert_true(warning.armed, "E itself keeps it")
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	warning._input(motion)
	assert_true(warning.armed, "moving the mouse is no answer either")
	warning.cancel()
	# on a pad the button is named
	InputDevice.set_kind(InputDevice.Kind.PAD)
	warning.confirm_pressed()
	assert_eq(warning.text, "You haven't picked a card. Press %s again to leave with no reward." % Keybinds.confirm_key())
	assert_false(warning.text.contains("Press E "), "the pad's button, not E: %s" % warning.text)


# ---- the fight's rewards (RewardsScreen) ------------------------------------------------------------------------------------------

func _rewards() -> RewardsScreen:
	var offer: RewardOffer = RewardOffer.new()
	offer.gold = 10
	offer.enemy_name = "Pick Test Elite"
	offer.is_boss = false
	var context: BattleContext = Session.make_npc_challenge_battle("beefcake")
	context.won = true
	context.town_npc_id = ""
	context.enemy_name = offer.enemy_name
	offer.cards = Session.reward_pick(context, false)
	Session.pending_reward = offer
	var screen: RewardsScreen = (load("res://scenes/rewards.tscn") as PackedScene).instantiate() as RewardsScreen
	add_child_autofree(screen)
	return screen


func _owned(cards: Array[CardData]) -> Dictionary:
	var owned: Dictionary = {}
	for card: CardData in cards:
		owned[card.id] = Session.profile.owned_copies(card.id)
	return owned


func test_fight_rewards_keyboard_e_without_a_pick_warns_and_the_second_e_leaves_with_nothing() -> void:
	var screen: RewardsScreen = _rewards()
	await wait_process_frames(2)
	var offer: RewardOffer = Session.pending_reward
	var owned: Dictionary = _owned(offer.cards)
	assert_not_null(screen.find_child("NoRewardButton", true, false), "the button is named No reward")
	for confirm: Key in [KEY_E, KEY_ENTER, KEY_SPACE]:
		screen._input(_key(confirm))
		assert_true(screen.no_pick.visible, "%s with no pick shows the warning" % OS.get_keycode_string(confirm))
		assert_eq(screen.no_pick.text, NoPickWarning.words(_key(confirm)), "the key that was pressed is named")
		assert_false(screen._confirmed, "nothing is taken or left yet")
		assert_null(offer.taken)
		# another key takes it back, and that key does its own job (2 picks the second card) ...
		screen.no_pick._input(_key(KEY_X))
		assert_false(screen.no_pick.visible, "any other key cancels")
	screen._input(_key(KEY_E))
	await _gap()
	screen._input(_key(KEY_E))
	assert_true(screen._confirmed, "the second E leaves")
	assert_null(offer.taken, "with no reward")
	for card: CardData in offer.cards:
		assert_eq(Session.profile.owned_copies(card.id), int(owned[card.id]), "no %s was added" % card.id)


func test_fight_rewards_a_stray_key_never_takes_or_discards_a_card() -> void:
	var screen: RewardsScreen = _rewards()
	await wait_process_frames(2)
	var offer: RewardOffer = Session.pending_reward
	for code: Key in [KEY_ESCAPE, KEY_X, KEY_Q, KEY_TAB, KEY_BACKSPACE, KEY_J, KEY_M, KEY_F]:
		screen._input(_key(code))
		screen._unhandled_input(_key(code))
		assert_false(screen._confirmed, "%s closes nothing" % OS.get_keycode_string(code))
		assert_null(offer.taken)
		assert_eq(screen._selected, -1, "%s picks nothing" % OS.get_keycode_string(code))
	# a pick, then the warning cannot be up: E takes the card the player chose
	screen._input(_key(KEY_2))
	assert_eq(screen._selected, 1)
	screen._input(_key(KEY_E))
	assert_true(screen._confirmed)
	assert_eq(offer.taken, offer.cards[1], "E takes the card that was picked")


func test_fight_rewards_mouse_a_click_picks_and_only_the_buttons_take_or_leave() -> void:
	var screen: RewardsScreen = _rewards()
	await wait_process_frames(2)
	var offer: RewardOffer = Session.pending_reward
	screen._input(_key(KEY_E))
	assert_true(screen.no_pick.visible)
	screen._cards[0].gui_input.emit(_click())
	assert_eq(screen._selected, 0, "the click picks the card")
	assert_false(screen.no_pick.visible, "and takes the warning back")
	assert_false(screen._confirmed, "a click on a card does not take it yet")
	screen._take_button.pressed.emit()
	assert_eq(offer.taken, offer.cards[0], "the Take button does")
	# the No reward button leaves at once (it is the explicit choice)
	var second: RewardsScreen = _rewards()
	await wait_process_frames(2)
	var owned: Dictionary = _owned(Session.pending_reward.cards)
	(second.find_child("NoRewardButton", true, false) as BaseButton).pressed.emit()
	assert_true(second._confirmed)
	assert_null(Session.pending_reward.taken if Session.pending_reward != null else null)
	for id: String in owned.keys():
		assert_eq(Session.profile.owned_copies(id), int(owned[id]))


func test_fight_rewards_pad_a_on_a_card_picks_and_a_with_nothing_picked_warns() -> void:
	InputDevice.set_kind(InputDevice.Kind.PAD)
	var screen: RewardsScreen = _rewards()
	await wait_process_frames(2)
	var offer: RewardOffer = Session.pending_reward
	screen._unhandled_input(_pad())
	assert_true(screen.no_pick.visible, "A with nothing picked and nothing focused warns")
	assert_false(screen.no_pick.text.contains("Press E "), "the pad's button is named: %s" % screen.no_pick.text)
	assert_false(screen._confirmed)
	screen.no_pick._input(_pad(JOY_BUTTON_B))
	assert_false(screen.no_pick.visible, "B takes it back")
	assert_false(screen._confirmed, "and leaves nothing")
	PadClick.click(screen._cards[2])
	assert_eq(screen._selected, 2, "A on the focused card picks it")
	assert_false(screen._confirmed)
	screen._unhandled_input(_pad())
	assert_eq(offer.taken, offer.cards[2], "A again takes the picked card")
	# twice with no pick leaves with nothing
	var second: RewardsScreen = _rewards()
	await wait_process_frames(2)
	second._unhandled_input(_pad())
	await _gap()
	second._unhandled_input(_pad())
	assert_true(second._confirmed)
	assert_null(Session.pending_reward.taken if Session.pending_reward != null else null)


# ---- the reward pop-up's pick (gatekeepers, quests, elites in the world) -------------------------------------------------------------

func _popup() -> RewardPopup:
	Session.pending_popups.clear()
	var context: BattleContext = Session.make_npc_challenge_battle("beefcake")
	context.won = true
	Session.queue_world_pick(context)
	var popup: RewardPopup = RewardPopup.make(Session.pending_popups.pop_front() as RewardSummary)
	add_child_autofree(popup)
	return popup


func _ready_popup(popup: RewardPopup) -> void:
	await wait_process_frames(2)
	popup.frame.finish_reveal()
	popup.frame._age = 5.0
	watch_signals(popup)


func test_reward_popup_keyboard_e_without_a_pick_warns_and_the_second_e_leaves_with_nothing() -> void:
	var popup: RewardPopup = _popup()
	await _ready_popup(popup)
	var owned: Dictionary = _owned(popup.summary.card_choices)
	assert_eq(popup.frame.button.text, "No reward")
	popup.frame._unhandled_input(_key(KEY_E))
	assert_true(popup.no_pick.visible, "E with no pick warns (it used to close the pick with no card)")
	assert_eq(popup.no_pick.text, "You haven't picked a card. Press E again to leave with no reward.")
	assert_signal_not_emitted(popup, "finished")
	assert_false(popup.answered)
	popup.no_pick._input(_key(KEY_X))
	assert_false(popup.no_pick.visible, "another key cancels")
	for stray: Key in [KEY_ESCAPE, KEY_X, KEY_Q, KEY_TAB, KEY_J]:
		popup.frame._unhandled_input(_key(stray))
		popup._input(_key(stray))
		assert_signal_not_emitted(popup, "finished")
		assert_null(popup.summary.picked, "%s picks nothing" % OS.get_keycode_string(stray))
	popup.frame._unhandled_input(_key(KEY_E))
	await _gap()
	popup.frame._unhandled_input(_key(KEY_E))
	assert_signal_emitted(popup, "finished")
	assert_true(popup.answered)
	for card: CardData in popup.summary.card_choices:
		assert_eq(Session.profile.owned_copies(card.id), int(owned[card.id]), "no %s was added" % card.id)


func test_reward_popup_keyboard_e_after_a_pick_keeps_the_card() -> void:
	var popup: RewardPopup = _popup()
	await _ready_popup(popup)
	popup._input(_key(KEY_2))
	var card: CardData = popup.summary.card_choices[1]
	var before: int = Session.profile.owned_copies(card.id)
	popup.frame._unhandled_input(_key(KEY_E))
	assert_signal_emitted(popup, "finished")
	var after: int = Session.profile.owned_copies(card.id)
	assert_true(after == before + 1 or after == Session.copy_cap(card), "E keeps the card that was picked")


func test_reward_popup_mouse_a_click_picks_and_the_button_leaves() -> void:
	var popup: RewardPopup = _popup()
	await _ready_popup(popup)
	popup.frame._unhandled_input(_key(KEY_E))
	assert_true(popup.no_pick.visible)
	(popup.find_child("Pick_0", true, false) as Control).gui_input.emit(_click())
	assert_eq(popup.summary.picked, popup.summary.card_choices[0])
	assert_false(popup.no_pick.visible, "a pick takes the warning back")
	assert_signal_not_emitted(popup, "finished")
	assert_false(popup.frame.click_anywhere, "a click beside the cards closes nothing")
	# the No reward button, clicked, leaves at once
	var second: RewardPopup = _popup()
	await _ready_popup(second)
	var owned: Dictionary = _owned(second.summary.card_choices)
	second.frame.button.pressed.emit()
	assert_signal_emitted(second, "finished")
	for card: CardData in second.summary.card_choices:
		assert_eq(Session.profile.owned_copies(card.id), int(owned[card.id]))


func test_reward_popup_pad_a_with_nothing_picked_warns_and_a_on_a_card_picks() -> void:
	InputDevice.set_kind(InputDevice.Kind.PAD)
	var popup: RewardPopup = _popup()
	await _ready_popup(popup)
	popup.frame._unhandled_input(_pad())
	assert_true(popup.no_pick.visible)
	assert_false(popup.no_pick.text.contains("Press E "), popup.no_pick.text)
	assert_signal_not_emitted(popup, "finished")
	popup.no_pick._input(_pad(JOY_BUTTON_B))
	assert_false(popup.no_pick.visible)
	PadClick.click(popup.find_child("Pick_2", true, false) as Control)
	assert_eq(popup.summary.picked, popup.summary.card_choices[2], "A on the focused card picks it")
	assert_signal_not_emitted(popup, "finished")
	popup.frame._unhandled_input(_pad())
	assert_signal_emitted(popup, "finished")


# ---- the draft's dungeon pick ---------------------------------------------------------------------------------------------------------

func _draft_pick() -> DraftScreen:
	assert_true(Session.start_draft("zone:beefcake", [int(P.BEEFCAKE)] as Array[int]))
	var guard: int = 0
	while Session.draft.phase == DraftState.PHASE_PICK and guard < 100:
		Session.draft_pick(guard % 3)
		guard += 1
	var ids: Array = []
	for card: CardData in Session.content.all_collectible():
		if ids.size() < 3 and card.paths().is_empty() and not card.is_token and card.rarity != CardEnums.Rarity.LEGENDARY and not Session.draft.cards.has(card.id):
			ids.append(card.id)
	Session.draft.offer = {"kind": DraftEngine.KIND_DUNGEON_PICK, "options": ids}
	Session.draft_dungeon_active = true  # as inside the Halls: the pick is the dungeon's
	var screen: DraftScreen = DraftScreen.new()
	screen.dungeon_mode = true
	add_child_autofree(screen)
	return screen


func test_draft_pick_keyboard_e_without_a_pick_warns_and_esc_asks_first() -> void:
	var screen: DraftScreen = _draft_pick()
	await wait_frames(2)
	watch_signals(screen)
	var deck_size: int = Session.draft.cards.size()
	assert_eq((screen.find_child("PassPick", true, false) as Button).text, "No reward")
	screen._unhandled_input(_key(KEY_E))
	assert_true(screen.no_pick.visible, "E with no card chosen warns")
	assert_signal_not_emitted(screen, "closed")
	assert_false(Session.draft.offer.is_empty(), "the offer is still on the table")
	screen.no_pick._input(_key(KEY_X))
	assert_false(screen.no_pick.visible)
	# Esc used to pass at once: it asks now
	screen._unhandled_input(_key(KEY_ESCAPE))
	await wait_frames(2)
	assert_signal_not_emitted(screen, "closed")
	assert_false(Session.draft.offer.is_empty(), "Esc alone throws nothing away")
	assert_not_null(screen._leave_ask, "it asks first")
	screen._leave_ask.queue_free()
	await wait_frames(2)
	screen._unhandled_input(_key(KEY_E))
	await _gap()
	screen._unhandled_input(_key(KEY_E))
	assert_signal_emitted(screen, "closed")
	assert_true(Session.draft.offer.is_empty(), "the second E leaves")
	assert_eq(Session.draft.cards.size(), deck_size, "with no card")


func test_draft_pick_mouse_and_e_take_the_chosen_card() -> void:
	var screen: DraftScreen = _draft_pick()
	await wait_frames(2)
	watch_signals(screen)
	var deck_size: int = Session.draft.cards.size()
	var wanted: String = str((Session.draft.offer["options"] as Array)[1])
	(screen.find_child("Card1", true, false) as Button).pressed.emit()
	await wait_frames(2)
	assert_eq(screen._chosen, 1, "the click chooses")
	assert_signal_not_emitted(screen, "closed")
	assert_eq(Session.draft.cards.size(), deck_size, "and takes nothing yet")
	screen._unhandled_input(_key(KEY_E))
	assert_signal_emitted(screen, "closed")
	assert_eq(Session.draft.cards.size(), deck_size + 1, "E takes the chosen card")
	assert_true(Session.draft.cards.has(wanted))


func test_draft_pick_pad_a_without_a_pick_warns_twice_to_leave() -> void:
	InputDevice.set_kind(InputDevice.Kind.PAD)
	var screen: DraftScreen = _draft_pick()
	await wait_frames(2)
	watch_signals(screen)
	screen._unhandled_input(_pad())
	assert_true(screen.no_pick.visible)
	assert_false(screen.no_pick.text.contains("Press E "), screen.no_pick.text)
	assert_signal_not_emitted(screen, "closed")
	screen.no_pick._input(_pad(JOY_BUTTON_X))
	assert_false(screen.no_pick.armed, "another button takes it back")
	(screen.find_child("PassPick", true, false) as Button).pressed.emit()
	assert_signal_emitted(screen, "closed")
	assert_true(Session.draft.offer.is_empty(), "the No reward button, pressed, leaves at once")
