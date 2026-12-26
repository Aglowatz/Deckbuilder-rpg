class_name BuffetBuilder
extends ZoneMap
## Turns a `BuffetLayout` into the Endless Buffet's 3D world and answers walkability queries: the rolling
## faceted mashed-potato table with its layer-cake rim, the glossy gravy river and ponds, the mesas, the jelly
## bounce pads, crouton rafts and the rotating lazy susan, the golem gates, Kenney Food Kit / KayKit
## Restaurant Bits dressing, signs and the hidden chests. `animate()` moves everything that moves.

const M = preload("res://world/buffet/buffet_materials.gd")
const P = preload("res://world/buffet/buffet_props.gd")
const MOBS = preload("res://world/buffet/buffet_mobs.gd")
## The kit presets a layout "building" prop picks by its variant (Part C).
const BUILDING_PRESETS: Array[String] = ["buffet_bakery", "buffet_kitchen", "buffet_cottage"]

var layout: BuffetLayout = BuffetLayout.new()
var root: Node3D
var story: ZoneStoryText
## The platform clock (seconds); the layout's raft positions are functions of it.
var time: float = 0.0
## Per-frame movement of the platforms (the scene carries a rider along): raft id -> Vector2 delta (xz).
var raft_delta: Dictionary = {}
## How far the lazy susan turned this frame (radians).
var susan_delta: float = 0.0
var susan_angle: float = 0.0
var pad_nodes: Dictionary = {}
var raft_nodes: Dictionary = {}
var gate_nodes: Dictionary = {}
var susan_nodes: Array[Node3D] = []

var _buckets: Dictionary = {}
var _gate_blockers: Dictionary = {}
var _open_gates: Dictionary = {}
var _soup_materials: Array[StandardMaterial3D] = []
var _fountain_streams: Array[Node3D] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## Fable Nov 16b (Part 5): the edges - the gravy sea, the shore and the east forest.
var shore: BuffetShore


func build(parent: Node3D) -> void:
	use_solid_mask("gourmand")  # Dec 26 (Part B): what draws stops the hero (SolidMask)
	_rng.seed = 91
	layout.build()
	LoadTiming.detail("buffet: layout.build")
	story = ZoneStoryText.for_zone(BuffetZone.ID)
	root = Node3D.new()
	root.name = "Buffet"
	parent.add_child(root)
	_build_table_rim()
	LoadTiming.detail("buffet: _build_table_rim")
	_build_terrain()
	LoadTiming.detail("buffet: _build_terrain")
	_build_soup()
	LoadTiming.detail("buffet: _build_soup")
	_build_tablecloth()
	LoadTiming.detail("buffet: _build_tablecloth")
	_build_platforms()
	LoadTiming.detail("buffet: _build_platforms")
	_build_pads()
	LoadTiming.detail("buffet: _build_pads")
	_build_props()
	silver_twinkles = BuffetSilver.build_twinkles(root, silver_points)
	LoadTiming.detail("buffet: _build_props")
	_build_gates()
	LoadTiming.detail("buffet: _build_gates")
	_build_signs()
	LoadTiming.detail("buffet: _build_signs")
	_build_chests()
	LoadTiming.detail("buffet: _build_chests")
	_build_landmarks()
	LoadTiming.detail("buffet: _build_landmarks")
	_build_bridge()
	LoadTiming.detail("buffet: _build_bridge")
	# Fable Nov 16b (Part 5): the gravy all round at the river's level, the wet shore, the east food forest (BuffetShore). It replaces
	# the stepped south bank and the moat's plane 2.2 m below the ground.
	shore = BuffetShore.build(self)
	_dress_moat(BuffetShore.WATER_Y)
	LoadTiming.detail("buffet: shore")
	_build_landing_stages()
	LoadTiming.detail("buffet: _build_landing_stages")
	_index_obstacles()
	LoadTiming.detail("buffet: _index_obstacles")
	# BUFFET_HIDE=Table,TestKitchen,... hides named pieces of the root for frame-time A/B runs (tools/fps.sh), never in play
	for hidden: String in OS.get_environment("BUFFET_HIDE").split(",", false):
		var piece: Node3D = root.find_child(hidden, false, false) as Node3D
		if piece != null:
			piece.visible = false


# ---- Queries (the ZoneMap interface) ------------------------------------------------------------


func anchor(anchor_name: String) -> Vector3:
	var base: Vector3 = layout.anchors.get(anchor_name, Vector3.ZERO) as Vector3
	return Vector3(base.x, layout.ground_height(base.x, base.z), base.z)


func has_anchor(anchor_name: String) -> bool:
	return layout.anchors.has(anchor_name)


func chest_positions() -> Dictionary:
	var result: Dictionary = {}
	for id: Variant in layout.chests.keys():
		var base: Vector3 = layout.chests[id] as Vector3
		result[str(id)] = Vector3(base.x, layout.ground_height(base.x, base.z), base.z)
	return result


func enemy_spawns() -> Array[Dictionary]:
	return layout.enemy_spawns


func area_at(pos: Vector3) -> Array[String]:
	var area: BuffetLayout.Area = layout.area_at(pos.x, pos.z)
	if area == null:
		return [] as Array[String]
	return [area.id, area.title] as Array[String]


func is_floor_at(pos: Vector3) -> bool:
	var surface: BuffetLayout.Surface = layout.surface_at(pos.x, pos.z)
	return surface == BuffetLayout.Surface.GROUND or surface == BuffetLayout.Surface.MESA


## Footsteps: the mashed-potato meadow squelches; the bridges and rafts are wood; the districts have their own ground.
## Fix pass Nov 4 (Part 4.3): the paved cracker roads (`path_weight`, the same weight that paints them) are cobbles and the Grand Pantry's
## checkered plaza is tile - both used to squelch (roads) or knock like wood (the plaza, from the old lazy-susan hub).
func surface_at(pos: Vector3) -> StringName:
	var surface: BuffetLayout.Surface = layout.surface_at(pos.x, pos.z)
	if surface == BuffetLayout.Surface.BRIDGE or not platform_under(pos).is_empty():
		return &"wood"
	if Vector2(pos.x - 50.0, pos.z - 64.0).length() < 10.5:
		return &"tile"
	if surface == BuffetLayout.Surface.GROUND and layout.path_weight(pos.x, pos.z) > 0.5:
		return &"cobble"
	var area: BuffetLayout.Area = layout.area_at(pos.x, pos.z)
	match area.id if area != null else "":
		"hub":
			return &"tile"
		"forest":
			return &"grass"
		"salt":
			return &"gravel"
		"cheddar", "cheddar_top":
			return &"stone"
		"cake", "candy":
			return &"tile"
		"pancake", "pancake_top":
			return &"carpet"
	return &"mashed"


func map_bounds() -> Rect2:
	var bounds: Rect2 = Rect2(BuffetLayout.MIN_CORNER - Vector2(2, 2), BuffetLayout.MAX_CORNER - BuffetLayout.MIN_CORNER + Vector2(4, 4))
	return bounds.expand(Vector2(BuffetLayout.BRIDGE_X, BuffetLayout.BRIDGE_Z1 + 4.0))


## The surface a rider stands on: a raft or the lazy susan, if (x, z) is on one right now.
func platform_under(pos: Vector3, margin: float = 0.0) -> Dictionary:
	var raft: BuffetLayout.Raft = layout.raft_under(pos.x, pos.z, time, margin)
	if raft != null:
		return {"kind": "raft", "id": raft.id}
	var susan: BuffetLayout.Susan = layout.susan_under(pos.x, pos.z, margin)
	if susan != null:
		return {"kind": "susan", "id": susan.id}
	return {}


## Nov 28 (Part B.3): the lazy susan's walking height (the top of its platter) and the lip that ramps the banks up to it. The disc (4.3 m)
## overlaps the river banks (the river is 3.4 m wide each side of its line): on the overlap the hero stood on the sloping bank, a hand and more
## under the platter, and over the gravy at 0 - so they dipped stepping on and off, and bobbed as the bank passed under the turning disc.
## Now the whole disc is one flat height, and the last SUSAN_LIP metres of bank round it rise gently to meet it.
## Nov 29 (Part A.3): how far under the drawn ground (`visible_ground_at`) the walking height may ever be.
const FEET_TOLERANCE: float = 0.05
const SUSAN_TOP: float = 0.1
const SUSAN_LIP: float = 1.6


func height_at(pos: Vector3) -> float:
	var susan_height: float = susan_height_at(pos)
	if susan_height > -INF:
		return susan_height
	if layout.surface_at(pos.x, pos.z) == BuffetLayout.Surface.SOUP and not platform_under(pos).is_empty():
		return 0.0
	if layout.on_bridge(pos.x, pos.z) or BuffetLayout.edge_distance(pos.x, pos.z) < 0.0:
		return layout.ground_height(pos.x, pos.z)
	# Nov 29 (Part A.3): the walking height is the ground as it is DRAWN. The formula (`layout.ground_height`) and the terrain mesh part
	# company wherever the ground bends inside one grid square - by up to 1.5 m at the foot and the lip of a plateau's cliff - so the
	# hero stood knee-deep in a slope there, or in the air above it.
	return visible_ground_at(pos.x, pos.z)


