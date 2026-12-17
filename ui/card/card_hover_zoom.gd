class_name CardHoverZoom
extends RefCounted
## Nov 18 day (Part 3): a card shown small (a pack's summary row, a reward pick) grows smoothly to about the size of the battle's hover
## preview (`TARGET_HEIGHT` canvas px tall, the preview card is 300 x 450) while the mouse is on it or the controller's focus is on it, stays
## inside the screen, and shrinks back when the mouse or focus leaves. Works from the card's on-screen size, so it holds at any resolution,
## text size and UI scale. Under Reduce motion it snaps instead of tweening.
##
## `target` is the Control that grows (a holder or the card itself); `source` is the Control whose mouse / focus signals drive it (defaults
## to `target`); `enabled` (optional) is asked before each zoom - false while the screen is still animating the card.
##
## Dec 5 (Part C): cards stayed enlarged after the pointer had left (the draft's picks, the refuse pile in a battle). The cause was
## here, so every screen had it: a card remembered "the size I go back to" from whatever size it had at the moment it began to
## grow. A pointer that came back while the card was still shrinking (0.14 s) caught it half grown, and that became the size it
## rested at from then on; the refuse pile's watcher did this by itself whenever the pointer stepped off the small card but was
## still on the picture of the grown one. Now:
## - the resting state (`zoom_rest`) is kept until the card is really back, and a new zoom during the shrink starts from it;
## - one card is grown at a time (`active`): a second one growing sends the first back;
## - a grown card checks every frame that it still has a reason to be grown (`Guard`): the pointer is on it or the focus is on it.
##   So a lost exit signal (the card moved under a still pointer, the pointer left in one frame, the mouse left the window, a
##   click left the focus behind) cannot leave it enlarged;
## - a hidden or removed card is put back at once;
## - a grown card stays inside the list that clips it (`visible_area`), not just inside the screen.
##
## Dec 6 (Part A): a card grew on top of the message that had opened over it (the Reps game's results: the pointer was still on
## the card of the last rep, the grown card hid "Leave"). A grown card is drawn above everything on its screen, so it has to ask
## first: no card grows while a message, pop-up or overlay is open over it (`UiCover`), and a card that is grown when one opens
## goes back at once, with no tween. Both kinds of zoom (the signals and the watcher) and the focus on a controller obey it.

const TARGET_HEIGHT: float = 450.0
const MAX_FACTOR: float = 2.4
const MARGIN: float = 10.0
const DURATION: float = 0.14
const ZOOM_Z: int = 120
## What keeps a card grown.
const HELD_MOUSE: int = 1
const HELD_FOCUS: int = 2
## How far the pointer must move before a card grown by the focus alone gives way to the mouse (a resting hand jitters).
const POINTER_MOVE: float = 6.0

## The one card that is grown now (by signals or by a watcher), or null.
static var active: Control = null


static func attach(target: Control, source: Control = null, enabled: Callable = Callable()) -> void:
	if target == null or target.has_meta(&"hover_zoom"):
		return
	var driver: Control = source if source != null else target
	target.set_meta(&"hover_zoom", true)
	target.set_meta(&"zoom_driver", driver)
	driver.mouse_entered.connect(func() -> void: zoom_in(target, enabled, HELD_MOUSE))
	driver.mouse_exited.connect(func() -> void: zoom_out(target))
	driver.focus_entered.connect(func() -> void: zoom_in(target, enabled, HELD_FOCUS))
	driver.focus_exited.connect(func() -> void: zoom_out(target))


## True while `target` is grown.
static func is_zoomed(target: Control) -> bool:
	return target != null and target.has_meta(&"zoom_on")


## True while `target` is grown or still on its way back to its own size.
static func is_away(target: Control) -> bool:
	return target != null and target.has_meta(&"zoom_rest")


## How much `target` grows from its on-screen height at rest (1.0 = already big enough).
static func factor_for(target: Control) -> float:
	var height: float = target.get_global_rect().size.y
	if is_away(target) and absf(target.scale.y) > 0.0001:
		height *= (_rest(target)["scale"] as Vector2).y / target.scale.y
	if height <= 1.0:
		return 1.0
	# Fable big pass Nov 23: a screen that shows its cards large already (the draft pick) asks for a bigger zoom (`set_height`)
	return clampf(float(target.get_meta(&"zoom_height", TARGET_HEIGHT)) / height, 1.0, MAX_FACTOR)


