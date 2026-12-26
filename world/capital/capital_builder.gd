class_name CapitalBuilder
extends ZoneMap
## Turns the `CapitalLayout` into meshes and answers the `ZoneMap` queries (walkability, line of sight, anchors, chests, enemy
## homes, areas, the minimap's extent). The look depends on the story state: the broken services (the Beefcake blackout, the
## Gourmand shuttered stalls, the Necrocrat restless graves, the Refusemancer heaps), whether the gate is open, which rifts are
## sealed, and whether Primm has fallen (the facade crumbles, the citizens are free). See `docs/design/story_bible.md` Part 10.

const M = preload("res://world/capital/capital_materials.gd")
const P = preload("res://world/capital/capital_props.gd")
const B = preload("res://world/buffet/buffet_props.gd")
## Everything south of this z is the underground hideout: it lives on visual layer 2 so the sun does not light it.
const CREASE_Z: float = 128.0
const CREASE_LAYER: int = 2
## Batch 11 (Nov 2): the painted texture of the Crease's walls.
const CREASE_BRICK: String = "crease_brick"

var layout: CapitalLayout = CapitalLayout.new()
var root: Node3D
var story: ZoneStoryText
var time: float = 0.0
## While false the gate barrier blocks the opening (set from the flag by the scene, flipped by `open_gate`).
var gate_open: bool = false
## The story state the look depends on (read from the Session when built).
var ctx: Dictionary = {}
var prop_nodes: Dictionary = {}
## The great wall's pieces and their boxes (`CapitalScene` hides a faded piece that blocks the lens, VD-22).
var great_wall: Array[Node3D] = []
var great_wall_boxes: Array[AABB] = []
## The sides pass (perf): the plazas' statics (the gilded statues, the side fountains, the gate piers) merge into ONE batch per material for the
## whole city before the cell merge (they never fade; in 16 m cells each cost a draw call per material per cell).
var _plaza_statics: Node3D
## The restored districts' lights (district area id -> Array of OmniLight3D). Dec 16: the welcome that flickered them on is gone
## (Part A7); the walk smoke still checks that they are built.
var district_lights: Dictionary = {}
var rift_nodes: Dictionary = {}
## The land round the map (CapitalRim): its distance field and its dressing counts (tests, the report).
var rim: CapitalRim
var rim_ruins: CapitalRimRuins
var crease: CapitalCrease
## The x of the two corner towers where the great wall meets the city's side walls.
const CORNER_TOWERS: Array[float] = [0.5, 119.5]

var _buckets: Dictionary = {}
var _spinners: Array[Node3D] = []
var _orbits: Array[Node3D] = []
var _rift_discs: Array[MeshInstance3D] = []
var _rift_cores: Array[Node3D] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _barrier: Node3D


func build(parent: Node3D) -> void:
	use_solid_mask("final")  # Dec 26 (Part B): what draws stops the hero (SolidMask)
	_rng.seed = 4242
	layout.build()
	LoadTiming.detail("capital: layout.build")
	story = ZoneStoryText.for_zone(CapitalZone.ID)
	ctx = story_context()
	CapitalKit.freed_city = bool(ctx.get("final", false))  # Overnight Nov 17: every regime banner in the city is a freed one after Primm
	CapitalKit._freed_turn = 0
	gate_open = bool(Session.flags.get(str(CapitalZone.FLAG_GATE_OPEN), false)) or bool(ctx.get("final", false))
	root = Node3D.new()
	root.name = "Capital"
	parent.add_child(root)
	_plaza_statics = Node3D.new()
	_plaza_statics.name = "PlazaStatics"
	root.add_child(_plaza_statics)
	_build_ground()
	LoadTiming.detail("capital: _build_ground")
	_build_buildings()
	LoadTiming.detail("capital: _build_buildings")
	_build_boundaries()
	LoadTiming.detail("capital: _build_boundaries")
	_build_skyline()
	LoadTiming.detail("capital: _build_skyline")
	_build_landmarks()
	LoadTiming.detail("capital: _build_landmarks")
	_build_props()
	LoadTiming.detail("capital: _build_props")
	_build_signs()
	LoadTiming.detail("capital: _build_signs")
	_build_rifts()
	LoadTiming.detail("capital: _build_rifts")
	_build_cracks()
	LoadTiming.detail("capital: _build_cracks")
	_build_chests()
	LoadTiming.detail("capital: _build_chests")
	_finish_layers()
	LoadTiming.detail("capital: _finish_layers")
	_index_obstacles()
	LoadTiming.detail("capital: _index_obstacles")
	# the repeated kit models (the identical row, the mausoleums, the Reek's yards, the ruins, the rifts' ground, the crystals) merge by material
	# and 16 m cell: a few dozen draw calls instead of hundreds (the iGPU is bound by draw calls); they cast no shadow, which the flat noon wants
	KitBatch.merge_static(_plaza_statics, 4096.0)
	KitBatch.merge_static(root)
	LoadTiming.detail("capital: KitBatch.merge_static")


## The world state the look depends on, from the Session's flags.
static func story_context() -> Dictionary:
	var freed: Dictionary = {}
	for zone_id: String in ZoneDefs.ids():
		freed[zone_id] = ZoneCompletion.is_completed(Session.flags, zone_id)
	return {
		"free": freed,
		"dark": CapitalDebuffs.darkness(Session.flags),
		"final": bool(Session.flags.get(str(CapitalZone.FLAG_FREED), false)),
	}


func _is_free(zone_id: String) -> bool:
	return bool((ctx.get("free", {}) as Dictionary).get(zone_id, false)) or bool(ctx.get("final", false))


# ---- Queries (the ZoneMap interface) -----------------------------------------------------------------


func anchor(anchor_name: String) -> Vector3:
	return layout.anchors.get(anchor_name, Vector3.ZERO) as Vector3


func has_anchor(anchor_name: String) -> bool:
	return layout.anchors.has(anchor_name)


func chest_positions() -> Dictionary:
	return layout.chests


func enemy_spawns() -> Array[Dictionary]:
	return layout.enemy_spawns


func area_at(pos: Vector3) -> Array[String]:
	var area: CapitalLayout.Area = layout.area_at(pos.x, pos.z)
	if area == null:
		return [] as Array[String]
	return [area.id, area.title] as Array[String]


func is_floor_at(pos: Vector3) -> bool:
	var cell: Vector2i = layout.cell_of(pos.x, pos.z)
	return layout.cell_at(cell.x, cell.y) == CapitalLayout.Cell.GROUND


## Footsteps by the floor kind: ash and dead grass outside, cobbled roads, the pastel plaza and white paving inside, lawns, soil, grating.
func surface_at(pos: Vector3) -> StringName:
	var cell: Vector2i = layout.cell_of(pos.x, pos.z)
	match layout.floor_at(cell.x, cell.y):
		CapitalLayout.Floor.GRAVEL:
			return &"gravel"
		CapitalLayout.Floor.ROAD, CapitalLayout.Floor.HUB:
			return &"cobble"
		CapitalLayout.Floor.PLAZA, CapitalLayout.Floor.TILE:
			return &"pastel"
		CapitalLayout.Floor.LAWN, CapitalLayout.Floor.GRASS:
			return &"grass"
		CapitalLayout.Floor.SOIL:
			return &"dirt"
		CapitalLayout.Floor.METAL:
			return &"metal"
		CapitalLayout.Floor.GRAY, CapitalLayout.Floor.DEAD:
			return &"ash"
	return &"stone"


func map_bounds() -> Rect2:
	return Rect2(float(CapitalLayout.GRID_X0), 0.0, float(CapitalLayout.W), float(CapitalLayout.H))


func add_blocker(pos: Vector3, radius: float) -> void:
	_add_obstacle(Vector3(pos.x, pos.z, radius))


func is_walkable(pos: Vector3, body_radius: float = StorybookScale.BODY_RADIUS) -> bool:
	if masked(pos):
		return false
	for offset: Vector2 in [Vector2.ZERO, Vector2(body_radius, 0.0), Vector2(-body_radius, 0.0), Vector2(0.0, body_radius), Vector2(0.0, -body_radius)]:
		var cell: Vector2i = layout.cell_of(pos.x + offset.x, pos.z + offset.y)
		if layout.cell_at(cell.x, cell.y) != CapitalLayout.Cell.GROUND:
			return false
	if _hits_obstacle(pos, body_radius):
		return false
	if not gate_open and _hits_gate(pos, body_radius):
		return false
	return true


## Enemies also stay out of the rifts.
func is_enemy_walkable(pos: Vector3, body_radius: float = 0.25) -> bool:
	if not is_walkable(pos, body_radius):
		return false
	for entry: Dictionary in CapitalRifts.all():
		if CapitalRifts.is_sealed(Session.flags, str(entry["id"])):
			continue
		if Vector2(pos.x, pos.z).distance_to(Vector2(float(entry["x"]), float(entry["z"]))) <= float(entry["radius"]) + 0.9:
			return false
	return true


func has_line_of_sight(a: Vector3, b: Vector3) -> bool:
	var steps: int = maxi(1, int(a.distance_to(b) / 0.6))
	for index: int in range(steps + 1):
		var point: Vector3 = a.lerp(b, float(index) / float(steps))
		var cell: Vector2i = layout.cell_of(point.x, point.z)
		if layout.cell_at(cell.x, cell.y) != CapitalLayout.Cell.GROUND:
			return false
		if _hits_obstacle(point, 0.1):
			return false
	return true


## Lifts the gate barrier: the opening becomes walkable and the barrier slides up.
func open_gate() -> void:
	gate_open = true
	if _barrier != null:
		var tween: Tween = _barrier.create_tween()
		tween.tween_property(_barrier, "position:y", 4.5, 1.4)
		tween.tween_callback(func() -> void: _barrier.visible = false)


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
	for blocker: Vector3 in layout.gate_blockers:
		var reach: float = blocker.z + radius
		if Vector2(pos.x - blocker.x, pos.z - blocker.y).length_squared() < reach * reach:
			return true
	return false


func _index_obstacles() -> void:
	for obstacle: Vector3 in layout.obstacles:
		_add_obstacle(obstacle)


# ---- Ground ---------------------------------------------------------------------------------------------


static func _noise(x: float, z: float) -> float:
	return fposmod(sin(x * 12.9898 + z * 78.233) * 43758.5453, 1.0)


func _district_free(cx: int, cz: int) -> bool:
	var area: CapitalLayout.Area = layout.area_at(float(cx) + 0.5, float(cz) + 0.5)
	if area == null:
		return false
	match area.id:
		"reek":
			return _is_free("refusemancer")
		"grave":
			return _is_free("necrocrat")
		"transit":
			return _is_free("beefcake")
		"hungry":
			return _is_free("gourmand")
	return bool(ctx.get("final", false))


func _floor_color(kind: CapitalLayout.Floor, cx: int, cz: int) -> Color:
	var n: float = 0.5 + 0.5 * sin(float(cx) * 0.21 + sin(float(cz) * 0.17) * 2.0) * sin(float(cz) * 0.19 + float(cx) * 0.05)
	var checker: bool = (cx + cz) % 2 == 0
	var inside: bool = CapitalLayout.is_inside(float(cx) + 0.5, float(cz) + 0.5)
	var color: Color = M.ROAD
	if inside and kind != CapitalLayout.Floor.HUB:
		return _inside_color(kind, cx, cz, n, checker)
	match kind:
		CapitalLayout.Floor.GRAVEL:
			# barren, cracked wasteland: dry ash-tan ground with dark crack cells and the odd pale bone-dry patch
			color = Color(0.55, 0.5, 0.4).lerp(Color(0.38, 0.34, 0.3), n * 0.8)
			if (cx * 5 + cz * 3) % 13 == 0 or (cx * 3 - cz * 4 + 400) % 17 == 0:  # thin diagonal cracks
				color = color.darkened(0.16)
		CapitalLayout.Floor.ROAD:
			color = M.ROAD.lerp(Color(0.28, 0.28, 0.33), n * 0.6)
		CapitalLayout.Floor.PLAZA:
			color = M.PLAZA_STONE.lerp(Color(0.7, 0.68, 0.62), 0.25 if checker else 0.0)
		CapitalLayout.Floor.LAWN:
			var stripe: bool = (cx / 2) % 2 == 0
			color = M.LAWN_GREEN * (1.0 if stripe else 0.88)
		CapitalLayout.Floor.GRAY:
			color = Color(0.4, 0.4, 0.45).lerp(Color(0.3, 0.3, 0.34), n)
		CapitalLayout.Floor.SOIL:
			color = M.SOIL.lerp(Color(0.24, 0.2, 0.17), n)
		CapitalLayout.Floor.METAL:
			color = M.METAL.darkened(0.25).lerp(Color(0.32, 0.34, 0.4), 0.3 if checker else 0.0)
		CapitalLayout.Floor.TILE:
			color = M.TILE_A if checker else M.TILE_B
		CapitalLayout.Floor.HUB:
			color = M.HUB_WOOD.lerp(Color(0.3, 0.2, 0.14), 0.5 if cz % 2 == 0 else 0.0)
		CapitalLayout.Floor.GRASS:
			color = Color(0.3, 0.45, 0.25)
		CapitalLayout.Floor.DEAD:
			color = Color(0.35, 0.3, 0.25)
	if _district_free(cx, cz):
		# A freed district is warmer and livelier (greens in the Reek, bright tiles in the Hungry Quarter...).
		color = color.lerp(Color(0.85, 0.8, 0.6), 0.25)
		if kind == CapitalLayout.Floor.SOIL:
			color = color.lerp(Color(0.3, 0.55, 0.25), 0.35)
	return color


