class_name NoPickWarning
extends Label
## Dec 30 (Part E): the one rule of every panel that offers a card as a reward. A card is only ever taken by clicking it (or
## choosing it with the pad) and then confirming, or left by choosing "No reward". The confirm key (E, Enter, Space, the pad's A)
## pressed with no card picked takes nothing and closes nothing: this line appears instead,
##   "You haven't picked a card. Press E again to leave with no reward."   (the pad's button is named when a pad is in use)
## A second confirm press then leaves with no reward; any other input (a key, a click, a pad button or stick) takes the warning
## back. The panel asks `confirm_pressed()` on each confirm press without a pick and leaves only when it answers true.

const TEXT: String = "You haven't picked a card. Press {confirm} again to leave with no reward."
## The same line with the key that was pressed named in it (keyboard): E, Enter or Space.
const TEXT_KEY: String = "You haven't picked a card. Press %s again to leave with no reward."
const NODE_NAME: String = "NoPickWarning"
## A second press sooner than this after the first is the same key still bouncing (or a held key), not an answer.
const SECOND_PRESS_GAP_MSEC: int = 250

var armed: bool = false
var _armed_at: int = 0


static func make(font_size: int = 22) -> NoPickWarning:
	var warning: NoPickWarning = NoPickWarning.new()
	warning.name = NODE_NAME
	warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning.add_theme_font_size_override("font_size", font_size)
	warning.add_theme_color_override("font_color", Color("ffd166"))
	warning.add_theme_font_override("font", UIStyle.font_bold())
	warning.mouse_filter = Control.MOUSE_FILTER_IGNORE
	warning.visible = false
	return warning


## The words for a confirm press: the pad's confirm button on a pad ("Press A again..."), else the key that was pressed
## ("Press E again...", "Press Enter again...", "Press Space again..."; E when the press is not known).
static func words(event: InputEvent = null) -> String:
	if InputDevice.using_pad():
		return PromptText.render(TEXT)
	return TEXT_KEY % key_name(event)


static func key_name(event: InputEvent) -> String:
	var key: InputEventKey = event as InputEventKey
	if key != null:
		var code: Key = key.keycode if key.keycode != KEY_NONE else key.physical_keycode
		if code == KEY_ENTER or code == KEY_KP_ENTER:
			return "Enter"
		if code == KEY_SPACE:
			return "Space"
	return Keybinds.first_key(&"interact") if InputMap.has_action(&"interact") else "E"


## A confirm press with no card picked. False: the warning is up now (nothing else happens). True: it was up already - leave with
## no reward.
func confirm_pressed(event: InputEvent = null) -> bool:
	if armed:
		if Time.get_ticks_msec() - _armed_at < SECOND_PRESS_GAP_MSEC:
			return false
		cancel()
		return true
	armed = true
	_armed_at = Time.get_ticks_msec()
	if InputDevice.using_pad():
		PromptText.bind(self, TEXT)
	else:
		text = words(event)
	visible = true
	Audio.sfx(&"ui_error", -10.0)
	return false


func cancel() -> void:
	armed = false
	visible = false


## Any input that is not a confirm press takes the warning back (it is never consumed here: a click still picks its card).
func _input(event: InputEvent) -> void:
	if not armed or event == null or UiInput.is_confirm(event):
		return
	var click: InputEventMouseButton = event as InputEventMouseButton
	if (click != null and click.pressed) or UiInput.is_fresh_press(event):
		# the release of the confirm key itself is no "other input"
		if event.is_action(&"ui_accept") or (InputMap.has_action(&"interact") and event.is_action(&"interact")):
			return
		cancel()