## The on-screen height (canvas px) `target` grows to instead of `TARGET_HEIGHT`.
static func set_height(target: Control, height: float) -> void:
	if target != null:
		target.set_meta(&"zoom_height", height)


static func _rest(target: Control) -> Dictionary:
	return target.get_meta(&"zoom_rest") as Dictionary


static func zoom_in(target: Control, enabled: Callable = Callable(), held: int = HELD_MOUSE) -> void:
	if target == null or not is_instance_valid(target) or not target.is_inside_tree() or is_zoomed(target):
		return
	if enabled.is_valid() and not bool(enabled.call()):
		return
	if UiCover.is_covered(target):
		return  # Dec 6: something is open on top of it
	var factor: float = factor_for(target)
	if factor <= 1.01:
		return
	# Where the card goes back to. While it is still shrinking from an earlier zoom that is where the shrink is heading, never
	# the size it happens to have right now.
	var returning: bool = is_away(target)
	var in_container: bool = target.get_parent() is Container
	var rest: Dictionary = _rest(target) if returning else {"scale": target.scale, "position": target.position, "z": target.z_index, "container": in_container}
	var base_scale: Vector2 = rest["scale"] as Vector2
	var new_scale: Vector2 = base_scale * factor
	var new_position: Vector2 = Vector2.INF  # Vector2.INF: a container owns the position; only the scale changes
	if in_container:
		# In a container the position belongs to the container (a hover can re-lay the row out mid-tween): grow about a pivot instead,
		# picked so the grown card keeps inside the visible area. At scale 1 the pivot moves nothing, so it can stay set after the zoom.
		# (not while it is still shrinking from the last zoom: the pivot of that zoom stands, a new one would make the picture jump)
		if base_scale.is_equal_approx(Vector2.ONE) and not (returning and not target.scale.is_equal_approx(Vector2.ONE)):
			var middle: Vector2 = target.size * 0.5
			var centred: Vector2 = target.position + middle - middle * new_scale
			var shift: Vector2 = _keep_on_screen_at(target, centred, new_scale)
			# Fable Nov 24: a card that is itself on the screen never needs to move further than it grows on one side. A larger
			# shift means the screen was still sliding in or not laid out yet when the pointer met the card (the pick of three
			# after a Halls fight threw its first card 2,000 px off the page that way, and the card stayed grown while the
			# pointer was really on its neighbour): no zoom then. The next move of the mouse grows the card it is really on.
			# Dec 5: a card partly cut off by its list (half scrolled out) may move by the part that is cut off as well.
			var most: Vector2 = target.size * (new_scale - Vector2.ONE) * 0.5 + Vector2(MARGIN, MARGIN) + _hidden_part(target)
			if absf(shift.x) > most.x or absf(shift.y) > most.y:
				return
			target.pivot_offset = middle + Vector2(shift.x / (1.0 - new_scale.x), shift.y / (1.0 - new_scale.y))
	else:
		# Keep the card's centre, then nudge it back inside the visible area.
		var rest_position: Vector2 = rest["position"] as Vector2
		var centre: Vector2 = _visual_centre(target, rest_position, base_scale)
		new_position = centre - target.pivot_offset - (target.size * 0.5 - target.pivot_offset) * new_scale
		new_position += _keep_on_screen(target, new_position, new_scale)
	if active != null and active != target and is_instance_valid(active):
		zoom_out(active)
	active = target
	target.set_meta(&"zoom_rest", rest)
	target.set_meta(&"zoom_on", true)
	target.z_index = ZOOM_Z
	Guard.hold(target, held)
	_tween(target, new_scale, new_position, false)
	OwnedCaption.show_for(target)  # Dec 17 (Part D): "You own 1/3" under an enlarged prize card


static func zoom_out(target: Control) -> void:
	if target == null or not is_instance_valid(target) or not is_zoomed(target):
		return
	target.remove_meta(&"zoom_on")
	OwnedCaption.hide_for(target)
	if active == target:
		active = null
	var rest: Dictionary = _rest(target)
	# on its way back it still lies over its neighbours, but under the card that grows next
	target.z_index = ZOOM_Z - 1
	_tween(target, rest["scale"] as Vector2, Vector2.INF if bool(rest["container"]) else rest["position"] as Vector2, true)


