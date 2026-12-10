extends GutTest
## Dec 9 night (Parts B5, B6, B7): rewards are shown with their pictures.
##   B5: a minigame's result shows the small square icon next to each reward name (every card game and the card quiz).
##   B6: Dex's matching table ends on the standard result pop-up: won or lost, what was earned with its picture, Continue.
##   B7: the Arena (the Grand Clashatorium and the Puzzle Tables, which share its screen) shows its prizes as pictures: each
##       bout's row, the podium's tier prize, the result banner, the Victory and Tier complete pop-ups.


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func after_each() -> void:
	Session.zone_run = null


func _first(kind: String) -> String:
	if kind == "item":
		return str(Session.content.items.keys()[0])
	if kind == "equipment":
		return "first_pick_fedora"
	if kind == "pack":
		return PackCatalog.all()[0].id
	return "C-01"


# ---- the chips themselves ---------------------------------------------------------------------------------


func test_every_kind_of_reward_gets_a_picture_and_its_name() -> void:
	var reward: Dictionary = {"gold": 90, "xp": 40, "item": _first("item"), "equipment": _first("equipment"), "pack": _first("pack"), "card": "C-01",
		"essence": {int(Affinity.Type.BEEFCAKE): 5}, "text": "A plain line"}
	var row: HFlowContainer = RewardChips.row(reward)
	add_child_autofree(row)
	await wait_frames(2)
	var names: Array[String] = RewardChips.names_of(row)
	for wanted: String in ["gold", "xp", "item:%s" % _first("item"), "equipment:first_pick_fedora", "pack:%s" % _first("pack"), "card:C-01", "essence:%d" % int(Affinity.Type.BEEFCAKE), "text"]:
		assert_true(names.has(wanted), "a chip for %s" % wanted)
	assert_eq(row.get_child_count(), names.size())
	var four: HFlowContainer = RewardChips.row({"essence": {1: 2, 2: 2, 3: 2, 4: 2}})
	add_child_autofree(four)
	assert_eq(four.get_child_count(), 1, "four Paths paying the same share one chip")
	assert_eq((four.get_child(0).get_node(^"Name") as Label).text, "2 essence of each Path")
	assert_eq((four.get_child(0).get_node(^"Icon") as Control).get_child_count(), 4, "with the four icons")
	assert_true(RewardChips.all_pictured(row), "every chip but the plain line has a picture")
	var texts: PackedStringArray = []
	for chip: Node in row.get_children():
		texts.append((chip.get_node(^"Name") as Label).text)
		if not bool(chip.get_meta("plain", false)):
			var icon: Control = chip.get_node(^"Icon") as Control
			assert_gte(icon.get_combined_minimum_size().x, 28.0, "a picture of a readable size")
	assert_true(texts.has("+90 gold") and texts.has("+40 XP"))
	assert_true(texts.has(Session.content.item(_first("item")).display_name))
	assert_true(texts.has("5 Beefcake essence"))


func test_an_empty_reward_makes_no_chips() -> void:
	var row: HFlowContainer = RewardChips.row({"gold": 0, "xp": 0, "item": "", "first_win": false, "stars": 0})
	assert_eq(row.get_child_count(), 0)
	row.free()


# ---- B5: the minigames ------------------------------------------------------------------------------------


func _open(screen: CardGameScreen, zone_id: String) -> CardGameScreen:
	Session.zone_run = ZoneRun.enter(zone_id, Session.profile, Session.deck)
	screen.zone_id = zone_id
	screen.seed_value = 41
	screen.animate = false
	add_child_autofree(screen)
	await wait_process_frames(3)
	return screen


