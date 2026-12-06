class_name UiCover
extends RefCounted
## Dec 6 (Part A): "is something open on top of this control?" - the one question every hover effect asks before it shows
## anything (a card growing under the pointer, the floating card preview, the battle's hover box).
##
## The owner's Reps game: the results message ("Play again" / "Leave") came up while the pointer was on a card of the table
## under it; the card grew to its reading size ON TOP of the message (a grown card is drawn at depth 120, the message at 60)
## and hid the Leave button. A message, pop-up or overlay that is open owns the screen: nothing under it reacts to the pointer.
##
## A control is covered when
## - a later sibling of it or of one of its ancestors (so: something drawn after it) is a visible layer that fills the screen
##   and stops the mouse - every dialog, results panel, picker and pop-up of the game is built that way (a full-screen layer
##   with a shade and a panel in the middle), also when the layer sits one or two levels inside a wrapper or a CanvasLayer; or
## - a control that was marked by hand with `mark` (group `GROUP`) is visible and the asked control is not inside it (for a
##   pop-up that does not fill the screen).
## It reads the tree as it is, so a screen needs no code of its own, and it costs nothing until a pointer is on a card.

const GROUP: StringName = &"ui_cover"
## How much of the screen a layer must fill to count as a cover.
const FILLS: float = 0.9
## How far into a wrapper (a plain Control, a CanvasLayer) the search for the layer goes.
const DEPTH: int = 2


## Marks `control` as a cover whatever its size (a small pop-up that must still silence the cards under it).
static func mark(control: Control) -> void:
	if control != null:
		control.add_to_group(GROUP)


## The layer that lies over `target` now, or null.
static func over(target: Control) -> Control:
	if target == null or not is_instance_valid(target) or not target.is_inside_tree():
		return null
	var tree: SceneTree = target.get_tree()
	for node: Node in tree.get_nodes_in_group(GROUP):
		var marked: Control = node as Control
		if marked != null and marked != target and _shown(marked) and not marked.is_ancestor_of(target) and not target.is_ancestor_of(marked):
			return marked
	var screen: Rect2 = target.get_viewport_rect()
	var layer: int = PadFocus._layer_of(target)
	var same_canvas: bool = true  # false once the walk is above the CanvasLayer `target` is drawn on
	var child: Node = target
	var parent: Node = child.get_parent()
	while parent != null:
		var own_index: int = child.get_index()
		for index: int in range(parent.get_child_count()):
			if index == own_index:
				continue
			var found: Control = _cover_in(parent.get_child(index), screen, DEPTH, layer, same_canvas and index > own_index, index > own_index)
			if found != null:
				return found
		if parent is Window and parent != tree.root:
			break  # a window of its own: nothing outside it lies over it
		if child is CanvasLayer:
			same_canvas = false
		child = parent
		parent = child.get_parent()
	return null


static func is_covered(target: Control) -> bool:
	return over(target) != null


static func _shown(control: Control) -> bool:
	return control.is_visible_in_tree() and not control.is_queued_for_deletion()


## `node` itself when it is a cover, or the cover inside it (a wrapper that fills the screen and lets the mouse through, a plain
## Node, a CanvasLayer). `controls`: a Control met here is on the asked control's own canvas and drawn after it. A CanvasLayer
## counts when it is drawn above the asked control's (`layer`; `later`: it comes after it in the tree, which decides a tie).
static func _cover_in(node: Node, screen: Rect2, depth: int, layer: int, controls: bool, later: bool) -> Control:
	if node.is_queued_for_deletion():
		return null
	var control: Control = node as Control
	if control != null:
		if not controls or not control.visible:
			return null
		if control.get_global_rect().intersection(screen).get_area() < screen.get_area() * FILLS:
			return null
		if control.mouse_filter == Control.MOUSE_FILTER_STOP:
			return control
	elif node is CanvasLayer:
		var canvas: CanvasLayer = node as CanvasLayer
		if not canvas.visible or canvas.layer < layer or (canvas.layer == layer and not later):
			return null
		controls = true
	elif node is CanvasItem or node is Node3D or node is Window:
		return null  # the world, a 2D node or another window: not a screen layer
	if depth <= 0:
		return null
	for inner: Node in node.get_children():
		var found: Control = _cover_in(inner, screen, depth - 1, layer, controls, later)
		if found != null:
			return found
	return null