## Puts `target` back at its own size at once, with no tween (it was hidden or is leaving the page).
static func snap_out(target: Control) -> void:
	if target == null or not is_instance_valid(target) or not is_away(target):
		return
	target.remove_meta(&"zoom_on")
	OwnedCaption.hide_for(target)
	if active == target:
		active = null
	_kill_tween(target)
	_settle(target)


## The end of the way back: exactly the resting state, and nothing of the zoom left on the card.
static func _settle(target: Control) -> void:
	if target == null or not is_instance_valid(target) or is_zoomed(target) or not is_away(target):
		return
	var rest: Dictionary = _rest(target)
	target.scale = rest["scale"] as Vector2
	if not bool(rest["container"]):
		target.position = rest["position"] as Vector2
	target.z_index = int(rest["z"])
	target.remove_meta(&"zoom_rest")


## The centre of `target` in its parent's coordinates for a position and scale (no rotation).
static func _visual_centre(target: Control, position: Vector2, scale: Vector2) -> Vector2:
	return position + target.pivot_offset + (target.size * 0.5 - target.pivot_offset) * scale


## The shift (parent coordinates) that keeps the grown rect inside the visible area with a small margin.
static func _keep_on_screen(target: Control, position: Vector2, scale: Vector2) -> Vector2:
	return _keep_on_screen_at(target, position + target.pivot_offset - target.pivot_offset * scale, scale)


## The part of the canvas `target` can be seen in: the screen, cut down by every list or panel above it that clips its contents
## (Dec 5: a card at the edge of the draft deck's list grew past the list's edge and was cut off there).
static func visible_area(target: Control) -> Rect2:
	var area: Rect2 = target.get_viewport_rect()
	var parent: Node = target.get_parent()
	while parent != null:
		var control: Control = parent as Control
		if control != null and control.clip_contents:
			area = area.intersection(control.get_global_rect())
		parent = parent.get_parent()
	return area


## How far the card at rest reaches outside the visible area on each axis (a row half scrolled out of its list).
static func _hidden_part(target: Control) -> Vector2:
	var area: Rect2 = visible_area(target)
	var rect: Rect2 = target.get_global_rect()
	if not area.intersects(rect):
		return Vector2.ZERO  # not on the page at all: the Nov 24 rule decides
	var out_x: float = maxf(maxf(area.position.x - rect.position.x, rect.end.x - area.end.x), 0.0)
	var out_y: float = maxf(maxf(area.position.y - rect.position.y, rect.end.y - area.end.y), 0.0)
	var parent: CanvasItem = target.get_parent() as CanvasItem
	var parent_scale: Vector2 = parent.get_global_transform().get_scale() if parent != null else Vector2.ONE
	return Vector2(out_x / maxf(parent_scale.x, 0.001), out_y / maxf(parent_scale.y, 0.001))


## The same for a grown rect whose top-left corner (parent coordinates) is `top_left`.
static func _keep_on_screen_at(target: Control, top_left: Vector2, scale: Vector2) -> Vector2:
	var parent: CanvasItem = target.get_parent() as CanvasItem
	var to_canvas: Transform2D = parent.get_global_transform() if parent != null else Transform2D.IDENTITY
	var rect: Rect2 = Rect2(to_canvas * top_left, (to_canvas.basis_xform(target.size * scale)))
	var screen: Rect2 = target.get_viewport_rect().grow(-MARGIN)
	var area: Rect2 = visible_area(target)
	# the list's own edge needs no margin; on an axis where the list is too small for the grown card it does not hold it (the screen does)
	if area.size.x >= rect.size.x:
		var left: float = maxf(screen.position.x, area.position.x)
		screen = Rect2(left, screen.position.y, minf(screen.end.x, area.end.x) - left, screen.size.y)
	if area.size.y >= rect.size.y:
		var top: float = maxf(screen.position.y, area.position.y)
		screen = Rect2(screen.position.x, top, screen.size.x, minf(screen.end.y, area.end.y) - top)
	var shift: Vector2 = Vector2.ZERO
	if rect.size.x <= screen.size.x:
		if rect.position.x < screen.position.x:
			shift.x = screen.position.x - rect.position.x
		elif rect.end.x > screen.end.x:
			shift.x = screen.end.x - rect.end.x
	if rect.size.y <= screen.size.y:
		if rect.position.y < screen.position.y:
			shift.y = screen.position.y - rect.position.y
		elif rect.end.y > screen.end.y:
			shift.y = screen.end.y - rect.end.y
	var parent_scale: Vector2 = to_canvas.get_scale()
	return Vector2(shift.x / maxf(parent_scale.x, 0.001), shift.y / maxf(parent_scale.y, 0.001))