## The height of the lazy susan or its lip at `pos` (-INF when neither is there): its top on the disc, a smooth ramp from the bank up to it.
func susan_height_at(pos: Vector3) -> float:
	for susan: BuffetLayout.Susan in layout.susans:
		var distance: float = susan.center.distance_to(Vector2(pos.x, pos.z))
		if distance > susan.radius + SUSAN_LIP or distance <= BuffetLayout.SUSAN_PILLAR - 0.2:
			continue
		if distance <= susan.radius:
			return SUSAN_TOP
		var surface: BuffetLayout.Surface = layout.surface_at(pos.x, pos.z)
		if surface == BuffetLayout.Surface.SOUP:
			continue  # off the disc over the gravy: the hero falls in
		var ground: float = visible_ground_at(pos.x, pos.z)
		var t: float = smoothstep(0.0, 1.0, (distance - susan.radius) / SUSAN_LIP)
		return lerpf(maxf(ground, SUSAN_TOP), ground, t) if ground < SUSAN_TOP else ground
	return -INF


## True when (x, z) is in the soup with nothing to stand on: the player falls in.
func is_in_soup(pos: Vector3) -> bool:
	return layout.surface_at(pos.x, pos.z) == BuffetLayout.Surface.SOUP and platform_under(pos, -0.05).is_empty()


func add_blocker(pos: Vector3, radius: float) -> void:
	_add_obstacle(Vector3(pos.x, pos.z, radius))


## The player may wade into the soup (and fall in); never off the table or up a cliff.
func is_walkable(pos: Vector3, body_radius: float = StorybookScale.BODY_RADIUS) -> bool:
	return _walkable(pos, body_radius, false)


## Fable pass Nov 10 (Part 1.6): walkable with the golem gates counted open (the goal arrows route to a shut gate, not round the world).
func is_walkable_through_gates(pos: Vector3, body_radius: float = StorybookScale.BODY_RADIUS) -> bool:
	return _walkable(pos, body_radius, true)


func _walkable(pos: Vector3, body_radius: float, through_gates: bool) -> bool:
	if masked(pos):
		return false
	var surface: BuffetLayout.Surface = layout.surface_at(pos.x, pos.z)
	if surface == BuffetLayout.Surface.VOID or surface == BuffetLayout.Surface.CLIFF:
		return false
	if surface == BuffetLayout.Surface.BRIDGE:
		# the way in (Part B): the deck between the kerbs; the kerbs are the edge
		return absf(pos.x - BuffetLayout.BRIDGE_X) <= BuffetLayout.BRIDGE_HALF_WIDTH - BuffetLayout.BRIDGE_RAIL and not _hits_obstacle(pos, body_radius)
	if BuffetLayout.edge_distance(pos.x, pos.z) < 0.35:
		return false
	return not _hits_obstacle(pos, body_radius) and (through_gates or not _hits_gate(pos, body_radius))


## Enemies stay on dry ground and mesa tops: never in the soup, never on a cliff.
func is_enemy_walkable(pos: Vector3, body_radius: float = 0.25) -> bool:
	var surface: BuffetLayout.Surface = layout.surface_at(pos.x, pos.z)
	if surface != BuffetLayout.Surface.GROUND and surface != BuffetLayout.Surface.MESA:
		return false
	if BuffetLayout.edge_distance(pos.x, pos.z) < 0.6 or layout.soup_depth(pos.x, pos.z) > -0.9:
		return false
	return not _hits_obstacle(pos, body_radius) and not _hits_gate(pos, body_radius)


func has_line_of_sight(a: Vector3, b: Vector3) -> bool:
	var steps: int = maxi(1, int(a.distance_to(b) / 0.6))
	for i: int in range(steps + 1):
		var point: Vector3 = a.lerp(b, float(i) / float(steps))
		var surface: BuffetLayout.Surface = layout.surface_at(point.x, point.z)
		if surface == BuffetLayout.Surface.VOID or surface == BuffetLayout.Surface.CLIFF or surface == BuffetLayout.Surface.SOUP:
			return false
		if _hits_obstacle(point, 0.1) or _hits_gate(point, 0.1):
			return false
	return true


## Opens a golem gate for movement purposes (the blocker goes away).
func open_gate(gate_id: String) -> void:
	_open_gates[gate_id] = true


func is_gate_open(gate_id: String) -> bool:
	return _open_gates.has(gate_id)


func _bucket_key(x: float, z: float) -> Vector2i:
	return Vector2i(int(floorf(x / 4.0)), int(floorf(z / 4.0)))


func _add_obstacle(obstacle: Vector3) -> void:
	var key: Vector2i = _bucket_key(obstacle.x, obstacle.y)
	var list: Array = _buckets.get(key, []) as Array
	list.append(obstacle)
	_buckets[key] = list


func _hits_obstacle(pos: Vector3, radius: float) -> bool:
	var key: Vector2i = _bucket_key(pos.x, pos.z)
	for dz: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var list: Variant = _buckets.get(key + Vector2i(dx, dz))
			if list == null:
				continue
			for obstacle: Vector3 in (list as Array):
				var ox: float = pos.x - obstacle.x
				var oz: float = pos.z - obstacle.y
				var reach: float = obstacle.z + radius
				if ox * ox + oz * oz < reach * reach:
					return true
	return false


func _hits_gate(pos: Vector3, radius: float) -> bool:
	for id: Variant in _gate_blockers.keys():
		if _open_gates.has(id):
			continue
		var blocker: Vector3 = _gate_blockers[id] as Vector3
		var reach: float = BuffetLayout.GATE_BLOCKER_RADIUS + radius
		if Vector2(pos.x - blocker.x, pos.z - blocker.z).length_squared() < reach * reach:
			return true
	return false


func _index_obstacles() -> void:
	for obstacle: Vector3 in layout.obstacles:
		_add_obstacle(obstacle)
	for id: String in layout.gate_positions.keys():
		var gate_pos: Vector3 = layout.gate_positions[id] as Vector3
		_gate_blockers[id] = gate_pos


# ---- Terrain ----------------------------------------------------------------------------------------


static func _noise(x: float, z: float) -> float:
	return fposmod(sin(x * 12.9898 + z * 78.233) * 43758.5453, 1.0)


