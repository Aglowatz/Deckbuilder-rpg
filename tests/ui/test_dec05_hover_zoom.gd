extends GutTest
## Dec 5, Part C: no card stays enlarged after the pointer has left it, in every way the pointer can leave (fast out and back in
## while the card is still shrinking, the card moving away under a still pointer, a click, the mouse leaving the window, another
## card taking the zoom), and a grown card stays inside the list that clips it.


func before_each() -> void:
	Settings.reduce_motion = false  # the bugs lived in the tween
	InputDevice.kind = InputDevice.Kind.KEYBOARD
	CardHoverZoom.Watcher.test_mouse = null
	CardHoverZoom.Watcher.active = null
	CardHoverZoom.active = null
	CardSet.load_all()


func after_each() -> void:
	CardHoverZoom.Watcher.test_mouse = null
	CardHoverZoom.Watcher.active = null
	CardHoverZoom.active = null
	InputDevice.kind = InputDevice.Kind.KEYBOARD


func _free_card(at: Vector2, card_scale: float = 0.5) -> Control:
	var holder: Control = Control.new()
	holder.size = CardView.SIZE * card_scale
	holder.position = at
	holder.pivot_offset = holder.size * 0.5
	add_child_autofree(holder)
	var view: CardView = CardView.create(CardSet.card("C-04"), CardView.Mode.FULL)
	holder.add_child(view)
	CardView.fit(view, card_scale)
	return holder


func _row(at: Vector2, count: int, card_scale: float = 0.4) -> Array[Control]:
	var row: HBoxContainer = HBoxContainer.new()
	row.position = at
	add_child_autofree(row)
	var tiles: Array[Control] = []
	for index: int in range(count):
		var tile: Button = Button.new()
		tile.flat = true
		tile.custom_minimum_size = CardView.SIZE * card_scale
		var view: Control = CardView.wrapped(CardSet.card("C-04"), card_scale)
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(view)
		row.add_child(tile)
		tiles.append(tile)
	return tiles


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func test_out_and_back_in_while_it_shrinks_still_ends_at_its_own_size() -> void:
	var holder: Control = _free_card(Vector2(800, 400))
	CardHoverZoom.attach(holder)
	var scale_before: Vector2 = holder.scale
	var position_before: Vector2 = holder.position
	for round: int in range(4):
		holder.mouse_entered.emit()
		await _wait(0.2)
		holder.mouse_exited.emit()
		await _wait(0.05)  # a third of the way back
	holder.mouse_entered.emit()
	await _wait(0.2)
	assert_almost_eq(holder.get_global_rect().size.y, CardHoverZoom.TARGET_HEIGHT, 2.0, "grown to the same size as ever, not more")
	holder.mouse_exited.emit()
	await _wait(0.3)
	assert_false(CardHoverZoom.is_zoomed(holder))
	assert_almost_eq(holder.scale.x, scale_before.x, 0.001, "back at its own size (it used to rest at the size it was caught at)")
	assert_almost_eq(holder.position.x, position_before.x, 0.01)
	assert_almost_eq(holder.position.y, position_before.y, 0.01)
	assert_eq(holder.z_index, 0, "and at its own depth")


func test_the_same_in_a_row_container() -> void:
	var tiles: Array[Control] = _row(Vector2(500, 300), 3)
	await get_tree().process_frame
	var tile: Control = tiles[1]
	CardHoverZoom.attach(tile)
	var before: Rect2 = tile.get_global_rect()
	for round: int in range(4):
		tile.mouse_entered.emit()
		await _wait(0.2)
		tile.mouse_exited.emit()
		await _wait(0.04)
	await _wait(0.3)
	assert_false(CardHoverZoom.is_zoomed(tile))
	assert_almost_eq(tile.scale.x, 1.0, 0.001)
	assert_almost_eq(tile.get_global_rect().size.y, before.size.y, 0.5)
	assert_almost_eq(tile.get_global_rect().position.x, before.position.x, 0.5)


