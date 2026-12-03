class_name AmountPicker
extends Control
## Dec 3 (Part A2): the "how many?" pop-up for cards that use any number of a resource ("use any number of Ingredients",
## "use X Ingredients"). The player sets an amount from `low` to `high` with the - and + buttons, the slider, the arrow keys
## or the D-pad; the line under the number says what that amount would do ("Deal 6 damage") and changes with it.
## Confirm (Enter, Space, A) takes it; Cancel (Escape, B, right click) backs out of the whole play, like cancelling a target.
## A question asked in the middle of an effect (the card was Reinstated, not played) has no Cancel: 0 is the way to decline.
## Emits `confirmed(amount)` or `cancelled`.

signal confirmed(amount: int)
signal cancelled

const WIDTH: float = 560.0

var heading: String = ""
var prompt: String = ""
var low: int = 0
var high: int = 1
var value: int = 0
var can_cancel: bool = true
## amount -> the effect in plain words.
var preview: Callable = Callable()

var _number: Label
var _preview: Label
var _slider: HSlider
var _minus: FancyButton
var _plus: FancyButton
var _confirm: FancyButton
var _cancel: FancyButton
var _done: bool = false


static func make(title: String, question: String, minimum: int, maximum: int, start: int, effect: Callable, cancellable: bool = true) -> AmountPicker:
	var picker: AmountPicker = AmountPicker.new()
	picker.heading = title
	picker.prompt = question
	picker.low = minimum
	picker.high = maxi(minimum, maximum)
	picker.value = clampi(start, picker.low, picker.high)
	picker.preview = effect
	picker.can_cancel = cancellable
	return picker


