extends GutTest
## Dec 9 night (Part C, game feel): a card that cannot be played shakes its head; the HP bar keeps the part just lost as a pale segment
## that drains after it; a resource counter pops when its number changes; a plain button dips under the press; and all of it stands
## still under Settings, "Reduce motion and screen shake".

var _screen: BattleScreen
var _motion_before: bool


func before_each() -> void:
	_motion_before = Settings.reduce_motion
	Settings.reduce_motion = false
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func after_each() -> void:
	Settings.reduce_motion = _motion_before


func _battle() -> void:
	_screen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	_screen.screenshot_prepare({"no_tutorial": "true", "no_intro": "true", "fast": "true"})
	add_child_autofree(_screen)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MULLIGAN, 8.0)


func _until(condition: Callable, limit: float) -> bool:
	var waited: float = 0.0
	while waited < limit:
		if bool(condition.call()):
			return true
		await get_tree().process_frame
		waited += get_process_delta_time()
	return bool(condition.call())


func _unplayable_uid() -> int:
	for card: CardInstance in _screen.game.players[0].hand:
		if not card.data.is_infrastructure() and not _screen.game.can_play_card(0, card.uid):
			return card.uid
	return -1


func test_a_card_that_cannot_be_played_shakes() -> void:
	await _battle()
	var uid: int = _unplayable_uid()
	assert_gt(uid, 0, "the opening hand holds a card that cannot be played yet (no energy during the mulligan)")
	var view: CardView = _screen.board.view_for(uid)
	var rest_x: float = view.position.x
	_screen._try_play(uid)
	assert_eq(_screen.board.refused_uid, uid, "the refused card is the one that shakes")
	assert_eq(_screen.board.refuse_count, 1)
	assert_not_null(view.get_node_or_null("RefuseTint"), "it turns red for a moment")
	var moved: bool = await _until(func() -> bool: return absf(view.position.x - rest_x) > 3.0, 0.5)
	assert_true(moved, "it moves sideways")
	await _until(func() -> bool: return false, 0.5)
	assert_almost_eq(view.position.x, rest_x, 1.0, "and comes to rest where it was")
	assert_null(view.get_node_or_null("RefuseTint"), "the tint is gone again")


func test_reduce_motion_keeps_the_refused_card_still() -> void:
	await _battle()
	Settings.reduce_motion = true
	var uid: int = _unplayable_uid()
	var view: CardView = _screen.board.view_for(uid)
	var rest_x: float = view.position.x
	_screen._try_play(uid)
	assert_eq(_screen.board.refuse_count, 1, "the refusal still shows (the tint)")
	var moved: bool = await _until(func() -> bool: return absf(view.position.x - rest_x) > 0.5, 0.35)
	assert_false(moved, "but the card does not shake")


func test_the_hp_bar_keeps_the_lost_part_for_a_moment() -> void:
	var bar: ArtBar = ArtBar.new()
	add_child_autofree(bar)
	bar.max_value = 20
	bar.value = 12
	assert_lt(bar.trail_value, 0.0, "no trail to begin with")
	bar.trail_value = 18.0
	assert_eq(bar.trail_value, 18.0)
	await _battle()
	var plate: Node = _screen.hud._portraits[0]
	assert_not_null(plate, "the hero's plate")
	var plate_bar: Variant = plate.get("_bar")
	if not (plate_bar is ArtBar):
		pass_test("the HP bar art is not installed here: the plain bar has no trail")
		return
	var start: int = int(plate.get("hp"))
	plate.call("set_hp", start - 6, true)
	assert_eq(float(plate.get("trail_from")), float(start), "the trail starts at the HP before the hit")
	assert_eq((plate_bar as ArtBar).trail_value, float(start))
	await _until(func() -> bool: return false, 0.2)
	assert_almost_eq((plate_bar as ArtBar).value, float(start - 6), 0.5, "the bar itself has dropped at once")
	assert_eq((plate_bar as ArtBar).trail_value, float(start), "while the lost part still shows")
	await _until(func() -> bool: return (plate_bar as ArtBar).trail_value < 0.0, 1.5)
	assert_lt((plate_bar as ArtBar).trail_value, 0.0, "then it drains and is gone")
	plate.call("set_hp", start, true)
	assert_lt((plate_bar as ArtBar).trail_value, 0.0, "a heal shows no trail")


func test_a_resource_counter_pops_when_it_changes() -> void:
	await _battle()
	var board: BattleBoard = _screen.board
	var tray: Control = board._tray(0)
	var label: Label = tray.get_node("Count0") as Label
	var before: int = board.count_pops
	board._layout_resources(0)
	assert_eq(board.count_pops, before, "an unchanged number does not pop")
	label.text = "x9"
	board._layout_resources(0)
	assert_eq(board.count_pops, before + 1, "a changed number pops")
	assert_gt(label.scale.x, 1.0, "it starts bigger and settles")
	Settings.reduce_motion = true
	label.text = "x9"
	board._layout_resources(0)
	assert_eq(label.scale, Vector2.ONE, "Reduce motion: no growing, only the colour")


func test_a_plain_button_dips_under_the_press() -> void:
	var button: Button = Button.new()
	button.text = "Plain"
	button.size = Vector2(200, 50)
	add_child_autofree(button)
	var fancy: FancyButton = FancyButton.make("Fancy")
	add_child_autofree(fancy)
	assert_true(UiSounds.wants_press_dip(button))
	assert_false(UiSounds.wants_press_dip(fancy), "a FancyButton has its own press")
	button.button_down.emit()
	await _until(func() -> bool: return button.scale.x < UiSounds.PRESS_DIP + 0.002, 0.5)
	assert_almost_eq(button.scale.x, UiSounds.PRESS_DIP, 0.01, "pressed: a little smaller")
	button.button_up.emit()
	await _until(func() -> bool: return is_equal_approx(button.scale.x, 1.0), 0.5)
	assert_almost_eq(button.scale.x, 1.0, 0.01, "released: back")
	Settings.reduce_motion = true
	button.button_down.emit()
	await _until(func() -> bool: return false, 0.15)
	assert_almost_eq(button.scale.x, 1.0, 0.001, "Reduce motion: it stays")
	button.button_up.emit()


func test_the_setting_is_named_for_what_it_does() -> void:
	var panel: SettingsPanel = SettingsPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame
	var found: bool = false
	for tab: int in range(8):
		panel.show_page(tab)
		var check: Node = panel.find_child("ReduceMotionCheck", true, false)
		if check != null:
			found = true
			var text: String = str(check.get("text")) if check.get("text") != null else ""
			if text == "":
				for label: Node in check.find_children("*", "Label", true, false):
					text += (label as Label).text
			assert_string_contains(text, "Reduce motion and screen shake")
			break
	assert_true(found, "Settings has the Reduce motion and screen shake row")
