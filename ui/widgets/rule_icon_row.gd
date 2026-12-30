class_name RuleIconRow
extends Control
## Playtest v0.4.0, Part F: a row of small round icons, one per rule badge (`RuleBadges.Badge`): hover for the full text, click any icon
## (or the row's caption) to open a panel listing every rule in full. The same row sits on the node map, in the dungeon brief and in the
## battle HUD, so the rules of a fight always look the same. Enemy-side rules are red, player-side green, shared rules gold.

signal toggled(open: bool)

const ICON_PX: float = 34.0
const GAP: float = 6.0

var badges: Array[RuleBadges.Badge] = []
var caption_text: String = ""
var _panel: PanelContainer
var _row: BoxContainer
## Overnight Nov 19 (Part 1.4): one readable line per rule (icon + name + text) instead of a row of icons - the battle HUD's list.
var lines_mode: bool = false
const LINE_WIDTH: float = 300.0
const LINE_CHARS: int = 120
var _caption: Label
## Fable Nov 21 castle (Part 5.1), the battle's rules panel: `max_height` > 0 caps the list - the fight's own rules then scroll inside
## the panel (its own scroll bar), so the list never grows over the items or the player's plate. `fold_run` folds what the RUN brought
## (boons, curses, the leaders' help: `RUN_KINDS`) into one line under the list, "Run effects: 3 allies, 4 boons, 1 curse"; hovering,
## clicking or focusing that line (or the Rules key / button) opens the full list beside the panel.
var max_height: float = 0.0
var fold_run: bool = false
const RUN_KINDS: Array[String] = ["ally", "boon", "curse"]
const RUN_LINE_HEIGHT: float = 34.0
const RUN_PANEL_MAX_HEIGHT: float = 430.0
var _run_badges: Array[RuleBadges.Badge] = []
var _run_button: Button
var _run_panel: PanelContainer
var _run_pinned: bool = false


## Dec 30 (Part D): the battle's list shows at most MAX_LINES rules, the fight's own first (`fight_first`). The zone's effects
## fold into one line ("The Gainlands' effects (2)", hover or focus for both), the rest go behind "+N more" (click, hover or
## focus opens the full list, which scrolls to its last line), and the words are the size of a normal tooltip
## (Settings.tooltip_font, so the text-size setting applies).
const MAX_LINES: int = 3
const ZONE_KINDS: Array[String] = ["zone_buff", "zone_debuff", "capital"]
const OWN_KINDS: Array[String] = ["scripted", "encounter"]
const FIGHT_LINE_CHARS: int = 90
var fold_fight: bool = false
var zone_title: String = ""
var _zone_badges: Array[RuleBadges.Badge] = []
var _more_badges: Array[RuleBadges.Badge] = []
var _zone_button: Button
var _more_button: Button
var _zone_panel: PanelContainer
var _more_pinned: bool = false


## The battle HUD's panel: at most three rules of the fight (its own first), the zone's effects in one line, "+N more" for the
## rest, the run's effects in one line; `height_limit` tall at most (the lines scroll inside it when they need more).
static func make_battle(rule_badges: Array[RuleBadges.Badge], height_limit: float, caption: String = "Rules of this fight", zone_name: String = "") -> RuleIconRow:
	var row: RuleIconRow = RuleIconRow.new()
	row.name = "RuleIconRow"
	row.badges = rule_badges
	row.caption_text = caption
	row.lines_mode = true
	row.max_height = height_limit
	row.fold_run = true
	row.fold_fight = true
	row.zone_title = zone_name
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row._build(false)
	return row


## The boss's or the fight's own rules first, each group in its own order: the boss's current phase, its other rules, its
## scripted events already seen, then the dungeon's rules, and last the "Hidden trait ?" chip (it says nothing yet).
static func fight_first(listed: Array[RuleBadges.Badge]) -> Array[RuleBadges.Badge]:
	var result: Array[RuleBadges.Badge] = []
	for rank: int in range(5):
		for badge: RuleBadges.Badge in listed:
			if fight_rank(badge) == rank:
				result.append(badge)
	return result


