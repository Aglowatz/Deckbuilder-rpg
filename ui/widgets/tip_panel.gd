class_name TipPanel
extends PanelContainer
## A short "first visit" hint that shows once per screen (remembered in the save flags).


## Shows the tip under `parent` unless `flag` was already set. Returns the panel or null.
static func show_once(parent: Control, flag: StringName, title: String, text: String, position: Vector2 = Vector2(560, 880)) -> TipPanel:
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
	tip.custom_minimum_size = Vector2(800, 0)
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
	body.custom_minimum_size = Vector2(760, 0)
	column.add_child(body)
	tip._home = position
	if Settings.tips_centre_first:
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
	return _fitted(_home)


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
	custom_minimum_size = Vector2(800, 0)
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


func _unhandled_input(event: InputEvent) -> void:
	if _dismissed or _age < GUARD_TIME or not is_visible_in_tree():
		return
	if UiInput.is_confirm(event):
		get_viewport().set_input_as_handled()
		dismiss()
