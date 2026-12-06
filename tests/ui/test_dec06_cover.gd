extends GutTest
## Dec 6, Part A: while a results message, pop-up or overlay is open, the cards under it do not react to the pointer (no zoom,
## no floating preview), and its buttons stay clickable. The owner's case: the Reps game's results with the pointer still on the
## card of the last rep - the card grew over the message and hid "Leave".


func before_each() -> void:
	Settings.reduce_motion = false
	InputDevice.kind = InputDevice.Kind.KEYBOARD
	CardHoverZoom.Watcher.test_mouse = null
	CardHoverZoom.Watcher.active = null
	CardHoverZoom.active = null
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func after_each() -> void:
	CardHoverZoom.Watcher.test_mouse = null
	CardHoverZoom.Watcher.active = null
	CardHoverZoom.active = null
	InputDevice.kind = InputDevice.Kind.KEYBOARD
	Session.zone_run = null


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _open(screen: CardGameScreen, zone_id: String) -> CardGameScreen:
	Session.zone_run = ZoneRun.enter(zone_id, Session.profile, Session.deck)
	screen.zone_id = zone_id
	screen.seed_value = 41
	screen.animate = false
	add_child_autofree(screen)
	await wait_process_frames(3)
	return screen


## Every card under `root` that grows under the pointer and can be seen.
func _zoom_cards(root: Node) -> Array[Control]:
	var found: Array[Control] = []
	for node: Node in root.find_children("*", "Control", true, false):
		var control: Control = node as Control
		if CardHoverZoom.has_zoom(control) and control.is_visible_in_tree():
			found.append(control)
	return found


func _point_at(card: Control) -> void:
	CardHoverZoom.Watcher.test_mouse = card.get_global_rect().get_center()