## The lists open beside the panel right now (the zone's, the run's, the full list), as screen rectangles.
func open_panel_rects() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for panel: Control in [_zone_panel, _run_panel, _panel]:
		if panel != null and is_instance_valid(panel) and panel.is_visible_in_tree():
			result.append(panel.get_global_rect())
	return result


## The full list's order: in a battle the fight's own rules first (as the three lines), then the zone's, then the run's.
func full_order() -> Array[RuleBadges.Badge]:
	if not fold_fight:
		return badges
	var result: Array[RuleBadges.Badge] = []
	result.append_array(_shown_badges)
	result.append_array(_more_badges)
	result.append_array(_zone_badges)
	result.append_array(_run_badges)
	return result


static func fight_rank(badge: RuleBadges.Badge) -> int:
	if badge.hidden:
		return 4
	if badge.kind == "encounter":
		return 0 if badge.name.begins_with("Phase ") else 1
	if badge.kind == "scripted":
		return 2
	return 3


## "The Gainlands' effects (2)" / "The Capital's effects (4)" / "Zone effects (2)".
static func zone_caption(title: String, count: int) -> String:
	if title.strip_edges().is_empty():
		return "Zone effects (%d)" % count
	return "%s%s effects (%d)" % [title, "'" if title.ends_with("s") else "'s", count]


func line_font() -> int:
	return Settings.tooltip_font(20) if fold_fight else 15


## What the list shows as its own lines / folds into the zone line / hides behind "+N more" (for tests).
func shown_badges() -> Array[RuleBadges.Badge]:
	return _shown_badges


func zone_badges() -> Array[RuleBadges.Badge]:
	return _zone_badges


func more_badges() -> Array[RuleBadges.Badge]:
	return _more_badges


var _shown_badges: Array[RuleBadges.Badge] = []


## "Run effects: 3 allies, 4 boons, 1 curse" ("" when the run brought nothing).
static func run_summary(rule_badges: Array[RuleBadges.Badge]) -> String:
	var counts: Dictionary = {"ally": 0, "boon": 0, "curse": 0}
	for badge: RuleBadges.Badge in rule_badges:
		if counts.has(badge.kind):
			counts[badge.kind] = int(counts[badge.kind]) + 1
	var parts: PackedStringArray = []
	for pair: Array in [["ally", "ally", "allies"], ["boon", "boon", "boons"], ["curse", "curse", "curses"]]:
		var count: int = int(counts[pair[0]])
		if count > 0:
			parts.append("%d %s" % [count, pair[1] if count == 1 else pair[2]])
	return "" if parts.is_empty() else "Run effects: %s" % ", ".join(parts)


static func make(rule_badges: Array[RuleBadges.Badge], caption: String = "Rules", compact: bool = false, as_lines: bool = false, height_limit: float = 0.0, fold: bool = false) -> RuleIconRow:
	var row: RuleIconRow = RuleIconRow.new()
	row.name = "RuleIconRow"
	row.badges = rule_badges
	row.caption_text = caption
	row.lines_mode = as_lines
	row.max_height = height_limit
	row.fold_run = fold
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row._build(compact)
	return row


## The height of the list in lines mode (for stacking panels under it).
func lines_height() -> float:
	if _row == null:
		return 0.0
	return _row.get_parent().get_combined_minimum_size().y if _row.get_parent() is Control else ICON_PX