## Inside the walls everything is idyllic (Brief 13): lush striped lawns, clean cream streets, pastel paving. The districts keep a faint hint of their
## identity (a slightly different tone) so the map still reads, but nothing looks broken from the ground.
func _inside_color(kind: CapitalLayout.Floor, cx: int, cz: int, n: float, checker: bool) -> Color:
	var stripe: bool = (cx / 2) % 2 == 0
	match kind:
		CapitalLayout.Floor.ROAD:
			return Color(0.92, 0.88, 0.8).lerp(Color(0.86, 0.82, 0.76), 0.5 if ((cx >> 1) + (cz >> 1)) % 2 == 0 else 0.0)
		CapitalLayout.Floor.PLAZA:
			# the rebuild: a crisp 2 m checker of pink, sage and cream on the plazas and the boulevard (the target's paving)
			var big: int = ((cx >> 1) + (cz >> 1)) % 3
			return [Color(0.96, 0.8, 0.84), Color(0.8, 0.9, 0.82), Color(0.98, 0.94, 0.86)][big]
		CapitalLayout.Floor.LAWN:
			return Color(0.3, 0.7, 0.32) * (1.0 if stripe else 0.88)
		CapitalLayout.Floor.SOIL:
			return Color(0.28, 0.64, 0.3) * (1.0 if stripe else 0.9)
		CapitalLayout.Floor.GRAY:
			return Color(0.84, 0.8, 0.78).lerp(Color(0.78, 0.74, 0.74), 0.5 if checker else 0.0)
		CapitalLayout.Floor.METAL:
			return Color(0.8, 0.84, 0.88).lerp(Color(0.72, 0.78, 0.84), 0.5 if checker else 0.0)
		CapitalLayout.Floor.TILE:
			return Color(0.98, 0.86, 0.9) if checker else Color(0.86, 0.94, 0.9)
	return Color(0.4, 0.8, 0.32)


func _build_ground() -> void:
	_build_ground_mesh(Rect2i(CapitalLayout.GRID_X0, 0, CapitalLayout.W, int(CREASE_Z)), 1, "Ground")
	_build_ground_mesh(Rect2i(CapitalLayout.GRID_X0, int(CREASE_Z), CapitalLayout.W, CapitalLayout.H - int(CREASE_Z)), CREASE_LAYER, "CreaseGround")
	# Beyond the map: dusty wasteland south of the wall, lush meadow north of it (so the void is never the sky and each side keeps its mood to the horizon).
	var wall: float = float(CapitalLayout.WALL_Z0)
	# (the Capital pass: west of the city, where the hidden strip runs along its wall, is the wasteland too)
	var west: float = -1.3
	for half: Array in [["Wasteland", Color(0.6, 0.55, 0.44), Rect2(-290.0, wall, 700.0, 340.0)], ["WastelandWest", Color(0.6, 0.55, 0.44), Rect2(-290.0, wall - 340.0, west + 290.0, 340.0)], ["Meadow", Color(0.3, 0.7, 0.28), Rect2(west, wall - 340.0, 410.0 - west, 340.0)]]:
		var area: Rect2 = half[2] as Rect2
		var plane: MeshInstance3D = MeshInstance3D.new()
		var mesh: PlaneMesh = PlaneMesh.new()
		mesh.size = area.size
		plane.mesh = mesh
		plane.material_override = M.flat(half[1] as Color)
		plane.position = Vector3(area.get_center().x, -0.4, area.get_center().y)
		plane.name = str(half[0])
		plane.set_meta(&"no_range_cull", true)
		plane.set_meta(&"no_occlusion_fade", true)
		root.add_child(plane)


func _build_ground_mesh(rect: Rect2i, layer: int, node_name: String) -> void:
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for cz: int in range(rect.position.y, rect.end.y):
		for cx: int in range(rect.position.x, rect.end.x):
			var kind: CapitalLayout.Floor = layout.floor_at(cx, cz)
			if layout.cell_at(cx, cz) == CapitalLayout.Cell.VOID and kind == CapitalLayout.Floor.NONE:
				continue  # (a void cell with a floor is a view floor: the road beyond the edge)
			var color: Color = _floor_color(kind, cx, cz)
			var x: float = float(cx)
			var z: float = float(cz)
			var p00: Vector3 = Vector3(x, 0.0, z)
			var p10: Vector3 = Vector3(x + 1.0, 0.0, z)
			var p01: Vector3 = Vector3(x, 0.0, z + 1.0)
			var p11: Vector3 = Vector3(x + 1.0, 0.0, z + 1.0)
			for tri: Array in [[p00, p10, p11], [p00, p11, p01]]:
				for point: Vector3 in tri:
					surface.set_color(color)
					surface.set_normal(Vector3.UP)
					surface.add_vertex(point)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = surface.commit()
	instance.material_override = M.terrain()
	instance.name = node_name
	instance.layers = layer
	# one mesh for the whole floor: the zone's 48 m range cull measures to its centre, so it never culls or fades
	instance.set_meta(&"no_range_cull", true)
	instance.set_meta(&"no_occlusion_fade", true)
	root.add_child(instance)


# ---- Buildings --------------------------------------------------------------------------------------------


