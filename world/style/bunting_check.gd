class_name BuntingCheck
extends RefCounted
## Nov 29 (Part A.1): does each end of a string of flags meet something solid? Used by the bunting probe (`tools/bunting_probe.gd`,
## every area of the game) and by the tests. A string is one recorded with `Bunting.record`.
##
## For an end point, `end_gap` is the distance to the nearest triangle of any visible mesh under `root` that is NOT part of the string
## itself. The string's own geometry (its rope and pennants, which often share a mesh with the pole or the wall they hang from) is told
## apart by where it is: every corner of such a triangle lies in the thin curtain under the rope, between the two ends.

## An end passes when something solid is within this distance of it (a rope tied round a pole's top sits a hand off its axis).
const TOLERANCE: float = 0.3
## The curtain under the rope that counts as the string itself: this far below the straight line and the sagging rope, this thick.
const CURTAIN_DROP: float = 1.2
const CURTAIN_HALF_THICKNESS: float = 0.14
const CURTAIN_END_SLACK: float = 0.07
const SEARCH: float = 0.6


## How far along the rope from an end the fixing may be: a rope often runs INTO a thick post or a tower, so its last stretch is tried too.
const BURIED_REACH: float = 1.0


## The distance from `end` (world space; one of the string's two ends) to the nearest solid triangle; INF when nothing is near. The
## rope's last BURIED_REACH metres are measured as well (a rope that ends inside a fat candy cane crosses its skin on the way in).
static func end_gap(root: Node, from: Vector3, to: Vector3, end: Vector3, all_strings: Array[Dictionary] = []) -> float:
	var best: Array[float] = [INF]
	var strings: Array[Dictionary] = all_strings if not all_strings.is_empty() else ([{"from": from, "to": to}] as Array[Dictionary])
	var span: float = from.distance_to(to)
	var reach: float = minf(BURIED_REACH, span * 0.25)
	var at_from: bool = end.distance_to(from) <= end.distance_to(to)
	var steps: int = maxi(1, int(reach / 0.1))
	for step: int in range(steps + 1):
		var t: float = (reach * float(step) / float(steps)) / maxf(span, 0.001)
		_scan(root, strings, Bunting.point(from, to, t if at_from else 1.0 - t), best)
		if best[0] <= 0.02:
			break
	return best[0]


## Both ends of every string under `root`: [{"node": path, "from", "to", "gap_from", "gap_to", "ok": bool}].
static func check_all(root: Node) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var strings: Array[Dictionary] = Bunting.strings_under(root)
	for string: Dictionary in strings:
		var from: Vector3 = string["from"] as Vector3
		var to: Vector3 = string["to"] as Vector3
		# no string may vouch for another: where several meet (the Capital's fountain), none of their ropes or pennants counts as solid
		var gap_from: float = end_gap(root, from, to, from, strings)
		var gap_to: float = end_gap(root, from, to, to, strings)
		var node: Node = string["node"] as Node
		rows.append({"node": str(root.get_path_to(node)) if root.is_ancestor_of(node) else str(node.name), "from": from, "to": to, "span": from.distance_to(to),
			"gap_from": gap_from, "gap_to": gap_to, "ok": gap_from <= TOLERANCE and gap_to <= TOLERANCE})
	return rows


static func _scan(node: Node, strings: Array[Dictionary], end: Vector3, best: Array[float]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null and (node as MeshInstance3D).is_visible_in_tree():
		var instance: MeshInstance3D = node as MeshInstance3D
		var frame: Transform3D = instance.global_transform if instance.is_inside_tree() else _local_frame(instance)
		var box: AABB = (frame * instance.mesh.get_aabb()).grow(SEARCH)
		if box.has_point(end):
			var faces: PackedVector3Array = instance.mesh.get_faces()
			for index: int in range(0, faces.size() - 2, 3):
				var a: Vector3 = frame * faces[index]
				var b: Vector3 = frame * faces[index + 1]
				var c: Vector3 = frame * faces[index + 2]
				if not AABB(a, Vector3.ZERO).expand(b).expand(c).grow(SEARCH).has_point(end):
					continue
				var cloth: bool = false
				for string: Dictionary in strings:
					var from: Vector3 = string["from"] as Vector3
					var to: Vector3 = string["to"] as Vector3
					if in_curtain(a, from, to) and in_curtain(b, from, to) and in_curtain(c, from, to):
						cloth = true  # a string's own rope or pennant
						break
				if cloth:
					continue
				best[0] = minf(best[0], closest_on_triangle(end, a, b, c).distance_to(end))
	for child: Node in node.get_children():
		_scan(child, strings, end, best)


static func _local_frame(node: Node3D) -> Transform3D:
	var frame: Transform3D = node.transform
	var parent: Node = node.get_parent()
	while parent is Node3D:
		frame = (parent as Node3D).transform * frame
		parent = parent.get_parent()
	return frame


## True when `p` lies in the curtain under the string from `from` to `to` (where its rope and pennants are).
static func in_curtain(p: Vector3, from: Vector3, to: Vector3) -> bool:
	var flat: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z)
	var length: float = flat.length()
	if length < 0.01:
		return false
	var along: Vector3 = flat / length
	var rel: Vector3 = p - from
	var t: float = Vector3(rel.x, 0.0, rel.z).dot(along)
	if t < -CURTAIN_END_SLACK or t > length + CURTAIN_END_SLACK:
		return false
	var side: float = absf(Vector3(rel.x, 0.0, rel.z).dot(Vector3(-along.z, 0.0, along.x)))
	if side > CURTAIN_HALF_THICKNESS:
		return false
	var line_y: float = lerpf(from.y, to.y, clampf(t / length, 0.0, 1.0))
	return p.y <= line_y + CURTAIN_HALF_THICKNESS and p.y >= line_y - Bunting.sag_of(from, to) - CURTAIN_DROP


## The point of triangle abc nearest to `p`.
static func closest_on_triangle(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var ab: Vector3 = b - a
	var ac: Vector3 = c - a
	var ap: Vector3 = p - a
	var d1: float = ab.dot(ap)
	var d2: float = ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return a
	var bp: Vector3 = p - b
	var d3: float = ab.dot(bp)
	var d4: float = ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return b
	var vc: float = d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return a + ab * (d1 / (d1 - d3))
	var cp: Vector3 = p - c
	var d5: float = ab.dot(cp)
	var d6: float = ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return c
	var vb: float = d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return a + ac * (d2 / (d2 - d6))
	var va: float = d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))
	var denom: float = 1.0 / (va + vb + vc)
	return a + ab * (vb * denom) + ac * (vc * denom)