func _build(compact: bool) -> void:
	var column: VBoxContainer = UIKit.vbox(2)
	column.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(column)
	if not compact and not caption_text.is_empty():
		_caption = UIKit.label(caption_text, &"", 15, UIStyle.MUTED)
		_caption.mouse_filter = Control.MOUSE_FILTER_STOP
		_caption.tooltip_text = "Click for the full rules."
		_caption.gui_input.connect(_on_caption_input)
		column.add_child(_caption)
	if lines_mode:
		_row = VBoxContainer.new()
		_row.add_theme_constant_override("separation", 4)
		_row.mouse_filter = Control.MOUSE_FILTER_PASS
		var listed: Array[RuleBadges.Badge] = []
		_run_badges = []
		_zone_badges = []
		_more_badges = []
		for badge: RuleBadges.Badge in badges:
			if fold_run and RUN_KINDS.has(badge.kind):
				_run_badges.append(badge)
			elif fold_fight and ZONE_KINDS.has(badge.kind):
				_zone_badges.append(badge)
			else:
				listed.append(badge)
		if fold_fight:
			listed = fight_first(listed)
			if listed.size() > MAX_LINES:
				_more_badges = listed.slice(MAX_LINES)
				listed = listed.slice(0, MAX_LINES)
		_shown_badges = listed
		for badge: RuleBadges.Badge in listed:
			_row.add_child(_line(badge))
		var head: float = 0.0 if compact or caption_text.is_empty() else 20.0
		var list_tall: float = 0.0
		var grow: float = float(line_font()) / 15.0
		var cut: int = FIGHT_LINE_CHARS if fold_fight else LINE_CHARS
		for badge: RuleBadges.Badge in listed:
			var chars: int = mini(badge.text.length(), cut) + badge.name.length() + 2
			list_tall += maxf(ICON_PX + 8.0, ceilf(float(chars) * 7.4 * grow / LINE_WIDTH) * 19.0 * grow) + 4.0
		var fold_line: float = maxf(RUN_LINE_HEIGHT, float(line_font()) + 16.0) + 4.0
		var foot: float = fold_line if not _run_badges.is_empty() else 0.0
		foot += fold_line if not _zone_badges.is_empty() else 0.0
		foot += fold_line if not _more_badges.is_empty() else 0.0
		var width: float = LINE_WIDTH + ICON_PX + 16.0
		var room: float = max_height - head - foot
		if max_height > 0.0 and list_tall > room:
			# The list is longer than its room: it scrolls inside the panel (its own bar), the panel keeps its height.
			var scroll: ScrollContainer = ScrollContainer.new()
			scroll.name = "RuleScroll"
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
			scroll.custom_minimum_size = Vector2(width + 14.0, maxf(room, ICON_PX + 12.0))
			scroll.mouse_filter = Control.MOUSE_FILTER_PASS
			scroll.add_child(_row)
			column.add_child(scroll)
			list_tall = maxf(room, ICON_PX + 12.0)
			width += 14.0
		else:
			column.add_child(_row)
		if not _zone_badges.is_empty():
			column.add_child(_zone_line())
		if not _more_badges.is_empty():
			column.add_child(_more_line())
		if not _run_badges.is_empty():
			column.add_child(_run_line())
		custom_minimum_size = Vector2(width, head + list_tall + foot)
		return
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", int(GAP))
	_row.mouse_filter = Control.MOUSE_FILTER_PASS
	column.add_child(_row)
	for badge: RuleBadges.Badge in badges:
		_row.add_child(_icon(badge))
	custom_minimum_size = Vector2(float(badges.size()) * (ICON_PX + GAP), ICON_PX + (0.0 if compact else 20.0))


## One rule as a line: its icon (hover for the full text, click for the list) and "Name: text" beside it, wrapped.
func _line(badge: RuleBadges.Badge) -> HBoxContainer:
	var line: HBoxContainer = HBoxContainer.new()
	line.name = "Line_%s" % badge.name.replace(" ", "_")
	line.add_theme_constant_override("separation", 6)
	line.mouse_filter = Control.MOUSE_FILTER_PASS
	var button: Control = _icon(badge)
	button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	line.add_child(button)
	var words: String = badge.text.replace("\n", " ")
	var cut: int = FIGHT_LINE_CHARS if fold_fight else LINE_CHARS
	if words.length() > cut:
		words = words.substr(0, cut - 3).strip_edges() + "..."
	var text: RichTextLabel = UIKit.rich("[color=#%s][b]%s[/b][/color]  %s" % [badge.color().lightened(0.2).to_html(false), badge.name, words], line_font())
	text.name = "Text"
	text.custom_minimum_size = Vector2(LINE_WIDTH, 0)
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text.add_theme_color_override("default_color", UIStyle.PARCHMENT)
	text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
	text.add_theme_constant_override("outline_size", 5)
	# Dec 4 (Part C7): pointing at a rule's words shows what it does, like its icon (a long rule is cut short in the line)
	text.mouse_filter = Control.MOUSE_FILTER_PASS
	HoverTip.attach_dynamic(text, badge.name, func() -> String: return badge.tooltip(), badge.color())
	line.add_child(text)
	return line