static func _kill_tween(target: Control) -> void:
	var previous: Variant = target.get_meta(&"zoom_tween") if target.has_meta(&"zoom_tween") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	if target.has_meta(&"zoom_tween"):
		target.remove_meta(&"zoom_tween")


static func _tween(target: Control, scale: Vector2, position: Vector2, back: bool) -> void:
	_kill_tween(target)
	var move: bool = position != Vector2.INF  # Vector2.INF: a container owns the position; only the scale changes
	if Settings.reduce_motion or not target.is_visible_in_tree():
		target.scale = scale
		if move:
			target.position = position
		if back:
			_settle(target)
		return
	var tween: Tween = target.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(target, "scale", scale, DURATION)
	if move:
		tween.tween_property(target, "position", position, DURATION)
	if back:
		tween.finished.connect(func() -> void: _settle(target))
	target.set_meta(&"zoom_tween", tween)


## True when the canvas point `at` is on `control` as it is drawn now (grown, moved or turned).
static func covers(control: Control, at: Vector2) -> bool:
	return Rect2(Vector2.ZERO, control.size).has_point(control.get_global_transform().affine_inverse() * at)


## The pointer on the canvas: the tests' point when one is set, else the real mouse.
static func pointer(from: Control) -> Vector2:
	return Watcher.test_mouse as Vector2 if Watcher.test_mouse != null else from.get_global_mouse_position()


## Fable Nov 21 (Part 5.6): the same zoom for a card that IGNORES the mouse (a static card inside a button, a reward box or a minigame,
## where clicks must reach whatever it sits on). A small watcher under the card looks at the pointer each frame: over the card's own
## rect (its size before it grew) the card grows; on the controller it grows while the focus is on the card or on the button that holds
## it. One card at a time; nothing while the left mouse button is held (a drag) or while another screen lies on top.
static func watch(target: Control, enabled: Callable = Callable()) -> void:
	if target == null or target.has_meta(&"hover_zoom"):
		return
	target.set_meta(&"hover_zoom", true)
	var watcher: Watcher = Watcher.new()
	watcher.name = "HoverZoomWatcher"
	watcher.target = target
	watcher.enabled = enabled
	target.add_child(watcher)


## True when `target` has either kind of hover zoom.
static func has_zoom(target: Control) -> bool:
	return target != null and target.has_meta(&"hover_zoom")