func _tri(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	for vertex: Vector3 in [a, b, c]:
		surface.set_color(color)
		surface.add_vertex(vertex)


func _vertex(x: float, z: float) -> Vector3:
	var edge: float = BuffetLayout.edge_distance(x, z)
	if edge < 0.0:
		# Outside the table: collapse the vertex onto the outline (a couple of Newton steps along the distance gradient) at the rim height, so the terrain ends in a clean
		# curve instead of a sawtooth of grid triangles dropping away; the table rim below hangs from this edge.
		var snapped: Vector2 = Vector2(x, z)
		for i: int in range(3):
			var here: float = BuffetLayout.edge_distance(snapped.x, snapped.y)
			var gradient: Vector2 = Vector2(
				BuffetLayout.edge_distance(snapped.x + 0.01, snapped.y) - BuffetLayout.edge_distance(snapped.x - 0.01, snapped.y),
				BuffetLayout.edge_distance(snapped.x, snapped.y + 0.01) - BuffetLayout.edge_distance(snapped.x, snapped.y - 0.01)).normalized()
			snapped += gradient * (0.02 - here)
		return Vector3(snapped.x, layout.ground_height(snapped.x, snapped.y), snapped.y)
	return Vector3(x, layout.ground_height(x, z), z)


## Nov 29 (Part A.3): the height of the ground as it is drawn at (x, z): the terrain mesh's own triangle there (`_build_terrain`: a grid of
## TERRAIN_STEP squares, each cut from its north-west corner to its south-east one). Between grid points the mesh is flat where the formula
## (`layout.ground_height`) curves, so things that must sit on what the player sees (the district wall, the feet check) ask this.
func visible_ground_at(x: float, z: float) -> float:
	var step: float = BuffetLayout.TERRAIN_STEP
	var x0: float = BuffetLayout.MIN_CORNER.x - 2.0 * step
	var z0: float = BuffetLayout.MIN_CORNER.y - 2.0 * step
	var cx: float = x0 + floorf((x - x0) / step) * step
	var cz: float = z0 + floorf((z - z0) / step) * step
	var p00: Vector3 = _vertex(cx, cz)
	var p10: Vector3 = _vertex(cx + step, cz)
	var p01: Vector3 = _vertex(cx, cz + step)
	var p11: Vector3 = _vertex(cx + step, cz + step)
	for triangle: Array in [[p00, p10, p11], [p00, p11, p01]]:
		var a: Vector3 = triangle[0] as Vector3
		var b: Vector3 = triangle[1] as Vector3
		var c: Vector3 = triangle[2] as Vector3
		var denominator: float = (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
		if absf(denominator) < 0.000001:
			continue
		var wa: float = ((b.z - c.z) * (x - c.x) + (c.x - b.x) * (z - c.z)) / denominator
		var wb: float = ((c.z - a.z) * (x - c.x) + (a.x - c.x) * (z - c.z)) / denominator
		var wc: float = 1.0 - wa - wb
		if wa >= -0.0005 and wb >= -0.0005 and wc >= -0.0005:
			return wa * a.y + wb * b.y + wc * c.y
	return layout.ground_height(x, z)  # at the table's rim the grid squares are pulled onto the outline: the formula is the best answer


## The painted colour of a terrain triangle: region tints on top, banded sides on cliffs, cake rim at the edge.
func _terrain_color(centroid: Vector3) -> Color:
	var x: float = centroid.x
	var z: float = centroid.z
	var jitter: float = (_noise(x * 0.7, z * 0.7) - 0.5) * 0.02
	var edge: float = BuffetLayout.edge_distance(x, z)
	if edge < 0.0:
		return M.CHEESE.darkened(clampf(absf(centroid.y) / 8.0, 0.0, 0.3))
	var surface: BuffetLayout.Surface = layout.surface_at(x, z)
	if surface == BuffetLayout.Surface.CLIFF:
		for mesa: BuffetLayout.Mesa in layout.mesas:
			if Vector2(x - mesa.center.x, z - mesa.center.y).length() <= mesa.radius + BuffetLayout.CLIFF_WIDTH + 0.1:
				var stripe: int = int(floorf(centroid.y / 0.55)) % 2
				match mesa.style:
					"pancake":
						return (M.PANCAKE if stripe == 0 else M.PANCAKE_DARK).lightened(jitter)
					"cheese":
						return (M.CHEESE if stripe == 0 else M.CHEESE_DARK).lightened(jitter)
					_:
						return (M.BUTTER if stripe == 0 else M.BUTTER.darkened(0.12)).lightened(jitter)
	if surface == BuffetLayout.Surface.MESA:
		for mesa: BuffetLayout.Mesa in layout.mesas:
			if Vector2(x - mesa.center.x, z - mesa.center.y).length() <= mesa.radius:
				match mesa.style:
					"pancake":
						return M.PANCAKE.lightened(0.08 + jitter)
					"cheese":
						return M.CHEESE.lightened(0.05 + jitter)
					_:
						return M.BUTTER.lightened(0.05 + jitter)
	var depth: float = layout.soup_depth(x, z)
	if depth > -0.4:
		return M.GRAVY_DEEP.lerp(M.GRAVY, 0.3).lightened(jitter)
	var color: Color = M.CREAM.lerp(M.CREAM_SHADE, clampf((centroid.y + 1.2) / -2.0, 0.0, 1.0) * 0.5).lightened(jitter)
	# A gravy stain along the banks.
	if depth > -2.0:
		color = color.lerp(M.CREAM_SHADE.darkened(0.12), smoothstep(-2.0, -0.4, depth) * 0.7)
	# Fable Nov 20 (Part 5.3): a wet band along the table's edge, uneven in width, where the beach meets the gravy all round
	var wet_reach: float = 1.9 + (_noise(x * 0.37, z * 0.41) - 0.5) * 1.6
	if edge < wet_reach:
		return color.lerp(M.CREAM_SHADE.darkened(0.16), (1.0 - smoothstep(0.2, wet_reach, edge)) * 0.65)
	var area: BuffetLayout.Area = layout.area_at(x, z)
	if area != null:
		match area.id:
			"forest":
				color = color.lerp(M.LETTUCE.lightened(0.05), 0.6)
			"candy":
				var checker: bool = _checker(x, z, 2.5)
				color = color.lerp(M.PINK if checker else M.MINT, 0.65)
			"hub":
				var tile: bool = _checker(x, z, 2.5)
				color = Color(0.96, 0.9, 0.78) if tile else Color(0.82, 0.42, 0.3)
			"cheddar", "cheddar_top":
				color = color.lerp(M.CHEESE, 0.55)
			"cake":
				var frosting: bool = _checker(x, z, 3.75)
				color = color.lerp(M.PINK if frosting else M.VANILLA, 0.55)
			"pancake", "pancake_top":
				color = color.lerp(M.PANCAKE, 0.5)
			"salt":
				color = color.lerp(Color(1, 1, 1), 0.6)
	var hub_distance: float = Vector2(x - 50.0, z - 64.0).length()
	if hub_distance < 12.5 and (area == null or area.id != "hub"):
		var tile2: bool = _checker(x, z, 2.5)
		color = color.lerp(Color(0.96, 0.9, 0.78) if tile2 else Color(0.82, 0.42, 0.3), 1.0 - smoothstep(9.0, 12.5, hub_distance))
	var path: float = layout.path_weight(x, z)
	if path > 0.0 and surface == BuffetLayout.Surface.GROUND:
		color = color.lerp(M.TOAST.lightened(0.15 + jitter), path * 0.8)
	return color


func _build_terrain() -> void:
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var step: float = BuffetLayout.TERRAIN_STEP
	var x0: float = BuffetLayout.MIN_CORNER.x - 2.0 * step
	var z0: float = BuffetLayout.MIN_CORNER.y - 2.0 * step
	var cols: int = int(ceilf((BuffetLayout.MAX_CORNER.x - BuffetLayout.MIN_CORNER.x) / step)) + 4
	var rows: int = int(ceilf((BuffetLayout.MAX_CORNER.y - BuffetLayout.MIN_CORNER.y) / step)) + 4
	for row: int in range(rows):
		for col: int in range(cols):
			var x: float = x0 + float(col) * step
			var z: float = z0 + float(row) * step
			var p00: Vector3 = _vertex(x, z)
			var p10: Vector3 = _vertex(x + step, z)
			var p01: Vector3 = _vertex(x, z + step)
			var p11: Vector3 = _vertex(x + step, z + step)
			var c1: Vector3 = (p00 + p10 + p11) / 3.0
			var c2: Vector3 = (p00 + p11 + p01) / 3.0
			_tri(surface, p00, p10, p11, _terrain_color(c1))
			_tri(surface, p00, p11, p01, _terrain_color(c2))
	surface.generate_normals()
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = surface.commit()
	instance.material_override = M.terrain()
	instance.name = "Table"
	_never_culled(instance)  # one huge mesh: the 48 m range cull measures to its centre and hid the whole table from the forest and the gate (BF-18, like GC-9)
	root.add_child(instance)


## The rim of the table: a stack of rounded-rectangle layers (cheese, frosting, sponge) hanging below the edge,
## tapering inwards, so the zone reads as a giant layer cake on a giant table.
func _build_table_rim() -> void:
	var layers: Array[Dictionary] = [
		{"top": -0.6, "bottom": -3.0, "inset": -0.3, "color": M.CHEESE},
		{"top": -3.0, "bottom": -4.4, "inset": 0.2, "color": M.PINK},
		{"top": -4.4, "bottom": -7.6, "inset": 0.8, "color": M.CHOCOLATE},
		{"top": -7.6, "bottom": -9.0, "inset": 1.6, "color": M.VANILLA},
		{"top": -9.0, "bottom": -13.0, "inset": 2.8, "color": M.PANCAKE_DARK},
		{"top": -13.0, "bottom": -18.0, "inset": 5.0, "color": M.CHEESE_DARK},
	]
	for layer: Dictionary in layers:
		var outline: PackedVector2Array = _outline(float(layer["inset"]))
		var surface: SurfaceTool = SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_smooth_group(-1)
		var color: Color = layer["color"] as Color
		for index: int in range(outline.size()):
			var a: Vector2 = outline[index]
			var b: Vector2 = outline[(index + 1) % outline.size()]
			var shade: Color = color.lightened((_noise(a.x, a.y) - 0.5) * 0.1)
			var top: float = float(layer["top"])
			var bottom: float = float(layer["bottom"])
			_tri(surface, Vector3(a.x, top, a.y), Vector3(b.x, top, b.y), Vector3(a.x, bottom, a.y), shade)
			_tri(surface, Vector3(b.x, top, b.y), Vector3(b.x, bottom, b.y), Vector3(a.x, bottom, a.y), shade.darkened(0.04))
		surface.generate_normals()
		var instance: MeshInstance3D = MeshInstance3D.new()
		instance.mesh = surface.commit()
		instance.material_override = M.terrain()
		instance.name = "RimLayer"
		_never_culled(instance)
		root.add_child(instance)


## Fable Nov 14 (Part 3.5): the table no longer stands on a block rising out of the gravy at the way in. From the middle of the east and
## west sides round the whole south edge the land runs down into the moat as a bank: mash at the top, wet and gravy-dark at the water line,
## under the surface a few metres out. It hangs outside the rim's cake layers and hides them; the north half keeps its layer-cake side.
const BANK_FROM_Z: float = 34.0
const BANK_FULL_Z: float = 46.0
const BANK_WATER: float = -2.6
const BANK_RINGS: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(1.5, 0.42), Vector2(3.6, 0.92), Vector2(5.6, 1.12), Vector2(8.5, 1.5)]  # metres out, share of the drop to the water


func _build_south_bank() -> void:
	var outline: PackedVector2Array = _outline(-0.34)
	var centre: Vector2 = (BuffetLayout.MIN_CORNER + BuffetLayout.MAX_CORNER) * 0.5
	var rows: Array = []
	for index: int in range(outline.size()):
		var at: Vector2 = outline[index]
		var before: Vector2 = outline[(index - 1 + outline.size()) % outline.size()]
		var after: Vector2 = outline[(index + 1) % outline.size()]
		var out: Vector2 = (after - before).normalized().orthogonal()
		if out.dot(at - centre) < 0.0:
			out = -out
		var reach: float = smoothstep(BANK_FROM_Z, BANK_FULL_Z, at.y)
		var inside: Vector2 = at - out * 0.8
		var top: float = maxf(layout.ground_height(inside.x, inside.y), -0.5)
		var row: Array = []
		for ring: Vector2 in BANK_RINGS:
			var wobble: float = 1.0 + 0.22 * (_noise(at.x * 0.31 + ring.x, at.y * 0.27) - 0.5)
			var p: Vector2 = at + out * ring.x * reach * wobble
			row.append(Vector3(p.x, lerpf(top, BANK_WATER, ring.y), p.y))
		rows.append([row, reach, inside])
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mash: Color = _terrain_color(Vector3(50.0, 0.0, 73.0))
	for index: int in range(rows.size()):
		var here: Array = rows[index] as Array
		var next: Array = rows[(index + 1) % rows.size()] as Array
		if float(here[1]) <= 0.0 and float(next[1]) <= 0.0:
			continue
		var a: Array = here[0] as Array
		var b: Array = next[0] as Array
		for ring: int in range(BANK_RINGS.size() - 1):
			var wet: float = clampf(BANK_RINGS[ring].y * 1.1, 0.0, 1.0)
			var color: Color = mash.lerp(M.GRAVY.lightened(0.18), wet * 0.85).darkened(0.05 * float(ring % 2))
			_tri(surface, a[ring] as Vector3, b[ring] as Vector3, a[ring + 1] as Vector3, color)
			_tri(surface, b[ring] as Vector3, b[ring + 1] as Vector3, a[ring + 1] as Vector3, color)
	surface.generate_normals()
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = surface.commit()
	instance.material_override = M.terrain()
	instance.name = "SouthBank"
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_never_culled(instance)
	root.add_child(instance)


## Herbs and leeks at the feet of the entrance forest (BUFF-PLANT-HERB, BUFF-PLANT-LEEK): a ragged hem along its plaza side and tufts between the
## trunks, so the stand reads as a thicket and not a row of trees. Cards only: the trees are what blocks.
func _build_forest_undergrowth() -> void:
	var forest: Rect2 = BuffetLayout.ENTRANCE_FOREST
	var plants: Dictionary = {"buff_herb": [], "buff_leek": []}
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7411
	var x: float = forest.position.x + 0.9
	while x < forest.end.x - 0.3:
		var hem: Vector3 = _ground(x + rng.randf_range(-0.3, 0.3), forest.position.y + rng.randf_range(-0.1, 0.5))
		(plants["buff_leek" if rng.randf() < 0.4 else "buff_herb"] as Array).append({"pos": hem, "scale": rng.randf_range(0.75, 1.1)})
		if rng.randf() < 0.7:
			var tuft: Vector3 = _ground(x + rng.randf_range(0.2, 0.7), forest.position.y + rng.randf_range(1.6, 2.2))
			(plants["buff_herb" if rng.randf() < 0.6 else "buff_leek"] as Array).append({"pos": tuft, "scale": rng.randf_range(0.7, 1.0)})
		x += rng.randf_range(0.7, 1.1)
	for kind: String in plants.keys():
		var entries: Array[Dictionary] = []
		entries.assign(plants[kind] as Array)
		if not entries.is_empty() and TreeCards.KINDS.has(kind):
			KitFoliage.tree_field(root, kind, entries, false)


func _outline(inset: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var low: Vector2 = BuffetLayout.MIN_CORNER + Vector2(inset, inset)
	var high: Vector2 = BuffetLayout.MAX_CORNER - Vector2(inset, inset)
	var radius: float = maxf(BuffetLayout.CORNER_RADIUS - inset, 1.0)
	var corners: Array[Vector2] = [Vector2(high.x - radius, low.y + radius), Vector2(high.x - radius, high.y - radius), Vector2(low.x + radius, high.y - radius), Vector2(low.x + radius, low.y + radius)]
	var arc_steps: int = 8
	for corner_index: int in range(4):
		var start: float = -PI * 0.5 + float(corner_index) * PI * 0.5
		for step: int in range(arc_steps + 1):
			var angle: float = start + PI * 0.5 * float(step) / float(arc_steps)
			points.append(corners[corner_index] + Vector2(cos(angle), sin(angle)) * radius)
	return points


## The ground the hero walks on never range-culls and never fades (the fader and the 48 m cull measure to a mesh centre: a table-sized mesh would vanish whole).
func _never_culled(instance: MeshInstance3D) -> void:
	instance.set_meta(&"no_range_cull", true)
	instance.set_meta(&"no_occlusion_fade", true)


# ---- Soup -------------------------------------------------------------------------------------------


## Fable Nov 16c (Part 4.3): how far past the table's edge the river thins away into the outer gravy, and how much wider its delta is
## at the end of that than the river (west only: the forest's land holds the east end in its channel).
const RIVER_DELTA: float = 18.0
const RIVER_DELTA_SPREAD: float = 9.0


## Half the width of the river's sheet at `x`: the river's own on the table, widening west of it into the delta.
static func river_half_width(x: float) -> float:
	var half: float = BuffetLayout.RIVER_HALF_WIDTH + 1.0
	var west: float = clampf((BuffetLayout.MIN_CORNER.x - x) / RIVER_DELTA, 0.0, 1.0)
	return half + RIVER_DELTA_SPREAD * west * west * (3.0 - 2.0 * west) + 0.6 * west * sin(x * 0.9)


## How strongly the river's own colour shows at `x` (1 on the table, thinning to 0 past either edge).
static func river_strength(x: float) -> float:
	var out: float = maxf(BuffetLayout.MIN_CORNER.x - x, x - BuffetLayout.MAX_CORNER.x)
	return 1.0 - smoothstep(-1.0, RIVER_DELTA - 2.0, out)


static func _river_inside(x: float) -> bool:
	return x >= BuffetLayout.MIN_CORNER.x - 0.5 and x <= BuffetLayout.MAX_CORNER.x + 0.5


func _build_soup() -> void:
	var soup: StandardMaterial3D = M.soup()
	_soup_materials.append(soup)
	# The river as a long strip following the meander.
	# Fable Nov 16c (Part 4.3): it ended in a straight cut a metre past the table's edge, a flat brown slab lying on the outer gravy. On the
	# west side, where it runs out into the open gravy, it now widens into a soft delta and thins away over RIVER_DELTA metres (the outer
	# gravy shows through more and more: one sheet, no edge); on the east side, where the forest's land holds it in a channel, it keeps
	# its width and thins away the same way.
	var river_material: StandardMaterial3D = soup.duplicate() as StandardMaterial3D
	river_material.vertex_color_use_as_albedo = true
	_soup_materials.append(river_material)
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var step: float = 1.5
	var x: float = BuffetLayout.MIN_CORNER.x - RIVER_DELTA
	while x < BuffetLayout.MAX_CORNER.x + RIVER_DELTA:
		var a_half: float = river_half_width(x)
		var b_half: float = river_half_width(x + step)
		var z_a: float = BuffetLayout.river_z(x)
		var z_b: float = BuffetLayout.river_z(x + step)
		var a_color: Color = Color(1, 1, 1, river_strength(x))
		var b_color: Color = Color(1, 1, 1, river_strength(x + step))
		var a0: Vector3 = Vector3(x, BuffetLayout.SOUP_LEVEL, z_a - a_half)
		var a1: Vector3 = Vector3(x, BuffetLayout.SOUP_LEVEL, z_a + a_half)
		var b0: Vector3 = Vector3(x + step, BuffetLayout.SOUP_LEVEL, z_b - b_half)
		var b1: Vector3 = Vector3(x + step, BuffetLayout.SOUP_LEVEL, z_b + b_half)
		# the banks of the delta thin away too (the middle of each cross-section carries the colour), so its sides have no line either
		var a_mid: Vector3 = (a0 + a1) * 0.5
		var b_mid: Vector3 = (b0 + b1) * 0.5
		var a_side: Color = a_color if _river_inside(x) else Color(1, 1, 1, 0.0)
		var b_side: Color = b_color if _river_inside(x + step) else Color(1, 1, 1, 0.0)
		for corner: Array in [[a0, a_side], [b0, b_side], [a_mid, a_color], [b0, b_side], [b_mid, b_color], [a_mid, a_color], [a_mid, a_color], [b_mid, b_color], [a1, a_side], [b_mid, b_color], [b1, b_side], [a1, a_side]]:
			surface.set_color(corner[1] as Color)
			surface.add_vertex(corner[0] as Vector3)
		x += step
	surface.generate_normals()
	var river: MeshInstance3D = MeshInstance3D.new()
	river.mesh = surface.commit()
	river.material_override = river_material
	river.name = "GravyRiver"
	_never_culled(river)
	root.add_child(river)
	for pond: Vector3 in layout.ponds:
		var disc: CylinderMesh = CylinderMesh.new()
		disc.top_radius = pond.z + 0.9
		disc.bottom_radius = pond.z + 0.9
		disc.height = 0.04
		disc.radial_segments = 24
		var instance: MeshInstance3D = MeshInstance3D.new()
		instance.mesh = disc
		instance.material_override = soup
		instance.position = Vector3(pond.x, BuffetLayout.SOUP_LEVEL, pond.y)
		instance.name = "GravyPond"
		_never_culled(instance)
		root.add_child(instance)
		P.steam(root, Vector3(pond.x, 0.3, pond.y), 6, pond.z * 0.5, 0.8)
	# Steam rising off the river here and there, and floating peas.
	var steam_x: float = 14.0
	while steam_x < 90.0:
		P.steam(root, Vector3(steam_x, 0.2, BuffetLayout.river_z(steam_x)), 5, 1.4, 0.9)
		steam_x += 17.0
	for index: int in range(26):
		var pea_x: float = 6.0 + float(index) * 3.5
		var pea_z: float = BuffetLayout.river_z(pea_x) + sin(float(index) * 1.7) * 2.2
		if layout.susan_under(pea_x, pea_z, 1.0) != null or layout.raft_under(pea_x, pea_z, 0.0, 3.0) != null or layout.raft_under(pea_x, pea_z, 5.5, 3.0) != null:
			continue
		# Batch 17 (Nov 18): painted cabbages (BUFF-PROP-VEG-01..03) bob in the gravy where untextured green balls floated
		var veg: Node3D = TreeCards.make("buff_veg_%d" % (index % 3 + 1), 0.6 + 0.15 * float(index % 2), false)
		if veg != null and EnvKit.has_art("BUFF-PROP-VEG-01"):
			veg.name = "Pea"
			root.add_child(veg)
			veg.position = Vector3(pea_x, BuffetLayout.SOUP_LEVEL - 0.12, pea_z)
			continue
		var pea: MeshInstance3D = P.ball(root, 0.2, M.flat(Color(0.45, 0.78, 0.25)), Vector3(pea_x, BuffetLayout.SOUP_LEVEL + 0.05, pea_z), Vector3(1, 0.7, 1))
		pea.name = "Pea"


func _build_tablecloth() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(420.0, 420.0)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = plane
	instance.material_override = M.tablecloth()
	instance.position = Vector3(50.0, -26.0, 40.0)
	instance.name = "Tablecloth"
	_never_culled(instance)
	root.add_child(instance)


# ---- Platforms and pads ---------------------------------------------------------------------------


func _build_platforms() -> void:
	for raft: BuffetLayout.Raft in layout.rafts:
		var node: Node3D = P.raft()
		node.name = raft.id
		root.add_child(node)
		var pos: Vector2 = layout.raft_position(raft, 0.0)
		node.position = Vector3(pos.x, 0.0, pos.y)
		raft_nodes[raft.id] = node
		raft_delta[raft.id] = Vector2.ZERO
	for susan: BuffetLayout.Susan in layout.susans:
		var node: Node3D = P.susan(susan.radius)
		node.name = susan.id
		root.add_child(node)
		node.position = Vector3(susan.center.x, 0.0, susan.center.y)
		susan_nodes.append(node)
		root.add_child(_susan_lip(susan))


## Nov 28 (Part B.3): the biscuit lip round the lazy susan where it meets the banks - its surface IS the walking height (`susan_height_at`),
## so the hero walks up a gentle ramp onto the platter and down off it, never into the bank. Over the gravy there is no lip.
func _susan_lip(susan: BuffetLayout.Susan) -> MeshInstance3D:
	var segments: int = 72
	var rings: int = 6
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ring: int in range(rings + 1):
		var radius: float = susan.radius - 0.08 + (SUSAN_LIP + 0.1) * float(ring) / float(rings)
		var row: Array[Vector3] = []
		for seg: int in range(segments):
			var angle: float = TAU * float(seg) / float(segments)
			var at: Vector3 = Vector3(susan.center.x + cos(angle) * radius, 0.0, susan.center.y + sin(angle) * radius)
			var land: bool = layout.surface_at(at.x, at.z) != BuffetLayout.Surface.SOUP
			at.y = (susan_height_at(at) if ring > 0 else SUSAN_TOP) if land else BuffetLayout.SOUP_LEVEL - 0.3
			if ring > 0 and land and susan_height_at(at) == -INF:
				at.y = layout.ground_height(at.x, at.z)
			at.y += 0.015
			row.append(at)
		grid.append(row)
	for ring: int in range(rings):
		for seg: int in range(segments):
			var a: Vector3 = (grid[ring] as Array[Vector3])[seg]
			var b: Vector3 = (grid[ring] as Array[Vector3])[(seg + 1) % segments]
			var c: Vector3 = (grid[ring + 1] as Array[Vector3])[seg]
			var d: Vector3 = (grid[ring + 1] as Array[Vector3])[(seg + 1) % segments]
			if a.y < BuffetLayout.SOUP_LEVEL and b.y < BuffetLayout.SOUP_LEVEL:
				continue  # over the gravy
			for v: Vector3 in [a, c, b, b, c, d]:
				tool.set_normal(Vector3.UP)
				tool.add_vertex(v)
	var lip: MeshInstance3D = MeshInstance3D.new()
	lip.name = "SusanLip_%s" % susan.id
	lip.mesh = tool.commit()
	var lip_material: StandardMaterial3D = (M.flat(M.TOAST.lightened(0.12)) as StandardMaterial3D).duplicate() as StandardMaterial3D
	lip_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	lip.material_override = lip_material
	lip.set_meta(&"no_range_cull", true)
	return lip


func _build_pads() -> void:
	for pad: BuffetLayout.Pad in layout.pads:
		var node: Node3D = P.jelly_pad(pad.color, pad.radius)
		node.name = pad.id
		root.add_child(node)
		node.position = Vector3(pad.pos.x, layout.ground_height(pad.pos.x, pad.pos.y), pad.pos.y)
		pad_nodes[pad.id] = node


# ---- Props ----------------------------------------------------------------------------------------------


func _ground(x: float, z: float) -> Vector3:
	return Vector3(x, layout.ground_height(x, z), z)


func _build_props() -> void:
	# The broccoli and cauliflower are painted kit cards in one MultiMesh field each (they fade per card, Part B); the fence posts and the district dividers
	# become one low biscuit wall (`BuffetLandmarks.district_walls`); everything else is a feature of the layout.
	var trees: Dictionary = {"buff_broccoli": [], "buff_cauli": []}
	var posts: Array[Vector3] = []
	for prop: BuffetLayout.Prop in layout.props:
		var pos: Vector3 = _ground(prop.pos.x, prop.pos.z)
		match prop.kind:
			"broccoli":
				(trees["buff_broccoli"] as Array).append({"pos": pos, "scale": clampf(prop.model_scale * 0.78, 0.7, 1.1)})
			"cauliflower":
				(trees["buff_cauli"] as Array).append({"pos": pos, "scale": clampf(prop.model_scale * 0.8, 0.7, 1.05)})
			"fence_fork", "divider":
				# Nov 29 (Part A.3): the wall stands on the ground as it is DRAWN (the terrain mesh), not on the formula under it
				posts.append(Vector3(pos.x, visible_ground_at(pos.x, pos.z), pos.z))
			_:
				_place_feature(prop, pos)
	for kind: String in trees.keys():
		var entries: Array[Dictionary] = []
		entries.assign(trees[kind] as Array)
		KitFoliage.tree_field(root, kind, entries, true)
	_build_forest_undergrowth()
	if not posts.is_empty():
		var walls: Node3D = BuffetLandmarks.district_walls(posts)
		root.add_child(walls)
		for piece: Node in walls.find_children("*", "MeshInstance3D", true, false):
			piece.set_meta(&"no_range_cull", true)


func _collect(transforms: Dictionary, model: String, prop: BuffetLayout.Prop, pos: Vector3, base_scale: float) -> void:
	var list: Array = transforms.get(model, []) as Array
	var basis: Basis = Basis(Vector3.UP, deg_to_rad(prop.yaw)).scaled(Vector3.ONE * prop.model_scale * base_scale)
	list.append(Transform3D(basis, pos))
	transforms[model] = list


## One shared mesh drawn many times (broccoli, cupcakes...): a MultiMesh per mesh of a Food Kit model.
func _add_multimesh(model: String, transforms: Array) -> void:
	if transforms.is_empty():
		return
	var source: Node3D = BuffetModels.food(model)
	for child: Node in source.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = child as MeshInstance3D
		var local: Transform3D = Transform3D.IDENTITY
		var walker: Node = mesh_instance
		while walker != source and walker != null:
			if walker is Node3D:
				local = (walker as Node3D).transform * local
			walker = walker.get_parent()
		var multimesh: MultiMesh = MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = mesh_instance.mesh
		multimesh.instance_count = transforms.size()
		for index: int in range(transforms.size()):
			multimesh.set_instance_transform(index, (transforms[index] as Transform3D) * local)
		var holder: MultiMeshInstance3D = MultiMeshInstance3D.new()
		holder.multimesh = multimesh
		holder.name = "MM_" + model
		var material: Material = mesh_instance.get_active_material(0)
		if material != null:
			holder.material_override = material
		root.add_child(holder)
	source.queue_free()


func _place_feature(prop: BuffetLayout.Prop, pos: Vector3) -> void:
	var node: Node3D = null
	match prop.kind:
		"cabinet":
			node = P.kitchen_row(prop.variant if prop.pos.x < 50.0 else prop.variant + 1)
		"building":
			# a kit preset building (data/art/building_presets.json buffet_*): the bakery, the show kitchen's house, the cottages
			var preset: String = BUILDING_PRESETS[prop.variant % BUILDING_PRESETS.size()]
			node = BuildingPresets.build(preset)
			node.set_meta("circles", BuildingKit.obstacle_circles(BuildingPresets.spec(preset)))
			_add_circles(node, pos, prop.yaw)
			_add_rosettes(node, pos, prop.yaw, prop.variant)
		"hall_wing":
			node = BuffetLandmarks.hall_wing(HALL_WING_WIDTHS[prop.variant % HALL_WING_WIDTHS.size()], prop.variant)
			_add_circles(node, pos, prop.yaw)
			_add_steam(node, pos, prop.yaw)
		"fountain":
			node = P.soup_fountain()
			if node.has_node("Stream"):
				_fountain_streams.append(node.get_node("Stream") as Node3D)
		"table":
			node = P.hearty_table()
		"stall":
			node = P.vendor_stall(prop.variant)
		"oven":
			node = P.grand_oven()
		"arch":
			node = P.exit_arch(story)
		"dispenser":
			node = P.dispenser(story)
		"broken_golem":
			node = P.broken_golem(story)
		"hub_pot":
			node = P.hub_pot()
		"gazebo":
			node = P.bread_gazebo()
		"bread_hollow":
			node = P.bread_hollow()
		"stage":
			node = P.chef_stage(story)
		"taste_station":
			node = P.taste_station()
		"candy_jar":
			node = P.candy_jar()
		"shaker":
			node = P.shaker(prop.variant)
		"butter_pat":
			node = P.butter_pat()
		"layer_cake":
			node = P.layer_cake(prop.variant)
		"freezer":
			node = P.freezer(story)
		"kitchen_door":
			node = P.closed_kitchen(story)
		"cheese_wheel":
			node = P.cheese_wheel(prop.variant)
		"pancake_stack":
			node = P.pancake_stack(prop.variant)
		"mill_pillar":
			node = P.mill_pillar()
			pos.y = 0.0
		"fence_fork":
			node = P.fence_fork(prop.variant)
		"divider":
			node = P.divider_post(prop.variant)
		"lollipop":
			node = P.lollipop(prop.variant)
		"sundae":
			node = BuffetModels.food("sundae")
			node.scale = Vector3.ONE * 5.0
		"fork":
			node = _standing_cutlery("utensil-fork", 7.0)
		"spoon":
			node = _standing_cutlery("utensil-spoon", 7.0)
		"knife":
			node = _standing_cutlery("utensil-knife", 6.5)
		"donut_arch":
			node = _donut_arch()
		_:
			return
	root.add_child(node)
	node.position = pos
	node.rotation_degrees.y = prop.yaw
	if prop.kind in SILVERWARE:
		# Nov 28 (Part B.2): polished silver with a twinkle now and then (one shared MultiMesh, built at the end of `_build_props`)
		BuffetSilver.polish(node)
		silver_points.append(BuffetSilver.twinkle_point(node))
	if node.scale == Vector3.ONE and prop.model_scale != 1.0 and prop.kind in ["layer_cake", "cheese_wheel", "sundae"]:
		node.scale = Vector3.ONE * prop.model_scale
	elif prop.kind == "cheese_wheel" or prop.kind == "layer_cake":
		node.scale = Vector3.ONE * prop.model_scale


## Nov 28 (Part B.4): the Dining Hall's two wings, west and east (the west one 9.5 m, clear of the west raft's landing stage).
const HALL_WING_WIDTHS: Array[float] = [9.5, 11.0]


## Nov 28 (Part B.2): the props that are giant silverware, and where their twinkles sit (the shared twinkle MultiMesh, `silver_twinkles`).
const SILVERWARE: Array[String] = ["fork", "spoon", "knife", "fence_fork"]
var silver_points: Array[Vector3] = []
var silver_twinkles: MultiMeshInstance3D


func _standing_cutlery(model: String, model_scale: float) -> Node3D:
	var holder: Node3D = Node3D.new()
	var piece: Node3D = BuffetModels.food(model)
	holder.add_child(piece)
	piece.scale = Vector3.ONE * model_scale
	piece.rotation_degrees = Vector3(0, 0, 80)
	return holder


func _donut_arch() -> Node3D:
	var holder: Node3D = Node3D.new()
	var donut: Node3D = BuffetModels.food("donut-sprinkles")
	holder.add_child(donut)
	donut.scale = Vector3.ONE * 13.0
	donut.rotation_degrees = Vector3(90, 0, 0)
	donut.position = Vector3(0, 1.6, 0)
	return holder


# ---- Hero landmarks (docs/art/buffet_slice.md, Part A) --------------------------------------------------------


## The Test Kitchen node (the main dungeon's building), null until built.
var test_kitchen: Node3D
## The region landmarks by id ("BUFF-HERO-CAKE-CATHEDRAL" ...), for the tests and the shots.
var landmarks: Dictionary = {}


## The five concept models from `BuffetLandmarks` (through `LandmarkKit` / `HeroLandmarks`): the Test Kitchen beyond the north rim and Potato Peak beyond the
## west rim are views (never culled or faded, nothing walkable near them); the Cake Cathedral, the Broccoli Giant and the Omakase Pavilion stand on the table
## on their flat kept-clear spots (`BuffetLayout.LANDMARK_SPOTS`) with their circles solid. Steam rises from the Test Kitchen's chimneys and the Peak's gravy.
func _build_landmarks() -> void:
	test_kitchen = _place_landmark("BUFF-HERO-TEST-KITCHEN", BuffetLayout.TEST_KITCHEN, BuffetLayout.TEST_KITCHEN_SIZE, 0.0, true)
	_place_landmark("BUFF-HERO-POTATO-PEAK", BuffetLayout.POTATO_PEAK, BuffetLayout.POTATO_PEAK_SIZE, 20.0, true)
	_place_landmark("BUFF-HERO-CAKE-CATHEDRAL", BuffetLayout.CAKE_CATHEDRAL, BuffetLayout.CAKE_CATHEDRAL_SIZE, 0.0, false)
	_place_landmark("BUFF-HERO-BROCCOLI-GIANT", BuffetLayout.BROCCOLI_GIANT, BuffetLayout.BROCCOLI_GIANT_SIZE, 30.0, false)
	var pavilion: Node3D = _place_landmark("BUFF-HERO-OMAKASE-PAVILION", BuffetLayout.OMAKASE_PAVILION, BuffetLayout.OMAKASE_PAVILION_SIZE, 0.0, false)
	_paint_raw_deal_front(pavilion)


## Batch 18 (Nov 20): the Raw Deal's painted front (BUFF-HERO-RAWDEAL-FRONT) replaces the modelled pavilion: a flat picture on the model's
## front edge, facing the camera (which never turns). The model stays as an unseen body: its blocking circles and its lantern lights are
## the building's; its meshes are hidden. The painted freezer door is where the way in stands (BuffetLayout.RAWDEAL_DOOR).
const RAWDEAL_FRONT: String = "BUFF-HERO-RAWDEAL-FRONT"
const RAWDEAL_SIGN: String = "BUFF-SIGN-RAWDEAL"
const RAWDEAL_SIGN_HEIGHT: float = 2.5
var raw_deal_front: MeshInstance3D


func _paint_raw_deal_front(pavilion: Node3D) -> void:
	if pavilion == null or not EnvKit.has(RAWDEAL_FRONT) or not EnvKit.has_art(RAWDEAL_FRONT):
		return
	var width: float = BuffetLayout.RAWDEAL_FRONT_WIDTH
	var height: float = width / maxf(EnvKit.aspect(RAWDEAL_FRONT), 0.01)
	var front_z: float = BuffetLayout.OMAKASE_PAVILION.y + BuffetLayout.OMAKASE_PAVILION_SIZE.z * 0.5 + 0.2
	raw_deal_front = KitPieces.wall(root, RAWDEAL_FRONT, Vector3(BuffetLayout.OMAKASE_PAVILION.x, pavilion.position.y + height * 0.5 - 0.08, front_z), 0.0, width)
	if raw_deal_front == null:
		return
	raw_deal_front.name = "RawDealFront"
	raw_deal_front.set_meta(&"no_range_cull", true)
	for piece: Node in pavilion.find_children("*", "MeshInstance3D", true, false):
		(piece as MeshInstance3D).visible = false


## A landmark model at (x, z) turned by `yaw`, hanging off the root (never chunk-culled): a view stands at y 0 off the table and never fades; a region landmark
## stands on the (flat) ground with its circles solid. Returns the node (null when the model is missing).
func _place_landmark(id: String, at: Vector2, size: Vector3, yaw: float, view: bool) -> Node3D:
	var node: Node3D = LandmarkKit.build({"id": id, "kind": "facade", "size": [size.x, size.y, size.z]})
	if node == null:
		return null
	node.name = id.trim_prefix("BUFF-HERO-").to_pascal_case()
	root.add_child(node)
	node.position = Vector3(at.x, 0.0 if view else layout.ground_height(at.x, at.y), at.y)
	node.rotation_degrees.y = yaw
	var basis: Basis = Basis(Vector3.UP, deg_to_rad(yaw))
	if not view:
		for circle: Variant in node.get_meta("circles", []) as Array:
			var local: Vector3 = circle as Vector3
			var world: Vector3 = node.position + basis * Vector3(local.x, 0.0, local.y)
			_add_obstacle(Vector3(world.x, world.z, local.z))
	for piece: Node in node.find_children("*", "MeshInstance3D", true, false):
		piece.set_meta(&"no_range_cull", true)
		if view:
			piece.set_meta(&"no_occlusion_fade", true)
	for point: Variant in node.get_meta("steam", []) as Array:
		var world: Vector3 = node.position + basis * (point as Vector3)
		var puff: CPUParticles3D = P.steam(root, world, 8, 1.6, 4.0)
		puff.name = "Steam_%s_%d" % [node.name, root.get_child_count()]
		puff.set_meta(&"no_range_cull", true)
	# the kit lights of a landmark stay data (the lantern budget is the hub's): only the Pavilion's lanterns and the gate glow become real lights
	if id != "BUFF-HERO-OMAKASE-PAVILION":
		node.set_meta("lights", [] as Array[Dictionary])
	landmarks[id] = node
	return node


## The blocking circles a built piece carries (meta "circles", local x, z, radius) at world position `pos` turned by `yaw` degrees.
## Art import Oct 29: two of Colonel Crumb's rosette posters (BUFF-DEC-ROSETTES-01..06) on a kit building's front wall, either side of its door
## (the wall is the front edge of the building's blocking circles): x offsets from the middle, height above the ground, width.
const ROSETTE_SPOTS: Array[Vector2] = [Vector2(-2.0, 2.5), Vector2(2.0, 2.5)]
const ROSETTE_WIDTH: float = 0.9


func _add_rosettes(node: Node3D, pos: Vector3, yaw: float, variant: int) -> void:
	var front: float = -1.0e9
	for circle: Variant in node.get_meta("circles", []) as Array:
		var local: Vector3 = circle as Vector3
		front = maxf(front, local.y + local.z)
	if front < -1.0e8:
		return
	var basis: Basis = Basis(Vector3.UP, deg_to_rad(yaw))
	for index: int in range(ROSETTE_SPOTS.size()):
		var spot: Vector2 = ROSETTE_SPOTS[index]
		var id: String = "BUFF-DEC-ROSETTES-%02d" % ((variant * 2 + index) % 6 + 1)
		KitPieces.wall(root, id, pos + basis * Vector3(spot.x, spot.y, front), yaw, ROSETTE_WIDTH)


func _add_circles(node: Node3D, pos: Vector3, yaw: float) -> void:
	var basis: Basis = Basis(Vector3.UP, deg_to_rad(yaw))
	for circle: Variant in node.get_meta("circles", []) as Array:
		var local: Vector3 = circle as Vector3
		var world: Vector3 = pos + basis * Vector3(local.x, 0.0, local.y)
		_add_obstacle(Vector3(world.x, world.z, local.z))


## Steam from a piece's chimneys (meta "steam", local points).
func _add_steam(node: Node3D, pos: Vector3, yaw: float) -> void:
	var basis: Basis = Basis(Vector3.UP, deg_to_rad(yaw))
	for point: Variant in node.get_meta("steam", []) as Array:
		var world: Vector3 = pos + basis * (point as Vector3)
		var puff: CPUParticles3D = P.steam(root, world, 6, 1.0, 3.0)
		puff.name = "Steam_%s_%d" % [node.name, root.get_child_count()]


# ---- The way in, the moat and the crossings (Part B) ------------------------------------------------------------------


## The biscuit bridge from the table's south rim out over the gravy moat to its far landing (BF-8): the hero arrives on it and walks north into the Dining
## Hall; its kerbs are the walkable edge (`is_walkable`), its posts block.
func _build_bridge() -> void:
	var length: float = BuffetLayout.BRIDGE_Z1 - BuffetLayout.BRIDGE_Z0
	var bridge: Node3D = BuffetLandmarks.entrance_bridge(length, BuffetLayout.BRIDGE_HALF_WIDTH * 2.0)
	bridge.name = "Bridge"
	root.add_child(bridge)
	bridge.position = Vector3(BuffetLayout.BRIDGE_X, 0.0, BuffetLayout.BRIDGE_Z0)
	_add_circles(bridge, bridge.position, 0.0)


## The gravy moat the bridge crosses: a glossy gravy plane south of the table, a little below the rim's top layer.
func _build_moat() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(140.0, 60.0)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = plane
	instance.material_override = M.gravy_water()
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.set_meta(StyleToon.META_NO_TOON, true)
	instance.position = Vector3(50.0, -2.6, BuffetLayout.MAX_CORNER.y + 30.0)
	instance.name = "GravyMoat"
	instance.set_meta(&"no_range_cull", true)
	instance.set_meta(&"no_occlusion_fade", true)
	instance.set_meta(PaintedClasses.META_NO_PAINT, true)
	root.add_child(instance)
	_dress_moat(instance.position.y)


## Overnight Oct 17 (Phase 2 cycle 12): the moat read as one flat brown sheet from the bridge. Things float in it like in the river - peas, carrot
## coins, croutons and pale fat sheens - one MultiMesh per kind, kept clear of the bridge.
const MOAT_FLOATERS: Array[Dictionary] = [
	{"name": "Peas", "count": 70, "color": Color(0.45, 0.78, 0.25), "shape": "ball", "size": 0.32},
	{"name": "CarrotCoins", "count": 34, "color": Color(0.95, 0.55, 0.18), "shape": "coin", "size": 0.55},
	{"name": "Croutons", "count": 26, "color": Color(0.86, 0.68, 0.36), "shape": "cube", "size": 0.5},
	{"name": "FatSheens", "count": 22, "color": Color(0.78, 0.6, 0.38), "shape": "sheen", "size": 1.6},
]


func _dress_moat(level: float) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5150
	for kind: Dictionary in MOAT_FLOATERS:
		var shape: String = str(kind["shape"])
		var size: float = float(kind["size"])
		var mesh: Mesh
		match shape:
			"ball":
				var ball: SphereMesh = SphereMesh.new()
				ball.radius = size * 0.5
				ball.height = size * 0.7
				ball.radial_segments = 8
				ball.rings = 4
				mesh = ball
			"cube":
				var cube: BoxMesh = BoxMesh.new()
				cube.size = Vector3(size, size * 0.6, size)
				mesh = cube
			_:
				var disc: CylinderMesh = CylinderMesh.new()
				disc.top_radius = size * 0.5
				disc.bottom_radius = size * 0.5
				disc.height = 0.06 if shape == "coin" else 0.01
				disc.radial_segments = 12 if shape == "coin" else 20
				mesh = disc
		mesh.surface_set_material(0, M.flat(kind["color"] as Color, 0.35 if shape != "sheen" else 0.15))
		var multimesh: MultiMesh = MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = mesh
		var transforms: Array[Transform3D] = []
		var guard: int = 0
		while transforms.size() < int(kind["count"]) and guard < 2000:
			guard += 1
			var x: float = BuffetLayout.BRIDGE_X + rng.randf_range(-44.0, 44.0)
			var z: float = rng.randf_range(BuffetLayout.MAX_CORNER.y + 2.0, BuffetLayout.MAX_CORNER.y + 44.0)
			if absf(x - BuffetLayout.BRIDGE_X) < BuffetLayout.BRIDGE_HALF_WIDTH + 1.4 and z < BuffetLayout.BRIDGE_Z1 + 2.0:
				continue
			var scale: float = rng.randf_range(0.75, 1.3) * (rng.randf_range(0.6, 1.4) if shape == "sheen" else 1.0)
			var basis: Basis = Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(scale, 1.0 if shape == "sheen" else scale, scale))
			var lift: float = 0.005 if shape == "sheen" else size * 0.12
			transforms.append(Transform3D(basis, Vector3(x, level + lift, z)))
		multimesh.instance_count = transforms.size()
		for index: int in range(transforms.size()):
			multimesh.set_instance_transform(index, transforms[index])
		var field: MultiMeshInstance3D = MultiMeshInstance3D.new()
		field.multimesh = multimesh
		field.name = "Moat%s" % str(kind["name"])
		field.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		field.set_meta(&"no_range_cull", true)
		field.set_meta(&"no_occlusion_fade", true)
		field.set_meta(PaintedClasses.META_NO_PAINT, true)
		root.add_child(field)


## A biscuit landing stage on both banks of each crossing (the two raft lanes and the lazy susan), so the way across is obvious (BF-10).
func _build_landing_stages() -> void:
	for x: float in [22.0, 50.0, 78.0]:
		var rz: float = BuffetLayout.river_z(x)
		for side: float in [-1.0, 1.0]:
			var stage: Node3D = BuffetLandmarks.landing_stage(2.6, 4.0)
			stage.name = "LandingStage_%d_%s" % [int(x), "s" if side > 0.0 else "n"]
			root.add_child(stage)
			stage.position = Vector3(x, 0.0, rz + side * 6.0)
			stage.rotation_degrees.y = 0.0 if side > 0.0 else 180.0
			_add_circles(stage, stage.position, stage.rotation_degrees.y)
			for piece: Node in stage.find_children("*", "MeshInstance3D", true, false):
				piece.set_meta(&"no_range_cull", true)


# ---- Gates ----------------------------------------------------------------------------------------------


func _build_gates() -> void:
	for gate: BuffetGates.Gate in BuffetGates.gates():
		var pos: Vector3 = layout.gate_positions[gate.id] as Vector3
		var node: Node3D = _gate_figure(gate.id)
		node.name = "Gate_" + gate.id
		root.add_child(node)
		node.position = _ground(pos.x, pos.z)
		gate_nodes[gate.id] = node


## Overnight Oct 28-29, Phase 2: Colonel Casserole (the battle gate) is his painted set when it is imported (SPR-FOE-COLONEL-CASSEROLE, art batch
## Oct 28); Batch 11 (Nov 2): Brisket (ingredient gate) and Sir Loin (quest gate) too. A gate whose set is missing stays the 3D gate golem. The scene
## only moves and turns the figure, which a SpriteActor does too.
func _gate_figure(gate_id: String) -> Node3D:
	var set_key: String = str(GATE_SETS.get(gate_id, ""))
	if set_key != "" and SpriteLibrary.has_character(set_key):
		var actor: SpriteActor = NpcSprites.make_actor(set_key)
		actor.scale = Vector3.ONE * TownPlayer.MODEL_SCALE
		return actor
	return MOBS.gate_golem(gate_id)


const CASSEROLE_SET: String = "FOE_COLONEL_CASSEROLE"
## Gate id -> its guardian's painted set.
const GATE_SETS: Dictionary = {"battle": CASSEROLE_SET, "ingredient": "BRISKET", "quest": "SIR_LOIN"}


## Where a gate's golem stands when the gate is open (beside the gap, behind the fence).
func gate_open_position(gate_id: String) -> Vector3:
	var pos: Vector3 = layout.gate_positions[gate_id] as Vector3
	return _ground(pos.x + 4.2, pos.z - 1.6)


# ---- Signs and chests -------------------------------------------------------------------------------------


func _build_signs() -> void:
	# Fixes Oct 27, Part 3: no sign stands on a path - one that did steps off it to the verge (its "Read the sign" spot follows the layout's sign)
	var bands: Array = SignPlacement.segments(layout)
	for sign: BuffetLayout.Sign in layout.signs:
		sign.pos = SignPlacement.off_paths(sign.pos, bands, func(at: Vector3) -> bool: return is_walkable(at))
		# G-03: no readable text in the world. A board carries one pictogram; the words are read by using the sign (ZoneScene adds a "sign" spot).
		if sign.key == "sign.mini_dungeon" and _painted_raw_deal_sign(sign):
			continue
		var size: Vector2 = IconSign.board_size(sign.style, sign.size)
		var node: Node3D = P.sign_post(size.x, size.y, sign.style)
		node.set_meta(PaintedClasses.META_NO_PAINT, true)  # signs stay plain so the pictogram reads
		node.scale = Vector3.ONE * 0.5  # smaller than the old high camera needed: at the low camera a signboard covers the hero
		var pos: Vector3 = _ground(sign.pos.x, sign.pos.z)
		root.add_child(node)
		node.position = pos
		node.rotation_degrees.y = sign.yaw + 180.0
		var mid: float = 1.45 + size.y * 0.5
		if sign.style == "poster":
			mid = 1.4 + size.y * 0.5
		elif sign.style == "memo":
			mid = 1.1 + size.y * 0.5
		elif sign.style == "menu":
			mid = 1.3 + size.y * 0.5
		node.add_child(IconSign.picture(size * 0.78, sign_icon(sign.key), Vector3(0, mid, 0.1)))


## Batch 18 (Nov 20): the Raw Deal's own sign (BUFF-SIGN-RAWDEAL: a fish bone crossed with chopsticks, a snowflake, a red lantern) hangs
## from its painted bracket on a wooden post beside the freezer door. True when it was built (else the plain board is).
func _painted_raw_deal_sign(sign: BuffetLayout.Sign) -> bool:
	if not EnvKit.has(RAWDEAL_SIGN) or not EnvKit.has_art(RAWDEAL_SIGN):
		return false
	var foot: Vector3 = _ground(sign.pos.x, sign.pos.z)
	var card: Node3D = KitPieces.stand(root, RAWDEAL_SIGN, foot + Vector3(0.0, 0.9, 0.0), RAWDEAL_SIGN_HEIGHT, false)
	if card == null:
		return false
	card.name = "RawDealSign"
	var width: float = RAWDEAL_SIGN_HEIGHT * EnvKit.aspect(RAWDEAL_SIGN)
	var post: MeshInstance3D = P.box(root, Vector3(0.14, 0.9 + RAWDEAL_SIGN_HEIGHT * 0.9, 0.14), M.flat(M.WOOD_DARK), Vector3.ZERO)
	post.name = "RawDealSignPost"
	post.position = foot + Vector3(-width * 0.46, (0.9 + RAWDEAL_SIGN_HEIGHT * 0.9) * 0.5, -0.06)
	return true


## The icon id a sign shows (the keys are the `sign.*` story keys in the Buffet's story file).
const SIGN_ICONS: Dictionary = {
	"sign.hub_main": "ICON-ENERGY-G", "sign.hub_motto": "ICON-ESSENCE-G", "sign.exit": "ICON-MAP-EXIT", "sign.heal_table": "ICON-MAP-HEAL",
	"sign.vendor": "ICON-MAP-VENDOR", "sign.oven": "ICON-RES-INGREDIENT", "sign.fountain": "ICON-MECH-PLATE", "sign.golem_oath": "ICON-NODE-BOSS",
	"sign.cookie": "ICON-NODE-EVENT", "sign.old_meatloaf": "ICON-MAP-QUEST", "sign.forest": "ICON-RES-INGREDIENT", "sign.quiz": "ICON-MAP-QUIZ",
	"sign.truffle_note": "ICON-NODE-TREASURE", "sign.candy": "ICON-RES-INGREDIENT", "sign.studio": "ICON-MAP-MINIGAME", "sign.taste_test": "ICON-MAP-PUZZLE",
	"sign.salt": "ICON-RES-INGREDIENT", "sign.butte": "ICON-MAP-TRAVEL", "sign.pad_rule": "ICON-MAP-TRAVEL", "sign.river": "ICON-MAP-TRAVEL",
	"sign.river_warning": "ICON-NODE-ELITE", "sign.raft_west": "ICON-MAP-TRAVEL", "sign.susan": "ICON-MAP-TRAVEL", "sign.raft_east": "ICON-MAP-TRAVEL",
	"sign.bank": "ICON-MAP-TRAVEL", "sign.gate_ingredient": "ICON-RES-INGREDIENT", "sign.gate_quest": "ICON-MAP-QUEST", "sign.gate_battle": "ICON-NODE-BATTLE",
	"sign.cheddar": "ICON-MAP-TRAVEL", "sign.cake_town": "ICON-MAP-TRAVEL", "sign.pancake": "ICON-MAP-TRAVEL", "sign.mini_dungeon": "ICON-MAP-SIDEDUNGEON",
	"sign.main_dungeon": "ICON-MAP-DUNGEON", "sign.inspection_note": "ICON-NODE-ELITE", "sign.stew": "ICON-NODE-HEAL", "sign.golem_rule": "ICON-NODE-LOCKED",
	"sign.cake_menu": "ICON-MECH-PLATE", "sign.cheese_note": "ICON-NODE-TREASURE",
}


static func sign_icon(key: String) -> String:
	return IconSign.icon_for(key, SIGN_ICONS)


func _build_chests() -> void:
	var positions: Dictionary = chest_positions()
	for id: String in positions.keys():
		var pos: Vector3 = positions[id] as Vector3
		var chest: Node3D = ModelKit.dungeon_prop("chest_gold")
		root.add_child(chest)
		chest.position = pos
		chest.rotation_degrees.y = _rng.randf() * 360.0
		chest.scale = Vector3.ONE * ChestKit.SCALE
		chest_nodes[id] = chest


# ---- Animation -----------------------------------------------------------------------------------------


func animate(delta: float) -> void:
	time += delta
	for raft: BuffetLayout.Raft in layout.rafts:
		var node: Node3D = raft_nodes[raft.id] as Node3D
		var pos: Vector2 = layout.raft_position(raft, time)
		raft_delta[raft.id] = pos - Vector2(node.position.x, node.position.z)
		node.position = Vector3(pos.x, 0.02 + sin(time * 1.6 + raft.offset) * 0.03, pos.y)
		node.rotation.z = sin(time * 1.3 + raft.offset) * 0.02
	susan_delta = BuffetLayout.SUSAN_OMEGA * delta
	susan_angle += susan_delta
	for node: Node3D in susan_nodes:
		node.rotation.y = -susan_angle
	for key: String in pad_nodes.keys():
		var pad_node: Node3D = pad_nodes[key] as Node3D
		var dome: Node3D = pad_node.get_meta("dome") as Node3D
		var wobble: float = sin(time * 3.1 + pad_node.position.x)
		dome.scale = Vector3(1.0 - 0.035 * wobble, 1.0 + 0.07 * wobble, 1.0 - 0.035 * wobble)
	for material: StandardMaterial3D in _soup_materials:
		material.emission_energy_multiplier = 0.28 + 0.1 * sin(time * 1.4)
	for stream: Node3D in _fountain_streams:
		stream.scale.y = 1.0 + 0.15 * sin(time * 6.0)


## Checker pattern whose cell edges fall exactly on terrain grid lines (`size` must be a multiple of the grid step), so every triangle lies inside one cell and the boundaries are straight.
func _checker(x: float, z: float, size: float) -> bool:
	var origin_x: float = BuffetLayout.MIN_CORNER.x - 2.0 * BuffetLayout.TERRAIN_STEP
	var origin_z: float = BuffetLayout.MIN_CORNER.y - 2.0 * BuffetLayout.TERRAIN_STEP
	return (int(floorf((x - origin_x) / size)) + int(floorf((z - origin_z) / size))) % 2 == 0
