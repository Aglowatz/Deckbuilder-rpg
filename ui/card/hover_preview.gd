class_name HoverPreview
extends Control
## A floating zoomed card (with keyword help) that follows the hovered card in menus.

var _card: CardView
var _help: PanelContainer
var _help_box: VBoxContainer
## Dec 5 (Part C): the card this preview is shown for. When it is removed or hidden (a list rebuilt after a click) no
## mouse_exited ever arrives, so the preview checks for itself and never stays up over a card that is gone.
var _shown_for: Control = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 300
	visible = false
	_help = UIKit.panel(&"DarkPanel")
	_help.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_help)
	_help_box = UIKit.vbox(4)
	_help.add_child(_help_box)


## Wires `target` (any Control) so hovering it shows `card` zoomed near it.
func attach(target: Control, card: CardData) -> void:
	target.mouse_entered.connect(func() -> void: show_for(target, card))
	target.mouse_exited.connect(hide_preview)


## `extra`: more [title, body] entries under the keywords (the Deck Station adds "Works well with", overnight Oct 30-31).
## Fable Nov 19 (Part 5.3): a card never seen magnifies as its card back (no name, no rules, no keyword help).
func show_back_for(target: Control, card: CardData) -> void:
	show_for(target, card, [] as Array[Array], true)


func show_for(target: Control, card: CardData, extra: Array[Array] = [], back: bool = false) -> void:
	if UiCover.is_covered(target):
		return  # Dec 6 (Part A): a dialog or pop-up is open over the card: nothing under it reacts to the pointer
	_shown_for = target
	set_process(true)
	if _card != null:
		_card.queue_free()
	_card = CardView.create(card, CardView.Mode.BACK if back else CardView.Mode.FULL)
	_card.set_meta("back", back)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.scale = Vector2(0.92, 0.92)
	add_child(_card)
	for child: Node in _help_box.get_children():
		child.queue_free()
	var entries: Array[Array] = [] as Array[Array] if back else KeywordInfo.entries_for(card)
	entries.append_array(extra)
	_help.visible = not entries.is_empty()
	for entry: Array in entries:
		_help_box.add_child(KeywordInfo.title_row(str(entry[0]), str(entry[2]) if entry.size() > 2 else "", Settings.tooltip_font(21)))
		var body: Label = UIKit.label(str(entry[1]), &"", Settings.tooltip_font(18), UIStyle.PARCHMENT)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.custom_minimum_size = Vector2(260, 0)
		_help_box.add_child(body)
	_help.size = Vector2(280, 10)
	var card_size: Vector2 = CardView.SIZE * 0.92
	var rect: Rect2 = target.get_global_rect()
	var x: float = rect.end.x + 16.0
	if x + card_size.x + 300.0 > 1920.0:
		x = rect.position.x - card_size.x - 16.0 - 300.0
	var y: float = clampf(rect.position.y - 60.0, 10.0, 1070.0 - card_size.y)
	# The card view scales around its centre, so offset by the unscaled origin.
	_card.position = Vector2(x, y) - (CardView.SIZE - card_size) * 0.5
	_help.position = Vector2(x + card_size.x + 12.0, y)
	visible = true


func hide_preview() -> void:
	visible = false
	_shown_for = null
	set_process(false)


func _process(_delta: float) -> void:
	if not visible:
		set_process(false)
	elif _shown_for == null or not is_instance_valid(_shown_for) or not _shown_for.is_visible_in_tree() or UiCover.is_covered(_shown_for):
		hide_preview()  # Dec 6: also when a dialog opens over the card while its preview is up
