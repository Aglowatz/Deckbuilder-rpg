extends GutTest
## Nov 28 (Part C): Escape cancels a target choice in battle (never opening the pause menu with the same press; the controller's B too),
## and the draft table's card places sit under the cards on offer at every window size and on every pick screen.

var _screen: BattleScreen


func _until(condition: Callable, limit: float) -> bool:
	var waited: float = 0.0
	while waited < limit:
		if bool(condition.call()):
			return true
		await get_tree().process_frame
		waited += get_process_delta_time()
	return bool(condition.call())


func _open_battle() -> void:
	Session.save_enabled = false
	Session.new_game()
	Keybinds.reset_all()
	InputDevice.set_kind(InputDevice.Kind.KEYBOARD)
	_screen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	_screen.screenshot_prepare({"no_tutorial": "true", "no_intro": "true", "fast": "true"})
	add_child_autofree(_screen)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MULLIGAN, 8.0)
	_screen._mulligan_choice(true)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MAIN and not _screen.busy and PadFocus.top_root(get_tree()) == null, 10.0)
	await get_tree().process_frame


## Royal Audit in hand with energy and an enemy unit: playing it asks for a target.
func _start_targeting() -> void:
	var game: GameState = _screen.game
	for path: Affinity.Type in Affinity.colored_types():
		GameFactory.add_infrastructure_cards(game, 0, 3, path)
	GameFactory.add_to_field(game, 1, GameFactory.vanilla(2, 2, 1, Affinity.Type.BEEFCAKE, [] as Array[CardEnums.Keyword]))
	var audit: CardInstance = GameFactory.add_to_hand(game, 0, CardSet.card("C-30"))
	_screen._refresh_ui()
	await get_tree().process_frame
	_screen._try_play(audit.uid)


func after_each() -> void:
	InputDevice.set_kind(InputDevice.Kind.KEYBOARD)
	SceneManager.pause_allowed = false
	if SceneManager._pause_menu != null and SceneManager._pause_menu.visible:
		SceneManager._pause_menu.toggle()


func test_escape_cancels_target_selection_without_opening_the_pause_menu() -> void:
	await _open_battle()
	await _start_targeting()
	assert_eq(_screen.mode, BattleScreen.Mode.TARGETING, "Royal Audit asks for a target")
	SceneManager.pause_allowed = true
	var escape: InputEventKey = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.physical_keycode = KEY_ESCAPE
	escape.pressed = true
	get_viewport().push_input(escape)
	await get_tree().process_frame
	assert_eq(_screen.mode, BattleScreen.Mode.MAIN, "Escape cancelled the choice, like the Cancel button")
	assert_false(SceneManager._pause_menu.visible, "and the same press did not open the pause menu")
	assert_eq(_screen.game.players[0].hand.size() > 0, true, "the card is still in hand (nothing was played)")
	# with no target choice up, Escape still opens the pause menu as before
	var again: InputEventKey = escape.duplicate() as InputEventKey
	get_viewport().push_input(again)
	await get_tree().process_frame
	assert_true(SceneManager._pause_menu.visible, "Escape outside a target choice opens the pause menu")


func test_the_controller_back_button_cancels_target_selection() -> void:
	await _open_battle()
	await _start_targeting()
	assert_eq(_screen.mode, BattleScreen.Mode.TARGETING)
	InputDevice.set_kind(InputDevice.Kind.PAD)
	SceneManager.pause_allowed = true
	var back: InputEventJoypadButton = InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_B
	back.pressed = true
	get_viewport().push_input(back)
	await get_tree().process_frame
	assert_eq(_screen.mode, BattleScreen.Mode.MAIN, "B backs out of the choice")
	assert_false(SceneManager._pause_menu.visible, "without the pause menu")


func test_escape_is_only_taken_while_choosing_a_target() -> void:
	await _open_battle()
	assert_false(_screen.escape_cancels_targeting(), "in the main phase Escape is the pause menu's")
	await _start_targeting()
	assert_true(_screen.escape_cancels_targeting())


