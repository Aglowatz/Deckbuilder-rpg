class_name DialogueBox
extends Control
## The bottom-of-screen dialogue box: speaker name, typewriter text, advance with E, Space, Enter or a click. When the speaker is an NPC with a portrait
## (`NpcRegistry` / `Portraits`) it works like a visual novel: the portrait stands behind the box on its left (or right) side with the waist tucked behind the
## box's top edge (the portrait is clipped there, so it never reaches the text). A line can start with an expression tag, `[happy] Well met.`, which picks
## `<ID>_HAPPY` (the base portrait when that expression has no image). A speaker with no portrait shows the box exactly as before.

signal finished
## v0.4.2 hotfix: `start` was called while a conversation was still open (the open one is replaced; its `finished` never comes).
signal interrupted

const SCREEN_WIDTH: float = 1920.0
const PLAIN_WIDTH: float = 1100.0
const MIN_HEIGHT: float = 190.0
const BOTTOM: float = 990.0
const MIN_TEXT_HEIGHT: float = 84.0
## UI art kit: the dialogue panel image has a name tab above its top edge; the visible edge sits this far below the control top, and the speaker name plate overlaps the tab.
const ART_EDGE: float = 31.0
const PLATE_POSITION: Vector2 = Vector2(30.0, -10.0)
const PLATE_SIZE: Vector2 = Vector2(300.0, 66.0)

var _portrait: PortraitView
## Overnight Oct 30-31, Part 6: the listener - the previous speaker of a back-and-forth stays on the other side, dimmed, while the new one
## speaks (two conversations started within LISTEN_GAP_MS of each other count as one exchange).
var _listener: PortraitView
## Overnight Oct 30-31 (mid-game critic #8): set by StoryScenePlayer for a scene seen before - Esc then skips the rest of the scene
## (the hint says so). Cleared when the scene ends.
var skip_callback: Callable = Callable()
## Overnight Oct 31 - Nov 1 (the designer's answer 9): true for a FIRST viewing - Esc then asks "Skip this scene? You haven't seen it."
var skip_needs_confirm: bool = false
## When the last conversation closed (ms ticks; 0 = none yet): a scene ignores the E that closed it (Oct 31 - Nov 1).
var closed_msec: int = 0
var _skip_confirm: ConfirmDialog = null
var _last_speaker: Dictionary = {}
## Dec 18 (trailer v2): who the listener portrait shows ("" for none), and the box's own clock in seconds of game time. The clock decides
## what counts as one exchange; it was the wall clock, which a slow frame (or a film made frame by frame) does not follow.
var _listener_id: String = ""
var _clock: float = 0.0
const LISTEN_GAP_MS: int = 700
## Per-letter voice blips: one every BLIP_EVERY letters (not spaces or punctuation), never closer than BLIP_GAP seconds.
const BLIP_EVERY: int = 2
const BLIP_GAP: float = 0.045
var _typed: int = 0
var _letters: int = 0
var _blip_wait: float = 0.0
var _panel: PanelContainer
var _plate: TextureRect
var _art: bool = false
var _speaker: Label
var _text: Label
var _hint: Label
var _lines: Array[String] = []
var _expressions: Array[String] = []
var _index: int = 0
var _tween: Tween
## Fix pass Nov 7 (item 5): every dialogue box, so quest notices can wait while one is open (`QuestNoticeLayer`).
const GROUP: StringName = &"dialogue_boxes"
var active: bool = false
## The NPC whose portrait is up ("" for none).
var npc_id: String = ""
var _portrait_id: String = ""
var _right_side: bool = false