func test_a_watched_card_shrinks_when_the_pointer_steps_just_off_its_place() -> void:
	# the refuse pile's top card: the pointer leaves the small card's own place but is still inside the picture of the grown card
	var holder: Control = _free_card(Vector2(900, 500), 0.18)
	CardHoverZoom.watch(holder)
	var base: Rect2 = holder.get_global_rect()
	CardHoverZoom.Watcher.test_mouse = base.get_center()
	await _wait(0.25)
	assert_true(CardHoverZoom.is_zoomed(holder))
	var grown: Rect2 = holder.get_global_rect()
	assert_gt(grown.size.y, base.size.y * 1.5)
	CardHoverZoom.Watcher.test_mouse = Vector2(base.end.x + 6.0, base.get_center().y)  # off the place, on the grown picture
	assert_true(grown.has_point(CardHoverZoom.Watcher.test_mouse as Vector2))
	await _wait(0.5)
	assert_false(CardHoverZoom.is_zoomed(holder), "the pointer is off the card's place")
	assert_almost_eq(holder.get_global_rect().size.y, base.size.y, 0.5, "and the card is its own size again (it stayed enlarged)")
	CardHoverZoom.Watcher.test_mouse = Vector2(-500, -500)
	await _wait(0.3)
	assert_almost_eq(holder.get_global_rect().size.y, base.size.y, 0.5)


func test_only_one_card_is_grown_at_a_time() -> void:
	var tiles: Array[Control] = _row(Vector2(500, 300), 3)
	await get_tree().process_frame
	for tile: Control in tiles:
		CardHoverZoom.attach(tile)
	tiles[0].mouse_entered.emit()
	assert_true(CardHoverZoom.is_zoomed(tiles[0]))
	tiles[2].focus_entered.emit()  # the focus lands on another card while the pointer rests on the first
	assert_true(CardHoverZoom.is_zoomed(tiles[2]))
	assert_false(CardHoverZoom.is_zoomed(tiles[0]), "the first gives the zoom up")
	await _wait(0.3)
	assert_almost_eq(tiles[0].scale.x, 1.0, 0.001)
	tiles[2].focus_exited.emit()
	await _wait(0.3)
	assert_almost_eq(tiles[2].scale.x, 1.0, 0.001)


func test_a_card_that_moves_away_under_a_still_pointer_shrinks() -> void:
	var holder: Control = _free_card(Vector2(800, 400))
	CardHoverZoom.attach(holder)
	CardHoverZoom.Watcher.test_mouse = holder.get_global_rect().get_center()
	holder.mouse_entered.emit()
	await _wait(0.2)
	assert_true(CardHoverZoom.is_zoomed(holder))
	holder.position += Vector2(-700, 0)  # the row is laid out again; no mouse_exited arrives
	await _wait(0.3)
	assert_false(CardHoverZoom.is_zoomed(holder), "no exit signal came, the card still lets go")
	assert_almost_eq(holder.scale.x, 1.0, 0.001)


func test_a_pointer_that_leaves_without_an_exit_signal_lets_go() -> void:
	var tiles: Array[Control] = _row(Vector2(500, 300), 3)
	await get_tree().process_frame
	CardHoverZoom.attach(tiles[1])
	CardHoverZoom.Watcher.test_mouse = tiles[1].get_global_rect().get_center()
	tiles[1].mouse_entered.emit()
	await _wait(0.2)
	CardHoverZoom.Watcher.test_mouse = Vector2(40, 40)  # gone in one frame
	await _wait(0.3)
	assert_false(CardHoverZoom.is_zoomed(tiles[1]))
	assert_almost_eq(tiles[1].scale.x, 1.0, 0.001)