## A fold line of the list: a button (mouse and controller focus) with the look of the "Run effects" line.
func _fold_button(node_name: String, text: String) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.clip_text = true
	button.custom_minimum_size = Vector2(LINE_WIDTH + ICON_PX + 16.0, maxf(RUN_LINE_HEIGHT, float(line_font()) + 16.0))
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", line_font() if fold_fight else 16)
	button.add_theme_color_override("font_color", Color("ffe08a"))
	button.add_theme_stylebox_override("normal", UIStyle.box(Color(0.05, 0.03, 0.09, 0.78), Color(UIStyle.GOLD, 0.55), 1, 8))
	button.add_theme_stylebox_override("hover", UIStyle.box(Color(0.12, 0.08, 0.18, 0.92), UIStyle.GOLD, 2, 8))
	button.add_theme_stylebox_override("pressed", UIStyle.box(Color(0.12, 0.08, 0.18, 0.92), UIStyle.GOLD, 2, 8))
	button.add_theme_stylebox_override("focus", UIStyle.box(Color(0.12, 0.08, 0.18, 0.92), UIStyle.GOLD, 3, 8))
	return button


## Dec 30 (Part D): the zone's effects in one line; hovering or focusing it lists them beside the panel.
func _zone_line() -> Button:
	_zone_button = _fold_button("ZoneEffects", zone_caption(zone_title, _zone_badges.size()))
	_zone_button.mouse_entered.connect(func() -> void: _show_zone_panel(true))
	_zone_button.mouse_exited.connect(func() -> void: _show_zone_panel(false))
	_zone_button.focus_entered.connect(func() -> void: _show_zone_panel(true))
	_zone_button.focus_exited.connect(func() -> void: _show_zone_panel(false))
	return _zone_button


func zone_effects_open() -> bool:
	return _zone_panel != null and is_instance_valid(_zone_panel) and _zone_panel.visible


func _show_zone_panel(shown: bool) -> void:
	if not shown:
		if _zone_panel != null and is_instance_valid(_zone_panel):
			_zone_panel.visible = false
		return
	if _zone_panel == null or not is_instance_valid(_zone_panel):
		_zone_panel = _side_panel("ZoneEffectsPanel", zone_caption(zone_title, _zone_badges.size()), _zone_badges)
	_zone_panel.visible = true


## Dec 30 (Part D): "+N more" - the rules that did not fit the three lines. Hovering or focusing it shows the full list;
## a click keeps it open (to scroll it) until the next click.
func _more_line() -> Button:
	_more_button = _fold_button("MoreRules", "+%d more" % _more_badges.size())
	_more_button.mouse_entered.connect(func() -> void: _peek_full_list(true))
	_more_button.mouse_exited.connect(func() -> void: _peek_full_list(false))
	_more_button.focus_entered.connect(func() -> void: _peek_full_list(true))
	_more_button.focus_exited.connect(func() -> void: _peek_full_list(false))
	_more_button.pressed.connect(press_more)
	return _more_button


func _peek_full_list(inside: bool) -> void:
	if _more_pinned or inside == is_open():
		return
	toggle_panel()


func press_more() -> void:
	_more_pinned = not _more_pinned
	if _more_pinned != is_open():
		toggle_panel()


## The full list scrolled to its last line (the pad's way to the end; tests).
func scroll_full_list_to_end() -> void:
	var scroll: ScrollContainer = _panel.find_child("RulesScroll", true, false) as ScrollContainer if _panel != null and is_instance_valid(_panel) else null
	if scroll != null:
		scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)


## Dec 30 (Part D): a rule that just acted lights up for a moment in the list.
func flash(badge_name: String) -> void:
	var node: Control = _find_badge(badge_name) as Control
	if node == null:
		node = _more_button if _more_button != null and _names(_more_badges).has(badge_name) else (_zone_button if _zone_button != null and _names(_zone_badges).has(badge_name) else (_run_button if _run_button != null and _names(_run_badges).has(badge_name) else null))
	if node == null or not is_inside_tree():
		return
	var lit: Color = Color(1.6, 1.45, 1.0, node.modulate.a)
	var back: Color = node.modulate
	var tween: Tween = node.create_tween()
	tween.tween_property(node, "modulate", lit, 0.15)
	tween.tween_property(node, "modulate", back, 0.6)