func _box(parent: Node3D, size: Vector3, material: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	return B.box(parent, size, material, pos, rot_deg)


func _build_buildings() -> void:
	var houses: Array[CapitalLayout.Building] = []
	for building: CapitalLayout.Building in layout.buildings:
		if building.style in ["house", "shop"]:
			houses.append(building)  # the rebuild: grand townhouses in every state (loosened once Primm has fallen)
			continue
		var node: Node3D = _building_node(building)
		if node != null:
			node.name = "Building_%s" % building.style
			if building.style == "pier":
				_plaza_statics.add_child(node)
			else:
				root.add_child(node)
			if building.style in ["wall", "tower"] and building.district != "facade":
				great_wall.append(node)
				# (the towers stand out a metre to the south and 2.4 m over the wall, their spires higher)
				great_wall_boxes.append(AABB(Vector3(building.rect.position.x, 0.0, building.rect.position.y), Vector3(building.rect.size.x, building.height + 3.0, building.rect.size.y + 1.0)).grow(0.6))
				if building.style == "wall":  # A6: the body, not the towers on its outer face (the hero outside by a tower stood in the mesh box)
					CapitalLandmarks.set_occlusion_box(node, AABB(Vector3(building.rect.position.x, 0.0, building.rect.position.y), Vector3(building.rect.size.x, building.height, building.rect.size.y)))
	LoadTiming.detail("capital: buildings (not houses)")
	_build_houses(houses)
	LoadTiming.detail("capital: houses")


## Flags every mesh under `node` (body and detail) for `KitBatch.merge_static`.
static func _batch_all(node: Node) -> void:
	for mesh: Node in node.find_children("*", "MeshInstance3D", true, false):
		mesh.set_meta(&"kit_static", true)


## Flags the kit model's main mesh under `node` for `KitBatch.merge_static` (built once, never changed at run time).
static func _batchable(node: Node) -> void:
	for mesh: Node in node.find_children("Body", "MeshInstance3D", true, false):
		mesh.set_meta(&"kit_static", true)


func _building_node(building: CapitalLayout.Building) -> Node3D:
	var node: Node3D = Node3D.new()
	var rect: Rect2 = building.rect
	var center: Vector3 = Vector3(rect.position.x + rect.size.x * 0.5, 0.0, rect.position.y + rect.size.y * 0.5)
	node.position = center
	var w: float = rect.size.x
	var d: float = rect.size.y
	var h: float = building.height
	var free: bool = _district_free(int(center.x), int(center.z))
	var final_state: bool = bool(ctx.get("final", false))
	var state: String = "restored" if free else "broken"
	match building.style:
		"wall":
			if building.district == "facade":
				_wall(node, w, d, h, true)
			else:
				# the front wall's pieces carry the towers on their outer face; its city face drops straight to the plaza's paving
				var towers: Array[float] = []
				for tower_x: float in CapitalLayout.WALL_TOWERS:
					if tower_x > rect.position.x + 3.0 and tower_x < rect.end.x - 3.0:
						towers.append(tower_x - center.x)
				node.add_child(CapitalLandmarks.wall_piece(w, h, d, int(rect.position.x), towers, Vector2(0.3, 0.0)))
		"tower":
			node.add_child(CapitalLandmarks.gate_tower(w, h, d))
		"spire":
			# the rebuild's slender towers (CapitalGrand.tower): blue spires round the plaza, pink at its north corners, gold-roofed by the forecourt
			var roof: String = ["roof_blue", "roof_pink", "gold"][building.variant % 3]
			node.add_child(CapitalGrand.tower(h, 1.1 if h < 20.0 else 1.35, roof, final_state))
			_batch_all(node)  # perf: a thin tower merges with its neighbours
		"pier":
			# the sides pass: the plaza corners' gate piers (a plinth, a pilaster, a gilded urn)
			node.add_child(CapitalSides.gate_pier(final_state))
			_batch_all(node)
		"castle":
			_box(node, Vector3(w, h, d), M.shiny(Color(0.52, 0.4, 0.46), 0.4), Vector3(0, h * 0.5, 0))
			_box(node, Vector3(w + 0.4, 0.5, d + 0.4), M.shiny(M.GOLD, 0.3), Vector3(0, h, 0))
		"ward":
			node.add_child(CapitalLandmarks.build({"id": "CAP-HERO-CORRECTION-WARD", "size": [w, h, d], "piece": _ward_piece(rect), "final": final_state}))
		"tram":
			_tram(node, w, d, h)
		"shed":
			node.add_child(CapitalLandmarks.build({"id": "CAP-HERO-TRAM-SHED", "size": [w, h, d], "state": state}))
		"shop":
			node.add_child(CapitalDistricts.storefront(Vector3(w, h, d), building.variant, final_state))
		"stall":
			# the identical row faces its lane: the west row looks east, the east row west (the model's front is its local +z)
			var house: Node3D = CapitalLandmarks.build({"id": "CAP-HERO-IDENTICAL-ROW", "size": [d, h, w], "state": state, "final": final_state, "seed": building.variant})
			house.rotation_degrees.y = 90.0 if center.x < 100.0 else -90.0
			node.add_child(house)
			_batch_all(node)  # perf: the long shop-houses stand beside the lane, never between the trailing camera and the hero
		"factory":
			_factory(node, w, d, h, free or not bool(ctx.get("dark", false)))
		"crypt":
			node.add_child(CapitalLandmarks.build({"id": "CAP-HERO-GRAVE-ROW", "size": [w, h, d], "state": state, "final": final_state}))
			_batch_all(node)  # perf: against the north wall, never between the camera and the hero
		"house":
			# Primm has fallen: the identical houses stand as the old kingdom's ruins they were built over (kit masonry, a slumped roof)
			node.add_child(CapitalLandmarks.ruined_house(w, h, d, building.lean + 4.0, int(rect.position.x + rect.position.y)))
		_:
			if building.district == "refusemancer":
				# the Reek's houses face south (their fronts to the camera); they stand between the trailing camera and a hero north of them, so
				# they are never batched: the occlusion fader dims one house at a time
				node.add_child(CapitalLandmarks.build({"id": "CAP-HERO-THE-REEK", "size": [w, h, d], "state": state, "final": final_state, "seed": int(rect.position.x * 7.0 + rect.position.y)}))
			else:
				# the ruined outpost's fallen guardhouses, from the kit (pale crumbling brick, a slumped broken roof, the outpost sheet's doors and windows)
				node.add_child(CapitalLandmarks.ruined_house(w, h, d, building.lean, int(rect.position.x)))
	node.rotation_degrees.y = 0.0
	if free:
		var area: CapitalLayout.Area = layout.area_at(center.x, center.z)
		if area != null:
			for model: Node in node.get_children():
				for light: Variant in model.get_meta("lights", []) as Array:
					var list: Array = district_lights.get(area.id, []) as Array
					list.append(light)
					district_lights[area.id] = list
	if building.style == "ruin" and building.district != "refusemancer":
		_batchable(node)
	if building.style in ["wall", "tower"]:
		# the great wall dominates every outside view: its long pieces never range-cull (they still fade when they hide the hero)
		CapitalLandmarks.mark_view(node, true)
	return node


## Which piece of the Correction Ward's compound a "ward" wall is (`CapitalDistricts.ward_piece`): the long north one is the Ward's front.
static func _ward_piece(rect: Rect2) -> String:
	if rect.size.x >= 20.0:
		return "north"
	if rect.size.x > rect.size.y:
		return "south_w" if rect.get_center().x < 101.0 else "south_e"
	return "side_w" if rect.get_center().x < 101.0 else "side_e"


## A crumbling building: leaning walls, a bite out of the top, dark windows, rubble. A freed district is upright and lit.
func _ruined(node: Node3D, w: float, d: float, h: float, lean: float, color: Color, repaired: bool) -> void:
	var body_color: Color = color if not repaired else color.lightened(0.18)
	var body: MeshInstance3D = _box(node, Vector3(w, h, d), M.flat(body_color), Vector3(0, h * 0.5, 0))
	if not repaired:
		body.rotation_degrees.z = lean * 0.6
		body.position.y = h * 0.5 - absf(lean) * 0.03
	var top_w: float = w * 0.55
	_box(node, Vector3(top_w, h * 0.35, d * 0.7), M.flat(body_color.darkened(0.18)), Vector3(-w * 0.18, h + (0.0 if repaired else -h * 0.08), 0.0), Vector3(0, 0, lean if not repaired else 0.0))
	if repaired:
		_box(node, Vector3(w + 0.5, 0.4, d + 0.5), M.flat(M.STONE_DARK), Vector3(0, h + h * 0.35, 0))
	var cols: int = maxi(1, int(w / 2.2))
	for index: int in range(cols):
		var wx: float = -w * 0.5 + (float(index) + 0.5) * w / float(cols)
		var lit: bool = repaired or (index + int(w)) % 4 == 0
		var window_material: StandardMaterial3D = M.glow(Color(1.0, 0.8, 0.45), 1.4) if repaired else (M.glow(Color(0.7, 0.35, 1.0), 1.2) if lit else M.flat(M.SOOT))
		_box(node, Vector3(0.7, 0.9, 0.06), window_material, Vector3(wx, h * 0.6, d * 0.5 + 0.02))
	if not repaired:
		for index: int in range(4):
			var size: Vector3 = Vector3(_rng.randf_range(0.4, 1.0), _rng.randf_range(0.3, 0.7), _rng.randf_range(0.4, 1.0))
			_box(node, size, M.flat(body_color.darkened(0.25)), Vector3(_rng.randf_range(-w * 0.6, w * 0.6), size.y * 0.5, d * 0.5 + _rng.randf_range(0.2, 1.0)), Vector3(0, _rng.randf_range(0, 90), _rng.randf_range(-12, 12)))


func _wall(node: Node3D, w: float, d: float, h: float, is_facade: bool) -> void:
	if is_facade:
		_box(node, Vector3(w, h, d), M.shiny(M.WHITE, 0.3), Vector3(0, h * 0.5, 0))
		_box(node, Vector3(w + 0.1, 0.18, d + 0.12), M.shiny(M.GOLD, 0.3), Vector3(0, h + 0.05, 0))
		return
	_box(node, Vector3(w, h, d), M.flat(Color(0.6, 0.55, 0.5)), Vector3(0, h * 0.5, 0))
	var along_x: bool = w >= d
	var length: float = w if along_x else d
	var count: int = int(length / 1.8)
	for index: int in range(count):
		var offset: float = -length * 0.5 + (float(index) + 0.5) * length / float(count)
		var merlon: Vector3 = Vector3(offset, h + 0.4, 0.0) if along_x else Vector3(0.0, h + 0.4, offset)
		_box(node, Vector3(1.0, 0.8, d + 0.2) if along_x else Vector3(w + 0.2, 0.8, 1.0), M.flat(Color(0.5, 0.46, 0.43)), merlon)


func _tower(node: Node3D, w: float, d: float, h: float) -> void:
	_box(node, Vector3(w, h, d), M.flat(Color(0.36, 0.35, 0.42)), Vector3(0, h * 0.5, 0))
	_box(node, Vector3(w + 0.8, 0.8, d + 0.8), M.flat(Color(0.3, 0.29, 0.36)), Vector3(0, h, 0))
	var roof: MeshInstance3D = B.mesh_at(node, P._prism(w + 1.2, 3.4, d + 1.2), M.shiny(M.GOLD, 0.35), Vector3(0, h + 2.5, 0))
	roof.name = "TowerRoof"
	_box(node, Vector3(0.9, 1.2, 0.1), M.glow(Color(1.0, 0.8, 0.45), 1.4), Vector3(0, h * 0.6, d * 0.5 + 0.02))


func _tram(node: Node3D, w: float, d: float, h: float) -> void:
	_box(node, Vector3(w, h, d), M.flat(Color(0.5, 0.28, 0.2)), Vector3(0, h * 0.5 + 0.3, 0))
	for index: int in range(5):
		_box(node, Vector3(1.4, 0.8, 0.06), M.glow(Color(0.5, 0.55, 0.6), 0.2), Vector3(-w * 0.4 + 2.0 * float(index), h * 0.7 + 0.3, d * 0.5 + 0.02))
	_box(node, Vector3(w, 0.2, d + 0.4), M.flat(M.STONE_DARK), Vector3(0, h + 0.4, 0))


func _shop(node: Node3D, building: CapitalLayout.Building) -> void:
	var w: float = building.rect.size.x
	var d: float = building.rect.size.y
	var h: float = building.height
	var final_state: bool = bool(ctx.get("final", false))
	_box(node, Vector3(w, h, 0.5 if not final_state else d), M.flat(M.WHITE if not final_state else Color(0.8, 0.76, 0.74)), Vector3(0, h * 0.5, -d * 0.5 + 0.25) if not final_state else Vector3(0, h * 0.5, 0))
	var awning_color: Color = [Color(0.9, 0.3, 0.35), Color(0.3, 0.55, 0.9)][building.variant % 2]
	_box(node, Vector3(w + 0.3, 0.25, 1.2), M.flat(awning_color), Vector3(0, h * 0.62, -d * 0.5 + 0.9), Vector3(14, 0, 0))
	_box(node, Vector3(1.4, 2.0, 0.06), M.flat(Color(0.3, 0.5, 0.65)), Vector3(0, 1.0, -d * 0.5 + 0.52))
	_box(node, Vector3(1.2, 0.9, 0.06), M.flat(Color(0.7, 0.9, 1.0)), Vector3(-1.2, 1.6, -d * 0.5 + 0.52))


func _build_houses(houses: Array[CapitalLayout.Building]) -> void:
	if houses.is_empty():
		return
	# The rebuild (Nov 1, docs/art/capital_rebuild_nov1.md): grand townhouses (CapitalGrand.townhouse) on the sixteen footprints, mirrored about the
	# avenue: the inner columns three storeys, the outer four (the skyline steps up away from the boulevard and nothing near the camera hides the
	# hero); each row its own roof and accent, identical across the axis; the same door card on every house but the one that differs (index 6);
	# the plaza-side pair are the painted storefronts' doors. One mesh per house, so the occlusion fader dims one house, never a row. One banner
	# on the whole boulevard hangs a degree and a half off (the wrong detail only the observant notice).
	var final_state: bool = bool(ctx.get("final", false))
	var roofs: Array[String] = ["hip", "mansard", "gable", "hip"]
	var accents: Array[String] = ["pink", "sage", "lavender", "blue"]
	for index: int in range(houses.size()):
		var house: CapitalLayout.Building = houses[index]
		var rect: Rect2 = house.rect
		var column: int = index / 4
		var row: int = index % 4
		var inner: bool = column == 1 or column == 2
		var door: String = "CAP-SHEET-DOORS-01"
		if house.style == "shop":
			door = "CAP-SHEET-DOORS-03" if house.variant % 2 == 1 else "CAP-SHEET-DOORS-02"
		elif index == 6:
			door = "CAP-SHEET-DOORS-05"
		var spec: Dictionary = {"w": rect.size.x, "d": rect.size.y, "storeys": 4 if inner else 5, "bays": 3, "accent": accents[row], "roof": roofs[row],
			"balcony": true, "pediment": row != 1, "door": door, "final": final_state, "banner_roll": 1.5 if index == 9 else 0.0}
		var node: Node3D = CapitalGrand.townhouse(spec)
		node.name = "Townhouse_%d" % index
		node.position = Vector3(rect.get_center().x, 0.0, rect.get_center().y)
		root.add_child(node)
		if not inner:
			# perf: the second rank merges by material and cell (it never stands between the trailing camera and the hero on the avenue or in the alleys)
			_batch_all(node)
		if final_state:
			for light: Variant in node.get_meta("lights", []) as Array:
				var list: Array = district_lights.get("approach", []) as Array
				list.append(light)
				district_lights["approach"] = list


## The layout pass's stand-in houses (kept for reference; the kit houses replaced them in the art pass).
func _build_houses_stand_in(houses: Array[CapitalLayout.Building]) -> void:
	if houses.is_empty():
		return
	var bodies: MultiMesh = _multimesh(BoxMesh.new(), houses.size(), false)
	var roofs: MultiMesh = _multimesh(P._prism(1.0, 1.0, 1.0), houses.size(), false)
	var doors: MultiMesh = _multimesh(BoxMesh.new(), houses.size() * 3, false)
	for index: int in range(houses.size()):
		var house: CapitalLayout.Building = houses[index]
		var rect: Rect2 = house.rect
		var center: Vector3 = Vector3(rect.position.x + rect.size.x * 0.5, 0.0, rect.position.y + rect.size.y * 0.5)
		bodies.set_instance_transform(index, Transform3D(Basis.IDENTITY.scaled(Vector3(rect.size.x, house.height, rect.size.y)), center + Vector3(0, house.height * 0.5, 0)))
		roofs.set_instance_transform(index, Transform3D(Basis.IDENTITY.scaled(Vector3(rect.size.x + 0.7, 1.5, rect.size.y + 0.7)), center + Vector3(0, house.height + 0.75, 0)))
		doors.set_instance_transform(index * 3, Transform3D(Basis.IDENTITY.scaled(Vector3(0.8, 1.7, 0.1)), center + Vector3(0, 0.85, rect.size.y * 0.5 + 0.02)))
		doors.set_instance_transform(index * 3 + 1, Transform3D(Basis.IDENTITY.scaled(Vector3(0.7, 0.8, 0.1)), center + Vector3(-1.3, 1.9, rect.size.y * 0.5 + 0.02)))
		doors.set_instance_transform(index * 3 + 2, Transform3D(Basis.IDENTITY.scaled(Vector3(0.7, 0.8, 0.1)), center + Vector3(1.3, 1.9, rect.size.y * 0.5 + 0.02)))
	_add_multimesh(bodies, M.shiny(M.WHITE, 0.4), "HouseBodies")
	_add_multimesh(roofs, M.shiny(M.ROOF_RED, 0.4), "HouseRoofs")
	_add_multimesh(doors, M.glow(Color(1.0, 0.85, 0.5), 0.7), "HouseDoors")


func _stall(node: Node3D, w: float, d: float, h: float, open: bool) -> void:
	_box(node, Vector3(w, h, d), M.flat(Color(0.5, 0.42, 0.36) if not open else Color(0.78, 0.6, 0.4)), Vector3(0, h * 0.5, 0))
	var awning_colors: Array[Color] = [Color(0.9, 0.3, 0.3), Color(0.95, 0.85, 0.3), Color(0.3, 0.7, 0.4)]
	for index: int in range(5):
		var stripe: Color = awning_colors[index % 3] if open else Color(0.36, 0.34, 0.34)
		_box(node, Vector3(w / 5.0, 0.12, 1.4), M.flat(stripe), Vector3(-w * 0.4 + float(index) * w / 5.0, h + 0.1, d * 0.5 + 0.55), Vector3(18, 0, 0))
	if open:
		_box(node, Vector3(w * 0.8, 0.1, 0.8), M.flat(M.WOOD), Vector3(0, 1.0, d * 0.5 + 0.4))
		for index: int in range(4):
			B.ball(node, 0.18, M.flat([Color(0.9, 0.3, 0.2), Color(0.95, 0.8, 0.2), Color(0.4, 0.7, 0.3), Color(0.9, 0.5, 0.2)][index]), Vector3(-w * 0.3 + 0.55 * float(index), 1.25, d * 0.5 + 0.4))
		B.ball(node, 0.22, M.glow(M.LANTERN, 2.4), Vector3(-w * 0.45, h + 0.5, d * 0.5 + 0.5))
		B.ball(node, 0.22, M.glow(M.LANTERN, 2.4), Vector3(w * 0.45, h + 0.5, d * 0.5 + 0.5))
		B.steam(node, Vector3(0, h + 0.3, d * 0.2), 8, 0.2, 0.9)
	else:
		_box(node, Vector3(w * 0.9, h * 0.6, 0.1), M.flat(Color(0.2, 0.2, 0.22)), Vector3(0, h * 0.4, d * 0.5 + 0.06))
		_box(node, Vector3(w * 0.9, 0.12, 0.14), M.flat(M.WOOD_DARK), Vector3(0, h * 0.45, d * 0.5 + 0.14), Vector3(0, 0, 25))
		_box(node, Vector3(w * 0.9, 0.12, 0.14), M.flat(M.WOOD_DARK), Vector3(0, h * 0.45, d * 0.5 + 0.14), Vector3(0, 0, -25))


func _factory(node: Node3D, w: float, d: float, h: float, lit: bool) -> void:
	_box(node, Vector3(w, h, d), M.flat(Color(0.34, 0.37, 0.44)), Vector3(0, h * 0.5, 0))
	_box(node, Vector3(w + 0.3, 0.3, d + 0.3), M.flat(M.STONE_DARK), Vector3(0, h, 0))
	B.cylinder(node, 0.45, 0.55, h * 0.9, M.flat(Color(0.28, 0.28, 0.32)), Vector3(w * 0.3, h + h * 0.4, -d * 0.2), 10)
	_box(node, Vector3(w * 0.5, h * 0.55, 0.08), M.flat(Color(0.2, 0.22, 0.28)), Vector3(0, h * 0.28, d * 0.5 + 0.03))
	for index: int in range(3):
		_box(node, Vector3(w * 0.22, 0.2, 0.06), M.glow(Color(0.4, 0.8, 1.0), 2.0) if lit else M.flat(Color(0.18, 0.2, 0.24)), Vector3(-w * 0.3 + float(index) * w * 0.3, h * 0.82, d * 0.5 + 0.03))


func _crypt(node: Node3D, w: float, d: float, h: float, free: bool) -> void:
	_box(node, Vector3(w, h, d), M.flat(Color(0.5, 0.5, 0.54)), Vector3(0, h * 0.5, 0))
	B.mesh_at(node, P._prism(w + 0.6, 1.4, d + 0.6), M.flat(Color(0.42, 0.42, 0.46)), Vector3(0, h + 0.7, 0))
	_box(node, Vector3(1.2, 2.2, 0.1), M.flat(Color(0.1, 0.1, 0.12)), Vector3(0, 1.1, d * 0.5 + 0.03))
	var glow_color: Color = Color(1.0, 0.8, 0.4) if free else Color(0.5, 1.0, 0.7)
	B.ball(node, 0.2, M.glow(glow_color, 2.0), Vector3(w * 0.38, 1.8, d * 0.5 + 0.3))
	if not free:
		B.ball(node, 0.5, M.translucent(Color(0.5, 1.0, 0.7), 0.18, 0.8), Vector3(0, h + 1.2, 0))


func _multimesh(mesh: Mesh, count: int, use_colors: bool) -> MultiMesh:
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = use_colors
	multimesh.mesh = mesh
	multimesh.instance_count = count
	return multimesh


func _add_multimesh(multimesh: MultiMesh, material: Material, node_name: String) -> void:
	var holder: MultiMeshInstance3D = MultiMeshInstance3D.new()
	holder.multimesh = multimesh
	holder.material_override = material
	holder.name = node_name
	root.add_child(holder)


# ---- Boundaries and the castle ---------------------------------------------------------------------------


func _build_boundaries() -> void:
	var top: float = float(CapitalLayout.WALL_Z0)
	# The city's outer walls: north either side of the castle hill, west and east down to the great wall; the same flawless white kit wall as the
	# great wall (CAP-HERO-GREAT-WALL-GATE), one wall round the whole city. Their battered feet reach the city's paving on the inside (the hero
	# stops at the wall, never short of it) and the corner towers close the corners where they meet the great wall.
	var hill: Rect2i = CapitalLayout.HILL
	for span: Vector2 in [Vector2(0.0, float(hill.position.x)), Vector2(float(hill.end.x), 120.0)]:
		var north: Node3D = Node3D.new()
		north.name = "CityWallNorth"
		root.add_child(north)
		north.position = Vector3((span.x + span.y) * 0.5, 0.0, 0.5)
		var piece: Node3D = CapitalLandmarks.wall_piece(span.y - span.x, 9.0, 3.0, int(span.x) + 1, [] as Array[float], Vector2(0.3, 0.0))
		piece.rotation_degrees.y = 180.0
		north.add_child(piece)
		CapitalLandmarks.mark_view(north, true)
	# the west wall runs whole down the city's west side but for the small hidden hole at its foot (CapitalLayout.HOLE_Z0, the Capital pass, Part D)
	var hole_z0: float = float(CapitalLayout.HOLE_Z0)
	var hole_z1: float = hole_z0 + float(CapitalLayout.HOLE_W)
	for run: Vector3 in [Vector3(0.0, 0.0, hole_z0), Vector3(0.0, hole_z1, top), Vector3(119.0, 0.0, top)]:
		var side: Node3D = Node3D.new()
		side.name = "CityWallSide"
		root.add_child(side)
		side.position = Vector3(run.x, 0.0, (run.y + run.z) * 0.5)
		var side_piece: Node3D = CapitalLandmarks.wall_piece(2.5, 9.0, run.z - run.y, int(run.x + run.y) + 3, [] as Array[float], Vector2(0.3, 0.75))
		side_piece.rotation_degrees.y = 180.0 if run.x < 60.0 else 0.0  # the cracks start on the outer face, never inside the city
		side.add_child(side_piece)
		# the west wall never stands between the trailing camera and the hero: it never fades (a ghosted wall would show the hidden strip and hole)
		CapitalLandmarks.mark_view(side, run.x > 60.0)
		# Fable Nov 12c (A6): only the wall's body blocks the view (2.5 m thick), not the box round its buttresses - the east wall
		# faded away whole whenever the hero walked beside it
		# (its core: the hero can press against the battered foot, 0.6 m inside the body's face)
		CapitalLandmarks.set_occlusion_box(side, AABB(Vector3(run.x - 0.6, 0.0, run.y), Vector3(1.85, 9.0, run.z - run.y)))
	LoadTiming.detail("capital: walls")
	var hole: Node3D = CapitalLandmarks.hole_piece(hole_z1 - hole_z0, 9.0, 2.5, CapitalLayout.HOLE_HEIGHT)
	root.add_child(hole)
	hole.position = Vector3(0.0, 0.0, (hole_z0 + hole_z1) * 0.5)
	CapitalLandmarks.mark_view(hole)
	var tucked: Node3D = CapitalLandmarks.hole_dressing(Vector3(-1.4, 0.0, (hole_z0 + hole_z1) * 0.5))
	root.add_child(tucked)
	CapitalLandmarks.mark_view(tucked)
	for corner_x: float in CORNER_TOWERS:
		var corner: Node3D = CapitalLandmarks.corner_tower(4.0, 9.0)
		corner.name = "CornerTower"
		root.add_child(corner)
		corner.position = Vector3(corner_x, 0.0, float(CapitalLayout.WALL_Z1 + 1) - 2.0)
		CapitalLandmarks.mark_view(corner, true)
	# the sides pass (Nov 2): the walls' inner faces wear a blind arcade with engaged towers (CapitalSides)
	CapitalSides.wall_dressing(root, bool(ctx.get("final", false)))
	LoadTiming.detail("capital: wall dressing")
	# The land round the map (the Capital pass, Part B): rough ash ground rising from the walkable edge to ridges of rock, rubble and dead trees and
	# falling back to the plain under the haze, the road running on to Crosspath between the hills; dark pines beyond the city's other walls.
	LoadTiming.detail("capital: hole + towers")
	rim = CapitalRim.build(root, layout)
	LoadTiming.detail("capital: rim")
	# Fable Nov 12c (A6): the ruined kingdom on the ridges (house shells, ash walls, toppled statues, rubble mounds, crystal growths)
	rim_ruins = CapitalRimRuins.build(root, rim, 0.5 if GraphicsQuality.low_end else (0.65 if Settings.graphics_quality <= 0 else 1.0))
	LoadTiming.detail("capital: rim ruins")
	CapitalRim.pines(root)
	LoadTiming.detail("capital: pines")
	_build_rubble_rows()
	LoadTiming.detail("capital: rubble rows")
	# Fable Nov 12c (A8): the Crease is a cavern - rock walls on every side, a low rock ceiling (no sky, no castle backdrop), stalactites
	# and stalagmites, puddles, lantern pools and crystal glows (`CapitalCrease`). It replaces the four brick walls of the open yard.
	crease = CapitalCrease.build(root, GraphicsQuality.low_end)
	_set_layers(crease.root, CREASE_LAYER)
	LoadTiming.detail("capital: the Crease's cavern")


## Batch 15 pass (Part 3.5): the Capital's districts for the full map (M): every area of the layout by its title, areas that share a title
## joined (the Palace Approach is two rects), the Crease left out (it is the map's inset) and the hidden strip's sliver skipped.
func map_districts() -> Array[Dictionary]:
	var by_title: Dictionary = {}
	for area: CapitalLayout.Area in layout.areas:
		if area.id == "crease" or area.rect.size.x < 6:
			continue
		var rect: Rect2 = Rect2(area.rect)
		by_title[area.title] = (by_title[area.title] as Rect2).merge(rect) if by_title.has(area.title) and area.id != "rifts" else rect
	var result: Array[Dictionary] = []
	for title: String in by_title:
		result.append({"name": title.trim_prefix("The "), "rect": by_title[title] as Rect2})
	return result


## The Crease lies under the city: the map draws it as its own framed inset beside the surface map.
func map_inset() -> Dictionary:
	for area: CapitalLayout.Area in layout.areas:
		if area.id == "crease":
			return {"name": area.title, "note": "under the city", "rect": Rect2(area.rect).grow(1.0)}
	return {}


## Batch 15 (CAP-PROP-RUBBLE-ROW): a painted row of broken masonry and dead scrub along the edges that showed a bare strip of cracked dirt -
## the foot of the south wall inside the Reek and the Transit Yards (the bottom of both views), and the outskirts' south edge either side of
## the road, where the walkable ground meets the rim. One merged cut-out mesh, no shadow, not solid (it stands on the map's last half metre).
const RUBBLE_ROW: String = "CAP-PROP-RUBBLE-ROW"
const RUBBLE_ROW_HEIGHT: float = 1.05
## The rows: [x0, x1, z] (metres), each tiled with the card, every second one mirrored and a little taller.
const RUBBLE_ROWS: Array[Array] = [
	[2.5, 40.5, float(CapitalLayout.WALL_Z0) - 0.3], [80.5, 117.5, float(CapitalLayout.WALL_Z0) - 0.3],
	[2.5, 56.0, float(CapitalLayout.OUT_Z1) + 0.6], [64.0, 117.5, float(CapitalLayout.OUT_Z1) + 0.6],
]


func _build_rubble_rows() -> void:
	if not EnvKit.has_art(RUBBLE_ROW):
		return
	var mesh: KitMesh = KitMesh.new()
	var index: int = 0
	for row: Array in RUBBLE_ROWS:
		var x: float = float(row[0])
		while x < float(row[1]) - 1.0:
			var height: float = RUBBLE_ROW_HEIGHT * (1.0 if index % 2 == 0 else 1.18)
			var width: float = minf(height * EnvKit.aspect(RUBBLE_ROW), float(row[1]) - x)
			height = width / EnvKit.aspect(RUBBLE_ROW)
			var at: Vector3 = Vector3(x + width * 0.5, -0.06, float(row[2]) + (0.12 if index % 2 == 0 else 0.0))
			CapitalKit.card(mesh, RUBBLE_ROW, at, height, Vector3(0, 0, 1), index % 2 == 1)
			x += width * 0.94
			index += 1
	var body: MeshInstance3D = mesh.instance("RubbleRows")
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.set_meta(PaintedClasses.META_NO_PAINT, true)
	body.set_meta(&"no_wind", true)
	body.set_meta(&"no_occlusion_fade", true)
	root.add_child(body)


## The rebuild's skyline beyond the walkable city: tall townhouses and towers on the castle hill's top either side of the palace (behind the
## north wall, 7 m up, so they show over it from every inside street and step the skyline up toward the keep), and rows behind the side walls.
## Never walked, never culled, never faded (far views); one merged mesh per side.
func _build_skyline() -> void:
	# Import Nov 8 (Part 3): the finished, merged skyline is one stored subtree per story state (about 0.6 s a visit). It merges into its own
	# batches before it is stored, so the copy draws exactly as the live build did.
	var key: String = "capital_skyline_%d" % (1 if bool(ctx.get("final", false)) else 0)
	var skyline: Node = BuildCache.fetch_node(key, _make_skyline)
	if skyline != null:
		root.add_child(skyline)


func _make_skyline() -> Node:
	var final_state: bool = bool(ctx.get("final", false))
	var skyline: Node3D = Node3D.new()
	skyline.name = "Skyline"
	root.add_child(skyline)
	var top: float = CapitalLayout.HILL_HEIGHT
	for side: float in [-1.0, 1.0]:
		# the tallest pair flanks the grand stair's landing on the hill top (the forecourt's lawn holds the rifts, so they stand on the castle instead)
		var stair: Node3D = CapitalGrand.tower(20.0, 1.35, "gold", final_state)
		stair.position = Vector3(60.0 + side * 8.5, top, 4.5)
		skyline.add_child(stair)
		# a second gilded pair on the lower terrace, so the palace rises in steps behind the fountain: fountain, boulevard pair, terrace pair, stair towers, keep
		var terrace: Node3D = CapitalGrand.statue_plinth(2.4, 3.6, final_state, final_state)
		terrace.position = Vector3(60.0 + side * 10.5, CapitalLayout.HILL_HEIGHT * 0.5, 10.4)
		skyline.add_child(terrace)
		# on the hill: four townhouses in a row at z -7, a tower between the palace's outer towers and them, a taller tower at the far end
		for index: int in range(4):
			var x: float = 60.0 + side * (41.5 + float(index) * 5.5)
			var house: Node3D = CapitalGrand.townhouse({"w": 4.6, "d": 4.6, "storeys": 4 + (index % 2), "bays": 3, "accent": ["pink", "sage", "lavender", "blue"][index], "roof": ["hip", "mansard"][index % 2], "balcony": true, "pediment": true, "final": final_state, "banner": ""})
			house.position = Vector3(x, top, -7.0)
			skyline.add_child(house)
		# a run of spires along the hill top behind the townhouses, stepping up and down so the silhouette over the north wall is all spires
		var spires: Array = [[39.0, -1.5, 20.0, 1.2, "roof_pink"], [45.0, -11.0, 24.0, 1.3, "roof_blue"], [52.0, -12.0, 18.0, 1.1, "roof_pink"], [60.0, -4.0, 26.0, 1.4, "roof_blue"], [56.0, -13.0, 22.0, 1.2, "gold"]]
		for spire: Array in spires:
			var tower: Node3D = CapitalGrand.tower(float(spire[2]), float(spire[3]), str(spire[4]), final_state, false)
			tower.position = Vector3(60.0 + side * float(spire[0]), top, float(spire[1]))
			skyline.add_child(tower)
		# behind the side walls (x -7 and 127): a row of five-storey fronts facing the city and a tower at each run's middle
		var wall_x: float = -7.0 if side < 0.0 else 127.0
		var z: float = 6.0
		while z < 56.0:
			var front: Node3D = CapitalGrand.townhouse({"w": 5.0, "d": 4.0, "storeys": 5, "bays": 3, "accent": "cream", "roof": "hip", "balcony": false, "pediment": true, "final": final_state, "banner": ""})
			front.position = Vector3(wall_x, 0.0, z)
			front.rotation_degrees.y = 90.0 if side < 0.0 else -90.0
			skyline.add_child(front)
			z += 8.0
		var mid: Node3D = CapitalGrand.tower(24.0, 1.3, "gold", final_state, false)
		mid.position = Vector3(wall_x, 0.0, 30.0)
		skyline.add_child(mid)
	for mesh: Node in skyline.find_children("*", "MeshInstance3D", true, false):
		mesh.set_meta(&"kit_static", true)
	CapitalLandmarks.mark_view(skyline)
	# one batch per material for the whole skyline (it is never culled, so the 16 m cells would only multiply the draw calls)
	KitBatch.merge_static(skyline, 4096.0)
	root.remove_child(skyline)
	return skyline


## The hero landmarks (`CapitalLandmarks`, modelled after the kit's concepts): Primm's Castle on its hill at the city's heart, the great gate's
## crown between its towers, the broken watchtower, the resistance camp, the Old Service Tunnels' mouth in the wall. Each is one node off the root.
var landmarks: Dictionary = {}
## The castle's rift-light cracks (pulsed slowly in `animate`; null once Primm has fallen).
var _castle_cracks: StandardMaterial3D
var _rift_lights: Array[OmniLight3D] = []
## The camp fire's warm light (it flickers, `animate`).
var _flickers: Array[OmniLight3D] = []
## Grave Row's restless ghosts (broken state), drifting and bobbing (`animate`).
var _ghosts: Array[Node3D] = []


func _build_landmarks() -> void:
	var final_state: bool = bool(ctx.get("final", false))
	var castle: Node3D = CapitalLandmarks.build({"id": "CAP-HERO-PRIMMS-CASTLE", "final": final_state})
	_place_landmark("castle", castle, Vector3.ZERO)
	_castle_cracks = castle.get_meta("cracks") as StandardMaterial3D if castle.has_meta("cracks") else null
	_place_landmark("watchtower", CapitalLandmarks.build({"id": "CAP-HERO-WATCHTOWER"}), Vector3(CapitalLayout.WATCHTOWER.x, 0.0, CapitalLayout.WATCHTOWER.y))
	CapitalLandmarks.mark_view(landmarks["watchtower"] as Node3D, true)
	_place_landmark("camp", CapitalLandmarks.build({"id": "CAP-HERO-RESISTANCE-CAMP"}), Vector3.ZERO)
	# one low mesh round the hero's standing ground: its box crosses the lens line, so the fader would ghost the whole camp (the tents stay low)
	CapitalLandmarks.mark_view(landmarks["camp"] as Node3D)
	# Overnight Nov 19 (Part 8.3): no door in the wall any more - a manhole in the ground outside it (the wall there is plain wall).
	_place_landmark("tunnel_mouth", CapitalProps.service_manhole(), Vector3(CapitalLayout.SERVICE_MANHOLE.x, 0.0, CapitalLayout.SERVICE_MANHOLE.y))
	# the gate's crown over the opening, between the towers: part of the great wall (it fades, and hides round the lens, like the wall)
	var gate_x: float = float(CapitalLayout.GATE_X0 + CapitalLayout.GATE_X1 + 1) * 0.5
	var gate_z: float = float(CapitalLayout.WALL_Z0 + CapitalLayout.WALL_Z1 + 1) * 0.5
	var arch: Node3D = CapitalLandmarks.build({"id": "CAP-HERO-GREAT-WALL-GATE", "final": final_state})
	_place_landmark("gate", arch, Vector3(gate_x, 0.0, gate_z))
	CapitalLandmarks.mark_view(arch, true)
	great_wall.append(arch)
	great_wall_boxes.append(AABB(Vector3(gate_x - 5.2, 8.8, gate_z - 2.4), Vector3(10.4, 6.4, 4.8)).grow(0.6))


## Overnight Nov 16 (Part 2.9): the landmark models are built live on every visit. Storing the watchtower, the camp, the tunnel mouth and
## the gate's crown as subtrees (BuildCache.fetch_node) saved about 70 ms and made the Capital walk smoke fail: the hero could no longer
## reach Rollo in the Transit Yards. Do not cache them without finding out what a stored landmark loses.
## The castle's own distance haze for the half the hero stands in (data/zone_styles/capital_outside.json / capital_inside.json "far_haze", CAP-22): a
## lighter haze than the mood's fog, so the castle reads over the great wall from every outside region and the same from both halves.
func set_castle_haze(inside: bool) -> void:
	var castle: Node3D = landmarks.get("castle") as Node3D
	if castle == null:
		return
	var haze: Dictionary = ZoneStyles.style("capital_inside" if inside else "capital_outside").get("far_haze", {}) as Dictionary
	var value: Color = Color.html(str(haze.get("color", "#a8a0b4")))
	value.a = float(haze.get("density", 0.002))
	for mesh: Node in castle.find_children("*", "GeometryInstance3D", true, false):
		(mesh as GeometryInstance3D).set_instance_shader_parameter("far_haze", value)


func _place_landmark(id: String, node: Node3D, pos: Vector3) -> void:
	root.add_child(node)
	node.position = pos
	landmarks[id] = node


# ---- Props, signs, rifts ----------------------------------------------------------------------------------


func _prop_key(kind: String, pos: Vector3) -> String:
	return "%s@%d,%d" % [kind, int(roundf(pos.x * 10.0)), int(roundf(pos.z * 10.0))]


func _build_props() -> void:
	# perf (the rebuild): the inside's painted lamps and benches are one card field each (a MultiMesh), not a node per prop
	var card_fields: Dictionary = {"lamp_perfect": [] as Array[Dictionary], "bench": [] as Array[Dictionary]}
	for prop: CapitalLayout.Prop in layout.props:
		if card_fields.has(prop.kind) and prop.pos.z < float(CapitalLayout.WALL_Z0):
			(card_fields[prop.kind] as Array[Dictionary]).append({"pos": prop.pos, "scale": prop.model_scale})
			var stand_in: Node3D = Node3D.new()
			stand_in.name = "Card_" + prop.kind
			root.add_child(stand_in)
			stand_in.position = prop.pos
			prop_nodes[_prop_key(prop.kind, prop.pos)] = stand_in
			continue
		var node: Node3D = P.build(prop, ctx, story)
		if node == null:
			continue
		if prop.kind in ["gilded_statue", "fountain_side"]:
			_plaza_statics.add_child(node)
		else:
			root.add_child(node)
		node.position = prop.pos
		node.rotation_degrees.y = prop.yaw if prop.kind != "rift_crystals" else 0.0  # painted crystal cards face the camera side
		if not prop.kind in ["statue_primm", "fountain"] and prop.model_scale != 1.0:
			node.scale = Vector3.ONE * prop.model_scale
		prop_nodes[_prop_key(prop.kind, prop.pos)] = node
		if prop.kind == "gate_barrier":
			_barrier = node
			node.visible = not gate_open
		if prop.kind == "energy_wheel":
			var spin: Node3D = node.get_node_or_null("Spin") as Node3D
			if spin != null:
				_spinners.append(spin)
			_add_wheel_runner(node, prop)
		if node.has_meta("flicker"):
			_flickers.append(node.get_meta("flicker") as OmniLight3D)
		var ghost: Node3D = node.get_node_or_null("Ghost") as Node3D
		if ghost != null:
			_ghosts.append(ghost)
	for kind: String in card_fields.keys():
		if kind == "lamp_perfect":
			_lamp_field(card_fields[kind] as Array[Dictionary])
			continue
		var field: MultiMeshInstance3D = KitFoliage.tree_field(root, "cap_bench", card_fields[kind] as Array[Dictionary], true)
		if field != null:
			field.name = "Props_" + kind
	_apply_initial_states()


## The sides pass: the inside's lamps are the 3D pink lamp post with its glowing globe (CapitalGrand.lamp_mesh) in one MultiMesh - the painted
## lamp card read brown and dark from the hero's eye level. Thin posts: never faded, no shadow.
func _lamp_field(entries: Array[Dictionary]) -> void:
	if entries.is_empty():
		return
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = CapitalGrand.lamp_mesh(3.6, not bool(ctx.get("dark", false)) or bool(ctx.get("final", false)))
	multimesh.instance_count = entries.size()
	for index: int in range(entries.size()):
		multimesh.set_instance_transform(index, Transform3D(Basis.IDENTITY, entries[index]["pos"] as Vector3))
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Props_lamp_perfect"
	instance.multimesh = multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.extra_cull_margin = 8.0
	instance.set_meta(PaintedClasses.META_NO_PAINT, true)
	instance.set_meta(&"no_occlusion_fade", true)
	instance.set_meta(&"no_range_cull", true)
	instance.set_meta("points", entries)
	root.add_child(instance)


## Props whose look follows a saved flag: picked-up pickups vanish, a planted patch blooms, the cut cable sparks...
func _apply_initial_states() -> void:
	for prop: CapitalLayout.Prop in layout.props:
		var node: Node3D = prop_nodes.get(_prop_key(prop.kind, prop.pos)) as Node3D
		if node == null:
			continue
		match prop.kind:
			"sick_patch":
				set_prop_state("sick_patch", prop.pos, bool(Session.flags.get(str(CapitalZone.FLAG_SEED_PLANTED), false)))
			"power_cable":
				set_prop_state("power_cable", prop.pos, bool(Session.flags.get(str(CapitalZone.FLAG_CABLE_CUT), false)))
			"paste_dispenser":
				set_prop_state("paste_dispenser", prop.pos, bool(Session.flags.get(str(CapitalZone.FLAG_PASTE_SPOILED), false)))
			"family_plot":
				set_prop_state("family_plot", prop.pos, bool(Session.flags.get(str(CapitalZone.FLAG_LAID_TO_REST), false)))
			"tunnel_hatch_cover":
				set_prop_state("tunnel_hatch_cover", prop.pos, Session.found_secret(CapitalZone.SECRET_TUNNEL))
			"compost_heap", "recipe_card", "seed_jar":
				node.visible = not _pickup_taken_at(prop)
				if node.visible and not node.has_meta(&"pickup_life"):  # Fable Nov 12d: a pickup bobs (off on Low-end / Reduce motion)
					node.set_meta(&"pickup_life", true)
					PickupLife.attach(node, prop.pos.x * 0.13)
			"portrait":
				set_prop_state("portrait", prop.pos, Session.found_secret(CapitalZone.secret_id("deface", _anchor_name_at(prop.pos))))


func _anchor_name_at(pos: Vector3) -> String:
	for key: Variant in layout.anchors.keys():
		var anchor_pos: Vector3 = layout.anchors[key] as Vector3
		if absf(anchor_pos.x - pos.x) < 0.01 and absf(anchor_pos.z - pos.z) < 0.01:
			return str(key)
	return ""


func _pickup_taken_at(prop: CapitalLayout.Prop) -> bool:
	var anchor_name: String = _anchor_name_at(prop.pos)
	return not anchor_name.is_empty() and Session.found_secret(CapitalZone.secret_id("pick", anchor_name))


## Flips a prop between its `Off` and `On` groups (or shows its `Defaced` group).
func set_prop_state(kind: String, pos: Vector3, on: bool) -> void:
	var node: Node3D = prop_nodes.get(_prop_key(kind, pos)) as Node3D
	if node == null:
		return
	var off: Node3D = node.get_node_or_null("Off") as Node3D
	var on_group: Node3D = node.get_node_or_null("On") as Node3D
	var defaced: Node3D = node.get_node_or_null("Defaced") as Node3D
	if off != null:
		off.visible = not on
	if on_group != null:
		on_group.visible = on
	if defaced != null:
		defaced.visible = on


func prop_at_anchor(kind: String, anchor_name: String) -> Node3D:
	return prop_nodes.get(_prop_key(kind, anchor(anchor_name))) as Node3D


func _build_signs() -> void:
	# G-03: no readable text in the world. Primm's banners carry the ruler's face, boards and wall plaques one pictogram; the words are read by
	# using the sign (ZoneScene adds a "sign" spot). The art pass: Primm's banners are the kit's white-and-gold banners on gold poles, the
	# districts' plaques the civic sign sheet's gold-framed icons (CIVIC_SIGNS), the boards inside the walls white and gold; the wasteland keeps
	# its weathered wooden boards. Each sign's picture is its pictogram node (IconSign.NODE_NAME).
	# Fixes Oct 27, Part 3: a plaque backed by a building hangs flat on that building's face (some stood up to a metre out in the air), and no standing
	# board stands on a route (one that did steps off it); the layout's sign moves, so its "Read the sign" spot follows.
	var bands: Array = SignPlacement.segments(layout)
	for sign_data: CapitalLayout.Sign in layout.signs:
		if sign_data.style == "wall":
			if not _onto_building(sign_data) and not _onto_solid(sign_data):
				sign_data.pos = SignPlacement.off_paths(sign_data.pos, bands, func(at: Vector3) -> bool: return is_walkable(at))
		elif sign_data.style != "banner":
			sign_data.pos = SignPlacement.off_paths(sign_data.pos, bands, func(at: Vector3) -> bool: return is_walkable(at))
		# Overnight Nov 19 (Part 8.5): every board faces the camera; a plaque on a sideways wall stands on posts in front of it instead.
		var fixed: Dictionary = SignFacing.fix(sign_data.pos, sign_data.yaw, sign_data.style, 180.0, sign_data.style == "wall" and sign_backed(sign_data))
		if bool(fixed["moved"]):
			_hung.erase(sign_data)
		sign_data.pos = fixed["pos"] as Vector3
		sign_data.yaw = float(fixed["yaw"])
		sign_data.style = str(fixed["style"])
		var width: float = 1.5 * sign_data.size
		var height: float = 1.5 * sign_data.size
		var inside: bool = sign_data.pos.z < float(CapitalLayout.WALL_Z0) and sign_data.pos.z < CREASE_Z
		var node: Node3D = Node3D.new()
		root.add_child(node)
		node.position = sign_data.pos
		node.rotation_degrees.y = sign_data.yaw + 180.0
		var mid: float = 1.45 + height * 0.5
		var civic: String = str(CIVIC_SIGNS.get(sign_data.key, ""))
		match sign_data.style:
			"banner":
				mid = 2.6 + height * 0.5
				var pole_mesh: KitMesh = KitMesh.new()
				CapitalKit.materials(pole_mesh)
				for side: float in [-1.0, 1.0]:
					pole_mesh.tube("gold", Vector3(side * (width * 0.5 + 0.1), 0, 0), Vector3(side * (width * 0.5 + 0.1), 2.6 + height + 0.3, 0), 0.07, 6)
					CapitalKit.finial(pole_mesh, Vector3(side * (width * 0.5 + 0.1), 2.6 + height + 0.3, 0), 0.5)
				pole_mesh.tube("gold", Vector3(-width * 0.5 - 0.1, 2.6 + height + 0.1, 0), Vector3(width * 0.5 + 0.1, 2.6 + height + 0.1, 0), 0.05, 6)
				CapitalLandmarks.finish(node, pole_mesh, [], 2.6 + height)
				node.add_child(_kit_picture(CapitalKit.regime_banner("CAP-SHEET-BANNERS-%02d" % (1 + absi(sign_data.key.hash()) % 4)), Vector2(width, height * 1.3), Vector3(0, mid, 0.05)))
				node.scale = Vector3.ONE * 0.5
				continue
			"wall":
				mid = 1.8 + height * 0.5
				if not sign_backed(sign_data):
					# a plaque with no wall behind it stands on its own posts (the Capital pass: none floats in the air)
					_sign_stand(node, width, height, mid, inside)
				if civic != "":
					node.add_child(_kit_picture(civic, Vector2(width, height) * 1.05, Vector3(0, mid, 0.06)))
					node.scale = Vector3.ONE * 0.5
					continue
				if inside:
					var plaque: KitMesh = KitMesh.new()
					CapitalKit.materials(plaque)
					plaque.box("plaster", Vector3(0, mid, 0), Vector3(width, height, 0.08))
					plaque.box("gold", Vector3(0, mid, 0.01), Vector3(width + 0.12, height + 0.12, 0.06))
					CapitalLandmarks.finish(node, plaque, [], mid + height * 0.5)
				else:
					B.box(node, Vector3(width, height, 0.05), M.flat(Color(0.9, 0.88, 0.8)), Vector3(0, mid, 0))
			_:
				if inside:
					var board: KitMesh = KitMesh.new()
					CapitalKit.materials(board)
					for side: float in [-1.0, 1.0]:
						board.tube("gold", Vector3(side * width * 0.42, 0, 0), Vector3(side * width * 0.42, 1.45, 0), 0.05, 6)
					board.box("plaster", Vector3(0, mid, -0.02), Vector3(width, height, 0.08))
					board.box("gold", Vector3(0, mid, -0.03), Vector3(width + 0.14, height + 0.14, 0.06))
					CapitalKit.finial(board, Vector3(0, mid + height * 0.5 + 0.05, -0.02), 0.4)
					CapitalLandmarks.finish(node, board, [], mid + height * 0.5)
				else:
					var post: Node3D = B.sign_post(width, height, "sign")
					post.set_meta(PaintedClasses.META_NO_PAINT, true)  # signs stay plain so the pictogram reads
					node.add_child(post)
		node.scale = Vector3.ONE * 0.5  # smaller than the old high camera needed: at the low camera a signboard covers the hero
		node.add_child(IconSign.picture(Vector2(width, height) * 0.8, sign_icon(sign_data.key), Vector3(0, mid, 0.1)))


## Fixes Oct 27, Part 3: a "wall" plaque within a metre of a building moves flat onto the nearest face of it, facing out (the city walls and the edges
## of the map keep their own placement).
const PLAQUE_OFF_FACE: float = 0.08


func _onto_building(sign_data: CapitalLayout.Sign) -> bool:
	var p: Vector2 = Vector2(sign_data.pos.x, sign_data.pos.z)
	var best: CapitalLayout.Building = null
	var best_gap: float = INF
	for building: CapitalLayout.Building in layout.buildings:
		if not building.rect.grow(1.0).has_point(p):
			continue
		var gap: float = _rect_gap(building.rect, p)
		if gap < best_gap:
			best_gap = gap
			best = building
	if best == null:
		return false
	var r: Rect2 = best.rect
	# the nearest side, and the point on it in front of the plaque
	var sides: Array[Array] = [
		[absf(p.y - r.position.y), Vector2(0, -1)], [absf(p.y - r.end.y), Vector2(0, 1)],
		[absf(p.x - r.position.x), Vector2(-1, 0)], [absf(p.x - r.end.x), Vector2(1, 0)],
	]
	sides.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var normal: Vector2 = sides[0][1] as Vector2
	var on_face: Vector2 = Vector2(clampf(p.x, r.position.x + 0.8, r.end.x - 0.8), clampf(p.y, r.position.y + 0.8, r.end.y - 0.8))
	if normal.x != 0.0:
		on_face.x = r.end.x if normal.x > 0.0 else r.position.x
	else:
		on_face.y = r.end.y if normal.y > 0.0 else r.position.y
	on_face += normal * PLAQUE_OFF_FACE
	sign_data.pos = Vector3(on_face.x, sign_data.pos.y, on_face.y)
	# the board faces local +z and the node turns by yaw + 180
	sign_data.yaw = rad_to_deg(atan2(normal.x, normal.y)) - 180.0
	return true


## Fixes Oct 27, Part 3: a "wall" plaque with no building near hangs flat on the first solid surface (the city's own walls, a cliff) within
## SOLID_REACH behind or in front of it, facing away from it; false when there is none (it then stands on its own posts beside the routes).
const SOLID_REACH: float = 1.2
## The plaques hung this way (sign_backed: no posts under them).
var _hung: Dictionary = {}


func _onto_solid(sign_data: CapitalLayout.Sign) -> bool:
	var front: Vector3 = Basis.from_euler(Vector3(0.0, deg_to_rad(sign_data.yaw + 180.0), 0.0)) * Vector3.BACK
	front.y = 0.0
	front = front.normalized()
	var best_t: float = INF
	var best_dir: float = 0.0
	for dir_sign: float in [-1.0, 1.0]:
		var t: float = 0.05
		while t <= SOLID_REACH:
			var q: Vector3 = sign_data.pos + front * dir_sign * t
			if not is_walkable(Vector3(q.x, 0.0, q.z), 0.05):
				if t < best_t:
					best_t = t
					best_dir = dir_sign
				break
			t += 0.05
	if best_t == INF:
		return false
	var toward: Vector3 = front * best_dir
	var moved: Vector3 = sign_data.pos + toward * (best_t - 0.05 - PLAQUE_OFF_FACE)
	sign_data.pos = Vector3(moved.x, sign_data.pos.y, moved.z)
	if best_dir > 0.0:
		sign_data.yaw += 180.0  # it faced the wall: turn it to face out
	_hung[sign_data] = true
	return true


## How far the point is from the rectangle (0 inside).
static func _rect_gap(r: Rect2, p: Vector2) -> float:
	return Vector2(maxf(maxf(r.position.x - p.x, 0.0), p.x - r.end.x), maxf(maxf(r.position.y - p.y, 0.0), p.y - r.end.y)).length()


## Whether a "wall" sign has a wall at its back: a building of the layout (walls, towers and the Ward included) or the city's own walls within a
## metre of it.
func sign_backed(sign_data: CapitalLayout.Sign) -> bool:
	var p: Vector2 = Vector2(sign_data.pos.x, sign_data.pos.z)
	# Fixes Oct 27: the map's edges no longer count as a wall behind a plaque (nothing solid stood within reach there: the plaques floated); they
	# stand on their own posts. The city wall band still backs them.
	if _hung.has(sign_data) or (p.y > float(CapitalLayout.WALL_Z0) - 1.2 and p.y < float(CapitalLayout.WALL_Z1) + 2.0):
		return true
	for building: CapitalLayout.Building in layout.buildings:
		if building.rect.grow(1.0).has_point(p):
			return true
	return false


## The stand of a free-standing plaque: two posts with finials (white and gold inside the walls, weathered wood outside), a cross bar and a backing
## board behind the picture, in the sign's own frame (it faces local +z; the node is scaled by half afterwards).
static func _sign_stand(node: Node3D, width: float, height: float, mid: float, inside: bool) -> void:
	var stand: KitMesh = KitMesh.new()
	CapitalKit.materials(stand)
	var post: String = "gold" if inside else "wood_dark"
	var top: float = mid + height * 0.5 + 0.25
	for side: float in [-1.0, 1.0]:
		stand.tube(post, Vector3(side * (width * 0.5 + 0.12), 0, -0.06), Vector3(side * (width * 0.5 + 0.12), top, -0.06), 0.07, 8)
		if inside:
			CapitalKit.finial(stand, Vector3(side * (width * 0.5 + 0.12), top, -0.06), 0.4)
	stand.box("plaster" if inside else "wood", Vector3(0, mid, -0.05), Vector3(width + 0.1, height + 0.1, 0.06), Basis.IDENTITY, 0.02)
	stand.box(post, Vector3(0, mid + height * 0.5 + 0.12, -0.06), Vector3(width + 0.4, 0.1, 0.1))
	CapitalLandmarks.finish(node, stand, [], top)


## The districts' plaques that are the civic sign sheet's gold-framed icons (CAP-SHEET-SIGNS-01 tram, -02 loaf, -03 grave, -04 wheel, -05 crown,
## -06 raised hand); the words are still read by using the sign.
const CIVIC_SIGNS: Dictionary = {
	"sign.transit_main": "CAP-SHEET-SIGNS-01", "sign.hungry_main": "CAP-SHEET-SIGNS-02", "sign.grave_main": "CAP-SHEET-SIGNS-03",
	"sign.transit_cardio": "CAP-SHEET-SIGNS-04", "sign.castle_warning": "CAP-SHEET-SIGNS-05", "sign.ward_main": "CAP-SHEET-SIGNS-06",
}


## A kit card as a sign's pictogram: an unshaded quad of the painted sign or banner, named like IconSign.picture (it IS the sign's pictogram).
static func _kit_picture(id: String, size: Vector2, pos: Vector3) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = IconSign.NODE_NAME
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(size.y * EnvKit.aspect(id), size.y)
	node.mesh = quad
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = EnvKit.texture(id)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	material.alpha_scissor_threshold = 0.5
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.set_meta(StyleToon.META_NO_TOON, true)
	material.set_meta(PaintedClasses.META_NO_PAINT, true)
	node.material_override = material
	node.set_meta(StyleToon.META_NO_TOON, true)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = pos
	return node


## The icon id a sign shows. Primm's official banners show the ruler's emblem (the same one as the zone rulers' banners); the Wrinkles' own signs do not.
const SIGN_ICONS: Dictionary = {
	"sign.gate_main": RulerPresence.EMBLEM_ICON, "sign.gate_requirements": "ICON-RES-REDTAPE", "sign.gate_exit": "ICON-MAP-EXIT",
	"sign.gate_height": "ICON-STAT-DEFENSE", "sign.gate_inside": RulerPresence.EMBLEM_ICON, "sign.gate_exit_inside": "ICON-MAP-EXIT",
	"sign.facade_welcome": RulerPresence.EMBLEM_ICON, "sign.facade_hats": "ICON-UI-WARDROBE", "sign.facade_spontaneity": "ICON-RES-REDTAPE",
	"sign.facade_smile": "ICON-UI-CHARACTER", "sign.facade_lawns": "ICON-RES-REDTAPE", "sign.facade_hedges": "ICON-RES-REDTAPE",
	"sign.facade_queue": "ICON-RES-REDTAPE", "sign.facade_loudspeaker": "ICON-NODE-EVENT", "sign.facade_shop_1": "ICON-RES-INGREDIENT",
	"sign.facade_shop_2": "ICON-UI-COLLECTION", "sign.facade_back": "ICON-NODE-LOCKED",
	"sign.reek_main": RulerPresence.EMBLEM_ICON, "sign.reek_untidy": "ICON-RES-GARBAGE", "sign.reek_compost_ban": "ICON-NODE-LOCKED",
	"sign.reek_behind_facade": "ICON-RES-GARBAGE", "sign.reek_sick_patch": "ICON-NODE-ELITE", "sign.net_reek": "ICON-MAP-TRAVEL",
	"sign.grave_main": RulerPresence.EMBLEM_ICON, "sign.grave_permit": "ICON-RES-REDTAPE", "sign.grave_queue": "ICON-RES-REDTAPE",
	"sign.grave_waiting": "ICON-ESSENCE-N", "sign.grave_plot": "ICON-NODE-LOCKED", "sign.net_grave": "ICON-MAP-TRAVEL",
	"sign.transit_main": RulerPresence.EMBLEM_ICON, "sign.transit_cardio": "ICON-ENERGY-B", "sign.transit_lines": "ICON-NODE-LOCKED",
	"sign.transit_lights": "ICON-ENERGY-GENERIC", "sign.transit_cable": "ICON-NODE-ELITE", "sign.net_transit": "ICON-MAP-TRAVEL",
	"sign.hungry_main": RulerPresence.EMBLEM_ICON, "sign.hungry_paste": "ICON-MECH-PLATE", "sign.hungry_closed": "ICON-NODE-LOCKED",
	"sign.hungry_nutrition": "ICON-RES-REDTAPE", "sign.hungry_menu": "ICON-MECH-PLATE", "sign.net_hungry": "ICON-MAP-TRAVEL",
	"sign.castle_main": RulerPresence.EMBLEM_ICON, "sign.castle_avenue": "ICON-MECH-PEEK", "sign.castle_warning": "ICON-NODE-ELITE",
	"sign.net_approach": "ICON-MAP-TRAVEL",
	"sign.yard_main": RulerPresence.EMBLEM_ICON, "sign.yard_abandoned": "ICON-NODE-DONE", "sign.yard_form": "ICON-RES-REDTAPE",
	"sign.ward_main": RulerPresence.EMBLEM_ICON, "sign.ward_permit": "ICON-RES-REDTAPE", "sign.ward_rules": "ICON-RES-REDTAPE",
	"sign.out_welcome": RulerPresence.EMBLEM_ICON, "sign.out_queue": "ICON-RES-REDTAPE", "sign.out_abandoned_a": "ICON-NODE-DONE",
	"sign.out_abandoned_b": "ICON-NODE-DONE", "sign.out_rift": "ICON-NODE-ELITE", "sign.out_exit_rules": "ICON-MAP-EXIT",
	"sign.out_tunnel_clue": "ICON-MAP-QUEST", "sign.out_old_works": "ICON-NODE-LOCKED",
	"sign.plaza_main": RulerPresence.EMBLEM_ICON, "sign.plaza_exit_interview": "ICON-MAP-EXIT", "sign.plaza_complaints": "ICON-TOKEN-CONTRACT",
	"sign.plaza_manhole": "ICON-MAP-QUEST", "sign.net_plaza": "ICON-MAP-TRAVEL",
	"sign.crease_main": "ICON-UI-QUESTS", "sign.crease_wrinkle": "ICON-UI-CHARACTER", "sign.crease_network": "ICON-UI-MAP",
	"sign.crease_rules": "ICON-TOKEN-CONTRACT",
}


static func sign_icon(key: String) -> String:
	return IconSign.icon_for(key, SIGN_ICONS)


func _rift_material(color: Color, alpha: float, energy: float) -> StandardMaterial3D:
	return M.translucent(color, alpha, energy)


func _build_rifts() -> void:
	for entry: Dictionary in CapitalRifts.all():
		var rift_id: String = str(entry["id"])
		if CapitalRifts.is_sealed(Session.flags, rift_id):
			_sealed_stone(entry)
			continue
		var node: Node3D = _make_rift(entry)
		root.add_child(node)
		node.position = Vector3(float(entry["x"]), 0.0, float(entry["z"]))
		rift_nodes[rift_id] = node
		if float(entry["z"]) < float(CapitalLayout.WALL_Z0):
			var cordon: Node3D = _rift_cordon(float(entry["radius"]))
			cordon.name = "RiftCordon_" + rift_id
			root.add_child(cordon)
			cordon.position = node.position


## The sides pass: a white-and-gold cordon round a rift inside the wall (perfect even round the wrongness): eight posts with gold balls on a ring
## `radius` + 1.6 out, a gold rope between them, no rope across the east (the sealing spot stands there). Decoration only: never a blocker.
func _rift_cordon(radius: float) -> Node3D:
	var root_node: Node3D = Node3D.new()
	var mesh: KitMesh = CapitalGrand.mesh_for(bool(ctx.get("final", false)))
	var r: float = radius + 1.6
	var posts: Array[Vector3] = []
	for index: int in range(8):
		var angle: float = TAU * (float(index) + 0.5) / 8.0
		var p: Vector3 = Vector3(cos(angle) * r, 0.0, sin(angle) * r)
		posts.append(p)
		CapitalKit.post(mesh, p, Vector3(0.22, 0.95, 0.22), true)
	for index: int in range(8):
		if index == 7:
			continue  # the gap toward +x, where the seal spot stands
		var a: Vector3 = posts[index] + Vector3(0, 0.85, 0)
		var b: Vector3 = posts[(index + 1) % 8] + Vector3(0, 0.85, 0)
		var mid: Vector3 = (a + b) * 0.5 - Vector3(0, 0.18, 0)
		mesh.tube("gold", a, mid, 0.035, 6)
		mesh.tube("gold", mid, b, 0.035, 6)
	CapitalLandmarks.finish(root_node, mesh, [], 1.2)
	for child: Node in root_node.find_children("*", "MeshInstance3D", true, false):
		child.set_meta(&"kit_static", true)
		child.set_meta(&"no_occlusion_fade", true)
	return root_node


## Art import Oct 29: a painted rift (CAPI-SHEET-RIFTS-01..03, three sizes, purple) stands in each open tear, and a sealed rift leaves a
## painted rift-sealed stone (-04..06) where it was. Heights by size: small, big.
const RIFT_ART_HEIGHT: Vector2 = Vector2(2.6, 3.8)
const SEALED_STONE_HEIGHT: float = 1.0


func _sealed_stone(entry: Dictionary) -> void:
	var at: Vector3 = Vector3(float(entry["x"]), 0.0, float(entry["z"]))
	var id: String = "CAPI-SHEET-RIFTS-%02d" % (4 + absi(str(entry["id"]).hash()) % 3)
	if KitPieces.stand(root, id, at, SEALED_STONE_HEIGHT) != null:
		add_blocker(at, 0.4)


func _make_rift(entry: Dictionary) -> Node3D:
	var radius: float = float(entry["radius"])
	var big: bool = bool(entry["big"])
	var rift_id: String = str(entry["id"])
	# The kit's rift (CAP-HERO-RIFT): the scorched ground, the glowing rim at the hazard's reach, the jagged tear and its floating shards, each
	# copy varied by its id.
	var node: Node3D = CapitalLandmarks.build({"id": "CAP-HERO-RIFT", "seed": rift_id.hash() % 1000, "radius": radius, "big": big})
	node.name = "Rift_%s" % rift_id
	var rim: MeshInstance3D = node.get_node_or_null("Rim") as MeshInstance3D
	if rim != null:
		_rift_discs.append(rim)
	var tear: Node3D = node.get_node_or_null("Tear") as Node3D
	if tear != null:
		_rift_cores.append(tear)
	var art_index: int = 3 if big else 1 + absi(rift_id.hash()) % 2
	if KitPieces.stand(node, "CAPI-SHEET-RIFTS-%02d" % art_index, Vector3.ZERO, RIFT_ART_HEIGHT.y if big else RIFT_ART_HEIGHT.x, false) != null and tear != null:
		tear.visible = false
	var orbit: Node3D = node.get_node_or_null("Orbit") as Node3D
	if orbit != null:
		_orbits.append(orbit)
	var scale_factor: float = float(node.get_meta("size", 1.0))
	# (the layout pass's warped-light lens is gone: it drew a pale oval round every rift in the bright city, and the concept has none, CAP-20)
	var light: OmniLight3D = OmniLight3D.new()
	light.light_color = M.RIFT_VIOLET
	light.light_energy = 2.8
	light.omni_range = radius * 1.4 + 2.5  # round the tear and its scorched ground (a wider reach cost 2-3 ms on Medium where several rifts share a view)
	light.position = Vector3(0, 1.8 * scale_factor, 0)
	node.add_child(light)
	_rift_lights.append(light)
	var sparks: CPUParticles3D = CPUParticles3D.new()
	sparks.amount = 20
	sparks.lifetime = 2.0
	sparks.preprocess = 2.0
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = radius * 0.6
	sparks.direction = Vector3.UP
	sparks.spread = 25.0
	sparks.initial_velocity_min = 0.6
	sparks.initial_velocity_max = 1.4
	sparks.gravity = Vector3.ZERO
	var spark_mesh: SphereMesh = SphereMesh.new()
	spark_mesh.radius = 0.05
	spark_mesh.height = 0.1
	spark_mesh.radial_segments = 4
	spark_mesh.rings = 2
	sparks.mesh = spark_mesh
	sparks.material_override = M.glow(M.RIFT_CYAN, 3.0)
	node.add_child(sparks)
	return node


## Closes a rift: it collapses and is gone (the scene awards the reward and sets the flag).
func close_rift(rift_id: String) -> void:
	var node: Node3D = rift_nodes.get(rift_id) as Node3D
	if node == null:
		return
	rift_nodes.erase(rift_id)
	var tween: Tween = node.create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "scale", Vector3(0.05, 0.05, 0.05), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(node.queue_free)


func _build_cracks() -> void:
	if layout.cracks.is_empty():
		return
	var multimesh: MultiMesh = _multimesh(BoxMesh.new(), layout.cracks.size(), false)
	for index: int in range(layout.cracks.size()):
		var crack: Dictionary = layout.cracks[index]
		var pos: Vector2 = crack["pos"] as Vector2
		var basis: Basis = Basis(Vector3.UP, deg_to_rad(float(crack["yaw"]))).scaled(Vector3(float(crack["length"]), 0.02, 0.16))
		multimesh.set_instance_transform(index, Transform3D(basis, Vector3(pos.x, 0.03, pos.y)))
	_add_multimesh(multimesh, M.glow(Color(0.12, 0.06, 0.2), 0.6) if not bool(ctx.get("final", false)) else M.flat(Color(0.2, 0.2, 0.22)), "Cracks")


func _build_chests() -> void:
	for id: Variant in layout.chests.keys():
		var chest: Node3D = ModelKit.dungeon_prop("chest_gold")
		root.add_child(chest)
		chest.position = layout.chests[id] as Vector3
		# square to the streets inside (perfection), a quarter turn at most outside; never at random
		var at: Vector3 = layout.chests[id] as Vector3
		chest.rotation_degrees.y = 0.0 if CapitalLayout.is_inside(at.x, at.z) else [0.0, 90.0, 180.0, 270.0][absi(str(id).hash()) % 4]
		chest.scale = Vector3.ONE * ChestKit.SCALE
		chest_nodes[str(id)] = chest
		_add_obstacle(Vector3(at.x, at.z, ChestKit.FOOTPRINT))  # Fix pass Nov 4: solid, like every other zone's chests


## Everything in the underground hideout is moved onto visual layer 2 (the sun does not light it).
func _finish_layers() -> void:
	for child: Node in root.get_children():
		if child is Node3D and (child as Node3D).position.z >= CREASE_Z and (child as Node3D).position.z < float(CapitalLayout.H) + 4.0:
			_set_layers(child, CREASE_LAYER)


func _set_layers(node: Node, layer: int) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).layers = layer
	if node is Light3D:
		(node as Light3D).light_cull_mask = layer
	for child: Node in node.get_children():
		_set_layers(child, layer)