func test_the_mouse_leaving_the_window_lets_go() -> void:
	var holder: Control = _free_card(Vector2(800, 400))
	CardHoverZoom.attach(holder)
	CardHoverZoom.Watcher.test_mouse = holder.get_global_rect().get_center()
	holder.mouse_entered.emit()
	await _wait(0.2)
	assert_true(CardHoverZoom.is_zoomed(holder))
	holder.get_node("HoverZoomGuard").notification(Node.NOTIFICATION_WM_MOUSE_EXIT)
	assert_false(CardHoverZoom.is_zoomed(holder))
	# a watched card too: the last place the pointer was seen is still on it
	var watched: Control = _free_card(Vector2(300, 400), 0.18)
	CardHoverZoom.watch(watched)
	CardHoverZoom.Watcher.test_mouse = watched.get_global_rect().get_center()
	await _wait(0.2)
	assert_true(CardHoverZoom.is_zoomed(watched))
	watched.get_node("HoverZoomWatcher").notification(Node.NOTIFICATION_WM_MOUSE_EXIT)
	await _wait(0.3)
	assert_false(CardHoverZoom.is_zoomed(watched), "nothing grows while the mouse is outside the window")
	watched.get_node("HoverZoomWatcher").notification(Node.NOTIFICATION_WM_MOUSE_ENTER)
	await _wait(0.2)
	assert_true(CardHoverZoom.is_zoomed(watched), "and it grows again when the mouse is back")


func test_a_click_while_zoomed_does_not_hold_the_zoom() -> void:
	var tiles: Array[Control] = _row(Vector2(500, 300), 3)
	await get_tree().process_frame
	var tile: Button = tiles[1] as Button
	CardHoverZoom.attach(tile)
	var centre: Vector2 = tile.get_global_rect().get_center()
	CardHoverZoom.Watcher.test_mouse = centre
	tile.mouse_entered.emit()
	await _wait(0.2)
	tile.grab_focus()  # what a click does to a button
	tile.pressed.emit()
	assert_true(CardHoverZoom.is_zoomed(tile), "still under the pointer")
	tile.mouse_exited.emit()
	await _wait(0.3)
	assert_false(CardHoverZoom.is_zoomed(tile), "the focus a click leaves behind does not keep it grown")
	assert_almost_eq(tile.scale.x, 1.0, 0.001)
	tile.release_focus()


func test_a_card_grown_by_the_focus_lets_go_when_the_mouse_moves_elsewhere() -> void:
	var tiles: Array[Control] = _row(Vector2(500, 300), 3)
	await get_tree().process_frame
	var tile: Button = tiles[0] as Button
	CardHoverZoom.attach(tile)
	CardHoverZoom.Watcher.test_mouse = Vector2(1500, 900)
	tile.grab_focus()  # a rebuilt screen hands the focus to its first card
	await _wait(0.2)
	assert_true(CardHoverZoom.is_zoomed(tile), "the focus grows it, and it stays grown while nothing else happens")
	CardHoverZoom.Watcher.test_mouse = Vector2(1400, 800)  # the player is using the mouse, somewhere else
	await _wait(0.3)
	assert_false(CardHoverZoom.is_zoomed(tile))
	tile.release_focus()


func test_on_the_controller_the_pointer_does_not_matter() -> void:
	var tiles: Array[Control] = _row(Vector2(500, 300), 3)
	await get_tree().process_frame
	var tile: Button = tiles[0] as Button
	CardHoverZoom.attach(tile)
	InputDevice.kind = InputDevice.Kind.PAD
	CardHoverZoom.Watcher.test_mouse = Vector2(1500, 900)
	tile.mouse_entered.emit()  # PadFocus: the hover follows the focus
	await _wait(0.2)
	CardHoverZoom.Watcher.test_mouse = Vector2(1400, 800)  # the hidden mouse is somewhere else and may drift
	await _wait(0.3)
	assert_true(CardHoverZoom.is_zoomed(tile), "the controller's card stays grown")
	tile.mouse_exited.emit()  # PadFocus: the focus moved on
	await _wait(0.3)
	assert_false(CardHoverZoom.is_zoomed(tile))
	assert_almost_eq(tile.scale.x, 1.0, 0.001)


