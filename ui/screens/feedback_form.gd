class_name FeedbackForm
extends CanvasLayer
## The bug report form (F8, "Report a Bug" in the pause menu and on the title screen): a short optional note and a 1-5 rating. The
## screenshot is taken before the form (or the pause menu it was opened from) appears, so it shows the game as the tester saw it.
## Saving writes ONE zip (FeedbackReport) to Documents/The Wayward Path/Bug Reports/ and then shows where it is, with a button to
## open that folder. Nothing is sent over the internet.

signal closed

## Dec 5 night: the folder is no longer opened by itself after saving (a window popping over a full-screen game); the form shows the
## path and an "Open folder" button instead. Tools may still set this to have it opened.
static var open_after_send: bool = false

var _screenshot: Image
var _rating: int = 0
var _notes: TextEdit
var _status: Label
var _stars: Array[Button] = []
var _send: FancyButton
var _sent: bool = false
var _was_paused: bool = false
var _folder: FancyButton
## The zip the report went into ("" until it is saved).
var saved_path: String = ""


## Opens the form over whatever is on screen. Returns null when one is already open. `before` is a screenshot taken earlier (the
## pause menu's, read back before the menu covered the game); without one the screen is read back now, before the form shows.
static func open(host: Node, before: Image = null) -> FeedbackForm:
	# Overnight Oct 20: a direct child of the root (find_child over the whole 3D town cost hundreds of ms).
	if host.get_tree().root.get_node_or_null(^"FeedbackForm") != null:
		return null
	GameLog.modal_opened("FeedbackForm")
	var form: FeedbackForm = FeedbackForm.new()
	form.name = "FeedbackForm"
	form._screenshot = before if before != null and not before.is_empty() else Session.capture_thumbnail()
	form._was_paused = host.get_tree().paused
	host.get_tree().paused = true
	host.get_tree().root.add_child(form)
	return form


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root: Control = UIKit.layer_host(self)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	PadFocus.register(root)  # controller support (Oct 26)
	UiScale.fit(root)
	root.add_child(UiSkin.menu_backdrop(Color(0.02, 0.01, 0.05, 0.8)))
	var center: CenterContainer = CenterContainer.new()
	UIKit.full_rect(center)
	root.add_child(center)
	var panel: PanelContainer = UIKit.panel()
	panel.custom_minimum_size = Vector2(900, 0)
	center.add_child(panel)
	var column: VBoxContainer = UIKit.vbox(12)
	panel.add_child(column)
	column.add_child(UIKit.label("Report a Bug", &"HeadingLabel", 38, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	var about: Label = UIKit.label("Write a short note if you like, then save. One zip file is made with your note, a screenshot of the moment you opened this, the game's log, your current save and basic system info. Nothing is sent over the internet: you send the file yourself.", &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	about.name = "About"
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.custom_minimum_size = Vector2(840, 0)
	column.add_child(about)
	var stars: HBoxContainer = UIKit.hbox(8)
	stars.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(stars)
	for i: int in range(1, 6):
		var star: Button = Button.new()
		star.name = "Star%d" % i
		star.text = "%d" % i
		star.toggle_mode = true
		star.custom_minimum_size = Vector2(64, 56)
		star.pressed.connect(_set_rating.bind(i))
		stars.add_child(star)
		_stars.append(star)
	_notes = TextEdit.new()
	_notes.name = "Notes"
	_notes.placeholder_text = "What happened? What did you expect? (The note is optional, and so is the 1-5 rating above.)"
	_notes.custom_minimum_size = Vector2(0, 200)
	_notes.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	column.add_child(_notes)
	_status = UIKit.label("", &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	_status.name = "Status"
	_status.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	_status.custom_minimum_size = Vector2(840, 0)
	column.add_child(_status)
	var row: HBoxContainer = UIKit.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	_send = FancyButton.make("Save Report", &"PrimaryButton", Vector2(240, 54))
	_send.name = "SendButton"
	_send.pressed.connect(submit)
	row.add_child(_send)
	_folder = FancyButton.make("Open folder", &"", Vector2(220, 54))
	_folder.name = "OpenFolderButton"
	_folder.pressed.connect(FeedbackReport.open_folder)
	row.add_child(_folder)
	var cancel: FancyButton = FancyButton.make("Close", &"", Vector2(160, 54))
	cancel.name = "CloseButton"
	cancel.pressed.connect(close)
	row.add_child(cancel)
	_notes.grab_focus()


func _set_rating(value: int) -> void:
	_rating = value
	for i: int in _stars.size():
		_stars[i].button_pressed = i < value


## Writes the report. Public so tests and tools can drive the form.
func submit() -> String:
	if _sent:
		return ""
	var path: String = FeedbackReport.write(_rating, _notes.text, _screenshot)
	if path.is_empty():
		_status.text = "Could not save the report. Is the disk full?"
		return ""
	_sent = true
	_send.disabled = true
	Audio.sfx(&"game_save")
	saved_path = path
	_status.text = "Saved. Send this one file to the developer:\n%s" % path
	_status.add_theme_color_override("font_color", UIStyle.PARCHMENT)
	# where the file is, and the button that opens its folder
	_folder.theme_type_variation = &"PrimaryButton"
	PadFocus.focus_soon(_folder.get_parent() as Control)  # a pad lands on the row with the folder button
	if open_after_send and DisplayServer.get_name() != "headless":
		FeedbackReport.open_folder()
	return path


func close() -> void:
	GameLog.modal_closed("FeedbackForm")
	get_tree().paused = _was_paused
	closed.emit()
	queue_free()


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key != null and key.pressed and not key.echo and (key.keycode == KEY_ESCAPE or key.keycode == KEY_F8):
		get_viewport().set_input_as_handled()
		close()