# ---- The wheels' crews (Dec 16, Part A5) --------------------------------------------------------------------

## Which painted citizen runs in which energy wheel (the wheel's number -> [character, tint]): people the game already draws walking.
## The third wheel's crew are children (its story text): the smaller villager.
const WHEEL_RUNNERS: Dictionary = {1: ["CITIZEN", Color(1.0, 0.92, 0.9)], 2: ["TOWNSFOLK_A", Color(1.0, 1.0, 1.0)], 3: ["VILLAGER", Color(0.96, 1.0, 0.92)]}
## A runner is this tall as a share of the room inside the wheel, and takes this many strides a second.
## Dec 17 (Part E): Batch 24's optional wheel-crew runner (CAP-WHEEL-RUNNER, imported as the set WHEEL_RUNNER with a walk
## strip). Once it is in, every wheel shows it instead of the walking citizens.
const WHEEL_CREW_SET: String = "WHEEL_RUNNER"
## Dec 17 day (Batch 24 in): the painted runner is a grown, broad-shouldered Beefcake. The third wheel's crew are children (Rollo's
## line: "Some of those wheels had children on them"), so it keeps the smaller villager; a scaled-down adult would not read as a child.
const WHEEL_CHILDREN: Array[int] = [3]


static func wheel_runner_set(fallback: String, has: Callable = Callable()) -> String:
	var present: bool = bool(has.call(WHEEL_CREW_SET)) if has.is_valid() else (SpriteLibrary.has_character(WHEEL_CREW_SET)
		and not (SpriteLibrary.info(WHEEL_CREW_SET).get("walk_dirs", []) as Array).is_empty())
	return WHEEL_CREW_SET if present else fallback