func _ready() -> void:
	name = "AmountPicker"
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim: ColorRect = ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.02, 0.01, 0.04, 0.5)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(dim)
	add_child(dim)
	var frame: PanelContainer = UIKit.panel(&"DarkPanel")
	frame.name = "AmountFrame"
	add_child(frame)
	var column: VBoxContainer = UIKit.vbox(12)
	column.custom_minimum_size = Vector2(WIDTH, 0)
	frame.add_child(UIKit.margin(column, 18))
	column.add_child(UIKit.label(heading, &"HeadingLabel", 30, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	var question: Label = UIKit.label(prompt, &"", 22, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	question.name = "Prompt"
	question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	question.custom_minimum_size = Vector2(WIDTH, 0)  # a wrapped label with no width takes one word a line and grows without end
	column.add_child(question)
	var row: HBoxContainer = UIKit.hbox(18)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	_minus = FancyButton.make("-", &"", Vector2(72, 64))
	_minus.name = "Minus"
	_minus.add_theme_font_size_override("font_size", 36)
	_minus.pressed.connect(func() -> void: step(-1))
	row.add_child(_minus)
	_number = UIKit.label(str(value), &"HeadingLabel", 56, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_number.name = "Number"
	_number.custom_minimum_size = Vector2(120, 0)
	row.add_child(_number)
	_plus = FancyButton.make("+", &"", Vector2(72, 64))
	_plus.name = "Plus"
	_plus.add_theme_font_size_override("font_size", 36)
	_plus.pressed.connect(func() -> void: step(1))
	row.add_child(_plus)
	_slider = HSlider.new()
	_slider.name = "Slider"
	_slider.min_value = low
	_slider.max_value = high
	_slider.step = 1.0
	_slider.tick_count = mini(high - low + 1, 13)
	_slider.ticks_on_borders = true
	_slider.value = value
	_slider.custom_minimum_size = Vector2(WIDTH - 80.0, 32)
	_slider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_slider.focus_mode = Control.FOCUS_NONE  # the arrows and the D-pad change the amount wherever the focus is
	_slider.editable = high > low
	_slider.value_changed.connect(func(now: float) -> void: set_amount(int(round(now))))
	column.add_child(_slider)
	var ends: HBoxContainer = UIKit.hbox(0)
	ends.custom_minimum_size = Vector2(WIDTH - 80.0, 0)
	ends.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ends.add_child(UIKit.label(str(low), &"", 18, UIStyle.PARCHMENT.darkened(0.2)))
	ends.add_child(UIKit.filler())
	ends.add_child(UIKit.label(str(high), &"", 18, UIStyle.PARCHMENT.darkened(0.2)))
	column.add_child(ends)
	_preview = UIKit.label("", &"", 26, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_preview.name = "Preview"
	_preview.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview.custom_minimum_size = Vector2(WIDTH, 0)
	column.add_child(_preview)
	var how: String = "Arrow keys or - and + change it. Enter confirms%s." % (", Escape cancels" if can_cancel else "")
	if InputDevice.using_pad():
		how = PromptText.render("Left and right change it. {confirm} confirms%s." % (", {cancel} cancels" if can_cancel else ""))
	if how != "":
		var hint: Label = UIKit.label(how, &"", 17, UIStyle.PARCHMENT.darkened(0.25), HORIZONTAL_ALIGNMENT_CENTER)
		hint.name = "Hint"
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.custom_minimum_size = Vector2(WIDTH, 0)
		column.add_child(hint)
	var buttons: HBoxContainer = UIKit.hbox(14)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(buttons)
	_confirm = FancyButton.make("Confirm", &"PrimaryButton", Vector2(200, 52))
	_confirm.name = "Confirm"
	_confirm.pressed.connect(confirm)
	buttons.add_child(_confirm)
	if can_cancel:
		_cancel = FancyButton.make("Cancel", &"GhostButton", Vector2(160, 52))
		_cancel.name = "Cancel"
		_cancel.pressed.connect(cancel)
		buttons.add_child(_cancel)
		set_meta(BattlePad.META_CANCEL, _cancel)
	frame.reset_size()
	var view: Vector2 = Vector2(1920, 1080)
	var size_now: Vector2 = frame.get_combined_minimum_size()
	frame.position = Vector2((view.x - size_now.x) * 0.5, (view.y - size_now.y) * 0.5)
	_refresh()
	UIKit.pop_in(frame)
	PadFocus.register(self)


## The amount, clamped to the range; refreshes the number, the slider, the buttons and the preview.
func set_amount(amount: int) -> void:
	var now: int = clampi(amount, low, high)
	if now == value and _number != null and _number.text == str(now):
		return
	value = now
	_refresh()


func step(by: int) -> void:
	var before: int = value
	set_amount(value + by)
	if value != before:
		Audio.sfx(&"ui_tick")


func preview_text() -> String:
	return str(preview.call(value)) if preview.is_valid() else ""


func _refresh() -> void:
	if _number == null:
		return
	_number.text = str(value)
	if int(round(_slider.value)) != value:
		_slider.set_value_no_signal(value)
	_minus.disabled = value <= low
	_plus.disabled = value >= high
	_preview.text = preview_text()


func confirm() -> void:
	if _done:
		return
	_done = true
	confirmed.emit(value)


func cancel() -> void:
	if _done or not can_cancel:
		return
	_done = true
	cancelled.emit()


func _input(event: InputEvent) -> void:
	if _done or not is_visible_in_tree():
		return
	var mouse: InputEventMouseButton = event as InputEventMouseButton
	if mouse != null:
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT and can_cancel:
			get_viewport().set_input_as_handled()
			cancel()
		return
	if event is InputEventMouseMotion or not UiInput.is_fresh_press(event) and not _is_repeat(event):
		return
	if event.is_action_pressed(&"ui_left", true) or _is_key(event, [KEY_MINUS, KEY_KP_SUBTRACT]):
		get_viewport().set_input_as_handled()
		step(-1)
	elif event.is_action_pressed(&"ui_right", true) or _is_key(event, [KEY_PLUS, KEY_EQUAL, KEY_KP_ADD]):
		get_viewport().set_input_as_handled()
		step(1)
	elif _is_key(event, [KEY_HOME]):
		get_viewport().set_input_as_handled()
		set_amount(low)
	elif _is_key(event, [KEY_END]):
		get_viewport().set_input_as_handled()
		set_amount(high)
	elif event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down"):
		get_viewport().set_input_as_handled()  # nothing above or below: the focus stays on Confirm
	elif event.is_action_pressed(&"ui_accept") or _is_key(event, [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]):
		get_viewport().set_input_as_handled()
		Audio.sfx(&"ui_select")
		confirm()
	elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()  # Escape never opens the pause menu over the picker
		if can_cancel:
			cancel()


## A held arrow key repeats; a held pad direction does not (it would run through the range).
static func _is_repeat(event: InputEvent) -> bool:
	var key: InputEventKey = event as InputEventKey
	return key != null and key.pressed and key.echo


static func _is_key(event: InputEvent, codes: Array) -> bool:
	var key: InputEventKey = event as InputEventKey
	return key != null and key.pressed and codes.has(key.keycode)
