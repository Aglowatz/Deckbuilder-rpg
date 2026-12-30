class_name TipPanel
extends PanelContainer
## A short "first visit" hint that shows once per screen (remembered in the save flags).


## Shows the tip under `parent` unless `flag` was already set. Returns the panel or null.
## Dec 30 (Part A): `target` is the thing the tip explains (a Control, or a Callable that returns its rectangle in screen units):
## the tip then sits next to it with an arrow, never on it nor on anything in `protect` (Controls or Callables), and moves when
## they move (`TipPlacer`). `position` is its preferred spot, used while it is free. `width` is the tip's width.
static func show_once(parent: Control, flag: StringName, title: String, text: String, position: Vector2 = Vector2(560, 880), target: Variant = null, protect: Array = [], width: float = 800.0) -> TipPanel:
	if Session.flag(flag) or not Settings.tutorial_tips:  # Fresh eyes round 2 (Oct 31): Settings > Text > "Tutorial tips" turns them all off (unseen ones stay unseen)
		return null
	# Daytime Oct 19: a screen the UiArtWarmup builds unseen must not use up its one-time tip.
	var node: Node = parent
	while node != null:
		if node is OverlayScreen and (node as OverlayScreen).warming:
			return null
		node = node.get_parent()
	Session.set_flag(flag)
	var tip: TipPanel = TipPanel.new()
	tip.position = position
	tip._width = width
	tip._target = target
	tip._protect = protect
	tip.custom_minimum_size = Vector2(width, 0)
	tip.z_index = 180
	parent.add_child(tip)
	var column: VBoxContainer = UIKit.vbox(6)
	column.name = "Full"
	tip.add_child(column)
	tip._title = title
	var header: HBoxContainer = UIKit.hbox(10)
	header.add_child(UIKit.label("Tip: " + title, &"HeadingLabel", 26))
	header.add_child(UIKit.filler())
	var close: FancyButton = FancyButton.make("Got it", &"PrimaryButton", Vector2(120, 42))
	close.add_theme_font_size_override("font_size", 20)
	close.pressed.connect(tip.dismiss)
	header.add_child(close)
	column.add_child(header)
	var body: RichTextLabel = UIKit.rich(text, 22)
	body.custom_minimum_size = Vector2(width - 40.0, 0)
	column.add_child(body)
	tip._home = position
	tip._build_arrow()
	# Dec 30 (Part A): a tip with a target opens next to it at once (the middle of the screen is where the thing it explains is).
	if Settings.tips_centre_first and target == null:
		tip._begin_centre()  # Dec 8 (Part C2): in the centre first, then down to its usual spot
	if tip._phase != Phase.WAITING:
		UIKit.pop_in(tip)
		Audio.sfx(&"ui_open", -8.0)
	tip._keep_on_screen.call_deferred()
	# Import Nov 8 (C1b F11): the body's height is only known a frame or two later - the box re-fits whenever it grows, so its last line
	# never spills below the frame or off the screen.
	tip.resized.connect(tip._keep_on_screen)
	return tip


## UI + economy fixes Oct 22: the tips are placed for a 1920x1080 screen; on a smaller one (a big UI scale) they are moved back inside it.
func _keep_on_screen() -> void:
	var parent_control: Control = get_parent() as Control
	if parent_control == null or parent_control.size.x < 100.0:
		return
	if _phase == Phase.CENTRE or _phase == Phase.WAITING:
		_place_centre()
		return
	if _phase == Phase.MOVING:
		return  # the glide ends on the usual spot (`_arrive`)
	if has_target() and not is_collapsed():
		_place_by_target()
		return
	position = _fitted(position)


## `at` moved back inside the parent (12 px from every edge).
func _fitted(at: Vector2) -> Vector2:
	var parent_control: Control = get_parent() as Control
	if parent_control == null or parent_control.size.x < 100.0:
		return at
	var room: Vector2 = parent_control.size
	return Vector2(clampf(at.x, 12.0, maxf(12.0, room.x - size.x - 12.0)), clampf(at.y, 12.0, maxf(12.0, room.y - size.y - 12.0)))


# ---- Dec 8 (Part C2): centre first ------------------------------------------------------------------------------------------------
## A tip appears in the centre of the screen, a little larger, for CENTRE_SECONDS or until the player clicks, presses a key or moves the
## stick; then it glides down to its usual spot (GLIDE_SECONDS, eased), where it stays. It is clickable the whole time ("Got it", E).
## Never in the centre over a battle or a conversation: the tip waits unseen (WAITING) until they are over, then shows in the centre.
## Settings > Text > "Show a new tip in the centre of the screen first" turns it off (the tip then appears at its usual spot at once).
enum Phase { HOME, WAITING, CENTRE, MOVING }