func test_every_card_games_result_shows_its_rewards_with_icons() -> void:
	var screens: Dictionary = {"beefcake": RepsCardScreen.new(), "gourmand": OrderCardScreen.new(), "refusemancer": SortCardScreen.new(), "necrocrat": FileCardScreen.new()}
	for zone_id: String in screens.keys():
		var screen: CardGameScreen = await _open(screens[zone_id] as CardGameScreen, zone_id)
		screen.hide_how()
		watch_signals(screen)
		screen.finish(true, 3, "Won", "A test win.")
		await wait_process_frames(2)
		var paid: Dictionary = get_signal_parameters(screen, "game_finished")[1] as Dictionary
		var panel: Control = screen.result_panel()
		var chips: Control = panel.find_child(RewardChips.ROW_NAME, true, false) as Control
		var label: Label = panel.find_child("Reward", true, false) as Label
		var names: Array[String] = RewardChips.names_of(chips) if chips != null else ([] as Array[String])
		if int(paid.get("gold", 0)) > 0:
			assert_true(names.has("gold"), "%s: the gold has its coin" % zone_id)
		if int(paid.get("xp", 0)) > 0:
			assert_true(names.has("xp"), "%s: the XP has its badge" % zone_id)
		if not str(paid.get("item", "")).is_empty():
			assert_true(names.has("item:%s" % str(paid["item"])), "%s: the item has its icon" % zone_id)
		if not str(paid.get("gear_shown", "")).is_empty():
			assert_true(names.has("equipment:%s" % str(paid["gear_shown"])), "%s: the piece of gear has its icon" % zone_id)
		assert_false(names.is_empty(), "%s: a first win pays something, shown as chips" % zone_id)
		assert_true(RewardChips.all_pictured(chips), "%s: every reward has a picture" % zone_id)
		assert_false(label.visible, "%s: the chips stand in for the line of words" % zone_id)
		assert_false(label.text.is_empty(), "%s: (the words are kept for a reader)" % zone_id)
		screen.queue_free()
		await wait_process_frames(2)


func test_a_lost_game_keeps_its_plain_line() -> void:
	var screen: CardGameScreen = await _open(RepsCardScreen.new(), "beefcake")
	screen.hide_how()
	screen.finish(false, 0, "Lost", "A test loss.")
	await wait_process_frames(2)
	var panel: Control = screen.result_panel()
	assert_null(panel.find_child(RewardChips.ROW_NAME, true, false), "nothing was won: no chips")
	var label: Label = panel.find_child("Reward", true, false) as Label
	assert_true(label.visible)
	assert_string_contains(label.text, "No reward")


func test_the_quiz_uses_the_same_result() -> void:
	assert_true(CardQuizScreen.new().get_script().get_base_script() == CardGameScreen, "the card quiz is a CardGameScreen: one result panel for all five")
	var source: String = FileAccess.get_file_as_string("res://ui/zone/card_games/card_game_screen.gd")
	assert_string_contains(source, "RewardChips.row(shown, 40.0, 28)")
	for path: String in ["res://ui/zone/card_games/card_quiz_screen.gd", "res://ui/zone/card_games/reps_card_screen.gd", "res://ui/zone/card_games/order_card_screen.gd", "res://ui/zone/card_games/sort_card_screen.gd", "res://ui/zone/card_games/file_card_screen.gd"]:
		assert_false(FileAccess.get_file_as_string(path).contains("func finish("), "%s has no result panel of its own" % path)


# ---- B6: Dex's table ---------------------------------------------------------------------------------------


func _dex(won: bool, moves: int) -> CardMatchScreen:
	var screen: CardMatchScreen = CardMatchScreen.new()
	add_child_autofree(screen)
	await wait_process_frames(3)
	if won:
		for index: int in range(screen.game.slot_count()):
			screen.game.matched[index] = true
		screen.game.pairs_found = MatchGame.PAIRS
	screen.game.moves = moves
	screen._finish()
	await wait_process_frames(2)
	return screen


