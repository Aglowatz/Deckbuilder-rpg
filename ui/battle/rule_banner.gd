class_name RuleBanner
extends Control
## Dec 30 (Part D): a rule of the fight just acted (GameEvent.Type.RULE_FIRED): a short banner near the top of the board names it
## and says what it does. It never blocks the game (the mouse passes through it, nothing waits on it) and banners queue, one at a
## time. Shown at every battle speed: at a faster speed it holds for less (HOLD_SECONDS divided by the speed, never under
## MIN_HOLD), and a rule that fires again (every turn) holds for REPEAT_HOLD. A boss's scripted events keep their own pop-up
## (ScriptEventBanner), which the player closes.

const HOLD_SECONDS: float = 2.5
const REPEAT_HOLD: float = 1.4
const MIN_HOLD: float = 1.0
const FADE: float = 0.2
const WIDTH: float = 760.0
const TOP: float = 84.0
## No more than this many wait: a burst (four rules at one turn start) never runs on into the next turn.
const MAX_QUEUE: int = 4

var _queue: Array[Dictionary] = []
var _panel: PanelContainer
var _title: Label
var _body: Label
var _busy: bool = false
var _seen: Dictionary = {}
## Every banner shown in this duel, in order (for tests and the log): [title, text].
var shown: Array[Array] = []


func _ready() -> void:
	name = "RuleBanner"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(self)
	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.theme_type_variation = &"DarkPanel"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.custom_minimum_size = Vector2(WIDTH, 0)
	_panel.position = Vector2((1920.0 - WIDTH) * 0.5, TOP)
	_panel.modulate.a = 0.0
	_panel.visible = false
	add_child(_panel)
	var column: VBoxContainer = UIKit.vbox(2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(column)
	_title = UIKit.label("", &"", Settings.tooltip_font(24), UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_title.name = "RuleName"
	_title.add_theme_font_override("font", UIStyle.font_bold())
	column.add_child(_title)
	_body = UIKit.label("", &"", Settings.tooltip_font(20), UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	_body.name = "RuleText"
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(WIDTH - 48.0, 0)
	column.add_child(_body)


## How long a banner stays at `speed` (the battle speed multiplier).
static func hold_for(speed: float, repeat: bool) -> float:
	return maxf(MIN_HOLD, (REPEAT_HOLD if repeat else HOLD_SECONDS) / maxf(speed, 1.0))


## Queues a banner. `speed` is the battle speed multiplier.
func push(title: String, text: String, color: Color, speed: float = 1.0) -> void:
	if _queue.size() >= MAX_QUEUE:
		return
	_queue.append({"title": title, "text": text, "color": color, "speed": speed})
	if not _busy and is_inside_tree():
		_next()


func queued() -> int:
	return _queue.size()


func is_showing() -> bool:
	return _busy


func current_title() -> String:
	return _title.text if _busy else ""


func panel_rect() -> Rect2:
	return _panel.get_global_rect() if _panel != null and _panel.visible else Rect2()


func _next() -> void:
	if _queue.is_empty():
		_busy = false
		_panel.visible = false
		return
	_busy = true
	var entry: Dictionary = _queue.pop_front() as Dictionary
	var title: String = str(entry["title"])
	var repeat: bool = _seen.has(title)
	_seen[title] = true
	shown.append([title, str(entry["text"])])
	_title.text = title
	_title.add_theme_color_override("font_color", (entry["color"] as Color).lightened(0.2))
	_body.text = str(entry["text"])
	_body.visible = not _body.text.is_empty()
	_panel.reset_size()
	_panel.visible = true
	var tween: Tween = create_tween()
	tween.tween_property(_panel, "modulate:a", 1.0, FADE)
	tween.tween_interval(hold_for(float(entry["speed"]), repeat))
	tween.tween_property(_panel, "modulate:a", 0.0, FADE)
	tween.tween_callback(_next)