const CENTRE_SECONDS: float = 2.6
const GLIDE_SECONDS: float = 0.55
const CENTRE_SCALE: float = 1.18

var _phase: Phase = Phase.HOME
var _home: Vector2 = Vector2.ZERO
var _centre_age: float = 0.0
var _glide: Tween = null
## Tests: a fixed answer instead of the scene's (`busy_now`).
static var busy_override: Callable = Callable()


func phase() -> Phase:
	return _phase


func home() -> Vector2:
	if has_target():
		var parent_item: CanvasItem = get_parent() as CanvasItem
		var spot: Vector2 = _solve_target()
		return parent_item.get_global_transform().affine_inverse() * spot if parent_item != null else spot
	return _fitted(_home)


# ---- Dec 30 (Part A): next to its target, with an arrow, never on it ---------------------------------------------------------------
var _width: float = 800.0
var _target: Variant = null
var _protect: Array = []
var _arrow: TipArrow = null
var _placed_scale: float = 1.0
var _solved_age: float = -1.0
const RESOLVE_GAP: float = 0.25
var placement_mode: String = ""


## A Callable for `target` / `protect`: the part of `control` that shows (cut by the scroll areas it sits in).
static func visible_part(thing: Variant) -> Callable:
	return func() -> Rect2:
		if not (thing is Control) or not is_instance_valid(thing) or not (thing as Control).is_visible_in_tree():
			return Rect2()
		var control: Control = thing as Control
		var rect: Rect2 = control.get_global_rect()
		var node: Node = control.get_parent()
		while node != null:
			if node is ScrollContainer:
				rect = rect.intersection((node as ScrollContainer).get_global_rect())
			node = node.get_parent()
		return rect


## A Callable for `target`: the wares of a shop screen, which is its first scroll area that shows.
static func wares_of(screen: Control) -> Callable:
	return func() -> Rect2:
		if screen == null or not is_instance_valid(screen):
			return Rect2()
		for node: Node in screen.find_children("*", "ScrollContainer", true, false):
			var scroll: ScrollContainer = node as ScrollContainer
			if scroll.is_visible_in_tree() and scroll.size.x > 200.0 and scroll.size.y > 200.0:
				return scroll.get_global_rect()
		return Rect2()


func has_target() -> bool:
	return target_rect().has_area()


static func _rect_of(thing: Variant) -> Rect2:
	if thing is Callable:
		return (thing as Callable).call() as Rect2 if (thing as Callable).is_valid() else Rect2()
	if thing is Control and is_instance_valid(thing) and (thing as Control).is_visible_in_tree():
		return (thing as Control).get_global_rect()
	if thing is Rect2:
		return thing as Rect2
	return Rect2()


## The target's rectangle in screen units (empty: the tip has no target, or it is gone).
func target_rect() -> Rect2:
	return _rect_of(_target).intersection(_screen())


## What the tip may not cover besides its target.
func protected_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for thing: Variant in _protect:
		var rect: Rect2 = _rect_of(thing).intersection(_screen())
		if rect.has_area():
			rects.append(rect)
	return rects


func _screen() -> Rect2:
	return get_viewport_rect() if is_inside_tree() else Rect2(0, 0, 1920, 1080)


## Where the parent's own (0, 0) is on screen, and how much the parent is enlarged (a shop's painted sheet is drawn a little
## larger than life, and the tip with it).
func _parent_origin() -> Vector2:
	var parent_item: CanvasItem = get_parent() as CanvasItem
	return parent_item.get_global_transform().origin if parent_item != null else Vector2.ZERO


func _parent_scale() -> Vector2:
	var parent_item: CanvasItem = get_parent() as CanvasItem
	return parent_item.get_global_transform().get_scale() if parent_item != null else Vector2.ONE


## The tip's rectangle on screen as drawn (its own scale and its parent's counted).
func screen_rect() -> Rect2:
	return Rect2(global_position, size * scale * _parent_scale())


