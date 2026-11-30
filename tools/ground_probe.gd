class_name GroundProbe
extends RefCounted
## Nov 29 night (Part D.1): the ground AS IT IS DRAWN under a spot, for any area of the game. The Buffet's feet check (Nov 29) asked
## its own builder for the terrain triangle; this asks the scene: every upward-facing triangle of every visible mesh is indexed in a
## grid, and `surface_under` returns the highest one inside a height window around the hero's feet. So the same check works in the
## Gainlands' plateaus, the Dump's terraces, the D.N.A.'s streets, the Capital and Crosspath, whatever their builders do.
## Used by the feet probe (`tools/feet_probe.gd`, every walkable metre of every area) and by each walk smoke (while walking).

## Grid cell (m). A triangle is listed in every cell its bounds touch; one that would touch more than BIG_CELLS is kept apart.
const CELL: float = 2.0
const BIG_CELLS: int = 400
## A mesh drawn many times (a MultiMesh) is read when it is this small and this few.
const MAX_PIECE_VERTICES: int = 900
const MAX_PIECES: int = 4000
## A surface counts as ground when it faces up at least this much (the steep face of a bank still does: the hero can stand at its lip; a wall does not).
const MIN_UP: float = 0.2
## Feet within this of the drawn ground pass ("within a few cm"): under it (sunk) or over it (floating).
const TOLERANCE: float = 0.06
## Ground is looked for this close to the walking height first (a low wall's top or a bench 0.5 m up is not ground); when
## nothing is drawn there, the nearest surface as far as BELOW under the feet counts (the hero floats over it).
const NEAR: float = 0.25
const BELOW: float = 2.5
## Subtrees that are never ground: the sky's rig (its cloud shadows are a see-through layer 7 cm over everything).
## Also the haze cards (a fog layer a quarter of a metre up) and Crosspath's pools of lamp light.
const SKIP_NAMES: Array[String] = ["WorldSky", "HazeCards", "GlowPools"]

var _cells: Dictionary = {}
var _big: PackedVector3Array = PackedVector3Array()
var triangles: int = 0
var meshes: int = 0


## Indexes every visible mesh under `root`, leaving out the subtrees in `skip` (the hero, the NPCs: they are not ground).
static func of(root: Node, skip: Array[Node] = []) -> GroundProbe:
	var probe: GroundProbe = GroundProbe.new()
	probe._scan(root, skip)
	return probe


func _scan(node: Node, skip: Array[Node]) -> void:
	if skip.has(node) or SKIP_NAMES.has(str(node.name)):
		return
	if node is Node3D and not (node as Node3D).visible:
		return
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null and not node.has_meta(&"not_ground"):
		_add_faces((node as MeshInstance3D).mesh.get_faces(), (node as MeshInstance3D).global_transform)
	elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null and (node as MultiMeshInstance3D).multimesh.mesh != null:
		# steps, planks and paving stones are often one mesh drawn many times (foliage too: its upright cards are dropped by MIN_UP)
		var many: MultiMesh = (node as MultiMeshInstance3D).multimesh
		var piece: PackedVector3Array = many.mesh.get_faces()
		var count: int = many.visible_instance_count if many.visible_instance_count >= 0 else many.instance_count
		if piece.size() <= MAX_PIECE_VERTICES and count <= MAX_PIECES:
			var base: Transform3D = (node as MultiMeshInstance3D).global_transform
			for index: int in range(count):
				_add_faces(piece, base * many.get_instance_transform(index))
	for child: Node in node.get_children():
		_scan(child, skip)


