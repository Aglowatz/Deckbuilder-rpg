extends GutTest
## Dec 31 (Part C, busy boards): every row of the battle table fits its free band. The rows of both sides are filled to their maximum
## (`BattleLayoutProbe.FULL`) and swept from 1 card up; a card under the fixed interface (the turn and phase panel, To Combat, End
## Turn, the resource counters, the decks, the Refuse Piles, the plates, the rules list, the items, the log button) fails the test.
## Card tooltips keep off To Combat, End Turn, the turn and phase panel and the hand. The same checks run windowed in three real
## fights (Mortimer, Primm, a Refusemancer's table) with pictures: `bash tools/run_battle_layout_check.sh`.

var _screen: BattleScreen


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.profile.item_slots = 4  # the longest item bar: the player's rows start right of it
	_screen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	_screen.screenshot_prepare({"no_tutorial": "true", "no_intro": "true", "fast": "true"})
	add_child_autofree(_screen)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MULLIGAN, 8.0)
	_screen._mulligan_choice(true)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MAIN, 8.0)


func _until(condition: Callable, limit: float) -> bool:
	var waited: float = 0.0
	while waited < limit:
		if bool(condition.call()):
			return true
		await get_tree().process_frame
		waited += get_process_delta_time()
	return bool(condition.call())


func _stage(spec: Dictionary) -> void:
	BattleLayoutProbe.stage(_screen, spec)
	await wait_frames(3)


# ---- the fit itself ---------------------------------------------------------------------------------------------------------

func test_a_row_of_up_to_six_is_as_it_always_was() -> void:
	for count: int in range(1, 7):
		var fit: Dictionary = BattleBoard.row_fit(count, BattleBoard.SCALE_BF, BattleBoard.BF_SPACING, BattleBoard.ROW_LEFT, BattleBoard.FIELD_RIGHT[1], BattleBoard.CENTER_X)
		assert_almost_eq(float(fit["scale"]), BattleBoard.SCALE_BF, 0.0001, "%d units: full size" % count)
		assert_almost_eq(float(fit["step"]), BattleBoard.BF_SPACING, 0.0001, "%d units: the usual spacing" % count)
		assert_false(bool(fit["crowded"]), "%d units" % count)
		if count <= 5:
			assert_almost_eq(float(fit["center"]), BattleBoard.CENTER_X, 0.01, "%d units: centred where the board is" % count)


func test_past_six_the_cards_shrink_a_little_then_overlap_and_never_leave_the_band() -> void:
	for seat: int in range(2):
		var left: float = BattleBoard.ROW_LEFT
		var right: float = BattleBoard.FIELD_RIGHT[seat]
		var last_scale: float = BattleBoard.SCALE_BF
		for count: int in range(1, 25):
			var fit: Dictionary = BattleBoard.row_fit(count, BattleBoard.SCALE_BF, BattleBoard.BF_SPACING, left, right, BattleBoard.CENTER_X)
			var scale: float = float(fit["scale"])
			assert_true(scale >= BattleBoard.SCALE_BF * BattleBoard.ROW_MIN_SHARE - 0.0001, "%d units: never smaller than %.0f %% of full size" % [count, BattleBoard.ROW_MIN_SHARE * 100.0])
			assert_true(scale <= last_scale + 0.0001, "%d units: a longer row is never drawn larger" % count)
			last_scale = scale
			var half: float = (float(count - 1) * float(fit["step"]) + CardView.SIZE.x * scale * BattleBoard.FIELD_TILT_PAD) * 0.5
			assert_true(float(fit["center"]) - half >= left - 0.5, "%d units: inside the band on the left" % count)
			assert_true(float(fit["center"]) + half <= right + 0.5, "%d units: inside the band on the right" % count)
			if count in [7, 8]:
				assert_true(scale < BattleBoard.SCALE_BF, "%d units: drawn a little smaller" % count)
			if count <= 8:
				assert_almost_eq(float(fit["strip"]), 1.0, 0.001, "%d units: nothing overlaps yet" % count)
			if count >= 12:
				assert_true(float(fit["strip"]) < 1.0, "%d units: fanned" % count)