func _ready() -> void:
	add_to_group(GROUP)
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_listener = PortraitView.new()
	_listener.name = "ListenerPortrait"
	_listener.listening = true
	add_child(_listener)
	_portrait = PortraitView.new()
	add_child(_portrait)
	_art = UiArt.has("UI-PANEL-DIALOGUE") and UiArt.has("UI-NAMEPLATE")
	_panel = UIKit.panel(&"DialoguePanel" if _art else &"")
	# Plain top-left anchoring (the Control default): a preset anchor combined with a manually
	# set position/size fights the anchor's own offset math and pushes the panel off-screen.
	add_child(_panel)
	# Fixes Oct 27: a click on the box itself advances it too (the panel stopped the click, so only a click on the world beside it did).
	_panel.gui_input.connect(func(event: InputEvent) -> void:
		var click: InputEventMouseButton = event as InputEventMouseButton
		if active and click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			_panel.accept_event()
			press())
	var column: VBoxContainer = UIKit.vbox(8)
	_panel.add_child(column)
	_speaker = UIKit.label("", &"HeadingLabel", 30)
	_speaker.clip_text = true
	_speaker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if _art:
		_build_plate()
	else:
		column.add_child(_speaker)
	_text = UIKit.label("", &"", 27, UIStyle.PARCHMENT)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_text)
	_hint = UIKit.label("", &"MutedLabel", 18, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_RIGHT)
	PromptText.bind(_hint, "E / Click to continue", &"text", "{confirm} to continue")
	column.add_child(_hint)
	_panel.resized.connect(_anchor_panel)
	_apply_text_scale()
	Settings.text_changed.connect(func() -> void:
		_apply_text_scale()
		_layout())
	_layout()


## The dialogue text size option: the line and the hint grow or shrink; the box is re-measured by `_layout`.
func _apply_text_scale() -> void:
	_text.add_theme_font_size_override("font_size", int(round(27.0 * Settings.dialogue_text_scale())))
	_hint.add_theme_font_size_override("font_size", int(round(18.0 * Settings.dialogue_text_scale())))


## The name plate over the panel tab (UI-NAMEPLATE) holding the speaker label in dark ink.
func _build_plate() -> void:
	_plate = TextureRect.new()
	_plate.texture = UiArt.texture("UI-NAMEPLATE")
	_plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_plate.stretch_mode = TextureRect.STRETCH_SCALE
	_plate.size = PLATE_SIZE
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_plate)
	_speaker.theme_type_variation = &""
	_speaker.add_theme_font_override("font", UIStyle.font_title())
	_speaker.add_theme_font_size_override("font_size", 26)
	_speaker.add_theme_color_override("font_color", Color("2b2233"))
	_speaker.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	_speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speaker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_speaker.position = Vector2(46, 8)
	_speaker.size = Vector2(PLATE_SIZE.x - 92.0, PLATE_SIZE.y - 18.0)
	_plate.add_child(_speaker)


const PLATE_MAX_WIDTH: float = 560.0


