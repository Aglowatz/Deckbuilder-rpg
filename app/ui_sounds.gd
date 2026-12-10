class_name UiSounds
extends Node
## The interface family everywhere at once (docs/audio/sound_direction.md, Part D): every button breathes on hover and taps when pressed, tabs turn
## a page, sliders tick per notch, and quests are accepted and completed with their own sounds, without any screen wiring it. A press only taps when
## the screen's own handler played nothing that frame (a confirm, an error, an open), so nothing doubles. A control with the meta `no_ui_sound` is
## left alone. Owned by `Audio`.

var _armed: bool = false
## `Audio.play_serial` as this frame began: a press taps only when no sound at all was asked for in its frame (whichever runs first, the screen's
## own handler or this hook).
var _frame_serial: int = 0
## How many drop-down choices have ticked (for the tests).
var option_ticks: int = 0


## Overnight Nov 9, Part 2.2: a menu panel opened from the pause menu or the title (Settings, Glossary, Feats, Credits, save slots) opens
## with a page sound and closes with a soft back sound (they used to close silently).
static func panel_sounds(panel: Node) -> void:
	Audio.sfx(&"ui_open", -6.0)
	if panel.has_signal(&"closed"):
		panel.connect(&"closed", func() -> void: Audio.sfx(&"ui_back", -6.0), CONNECT_ONE_SHOT)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -1000
	get_tree().node_added.connect(_on_node_added)
	EventBus.quest_notice.connect(_on_quest_notice)
	EventBus.arena_fight_finished.connect(func(_encounter: String, won: bool) -> void:
		if won:
			Audio.sfx(&"arena_cheer"))
	_armed = true


func _on_node_added(node: Node) -> void:
	if not _armed or node.has_meta(&"no_ui_sound"):
		return
	# Overnight Nov 2-3, Part 3: a scene parked for a battle comes back into the tree; its controls are wired already (once only)
	if node.has_meta(&"ui_sound_wired"):
		return
	if node is BaseButton or node is TabBar or node is TabContainer or node is Slider:
		node.set_meta(&"ui_sound_wired", true)
	if node is BaseButton:
		var button: BaseButton = node as BaseButton
		button.mouse_entered.connect(_on_hover.bind(button))
		button.pressed.connect(_on_pressed.bind(button))
		if wants_press_dip(button):
			button.button_down.connect(_on_dip.bind(button, true))
			button.button_up.connect(_on_dip.bind(button, false))
		# Fable Nov 21 review (polish): choosing a line of a drop-down list was silent (the press that opens the list tapped, the choice
		# did not); it ticks like a slider notch now. A list set by its screen as it opens makes no sound: only the player's own choice.
		if node is OptionButton:
			(node as OptionButton).item_selected.connect(func(_index: int) -> void: _on_option_chosen(node as OptionButton))
	elif node is TabBar:
		(node as TabBar).tab_clicked.connect(func(_tab: int) -> void: Audio.sfx(&"ui_tab"))
	elif node is TabContainer:
		(node as TabContainer).tab_clicked.connect(func(_tab: int) -> void: Audio.sfx(&"ui_tab"))
	elif node is Slider:
		var slider: Slider = node as Slider
		slider.value_changed.connect(func(_value: float) -> void: _on_slider(slider))


## Dec 9 night (Part C): every plain button gives a little under the press (it dips to 0.97 and springs back), as FancyButton always did.
## Left alone: a FancyButton (its own feel), a button some screen scales itself, the meta `no_press_dip`, and Reduce motion.
const PRESS_DIP: float = 0.97
var press_dips: int = 0


static func wants_press_dip(button: BaseButton) -> bool:
	return button is Button and not (button is FancyButton) and not (button is OptionButton) and not (button is CheckBox) 			and not (button is CheckButton) and not button.has_meta(&"no_press_dip")


func _on_dip(button: BaseButton, down: bool) -> void:
	if not is_instance_valid(button) or button.has_meta(&"no_press_dip"):
		return
	if down:
		if Settings.reduce_motion or button.disabled or not button.scale.is_equal_approx(Vector2.ONE):
			return
		button.pivot_offset = button.size * 0.5
		button.set_meta(&"press_dip", true)
		press_dips += 1
		button.create_tween().tween_property(button, "scale", Vector2.ONE * PRESS_DIP, 0.05)
	elif button.has_meta(&"press_dip"):
		button.remove_meta(&"press_dip")
		button.create_tween().tween_property(button, "scale", Vector2.ONE, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_hover(button: BaseButton) -> void:
	if button.disabled or not button.is_visible_in_tree() or button.has_meta(&"no_ui_sound"):
		return
	Audio.sfx(&"ui_hover")


func _process(_delta: float) -> void:
	_frame_serial = Audio.play_serial


func _on_pressed(button: BaseButton) -> void:
	if button.has_meta(&"no_ui_sound"):
		return
	_tap_unless_handled.call_deferred(_frame_serial)


## Called at the end of the frame of a press: the tap plays only when nothing in that frame (the press's own handler included) played a sound.
func _tap_unless_handled(frame_serial: int) -> void:
	if Audio.play_serial == frame_serial:
		Audio.sfx(&"ui_click")


func _on_option_chosen(options: OptionButton) -> void:
	if options.has_meta(&"no_ui_sound") or not options.is_visible_in_tree():
		return
	option_ticks += 1
	Audio.sfx(&"ui_slider")


func _on_slider(slider: Slider) -> void:
	# Only the player's own drags and key presses tick, not a screen setting the value as it opens.
	if slider.has_focus() or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		Audio.sfx(&"ui_slider")


func _on_quest_notice(_text: String, is_new: bool) -> void:
	if SceneManager.quest_notices != null:
		return  # Fixes Oct 25, Part 7: the quest update banner plays these as it shows
	Audio.sfx(&"quest_accept" if is_new else &"quest_complete")