func test_the_stat_plate_moves_into_the_part_of_a_fanned_card_that_shows() -> void:
	var unit: CardData = BattleLayoutProbe._cards(func(card: CardData) -> bool: return card.is_unit() and not card.is_token, 1)[0]
	var view: CardView = CardView.create(unit, CardView.Mode.COMPACT)
	add_child_autofree(view)
	await wait_frames(1)
	var rest: Vector2 = view.stat_span()
	assert_true(rest.y > rest.x, "a unit has a stat plate")
	view.set_strip(0.55)
	var moved: Vector2 = view.stat_span()
	assert_true(moved.y <= CardView.SIZE.x * 0.55 + 0.5, "the whole plate is inside the left 55 %% (it ends at %.0f)" % moved.y)
	assert_true(moved.x >= 0.0)
	assert_almost_eq(moved.y - moved.x, rest.y - rest.x, 0.01, "its size is unchanged")
	view.set_mode(CardView.Mode.FULL)
	view.set_mode(CardView.Mode.COMPACT)
	assert_true(view.stat_span().y <= CardView.SIZE.x * 0.55 + 0.5, "a rebuilt card keeps it there")
	view.set_strip(1.0)
	assert_almost_eq(view.stat_span().x, rest.x, 0.01, "and it goes back")


# ---- the table --------------------------------------------------------------------------------------------------------------

func test_full_rows_of_both_sides_lie_under_nothing() -> void:
	await _stage(BattleLayoutProbe.FULL)
	var problems: PackedStringArray = BattleLayoutProbe.card_problems(_screen)
	assert_eq(problems.size(), 0, "\n".join(problems))
	assert_true(BattleLayoutProbe.cards(_screen).size() >= 2 * (14 + 16 + 4) + 24, "the table really is full")
	assert_true(BattleLayoutProbe.smallest_scale(_screen, BattleBoard.Zone.FIELD) >= BattleBoard.SCALE_BF * BattleBoard.ROW_MIN_SHARE - 0.001)
	for seat: int in range(2):
		assert_true(BattleLayoutProbe.narrowest_strip(_screen, seat) >= 0.5, "seat %d: at least half of every unit shows (%.2f)" % [seat, BattleLayoutProbe.narrowest_strip(_screen, seat)])


func test_full_rows_with_the_enemy_attacking_and_turned_units() -> void:
	await _stage(BattleLayoutProbe.FULL.merged({"attack": true, "exhaust": true}))
	var problems: PackedStringArray = BattleLayoutProbe.card_problems(_screen)
	assert_eq(problems.size(), 0, "\n".join(problems))


func test_every_row_size_from_one_to_the_maximum() -> void:
	var all: PackedStringArray = []
	for count: int in range(1, 21):
		await _stage({"field": count, "infra": count, "traps": mini(count, 4), "hand": mini(count, 12), "foe_hand": mini(count, 12), "tokens": mini(count, 4), "attack": count % 2 == 0, "exhaust": count % 3 == 0})
		for problem: String in BattleLayoutProbe.card_problems(_screen):
			all.append("%d a row: %s" % [count, problem])
	assert_eq(all.size(), 0, "\n".join(all.slice(0, 12)))


func test_the_critics_nine_enemy_units_stay_left_of_the_turn_panel() -> void:
	await _stage({"field": 6, "field_foe": 9, "infra": 6, "traps": 1, "hand": 5, "foe_hand": 4})
	var panel: Rect2 = _screen.hud.turn_panel_rect()
	for entry: Dictionary in BattleLayoutProbe.cards(_screen):
		if int(entry["zone"]) == BattleBoard.Zone.FIELD:
			assert_true((entry["rect"] as Rect2).end.x <= panel.position.x, "%s ends at %.0f" % [entry["name"], (entry["rect"] as Rect2).end.x])
	assert_eq(BattleLayoutProbe.card_problems(_screen).size(), 0)
	assert_false(_screen.board.row_is_crowded(0), "six units of the player's: as before")
	assert_true(_screen.board.row_is_crowded(1))