# ---- C.2 the draft table ---------------------------------------------------------------------------------------------------


func _draft_session() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game()
	Session.draft = null
	Session.pending_draft_result = {}
	Session.gold = 1000
	DraftRules.reload()
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))


## Each card on offer has its place drawn under it, centred, a little larger, whatever the layout.
func _check_places(screen: Control, label: String) -> void:
	var options: Control = screen.find_child("Options", true, false) as Control
	assert_not_null(options, "%s: the options row" % label)
	if options == null:
		return
	var tiles: Array[Node] = options.find_children("Card*", "Button", true, false)
	assert_eq(tiles.size(), 3, "%s: three cards on offer" % label)
	for node: Node in tiles:
		var tile: Control = node as Control
		var slot: Control = tile.find_child("SlotOutline", false, false) as Control
		assert_not_null(slot, "%s: %s has its place" % [label, tile.name])
		if slot == null:
			continue
		var card: Rect2 = tile.get_global_rect()
		var place: Rect2 = slot.get_global_rect()
		assert_almost_eq(place.get_center().x, card.get_center().x, 1.0, "%s: %s's place is centred under it (x)" % [label, tile.name])
		assert_almost_eq(place.get_center().y, card.get_center().y, 1.0, "%s: centred (y)" % label)
		assert_between(place.size.x - card.size.x, DraftKit.SLOT_MARGIN, DraftKit.SLOT_MARGIN * 2.5, "%s: a margin round the card" % label)
		assert_between(place.size.y - card.size.y, DraftKit.SLOT_MARGIN, DraftKit.SLOT_MARGIN * 2.5, "%s: above and below too" % label)
		assert_eq(tile.get_child(0), slot, "%s: drawn first, under the card" % label)


func test_the_pick_screen_draws_each_place_under_its_card_at_both_sizes() -> void:
	_draft_session()
	assert_true(Session.start_draft(DraftArena.CLASSIC_ID, [int(Affinity.Type.BEEFCAKE)] as Array[int]))
	assert_eq(DraftScreen.baize_id(), DraftScreen.BAIZE_CLEAN_ID, "the table without the painted places")
	for size: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(1600, 1200)]:
		get_tree().root.size = size
		var screen: DraftScreen = DraftScreen.new()
		add_child_autofree(screen)
		await get_tree().process_frame
		await get_tree().process_frame
		_check_places(screen, "pick at %dx%d" % [size.x, size.y])
		screen.queue_free()
		await get_tree().process_frame
	get_tree().root.size = Vector2i(1920, 1080)


func test_the_dungeon_pick_draws_each_place_under_its_card() -> void:
	_draft_session()
	assert_true(Session.start_draft(DraftArena.CLASSIC_ID, [int(Affinity.Type.BEEFCAKE)] as Array[int]))
	var guard: int = 0
	while Session.draft != null and Session.draft.phase == DraftState.PHASE_PICK and guard < 100:
		guard += 1
		Session.draft_pick(0)
	DraftEngine.make_dungeon_offer(Session.content, Session.draft, 2, false)
	var screen: DraftScreen = DraftScreen.new()
	screen.dungeon_mode = true
	add_child_autofree(screen)
	await get_tree().process_frame
	await get_tree().process_frame
	_check_places(screen, "dungeon pick")


func test_the_clean_baize_and_its_batch_row_exist() -> void:
	assert_true(UiArt.has("UI-DRAFT-BG-CLEAN"), "the cleaned picture is in the game")
	assert_true(UiArt.has("UI-DRAFT-BG"), "the original is kept")
	assert_true(FileAccess.file_exists("res://tools/art/clean_draft_baize.py"), "and the tool that made it")
	assert_true(FileAccess.get_file_as_string("res://docs/art/batch22.csv").contains("UI-DRAFT-BG-CLEAN,"), "Batch 22 asks for a clean painting")