## Where the tip belongs, in screen units: its preferred spot while that is free, else the placer's answer.
func _solve_target() -> Vector2:
	var target: Rect2 = target_rect()
	var hard: Array[Rect2] = protected_rects()
	var blockers: Array[Rect2] = hard.duplicate()
	blockers.append(target)
	var inside: Rect2 = _screen().grow(-12.0)
	var drawn: Vector2 = size * _parent_scale()
	var preferred: Vector2 = _home * _parent_scale() + _parent_origin()
	preferred = Vector2(clampf(preferred.x, inside.position.x, maxf(inside.position.x, inside.end.x - drawn.x)), clampf(preferred.y, inside.position.y, maxf(inside.position.y, inside.end.y - drawn.y)))
	# Its own spot, or the same spot pushed against the bottom or the top edge of the screen (a few pixels are often all it needs).
	for spot: Vector2 in [preferred, Vector2(preferred.x, inside.end.y - drawn.y), Vector2(preferred.x, inside.position.y)]:
		if TipPlacer.is_clear(Rect2(spot, drawn), blockers, inside):
			_placed_scale = 1.0
			placement_mode = TipPlacer.MODE_SIDE
			return spot
	var answer: Dictionary = TipPlacer.place(target, drawn, hard, [] as Array[Rect2], _screen())
	_placed_scale = float(answer["scale"])
	placement_mode = str(answer["mode"])
	return answer["position"] as Vector2


func _place_by_target() -> void:
	var blockers: Array[Rect2] = protected_rects()
	blockers.append(target_rect())
	# Looked at again a few times a second (its own height is only known a frame or two after it opens), and at once when
	# something moved under it.
	var covered: bool = not TipPlacer.is_clear(screen_rect(), blockers, _screen().grow(-12.0))
	if covered or placement_mode.is_empty() or _age - _solved_age >= RESOLVE_GAP:
		_solved_age = _age
		var spot: Vector2 = _solve_target()
		if covered or global_position.distance_to(spot) > 1.0 or not is_equal_approx(scale.x, _placed_scale):
			pivot_offset = Vector2.ZERO
			scale = Vector2.ONE * _placed_scale
			global_position = spot
	_refresh_arrow()


func _build_arrow() -> void:
	_arrow = TipArrow.new()
	_arrow.name = "TipArrow"
	_arrow.top_level = true
	_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow.z_index = 179
	_arrow.size = Vector2(1920, 1080)
	add_child(_arrow)


func _refresh_arrow() -> void:
	if _arrow == null:
		return
	var target: Rect2 = target_rect()
	var showing: bool = target.has_area() and _phase == Phase.HOME and not is_collapsed() and not _dismissed
	_arrow.visible = showing
	if not showing:
		return
	_arrow.global_position = Vector2.ZERO
	_arrow.target = target
	_arrow.from = TipPlacer.arrow_start(screen_rect(), target)
	_arrow.pulse = 0.5 + 0.5 * sin(_age * 5.0)
	_arrow.queue_redraw()


## The gold ring round the target and the arrow from the tip to it (the battle tips' look).
class TipArrow:
	extends Control
	var target: Rect2 = Rect2()
	var from: Vector2 = Vector2.ZERO
	var pulse: float = 0.0

	func _draw() -> void:
		if not target.has_area():
			return
		var gold: Color = Color(1.0, 0.85, 0.35, 0.95)
		var ring: Rect2 = target.grow(4.0 + pulse * 4.0)
		draw_rect(ring, gold, false, 4.0)
		var tip: Vector2 = Vector2(clampf(from.x, ring.position.x, ring.end.x), clampf(from.y, ring.position.y, ring.end.y))
		if tip.distance_to(from) < 8.0:
			return
		var direction: Vector2 = (tip - from).normalized()
		draw_line(from, tip, gold, 5.0, true)
		var side: Vector2 = Vector2(-direction.y, direction.x)
		draw_colored_polygon(PackedVector2Array([tip + direction * 6.0, tip - direction * 16.0 + side * 12.0, tip - direction * 16.0 - side * 12.0]), gold)


## True while a battle or a conversation is on screen: the scene is the battle, or its dialogue box is talking.
static func busy_now(from: Node) -> bool:
	if busy_override.is_valid():
		return bool(busy_override.call())
	var tree: SceneTree = from.get_tree() if from != null and from.is_inside_tree() else null
	var scene: Node = tree.current_scene if tree != null else null
	if scene == null:
		return false
	if scene is BattleScreen:
		return true
	var box: DialogueBox = scene.get("dialogue") as DialogueBox
	return box != null and box.active


func _begin_centre() -> void:
	if busy_now(self):
		_phase = Phase.WAITING
		visible = false
		return
	_phase = Phase.CENTRE
	_centre_age = 0.0
	visible = true
	scale = Vector2.ONE * CENTRE_SCALE
	_place_centre()


func _place_centre() -> void:
	var parent_control: Control = get_parent() as Control
	if parent_control == null:
		return
	pivot_offset = size * 0.5
	position = ((parent_control.size - size) * 0.5).round()


