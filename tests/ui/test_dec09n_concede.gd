extends GutTest
## Dec 9 night (Part B1): Concede. Esc in a duel opens the pause menu, which offers "Concede" with a confirm ("Concede this duel? It
## counts as a loss."). Conceding is an ordinary loss: the opponent wins the game and the defeat flow runs. It is not offered in the
## tutorial's scripted first fight (its teaching steps wait for plays a concede would skip).

var _screen: BattleScreen
var _menu: PauseMenu
var _results: Array = []


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	_results = []
	_screen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	_screen.screenshot_prepare({"no_tutorial": "true", "no_intro": "true", "fast": "true"})
	add_child_autofree(_screen)
	_screen.finished.connect(func(won: bool) -> void: _results.append(won))
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MULLIGAN, 8.0)
	_menu = PauseMenu.new()
	add_child_autofree(_menu)
	_menu.battle_for_test = _screen


func after_each() -> void:
	get_tree().paused = false


func _until(condition: Callable, limit: float) -> bool:
	var waited: float = 0.0
	while waited < limit:
		if bool(condition.call()):
			return true
		await get_tree().process_frame
		waited += get_process_delta_time()
	return bool(condition.call())


func _button(name_text: String) -> FancyButton:
	return _menu._menu.find_child(name_text, true, false) as FancyButton


func test_the_pause_menu_offers_concede_in_a_duel() -> void:
	_menu.toggle()
	var concede: FancyButton = _button("ConcedeButton")
	assert_not_null(concede, "Concede is on the pause menu while a duel runs")
	if concede != null:
		assert_eq(concede.text.strip_edges(), "Concede")
		assert_eq(concede.focus_mode, Control.FOCUS_ALL, "a controller can reach it")
	_menu.toggle()


func test_it_is_not_offered_outside_a_duel() -> void:
	_menu.battle_for_test = null
	_menu.toggle()
	assert_null(_button("ConcedeButton"))
	_menu.toggle()


func test_it_asks_first_and_keep_playing_changes_nothing() -> void:
	_menu.toggle()
	_button("ConcedeButton").pressed.emit()
	var dialog: ConfirmDialog = _menu._root.find_child("ConcedeConfirm", true, false) as ConfirmDialog
	assert_not_null(dialog, "it asks first")
	assert_eq(PauseMenu.CONCEDE_TITLE, "Concede this duel?")
	assert_eq(PauseMenu.CONCEDE_TEXT, "It counts as a loss.")
	dialog.cancelled.emit()
	await get_tree().process_frame
	assert_false(_screen.game.is_over(), "Keep playing: the duel goes on")
	assert_false(_screen.conceded)
	_menu.toggle()


func test_conceding_is_an_ordinary_loss() -> void:
	_menu.toggle()
	_button("ConcedeButton").pressed.emit()
	var dialog: ConfirmDialog = _menu._root.find_child("ConcedeConfirm", true, false) as ConfirmDialog
	dialog.confirmed.emit()
	assert_false(_menu.visible, "the pause menu closes")
	assert_false(get_tree().paused)
	assert_true(_screen.game.is_over(), "the duel is over")
	assert_eq(_screen.game.winner, 1, "the opponent won it")
	assert_false(_screen.game.is_draw)
	assert_true(_screen.conceded)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.OVER, 8.0)
	assert_eq(_screen.mode, BattleScreen.Mode.OVER, "the defeat flow runs (from the opening hand, too)")
	assert_false(_screen.context.won, "it counts as a loss")
	await _until(func() -> bool: return get_tree().root.find_child("ConcededNote", true, false) != null, 10.0)
	assert_not_null(get_tree().root.find_child("ConcededNote", true, false), "the defeat panel says it was a concede")
	assert_false(_screen.can_concede(), "and it cannot be conceded twice")


func test_a_concede_reaches_the_session_as_the_loss_it_is() -> void:
	# the result goes through `_end_game` like a loss on the board: the same GAME_OVER event, the same winner
	var seen: Array = []
	_screen.game.event_emitted.connect(func(event: GameEvent) -> void:
		if event.type == GameEvent.Type.GAME_OVER:
			seen.append([event.player, event.detail]))
	_screen.concede()
	assert_eq(seen, [[1, "win"]], "one GAME_OVER, won by the opponent")


func test_not_in_the_tutorials_scripted_first_fight() -> void:
	_screen.context.tutorial = true
	assert_false(_screen.can_concede())
	_menu.toggle()
	assert_null(_button("ConcedeButton"), "the scripted first fight has no Concede")
	_menu.toggle()
	_screen.concede()
	assert_false(_screen.game.is_over(), "and calling it does nothing there")