func _speaker_width(font_size: int) -> float:
	return UIStyle.font_title().get_string_size(_speaker.text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x * 1.04


## Shrinks the speaker name until it fits the plate.
func _fit_speaker() -> void:
	if not _art:
		return
	# Overnight Nov 4-5, Part 1: long names with titles ("Rip Tearson, Rift Technician") were cut off with "...". The title font draws small
	# capitals a little wider than it measures, so the fit keeps a margin; below 20 px the plate widens instead (up to PLATE_MAX_WIDTH).
	var size_try: int = 26
	_plate.size = PLATE_SIZE
	_speaker.size = Vector2(PLATE_SIZE.x - 92.0, PLATE_SIZE.y - 18.0)
	while size_try > 20 and _speaker_width(size_try) > _speaker.size.x:
		size_try -= 1
	var needed: float = _speaker_width(size_try)
	if needed > _speaker.size.x:
		var width: float = minf(PLATE_MAX_WIDTH, needed + 92.0 + 8.0)
		_plate.size = Vector2(width, PLATE_SIZE.y)
		_speaker.size = Vector2(width - 92.0, PLATE_SIZE.y - 18.0)
		while size_try > 14 and _speaker_width(size_try) > _speaker.size.x:
			size_try -= 1
	_speaker.add_theme_font_size_override("font_size", size_try)
	_plate.visible = _speaker.text.strip_edges() != ""
	# narration: the panel without its name tab, so no empty tab sits over the text
	if _plate.visible:
		_panel.remove_theme_stylebox_override("panel")
	else:
		var untabbed: StyleBoxTexture = UiSkin.dialogue_panel_untabbed()
		if untabbed != null:
			_panel.add_theme_stylebox_override("panel", untabbed)


## The speaker's typing voice (sound pass, Part D).
var _voice: Dictionary = {"event": &"dialogue", "pitch": 1.0}


## Starts a conversation. `speaker` is the name label; `speaker_npc_id` (an NPC ID of `NpcRegistry`) picks the portrait - when it is empty the speaker label is
## looked up in the NPC list. An NPC from the list is shown under its list name; a label that only aliases one (the throwers, a rift technician) keeps its own name.
func start(speaker: String, lines: Array[String], speaker_npc_id: String = "") -> void:
	if active:
		interrupted.emit()
	_lines = []
	_expressions = []
	for line: String in lines:
		var parsed: Array = _split_expression(line)
		_expressions.append(str(parsed[0]))
		_lines.append(Villain.fill(str(parsed[1])))
	_index = 0
	var id: String = speaker_npc_id if not speaker_npc_id.is_empty() else NpcRegistry.resolve_speaker(speaker)
	var entry: NpcRegistry.Entry = NpcRegistry.find(id)
	var texture: Texture2D = null
	npc_id = ""
	_portrait_id = ""
	_right_side = false
	if entry != null:
		# Apparel Part 4: the Rescuer shows her disguise portrait until she is named (RescuerDisguise).
		var shown_portrait: String = RescuerDisguise.portrait_id(entry.portrait_id)
		texture = Portraits.texture_for(shown_portrait)
		if texture != null:
			npc_id = id
			_portrait_id = shown_portrait
			_right_side = entry.side == "right"
			# Batch 12: untagged lines of a portrait that changed for good (Flex after the House of Gains) show that expression
			var default_expression: String = Portraits.default_expression(shown_portrait)
			if not default_expression.is_empty():
				for index: int in range(_expressions.size()):
					if _expressions[index].is_empty():
						_expressions[index] = default_expression
	# Overnight Nov 9-10 (late critic #3): over a painted still the painting is the picture - the speaker's cut-out pasted on top doubled the
	# characters already painted in it (Percival twice, Elowen twice). The name plate stays.
	if texture != null and has_meta("still_backdrop") and is_instance_valid(get_meta("still_backdrop")):
		texture = null
		_portrait_id = ""
	_speaker.text = _plate_text(speaker, entry)
	# Sound pass, Part D: the typed text speaks in this speaker's little voice (DialogueVoice).
	_voice = DialogueVoice.for_speaker(entry.species if entry != null else "", speaker)
	_fit_speaker()
	_layout()
	if not active:
		GameLog.modal_opened("Dialogue")
	GameLog.info("ui", "dialogue %s, %d lines" % [id if not id.is_empty() else speaker, _lines.size()])
	active = true
	visible = true
	_panel.visible = true
	UIKit.pop_in(_panel)
	if texture == null or not _keep_sides():
		_portrait.set_ghost(PortraitView.is_ghost(_portrait_id))  # Dec 16 (Part D1): Agnes Overdue is a ghost in her portrait too
		if texture != null:
			_portrait.present(Portraits.texture_for(_portrait_id, _expressions[0]), _right_side, _panel.position.y + _edge(), _panel.position.x, _panel.position.x + _panel.size.x)
		else:
			_portrait.dismiss()
		_present_listener(texture != null)
	Audio.sfx(&"ui_open", -6.0)
	# The music sits a little lower under text-heavy scenes (MusicManager.DIALOGUE_DUCK_DB).
	Audio.set_dialogue_duck(get_instance_id(), true)
	_show_line()


## The name plate: the list name for an NPC addressed by name (or with no speaker label at all), the label itself otherwise.
func _plate_text(speaker: String, entry: NpcRegistry.Entry) -> String:
	if entry == null:
		return speaker
	if speaker.strip_edges().is_empty() or NpcRegistry.resolve_name(speaker) == entry.id:
		# Fable pass Nov 1: "The Doppelganger" / "Escoffina" as the writer labelled the beat; the registry plate otherwise.
		return SpoilerFree.plate_for(entry.id, speaker, entry.plate_name())
	return speaker


## "[happy] text" -> ["happy", "text"]; a line with no tag -> ["", line].
static func _split_expression(line: String) -> Array:
	if line.begins_with("["):
		var close: int = line.find("]")
		if close > 1:
			var tag: String = line.substr(1, close - 1)
			var valid: bool = true
			for index: int in range(tag.length()):
				var code: int = tag.unicode_at(index)
				if not ((code >= 65 and code <= 90) or (code >= 97 and code <= 122) or code == 95):
					valid = false
			if valid:
				return [tag.to_lower(), line.substr(close + 1).strip_edges(true, false)]
	return ["", line]


## Sizes the box for the conversation: the same box as ever, as tall as the longest line needs (it grows upwards, its bottom edge stays put).
func _layout() -> void:
	var width: float = PLAIN_WIDTH
	var text_width: float = width - _panel_margins().x
	var longest: float = MIN_TEXT_HEIGHT
	var font: Font = _text.get_theme_font(&"font")
	var font_size: int = _text.get_theme_font_size(&"font_size")
	for line: String in _lines:
		var size: Vector2 = font.get_multiline_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, text_width, font_size, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
		longest = maxf(longest, size.y + 4.0)
	_text.custom_minimum_size = Vector2(text_width, longest)
	_panel.custom_minimum_size = Vector2(width, MIN_HEIGHT)
	_panel.size = Vector2(width, MIN_HEIGHT)
	_anchor_panel()


func _panel_margins() -> Vector2:
	var style: StyleBox = _panel.get_theme_stylebox(&"panel")
	return style.get_minimum_size() if style != null else Vector2(56.0, 40.0)


## Keeps the box centred with its bottom edge at BOTTOM, whatever height its content gave it, and the portrait's waist behind its top edge.
func _anchor_panel() -> void:
	_panel.position = Vector2((SCREEN_WIDTH - _panel.size.x) * 0.5, BOTTOM - _panel.size.y)
	if _portrait != null:
		_portrait.follow_panel_top(_panel.position.y + _edge())
	if _plate != null:
		_plate.position = _panel.position + PLATE_POSITION


func _edge() -> float:
	return ART_EDGE if _art else 0.0


func _show_line() -> void:
	_text.text = _lines[_index]
	_text.visible_ratio = 0.0
	_refresh_hint(true)
	if not _portrait_id.is_empty():
		_portrait.set_texture(Portraits.texture_for(_portrait_id, _expressions[_index]))
		_portrait.set_talking(true)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var speed: float = Settings.dialogue_chars_per_second()
	if speed <= 0.0:
		# Instant: the whole line at once.
		_text.visible_ratio = 1.0
		_portrait.set_talking(false)
		return
	var duration: float = maxf(0.4 * 55.0 / speed, float(_lines[_index].length()) / speed)
	_tween = create_tween()
	_tween.tween_property(_text, "visible_ratio", 1.0, duration)
	_tween.tween_callback(_portrait.set_talking.bind(false))
	# Overnight Oct 30-31, Part 6: the voice blips follow the letters as they appear (`_process`) and stop the moment the line is complete.
	_typed = 0
	_letters = 0
	_blip_wait = 0.0


## Fix pass Nov 7 (Part 5, C1 F8): the hint says what E does NOW - finish the line while it types, then continue, and "close" only on the
## very last line.
func _refresh_hint(typing: bool) -> void:
	var last: bool = _index == _lines.size() - 1
	if typing and Settings.dialogue_chars_per_second() > 0.0:
		PromptText.bind(_hint, "E / Click: show the whole line (hold E to speed up)", &"text", "{confirm}: show the whole line")
	else:
		PromptText.bind(_hint, "E / Click to close" if last else "E / Click to continue", &"text", "{confirm} to close" if last else "{confirm} to continue")
	if skip_callback.is_valid():
		_hint.text += "   -   Esc: skip the scene" if skip_needs_confirm else "   -   Esc: skip the scene (seen before)"


var _hint_typing: bool = false


## Overnight Oct 30-31, Part 6: one voice blip every BLIP_EVERY letters typed (a skipped line stays silent).
func _process(delta: float) -> void:
	_clock += delta
	var typing: bool = active and _text.visible_ratio < 1.0
	if active and typing != _hint_typing:
		_hint_typing = typing
		_refresh_hint(typing)
	# Fix pass Nov 7 (Part 5): holding E (or the pad's A) fast-forwards the typewriter.
	if typing and _tween != null and _tween.is_valid():
		_tween.set_speed_scale(4.0 if Input.is_action_pressed(&"interact") else 1.0)
	if not active or _text.visible_ratio >= 1.0:
		return
	_blip_wait -= delta
	var shown: int = int(_text.visible_ratio * float(_text.get_total_character_count()))
	var line: String = _text.text
	while _typed < shown and _typed < line.length():
		var code: int = line.unicode_at(_typed)
		_typed += 1
		if (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or code > 191:
			_letters += 1
			if _letters % BLIP_EVERY == 1 and _blip_wait <= 0.0:
				_blip_wait = BLIP_GAP
				Audio.play(_voice["event"] as StringName, {"pitch_scale": float(_voice["pitch"])})


## Overnight Oct 30-31, Part 6: any key completes the line, then advances (not Esc, the F keys or a modifier alone: those keep their jobs).
static func is_advance_key(event: InputEvent) -> bool:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return false
	var code: Key = key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
	if code == KEY_ESCAPE or (code >= KEY_F1 and code <= KEY_F12) or code in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_CAPSLOCK, KEY_TAB]:
		return false
	return true


func _unhandled_input(event: InputEvent) -> void:
	if not active or is_instance_valid(_skip_confirm):
		return
	var key: InputEventKey = event as InputEventKey
	if skip_callback.is_valid() and key != null and key.pressed and not key.echo and key.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if skip_needs_confirm:
			ask_skip()
		else:
			_skip_now()
		return
	var pressed: bool = UiInput.is_confirm(event) or is_advance_key(event)
	if pressed:
		pass
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		pressed = true
	if not pressed:
		return
	get_viewport().set_input_as_handled()
	press()


## A first viewing: asks before skipping (Skip / Keep watching); the box ignores input while the question is up.
func ask_skip() -> void:
	var host: Node = get_parent() if get_parent() != null else self
	_skip_confirm = ConfirmDialog.ask(host, "Skip this scene?", "You haven't seen it yet.", "Skip", "Keep watching")
	_skip_confirm.confirmed.connect(_skip_now)


func _skip_now() -> void:
	_skip_confirm = null
	if not skip_callback.is_valid():
		return
	var skip: Callable = skip_callback
	skip_callback = Callable()
	skip_needs_confirm = false
	skip.call()


## Closes the conversation at once, as if its last line had been read (`finished` fires).
func close_now() -> void:
	if not active:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_index = _lines.size() - 1
	_text.visible_ratio = 1.0
	press()


## What an advance key or click does: finishes the typewriter, or shows the next line (or closes after the last). A screen that covers the game (a story still) calls this itself for clicks.
func press() -> void:
	if not active:
		return
	if _text.visible_ratio < 1.0:
		if _tween != null and _tween.is_valid():
			_tween.kill()
		_text.visible_ratio = 1.0
		_portrait.set_talking(false)
		return
	_index += 1
	if _index >= _lines.size():
		active = false
		closed_msec = Time.get_ticks_msec()
		GameLog.modal_closed("Dialogue")
		_panel.visible = false
		_portrait.dismiss()
		if not _portrait_id.is_empty():
			_last_speaker = {"id": _portrait_id, "expression": _expressions[_lines.size() - 1], "right": _right_side, "clock": _clock}
		else:
			_last_speaker = {}
		Audio.set_dialogue_duck(get_instance_id(), false)
		get_tree().create_timer(0.2).timeout.connect(_hide_when_idle)
		get_tree().create_timer(float(LISTEN_GAP_MS) / 1000.0).timeout.connect(_end_exchange)
		finished.emit()
		# Fable Nov 12 (Part 2.7, "Old Hob's stuck portrait"): the listener leaves with the box unless the next speaker started in this very
		# call (a scene's next box). It used to stand alone, bright, with no box, for LISTEN_GAP_MS after the last line - after a defeat that
		# was Old Hob over the zone for most of a second, and a screenshot's worth of "stuck".
		_dismiss_idle_listener.call_deferred()
	else:
		Audio.sfx(&"ui_tick", -6.0)
		_show_line()


func _dismiss_idle_listener() -> void:
	if not active and _listener != null:
		_listener.dismiss()
		_listener_id = ""


## The box stays visible just long enough for the portrait's fade-out, unless a new conversation already started.
func _hide_when_idle() -> void:
	if not active:
		visible = false


## The previous speaker becomes the listener when the next conversation starts right after the last one closed and is someone else: it
## stays on the opposite side of the new speaker, dimmed. Anything else sends the listener away.
func _present_listener(speaker_has_portrait: bool) -> void:
	var last: Dictionary = _last_speaker
	_last_speaker = {}
	var recent: bool = _is_recent(last)
	_listener_id = ""
	if not speaker_has_portrait or not recent or str(last["id"]) == _portrait_id:
		_listener.dismiss()
		return
	var texture: Texture2D = Portraits.texture_for(str(last["id"]), str(last["expression"]))
	if texture == null:
		_listener.dismiss()
		return
	_listener.set_ghost(PortraitView.is_ghost(str(last["id"])))
	_listener.present(texture, not _right_side, _panel.position.y + _edge(), _panel.position.x, _panel.position.x + _panel.size.x, false)
	_listener_id = str(last["id"])


func _is_recent(last: Dictionary) -> bool:
	return not last.is_empty() and _clock - float(last.get("clock", -1000.0)) <= float(LISTEN_GAP_MS) / 1000.0


## Dec 18 (trailer v2, "the dialogue portraits overlap"): in a back-and-forth nobody changes sides. Until now every new speaker was shown
## afresh on their own side and the one before was shown afresh opposite, so at each change of speaker both portraits vanished, swapped
## places and faded in through each other. Now the portrait of whoever spoke last stays exactly where it is and only dims; the next
## speaker keeps the place they already have (the listener's), or takes the free side. True when it placed the portraits itself.
func _keep_sides() -> bool:
	var last: Dictionary = _last_speaker
	if not _is_recent(last) or Portraits.texture_for(str(last["id"])) == null:
		return false
	_last_speaker = {}
	var first: Texture2D = Portraits.texture_for(_portrait_id, _expressions[0])
	if str(last["id"]) == _portrait_id:
		# the same speaker goes on in a new box: the portrait stays up, and so does whoever listens
		_portrait.hold(false)
		_portrait.set_texture(first)
		_right_side = _portrait.on_right()
		return true
	# the one who spoke becomes the listener where they stand; the two views trade roles
	var was_listening: bool = _listener.shown and _listener_id == _portrait_id
	var spoke: PortraitView = _portrait
	_portrait = _listener
	_listener = spoke
	_listener.hold(true)
	_listener_id = str(last["id"])
	if was_listening:
		_portrait.hold(false)
		_portrait.set_texture(first)
	else:
		_portrait.listening = false
		_portrait.set_ghost(PortraitView.is_ghost(_portrait_id))
		_portrait.present(first, not _listener.on_right(), _panel.position.y + _edge(), _panel.position.x, _panel.position.x + _panel.size.x)
	_right_side = _portrait.on_right()
	return true


## The exchange is over when no one spoke up within LISTEN_GAP_MS of the last line.
func _end_exchange() -> void:
	if not active:
		_listener.dismiss()
		_listener_id = ""
		_last_speaker = {}


## The listener portrait (tests and the dialogue shots read it).
func listener_view() -> PortraitView:
	return _listener


## Draws the portrait behind `sibling` (the scene's HUD) instead of over it, so a portrait never covers the quest tracker, the gold counter or the buttons.
func stand_behind(sibling: Node) -> void:
	if _portrait == null or sibling == null or sibling.get_parent() == null:
		return
	for view: PortraitView in [_listener, _portrait]:
		view.get_parent().remove_child(view)
		sibling.get_parent().add_child(view)
		sibling.get_parent().move_child(view, sibling.get_index())


func _exit_tree() -> void:
	if active:
		GameLog.modal_closed("Dialogue")
	Audio.set_dialogue_duck(get_instance_id(), false)


## Overnight Nov 2-3, Part 3: the portraits that stand behind the HUD (`stand_behind`) go with the box when it is deleted - not when it only
## leaves the tree: a scene parked for a battle (SceneManager) takes the box out and puts it back, and the portraits must still be there.
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	if _portrait != null and is_instance_valid(_portrait) and _portrait.get_parent() != self:
		_portrait.queue_free()
	if _listener != null and is_instance_valid(_listener) and _listener.get_parent() != self:
		_listener.queue_free()


## Overnight Oct 16 (Block 4e): how many lines `line` wraps to in this box at a dialogue text `scale` (1.0 = default, 1.4 = the largest
## setting). The fit test checks every story line with it.
func wrapped_lines(line: String, scale: float) -> int:
	var font: Font = _text.get_theme_font(&"font")
	var font_size: int = int(round(27.0 * scale))
	var text_width: float = PLAIN_WIDTH - _panel_margins().x
	var size: Vector2 = font.get_multiline_string_size(_split_expression(line)[1] as String, HORIZONTAL_ALIGNMENT_LEFT, text_width, font_size, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
	return maxi(1, int(round(size.y / font.get_height(font_size))))
