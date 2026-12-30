class_name ScriptEventBanner
extends Control
## Overnight Oct 23, Part 1: a boss's or elite's scripted mid-fight event (EncounterScripts) as a banner across the top of the table -
## its icon, its name, what happened and the foe's line - and the one-line warning the turn before a timed event. Presentation only:
## the event itself has already resolved in core/.

const AMBER: Color = Color("ff9f43")
const HOLD_SECONDS: float = 2.2

var _panel: PanelContainer
var _icon_slot: Control
var _title: Label
var _body: Label
## Fable Nov 21 (Part 5.7): one layout in every fight - the event's name, a blank line, the complete effect, a blank line, then the
## dialogue with the speaker's name in bold (a RichTextLabel for the bold). `layout_text` is the same thing as plain text.
var _line: RichTextLabel
var _gap_after_name: Control
var _gap_after_effect: Control
const BLANK_LINE: float = 26.0
var _warning: Label


func _ready() -> void:
	name = "ScriptEventBanner"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(self)
	_panel = PanelContainer.new()
	_panel.theme_type_variation = &"DarkPanel"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.custom_minimum_size = Vector2(860, 0)
	_panel.position = Vector2(580, 150)
	var style: StyleBoxFlat = UIStyle.box(Color(0.07, 0.04, 0.1, 0.94), AMBER, 3, 14)
	style.content_margin_left = 18.0
	style.content_margin_right = 22.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 14.0
	_panel.add_theme_stylebox_override("panel", style)
	_panel.modulate.a = 0.0
	add_child(_panel)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(row)
	_icon_slot = Control.new()
	_icon_slot.custom_minimum_size = Vector2(64, 64)
	_icon_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_icon_slot)
	var column: VBoxContainer = UIKit.vbox(2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(column)
	_title = UIKit.label("", &"", 30, AMBER)
	_title.add_theme_font_override("font", UIStyle.font_bold())
	_title.name = "EventName"
	column.add_child(_title)
	_gap_after_name = UIKit.spacer(int(BLANK_LINE))
	_gap_after_name.name = "BlankAfterName"
	column.add_child(_gap_after_name)
	_body = UIKit.label("", &"", 21, UIStyle.PARCHMENT)
	_body.name = "EventEffect"
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(700, 0)
	column.add_child(_body)
	_gap_after_effect = UIKit.spacer(int(BLANK_LINE))
	_gap_after_effect.name = "BlankAfterEffect"
	column.add_child(_gap_after_effect)
	_line = RichTextLabel.new()
	_line.name = "EventDialogue"
	_line.bbcode_enabled = true
	_line.fit_content = true
	_line.scroll_active = false
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line.custom_minimum_size = Vector2(700, 0)
	_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_line.add_theme_font_override("normal_font", UIStyle.font_italic())
	_line.add_theme_font_override("bold_font", UIStyle.font_bold())
	_line.add_theme_font_size_override("normal_font_size", 22)
	_line.add_theme_font_size_override("bold_font_size", 22)
	_line.add_theme_color_override("default_color", UIStyle.PARCHMENT)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(_line)
	_warning = UIKit.label("", &"", 22, AMBER, HORIZONTAL_ALIGNMENT_CENTER)
	_warning.add_theme_font_override("font", UIStyle.font_bold())
	_warning.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_warning.add_theme_constant_override("outline_size", 7)
	_warning.position = Vector2(460, 600)
	_warning.size = Vector2(1000, 34)
	_warning.modulate.a = 0.0
	add_child(_warning)


## Overnight Nov 19 (Part 1.2): the event as a pop-up the player closes - the foe's portrait and line, what the event does in plain
## words, and "Click or press Space". The battle waits on it; the event's card and board animation play after it closes (the events
## that follow SCRIPT_TRIGGERED are presented once this returns). `wait_for_click` = false (a bot at the table, screenshots) holds it
## for a moment instead.
signal closed

var _dim: ColorRect
var _portrait: TextureRect
var _hint: Label
var _waiting: bool = false


func show_event(trigger: EncounterScripts.Trigger, foe_name: String, speed: float, wait_for_click: bool = false) -> void:
	if trigger == null:
		return
	for child: Node in _icon_slot.get_children():
		child.queue_free()
	var picture: Texture2D = Bestiary.art(ShatteredGallery.original_of(foe_name))
	if picture != null:
		var frame: TextureRect = TextureRect.new()
		frame.texture = picture
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		frame.custom_minimum_size = Vector2(150, 150)
		frame.size = Vector2(150, 150)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_icon_slot.custom_minimum_size = Vector2(150, 150)
		_icon_slot.add_child(frame)
		_portrait = frame
	else:
		_icon_slot.custom_minimum_size = Vector2(64, 64)
		var glyph: TextureRect = IconArt.rect(trigger.icon, 60.0) if IconArt.has(trigger.icon) else IconArt.glyph_or(trigger.icon, CardIcons.named(trigger.icon), AMBER, 60.0)
		if glyph != null:
			glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
			glyph.modulate = AMBER
			glyph.custom_minimum_size = Vector2(60, 60)
			glyph.size = Vector2(60, 60)
			glyph.position = Vector2(2, 2)
			_icon_slot.add_child(glyph)
	_title.text = trigger.name
	_body.text = describe(trigger, foe_name)
	_line.text = dialogue_bbcode(trigger, foe_name)
	_line.visible = not trigger.line.is_empty()
	_gap_after_effect.visible = not trigger.line.is_empty()
	_gap_after_name.visible = not _body.text.is_empty()
	if _hint == null:
		_hint = UIKit.label("", &"MutedLabel", 18, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_RIGHT)
		_hint.name = "CloseHint"
		(_body.get_parent() as VBoxContainer).add_child(_hint)
	_hint.text = "Click or press %s to continue" % Keybinds.first_key(&"battle_advance") if wait_for_click else ""
	_hint.visible = wait_for_click
	if _dim == null:
		_dim = ColorRect.new()
		_dim.name = "ScriptDim"
		_dim.color = Color(0.02, 0.01, 0.04, 0.5)
		UIKit.full_rect(_dim)
		add_child(_dim)
		move_child(_dim, 0)
		_dim.gui_input.connect(_on_dim_input)
	_dim.visible = wait_for_click
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP if wait_for_click else Control.MOUSE_FILTER_IGNORE
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP if wait_for_click else Control.MOUSE_FILTER_IGNORE
	if wait_for_click and not _panel.gui_input.is_connected(_on_dim_input):
		_panel.gui_input.connect(_on_dim_input)
	_panel.reset_size()
	_panel.position = Vector2(960.0 - _panel.size.x * 0.5, 540.0 - _panel.size.y * 0.5 - 60.0)
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.85, 0.85)
	Audio.sfx(&"trap_spring")
	var tween: Tween = create_tween()
	tween.tween_property(_panel, "modulate:a", 1.0, 0.18)
	tween.parallel().tween_property(_panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if wait_for_click:
		_waiting = true
		await closed
	else:
		var scale: float = maxf(0.25, speed)
		tween.tween_interval(HOLD_SECONDS / scale)
		await tween.finished
	var out: Tween = create_tween()
	out.tween_property(_panel, "modulate:a", 0.0, 0.2)
	_dim.visible = false
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	await out.finished


## The dialogue line with the speaker's name in bold: [b]Chancellor Clench:[/b] "..." ("" when the foe says nothing).
static func dialogue_bbcode(trigger: EncounterScripts.Trigger, foe_name: String) -> String:
	if trigger == null or trigger.line.is_empty():
		return ""
	return "[b]%s:[/b] \"%s\"" % [foe_name, trigger.line]


## The whole pop-up as plain text, in its one layout: the name, a blank line, the complete effect, a blank line, the dialogue.
static func layout_text(trigger: EncounterScripts.Trigger, foe_name: String) -> String:
	var parts: PackedStringArray = [trigger.name]
	var effect: String = describe(trigger, foe_name)
	if not effect.is_empty():
		parts.append(effect)
	if not trigger.line.is_empty():
		parts.append("%s: \"%s\"" % [foe_name, trigger.line])
	return "

".join(parts)


## What the event does, in plain words: the banner line ("Vellum gains a Contract.") and, when it says more, the rule text without its
## "At half health" lead-in.
static func describe(trigger: EncounterScripts.Trigger, _foe_name: String = "") -> String:
	var what: String = trigger.banner if not trigger.banner.is_empty() and trigger.banner != trigger.name else ""
	var rule: String = trigger.text
	var colon: int = rule.find(": ")
	if colon > 0 and colon < 60:
		rule = rule.substr(colon + 2)
	rule = rule.strip_edges()
	if not rule.is_empty():
		rule = rule[0].to_upper() + rule.substr(1)
	if what.is_empty():
		return rule
	if rule.is_empty() or rule.to_lower().trim_suffix(".") == what.to_lower().trim_suffix("."):
		return what
	# Fable Nov 21 (Part 5.7): the complete effect, said once. When one sentence already holds everything the other says it stands
	# alone (the two used to be stacked, and often said the same thing twice); when each adds something, both are shown.
	if _covers(what, rule, 0.85):
		return what
	if _covers(rule, what, 0.7):
		return rule
	return "%s\n%s" % [what, rule]


## True when at least `share` of the telling words of `other` (words of four letters or more, and every number) are also in `text`.
static func _covers(text: String, other: String, share: float) -> bool:
	var have: Dictionary = {}
	for word: String in _telling_words(text):
		have[word] = true
	var wanted: PackedStringArray = _telling_words(other)
	if wanted.is_empty():
		return true
	var found: int = 0
	for word: String in wanted:
		if have.has(word):
			found += 1
		elif _has_digit(word):
			return false  # a number the other sentence gives and this one does not: it is not covered
	return float(found) / float(wanted.size()) >= share


static func _has_digit(word: String) -> bool:
	for index: int in range(word.length()):
		if word[index] >= "0" and word[index] <= "9":
			return true
	return false


static func _telling_words(text: String) -> PackedStringArray:
	var result: PackedStringArray = []
	for raw: String in text.to_lower().split(" ", false):
		var word: String = raw.strip_edges().trim_prefix("(").trim_suffix(".").trim_suffix(",").trim_suffix(":").trim_suffix(")").trim_suffix(".")
		if _has_digit(word) or word.length() >= 4:
			result.append(word)
	return result


func is_waiting() -> bool:
	return _waiting


## Closes a waiting pop-up (a click, Space, Enter or the pad's A).
func close() -> void:
	if not _waiting:
		return
	_waiting = false
	Audio.sfx(&"ui_select")
	closed.emit()


func _on_dim_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		close()


func _unhandled_input(event: InputEvent) -> void:
	if _waiting and (event.is_action_pressed(&"battle_advance") or UiInput.is_confirm(event)):  # Dec 30 (Part E): E too
		get_viewport().set_input_as_handled()
		close()


func is_showing() -> bool:
	return _panel != null and _panel.modulate.a > 0.01


## The warning the turn before a timed event (does not hold up the battle).
func warn(text: String) -> void:
	_warning.text = text
	_warning.modulate.a = 1.0
	var tween: Tween = create_tween()
	tween.tween_interval(2.6)
	tween.tween_property(_warning, "modulate:a", 0.0, 0.5)


## Fable pass Nov 1: drops a pending "Next turn" warning (the fight ended first).
func clear_warning() -> void:
	_warning.modulate.a = 0.0


func warning_text() -> String:
	return _warning.text if _warning.modulate.a > 0.01 else ""
