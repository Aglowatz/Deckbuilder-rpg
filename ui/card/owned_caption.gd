class_name OwnedCaption
extends RefCounted
## Dec 17 (Part D): "You own 1/3" just below a prize card while it is enlarged (`CardHoverZoom`), for the mouse and for keyboard
## or controller focus alike: the zoom itself shows and hides it, so every screen that calls `attach` beside
## `CardHoverZoom.attach` / `watch` gets the same line. Amber when one more copy could not go in a deck now (`OwnedLabel.is_max`).
## The line is a small dark plate that ignores the mouse and belongs to the card's tile (it leaves with it).

const NODE: String = "OwnedCaption"
const META: StringName = &"owned_card"
const AMBER: Color = Color("f2a93b")
const GAP: float = 6.0
const FONT_SIZE: int = 22
## Tests: fixed numbers instead of the Session's ({"owned": n, "level": n}); empty = the real collection.
static var test_counts: Dictionary = {}


## Marks `target` (the Control that grows) as showing `card`: its enlarged state carries the owned line.
static func attach(target: Control, card: CardData) -> void:
	if target == null or card == null:
		return
	target.set_meta(META, card)


static func has_caption(target: Control) -> bool:
	return target != null and target.has_meta(META)


## The words for `card` now, from the player's collection and level.
static func words_for(card: CardData) -> String:
	return OwnedLabel.text(card, _owned(card), _level())


static func _owned(card: CardData) -> int:
	if not test_counts.is_empty():
		return int(test_counts.get("owned", 0))
	return Session.collection_count(card.id)


static func _level() -> int:
	if not test_counts.is_empty():
		return int(test_counts.get("level", 1))
	return Session.collection_level()


## Called by the zoom when `target` starts to grow.
static func show_for(target: Control) -> void:
	if not has_caption(target) or not is_instance_valid(target):
		return
	var card: CardData = target.get_meta(META) as CardData
	var words: String = words_for(card)
	if words.is_empty():
		return
	var plate: PanelContainer = _plate(target)
	var label: Label = plate.get_node(^"Words") as Label
	label.text = words
	label.add_theme_color_override("font_color", AMBER if OwnedLabel.is_max(card, _owned(card), _level()) else UIStyle.PARCHMENT)
	plate.set_meta(&"max", OwnedLabel.is_max(card, _owned(card), _level()))
	plate.reset_size()
	plate.visible = true
	place(target)


## Called by the zoom when `target` goes back (or is put back at once).
static func hide_for(target: Control) -> void:
	if target == null or not is_instance_valid(target):
		return
	var plate: Control = target.get_node_or_null(NODE) as Control
	if plate != null:
		plate.visible = false


## The line shown under `target` now ("" when none is up): for tests, probes and smokes.
static func shown_text(target: Control) -> String:
	if target == null or not is_instance_valid(target):
		return ""
	var plate: Control = target.get_node_or_null(NODE) as Control
	if plate == null or not plate.visible:
		return ""
	return (plate.get_node(^"Words") as Label).text


## True when the line under `target` is the amber "max" one.
static func shown_max(target: Control) -> bool:
	var plate: Control = target.get_node_or_null(NODE) as Control if target != null and is_instance_valid(target) else null
	return plate != null and plate.visible and bool(plate.get_meta(&"max", false))


static func plate_of(target: Control) -> Control:
	return target.get_node_or_null(NODE) as Control if target != null and is_instance_valid(target) else null


## Keeps the plate just below the card as it is drawn now (the zoom's guard calls this every frame while the card is grown).
## Below the card when there is room on the screen; else just above it; else over its bottom edge.
static func place(target: Control) -> void:
	var plate: Control = plate_of(target)
	if plate == null or not plate.visible:
		return
	var rect: Rect2 = target.get_global_rect()
	var screen: Rect2 = target.get_viewport_rect()
	var size: Vector2 = plate.size
	var x: float = clampf(rect.position.x + (rect.size.x - size.x) * 0.5, screen.position.x + 4.0, maxf(screen.position.x + 4.0, screen.end.x - size.x - 4.0))
	var y: float = rect.end.y + GAP
	if y + size.y > screen.end.y - 2.0:
		y = rect.position.y - size.y - GAP
		if y < screen.position.y + 2.0:
			y = screen.end.y - size.y - 2.0
	plate.global_position = Vector2(x, y)


static func _plate(target: Control) -> PanelContainer:
	var plate: PanelContainer = target.get_node_or_null(NODE) as PanelContainer
	if plate != null:
		return plate
	plate = PanelContainer.new()
	plate.name = NODE
	# its own dark plate, whatever the screen's theme (the Draft Table's has no dark panel: the line was bare text over the deck row)
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(0.07, 0.07, 0.11, 0.94)
	box.border_color = Color(UIStyle.GOLD, 0.7)
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.content_margin_left = 12.0
	box.content_margin_right = 12.0
	box.content_margin_top = 5.0
	box.content_margin_bottom = 5.0
	plate.add_theme_stylebox_override("panel", box)
	plate.top_level = true
	# over everything the enlarged card is over (the rows of cards drawn after it), whatever the tile's own layer
	plate.z_as_relative = false
	plate.z_index = CardHoverZoom.ZOOM_Z + 1
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.visible = false
	var label: Label = UIKit.label("", &"", Settings.tooltip_font(FONT_SIZE), UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	label.name = "Words"
	plate.add_child(label)
	target.add_child(plate, false, Node.INTERNAL_MODE_BACK)
	return plate
