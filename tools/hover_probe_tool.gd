extends RefCounted
## Dec 5 (Part C): the hover-zoom probe. Opens the screens whose cards grow under the pointer, in a real window at the size it
## was started with, and moves the pointer the way a hand does: onto every card, off and back on while the card is still
## shrinking, across the whole row in a few frames, off the page in one frame, and a click on a grown card. After every move it
## looks at every card on the page:
## - a card under the pointer is grown, whole inside the window and inside the list that clips it (not cut off at an edge);
## - a card the pointer has left is exactly its own size again, at its own place and depth ("stuck" otherwise).
## Dec 6 (Part A): also every card game's results message - no card grows over it, and Leave takes the click.
## One line per screen and "problems=N" at the end. Shots of a grown edge card go to docs/overnight_shots/dec05/.
## The pointer is the game's test pointer plus real mouse-motion events pushed into the window, so the owner's own mouse is left alone.
##   bash tools/run_hover_probe.sh

const OUT: String = "res://docs/overnight_shots/dec05/"

var _tree: SceneTree
var _root: Window
var _tag: String = ""
var _problems: int = 0
var _notes: PackedStringArray = []


func run(tree: SceneTree) -> int:
	_tree = tree
	_root = tree.root
	_tag = "%dx%d" % [_root.size.x, _root.size.y]
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.pending_popups.clear()
	Session.toasts.visible = false
	InputDevice.set_kind(InputDevice.Kind.KEYBOARD)
	await _frames(30)
	await _draft_pick()
	await _draft_deck()
	await _reward_box()
	await _refuse_piles()
	await _results_panels()
	for note: String in _notes:
		print("hover_probe: %s %s" % [_tag, note])
	print("hover_probe: %s problems=%d" % [_tag, _problems])
	CardHoverZoom.Watcher.test_mouse = null
	return _problems


func _frames(count: int) -> void:
	for _frame: int in range(count):
		await _tree.process_frame


func _wait(seconds: float) -> void:
	await _tree.create_timer(seconds).timeout


## Moves the pointer to a canvas point: the test pointer (what the zoom's own checks read) and a real motion event (what makes
## the engine send mouse_entered / mouse_exited to the control under it).
func _move(to: Vector2) -> void:
	var from: Vector2 = CardHoverZoom.Watcher.test_mouse as Vector2 if CardHoverZoom.Watcher.test_mouse != null else to
	CardHoverZoom.Watcher.test_mouse = to
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = to
	event.global_position = to
	event.relative = to - from
	_root.push_input(event, true)