func test_hovering_a_unit_of_a_crowded_row_lifts_it_to_full_size_inside_the_band() -> void:
	await _stage(BattleLayoutProbe.FULL)
	var row: Array[int] = _screen.board._cards_in(1, BattleBoard.Zone.FIELD)
	for uid: int in [row[0], row[6], row[row.size() - 1]]:
		var view: CardView = _screen.board.view_for(uid)
		assert_true(view.scale.x < BattleBoard.SCALE_BF - 0.01, "small at rest")
		view.mouse_entered.emit()
		_screen.board.layout(false)
		await wait_frames(2)
		assert_almost_eq(view.scale.x, BattleBoard.SCALE_BF, 0.001, "full size under the pointer")
		assert_eq(view.z_index, 90, "on top of its neighbours")
		assert_almost_eq(view.strip, 1.0, 0.001, "its stat plate back in place")
		var rect: Rect2 = BattleLayoutProbe.drawn_rect(view)
		assert_true(rect.position.x >= BattleBoard.ROW_LEFT - 0.5 and rect.end.x <= BattleBoard.FIELD_RIGHT[1] + 0.5, "still inside the band: %s" % str(rect))
		assert_eq(BattleLayoutProbe.card_problems(_screen).size(), 0, "and under nothing: " + "\n".join(BattleLayoutProbe.card_problems(_screen)))
		view.mouse_exited.emit()
		_screen.board.layout(false)
		await wait_frames(2)
		assert_true(view.scale.x < BattleBoard.SCALE_BF - 0.01, "and small again")
	# a row that is not crowded does not move on hover
	await _stage({"field": 5, "infra": 3})
	var calm: CardView = _screen.board.view_for(_screen.board._cards_in(0, BattleBoard.Zone.FIELD)[2])
	var before: Vector2 = calm.position
	calm.mouse_entered.emit()
	await wait_frames(2)
	assert_eq(calm.position, before)
	assert_almost_eq(calm.scale.x, BattleBoard.SCALE_BF, 0.001)
	calm.mouse_exited.emit()


# ---- tooltips ---------------------------------------------------------------------------------------------------------------

func test_a_tooltip_moves_to_the_other_side_instead_of_covering_the_panel_or_the_hand() -> void:
	var screen: Vector2 = Vector2(1920, 1080)
	var box: Vector2 = Vector2(346, 330)
	var panel: Rect2 = Rect2(1640, 226, 250, 406)
	var to_combat: Rect2 = Rect2(1640, 900, 250, 60)
	var hand: Rect2 = Rect2(500, 820, 1000, 260)
	var avoid: Array[Rect2] = [panel, to_combat, hand]
	# the critic's case: a unit at the right end of the enemy's row
	var anchor: Rect2 = Rect2(1340, 240, 168, 252)
	var plain: Vector2 = BattleHud.tip_position(anchor, box, screen)
	assert_true(Rect2(plain, box).intersects(panel), "the old place covered the turn panel")
	var at: Vector2 = BattleHud.tip_position_clear(anchor, box, screen, avoid)
	assert_true(at.x + box.x <= anchor.position.x, "now it stands on the card's left")
	for other: Rect2 in avoid:
		assert_false(Rect2(at, box).intersects(other))
	# a unit of the player's, low on the table: the box slides up beside the card, off the hand
	anchor = Rect2(700, 494, 168, 252)
	at = BattleHud.tip_position_clear(anchor, box, screen, avoid)
	assert_true(at.y + box.y <= hand.position.y, "above the hand")
	assert_almost_eq(at.x, anchor.end.x + BattleHud.TIP_GAP, 0.5, "still on its right")
	assert_false(Rect2(at, box).intersects(anchor))
	# nothing in the way: exactly the old place
	anchor = Rect2(700, 240, 168, 252)
	assert_eq(BattleHud.tip_position_clear(anchor, Vector2(346, 200), screen, avoid), BattleHud.tip_position(anchor, Vector2(346, 200), screen))
	# no free place at all: the old place, never off the screen
	var everywhere: Array[Rect2] = [Rect2(0, 0, 1920, 1080)]
	assert_eq(BattleHud.tip_position_clear(anchor, box, screen, everywhere), BattleHud.tip_position(anchor, box, screen))


