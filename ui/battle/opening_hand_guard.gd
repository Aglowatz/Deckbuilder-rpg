class_name OpeningHandGuard
extends RefCounted
## Dec 17 day (Part B): nothing sits over the Opening-hand box. `covering(screen)` lists everything that draws on top of the box
## (Keep Hand / Mulligan) while it is up: a card, a portrait, a banner, an announcement, a panel. Empty = the box is on top.
## Used by the tests, by `tools/opening_hand_smoke.gd` and by the soak bot at every step.
##
## "On top" is how the engine orders drawing: a higher canvas layer; on the same layer a higher z; at the same z a later place in
## the tree. A thing counts only when it is visible, not faded out, really draws (text, a picture, a panel, a card, a button) and
## its box overlaps the Opening-hand box by more than a sliver.

## Not announcements: the controller's focus ring and cursor ring are drawn over whatever is focused, the box's buttons included.
const IGNORED_NAMES: Array[String] = ["BattlePadRing", "PadFocusRing"]
const IGNORED_LAYERS: Array[int] = [127]
const SLIVER: float = 6.0

## Tools only (`opening_hand_smoke --old-fault`): the box goes back where it was before the fix, so the check can be shown to fail.
static var old_fault: bool = false


static func covering(screen: BattleScreen) -> PackedStringArray:
	var found: PackedStringArray = []
	if screen == null or not is_instance_valid(screen) or not screen.is_inside_tree():
		return found
	var box_node: Control = screen._mulligan_panel
	if box_node == null or not is_instance_valid(box_node) or box_node.is_queued_for_deletion() or box_node.get_child_count() == 0:
		return found
	var panel: Control = box_node.get_child(0) as Control
	var box: Rect2 = (panel.get_global_transform() * Rect2(Vector2.ZERO, panel.size)).grow(-SLIVER)
	var box_key: Array = _order(panel, screen.get_tree().root)
	var order: Dictionary = {"n": 0}
	_walk(screen.get_tree().root, box_node, box, box_key, order, found)
	return found


## One line for a log or a failed check.
static func describe(screen: BattleScreen) -> String:
	return "; ".join(covering(screen))


static func _walk(node: Node, box_node: Node, box: Rect2, box_key: Array, order: Dictionary, found: PackedStringArray) -> void:
	if node == box_node:
		return
	if node is CanvasLayer and (not (node as CanvasLayer).visible or IGNORED_LAYERS.has((node as CanvasLayer).layer)):
		return
	if node is CanvasItem and not (node as CanvasItem).visible:
		return
	if IGNORED_NAMES.has(str(node.name)):
		return
	if node is Control and _draws(node as Control) and _alpha(node as Control) > 0.05:
		var control: Control = node as Control
		var rect: Rect2 = control.get_global_transform() * Rect2(Vector2.ZERO, control.size)
		if rect.intersects(box) and _above(_order(control, node.get_tree().root), box_key):
			found.append("%s (%s) at %s" % [str(control.get_path()).trim_prefix("/root/"), control.get_class(), str(rect.position.round())])
			return  # its children are part of the same thing
	for child: Node in node.get_children():
		_walk(child, box_node, box, box_key, order, found)


## [canvas layer, z, place in the tree] of a control.
static func _order(control: Control, root: Node) -> Array:
	var layer: int = 0
	var z: int = 0
	var relative: bool = true
	var at: Node = control
	while at != null:
		if at is CanvasLayer:
			layer = (at as CanvasLayer).layer
			break
		if at is CanvasItem and relative:
			z += (at as CanvasItem).z_index
			relative = (at as CanvasItem).z_as_relative
		at = at.get_parent()
	return [layer, z, _place(control, root)]


## The node's place in the tree, as a list of child indexes (compares like the drawing order within one z).
static func _place(node: Node, root: Node) -> Array:
	var place: Array = []
	var at: Node = node
	while at != null and at != root:
		place.push_front(at.get_index())
		at = at.get_parent()
	return place


static func _above(key: Array, box_key: Array) -> bool:
	if int(key[0]) != int(box_key[0]):
		return int(key[0]) > int(box_key[0])
	if int(key[1]) != int(box_key[1]):
		return int(key[1]) > int(box_key[1])
	var mine: Array = key[2] as Array
	var theirs: Array = box_key[2] as Array
	for i: int in range(mini(mine.size(), theirs.size())):
		if int(mine[i]) != int(theirs[i]):
			return int(mine[i]) > int(theirs[i])
	return mine.size() > theirs.size()


static func _alpha(control: Control) -> float:
	var alpha: float = 1.0
	var at: Node = control
	while at != null and at is CanvasItem:
		alpha *= (at as CanvasItem).modulate.a
		at = at.get_parent()
	return alpha * control.self_modulate.a


## True for a control that puts something on the screen itself (a bare Control or a container is only a frame for its children).
static func _draws(control: Control) -> bool:
	if control.size.x < 2.0 or control.size.y < 2.0:
		return false
	if control is CardView or control is PortraitView:
		return true
	if control is Label:
		return not (control as Label).text.strip_edges().is_empty()
	if control is RichTextLabel:
		return not (control as RichTextLabel).text.strip_edges().is_empty()
	if control is TextureRect:
		return (control as TextureRect).texture != null
	if control is ColorRect:
		return (control as ColorRect).color.a > 0.05
	return control is Panel or control is PanelContainer or control is NinePatchRect or control is BaseButton