## Dec 5: the grown card's own check, each frame while it is grown, that it still has a reason to be: the pointer is on it (a
## card grown by the mouse), or the focus is on it (a card grown by the focus; off the controller only until the mouse is moved
## somewhere else). It does not replace the exit signals; it catches the ones that never come.
class Guard:
	extends Node

	var target: Control
	var held: int = CardHoverZoom.HELD_MOUSE
	var _seen_inside: bool = false
	var _pointer_at_start: Vector2 = Vector2.ZERO

	static func hold(card: Control, held_by: int) -> void:
		var guard: Guard = card.get_node_or_null(^"HoverZoomGuard") as Guard
		if guard == null:
			guard = Guard.new()
			guard.name = "HoverZoomGuard"
			guard.target = card
			card.add_child(guard, false, Node.INTERNAL_MODE_BACK)
		guard.held = held_by
		guard._seen_inside = false
		guard._pointer_at_start = CardHoverZoom.pointer(card)
		guard.set_process(true)

	func _driver() -> Control:
		var driver: Variant = target.get_meta(&"zoom_driver", null)
		return driver as Control if driver != null and is_instance_valid(driver) else target

	func _process(_delta: float) -> void:
		if target == null or not is_instance_valid(target):
			return
		if CardHoverZoom.is_zoomed(target):
			OwnedCaption.place(target)  # Dec 17 (Part D): the owned line follows the card as it grows
		if not CardHoverZoom.is_zoomed(target):
			if not CardHoverZoom.is_away(target):
				set_process(false)
			elif not target.is_visible_in_tree() or UiCover.is_covered(target):
				CardHoverZoom.snap_out(target)  # Dec 6: on its way back under a message that opened: there at once
			return
		if not target.is_visible_in_tree() or UiCover.is_covered(target):
			CardHoverZoom.snap_out(target)  # Dec 6: also when a message has opened over it
			return
		if target.has_node(^"HoverZoomWatcher"):
			return  # a watched card: its watcher decides
		var driver: Control = _driver()
		var at: Vector2 = CardHoverZoom.pointer(target)
		var inside: bool = CardHoverZoom.covers(target, at) or CardHoverZoom.covers(driver, at)
		if InputDevice.using_pad() and CardHoverZoom.Watcher.test_mouse == null:
			return  # the controller: PadFocus moves the hover with the focus and sends both signals
		if InputDevice.using_pad():
			if held == CardHoverZoom.HELD_FOCUS and not driver.has_focus():
				CardHoverZoom.zoom_out(target)
			return
		if held == CardHoverZoom.HELD_FOCUS:
			if inside:
				held = CardHoverZoom.HELD_MOUSE  # the pointer came to it: the mouse holds it from here
				_seen_inside = true
			elif not driver.has_focus() or at.distance_to(_pointer_at_start) >= CardHoverZoom.POINTER_MOVE:
				CardHoverZoom.zoom_out(target)
			return
		if inside:
			_seen_inside = true
		elif _seen_inside or at.distance_to(_pointer_at_start) >= CardHoverZoom.POINTER_MOVE:
			CardHoverZoom.zoom_out(target)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_WM_MOUSE_EXIT:
			if target != null and is_instance_valid(target) and not InputDevice.using_pad() and not target.has_node(^"HoverZoomWatcher"):
				CardHoverZoom.zoom_out(target)
		elif what == NOTIFICATION_EXIT_TREE:
			if target != null and is_instance_valid(target):
				CardHoverZoom.snap_out(target)


class Watcher:
	extends Node
	## The card that is grown by a watcher now (one at a time).
	static var active: Control = null
	## Tests: a canvas point used instead of the mouse (null = the real pointer).
	static var test_mouse: Variant = null
	## Dec 5: false while the mouse is outside the game's window (the last place it was seen may still be on a card).
	static var mouse_in_window: bool = true

	var target: Control
	var enabled: Callable
	var _base: Rect2

	func _process(_delta: float) -> void:
		if target == null or not is_instance_valid(target) or not target.is_visible_in_tree():
			_leave()
			return
		var zoomed: bool = CardHoverZoom.is_zoomed(target)
		# Dec 5: the card's own place is read only while it is really at rest. Read while it was still shrinking, the place was the
		# size of the half-grown card, the pointer beside the card was "on" it, and the card grew again from that size and stayed there.
		if not CardHoverZoom.is_away(target):
			_base = target.get_global_rect()
		var want: bool = false
		if InputDevice.using_pad() and test_mouse == null:
			var focus: Control = target.get_viewport().gui_get_focus_owner()
			want = focus != null and (focus == target or (focus is BaseButton and focus.is_ancestor_of(target)))
		else:
			var at: Vector2 = test_mouse as Vector2 if test_mouse != null else target.get_global_mouse_position()
			want = mouse_in_window and _base.has_point(at) and (test_mouse != null or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
		if want:
			var top: Control = PadFocus.top_root(get_tree())
			if top != null and top != target and not top.is_ancestor_of(target):
				want = false
			elif UiCover.is_covered(target):
				want = false  # Dec 6: a message or pop-up is open over the card
				if active == target:
					active = null
				CardHoverZoom.snap_out(target)  # at once: a shrinking card would still lie over the message for a moment
		if want and (active == null or active == target or not is_instance_valid(active) or not CardHoverZoom.is_zoomed(active)):
			active = target
			CardHoverZoom.zoom_in(target, enabled)
		elif not want:
			_leave()
		elif zoomed and active != target:
			_leave()

	func _leave() -> void:
		if active == target:
			active = null
		if target != null and is_instance_valid(target) and CardHoverZoom.is_zoomed(target):
			CardHoverZoom.zoom_out(target)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_WM_MOUSE_EXIT:
			mouse_in_window = false
		elif what == NOTIFICATION_WM_MOUSE_ENTER:
			mouse_in_window = true

	func _exit_tree() -> void:
		if active == target:
			active = null
		if target != null and is_instance_valid(target):
			CardHoverZoom.snap_out(target)
