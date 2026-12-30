class_name PopupFrame
extends Control
## The shared look of the three "something good happened" boxes: the chest reward box, the "Quest Complete" box and the level-up box.
## A dark shade over the world, one centred plum panel with a gold-trimmed header (badge icon + big title in the box's accent colour),
## a heading and a muted line, a body the box fills, a Continue button and a hint line. The player confirms with a click, Enter, Space or E
## (after a short guard time, so the E press that opened the chest cannot also close the box). Movement is paused by the owner while it is open.

## The player pressed Continue (or clicked / confirmed): the owner decides what comes next (the next level, the next box, closing).
signal confirmed

const PANEL_WIDTH: float = 820.0
## Input is ignored for this long after the box appears.
const GUARD_TIME: float = 0.5

var body: VBoxContainer
var button: FancyButton
var accent: Color = UIStyle.GOLD
var _panel: PanelContainer
var _column: VBoxContainer
var _header_row: HBoxContainer
var _badge: TextureRect
var _header: Label
var _heading: Label
var _subline: Label
var _hint: Label
var _age: float = 0.0
var _enabled: bool = true
## UI art kit: the reward panel (UI-PANEL-POPUP) has a red ribbon banner across its top; the title sits on the ribbon.
var _art: bool = false
var _glass: bool = false
## Overnight Oct 17, Part 7: the body's rows come in one by one (`reveal_body`); a confirm press while they do shows them all first.
var _reveal_tween: Tween
var _revealing: bool = false
var _reveal_items: Array[Control] = []
## Fixes Oct 27, Part 1: a box with a choice in it (the card pick) only continues by its button, Enter / Space / E or the pad - a click on
## the panel beside a card must not skip the choice.
var click_anywhere: bool = true
## Where the pad's (and the keyboard's) focus starts when the box opens; null = the Continue button.
var first_focus: Control


## `header` is the big word ("QUEST COMPLETE"), `icon` a `CardIcons.ui` name.
static func make(header: String, icon: String, accent_color: Color = UIStyle.GOLD) -> PopupFrame:
	var frame: PopupFrame = PopupFrame.new()
	frame.accent = accent_color
	frame._build(header, icon)
	return frame