static func _names(list: Array[RuleBadges.Badge]) -> PackedStringArray:
	var result: PackedStringArray = []
	for badge: RuleBadges.Badge in list:
		result.append(badge.name)
	return result


## The one line the run's effects fold into: a button (mouse and controller focus) that opens the full list beside the panel.
func _run_line() -> Button:
	_run_button = _fold_button("RunEffects", run_summary(_run_badges))
	_run_button.mouse_entered.connect(func() -> void: _show_run_panel(true))
	_run_button.mouse_exited.connect(func() -> void: _show_run_panel(_run_pinned))
	_run_button.focus_entered.connect(func() -> void: _show_run_panel(true))
	_run_button.focus_exited.connect(func() -> void: _show_run_panel(_run_pinned))
	_run_button.pressed.connect(toggle_run_effects)
	PromptText.bind(_run_button, run_summary(_run_badges) + "  ({dungeon_rules})")
	return _run_button


## The run's effects as the list shows them (for tests).
func run_badges() -> Array[RuleBadges.Badge]:
	return _run_badges


func run_effects_open() -> bool:
	return _run_panel != null and is_instance_valid(_run_panel) and _run_panel.visible


## Click, the Rules key or the controller's Rules button: the full list stays open until toggled again.
func toggle_run_effects() -> void:
	if _run_badges.is_empty():
		return
	_run_pinned = not _run_pinned
	_show_run_panel(_run_pinned)


func _show_run_panel(shown: bool) -> void:
	if not shown:
		if _run_panel != null and is_instance_valid(_run_panel):
			_run_panel.visible = false
		return
	if _run_panel == null or not is_instance_valid(_run_panel):
		_run_panel = _side_panel("RunEffectsPanel", "Run effects", _run_badges)
	_run_panel.visible = true


## A list of rules beside the panel (the run's effects, the zone's): its foot level with the list, never above the screen's top.
func _side_panel(panel_name: String, heading: String, list_badges: Array[RuleBadges.Badge]) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = panel_name
	panel.theme_type_variation = &"DarkPanel"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.z_index = 400
	var column: VBoxContainer = UIKit.vbox(6)
	panel.add_child(column)
	column.add_child(UIKit.label(heading, &"HeadingLabel", 21))
	var list: VBoxContainer = UIKit.vbox(6)
	var tall: float = 0.0
	var grow: float = float(Settings.tooltip_font(20)) / 15.0
	for badge: RuleBadges.Badge in list_badges:
		list.add_child(_full_row(badge))
		tall += 30.0 * grow + ceilf(float(badge.text.length() + 12) * 7.2 * grow / 290.0) * 19.0 * grow
	if tall > RUN_PANEL_MAX_HEIGHT:
		var scroll: ScrollContainer = ScrollContainer.new()
		scroll.name = "RunScroll"
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.custom_minimum_size = Vector2(346, RUN_PANEL_MAX_HEIGHT)
		scroll.add_child(list)
		column.add_child(scroll)
	else:
		column.add_child(list)
	add_child(panel)
	panel.reset_size()
	var panel_tall: float = panel.get_combined_minimum_size().y
	var top: float = minf(0.0, custom_minimum_size.y - panel_tall)
	panel.position = Vector2(custom_minimum_size.x + 12.0, maxf(top, 12.0 - global_position.y))
	return panel


func _unhandled_input(event: InputEvent) -> void:
	if fold_run and not _run_badges.is_empty() and is_visible_in_tree() and event.is_action_pressed(&"dungeon_rules"):
		toggle_run_effects()
		get_viewport().set_input_as_handled()


func _find_badge(badge_name: String) -> Node:
	return _row.find_child("Badge_%s" % badge_name.replace(" ", "_"), true, false) if _row != null else null


