class_name MarkerAnchor
extends RefCounted
## Nov 28 (Part A.1): where a marker over a figure belongs - centred over the figure's visible art and just above its top.
##
## The cause of the drifting markers: a talk spot stands where the PLAYER stands to talk (Sous-Chef Tarragon's is 0.9 m to his side, Basil's
## 1 m in front of him, Mirepoix's 1.6 m beside her stall), and every quest mark, interaction gem and name label hung over the spot, not over
## the figure. Now each spot that belongs to a figure knows it (`figure`) and the marker follows the figure's real head:
## - a painted figure (SpriteActor, SpriteStroller): an upright billboard that ignores node scale, so its top is the feet plus the sprite's
##   `head_height()` (the measured figure height, i.e. the top of its visible pixels), or the top of its hat when a hat is on;
## - a 3D model or a prop: the top and centre of the merged bounds of its visible meshes.
## The billboard stays upright from every camera preset, so a point straight above the feet projects over the head from the Low camera to the
## steepest one (the probe checks both).

## Metres between the top of the art and the marker's lower edge.
const GAP: float = 0.12
## Metres a name label rises while an icon (a quest mark, the talk bubble) stands over the head: the icon sits on the head, the name above it.
const ICON_CLEARANCE: float = 0.6
## Metres a visible hat adds to a painted figure's top.
const HAT_ALLOWANCE: float = 0.15


## The world point at the top centre of `figure`'s visible art (Vector3.INF for a missing figure).
static func head(figure: Node3D) -> Vector3:
	if figure == null or not is_instance_valid(figure) or not figure.is_inside_tree():
		return Vector3.INF
	var sprite: WorldSprite = figure.get("sprite") as WorldSprite if ("sprite" in figure) else null
	if sprite != null and is_instance_valid(sprite):
		var feet: Vector3 = _sprite_feet(figure, sprite)
		var top: float = sprite.head_height()
		# a hat adds a small fixed allowance: its card's rectangle comes from a facing's head anchor (or the hero's when a set has none) and
		# read up to two metres high on some facings, so the marker jumped as the figure turned
		if sprite.hat_visible:
			top += HAT_ALLOWANCE
		# the card faces the camera about the vertical: the head's sideways offset on the card runs along the camera's right
		var side: float = sprite.head_offset_x()
		var lens: Camera3D = figure.get_viewport().get_camera_3d() if figure.get_viewport() != null else null
		var shift: Vector3 = Vector3.ZERO
		if lens != null and absf(side) > 0.005:
			var right: Vector3 = lens.global_transform.basis.x
			right.y = 0.0
			if right.length() > 0.01:
				shift = right.normalized() * side
		return Vector3(feet.x, feet.y + top, feet.z) + shift
	# a 3D model: its head measured once and kept as an offset from the figure (meshes hung on it later - a held prop, an effect - and an
	# animated skeleton's bounds made the reading jump between frames by up to two metres)
	if figure.has_meta(META_HEAD):
		return figure.global_transform * (figure.get_meta(META_HEAD) as Vector3)
	var box: AABB = visual_bounds(figure)
	if box.size == Vector3.ZERO:
		return figure.global_position + Vector3(0.0, 1.6, 0.0)
	var centre: Vector3 = box.get_center()
	var top: Vector3 = Vector3(centre.x, box.end.y, centre.z)
	figure.set_meta(META_HEAD, figure.global_transform.affine_inverse() * top)
	return top


const META_HEAD: StringName = &"marker_head_local"


## The ground point under the figure (its feet).
static func feet(figure: Node3D) -> Vector3:
	if figure == null or not is_instance_valid(figure) or not figure.is_inside_tree():
		return Vector3.INF
	var sprite: WorldSprite = figure.get("sprite") as WorldSprite if ("sprite" in figure) else null
	if sprite != null and is_instance_valid(sprite):
		return _sprite_feet(figure, sprite)
	var top: Vector3 = head(figure)
	return Vector3(top.x, figure.global_position.y, top.z)