func test_a_hidden_card_is_its_own_size_at_once() -> void:
	var holder: Control = _free_card(Vector2(800, 400))
	CardHoverZoom.attach(holder)
	holder.mouse_entered.emit()
	await _wait(0.2)
	holder.visible = false
	await _wait(0.05)
	assert_false(CardHoverZoom.is_zoomed(holder))
	assert_almost_eq(holder.scale.x, 1.0, 0.001, "no tween on a hidden card: it must not come back half grown")


func _grid_in_a_list(columns: int, rows: int) -> Array:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.position = Vector2(20, 130)
	scroll.size = Vector2(float(columns) * 190.0 + 30.0, 560.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child_autofree(scroll)
	var grid: HFlowContainer = HFlowContainer.new()
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	var tiles: Array[Control] = []
	for index: int in range(columns * rows):
		var tile: Button = Button.new()
		tile.flat = true
		tile.custom_minimum_size = Vector2(180, 270)
		grid.add_child(tile)
		CardHoverZoom.attach(tile)
		tiles.append(tile)
	return [scroll, tiles]


func test_a_grown_card_stays_inside_the_list_that_clips_it() -> void:
	Settings.reduce_motion = true
	var built: Array = _grid_in_a_list(5, 3)
	var scroll: ScrollContainer = built[0] as ScrollContainer
	var tiles: Array[Control] = built[1] as Array[Control]
	await get_tree().process_frame
	await get_tree().process_frame
	var area: Rect2 = CardHoverZoom.visible_area(tiles[0])
	assert_almost_eq(area.end.x, scroll.get_global_rect().end.x, 20.0, "the list is the visible area, not the whole screen")
	for tile: Control in tiles:
		if not scroll.get_global_rect().intersects(tile.get_global_rect()):
			continue
		tile.mouse_entered.emit()
		assert_true(CardHoverZoom.is_zoomed(tile), "%s grows" % tile.name)
		var rect: Rect2 = tile.get_global_rect()
		assert_gt(rect.size.y, 400.0)
		assert_true(area.grow(0.5).encloses(rect), "%s is whole inside the list when grown: %s in %s" % [tile.name, rect, area])
		tile.mouse_exited.emit()
		assert_almost_eq(tile.scale.x, 1.0, 0.001)
	Settings.reduce_motion = false


func test_a_card_half_scrolled_out_of_the_list_still_grows_whole() -> void:
	Settings.reduce_motion = true
	var built: Array = _grid_in_a_list(5, 4)
	var scroll: ScrollContainer = built[0] as ScrollContainer
	var tiles: Array[Control] = built[1] as Array[Control]
	await get_tree().process_frame
	await get_tree().process_frame
	scroll.scroll_vertical = 130  # the first row is half above the list's top edge
	await get_tree().process_frame
	var area: Rect2 = CardHoverZoom.visible_area(tiles[0])
	assert_lt(tiles[4].get_global_rect().position.y, area.position.y, "the first row is cut by the list's top")
	tiles[4].mouse_entered.emit()
	assert_true(CardHoverZoom.is_zoomed(tiles[4]))
	assert_true(area.grow(0.5).encloses(tiles[4].get_global_rect()), "the top right card grows inside the list")
	tiles[4].mouse_exited.emit()
	Settings.reduce_motion = false


func test_the_large_preview_beside_a_list_goes_when_its_card_is_removed() -> void:
	var preview: HoverPreview = HoverPreview.new()
	add_child_autofree(preview)
	var tile: Button = Button.new()
	tile.position = Vector2(300, 300)
	tile.size = Vector2(120, 180)
	add_child(tile)
	preview.attach(tile, CardSet.card("C-04"))
	tile.mouse_entered.emit()
	assert_true(preview.visible)
	tile.queue_free()  # the list is rebuilt after a click: no mouse_exited comes
	await _wait(0.1)
	assert_false(preview.visible, "the preview does not stay up over a card that is gone")
	var second: Button = Button.new()
	second.size = Vector2(120, 180)
	add_child_autofree(second)
	preview.attach(second, CardSet.card("C-04"))
	second.mouse_entered.emit()
	second.visible = false
	await _wait(0.1)
	assert_false(preview.visible, "nor over a hidden one")