const WHEEL_RUNNER_FILL: float = 0.46
const WHEEL_RUNNER_CYCLES: float = 2.2
## The wheel's number -> {"actor": SpriteActor, "spin": Node3D, "speed": float, "running": bool}.
var wheel_crews: Dictionary = {}


func _beefcakes_free() -> bool:
	return bool((ctx.get("free", {}) as Dictionary).get("beefcake", false)) or bool(ctx.get("final", false))


## The number (1-3) of the energy wheel standing at this prop, 0 for none.
func wheel_number(prop: CapitalLayout.Prop) -> int:
	for n: int in [1, 2, 3]:
		if layout.anchors.has("wheel_%d" % n) and absf((layout.anchors["wheel_%d" % n] as Vector3).x - prop.pos.x) < 0.2:
			return n
	return 0


## One of the wheel's crew on the floor of its drum, running against the turn (the floor comes from -x: they face -x). Only while
## the Beefcakes are not free (a restored wheel turns slowly, its crew out in the sun).
func _add_wheel_runner(node: Node3D, prop: CapitalLayout.Prop) -> void:
	var n: int = wheel_number(prop)
	var spin: Node3D = node.get_node_or_null("Spin") as Node3D
	if n == 0 or spin == null or not node.has_meta("runner_spot"):
		return
	var crew: Dictionary = {"actor": null, "spin": spin, "speed": float(spin.get_meta("spin_speed", 0.9)), "running": false, "placeholder": false}
	wheel_crews[n] = crew
	if _beefcakes_free():
		return
	var spec: Array = WHEEL_RUNNERS[n] as Array
	var character: String = str(spec[0]) if WHEEL_CHILDREN.has(n) else wheel_runner_set(str(spec[0]))
	var runner_tint: Color = spec[1] as Color if character == str(spec[0]) else Color.WHITE
	if not SpriteLibrary.has_character(character) or (SpriteLibrary.info(character).get("walk_dirs", []) as Array).is_empty():
		crew["placeholder"] = true  # no painted runner: `docs/art_requests/batch24.csv` asks for one
		return
	var actor: SpriteActor = NpcSprites.make_actor(character, runner_tint)
	actor.name = "WheelRunner%d" % n
	root.add_child(actor)
	actor.position = prop.pos + (node.get_meta("runner_spot") as Vector3)
	actor.rotation.y = atan2(-1.0, 0.0)
	var natural: float = NpcSprites.rel_height(character, float(SpriteLibrary.info(character).get("rel_height", 1.0))) * WorldSprite.PLAYER_HEIGHT
	actor.scale = Vector3.ONE * actor.natural_scale * (CapitalProps.wheel_room() * WHEEL_RUNNER_FILL / maxf(natural, 0.01))
	crew["actor"] = actor
	crew["running"] = true