func _click(at: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = at
		event.global_position = at
		_root.push_input(event, true)
		await _frames(2)


## Every card under `screen` that has a hover zoom and can be seen.
func _cards(screen: Node) -> Array[Control]:
	var found: Array[Control] = []
	var open: Array[Node] = [screen]
	while not open.is_empty():
		var node: Node = open.pop_back()
		for child: Node in node.get_children():
			open.append(child)
		var control: Control = node as Control
		if control != null and CardHoverZoom.has_zoom(control) and control.is_visible_in_tree():
			found.append(control)
	found.sort_custom(func(a: Control, b: Control) -> bool:
		var first: Vector2 = a.get_global_rect().position
		var second: Vector2 = b.get_global_rect().position
		return first.y < second.y - 4.0 or (absf(first.y - second.y) <= 4.0 and first.x < second.x))
	return found


## The part of a card at rest that can be seen and pointed at.
func _seen_part(card: Control) -> Rect2:
	return CardHoverZoom.visible_area(card).intersection(card.get_global_rect())


func _problem(screen_name: String, words: String) -> void:
	_problems += 1
	print("hover_probe: %s %s PROBLEM %s" % [_tag, screen_name, words])


## Nothing but `except` may be away from its own size, place and depth.
func _sweep(screen_name: String, cards: Array[Control], rest: Dictionary, except: Control, when: String) -> int:
	var stuck: int = 0
	for card: Control in cards:
		if not is_instance_valid(card) or card == except or not rest.has(card):
			continue
		var was: Array = rest[card] as Array
		var now: Rect2 = card.get_global_rect()
		var same: bool = card.scale.is_equal_approx(was[0] as Vector2) and now.position.distance_to((was[1] as Rect2).position) < 1.0 and absf(now.size.y - (was[1] as Rect2).size.y) < 1.0 and card.z_index == int(was[2])
		if CardHoverZoom.is_away(card) or not same:
			stuck += 1
			_problem(screen_name, "%s is still enlarged %s (scale %s, %s; at rest %s)" % [card.name, when, card.scale, now, was[1]])
	return stuck


## The whole routine on one open screen. Returns [cards, grown, cut off, stuck].
func _probe(screen_name: String, screen: Node, shot_of: String = "") -> void:
	var cards: Array[Control] = _cards(screen)
	var rest: Dictionary = {}
	for card: Control in cards:
		rest[card] = [card.scale, card.get_global_rect(), card.z_index]
	var away: Vector2 = Vector2(_root.get_visible_rect().size.x * 0.5, 3.0)
	var grown: int = 0
	var cut: int = 0
	var stuck: int = 0
	var hovered: int = 0
	var shot_card: Control = null
	for card: Control in cards:
		if card.name == shot_of:
			shot_card = card
	for card: Control in cards:
		var part: Rect2 = _seen_part(card)
		if part.size.x < 12.0 or part.size.y < 12.0:
			continue  # scrolled out of its list: it cannot be pointed at
		hovered += 1
		var spot: Vector2 = part.get_center()
		_move(spot)
		await _wait(0.3)
		if CardHoverZoom.is_zoomed(card):
			grown += 1
			var rect: Rect2 = card.get_global_rect()
			var window: Rect2 = _root.get_visible_rect()
			var area: Rect2 = CardHoverZoom.visible_area(card)
			var inside: bool = window.grow(0.5).encloses(rect) or rect.size.y > window.size.y
			if area.size.x >= rect.size.x and area.size.y >= rect.size.y:
				inside = inside and area.grow(0.5).encloses(rect)
			if not inside:
				cut += 1
				_problem(screen_name, "%s is cut off when grown: %s, visible area %s" % [card.name, rect, area])
			if card == shot_card or (shot_card == null and not shot_of.is_empty() and card == cards[cards.size() - 1]):
				await _wait(0.2)
				_root.get_texture().get_image().save_jpg(OUT + "c_probe_%s_%s.jpg" % [screen_name, _tag], 0.88)
		elif CardHoverZoom.factor_for(card) > 1.01:
			_problem(screen_name, "%s did not grow under the pointer" % card.name)
		stuck += _sweep(screen_name, cards, rest, card, "while the pointer is on %s" % card.name)
		# off and back on while it shrinks, three times, then off for good
		var beside: Vector2 = Vector2(spot.x, part.position.y - 14.0) if part.position.y > 40.0 else Vector2(spot.x, part.end.y + 14.0)
		for _round: int in range(3):
			_move(beside)
			await _wait(0.05)
			_move(spot)
			await _wait(0.05)
		_move(away)
		await _wait(0.45)
		stuck += _sweep(screen_name, cards, rest, null, "after the pointer left %s" % card.name)
	# across every card in a few frames, there and back, then gone in one frame
	for pass_index: int in range(2):
		var order: Array[Control] = cards.duplicate()
		if pass_index == 1:
			order.reverse()
		for card: Control in order:
			var part: Rect2 = _seen_part(card)
			if part.size.x < 12.0 or part.size.y < 12.0:
				continue
			_move(part.get_center())
			await _frames(2)
		_move(away)
		await _wait(0.5)
		stuck += _sweep(screen_name, cards, rest, null, "after a fast sweep across the cards")
	_notes.append("%s cards=%d pointed_at=%d grew=%d cut_off=%d stuck=%d" % [screen_name, cards.size(), hovered, grown, cut, stuck])


func _draft_pick() -> void:
	Session.draft = null
	if not Session.start_draft("zone:beefcake", [int(Affinity.Type.BEEFCAKE)] as Array[int]):
		_problem("draft_pick", "the draft did not start")
		return
	var screen: OverlayScreen = DraftHubScreen.for_state("beefcake", {})
	_root.add_child(screen)
	await _frames(40)
	await _probe("draft_pick", screen, "Card2")
	# a click on a grown card: the next three cards are built under the pointer; none may be left enlarged once it moves off
	var cards: Array[Control] = _cards(screen)
	if not cards.is_empty():
		var spot: Vector2 = cards[1 % cards.size()].get_global_rect().get_center()
		_move(spot)
		await _wait(0.3)
		await _click(spot)
		await _wait(0.4)
		_move(spot + Vector2(3, 3))
		await _wait(0.3)
		_move(Vector2(_root.get_visible_rect().size.x * 0.5, 3.0))
		await _wait(0.5)
		var after: Array[Control] = _cards(screen)
		var left: int = 0
		for card: Control in after:
			if CardHoverZoom.is_away(card) or not card.scale.is_equal_approx(Vector2.ONE):
				left += 1
				_problem("draft_pick", "%s is enlarged after a click and the pointer leaving" % card.name)
		_notes.append("draft_pick click: next offer cards=%d enlarged=%d (pick %d)" % [after.size(), left, int(Session.draft.offer.get("pick", 0))])
	screen.queue_free()
	await _frames(4)


func _draft_deck() -> void:
	var guard: int = 0
	while Session.draft != null and Session.draft.phase == DraftState.PHASE_PICK and guard < 200:
		Session.draft_pick(guard % 3)
		guard += 1
	var screen: OverlayScreen = DraftHubScreen.for_state("beefcake", {})
	_root.add_child(screen)
	await _frames(40)
	var cards: Array[Control] = _cards(screen)
	# the card at the right end of the first row: the one the owner's screenshot shows cut off
	var corner: String = ""
	for index: int in range(cards.size() - 1):
		if cards[index + 1].get_global_rect().position.y > cards[index].get_global_rect().position.y + 20.0:
			corner = cards[index].name
			break
	await _probe("draft_deck", screen, corner)
	screen.queue_free()
	Session.draft = null
	await _frames(4)


func _reward_box() -> void:
	var summary: RewardSummary = RewardSummary.new()
	summary.title = "A boss"
	summary.cards = [Session.content.card("G-27")] as Array[CardData]
	summary.card_choices = [Session.content.card("B-25"), Session.content.card("B-34"), Session.content.card("C-01")] as Array[CardData]
	var popup: RewardPopup = RewardPopup.make(summary)
	_root.add_child(popup)
	await _wait(1.6)
	await _probe("reward_box", popup)
	popup.queue_free()
	await _frames(4)


func _refuse_piles() -> void:
	# the two piles where a battle puts them (beside the decks, at the right edge), each with a card on top
	var holder: Control = Control.new()
	holder.name = "Piles"
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(holder)
	var spots: Array[Vector2] = [
		BattleHud.DECK_PILE_POSITIONS[0] + Vector2(-6, -RefusePileWidget.WIDGET_SIZE.y - 2),
		BattleHud.DECK_PILE_POSITIONS[1] + Vector2(-6, DeckPile.PILE_SIZE.y - 6),
	]
	for index: int in range(2):
		var widget: RefusePileWidget = RefusePileWidget.new()
		holder.add_child(widget)
		widget.setup(index)
		widget.position = spots[index]
		var pile: Array[CardInstance] = []
		for id: String in ["B-25", "R-14"]:
			var card: CardInstance = CardInstance.new()
			card.data = Session.content.card(id)
			card.owner = index
			pile.append(card)
		widget.show_pile(pile)
	await _frames(20)
	var cards: Array[Control] = _cards(holder)
	if cards.size() != 2:
		_problem("refuse_piles", "expected the two top cards, found %d" % cards.size())
	# the owner's case: the pointer steps off the small card but is still on the picture of the grown one
	for card: Control in cards:
		var base: Rect2 = card.get_global_rect()
		_move(base.get_center())
		await _wait(0.3)
		var grew: bool = CardHoverZoom.is_zoomed(card)
		if card == cards[0]:
			_root.get_texture().get_image().save_jpg(OUT + "c_probe_refuse_pile_%s.jpg" % _tag, 0.88)
		for step: int in range(1, 9):
			_move(base.get_center() + Vector2(-float(step) * (base.size.x * 0.5 + 8.0) / 4.0, 0.0))
			await _frames(3)
		await _wait(0.5)
		if not grew:
			_problem("refuse_piles", "%s did not grow" % card.name)
		if CardHoverZoom.is_away(card) or absf(card.get_global_rect().size.y - base.size.y) > 1.0:
			_problem("refuse_piles", "the top card stays enlarged after the pointer stepped off it slowly (%s, at rest %s)" % [card.get_global_rect(), base])
	await _probe("refuse_piles", holder)
	holder.queue_free()
	await _frames(4)


# ---- Dec 6 (Part A): results messages --------------------------------------------------------------------------------------------

const OUT_DEC06: String = "res://docs/overnight_shots/dec06/"


## A drawn pointer for a shot (the test pointer is not a real cursor, so a shot would not show where it is).
func _draw_pointer(at: Vector2) -> Node:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 120
	var arrow: Polygon2D = Polygon2D.new()
	arrow.polygon = PackedVector2Array([Vector2(0, 0), Vector2(0, 30), Vector2(8, 23), Vector2(14, 36), Vector2(19, 34), Vector2(13, 21), Vector2(23, 21)])
	arrow.color = Color.WHITE
	arrow.position = at
	var edge: Line2D = Line2D.new()
	edge.points = arrow.polygon
	edge.closed = true
	edge.width = 2.0
	edge.default_color = Color.BLACK
	arrow.add_child(edge)
	layer.add_child(arrow)
	_root.add_child(layer)
	return layer


## The owner's Reps case and every other card game: with the results up and the pointer on a card of the table, no card grows,
## the engine's own picking finds "Leave" under a pointer on Leave, and a real click on it closes the game.
func _results_panels() -> void:
	var games: Array = [["reps", RepsCardScreen, "beefcake"], ["order", OrderCardScreen, "gourmand"], ["sort", SortCardScreen, "refusemancer"], ["file", FileCardScreen, "necrocrat"], ["quiz", CardQuizScreen, "beefcake"]]
	for entry: Array in games:
		var what: String = "results_%s" % str(entry[0])
		Session.zone_run = ZoneRun.enter(str(entry[2]), Session.profile, Session.deck)
		var screen: CardGameScreen = (entry[1] as GDScript).new() as CardGameScreen
		screen.zone_id = str(entry[2])
		screen.seed_value = 41
		screen.animate = false
		_root.add_child(screen)
		await _frames(20)
		screen.hide_how()
		await _frames(6)
		var table: Array[Control] = _cards(screen)
		var grew_in_play: bool = false
		var spot: Vector2 = Vector2.ZERO
		if not table.is_empty():
			spot = _seen_part(table[0]).get_center()
			_move(spot)
			await _wait(0.35)
			grew_in_play = CardHoverZoom.is_zoomed(table[0])
		# the pointer stays where it is while the game ends
		if screen is RepsCardScreen:
			await (screen as RepsCardScreen).autoplay(8)
		else:
			screen.finish(true, 2, "Done!", "The pointer is still on a card of the table.")
		await _frames(6)
		var panel: Control = screen.result_panel()
		if panel == null:
			_problem(what, "no results panel")
			screen.queue_free()
			await _frames(4)
			continue
		var grown: int = 0
		var cards: Array[Control] = _cards(screen)
		if spot != Vector2.ZERO:
			_move(spot + Vector2(2, 2))
			await _wait(0.35)
		for card: Control in cards:
			if CardHoverZoom.is_away(card):
				grown += 1
				_problem(what, "%s is enlarged over the results with the pointer resting on it" % card.name)
		if str(entry[0]) == "reps":
			var pointer: Node = _draw_pointer(spot)
			await _frames(3)
			_root.get_texture().get_image().save_jpg(OUT_DEC06 + "a_reps_results_pointer_on_card_%s.jpg" % _tag, 0.9)
			pointer.queue_free()
		for card: Control in cards:
			var part: Rect2 = _seen_part(card)
			if part.size.x < 12.0 or part.size.y < 12.0:
				continue
			_move(part.get_center())
			await _wait(0.3)
			if CardHoverZoom.is_away(card):
				grown += 1
				_problem(what, "%s grew under the results" % card.name)
		var leave: Button = panel.find_child("LeaveButton", true, false) as Button
		var at: Vector2 = leave.get_global_rect().get_center()
		_move(at)
		await _frames(4)
		var under: Control = _root.gui_get_hovered_control()
		if under != leave:
			_problem(what, "the pointer on Leave is on %s instead" % (str(under.get_path()) if under != null else "nothing"))
		var closed: Array[bool] = [false]
		screen.closed.connect(func() -> void: closed[0] = true)
		await _click(at)
		await _frames(6)
		if not closed[0] and is_instance_valid(screen) and not screen.is_queued_for_deletion():
			_problem(what, "a click on Leave did not close the game")
		_notes.append("%s cards=%d grew_in_play=%s enlarged_over_results=%d leave_clicked=%s" % [what, cards.size(), grew_in_play, grown, closed[0] or not is_instance_valid(screen)])
		if is_instance_valid(screen):
			screen.queue_free()
		Session.zone_run = null
		await _frames(4)
	# the matching game: its result and buttons are part of the table
	var match_screen: CardMatchScreen = CardMatchScreen.new()
	_root.add_child(match_screen)
	await _frames(20)
	for index: int in range(match_screen.game.slot_count()):
		match_screen.game.matched[index] = true
	match_screen._refresh()
	await _frames(6)
	var turned: Array[Control] = _cards(match_screen)
	if turned.is_empty():
		_problem("results_match", "no turned cards")
	else:
		_move(_seen_part(turned[turned.size() - 1]).get_center())
		await _wait(0.35)
		var grew: bool = CardHoverZoom.is_zoomed(turned[turned.size() - 1])
		match_screen._finish()
		await _frames(6)
		var enlarged: int = 0
		for card: Control in _cards(match_screen):
			_move(_seen_part(card).get_center())
			await _wait(0.2)
			if CardHoverZoom.is_away(card):
				enlarged += 1
		if enlarged > 0:
			_problem("results_match", "%d turned cards grow over the result's buttons" % enlarged)
		_root.get_texture().get_image().save_jpg(OUT_DEC06 + "a_match_result_pointer_on_card_%s.jpg" % _tag, 0.9)
		_notes.append("results_match cards=%d grew_in_play=%s enlarged_over_result=%d" % [turned.size(), grew, enlarged])
	match_screen.queue_free()
	await _frames(4)