func _add_faces(faces: PackedVector3Array, frame: Transform3D) -> void:
	if faces.is_empty():
		return
	meshes += 1
	for index: int in range(0, faces.size() - 2, 3):
		var a: Vector3 = frame * faces[index]
		var b: Vector3 = frame * faces[index + 1]
		var c: Vector3 = frame * faces[index + 2]
		var normal: Vector3 = (b - a).cross(c - a)
		var length: float = normal.length()
		if length < 0.0000001 or absf(normal.y) / length < MIN_UP:
			continue
		triangles += 1
		var min_x: int = floori(minf(a.x, minf(b.x, c.x)) / CELL)
		var max_x: int = floori(maxf(a.x, maxf(b.x, c.x)) / CELL)
		var min_z: int = floori(minf(a.z, minf(b.z, c.z)) / CELL)
		var max_z: int = floori(maxf(a.z, maxf(b.z, c.z)) / CELL)
		if (max_x - min_x + 1) * (max_z - min_z + 1) > BIG_CELLS:
			_big.append(a)
			_big.append(b)
			_big.append(c)
			continue
		for cx: int in range(min_x, max_x + 1):
			for cz: int in range(min_z, max_z + 1):
				var key: Vector2i = Vector2i(cx, cz)
				if not _cells.has(key):
					_cells[key] = PackedVector3Array()
				var list: PackedVector3Array = _cells[key]
				list.append(a)
				list.append(b)
				list.append(c)
				_cells[key] = list


## The height of the highest drawn surface under (x, z) between `bottom` and `top`; -INF when there is none.
func surface_under(x: float, z: float, top: float, bottom: float) -> float:
	var best: float = -INF
	var key: Vector2i = Vector2i(floori(x / CELL), floori(z / CELL))
	if _cells.has(key):
		best = _highest(_cells[key] as PackedVector3Array, x, z, top, bottom, best)
	return _highest(_big, x, z, top, bottom, best)