func test_no_tooltip_on_a_full_table_covers_the_buttons_the_panel_or_the_hand() -> void:
	await _stage(BattleLayoutProbe.FULL)
	var all: PackedStringArray = []
	var checked: int = 0
	for entry: Dictionary in BattleLayoutProbe.cards(_screen):
		if int(entry["zone"]) == BattleBoard.Zone.HAND:
			continue
		var view: CardView = _screen.board.view_for(int(entry["uid"]))
		view.mouse_entered.emit()
		_screen.board.layout(false)
		await wait_frames(8 if checked == 0 else 3)  # the first box of a screen needs a few frames to find its height
		checked += 1
		for problem: String in BattleLayoutProbe.tip_problems(_screen, int(entry["uid"])):
			all.append("%s | card now %s scale %.2f" % [problem, str(BattleLayoutProbe.drawn_rect(view)), view.scale.x])
		view.mouse_exited.emit()
		_screen.board.layout(false)
		await wait_frames(1)
	assert_true(checked >= 60, "%d tooltips looked at" % checked)
	assert_eq(all.size(), 0, "\n".join(all.slice(0, 10)))


# ---- the reward screen (the critic's a1080_06) ------------------------------------------------------------------------------

func test_a_reward_card_grown_under_the_pointer_covers_no_heading_neighbour_or_line() -> void:
	var offer: RewardOffer = RewardOffer.new()
	offer.gold = 40
	offer.enemy_name = "Cave Scavenger"
	var won: BattleContext = Session.make_npc_challenge_battle("necrocrat")
	won.won = true
	won.town_npc_id = ""
	offer.cards = Session.reward_pick(won, true)
	Session.pending_reward = offer
	var rewards: RewardsScreen = (load("res://scenes/rewards.tscn") as PackedScene).instantiate() as RewardsScreen
	add_child_autofree(rewards)
	await wait_frames(20)
	var row: HBoxContainer = rewards._card_row
	assert_true(row.get_child_count() >= 2, "cards to choose from")
	var heading: Control = null
	for child: Node in rewards._column.get_children():
		if child is Label and (child as Label).text.begins_with("Choose a card"):
			heading = child as Control
	assert_not_null(heading)
	for index: int in range(row.get_child_count()):
		var holder: Control = row.get_child(index) as Control
		var rest: Rect2 = Rect2(holder.global_position, CardView.SIZE * 0.8)
		rewards._select(index)
		CardHoverZoom.zoom_in(holder)
		await get_tree().create_timer(0.4).timeout
		var grown: Rect2 = Rect2(holder.get_global_transform() * Vector2.ZERO, CardView.SIZE * 0.8 * holder.get_global_transform().get_scale())
		assert_true(grown.size.y > rest.size.y * 1.1, "card %d grows under the pointer (%.0f px tall)" % [index, grown.size.y])
		var plate: Control = OwnedCaption.plate_of(holder)
		assert_true(plate != null and plate.visible, "card %d: the owned line is up" % index)
		var taken: Array[Rect2] = [grown]
		if plate != null:
			taken.append(plate.get_global_rect())
		var where: Rect2 = rewards._where_label.get_global_rect()
		for part: Rect2 in taken:
			assert_false(part.intersects(heading.get_global_rect()), "card %d grown keeps off the heading (%s)" % [index, str(part)])
			assert_false(part.intersects(where), "card %d grown keeps off the line under the cards (%s over %s)" % [index, str(part), str(where)])
			for other: int in range(row.get_child_count()):
				if other != index:
					var neighbour: Rect2 = Rect2((row.get_child(other) as Control).global_position, CardView.SIZE * 0.8)
					assert_false(part.intersects(neighbour), "card %d grown keeps off card %d" % [index, other])
		CardHoverZoom.zoom_out(holder)
		await get_tree().create_timer(0.3).timeout
	var panel_bottom: float = 0.0
	for node: Node in rewards.find_children("*", "PanelContainer", true, false):
		panel_bottom = maxf(panel_bottom, (node as Control).get_global_rect().end.y)
	assert_true(panel_bottom <= 1080.0, "the panel still fits the screen (it ends at %.0f)" % panel_bottom)