## The crew of wheel `n` runs (the wheel turns) or has been told it may stop (the wheel stands still, nobody in it).
func set_wheel_running(n: int, running: bool) -> void:
	if not wheel_crews.has(n):
		return
	var crew: Dictionary = wheel_crews[n] as Dictionary
	if _beefcakes_free() or bool(crew["running"]) == running:
		return
	crew["running"] = running
	var actor: SpriteActor = crew["actor"] as SpriteActor
	if actor != null and is_instance_valid(actor):
		actor.visible = running
	(crew["spin"] as Node3D).set_meta("spin_speed", float(crew["speed"]) if running else 0.0)


# ---- Animation ---------------------------------------------------------------------------------------------


func animate(delta: float) -> void:
	time += delta
	for spin: Node3D in _spinners:
		if is_instance_valid(spin):
			spin.rotation.z += float(spin.get_meta("spin_speed", 0.8)) * delta
	for crew: Dictionary in wheel_crews.values():
		var runner: SpriteActor = crew["actor"] as SpriteActor
		if runner != null and is_instance_valid(runner) and runner.sprite != null and bool(crew["running"]):
			runner.sprite.footsteps = false
			runner.sprite.run_cycles = WHEEL_RUNNER_CYCLES
	for orbit: Node3D in _orbits:
		if is_instance_valid(orbit):  # a sealed rift is freed with its shards
			orbit.rotation.y += 0.6 * delta
	for index: int in range(_rift_discs.size()):
		var disc: MeshInstance3D = _rift_discs[index]
		if is_instance_valid(disc):
			disc.scale = Vector3.ONE * (1.0 + 0.03 * sin(time * 2.0 + float(index)))
	for index: int in range(_rift_cores.size()):
		var tear: Node3D = _rift_cores[index]
		if is_instance_valid(tear):
			tear.scale = Vector3(1.0 + 0.06 * sin(time * 2.3 + float(index) * 2.0), 1.0 + 0.03 * sin(time * 1.7 + float(index)), 1.0)
	for index: int in range(_rift_lights.size()):
		var light: OmniLight3D = _rift_lights[index]
		if is_instance_valid(light):
			light.light_energy = 2.8 * (0.8 + 0.2 * sin(time * 1.6 + float(index) * 1.3))
	for index: int in range(_flickers.size()):
		var flame: OmniLight3D = _flickers[index]
		if is_instance_valid(flame):
			flame.light_energy = 3.0 + 0.45 * sin(time * 9.0 + float(index)) + 0.25 * sin(time * 23.0)
	for index: int in range(_ghosts.size()):
		var ghost: Node3D = _ghosts[index]
		if is_instance_valid(ghost):
			ghost.position.y = 1.55 + 0.22 * sin(time * 1.3 + float(index) * 1.9)
			ghost.rotation.y = 0.5 * sin(time * 0.6 + float(index))
	if _castle_cracks != null:
		# the castle's hairline cracks leak a slow, faint pulse of rift light
		_castle_cracks.emission_energy_multiplier = 2.4 * (0.62 + 0.38 * (0.5 + 0.5 * sin(time * 0.7)))
