class_name Bunting
extends RefCounted
## Nov 29 (Part A.1): one rule for every string of flags in the world. A string hangs from one fixed point to another (a pole top, a
## tower, a lamp), sags by the same share of its span everywhere, and carries its pennants on the rope itself at even spacing from end
## to end. Before, each place drew its own: the freed zones' hub bunting was one pole with five loose flags trailing from it, the Cake
## Cathedral's and the Buffet bridge's pennants sagged under a straight rod, and the Capital's restored arches had flags with no string.
##
## Builders call `kit` (a KitMesh) or use `point` / `slots` for their own mesh, and `record` the two ends on the node that carries the
## string, so the bunting probe (`tools/bunting_probe.gd`) can check that both ends of every string meet something solid.

## A node's strings: Array of [from, to] (Vector3, in the node's own space).
const META: StringName = &"bunting_strings"
## The sag at the middle of a string, as a share of its span.
const SAG_RATIO: float = 0.07
## A pennant every this many pennant widths along the rope.
const GAP_RATIO: float = 1.5


## How far the middle of a string from `from` to `to` hangs below the straight line.
static func sag_of(from: Vector3, to: Vector3) -> float:
	return from.distance_to(to) * SAG_RATIO


## The rope at `t` (0 at `from`, 1 at `to`): the straight line less a parabola, so both ends sit exactly on their fixings.
static func point(from: Vector3, to: Vector3, t: float, sag: float = -1.0) -> Vector3:
	var drop: float = sag_of(from, to) if sag < 0.0 else sag
	return from.lerp(to, t) - Vector3(0.0, drop * 4.0 * t * (1.0 - t), 0.0)


## The rope as a polyline of `segments` pieces (at least 2), first point `from`, last point `to`.
static func rope(from: Vector3, to: Vector3, segments: int = 12, sag: float = -1.0) -> PackedVector3Array:
	var points: PackedVector3Array = PackedVector3Array()
	var count: int = maxi(2, segments)
	for index: int in range(count + 1):
		points.append(point(from, to, float(index) / float(count), sag))
	return points


## How many pennants `width` wide a string carries.
static func count(from: Vector3, to: Vector3, width: float) -> int:
	return maxi(1, roundi(from.distance_to(to) / maxf(0.05, width * GAP_RATIO)))


## Where the pennants hang: evenly from end to end, each centred on the rope. [{"at": Vector3 on the rope, "along": the rope's
## direction there (unit)}].
static func slots(from: Vector3, to: Vector3, width: float, sag: float = -1.0) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var total: int = count(from, to, width)
	for index: int in range(total):
		var t: float = (float(index) + 0.5) / float(total)
		var along: Vector3 = point(from, to, minf(1.0, t + 0.01), sag) - point(from, to, maxf(0.0, t - 0.01), sag)
		result.append({"at": point(from, to, t, sag), "along": along.normalized() if along.length() > 0.0001 else Vector3.RIGHT})
	return result


## The three corners of the pennant at a slot: its top edge lies along the rope, its tip hangs `drop` below.
static func pennant(slot: Dictionary, width: float, drop: float) -> Array[Vector3]:
	var at: Vector3 = slot["at"] as Vector3
	var half: Vector3 = (slot["along"] as Vector3) * width * 0.5
	return [at - half, at + half, at - Vector3(0.0, drop, 0.0)]


## Draws a whole string into a KitMesh: the sagging rope in `rope_slot` and a pennant per slot, the cloth slots in turn (seen from
## both sides). `width` and `drop` are a pennant's size.
static func kit(line: KitMesh, rope_slot: String, cloth_slots: Array[String], from: Vector3, to: Vector3, width: float, drop: float, rope_radius: float = 0.035, sag: float = -1.0) -> void:
	var segments: int = clampi(int(from.distance_to(to) / 0.5), 6, 40)
	var points: PackedVector3Array = rope(from, to, segments, sag)
	for index: int in range(points.size() - 1):
		line.tube(rope_slot, points[index], points[index + 1], rope_radius, 4, false)
	var number: int = 0
	for slot: Dictionary in slots(from, to, width, sag):
		var corners: Array[Vector3] = pennant(slot, width, drop)
		var facing: Vector3 = Vector3.UP.cross(slot["along"] as Vector3).normalized()
		if facing.length() < 0.5:
			facing = Vector3.BACK
		var cloth: String = cloth_slots[number % cloth_slots.size()]
		line.tri(cloth, [corners[0], corners[1], corners[2]], facing)
		line.tri(cloth, [corners[1], corners[0], corners[2]], -facing)
		number += 1


## Notes a string's two ends (in `node`'s own space) on the node that carries it.
static func record(node: Node, from: Vector3, to: Vector3) -> void:
	var strings: Array = node.get_meta(META, []) as Array
	strings.append([from, to])
	node.set_meta(META, strings)


## Every recorded string under `root`: [{"node": Node3D, "from": Vector3, "to": Vector3}] in world space.
static func strings_under(root: Node) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	_collect(root, found)
	return found


static func _collect(node: Node, found: Array[Dictionary]) -> void:
	if node is Node3D and node.has_meta(META):
		var frame: Transform3D = (node as Node3D).global_transform if node.is_inside_tree() else (node as Node3D).transform
		for pair: Variant in node.get_meta(META) as Array:
			found.append({"node": node, "from": frame * ((pair as Array)[0] as Vector3), "to": frame * ((pair as Array)[1] as Vector3)})
	for child: Node in node.get_children():
		_collect(child, found)