func _click(at: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = at
		event.global_position = at
		get_tree().root.push_input(event, true)
		await wait_process_frames(2)


func _layer(stops: bool = true) -> Control:
	var layer: Control = Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP if stops else Control.MOUSE_FILTER_IGNORE
	return layer


func _card(parent: Node, at: Vector2 = Vector2(700, 400)) -> Control:
	var holder: Control = Control.new()
	holder.size = CardView.SIZE * 0.4
	holder.position = at
	parent.add_child(holder)
	var view: Control = CardView.wrapped(Session.content.card("C-04"), 0.4)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(view)
	return holder


# ---- the owner's case -----------------------------------------------------------------------------------------------------------


func test_reps_results_with_the_pointer_on_the_card_leave_is_clickable() -> void:
	var screen: RepsCardScreen = await _open(RepsCardScreen.new(), "beefcake") as RepsCardScreen
	screen.hide_how()
	await wait_process_frames(2)
	# the pointer rests on the shown card through the last rep, as a hand does after clicking through the set
	var shown: Control = _zoom_cards(screen)[0]
	_point_at(shown)
	await _wait(0.3)
	assert_true(CardHoverZoom.is_zoomed(shown), "during play the card under the pointer grows, as before")
	await screen.autoplay(8)
	await wait_process_frames(3)
	var panel: Control = screen.result_panel()
	assert_not_null(panel, "the results are up")
	var cards: Array[Control] = _zoom_cards(screen)
	assert_gt(cards.size(), 0, "the table's cards are still there under the results")
	for card: Control in cards:
		_point_at(card)
		await _wait(0.3)
		assert_false(CardHoverZoom.is_away(card), "%s under the results stays its own size with the pointer on it" % card.get_parent().name)
		assert_lt(card.z_index, panel.z_index, "and stays under the message")
	assert_null(CardHoverZoom.active)
	# "Leave" answers a real click while the pointer's card is right there
	var leave: Button = panel.find_child("LeaveButton", true, false) as Button
	var again: Button = panel.find_child("PlayAgain", true, false) as Button
	assert_true(leave.is_visible_in_tree() and again.is_visible_in_tree())
	assert_eq(UiCover.over(leave), null, "nothing lies over the message's own buttons")
	watch_signals(screen)
	watch_signals(leave)
	CardHoverZoom.Watcher.test_mouse = leave.get_global_rect().get_center()
	await _click(leave.get_global_rect().get_center())
	assert_signal_emitted(leave, "pressed", "a click on Leave reaches Leave")


func test_a_card_that_is_grown_when_the_results_open_goes_back_at_once() -> void:
	var screen: RepsCardScreen = await _open(RepsCardScreen.new(), "beefcake") as RepsCardScreen
	screen.hide_how()
	await wait_process_frames(2)
	var shown: Control = _zoom_cards(screen)[0]
	var rest_scale: Vector2 = shown.scale
	var rest_z: int = shown.z_index
	_point_at(shown)
	await _wait(0.3)
	assert_true(CardHoverZoom.is_zoomed(shown))
	screen.finish(true, 3, "EIGHT!", "The set is done.")
	await wait_process_frames(2)
	assert_false(CardHoverZoom.is_away(shown), "back at once, with no tween over the message")
	assert_eq(shown.scale, rest_scale)
	assert_eq(shown.z_index, rest_z)
	# and "Play again" brings the zoom back
	(screen.result_panel().find_child("PlayAgain", true, false) as Button).pressed.emit()
	await wait_process_frames(3)
	var fresh: Control = _zoom_cards(screen)[0]
	_point_at(fresh)
	await _wait(0.3)
	assert_true(CardHoverZoom.is_zoomed(fresh), "a new set: the card grows under the pointer again")


func test_how_to_play_silences_the_table_but_not_its_own_example() -> void:
	var screen: RepsCardScreen = await _open(RepsCardScreen.new(), "beefcake") as RepsCardScreen
	assert_true(screen.how_is_open())
	var how: Control = screen.find_child("HowToPlay", true, false) as Control
	var inside: int = 0
	for card: Control in _zoom_cards(screen):
		if how.is_ancestor_of(card):
			inside += 1
			assert_false(UiCover.is_covered(card), "an example card of How to play is not covered by How to play")
		else:
			assert_true(UiCover.is_covered(card), "a table card under How to play is covered")
			_point_at(card)
			await _wait(0.25)
			assert_false(CardHoverZoom.is_away(card))
	assert_gt(inside, 0)


# ---- every other card game ------------------------------------------------------------------------------------------------------


func test_every_card_game_s_results_silence_the_cards_under_them() -> void:
	var quiz: CardQuizScreen = CardQuizScreen.new()
	var games: Array = [[OrderCardScreen.new(), "gourmand"], [SortCardScreen.new(), "refusemancer"], [FileCardScreen.new(), "necrocrat"], [quiz, "beefcake"], [RepsCardScreen.new(), "beefcake"]]
	for entry: Array in games:
		var screen: CardGameScreen = await _open(entry[0] as CardGameScreen, str(entry[1]))
		var what: String = screen.get_script().get_global_name()
		screen.hide_how()
		await wait_process_frames(2)
		screen.finish(true, 2, "Done!", "A result.")
		await wait_process_frames(2)
		var panel: Control = screen.result_panel()
		assert_not_null(panel, "%s: a results panel" % what)
		for card: Control in _zoom_cards(screen):
			_point_at(card)
			await _wait(0.2)
			assert_false(CardHoverZoom.is_away(card), "%s: a card under the results does not grow" % what)
		assert_eq(UiCover.over(panel.find_child("LeaveButton", true, false) as Control), null, "%s: Leave is on top" % what)
		CardHoverZoom.Watcher.test_mouse = null
		screen.queue_free()
		await wait_process_frames(2)


func test_the_matching_game_s_result_keeps_the_turned_cards_small() -> void:
	var screen: CardMatchScreen = CardMatchScreen.new()
	add_child_autofree(screen)
	await wait_process_frames(3)
	# turn everything up, then end the table
	for index: int in range(screen.game.slot_count()):
		screen.game.matched[index] = true
	screen._refresh()
	await wait_process_frames(2)
	var cards: Array[Control] = _zoom_cards(screen)
	assert_gt(cards.size(), 0, "turned cards on the table")
	_point_at(cards[0])
	await _wait(0.3)
	assert_true(CardHoverZoom.is_zoomed(cards[0]), "during play a turned card grows")
	screen._finish()
	await wait_process_frames(3)
	assert_false(CardHoverZoom.is_away(cards[0]), "the result is up: the grown card went back")
	for card: Control in _zoom_cards(screen):
		_point_at(card)
		await _wait(0.2)
		assert_false(CardHoverZoom.is_away(card), "no turned card grows over Deal again / Leave")
	CardHoverZoom.Watcher.test_mouse = null


# ---- the shared rule ------------------------------------------------------------------------------------------------------------


func test_what_counts_as_a_cover() -> void:
	var page: Control = _layer(false)
	add_child_autofree(page)
	var before: Control = _layer()  # a full-screen backdrop UNDER the card
	page.add_child(before)
	var card: Control = _card(page)
	await wait_process_frames(2)
	assert_false(UiCover.is_covered(card), "what is drawn before the card does not cover it")
	var small: Control = Control.new()
	small.size = Vector2(400, 300)
	small.position = Vector2(600, 300)
	page.add_child(small)
	assert_false(UiCover.is_covered(card), "a small panel beside it is not a cover")
	var glass: Control = _layer(false)
	page.add_child(glass)
	assert_false(UiCover.is_covered(card), "a full-screen layer that lets the mouse through is not a cover")
	var dialog: Control = _layer()
	glass.add_child(dialog)
	assert_eq(UiCover.over(card), dialog, "a full-screen layer that stops the mouse is, also inside a wrapper")
	var own: Control = _card(dialog)
	assert_false(UiCover.is_covered(own), "a card of the dialog itself is not covered by it")
	dialog.visible = false
	assert_false(UiCover.is_covered(card), "hidden: no cover")
	dialog.visible = true
	dialog.queue_free()
	assert_false(UiCover.is_covered(card), "closing: no cover")
	await wait_process_frames(2)
	UiCover.mark(small)
	assert_eq(UiCover.over(card), small, "a pop-up marked by hand covers whatever its size")
	small.visible = false
	assert_false(UiCover.is_covered(card))


func test_a_canvas_layer_above_covers_and_one_below_does_not() -> void:
	var page: Control = _layer(false)
	add_child_autofree(page)
	var card: Control = _card(page)
	var above: CanvasLayer = CanvasLayer.new()
	above.layer = 5
	add_child_autofree(above)
	var below: CanvasLayer = CanvasLayer.new()
	below.layer = -5
	add_child_autofree(below)
	below.add_child(_layer())
	await wait_process_frames(2)
	assert_false(UiCover.is_covered(card), "a layer drawn under the page does not cover it")
	var pause: Control = _layer()
	above.add_child(pause)
	assert_eq(UiCover.over(card), pause, "a menu on a higher canvas layer covers the page")
	assert_false(UiCover.is_covered(_card(pause)), "and not its own cards")


func test_no_zoom_by_signal_or_focus_under_a_cover() -> void:
	var page: Control = _layer(false)
	add_child_autofree(page)
	var card: Control = _card(page)
	card.focus_mode = Control.FOCUS_ALL
	CardHoverZoom.attach(card)
	await wait_process_frames(2)
	card.mouse_entered.emit()
	await _wait(0.25)
	assert_true(CardHoverZoom.is_zoomed(card), "with nothing over it the card grows")
	var dialog: Control = _layer()
	page.add_child(dialog)
	await wait_process_frames(2)
	assert_false(CardHoverZoom.is_away(card), "a dialog opened: the grown card is back at once")
	card.mouse_entered.emit()
	card.focus_entered.emit()
	await _wait(0.25)
	assert_false(CardHoverZoom.is_away(card), "and neither the pointer nor the focus grows it under the dialog")
	dialog.free()
	card.mouse_entered.emit()
	await _wait(0.25)
	assert_true(CardHoverZoom.is_zoomed(card), "the dialog closed: it grows again")
	card.mouse_exited.emit()


func test_the_floating_preview_and_the_hover_tip_stay_away_under_a_cover() -> void:
	var page: Control = _layer(false)
	add_child_autofree(page)
	var card: Control = _card(page)
	var preview: HoverPreview = HoverPreview.new()
	page.add_child(preview)
	await wait_process_frames(2)
	preview.show_for(card, Session.content.card("C-04"))
	assert_true(preview.visible, "the preview shows for a card with nothing over it")
	var dialog: Control = _layer()
	page.add_child(dialog)
	await wait_process_frames(2)
	assert_false(preview.visible, "a dialog opened over the card: the preview is gone")
	preview.show_for(card, Session.content.card("C-04"))
	assert_false(preview.visible, "and does not come up under it")
	assert_null(HoverTip._show(card, "Title", "Body", UIStyle.GOLD), "no hover tip under it either")
	dialog.free()
	var tip: Control = HoverTip._show(card, "Title", "Body", UIStyle.GOLD)
	assert_not_null(tip, "the tip is back when the dialog is gone")
	if tip != null:
		tip.free()


func test_the_battle_hover_asks_too() -> void:
	var code: String = FileAccess.get_file_as_string("res://ui/battle/battle_screen.gd")
	assert_string_contains(code, "if UiCover.is_covered(view):", "a card under a battle dialog does not open the hover box")
	assert_string_contains(code, "UiCover.is_covered(_hovered_view)", "and a dialog that opens over the hovered card closes it")