## Overnight Nov 10-11 (Part 1.5): a few words right after one badge's icon, inside the row ("Setting Up - attacks start Turn 3"); "" removes
## them. The icon keeps its tooltip and click.
func set_note(badge_name: String, text: String) -> void:
	if _row == null:
		return
	var node_name: String = "Note_%s" % badge_name.replace(" ", "_")
	var note: Label = _row.find_child(node_name, true, false) as Label
	if text.is_empty():
		if note != null:
			note.queue_free()
		return
	if note == null:
		var button: Node = _find_badge(badge_name)
		if button == null:
			return
		note = UIKit.label(text, &"", 15, Color("ffe08a"))
		note.name = node_name
		note.mouse_filter = Control.MOUSE_FILTER_IGNORE
		note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		note.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		note.add_theme_constant_override("outline_size", 5)
		if lines_mode:
			# In the list the words go under the rule's own text.
			var text_box: Node = button.get_parent().get_node_or_null("Text")
			note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			note.custom_minimum_size = Vector2(LINE_WIDTH, 0)
			var holder: VBoxContainer = VBoxContainer.new()
			holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if text_box != null:
				var parent: Node = text_box.get_parent()
				var at: int = text_box.get_index()
				parent.remove_child(text_box)
				holder.add_child(text_box)
				parent.add_child(holder)
				parent.move_child(holder, at)
			else:
				button.get_parent().add_child(holder)
			holder.add_child(note)
		else:
			_row.add_child(note)
			_row.move_child(note, button.get_index() + 1)
	note.text = text


## The words beside a badge ("" when none) - for tests.
func note_text(badge_name: String) -> String:
	var note: Label = _row.find_child("Note_%s" % badge_name.replace(" ", "_"), true, false) as Label if _row != null else null
	return note.text if note != null and not note.is_queued_for_deletion() else ""


func _icon(badge: RuleBadges.Badge) -> Control:
	var button: Button = Button.new()
	button.name = "Badge_%s" % badge.name.replace(" ", "_")
	button.custom_minimum_size = Vector2(ICON_PX + 8.0, ICON_PX + 8.0)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	var color: Color = badge.color()
	button.add_theme_stylebox_override("normal", UIStyle.box(Color(0.05, 0.03, 0.09, 0.78), Color(color, 0.8), 2, int(ICON_PX * 0.5) + 4))
	button.add_theme_stylebox_override("hover", UIStyle.box(Color(0.12, 0.08, 0.18, 0.92), color, 2, int(ICON_PX * 0.5) + 4))
	button.add_theme_stylebox_override("pressed", UIStyle.box(Color(0.12, 0.08, 0.18, 0.92), color, 3, int(ICON_PX * 0.5) + 4))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var glyph: TextureRect = IconArt.glyph_or(badge.icon, CardIcons.named(badge.icon) if not badge.icon.begins_with("ICON-") else CardIcons.named(RuleBadges.DEFAULT_ICON), color, ICON_PX - 8.0)
	if glyph != null:
		glyph.position = Vector2(8.0, 8.0)
		glyph.size = Vector2(ICON_PX - 8.0, ICON_PX - 8.0)
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(glyph)
	HoverTip.attach_dynamic(button, badge.name, func() -> String:
		return badge.tooltip() + ("\n\nHappened on turn %d." % int(button.get_meta("fired_turn")) if button.has_meta("fired_turn") else ""), color)
	button.pressed.connect(toggle_panel)
	return button


## Overnight Oct 23: a scripted event has happened - its icon dims and gets a tick; the tooltip says when.
func mark_fired(badge_name: String, turn: int) -> void:
	if _row == null:
		return
	for child: Node in _row.find_children("Badge_*", "", true, false):
		if child.name != "Badge_%s" % badge_name.replace(" ", "_") or child.has_meta("fired_turn"):
			continue
		child.set_meta("fired_turn", turn)
		(child as Control).modulate = Color(1, 1, 1, 0.55)
		var tick: Label = UIKit.label("done", &"", 12, Color("ffe08a"))
		tick.position = Vector2(2.0, ICON_PX - 8.0)
		tick.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		tick.add_theme_constant_override("outline_size", 4)
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		child.add_child(tick)