static func _highest(list: PackedVector3Array, x: float, z: float, top: float, bottom: float, best: float) -> float:
	for index: int in range(0, list.size() - 2, 3):
		var a: Vector3 = list[index]
		var b: Vector3 = list[index + 1]
		var c: Vector3 = list[index + 2]
		var denominator: float = (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
		if absf(denominator) < 0.0000001:
			continue
		var wa: float = ((b.z - c.z) * (x - c.x) + (c.x - b.x) * (z - c.z)) / denominator
		var wb: float = ((c.z - a.z) * (x - c.x) + (a.x - c.x) * (z - c.z)) / denominator
		var wc: float = 1.0 - wa - wb
		if wa < -0.0005 or wb < -0.0005 or wc < -0.0005:
			continue
		var y: float = wa * a.y + wb * b.y + wc * c.y
		if y <= top and y >= bottom and y > best:
			best = y
	return best


## How far the feet at `pos` are from the drawn ground: positive = floating over it, negative = sunk under it; NAN when no
## ground is drawn in reach (a floor that is not a mesh). The surface NEAREST the walking height counts: the terrain under a rug or
## a heap of leaves is still the ground, and so is the deck over a ditch.
func gap_at(pos: Vector3) -> float:
	var surface: float = nearest_surface(pos.x, pos.z, pos.y, pos.y + NEAR, pos.y - NEAR)
	if surface == -INF:
		surface = surface_under(pos.x, pos.z, pos.y - NEAR, pos.y - BELOW)
	return NAN if surface == -INF else pos.y - surface


## As `gap_at`, for a body and not a point: the best of the spot itself and four spots `radius` around it. The hero's centre may
## stand on the very edge of a staircase or a terrace; his feet are on drawn ground when any of these is.
func gap_near(pos: Vector3, radius: float = 0.4) -> float:
	var best: float = gap_at(pos)
	for offset: Vector3 in [Vector3(radius, 0, 0), Vector3(-radius, 0, 0), Vector3(0, 0, radius), Vector3(0, 0, -radius)]:
		if not is_nan(best) and absf(best) <= TOLERANCE:
			return best
		var other: float = gap_at(pos + offset)
		if not is_nan(other) and (is_nan(best) or absf(other) < absf(best)):
			best = other
	return best


## The drawn surface under (x, z) nearest to `target`, between `bottom` and `top`; -INF when there is none.
func nearest_surface(x: float, z: float, target: float, top: float, bottom: float) -> float:
	var best: float = -INF
	var key: Vector2i = Vector2i(floori(x / CELL), floori(z / CELL))
	for list: PackedVector3Array in [_cells.get(key, PackedVector3Array()) as PackedVector3Array, _big]:
		for index: int in range(0, list.size() - 2, 3):
			var a: Vector3 = list[index]
			var b: Vector3 = list[index + 1]
			var c: Vector3 = list[index + 2]
			var denominator: float = (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
			if absf(denominator) < 0.0000001:
				continue
			var wa: float = ((b.z - c.z) * (x - c.x) + (c.x - b.x) * (z - c.z)) / denominator
			var wb: float = ((c.z - a.z) * (x - c.x) + (a.x - c.x) * (z - c.z)) / denominator
			var wc: float = 1.0 - wa - wb
			if wa < -0.0005 or wb < -0.0005 or wc < -0.0005:
				continue
			var y: float = wa * a.y + wb * b.y + wc * c.y
			if y <= top and y >= bottom and (best == -INF or absf(y - target) < absf(best - target)):
				best = y
	return best


## True when the hero at `pos` stands on the area's own ground: not on a bridge, a raft or a turntable (floors of their own, often
## drawn with many small pieces), not in water or a pit he falls into, not on the rim. Areas with no such places: always true.
static func plain_ground(scene: Node, pos: Vector3) -> bool:
	if scene is GainlandsScene:
		var gain_surface: GainlandsLayout.Surface = (scene as GainlandsScene).gain.layout.surface_at(pos.x, pos.z)
		return gain_surface == GainlandsLayout.Surface.GROUND or gain_surface == GainlandsLayout.Surface.ISLAND
	if scene is HeapScene:
		var heap: HeapBuilder = (scene as HeapScene).heap
		var heap_surface: HeapLayout.Surface = heap.layout.surface_at(pos.x, pos.z)
		if heap_surface != HeapLayout.Surface.GROUND and heap_surface != HeapLayout.Surface.PEAK and heap_surface != HeapLayout.Surface.ROUGH:
			return false
		return not heap.on_grown_bridge(pos) and heap.layout.bridge_at(pos.x, pos.z) == null
	if scene is BuffetScene:
		var buf: BuffetBuilder = (scene as BuffetScene).buf
		var buf_surface: BuffetLayout.Surface = buf.layout.surface_at(pos.x, pos.z)
		if buf_surface == BuffetLayout.Surface.SOUP or buf_surface == BuffetLayout.Surface.BRIDGE or buf_surface == BuffetLayout.Surface.VOID:
			return false
		return buf.susan_height_at(pos) == -INF and BuffetLayout.edge_distance(pos.x, pos.z) >= 0.4
	return true


## Debug: every mesh with an upward surface over (x, z) between `bottom` and `top`: ["path (class) y=..."].
static func meshes_over(node: Node, x: float, z: float, top: float, bottom: float, out: PackedStringArray, skip: Array[Node] = []) -> void:
	if skip.has(node) or SKIP_NAMES.has(str(node.name)) or (node is Node3D and not (node as Node3D).visible):
		return
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var instance: MeshInstance3D = node as MeshInstance3D
		var frame: Transform3D = instance.global_transform
		var faces: PackedVector3Array = instance.mesh.get_faces()
		var list: PackedVector3Array = PackedVector3Array()
		for index: int in range(0, faces.size() - 2, 3):
			var a: Vector3 = frame * faces[index]
			var b: Vector3 = frame * faces[index + 1]
			var c: Vector3 = frame * faces[index + 2]
			var normal: Vector3 = (b - a).cross(c - a)
			if normal.length() > 0.0000001 and absf(normal.y) / normal.length() >= MIN_UP:
				list.append(a)
				list.append(b)
				list.append(c)
		var y: float = _highest(list, x, z, top, bottom, -INF)
		if y != -INF:
			var material: Material = instance.material_override if instance.material_override != null else instance.get_active_material(0)
			out.append("%s y=%.3f material=%s" % [str(instance.get_path()), y, (material.resource_path if material != null and material.resource_path != "" else (material.get_class() if material != null else "none"))])
	for child: Node in node.get_children():
		meshes_over(child, x, z, top, bottom, out, skip)