func test_dex_shows_the_standard_result_pop_up_on_a_win() -> void:
	var screen: CardMatchScreen = await _dex(true, 1)
	var popup: AnnouncementScreen = screen.result_popup
	assert_not_null(popup, "a result pop-up")
	assert_true(bool(popup.get_meta("won")))
	assert_eq((popup.find_child("AnnouncementTitle", true, false) as Label).text, "You beat Dex!")
	var button: Button = popup.find_child("ContinueButton", true, false) as Button
	assert_not_null(button, "with a Continue button")
	assert_eq(button.text.strip_edges(), "Continue")
	button.pressed.emit()
	await wait_process_frames(3)
	assert_null(screen.result_popup, "Continue closes it; Deal again and Leave wait on the table")


func test_dex_shows_it_on_a_loss_too() -> void:
	var screen: CardMatchScreen = await _dex(false, CardMatchCircuit.TABLE_MAX_MOVES)
	var popup: AnnouncementScreen = screen.result_popup
	assert_not_null(popup)
	assert_false(bool(popup.get_meta("won")))
	assert_eq((popup.find_child("AnnouncementTitle", true, false) as Label).text, "Out of moves")
	assert_true(popup.extra_lines.has("No reward this time. Deal again whenever you like."))
	assert_null(popup.find_child(RewardChips.ROW_NAME, true, false))
	screen._new_game()
	await wait_process_frames(2)
	assert_null(screen.result_popup, "a new deal clears it")


func test_dexs_final_table_shows_the_prize_with_its_picture() -> void:
	var screen: CardMatchScreen = CardMatchScreen.new()
	screen.table = CardMatchCircuit.FINAL
	add_child_autofree(screen)
	await wait_process_frames(3)
	for index: int in range(screen.game.slot_count()):
		screen.game.matched[index] = true
	screen.game.pairs_found = MatchGame.PAIRS
	screen.game.moves = 1
	for zone_id: String in CardMatchCircuit.ZONES:
		Session.flags[CardMatchCircuit.flag_name(zone_id)] = true
	screen._finish()
	await wait_process_frames(2)
	var chips: Control = screen.result_popup.find_child(RewardChips.ROW_NAME, true, false) as Control
	assert_not_null(chips, "the Circuit's prize is shown")
	assert_true(RewardChips.names_of(chips).has("equipment:%s" % CardMatchCircuit.PRIZE_ID), "the Matching Pair, with its picture")
	assert_true(RewardChips.names_of(chips).has("gold"))
	assert_true(RewardChips.all_pictured(chips))


# ---- B7: the Arena ------------------------------------------------------------------------------------------


func test_the_arenas_rows_and_podium_show_prizes_as_pictures() -> void:
	Session.set_flag(&"arena_unlocked")
	var screen: ArenaScreen = ArenaScreen.new()
	add_child_autofree(screen)
	await wait_frames(3)
	var rows: Array[Node] = screen.find_children("PrizeChips", "", true, false)
	assert_gt(rows.size(), 0, "each bout's prize is a row of chips")
	for row: Node in rows:
		assert_true(RewardChips.all_pictured(row as Control))
		assert_gt(row.get_child_count(), 0)
	var podium: Control = screen.find_child("PodiumChips", true, false) as Control
	assert_not_null(podium, "the open tier's prize on the podium")
	assert_true(RewardChips.all_pictured(podium))


func test_the_arenas_pop_ups_take_the_prize_as_a_reward() -> void:
	var popup: AnnouncementScreen = AnnouncementScreen.make("Victory!", "You won on the sand. Here is what you take home:", [] as Array[String])
	popup.reward = {"gold": 90, "xp": 40, "equipment": "first_pick_fedora"}
	add_child_autofree(popup)
	await wait_frames(2)
	var chips: Control = popup.find_child(RewardChips.ROW_NAME, true, false) as Control
	assert_not_null(chips)
	assert_eq(RewardChips.names_of(chips), ["equipment:first_pick_fedora", "gold", "xp"] as Array[String])
	assert_true(RewardChips.all_pictured(chips))
	var source: String = FileAccess.get_file_as_string("res://ui/town/arena_screen.gd")
	assert_string_contains(source, "victory.reward = prize")
	assert_string_contains(source, "done.reward = (result.get(\"tier_prize\", {}) as Dictionary).duplicate()")