func _on_caption_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		toggle_panel()


func is_open() -> bool:
	return _panel != null and is_instance_valid(_panel) and _panel.visible


## The full list of rules, under the row; click again (or press the row) to close it.
func toggle_panel() -> void:
	if is_open():
		_panel.visible = false
		toggled.emit(false)
		return
	if _panel == null or not is_instance_valid(_panel):
		_panel = PanelContainer.new()
		_panel.name = "RulesPanel"
		_panel.theme_type_variation = &"DarkPanel"
		_panel.custom_minimum_size = Vector2(340, 0)
		_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		_panel.z_index = 40
		var column: VBoxContainer = UIKit.vbox(6)
		_panel.add_child(column)
		column.add_child(UIKit.label(caption_text if not caption_text.is_empty() else "Rules", &"HeadingLabel", 21))
		# Dec 3 sleeves (the soak): a fight with six long rules ran off the bottom of the screen, so the rows scroll inside the
		# panel when the list is taller than the room under the row (`fit_panel`).
		var scroll: ScrollContainer = ScrollKit.list(ScrollContainer.new())
		scroll.name = "RulesScroll"
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		column.add_child(scroll)
		var rows: VBoxContainer = UIKit.vbox(6)
		rows.name = "RulesRows"
		rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(rows)
		for badge: RuleBadges.Badge in full_order():
			rows.add_child(_full_row(badge))
		add_child(_panel)
		_panel.position = Vector2(0.0, size.y + 6.0 if size.y > 0.0 else ICON_PX + 28.0)
		if fold_fight:
			# the battle's list opens beside the panel, from its top (room for many rules; the lines under it stay readable)
			_panel.position = Vector2(custom_minimum_size.x + 12.0, 0.0)
			_panel.z_index = 400
	_panel.visible = true
	fit_panel()
	fit_panel.call_deferred()  # again once the wrapped lines know their width
	toggled.emit(true)


## The open list never reaches below the screen: its rows get the room between the panel's top and the bottom edge, and scroll
## inside it when they need more.
func fit_panel() -> void:
	if _panel == null or not is_instance_valid(_panel) or not is_inside_tree():
		return
	var scroll: ScrollContainer = _panel.find_child("RulesScroll", true, false) as ScrollContainer
	var rows: Control = _panel.find_child("RulesRows", true, false) as Control
	if scroll == null or rows == null:
		return
	var wanted: float = rows.get_combined_minimum_size().y
	# Dec 30 (Part D): room for the widest row and the scroll bar beside it (the larger words ran under the bar)
	scroll.custom_minimum_size.x = rows.get_combined_minimum_size().x + 18.0
	scroll.custom_minimum_size.y = 0.0
	var chrome: float = _panel.get_combined_minimum_size().y  # the frame and the heading, without the rows
	var step: float = maxf(get_global_transform().get_scale().y, 0.01)
	var top: float = get_global_position().y + _panel.position.y * step
	var room: float = (get_viewport_rect().size.y - 10.0 - top) / step - chrome
	scroll.custom_minimum_size.y = minf(wanted, maxf(room, 96.0))
	_panel.reset_size()


func _full_row(badge: RuleBadges.Badge) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	var color: Color = badge.color()
	var glyph: TextureRect = IconArt.glyph_or(badge.icon, CardIcons.named(badge.icon) if not badge.icon.begins_with("ICON-") else CardIcons.named(RuleBadges.DEFAULT_ICON), color, 24.0)
	if glyph != null:
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(glyph)
	var box: VBoxContainer = UIKit.vbox(0)
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	# Dec 30 (Part D): the full list is written at the size of a normal tooltip (it was 15: "tiny" at 1080p)
	var head: Label = UIKit.label(badge.name, &"", Settings.tooltip_font(22), color)
	head.add_theme_font_override("font", UIStyle.font_bold())
	box.add_child(head)
	var body: Label = UIKit.label("%s  (%s)" % [badge.text, badge.side_text().trim_suffix(".")], &"MutedLabel", Settings.tooltip_font(20))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(290, 0)
	box.add_child(body)
	row.add_child(box)
	return row