func _build(header_text: String, icon: String) -> void:
	name = "PopupFrame"
	UIKit.full_rect(self)
	UiScale.fit(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Oct 19: the world behind stays visible, blurred (it was an 82% shade), like every post-battle screen.
	add_child(PostBattleBackdrop.live())
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.06, 0.3)
	UIKit.full_rect(shade)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	UIKit.full_rect(center)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	# Fable Nov 20 day (Part 2): the reward box is a glass pop-up (the dark panel with the hairline gold border, the strip of panes,
	# the gold divider); the ribbon panel is the fallback
	_glass = GlassTheme.available()
	if _glass:
		GlassTheme.apply(self)
	_art = UiArt.has("UI-PANEL-POPUP-DARK") and not _glass
	_panel = UIKit.panel(&"GlassPopup" if _glass else (&"RewardPanel" if _art else &""))
	_panel.custom_minimum_size = Vector2(PANEL_WIDTH + (60.0 if _art else 0.0), 0)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_panel)
	_column = UIKit.vbox(12)
	_panel.add_child(UIKit.margin(_column, 14))
	if _glass:
		_column.add_child(GlassTheme.strip([], 14.0))
	_header_row = UIKit.hbox(16)
	_header_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_column.add_child(_header_row)
	_badge = IconArt.glyph_for(icon, UIStyle.PARCHMENT if _art else accent, 44.0 if _art else 60.0)
	_header_row.add_child(_badge)
	_header = UIKit.label(header_text, &"TitleLabel", 38 if _art else (44 if _glass else 54), Color("fff3d6") if _art else (GlassTheme.TITLE if _glass else accent), HORIZONTAL_ALIGNMENT_CENTER)
	if _art:
		_header.add_theme_color_override("font_outline_color", Color("5a1010"))
		_header.add_theme_constant_override("outline_size", 6)
	_header_row.add_child(_header)
	_column.add_child(GlassTheme.divider() if _glass else _divider())
	_heading = UIKit.label("", &"HeadingLabel", 30, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_heading.custom_minimum_size = Vector2(PANEL_WIDTH - 80.0, 0)
	_column.add_child(_heading)
	_subline = UIKit.label("", &"MutedLabel", 19, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	_subline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subline.custom_minimum_size = Vector2(PANEL_WIDTH - 80.0, 0)
	_column.add_child(_subline)
	body = UIKit.vbox(10)
	_column.add_child(body)
	button = FancyButton.make("Continue", &"PrimaryButton", Vector2(260, 60))
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(_confirm)
	_column.add_child(UIKit.spacer(4))
	_column.add_child(button)
	_hint = UIKit.label("", &"MutedLabel", 16, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	PromptText.bind(_hint, "Click, or press Enter / Space / E", &"text", "Press {confirm}")
	_column.add_child(_hint)


func _divider() -> ColorRect:
	var line: ColorRect = ColorRect.new()
	line.color = Color(accent.r, accent.g, accent.b, 0.55)
	line.custom_minimum_size = Vector2(0, 2)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


# ---- content setters (the level-up box re-uses one frame for several levels) ------------------------------------------------------------


func set_header(text: String, icon: String = "") -> void:
	_header.text = text
	if not icon.is_empty():
		if not IconArt.apply(_badge, IconArt.id_for_name(icon), 44.0):
			_badge.texture = CardIcons.ui(icon)


func set_heading(text: String, subline: String = "") -> void:
	_heading.text = text
	_heading.visible = not text.is_empty()
	_subline.text = subline
	_subline.visible = not subline.is_empty()


## Dec 30 (Part E): the line under the button, for a box where the keys do not simply continue (a card pick).
func set_hint(text: String, pad_text: String = "") -> void:
	if _hint != null:
		PromptText.bind(_hint, text, &"text", pad_text)


func set_button_text(text: String) -> void:
	button.text = text


## Empties the body for the next page.
func clear_body() -> void:
	for child: Node in body.get_children():
		child.queue_free()


func set_enabled(value: bool) -> void:
	_enabled = value


# ---- showing and input --------------------------------------------------------------------------------------------------------------


func _ready() -> void:
	PadFocus.register(self)  # controller support (Oct 26): the pad focuses this screen's buttons
	_panel.pivot_offset = _panel.size * 0.5
	animate_in()


## Fade + pop the panel in and burst gold sparks behind the badge; also replayed for each page of a multi-page box.
func animate_in() -> void:
	_age = 0.0
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.86, 0.86)
	_panel.modulate.a = 0.0
	var tween: Tween = _panel.create_tween().set_parallel(true)
	tween.tween_property(_panel, "modulate:a", 1.0, 0.25)
	tween.tween_property(_panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_burst()


func _burst() -> void:
	var particles: CPUParticles2D = CPUParticles2D.new()
	particles.position = get_viewport_rect().size * 0.5 + Vector2(0, -250)
	particles.emitting = false
	particles.one_shot = true
	particles.amount = 36
	particles.lifetime = 1.0
	particles.explosiveness = 1.0
	particles.spread = 180.0
	particles.gravity = Vector2(0, 260)
	particles.initial_velocity_min = 120.0
	particles.initial_velocity_max = 360.0
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 8.0
	var ramp: Gradient = Gradient.new()
	ramp.set_color(0, accent)
	ramp.set_color(1, Color(accent.r, accent.g, accent.b, 0.0))
	particles.color_ramp = ramp
	particles.z_index = 250
	add_child(particles)
	particles.emitting = true
	get_tree().create_timer(1.4, false).timeout.connect(particles.queue_free)


func _process(delta: float) -> void:
	_age += delta


## PadFocus: the box's own starting point (the first card of a pick), else the Continue button.
func pad_first_focus() -> Control:
	if first_focus != null and is_instance_valid(first_focus) and first_focus.is_visible_in_tree() and first_focus.focus_mode != Control.FOCUS_NONE:
		return first_focus
	return button


func _gui_input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click_anywhere and click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		_confirm()
		accept_event()


## Dec 30 (Part E): asked before a confirm KEY press closes the box (never for a click on its button): false keeps it open. The
## reward pop-up's card pick uses it, so a stray E never leaves a pick unanswered.
var key_gate: Callable = Callable()


func _unhandled_input(event: InputEvent) -> void:
	if UiInput.is_confirm(event):
		if key_gate.is_valid() and _enabled and _age >= GUARD_TIME and not _revealing and not bool(key_gate.call(event)):
			get_viewport().set_input_as_handled()
			return
		_confirm()
		get_viewport().set_input_as_handled()


func _confirm() -> void:
	if not _enabled or _age < GUARD_TIME or not is_inside_tree():
		return
	if _revealing:
		finish_reveal()
		return
	Audio.sfx(&"ui_confirm")
	confirmed.emit()


## Overnight Oct 17, Part 7: the same rhythm as the level-up moment - every row of the body (and every tile of a row of tiles) fades
## and pops in one after another with a soft tick, `step` seconds apart; tiles marked with meta "highlight" get a spark.
func reveal_body(step: float = 0.13) -> void:
	_reveal_items.clear()
	for child: Node in body.get_children():
		var control: Control = child as Control
		if control == null:
			continue
		if control is FlowContainer or (control is HBoxContainer and control.get_child_count() > 1):
			for tile: Node in control.get_children():
				if tile is Control:
					_reveal_items.append(tile as Control)
		else:
			_reveal_items.append(control)
	for item: Control in _reveal_items:
		item.modulate.a = 0.0
	_revealing = true
	_reveal_tween = create_tween()
	_reveal_tween.tween_interval(0.3)
	for item: Control in _reveal_items:
		_reveal_tween.tween_callback(_reveal_item.bind(item))
		_reveal_tween.tween_interval(step * (2.0 if item.has_meta(&"highlight") else 1.0))
	_reveal_tween.tween_callback(func() -> void: _revealing = false)


## Dec 3 (the soak): `item_ref` is untyped on purpose. A row freed while the reveal runs (the box's body rebuilt) reaches this call as a
## freed object, which a typed `Control` argument refuses with an engine error before the check below can run.
func _reveal_item(item_ref: Variant) -> void:
	if not is_instance_valid(item_ref):
		return
	var item: Control = item_ref as Control
	if not is_instance_valid(item):
		return
	item.pivot_offset = item.size * 0.5
	item.scale = Vector2(0.9, 0.9)
	var tween: Tween = item.create_tween().set_parallel(true)
	tween.tween_property(item, "modulate:a", 1.0, 0.16)
	tween.tween_property(item, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if item.has_meta(&"highlight"):
		Audio.sfx(&"ui_confirm", -6.0)
		PackFx.burst(self, item.get_global_rect().get_center() - global_position, item.get_meta(&"highlight") as Color, 16, 240.0, 0.7, true)
	else:
		Audio.sfx(&"ui_tick", -8.0)


## Shows every row at once.
func finish_reveal() -> void:
	if _reveal_tween != null and _reveal_tween.is_valid():
		_reveal_tween.kill()
	for item: Control in _reveal_items:
		if is_instance_valid(item):
			item.modulate.a = 1.0
			item.scale = Vector2.ONE
	_revealing = false


func is_revealing() -> bool:
	return _revealing