## Starts the glide to the usual spot (the time ran out, or the player clicked, pressed a key or moved).
func settle() -> void:
	if _phase != Phase.CENTRE:
		return
	_phase = Phase.MOVING
	var target: Vector2 = home()
	if Settings.reduce_motion or not is_inside_tree():
		_arrive()
		return
	_glide = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_glide.tween_property(self, "position", target, GLIDE_SECONDS)
	_glide.tween_property(self, "scale", Vector2.ONE, GLIDE_SECONDS)
	_glide.chain().tween_callback(_arrive)


func _arrive() -> void:
	if _glide != null and _glide.is_valid():
		_glide.kill()
	_glide = null
	_phase = Phase.HOME
	scale = Vector2.ONE
	position = home()
	if has_target():
		pivot_offset = Vector2.ZERO
		scale = Vector2.ONE * _placed_scale


func _centre_tick(delta: float) -> void:
	if _phase == Phase.WAITING:
		if not busy_now(self):
			_begin_centre()
			if _phase == Phase.CENTRE:
				UIKit.pop_in(self)
				Audio.sfx(&"ui_open", -8.0)
				_age = 0.0
	elif _phase == Phase.CENTRE:
		_place_centre()
		_centre_age += delta
		if _centre_age >= CENTRE_SECONDS:
			settle()


## A click, a key or a pad press, or a push of the stick: the player is getting on with it, so the tip goes to its spot.
static func is_player_action(event: InputEvent) -> bool:
	if event is InputEventMouseButton or event is InputEventKey or event is InputEventJoypadButton:
		return event.is_pressed() and not event.is_echo()
	var stick: InputEventJoypadMotion = event as InputEventJoypadMotion
	return stick != null and absf(stick.axis_value) > 0.5


## Import Nov 8 (C7 F12, C3 F6): a tip never sits over the screen while the player uses it. A click anywhere outside it folds it into a small
## "Tip: <title>" pill in its corner (click the pill to read it again; "Got it" still closes it for good).
var _title: String = ""
var _pill: FancyButton = null


func is_collapsed() -> bool:
	return _pill != null and _pill.visible


func collapse() -> void:
	if _dismissed or is_collapsed():
		return
	var full: Control = get_node_or_null("Full") as Control
	if full == null:
		return
	full.visible = false
	if _pill == null:
		_pill = FancyButton.make("Tip: %s" % _title, &"GhostButton", Vector2(0, 40))
		_pill.add_theme_font_size_override("font_size", 18)
		_pill.pressed.connect(expand)
		add_child(_pill)
	_pill.visible = true
	custom_minimum_size = Vector2(0, 0)
	size = Vector2.ZERO
	modulate.a = 0.85


func expand() -> void:
	var full: Control = get_node_or_null("Full") as Control
	if full == null or _dismissed:
		return
	if _pill != null:
		_pill.visible = false
	full.visible = true
	custom_minimum_size = Vector2(_width, 0)
	modulate.a = 1.0
	_age = 0.0
	_keep_on_screen.call_deferred()


func _input(event: InputEvent) -> void:
	if _phase == Phase.CENTRE and not _dismissed and _age >= GUARD_TIME and is_player_action(event):
		var click: InputEventMouseButton = event as InputEventMouseButton
		if click == null or not get_global_rect().has_point(click.global_position):
			settle()  # Dec 8 (Part C2): the first click or key sends it to its spot (it does not fold into its pill)
			return
	if _dismissed or _age < GUARD_TIME or not is_visible_in_tree() or is_collapsed() or _phase != Phase.HOME:
		return
	var press: InputEventMouseButton = event as InputEventMouseButton
	if press != null and press.pressed and not get_global_rect().has_point(press.global_position):
		collapse()


func dismiss() -> void:
	if _dismissed:
		return
	_dismissed = true
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)


## Fresh eyes round 2 (Oct 31): "Got it" also answers to E / Enter / Space / the pad's A (the keys the game calls "interact" and "confirm"), after
## a short guard so the press that opened the screen cannot also close its tip. A focused button on the screen below takes Enter / Space / A
## first (it never sees them here); E always reaches the tip.
const GUARD_TIME: float = 0.4
var _age: float = 0.0
var _dismissed: bool = false


func _process(delta: float) -> void:
	_age += delta
	_centre_tick(delta)
	if _phase == Phase.HOME and has_target() and not is_collapsed() and not _dismissed:
		_place_by_target()
	else:
		_refresh_arrow()


func _unhandled_input(event: InputEvent) -> void:
	if _dismissed or _age < GUARD_TIME or not is_visible_in_tree():
		return
	if UiInput.is_confirm(event):
		get_viewport().set_input_as_handled()
		dismiss()