## A painted figure's feet: a standing actor's own root (its card hops and squashes in an idle flourish - up to two metres for a frame or
## two - and a marker that followed the card jumped with it); a stroller or a wanderer walks its card about a fixed root, so the card's.
static func _sprite_feet(figure: Node3D, sprite: WorldSprite) -> Vector3:
	var at: Vector3 = sprite.global_position
	if figure is SpriteActor:
		at.y = figure.global_position.y
	return at


## The merged world bounds of every visible mesh under `node` (shadow blobs, outlines and markers left out); a zero AABB with none.
static func visual_bounds(node: Node3D) -> AABB:
	var result: AABB = AABB()
	var first: bool = true
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var item: Node = stack.pop_back()
		# meshes only: a bark bubble, a label or a sparkle hung on a figure comes and goes and is not the figure
		var geometry: MeshInstance3D = item as MeshInstance3D
		if geometry != null and geometry.is_visible_in_tree() and not _skipped(geometry):
			var local: AABB = geometry.get_aabb()
			if local.size != Vector3.ZERO:
				var world: AABB = geometry.global_transform * local
				result = world if first else result.merge(world)
				first = false
		for child: Node in item.get_children():
			stack.append(child)
	return result


static func _skipped(geometry: GeometryInstance3D) -> bool:
	if geometry.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
		return true
	var lowered: String = String(geometry.name).to_lower()
	return lowered.contains("shadow") or lowered.contains("blob") or lowered.contains("marker") or lowered.contains("ring") or lowered.contains("glow")


## Spot kinds whose marker stays where the player stands (a door or a road out is marked at the door, Fix pass Nov 7 item 2).
const DOOR_KINDS: Array[String] = ["exit", "main_dungeon", "mini_dungeon", "rift_station", "sign", "plaque"]
## A mesh wider or taller than this is ground, a building or a merged chunk, never the object a spot stands for.
const OBJECT_MAX_EXTENT: float = 7.0
const OBJECT_MAX_HEIGHT: float = 8.0


## Every small visible mesh box under `root` (one pass; figures, markers and effects left out): [AABB].
static func object_boxes(root: Node) -> Array[AABB]:
	var result: Array[AABB] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var item: Node = stack.pop_back()
		if item is SpriteActor or item is SpriteStroller or item is SpriteWanderer or item is TownPlayer or item is QuestMarkerLayer or item is TalkBubbles or item is CanvasLayer:
			continue
		var geometry: GeometryInstance3D = item as GeometryInstance3D
		if geometry != null and geometry.is_visible_in_tree() and not _skipped(geometry) and not (geometry is GPUParticles3D or geometry is CPUParticles3D):
			var local: AABB = geometry.get_aabb()
			if local.size != Vector3.ZERO:
				var world: AABB = geometry.global_transform * local
				if maxf(world.size.x, world.size.z) <= OBJECT_MAX_EXTENT and world.size.y <= OBJECT_MAX_HEIGHT and world.size.y > 0.15:
					result.append(world)
		for child: Node in item.get_children():
			stack.append(child)
	return result


## The top centre of the object standing at `at` (the boxes whose footprint covers the point, within `reach` metres; the tallest wins), or
## Vector3.INF when nothing stands there.
static func object_top(boxes: Array[AABB], at: Vector3, reach: float = 0.6) -> Vector3:
	var best: AABB = AABB()
	var found: bool = false
	for box: AABB in boxes:
		if box.end.y < at.y + 0.3 or box.position.y > at.y + 2.5:
			continue
		if at.x < box.position.x - reach or at.x > box.end.x + reach or at.z < box.position.z - reach or at.z > box.end.z + reach:
			continue
		if not found or box.end.y > best.end.y:
			best = box
			found = true
	if not found:
		return Vector3.INF
	var centre: Vector3 = best.get_center()
	return Vector3(centre.x, best.end.y, centre.z)

