class_name HeapBuilder
extends ZoneMap
## Turns a `HeapLayout` into the Verdant Dump's 3D world and answers walkability queries: the faceted patchwork land
## with its layered earth rim, the recycling stream and compost pits (hazards you fall into), the two junk
## mountains, the scree only a mount can cross, the wall of tires with its junk barricades, vine bridges and
## beanstalks that grow on request, trash chutes, Kenney Nature / Survival / Car Kit dressing, signs and the hidden
## chests. `animate()` moves everything that moves.

const H = preload("res://world/heap/heap_materials.gd")
const P = preload("res://world/heap/heap_props.gd")
const B = preload("res://world/buffet/buffet_props.gd")

var layout: HeapLayout = HeapLayout.new()
var root: Node3D
var story: ZoneStoryText
var time: float = 0.0
## True while the player rides a mount: the scree is only walkable then.
var mounted: bool = false
var bridge_nodes: Dictionary = {}
var ladder_nodes: Dictionary = {}
var barricade_nodes: Dictionary = {}
var crop_nodes: Dictionary = {}
var stable_nodes: Dictionary = {}
var chute_nodes: Dictionary = {}
## How far each bridge has grown (0 = bare, 1 = done), by growth id.
var bridge_progress: Dictionary = {}
var ladder_progress: Dictionary = {}
## The hero landmarks by id (DUMP-HERO-ROTHEART, DUMP-HERO-JUNK-MOUNTAIN, DUMP-HERO-TRASH-PANDA-THRONE, DUMP-HERO-WINDMILL,
## DUMP-HERO-COMMONS-GREENHOUSE, HEAP-ROOT-GATE), see `_build_landmarks`.
var landmarks: Dictionary = {}
var rotheart: Node3D
## The Rotheart heart's real light (made by the scene, `HeapScene._dress_zone`), pulsed with its glow in `animate`.
var heart_light: OmniLight3D
## The zone is freed (set by the scene before `build`): the corruption gradient recedes to `corruption.freed` of itself.
var freed: bool = false

var _buckets: Dictionary = {}
var _barricade_blockers: Dictionary = {}
var _smashed: Dictionary = {}
var _spinners: Array[Node3D] = []
var _bobbers: Array[Node3D] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func build(parent: Node3D) -> void:
	use_solid_mask("refusemancer")  # Dec 26 (Part B): what draws stops the hero (SolidMask)
	_rng.seed = 33
	layout.build_cached()  # Fable pass Nov 1 (Part 7): the layout as data from the BuildCache (641 ms cold -> a read)
	LoadTiming.detail("heap: layout.build")
	story = ZoneStoryText.for_zone(HeapZone.ID)
	root = Node3D.new()
	root.name = "Heap"
	parent.add_child(root)
	_build_terrain()
	LoadTiming.detail("heap: _build_terrain")
	_build_water()
	LoadTiming.detail("heap: _build_water")
	_build_floor()
	LoadTiming.detail("heap: _build_floor")
	_build_woods()
	LoadTiming.detail("heap: _build_woods")
	_build_overflow()
	LoadTiming.detail("heap: _build_overflow")
	_build_lilies()
	LoadTiming.detail("heap: _build_lilies")
	_build_entrance()
	LoadTiming.detail("heap: _build_entrance")
	_build_landmarks()
	LoadTiming.detail("heap: _build_landmarks")
	_build_pillars()
	LoadTiming.detail("heap: _build_pillars")
	_build_terraces()
	LoadTiming.detail("heap: _build_terraces")
	_build_bridges()
	LoadTiming.detail("heap: _build_bridges")
	_build_ladders()
	LoadTiming.detail("heap: _build_ladders")
	_build_chutes()
	LoadTiming.detail("heap: _build_chutes")
	_build_props()
	LoadTiming.detail("heap: _build_props")
	_build_barricades()
	LoadTiming.detail("heap: _build_barricades")
	_build_signs()
	LoadTiming.detail("heap: _build_signs")
	_build_chests()
	LoadTiming.detail("heap: _build_chests")
	_index_obstacles()
	LoadTiming.detail("heap: _index_obstacles")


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
	var area: HeapLayout.Area = layout.area_at(pos.x, pos.z)
	if area == null:
		return [] as Array[String]
	return [area.id, area.title] as Array[String]


func is_floor_at(pos: Vector3) -> bool:
	var surface: HeapLayout.Surface = layout.surface_at(pos.x, pos.z)
	return surface == HeapLayout.Surface.GROUND or surface == HeapLayout.Surface.PEAK or surface == HeapLayout.Surface.ROUGH or surface == HeapLayout.Surface.BRIDGE


## Footsteps: junk gravel by default, compost dirt in the Commons and the farm rows, gravel by the stream, squelching mud in the wetlands, planks on bridges.
func surface_at(pos: Vector3) -> StringName:
	if layout.surface_at(pos.x, pos.z) == HeapLayout.Surface.BRIDGE:
		return &"wood"
	# Fix pass Nov 4 (Part 4.3): the trodden paths are packed dirt everywhere (through the wetlands they used to squelch like mud).
	if layout.surface_at(pos.x, pos.z) == HeapLayout.Surface.GROUND and layout.path_weight(pos.x, pos.z) > 0.5:
		return &"dirt"
	var area: HeapLayout.Area = layout.area_at(pos.x, pos.z)
	match area.id if area != null else "":
		"commons", "farm":
			return &"dirt"
		"stream":
			return &"gravel"
		"wetlands":
			return &"mashed"
	return &"junk"


func map_bounds() -> Rect2:
	var bounds: Rect2 = Rect2(HeapLayout.MIN_CORNER - Vector2(2, 2), HeapLayout.MAX_CORNER - HeapLayout.MIN_CORNER + Vector2(4, 4))
	return bounds.expand(Vector2(HeapLayout.ENTRANCE_X, HeapLayout.ENTRANCE_Z1 + 4.0))


## True when (x, z) lies on a stretch of vine bridge that has already grown.
func on_grown_bridge(pos: Vector3) -> bool:
	var bridge: HeapLayout.Bridge = layout.bridge_at(pos.x, pos.z)
	if bridge == null:
		return false
	return layout.bridge_fraction(bridge, pos.x, pos.z) <= float(bridge_progress.get(bridge.id, 0.0)) + 0.0001


## The middle of a stair, ramp or ladder (they all run south to north): not the strip along each side, where the wall beside the way
## is real and the baked mask keeps the hero a body off it.
const WAY_SIDE: float = 0.35

func on_sloped_way(pos: Vector3) -> bool:
	# an arched bridge deck rises above the walk line just as steps do (the centre bridge: the reach smoke was sent a 99 m way round)
	if layout.bridge_at(pos.x, pos.z) != null:
		return true
	var ramp: HeapLayout.Ramp = layout.ramp_at(pos.x, pos.z)
	return ramp != null and pos.x >= ramp.rect.position.x + WAY_SIDE and pos.x <= ramp.rect.end.x - WAY_SIDE


func height_at(pos: Vector3) -> float:
	var surface: HeapLayout.Surface = layout.surface_at(pos.x, pos.z)
	if surface == HeapLayout.Surface.BRIDGE:
		return 0.0
	# Fixes Oct 26: the whole grown strip is walked at deck height, banks included (it was the water only: on the banks the hero walked the
	# ground under the planks and popped up at the water's edge)
	if (surface == HeapLayout.Surface.HAZARD or surface == HeapLayout.Surface.GROUND) and on_grown_bridge(pos):
		var bridge: HeapLayout.Bridge = layout.bridge_at(pos.x, pos.z)
		return bridge.deck_height(bridge.fraction_at(pos.x, pos.z))
	# Nov 29 night (Part D.1): the land AS IT IS DRAWN (it was the layout's formula: at the lip of a bank or a terrace the formula
	# steps within a metre and the 1.25 m terrain grid cannot, so the hero stood up to a metre over the drawn slope)
	return visible_ground_at(pos.x, pos.z)


## Nov 29 night (Part D.1), as the Buffet's on Nov 29: the height of the land as it is drawn at (x, z) - the terrain mesh's own
## triangle there (`_terrain_arrays`: a grid of TERRAIN_STEP squares, each cut from its north-west corner to its south-east one).
## Outside the fine grid (the rim beyond the valley's walls, where nobody walks) the formula is the answer.
func visible_ground_at(x: float, z: float) -> float:
	var step: float = HeapLayout.TERRAIN_STEP
	var x0: float = HeapLayout.MIN_CORNER.x - TERRAIN_MARGIN
	var z0: float = HeapLayout.MIN_CORNER.y - TERRAIN_MARGIN - 15.0
	var cx: float = x0 + floorf((x - x0) / step) * step
	var cz: float = z0 + floorf((z - z0) / step) * step
	if not Rect2(x0 + 35.0, z0 + 50.0, 75.0, 145.0).has_point(Vector2(cx + step * 0.5, cz + step * 0.5)):
		return layout.ground_height(x, z)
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
	return layout.ground_height(x, z)


## True when (x, z) is in the stream or a pit with no grown bridge under it: the player falls in.
func is_in_hazard(pos: Vector3) -> bool:
	return layout.surface_at(pos.x, pos.z) == HeapLayout.Surface.HAZARD and not on_grown_bridge(pos)


func add_blocker(pos: Vector3, radius: float) -> void:
	_add_obstacle(Vector3(pos.x, pos.z, radius))


## The player may wade into the water or a pit (and fall in); never off the land or up a cliff, and onto the scree only
## on a mount.
func is_walkable(pos: Vector3, body_radius: float = StorybookScale.BODY_RADIUS) -> bool:
	return _walkable(pos, body_radius, false)


## Fable pass Nov 10 (Part 1.6): walkable with the junk barricades counted smashed (the goal arrows route to a barricade, not round the world).
func is_walkable_through_barricades(pos: Vector3, body_radius: float = StorybookScale.BODY_RADIUS) -> bool:
	return _walkable(pos, body_radius, true)


func _walkable(pos: Vector3, body_radius: float, through_barricades: bool) -> bool:
	if masked(pos):
		return false
	var surface: HeapLayout.Surface = layout.surface_at(pos.x, pos.z)
	if surface == HeapLayout.Surface.BRIDGE:
		# the way in: the deck between the kerbs; the kerbs are the edge
		return absf(pos.x - HeapLayout.ENTRANCE_X) <= HeapLayout.ENTRANCE_HALF_WIDTH - HeapLayout.ENTRANCE_RAIL and not _hits_obstacle(pos, body_radius)
	if surface == HeapLayout.Surface.VOID or surface == HeapLayout.Surface.CLIFF:
		return false
	if surface == HeapLayout.Surface.ROUGH and not mounted:
		return false
	if HeapLayout.edge_distance(pos.x, pos.z) < 0.35:
		return false
	return not _hits_obstacle(pos, body_radius) and (through_barricades or not _hits_barricade(pos, body_radius))


## Enemies stay on dry ground, summits and the scree: never in the water, a pit or on a cliff.
func is_enemy_walkable(pos: Vector3, body_radius: float = 0.25) -> bool:
	var surface: HeapLayout.Surface = layout.surface_at(pos.x, pos.z)
	if surface != HeapLayout.Surface.GROUND and surface != HeapLayout.Surface.PEAK and surface != HeapLayout.Surface.ROUGH:
		return false
	if HeapLayout.edge_distance(pos.x, pos.z) < 0.6 or layout.hazard_depth(pos.x, pos.z) > -0.9:
		return false
	return not _hits_obstacle(pos, body_radius) and not _hits_barricade(pos, body_radius)


func has_line_of_sight(a: Vector3, b: Vector3) -> bool:
	var steps: int = maxi(1, int(a.distance_to(b) / 0.6))
	for i: int in range(steps + 1):
		var point: Vector3 = a.lerp(b, float(i) / float(steps))
		var surface: HeapLayout.Surface = layout.surface_at(point.x, point.z)
		if surface == HeapLayout.Surface.VOID or surface == HeapLayout.Surface.CLIFF or surface == HeapLayout.Surface.HAZARD:
			return false
		if _hits_obstacle(point, 0.1) or _hits_barricade(point, 0.1):
			return false
	return true


func barricade_radius(barricade_id: String) -> float:
	return HeapLayout.BARRICADE_RADIUS if barricade_id == "gate" else 1.8


func is_barricade_standing(barricade_id: String) -> bool:
	return _barricade_blockers.has(barricade_id) and not _smashed.has(barricade_id)


## Removes a junk barricade from the walkability (the scene plays the smash).
func smash_barricade(barricade_id: String) -> void:
	_smashed[barricade_id] = true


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


func _hits_barricade(pos: Vector3, radius: float) -> bool:
	for id: Variant in _barricade_blockers.keys():
		if _smashed.has(id):
			continue
		var blocker: Vector3 = _barricade_blockers[id] as Vector3
		var reach: float = barricade_radius(str(id)) + radius
		if Vector2(pos.x - blocker.x, pos.z - blocker.z).length_squared() < reach * reach:
			return true
	return false


func _index_obstacles() -> void:
	for obstacle: Vector3 in layout.obstacles:
		_add_obstacle(obstacle)
	for id: String in layout.barricade_positions.keys():
		_barricade_blockers[id] = layout.barricade_positions[id] as Vector3


## The slide route of a chute as world points (x, y, z): from the top, down the mountain, to the landing.
func chute_points(chute: HeapLayout.Chute) -> Array[Vector3]:
	var points: Array[Vector3] = []
	var top: float = layout.ground_height(chute.path[0].x, chute.path[0].y)
	var end: Vector2 = chute.path[chute.path.size() - 1]
	var bottom: float = layout.ground_height(end.x, end.y)
	for index: int in range(chute.path.size()):
		var t: float = float(index) / float(maxi(chute.path.size() - 1, 1))
		var ground: float = layout.ground_height(chute.path[index].x, chute.path[index].y)
		var slope: float = lerpf(top, bottom, t)
		points.append(Vector3(chute.path[index].x, maxf(ground, slope) + 0.25, chute.path[index].y))
	return points


# ---- Terrain ----------------------------------------------------------------------------------------


static func _noise(x: float, z: float) -> float:
	return fposmod(sin(x * 12.9898 + z * 78.233) * 43758.5453, 1.0)


func _tri(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	for vertex: Vector3 in [a, b, c]:
		surface.set_color(color)
		surface.add_vertex(vertex)


func _vertex(x: float, z: float) -> Vector3:
	return Vector3(x, layout.ground_height(x, z), z)


## The cliffs' stone: cool grey-violet strata with moss on the top courses and a wet band at the water, read by the terrace faces, the valley's walls,
## the banks and the ramps' kerbs.
const STRATA_LIGHT: Color = Color(0.7, 0.66, 0.74)
const STRATA_DARK: Color = Color(0.47, 0.42, 0.54)
const STRATA_MOSS: Color = Color(0.4, 0.55, 0.3)


func _strata(y: float, x: float, z: float, top: float) -> Color:
	var band: float = sin((y + _noise(floorf(x * 0.3), floorf(z * 0.3)) * 0.6) * 3.0) * 0.5 + 0.5
	var color: Color = STRATA_DARK.lerp(STRATA_LIGHT, band)
	color = color.lerp(STRATA_MOSS, smoothstep(1.2, 0.0, top - y) * 0.7)
	var twist: float = twist_at(x, z)
	if twist > 0.0:
		color = color.lerp(Color.html(str(layout.corruption.get("tint", "#5a2f6e"))), twist * 0.35)
	return color


## `steep`: 0 on level ground, 1 on a vertical face (from the triangle's normal), so the cliff bands, the banks and the valley's walls read as stone.
func _terrain_color(centroid: Vector3, steep: float = 0.0) -> Color:
	var x: float = centroid.x
	var z: float = centroid.z
	var jitter: float = (_noise(x * 0.7, z * 0.7) - 0.5) * 0.03
	var edge: float = HeapLayout.edge_distance(x, z)
	if edge < 0.0:
		if z > HeapLayout.MAX_CORNER.y - 2.0 and x > HeapLayout.MIN_CORNER.x and x < HeapLayout.MAX_CORNER.x:
			return H.GRASS_DARK.lerp(H.DIRT, clampf(absf(centroid.y) / 2.5, 0.0, 1.0))
		# the valley's walls: stone up to the wooded rim, meadow on top
		var top: float = layout.ground_height(x, z) + 0.01
		if steep > 0.25:
			return _strata(centroid.y, x, z, top + 1.5).lightened(jitter)
		return H.GRASS_DARK.lerp(H.MOSS, 0.5).lightened(jitter)
	var surface: HeapLayout.Surface = layout.surface_at(x, z)
	if surface == HeapLayout.Surface.CLIFF or steep > 0.45:
		var tier_top: float = HeapLayout.tier_height(HeapLayout.tier_at(x, z - HeapLayout.CLIFF_WIDTH - 0.5))
		return _strata(centroid.y, x, z, maxf(tier_top, centroid.y)).lightened(jitter)
	if surface == HeapLayout.Surface.PEAK:
		var patch: float = _noise(floorf(x * 0.8), floorf(z * 0.8))
		if patch < 0.3:
			return H.RUST.lerp(H.MOSS, 0.4).lightened(jitter)
		return H.MOSS.lerp(H.GRASS, 0.5).lightened(jitter)
	var depth: float = layout.hazard_depth(x, z)
	if depth > -0.4:
		for pit: Vector3 in layout.pits:
			if Vector2(x - pit.x, z - pit.y).length() <= pit.z + 0.4:
				return H.SLUDGE.darkened(0.2)
		return Color(0.16, 0.34, 0.34)
	var color: Color = H.GRASS.lerp(H.MEADOW, _noise(floorf(x * 0.3), floorf(z * 0.3))).lightened(jitter)
	var area: HeapLayout.Area = layout.area_at(x, z)
	if area != null:
		match area.id:
			"farm":
				if z > 64.0:
					var cell: int = (int(floorf(x / 4.0)) * 3 + int(floorf(z / 4.0)) * 5) % 4
					color = [H.GOLD_FIELD, H.GRASS, H.DIRT, H.MEADOW][absi(cell)].lightened(jitter)
				else:
					color = color.lerp(H.DIRT_DARK, 0.3 + 0.2 * _noise(floorf(x * 0.5), floorf(z * 0.5)))
			"peaks":
				color = color.lerp(H.RUST if z > 60.0 else H.STONE.lerp(H.DIRT, _noise(x, z) * 0.6), 0.3)
			"throne":
				color = color.lerp(H.RUST, 0.2)
			"wetlands":
				color = color.lerp(H.SLUDGE.lightened(0.15), 0.3 + 0.25 * _noise(floorf(x * 0.5), floorf(z * 0.5)))
	if surface == HeapLayout.Surface.ROUGH:
		color = H.STONE.lerp(H.DIRT, _noise(x * 1.3, z * 1.3) * 0.7).lightened(jitter)
	if depth > -2.0:
		color = color.lerp(H.DIRT_DARK, smoothstep(-2.0, -0.4, depth) * 0.7)
	# the corruption gradient (data/zone_styles/heap.json): violet and dark toward the Rotheart
	var twist: float = twist_at(x, z)
	if twist > 0.0:
		var tint: Color = Color.html(str(layout.corruption.get("tint", "#5a2f6e")))
		color = color.lerp(tint, twist * float(layout.corruption.get("ground", 0.5))).darkened(twist * float(layout.corruption.get("darken", 0.2)))
	var plaza_distance: float = Vector2(x - HeapLayout.PLAZA_CENTER.x, z - HeapLayout.PLAZA_CENTER.y).length()
	if plaza_distance < HeapLayout.PLAZA_RADIUS + 3.0:
		color = color.lerp(H.DIRT.lerp(H.STRAW, 0.4 + _noise(floorf(x * 1.5), floorf(z * 1.5)) * 0.25), 1.0 - smoothstep(HeapLayout.PLAZA_RADIUS, HeapLayout.PLAZA_RADIUS + 3.0, plaza_distance))
	var path: float = layout.path_weight(x, z)
	if path > 0.0 and surface == HeapLayout.Surface.GROUND:
		color = color.lerp(H.DIRT.lightened(0.1 + jitter), path * 0.85)
	return color


func _build_terrain() -> void:
	# Performance pass Oct 25: the land mesh (1.1 s of sampling) comes from BuildCache after the first build; the key holds the freed state and
	# a coarse sample of the heights and colours it is made from (a layout or gradient change makes a new mesh).
	var sample: PackedFloat32Array = PackedFloat32Array()
	for gz: int in range(16):
		for gx: int in range(16):
			var at: Vector3 = _vertex(HeapLayout.MIN_CORNER.x + (HeapLayout.MAX_CORNER.x - HeapLayout.MIN_CORNER.x) * float(gx) / 15.0, HeapLayout.MIN_CORNER.y + (HeapLayout.MAX_CORNER.y - HeapLayout.MIN_CORNER.y) * float(gz) / 15.0)
			var tone: Color = _terrain_color(at, 0.3)
			sample.append_array([at.y, tone.r, tone.g, tone.b])
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_MD5)
	ctx.update(sample.to_byte_array())
	var arrays: Variant = BuildCache.fetch("heap_land_%d_%s" % [1 if freed else 0, ctx.finish().hex_encode().substr(0, 12)], _terrain_arrays)
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays as Array)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = H.terrain()
	instance.name = "Land"
	instance.set_meta(&"no_range_cull", true)
	instance.set_meta(&"no_occlusion_fade", true)
	root.add_child(instance)
	# Batch 15 pass (Part 3.1): the rim closed from behind. At the south-east and south-west corners the trailing camera sits inside the
	# ravine's rim cliff and looked out through its culled back face at the fog (a pale wedge across the view). The same land drawn once
	# more, back faces only, in shadowed rock: from inside the cliff the view ends in dark stone. Seen from the walk side it draws nothing.
	var back: MeshInstance3D = MeshInstance3D.new()
	back.mesh = mesh
	back.material_override = H.land_back()
	back.name = "LandBack"
	back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	back.set_meta(&"no_range_cull", true)
	back.set_meta(&"no_occlusion_fade", true)
	back.set_meta(StyleToon.META_NO_TOON, true)
	back.set_meta(PaintedClasses.META_NO_PAINT, true)
	root.add_child(back)


func _terrain_arrays() -> Array:
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	# the valley and its walls: the land goes on past the rims (the terraces' levels, then the walls rising to the wooded rim), down to the pool south.
	# The walkable land and the walls are sampled at TERRAIN_STEP; the rim beyond the walls (flat but for a slow rise) at four times that, in a ring
	# whose inner edge coincides with the fine grid's edge (both are multiples of the coarse step from the same origin).
	var step: float = HeapLayout.TERRAIN_STEP
	var coarse: float = step * 4.0
	var x0: float = HeapLayout.MIN_CORNER.x - TERRAIN_MARGIN
	var z0: float = HeapLayout.MIN_CORNER.y - TERRAIN_MARGIN - 15.0
	# the fine rectangle's edges lie on the coarse grid (35, 50, 75 and 145 m from the origin are all multiples of 5), so no coarse cell straddles it
	var inner: Rect2 = Rect2(x0 + 35.0, z0 + 50.0, 75.0, 145.0)
	var cols: int = int(ceilf((HeapLayout.MAX_CORNER.x - HeapLayout.MIN_CORNER.x + 2.0 * TERRAIN_MARGIN) / step))
	var rows: int = int(ceilf((HeapLayout.MAX_CORNER.y - HeapLayout.MIN_CORNER.y + 2.0 * TERRAIN_MARGIN + 15.0) / step))
	for row: int in range(rows):
		for col: int in range(cols):
			var x: float = x0 + float(col) * step
			var z: float = z0 + float(row) * step
			var fine: bool = inner.has_point(Vector2(x + step * 0.5, z + step * 0.5))
			if not fine:
				# a coarse cell: only its origin cell draws it (the fine origin that lies on the coarse grid)
				if int(round((x - x0) / step)) % 4 != 0 or int(round((z - z0) / step)) % 4 != 0:
					continue
			var size: float = step if fine else coarse
			var p00: Vector3 = _vertex(x, z)
			var p10: Vector3 = _vertex(x + size, z)
			var p01: Vector3 = _vertex(x, z + size)
			var p11: Vector3 = _vertex(x + size, z + size)
			var c1: Vector3 = (p00 + p10 + p11) / 3.0
			var c2: Vector3 = (p00 + p11 + p01) / 3.0
			var n1: Vector3 = (p10 - p00).cross(p11 - p00).normalized()
			var n2: Vector3 = (p11 - p00).cross(p01 - p00).normalized()
			_tri(surface, p00, p10, p11, _terrain_color(c1, 1.0 - absf(n1.y)))
			_tri(surface, p00, p11, p01, _terrain_color(c2, 1.0 - absf(n2.y)))
	surface.generate_normals()
	return surface.commit_to_arrays()


## How far past the rims the terrain mesh goes (the valley's walls and the wooded rim above them).
const TERRAIN_MARGIN: float = 40.0


func _outline(inset: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var low: Vector2 = HeapLayout.MIN_CORNER + Vector2(inset, inset)
	var high: Vector2 = HeapLayout.MAX_CORNER - Vector2(inset, inset)
	var radius: float = maxf(HeapLayout.CORNER_RADIUS - inset, 1.0)
	var corners: Array[Vector2] = [Vector2(high.x - radius, low.y + radius), Vector2(high.x - radius, high.y - radius), Vector2(low.x + radius, high.y - radius), Vector2(low.x + radius, low.y + radius)]
	var arc_steps: int = 8
	for corner_index: int in range(4):
		var start: float = -PI * 0.5 + float(corner_index) * PI * 0.5
		for step: int in range(arc_steps + 1):
			var angle: float = start + PI * 0.5 * float(step) / float(arc_steps)
			points.append(corners[corner_index] + Vector2(cos(angle), sin(angle)) * radius)
	return points


func _build_floor() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(620.0, 620.0)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = plane
	# the land goes on to the horizon (the paint-overs: meadows and woods beyond the Dump), just under the rim's grass lip, not a sea 26 m down
	instance.material_override = H.flat(Color(0.4, 0.52, 0.24))
	instance.position = Vector3(50.0, -5.5, 60.0)
	instance.name = "FarGround"
	instance.set_meta(&"no_range_cull", true)
	instance.set_meta(&"no_occlusion_fade", true)
	root.add_child(instance)


## The woods beyond the Dump (the paint-overs' tree line): vine oaks and tyre birches in a band 5 to 24 m outside the west, north and east rims (never the
## south, where the cameras stand), kept off the Rotheart's mound and roots, the throne's dais and Junk Mountain; painted cards in two MultiMesh fields, no shadows.
func _build_woods() -> void:
	var entries: Dictionary = {"dump_oak": [] as Array[Dictionary], "dump_birch": [] as Array[Dictionary]}
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4242
	var outline: PackedVector2Array = _outline(-6.0)
	for index: int in range(outline.size()):
		var a: Vector2 = outline[index]
		var b: Vector2 = outline[(index + 1) % outline.size()]
		var steps: int = int(a.distance_to(b) / 3.2) + 1
		for step: int in range(steps):
			var base: Vector2 = a.lerp(b, float(step) / float(steps))
			var outward: Vector2 = (base - Vector2(50.0, 40.0)).normalized()
			for row: int in range(3):
				var p: Vector2 = base + outward * (float(row) * 6.0 + rng.randf_range(-1.5, 2.5)) + Vector2(rng.randf_range(-1.2, 1.2), rng.randf_range(-1.2, 1.2))
				# never along the south rim (the cameras stand there looking north, and the land drops to the pool), off the Rotheart's mound and the throne
				if p.y > HeapLayout.MAX_CORNER.y - 24.0:
					continue
				if p.y < HeapLayout.MIN_CORNER.y + 2.0 and absf(p.x - HeapLayout.ROTHEART.x) < 34.0:
					continue
				if p.y < HeapLayout.MIN_CORNER.y + 2.0 and absf(p.x - HeapLayout.THRONE.x) < 13.0:
					continue
				if p.distance_to(HeapLayout.JUNK_MOUNTAIN) < 30.0:
					continue
				var kind: String = "dump_birch" if rng.randf() < 0.35 else "dump_oak"
				# the big ones on the wooded rim above the walls (the reference's giant trees closing the valley)
				var big: float = 1.0 if row < 2 else 2.2
				(entries[kind] as Array[Dictionary]).append({"pos": Vector3(p.x, layout.ground_height(p.x, p.y) - 0.3, p.y), "scale": (rng.randf_range(1.1, 1.6) + float(row) * 0.15) * big})
	for kind: String in entries.keys():
		var field: MultiMeshInstance3D = KitFoliage.tree_field(root, kind, entries[kind] as Array[Dictionary], false)
		if field != null:
			field.name = "Woods_%s" % kind
			field.set_meta(&"no_range_cull", true)


# ---- The way in and the landmarks (docs/art/heap_slice.md, Part A) -------------------------------------------


## Half the overflow pool's size (x across, z along the bridge).
const OVERFLOW_HALF: Vector2 = Vector2(13.0, 16.5)


## The overflow pool the entrance bridge crosses: a sludge-green plane south of the rim, below the rim's top layer.
func _build_overflow() -> void:
	# Phase 2 cycle 7: an oval with a muddy bank instead of a 24 x 30 m rectangle - its straight edges read as an unfinished plane from the bridge.
	var centre: Vector3 = Vector3(HeapLayout.ENTRANCE_X, -0.75, HeapLayout.MAX_CORNER.y + 13.0)
	var bank_mesh: CylinderMesh = CylinderMesh.new()
	bank_mesh.top_radius = 1.0
	bank_mesh.bottom_radius = 1.0
	bank_mesh.height = 0.02
	bank_mesh.radial_segments = 48
	bank_mesh.rings = 1
	var bank: MeshInstance3D = MeshInstance3D.new()
	bank.mesh = bank_mesh
	bank.material_override = H.flat(Color(0.3, 0.27, 0.16))
	# just above the far ground (-0.95): any higher and the water reads as shallow foam all over
	bank.position = Vector3(centre.x, -0.935, centre.z)
	bank.scale = Vector3(OVERFLOW_HALF.x + 1.6, 1.0, OVERFLOW_HALF.y + 1.6)
	bank.name = "OverflowBank"
	bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bank.set_meta(&"no_range_cull", true)
	bank.set_meta(&"no_occlusion_fade", true)
	root.add_child(bank)
	var pool_mesh: CylinderMesh = bank_mesh.duplicate() as CylinderMesh
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = pool_mesh
	instance.scale = Vector3(OVERFLOW_HALF.x, 1.0, OVERFLOW_HALF.y)
	instance.material_override = H.overflow_sludge()
	instance.position = centre
	instance.name = "OverflowPool"
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.set_meta(&"no_range_cull", true)
	instance.set_meta(&"no_occlusion_fade", true)
	instance.set_meta(PaintedClasses.META_NO_PAINT, true)
	root.add_child(instance)


const LILY_CARD: String = "DUMP-PLANT-LILY"


## Lily pads and short reeds at the still water's edges (art import Oct 22, DUMP-PLANT-LILY; there were none): clumps just inside the ravine's banks every
## five or six metres, the banks taken in turn, kept 2.5 m off every bridge; round the overflow pool's rim either side of the entrance bridge (the pool's
## north edge lies under the land). 0.8 to 1.0 m tall, the pads on the water; one card field, no shadows. The drain pool is left bare (its grate fills it)
## and the plateau has no ponds. Nothing while the plant has no art.
func _build_lilies() -> void:
	if not EnvKit.has_art(LILY_CARD):
		return
	var spots: Array = []
	var x: float = HeapLayout.MIN_CORNER.x + 2.5
	var step: int = 0
	while x < HeapLayout.RAVINE_END_X - 1.5:
		var side: float = 1.0 if step % 2 == 0 else -1.0
		var at: Vector2 = Vector2(x, HeapLayout.stream_z(x) + side * (HeapLayout.STREAM_HALF_WIDTH - 0.6))
		var clear: bool = true
		for bridge: HeapLayout.Bridge in layout.bridges:
			if Geometry2D.get_closest_point_to_segment(at, bridge.a, bridge.b).distance_to(at) < HeapLayout.BRIDGE_HALF_WIDTH + 2.5:
				clear = false
		if clear:
			spots.append([Vector3(at.x, HeapLayout.WATER_LEVEL + 0.02, at.y), 0.8 + 0.1 * float(step % 3)])
		x += 4.8 + 1.1 * float(step % 3)
		step += 1
	var centre: Vector2 = Vector2(HeapLayout.ENTRANCE_X, HeapLayout.MAX_CORNER.y + 13.0)
	for index: int in range(16):
		var a: float = TAU * (float(index) + 0.3) / 16.0
		var at: Vector2 = centre + Vector2(cos(a) * OVERFLOW_HALF.x, sin(a) * OVERFLOW_HALF.y) * 0.86
		if absf(at.x - HeapLayout.ENTRANCE_X) < HeapLayout.ENTRANCE_HALF_WIDTH + 3.0 or at.y < HeapLayout.MAX_CORNER.y + 1.5:
			continue
		spots.append([Vector3(at.x, -0.73, at.y), 0.85 + 0.1 * float(index % 2)])
	if spots.is_empty():
		return
	var field: Node3D = HeapTerraces.card_field(LILY_CARD, spots, "LilyPads")
	root.add_child(field)


## The plank bridge from the land's south rim out over the overflow pool to its far landing: the hero arrives on it and walks north into the
## Commons; its kerbs are the walkable edge (`is_walkable`), its gate pillars and landing posts block.
func _build_entrance() -> void:
	var length: float = HeapLayout.ENTRANCE_Z1 - HeapLayout.ENTRANCE_Z0
	var bridge: Node3D = HeapLandmarks.entrance_bridge(length, HeapLayout.ENTRANCE_HALF_WIDTH * 2.0)
	root.add_child(bridge)
	bridge.position = Vector3(HeapLayout.ENTRANCE_X, 0.0, HeapLayout.ENTRANCE_Z0)
	_add_circles(bridge, bridge.position, 0.0)
	_never_cull(bridge, true)


## The hero models (`HeapLandmarks` through `HeroLandmarks`, the approved concepts): the Rotheart, Junk Mountain and the Trash Panda Throne are views
## beyond the rim (never culled or faded; the throne's stair reaches the land and its circles block there), the windmill and the greenhouse stand on flat
## kept-clear ground with their circles solid, the root gate is the Rotheart's door on the land (the layout's LANDMARK_BLOCKERS carry the same circles
## for the layout-only readers). Spinners turn in `animate`; the Rotheart's heart pulses.
func _build_landmarks() -> void:
	rotheart = _place_landmark("DUMP-HERO-ROTHEART", _hero("DUMP-HERO-ROTHEART", HeapLayout.ROTHEART_SIZE), HeapLayout.ROTHEART, 0.0, true)
	var mountain: Node3D = _place_landmark("DUMP-HERO-JUNK-MOUNTAIN", _hero("DUMP-HERO-JUNK-MOUNTAIN", HeapLayout.JUNK_MOUNTAIN_SIZE), HeapLayout.JUNK_MOUNTAIN, -48.0, true)
	var throne: Node3D = _place_landmark("DUMP-HERO-TRASH-PANDA-THRONE", _hero("DUMP-HERO-TRASH-PANDA-THRONE", HeapLayout.THRONE_SIZE), HeapLayout.THRONE, 0.0, true)
	_painted_views(mountain, throne)
	_place_landmark("HEAP-ROOT-GATE", HeapLandmarks.root_gate(HeapLayout.ROOT_GATE_SIZE), HeapLayout.ROOT_GATE, 0.0, false)
	_place_landmark("DUMP-HERO-WINDMILL", _hero("DUMP-HERO-WINDMILL", HeapLayout.WINDMILL_SIZE), HeapLayout.WINDMILL, 0.0, false)
	_place_landmark("DUMP-HERO-COMMONS-GREENHOUSE", _hero("DUMP-HERO-COMMONS-GREENHOUSE", HeapLayout.GREENHOUSE_SIZE), HeapLayout.GREENHOUSE, 0.0, false)
	# Mount Scrapmore is the walkable junk peak (the layout's "scrapmore" peak, part of the land mesh): a marker at its summit carries the concept it is
	# modelled after (art import Oct 22, DUMP-HERO-SCRAPMORE; concept only, no remodel). Not a landmark entry: nothing blocks, culls or fades by it.
	for peak: HeapLayout.Peak in layout.peaks:
		if peak.id == "scrapmore":
			var marker: Node3D = Node3D.new()
			marker.name = "MountScrapmore"
			marker.position = Vector3(peak.center.x, peak.height, peak.center.y)
			marker.set_meta("concept", "DUMP-HERO-SCRAPMORE")  # modelled after the painted concept (art import Oct 22)
			root.add_child(marker)
	for node: Variant in landmarks.values():
		if (node as Node3D).has_meta("spinner"):
			_spinners.append((node as Node3D).get_meta("spinner") as Node3D)


## Art import Oct 29: the painted Junk Mountain (tyres, a rusted car, a goat on top) stands where the moss-lump model stood (the model is hidden,
## its circles kept); the painted throne dumpster with its bottle-cap banners sits on the throne's top tier behind the raccoon king (it was a
## plain bin); corruption decals (fungus clusters, split roots) spread on the ground before the throne and the Rotheart's root gate.
const PAINTED_MOUNTAIN_HEIGHT: float = 34.0
const PAINTED_MOUNTAIN_FORWARD: float = 6.0
const THRONE_DUMPSTER_HEIGHT: float = 8.6
## Local (x, y over the top tier, z) of the dumpster card on the throne model (its top tier ends at y 6.4, the king sits at z -3.6).
const THRONE_DUMPSTER_AT: Vector3 = Vector3(0.0, 6.2, -5.4)
## (x, z, width, yaw) of the corruption decals, as offsets from the throne and the root gate.
const CORRUPTION_DECALS: Array[Vector4] = [Vector4(-3.5, 9.0, 2.2, 10.0), Vector4(4.0, 11.0, 2.6, 80.0), Vector4(-1.0, 14.0, 1.8, 200.0)]
const ROOT_DECALS: Array[Vector4] = [Vector4(-5.5, 5.0, 2.4, 40.0), Vector4(5.0, 6.0, 2.0, 130.0), Vector4(0.5, 8.5, 1.6, 300.0)]


func _painted_views(mountain: Node3D, throne: Node3D) -> void:
	if mountain != null:
		var at: Vector3 = mountain.position + Vector3(0.0, 0.0, PAINTED_MOUNTAIN_FORWARD)
		var card: Node3D = KitPieces.stand(root, "DUMP-HERO-JUNK-MOUNTAIN", at, PAINTED_MOUNTAIN_HEIGHT, false)
		if card != null:
			mountain.visible = false
			_never_cull(card, true)
	if throne != null:
		var dumpster: Node3D = KitPieces.stand(root, "DUMP-HERO-THRONE-DUMPSTER", throne.position + THRONE_DUMPSTER_AT, THRONE_DUMPSTER_HEIGHT, false)
		if dumpster != null:
			_never_cull(dumpster, true)
	var index: int = 0
	for set_spec: Array in [[HeapLayout.THRONE, CORRUPTION_DECALS], [HeapLayout.ROOT_GATE, ROOT_DECALS]]:
		var origin: Vector2 = set_spec[0] as Vector2
		for spec: Vector4 in set_spec[1] as Array[Vector4]:
			var p: Vector3 = Vector3(origin.x + spec.x, 0.0, origin.y + spec.y)
			if not is_floor_at(p):
				continue
			p.y = layout.ground_height(p.x, p.z)
			KitPieces.ground(root, "DUMP-DEC-CORRUPTION-%02d" % (index % 6 + 1), p, spec.w, spec.z)
			index += 1


func _hero(id: String, size: Vector3) -> Node3D:
	return LandmarkKit.build({"id": id, "kind": "facade", "size": [size.x, size.y, size.z]})


## A landmark at (x, z) turned by `yaw`, hanging off the root (never chunk-culled): a view stands at y 0 off the land and never fades; a region
## landmark stands on the (flat) ground with its circles solid.
func _place_landmark(id: String, node: Node3D, at: Vector2, yaw: float, view: bool) -> Node3D:
	if node == null:
		return null
	root.add_child(node)
	# a view stands on the land beyond the rim at its level (the Rotheart's mound is the plateau's height); a region landmark on the flat ground
	node.position = Vector3(at.x, layout.ground_height(at.x, at.y) - (0.4 if view else 0.0), at.y)
	node.rotation_degrees.y = yaw
	_add_circles(node, node.position, yaw)
	_never_cull(node, view)
	landmarks[id] = node
	return node


## The blocking circles a built piece carries (meta "circles", local x, z, radius) at world position `pos` turned by `yaw` degrees.
func _add_circles(node: Node3D, pos: Vector3, yaw: float) -> void:
	var basis: Basis = Basis(Vector3.UP, deg_to_rad(yaw))
	for circle: Variant in node.get_meta("circles", []) as Array:
		var local: Vector3 = circle as Vector3
		var world: Vector3 = pos + basis * Vector3(local.x, 0.0, local.y)
		_add_obstacle(Vector3(world.x, world.z, local.z))


## Small decoration never casts a shadow (the blossom beds, the cliff vines, the rope fences, the abutments): the shadow pass is fill the iGPU cannot spare.
func _no_shadow(node: Node3D) -> void:
	for piece: Node in node.find_children("*", "MeshInstance3D", true, false):
		(piece as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Every mesh of a piece opts out of the range cull (and of the camera fade when `never_fade`): the far views and the floor the hero walks on.
func _never_cull(node: Node3D, never_fade: bool) -> void:
	var pieces: Array[Node] = node.find_children("*", "MeshInstance3D", true, false)
	pieces.append(node)
	for piece: Node in pieces:
		piece.set_meta(&"no_range_cull", true)
		if never_fade:
			piece.set_meta(&"no_occlusion_fade", true)


# ---- Water (docs/art/verdant_dump_v2.md, Part B) ---------------------------------------------------------------


## The river: the gorge down the west edge (its level stepping with the terraces), the ravine below the market, the drain pool at its east end; the
## sludge chasm across the compost terrace and the two compost pits; the waterfalls where the levels step; bottles drifting in the ravine.
func _build_water() -> void:
	var gorge_z0: float = HeapLayout.GORGE_FROM_Z - 0.4
	var gorge_z1: float = HeapLayout.stream_z(HeapLayout.GORGE_X) - 1.0
	var gorge_half: float = HeapLayout.GORGE_HALF_WIDTH + 0.6
	# the gorge in three level reaches (the strips overlap a little at the falls)
	var edge2: float = HeapLayout.tier_edge_z(2, HeapLayout.GORGE_X)
	var reaches: Array = [[gorge_z0, edge2 + 0.3], [edge2 - 0.2, gorge_z1 + 0.2]]
	for index: int in range(reaches.size()):
		var reach: Array = reaches[index] as Array
		var level: float = HeapLayout.gorge_water_level((float(reach[0]) + float(reach[1])) * 0.5)
		var strip: MeshInstance3D = HeapWater.strip(func(s: float) -> Vector2: return Vector2(HeapLayout.GORGE_X, s), func(_s: float) -> float: return level, float(reach[0]), float(reach[1]), gorge_half, "Gorge%d" % index)
		root.add_child(strip)
	# the ravine from the west wall to the drain
	var ravine: MeshInstance3D = HeapWater.strip(func(s: float) -> Vector2: return Vector2(s, HeapLayout.stream_z(s)), func(_s: float) -> float: return HeapLayout.WATER_LEVEL, HeapLayout.MIN_CORNER.x - 3.0, HeapLayout.RAVINE_END_X + 0.5, HeapLayout.STREAM_HALF_WIDTH + 1.0, "RecyclingStream")
	root.add_child(ravine)
	root.add_child(HeapWater.pool(Vector2(HeapLayout.DRAIN.x, HeapLayout.DRAIN.y), HeapLayout.DRAIN.z + 0.8, HeapLayout.WATER_LEVEL, "DrainPool"))
	var grate: Node3D = HeapTerraces.drain_grate(HeapLayout.DRAIN.z + 0.3)
	root.add_child(grate)
	grate.position = Vector3(HeapLayout.DRAIN.x, HeapLayout.WATER_LEVEL + 0.35, HeapLayout.DRAIN.y)
	# the sludge chasm
	var chasm: MeshInstance3D = HeapWater.strip(func(s: float) -> Vector2: return HeapLayout.CHASM_A.lerp(HeapLayout.CHASM_B, s), func(_s: float) -> float: return HeapLayout.TIER_HEIGHTS[2] - 0.5, -0.1, 1.1, HeapLayout.CHASM_RADIUS + 0.7, "SludgeChasm", 0.1, HeapWater.SLUDGE_SHALLOW, HeapWater.SLUDGE_DEEP)
	root.add_child(chasm)
	B.steam(root, Vector3(HeapLayout.CHASM_A.x, HeapLayout.TIER_HEIGHTS[2] - 0.2, (HeapLayout.CHASM_A.y + HeapLayout.CHASM_B.y) * 0.5), 8, 1.5, 0.8)
	# the compost pits
	for pit: Vector3 in layout.pits:
		var level: float = layout.water_level_at(pit.x, pit.y)
		var disc: CylinderMesh = CylinderMesh.new()
		disc.top_radius = pit.z + 0.7
		disc.bottom_radius = pit.z + 0.7
		disc.height = 0.04
		disc.radial_segments = 24
		var instance: MeshInstance3D = MeshInstance3D.new()
		instance.mesh = disc
		instance.material_override = H.sludge()
		instance.position = Vector3(pit.x, level, pit.y)
		instance.name = "CompostPit"
		instance.set_meta(&"no_range_cull", true)
		instance.set_meta(&"no_occlusion_fade", true)
		root.add_child(instance)
		var rim: Node3D = HeapKitProps.pit_rim(pit.z)
		root.add_child(rim)
		rim.position = Vector3(pit.x, layout.ground_height(pit.x + pit.z + 1.0, pit.y), pit.y)
		B.steam(root, Vector3(pit.x, level + 0.5, pit.y), 6, pit.z * 0.5, 0.7)
		for index: int in range(5):
			var angle: float = float(index) * 1.3
			var bubble: MeshInstance3D = B.ball(root, 0.16, H.flat(Color(0.5, 0.62, 0.2)), Vector3(pit.x + cos(angle) * pit.z * 0.5, level + 0.05, pit.y + sin(angle) * pit.z * 0.5), Vector3(1, 0.5, 1))
			bubble.set_meta("phase", float(index))
			bubble.set_meta("level", level)
			_bobbers.append(bubble)
	# the falls: out of the culvert pipe onto the compost terrace's reach, over the compost terrace's cliff past the big wheel, and into the ravine
	var gx: float = HeapLayout.GORGE_X
	var spout: Node3D = HeapTerraces.pipe_spout(1.1)
	root.add_child(spout)
	spout.position = Vector3(gx, HeapLayout.TIER_HEIGHTS[3] - 0.9, gorge_z0 - 0.6)
	_never_cull(spout, true)
	root.add_child(HeapWater.waterfall(Vector3(gx, HeapLayout.TIER_HEIGHTS[3] - 1.0, gorge_z0 + 0.2), 1.8, Vector2(0.0, 1.0), HeapLayout.gorge_water_level(gorge_z0 + 3.0), "FallSpring"))
	root.add_child(HeapWater.waterfall(Vector3(gx, HeapLayout.gorge_water_level(edge2 - 1.0), edge2 - 0.1), 3.6, Vector2(0.0, 1.0), HeapLayout.gorge_water_level(edge2 + 2.0), "FallCompost"))
	root.add_child(HeapWater.waterfall(Vector3(gx, HeapLayout.gorge_water_level(gorge_z1 - 1.0), gorge_z1 - 0.4), 3.6, Vector2(0.0, 1.0), HeapLayout.WATER_LEVEL, "FallRavine"))
	# the water wheels: the big one at the compost terrace's fall, a smaller one under the spring
	var wheel: Node3D = HeapTerraces.water_wheel(2.3)
	wheel.name = "WaterWheelBig"
	root.add_child(wheel)
	wheel.position = Vector3(gx + 0.4, HeapLayout.gorge_water_level(edge2 + 2.0) + 1.5, edge2 + 2.4)
	wheel.rotation_degrees.y = 90.0
	_never_cull(wheel, true)
	var small: Node3D = HeapTerraces.water_wheel(1.5)
	small.name = "WaterWheelSmall"
	root.add_child(small)
	small.position = Vector3(gx - 0.3, HeapLayout.gorge_water_level(gorge_z0 + 3.0) + 1.0, gorge_z0 + 3.4)
	small.rotation_degrees.y = 90.0
	_never_cull(small, true)
	for node: Node3D in [wheel, small]:
		_spinners.append(node.get_meta("spinner") as Node3D)
	# mist at the ravine's bends and bottles drifting along it
	root.add_child(HeapWater.mist(Vector3(40.0, HeapLayout.WATER_LEVEL + 0.3, HeapLayout.stream_z(40.0)), 2.5, 6))
	root.add_child(HeapWater.mist(Vector3(62.0, HeapLayout.WATER_LEVEL + 0.3, HeapLayout.stream_z(62.0)), 2.5, 6))
	var colors: Array[Color] = [Color(0.3, 0.7, 0.4), Color(0.8, 0.8, 0.85), Color(0.9, 0.7, 0.2), Color(0.3, 0.55, 0.9)]
	for index: int in range(14):
		var bx: float = 20.0 + float(index) * 3.8
		var bz: float = HeapLayout.stream_z(bx) + sin(float(index) * 1.7) * 2.0
		if layout.bridge_at(bx, bz) != null:
			continue
		var bottle: MeshInstance3D = B.cylinder(root, 0.07, 0.09, 0.4, H.flat(colors[index % colors.size()]), Vector3(bx, HeapLayout.WATER_LEVEL + 0.08, bz), 6)
		bottle.rotation_degrees = Vector3(80.0, float(index) * 40.0, 0.0)
		bottle.set_meta("phase", float(index))
		bottle.set_meta("level", HeapLayout.WATER_LEVEL)
		_bobbers.append(bottle)


# ---- The terraces: stairs, ramps, ladders, cliff vines, rope fences --------------------------------------------


## The ways between the terraces (`HeapTerraces` on the layout's ramps), vines draped down every cliff face and rope fences along the lips where a
## route runs beside a drop (the market's edge over the ravine, the landings).
func _build_terraces() -> void:
	for ramp: HeapLayout.Ramp in layout.ramps:
		var node: Node3D = null
		match ramp.kind:
			"stairs":
				node = HeapTerraces.stairs(ramp)
			"ramp":
				node = HeapTerraces.root_ramp(ramp, twist_at(ramp.rect.get_center().x, ramp.rect.get_center().y))
			"ladder":
				node = HeapTerraces.vine_ladder(ramp)
			"scree":
				node = HeapTerraces.scree_slope(ramp)
		if node != null:
			root.add_child(node)
			_never_cull(node, true)
	# vines down the terrace faces and the ravine's north bank, every few metres, clear of the ways up
	var drapes: Array = []
	for tier: int in [1, 2, 3]:
		var x: float = HeapLayout.MIN_CORNER.x + 8.0 + float(tier) * 1.7
		while x < HeapLayout.MAX_CORNER.x - 3.0:
			var edge: float = HeapLayout.tier_edge_z(tier, x)
			var p: Vector2 = Vector2(x, edge - 0.2)
			if layout.ramp_at(x, edge + 0.6) == null and layout.bridge_at(x, edge - 0.5) == null and layout.hazard_depth(x, edge - 0.6) < -0.5 and HeapLayout.edge_distance(x, edge) > 1.0:
				var top: float = layout.ground_height(p.x, p.y)
				var drop: float = top - layout.ground_height(x, edge + HeapLayout.CLIFF_WIDTH + 0.3) if tier > 1 else top - HeapLayout.WATER_LEVEL
				drapes.append([Vector3(x, top, edge + 0.1), clampf(drop * 0.8, 1.2, 5.0), 0.0])
			x += 3.8 + 0.9 * float(int(x) % 3)
	# the valley's walls too: drapes down their inward faces every few metres (the west wall faces east, the east wall faces west)
	for side: float in [-1.0, 1.0]:
		var wall_x: float = HeapLayout.MIN_CORNER.x - 0.6 if side < 0.0 else HeapLayout.MAX_CORNER.x + 0.6
		var z: float = HeapLayout.MIN_CORNER.y + 6.0
		while z < HeapLayout.MAX_CORNER.y - 8.0:
			var top: float = layout.ground_height(wall_x - side * 0.0 + side * 5.0, z)
			drapes.append([Vector3(wall_x + side * 4.6, top - 0.2, z), 4.0 + 1.5 * float(int(z) % 3), -90.0 * side])
			z += 6.5 + 1.1 * float(int(z) % 3)
	var vines: Node3D = HeapTerraces.cliff_vines(drapes)
	root.add_child(vines)
	_never_cull(vines, true)
	_no_shadow(vines)
	# rope fences: along the market's lip over the ravine (either side of the arched bridge's foot) and the farm terrace's lip
	var fences: Array = []
	for span: Array in [[20.0, 25.5, 1.0], [30.5, 42.5, 1.0], [49.5, 70.0, 1.0], [30.5, 42.5, -1.0], [49.5, 66.0, -1.0]]:
		var pts: Array = []
		var x: float = float(span[0])
		while x <= float(span[1]) + 0.01:
			var z: float = HeapLayout.stream_z(x) + float(span[2]) * (HeapLayout.STREAM_HALF_WIDTH + HeapLayout.BANK_WIDTH + 0.5)
			pts.append(Vector3(x, layout.ground_height(x, z), z))
			x += 2.2
		fences.append(pts)
	for index: int in range(fences.size()):
		var fence: Node3D = HeapTerraces.rope_fence(fences[index] as Array, 2.2)
		fence.name = "RopeFence%d" % index
		root.add_child(fence)
		for piece: Node in fence.find_children("*", "MeshInstance3D", true, false):
			piece.set_meta(&"no_occlusion_fade", true)
			piece.remove_meta(&"no_range_cull")
		_no_shadow(fence)


# ---- Growth ---------------------------------------------------------------------------------------------


## The vine bridges: the kit's plank-and-vine segments laid from each bridge's a end toward its b end, each segment lifted to the deck's arch
## (`HeapLayout.Bridge.deck_height`), grown one after another.
func _build_bridges() -> void:
	for bridge: HeapLayout.Bridge in layout.bridges:
		var node: Node3D = HeapKitProps.bridge(bridge.length())
		node.name = bridge.id
		_never_cull(node, true)
		root.add_child(node)
		var d: Vector2 = (bridge.b - bridge.a).normalized()
		node.position = Vector3(bridge.a.x, bridge.y_a, bridge.a.y)
		node.rotation.y = atan2(-d.x, -d.y)
		# Fixes Oct 26: each plank sits where it really is on the arch (its centre, index x 0.9 m from a) and tilts with the deck, so the planks make
		# one ramp that meets the ground at both banks (they were flat steps placed half a plank ahead: a 0.4 m lip at each end, and on the banks
		# the deck hung over the path the hero walked under - `height_at` now follows the deck on the whole grown strip).
		var count: int = node.get_child_count()
		var span: float = maxf(bridge.length(), 0.001)
		for index: int in range(count):
			var segment: Node3D = node.get_child(index) as Node3D
			var t: float = clampf(float(index) * 0.9 / span, 0.0, 1.0)
			segment.position.y = bridge.deck_height(t) - bridge.y_a - HeapLayout.BRIDGE_HEIGHT
			segment.rotation.x = atan(bridge.deck_slope(t))
		bridge_nodes[bridge.id] = node
		bridge_progress[bridge.id] = 0.0
		_show_growth(node, 0.0)
		# the gateway posts stand on both banks whether or not the bridge has grown (Fixes Oct 26: posts and rope only - the plank slab is gone)
		for end: int in range(2):
			var abutment: Node3D = HeapTerraces.bridge_abutment()
			abutment.name = "Abutment_%s_%d" % [bridge.id, end]
			root.add_child(abutment)
			var at: Vector2 = bridge.a if end == 0 else bridge.b
			abutment.position = Vector3(at.x, bridge.y_a if end == 0 else bridge.y_b, at.y)
			abutment.rotation.y = atan2(-d.x, -d.y) + (PI if end == 1 else 0.0)
			_never_cull(abutment, true)
			_no_shadow(abutment)


func _build_ladders() -> void:
	var mapping: Dictionary = {"ladder_a": "scrapmore", "ladder_b": "rust"}
	for growth_id: String in mapping.keys():
		var peak: HeapLayout.Peak = null
		for candidate: HeapLayout.Peak in layout.peaks:
			if candidate.id == str(mapping[growth_id]):
				peak = candidate
		var base: Vector3 = anchor("mound_a" if growth_id == "ladder_a" else "mound_b")
		var top: Vector3 = anchor(growth_id + "_top")
		var height: float = maxf(peak.height - base.y, 2.0) + 1.0
		var stalk: Node3D = P.beanstalk(height)
		stalk.name = growth_id
		root.add_child(stalk)
		stalk.position = Vector3(base.x, base.y + 0.3, base.z)
		var offset: Vector3 = Vector3(top.x - base.x, height, top.z - base.z)
		var count: int = stalk.get_child_count()
		for index: int in range(count):
			var t: float = float(index) / float(maxi(count - 1, 1))
			(stalk.get_child(index) as Node3D).position = Vector3(offset.x * t * t, offset.y * t, offset.z * t * t)
		ladder_nodes[growth_id] = stalk
		ladder_progress[growth_id] = 0.0
		_show_growth(stalk, 0.0)


## Shows the first `progress` (0..1) of a growing node's "Seg<n>" children, the last one scaling in.
func _show_growth(node: Node3D, progress: float) -> void:
	var count: int = node.get_child_count()
	var shown: float = progress * float(count)
	for index: int in range(count):
		var segment: Node3D = node.get_child(index) as Node3D
		var amount: float = clampf(shown - float(index), 0.0, 1.0)
		segment.visible = amount > 0.001
		segment.scale = Vector3.ONE * maxf(amount, 0.001)


func set_bridge_progress(growth_id: String, progress: float) -> void:
	bridge_progress[growth_id] = clampf(progress, 0.0, 1.0)
	if bridge_nodes.has(growth_id):
		_show_growth(bridge_nodes[growth_id] as Node3D, progress)


func set_ladder_progress(growth_id: String, progress: float) -> void:
	ladder_progress[growth_id] = clampf(progress, 0.0, 1.0)
	if ladder_nodes.has(growth_id):
		_show_growth(ladder_nodes[growth_id] as Node3D, progress)


func _build_chutes() -> void:
	for chute: HeapLayout.Chute in layout.chutes:
		var node: Node3D = P.chute(chute_points(chute))
		node.name = chute.id
		_never_cull(node, false)
		root.add_child(node)
		chute_nodes[chute.id] = node


# ---- Props ----------------------------------------------------------------------------------------------


## The corruption where it shows (0 healthy .. 1 at the Rotheart's roots): the layout's gradient, scaled down once the zone is freed (data `corruption.freed`).
func twist_at(x: float, z: float) -> float:
	var t: float = layout.corruption_at(x, z)
	return t * float(layout.corruption.get("freed", 0.0)) if freed else t


func _ground(x: float, z: float) -> Vector3:
	return Vector3(x, layout.ground_height(x, z), z)


func _build_props() -> void:
	# The trees and plants are the kit's painted cards in one MultiMesh field per kind (each card fades itself), chosen by the corruption gradient
	# (data/zone_styles/heap.json): vine oaks and tyre birches where it is healthy giving way to twisted trees toward the Rotheart through a soft dithered
	# band, wildflower beds to violet fungus, reeds where the ground is wet; the rocks stay Nature Kit models; everything else is a layout feature.
	var transforms: Dictionary = {}
	var cards: Dictionary = {}
	var fence: Array[Vector3] = []
	var jacarandas: Array = []
	var blooms: Array = []
	var crop_index: int = 0
	var c: Dictionary = layout.corruption
	var tree_edge: float = float(c.get("trees", 0.42))
	var tree_band: float = float(c.get("trees_band", 0.22))
	var fungus_from: float = float(c.get("fungus", 0.4))
	for prop: HeapLayout.Prop in layout.props:
		var pos: Vector3 = _ground(prop.pos.x, prop.pos.z)
		var t: float = twist_at(prop.pos.x, prop.pos.z)
		var dither: float = _noise(prop.pos.x * 0.37, prop.pos.z * 0.37)
		var area: HeapLayout.Area = layout.area_at(prop.pos.x, prop.pos.z)
		var wet: bool = area != null and area.id in ["wetlands", "stream"]
		match prop.kind:
			"tree":
				var twisted: bool = smoothstep(tree_edge - tree_band * 0.5, tree_edge + tree_band * 0.5, t) > dither
				if not twisted and prop.variant % 3 == 2 and t < 0.45:
					# every third healthy tree is a purple flowering tree (VD-12)
					jacarandas.append([pos, clampf(prop.model_scale * 0.95, 0.85, 1.25), int(prop.pos.x * 7.0 + prop.pos.z * 13.0)])
				else:
					var kind: String = "dump_twisted" if twisted else ("dump_oak" if prop.variant % 3 != 1 else "dump_birch")
					_card_at(cards, kind, pos, clampf(prop.model_scale * 0.95, 0.8, 1.25))
			"mushroom_tree":
				# Oct 19: the route's purple-mushroom trees (the same DUMP-TREE-TWISTED card the hub's boundary and the grown wall use, at the same scale)
				_card_at(cards, "dump_shroom", pos, clampf(prop.model_scale, 0.75, 1.25))
			"bush":
				if t > fungus_from and dither < smoothstep(fungus_from, fungus_from + 0.25, t):
					_card_at(cards, "dump_fungus", pos, clampf(prop.model_scale * 0.9, 0.7, 1.2))
				elif wet:
					_card_at(cards, "dump_reed", pos, clampf(prop.model_scale, 0.8, 1.3))
				else:
					_card_at(cards, "dump_wild", pos, clampf(prop.model_scale * 1.1, 0.9, 1.4))
			"flowers":
				if t > fungus_from + 0.1 and dither < 0.7:
					_card_at(cards, "dump_fungus", pos, 0.55)
				elif prop.variant % 2 == 0 or prop.pos.z > 130.0 or (prop.pos.z > 98.0 and prop.pos.z < 104.0):
					# violet and blue blossom clumps (every other clump, and all of the foreground ones)
					blooms.append([pos, clampf(prop.model_scale * 0.55, 0.45, 0.8), int(prop.pos.x * 3.0 + prop.pos.z * 5.0)])
				else:
					_card_at(cards, "dump_wild", pos, clampf(prop.model_scale * 0.7, 0.6, 0.95))
			"mushrooms":
				_card_at(cards, "dump_fungus", pos, clampf(prop.model_scale * 0.7, 0.55, 0.95))
			"wall_tires", "divider":
				fence.append(pos)
			"market_stall":
				var stall: Node3D = _dump_stall() if EnvKit.has_art(STALL_CARD) else PropKit.stall(prop.variant)
				stall.name = "MarketStall_%d" % prop.variant
				root.add_child(stall)
				stall.position = pos
				stall.rotation_degrees.y = prop.yaw
			"junk_pile":
				_kit_cards(prop, pos, ["DUMP-PROP-SCRAPPILE", "DUMP-PROP-TYRE", "DUMP-PROP-SCRAPPILE"], prop.radius)
			"tire_stack":
				_kit_cards(prop, pos, ["DUMP-PROP-TYRE"], 0.0)
			"compost_heap", "compost_bin":
				_kit_cards(prop, pos, ["DUMP-PROP-COMPOST"], 0.0)
			"rock":
				var rocks: Array[String] = ["rock_largeA", "rock_largeC", "rock_tallA", "rock_largeE"]
				_collect(transforms, rocks[prop.variant % rocks.size()], prop, pos, 1.6)
			_:
				var made: Node3D = _place_feature(prop, pos)
				if prop.kind == "crop_plot" and made != null:
					crop_index += 1
					crop_nodes[crop_index] = made
	for model: String in transforms.keys():
		_add_multimesh(model, transforms[model] as Array)
	if not fence.is_empty():
		root.add_child(HeapKitProps.scrap_fence(fence, func(x: float, z: float) -> float: return layout.ground_height(x, z)))
	root.add_child(HeapKitProps.walks(_walk_lines(), 2.6, func(x: float, z: float) -> float: return layout.ground_height(x, z)))
	if not jacarandas.is_empty():
		var purple: Node3D = HeapTerraces.jacaranda_field(jacarandas)
		root.add_child(purple)
		_never_cull(purple, true)
		_no_shadow(purple)
	if not blooms.is_empty():
		var beds: Node3D = HeapTerraces.bloom_clumps(blooms)
		root.add_child(beds)
		# small and low: never fades, but the range cull may drop it at a distance (the far beds are a few pixels)
		for piece: Node in beds.find_children("*", "MeshInstance3D", true, false):
			piece.set_meta(&"no_occlusion_fade", true)
			piece.remove_meta(&"no_range_cull")
		_no_shadow(beds)
	for kind: String in cards.keys():
		var entries: Array[Dictionary] = []
		entries.assign(cards[kind] as Array)
		var field: MultiMeshInstance3D = KitFoliage.tree_field(root, kind, entries, not bool((TreeCards.KINDS[kind] as Dictionary).get("plant", false)))
		if field != null:
			field.set_meta(&"no_range_cull", true)


## The Dump's own patchwork-awning market stall (art import Oct 22; was the shared kit's `PropKit.stall`): the painted cut-out, 2.8 m to the awning's top
## (about 4.5 m across, a little wider than its 1.6 m blocking circle: the crates and planters at its feet), still (it does not sway) and fading itself
## when it stands between the camera and the hero. The layout keeps the circle, the barrel and the crate beside it.
const STALL_CARD: String = "DUMP-PROP-STALL"


func _dump_stall() -> Node3D:
	var stall: Node3D = Node3D.new()
	var card: MeshInstance3D = KitFoliage.card(STALL_CARD, Vector2(2.8 * EnvKit.aspect(STALL_CARD), 2.8), true, true)
	card.name = "StallCard"
	stall.add_child(card)
	return stall


## Painted kit props standing in for an old procedural piece (the junk piles, tyre stacks and compost): one card per id, spread over the piece's blocking
## circle (`spread`) so the picture fills the ground the layout keeps solid.
func _kit_cards(prop: HeapLayout.Prop, pos: Vector3, ids: Array, spread: float) -> void:
	for index: int in range(ids.size()):
		var id: String = str(ids[index])
		if not EnvKit.has(id):
			continue
		var height: float = float(EnvKit.entry(id).get("height", 1.5)) * clampf(prop.model_scale, 0.8, 1.3) * (1.25 if spread > 0.0 else 1.0)
		var card: MeshInstance3D = KitFoliage.card(id, Vector2(height * EnvKit.aspect(id), height), true)
		card.name = "Kit_%s_%d" % [prop.kind, index]
		root.add_child(card)
		var a: float = deg_to_rad(prop.yaw) + TAU * float(index) / float(maxi(ids.size(), 1))
		var offset: Vector3 = Vector3(cos(a), 0.0, sin(a)) * spread * 0.45 if ids.size() > 1 else Vector3.ZERO
		card.position = _ground(pos.x + offset.x, pos.z + offset.z)


## The stretches of the main routes laid with planks (DUMP-PATH-PLANK): the way in from the bridge to the plaza, the road north to the stream, the
## wetlands road to the root gate and the throne avenue's last stretch (the plaza and the crossings stay ground).
func _walk_lines() -> Array:
	var lines: Array = []
	var centre: Array[Vector2] = HeapLayout.ravine_bridge_ends(46.0)
	lines.append(PackedVector2Array([Vector2(50.0, HeapLayout.ENTRANCE_Z0 + 0.5), Vector2(50.0, HeapLayout.PLAZA_CENTER.y + HeapLayout.PLAZA_RADIUS + 0.2)]))
	lines.append(PackedVector2Array([Vector2(50.0, HeapLayout.PLAZA_CENTER.y - HeapLayout.PLAZA_RADIUS - 0.2), Vector2(46.0, 104.0), centre[0] + Vector2(0.0, 0.6)]))
	lines.append(PackedVector2Array([Vector2(50.0, 55.0), Vector2(48.0, 48.5)]))
	lines.append(PackedVector2Array([Vector2(48.0, 31.0), Vector2(50.0, 12.2)]))
	lines.append(PackedVector2Array([Vector2(38.0, 16.0), Vector2(32.0, 12.5)]))
	return lines


func _card_at(cards: Dictionary, kind: String, pos: Vector3, scale: float) -> void:
	var list: Array = cards.get(kind, []) as Array
	list.append({"pos": pos, "scale": scale})
	cards[kind] = list


func _collect(transforms: Dictionary, model: String, prop: HeapLayout.Prop, pos: Vector3, base_scale: float) -> void:
	var list: Array = transforms.get(model, []) as Array
	var basis: Basis = Basis(Vector3.UP, deg_to_rad(prop.yaw)).scaled(Vector3.ONE * prop.model_scale * base_scale)
	list.append(Transform3D(basis, pos))
	transforms[model] = list


func _add_multimesh(model: String, transforms: Array) -> void:
	if transforms.is_empty():
		return
	var source: Node3D = HeapModels.nature(model)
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
		if material is StandardMaterial3D and (model.begins_with("tree") or model.begins_with("plant")):
			# The Nature Kit's greens are teal; warm them towards the Dump's earthy green.
			var warmed: StandardMaterial3D = (material as StandardMaterial3D).duplicate() as StandardMaterial3D
			warmed.albedo_color = warmed.albedo_color * Color(1.18, 1.0, 0.5)
			material = warmed
		if material != null:
			holder.material_override = material
		root.add_child(holder)
	source.queue_free()


func _place_feature(prop: HeapLayout.Prop, pos: Vector3) -> Node3D:
	var node: Node3D = null
	match prop.kind:
		"barn":
			node = HeapKitProps.shack(Vector3(7.0, 4.8, 4.6), 0 if prop.pos.z > 40.0 else 1, "ICON-ENERGY-R")
			node.name = "Shack_%d_%d" % [int(prop.pos.x), int(prop.pos.z)]
		"windmill":
			node = P.windmill()
			if node.has_meta("spinner"):
				_spinners.append(node.get_meta("spinner") as Node3D)
		"harvest_table":
			node = P.harvest_table()
		"swap_shed":
			node = HeapKitProps.stall()
		"compost_bin":
			node = P.compost_bin()
		"shrine":
			node = P.shrine(story)
		"trough":
			node = P.trough()
		"stable":
			node = P.stable("boar" if prop.pos.z > 50.0 else "goat")
			stable_nodes[1 if prop.pos.z > 50.0 else 2] = node
		"arch":
			node = P.exit_arch(story)
		"crop_plot":
			node = P.crop_plot(story)
		"appliance_ring":
			node = HeapKitProps.appliance_grove()
		"compost_heap":
			node = P.compost_heap()
		"scarecrow":
			node = P.scarecrow()
		"fair_stage":
			node = P.fair_stage(story)
		"fridge":
			node = HeapKitProps.fridge()
		"haybale":
			node = P.haybale(prop.variant)
		"beanstalk_mound":
			node = P.beanstalk_mound(prop.variant)
		"junk_dam":
			node = P.junk_dam()
			barricade_nodes["dam"] = node
		"hollow_log":
			node = P.hollow_log()
		"car_husk":
			node = P.car_husk(prop.variant)
		"junk_pile":
			node = P.junk_pile(prop.variant)
		"landfill_gate":
			node = P.landfill_gate(story)
		"composting_door":
			node = P.composting_door(story)
		"tire_stack":
			node = P.tire_stack(2 + prop.variant % 3)
		"wall_tires":
			node = P.wall_tires(prop.variant)
		"divider":
			node = P.divider_post(prop.variant)
		"appliance_pile":
			node = P.appliance_pile()
		"planter":
			node = PropKit.planter(1.6, prop.variant)
		"barrel":
			node = PropKit.barrel(prop.variant)
		"crate":
			node = PropKit.crate(0.9, prop.variant)
		"lantern":
			node = PropKit.lantern_post(false)
		_:
			return null
	root.add_child(node)
	node.position = pos
	node.rotation_degrees.y = prop.yaw
	if prop.model_scale != 1.0 and prop.kind in ["junk_pile", "windmill", "barn"]:
		node.scale = Vector3.ONE * prop.model_scale
	return node


func _build_barricades() -> void:
	for barricade: HeapGrowth.Barricade in HeapGrowth.barricades():
		if barricade.id != "gate":
			continue
		var pos: Vector3 = layout.barricade_positions[barricade.id] as Vector3
		var node: Node3D = P.barricade(story)
		node.name = "Barricade_" + barricade.id
		root.add_child(node)
		node.position = _ground(pos.x, pos.z)
		barricade_nodes[barricade.id] = node


# ---- Signs and chests -----------------------------------------------------------------------------------


func _build_signs() -> void:
	# Fixes Oct 27, Part 3: no sign stands on a path - one that did steps off it to the verge (its "Read the sign" spot follows the layout's sign)
	var bands: Array = SignPlacement.segments(layout)
	for sign: HeapLayout.Sign in layout.signs:
		sign.pos = SignPlacement.off_paths(sign.pos, bands, func(at: Vector3) -> bool: return is_walkable(at))
		# G-03: no readable text in the world. A board carries one pictogram; the words are read by using the sign (ZoneScene adds a "sign" spot).
		var size: Vector2 = IconSign.board_size(sign.style, sign.size)
		var node: Node3D = HeapKitProps.board(size.x, size.y) if sign.style == "sign" else P.sign_post(size.x, size.y, sign.style)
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


## The icon id a sign shows (the keys are the `sign.*` story keys in the Verdant Dump's story file).
const SIGN_ICONS: Dictionary = {
	"sign.hub_main": "ICON-ENERGY-R", "sign.hub_motto": "ICON-ESSENCE-R", "sign.exit": "ICON-MAP-EXIT", "sign.heal_table": "ICON-MAP-HEAL",
	"sign.swap_shed": "ICON-MAP-VENDOR", "sign.compost_bin": "ICON-MECH-EATGARBAGE", "sign.shrine": "ICON-NODE-HEAL", "sign.trough": "ICON-RES-GARBAGE",
	"sign.stable_1": "ICON-MAP-QUEST", "sign.oath": "ICON-NODE-BOSS", "sign.fields": "ICON-MAP-TRAVEL", "sign.crops": "ICON-RES-INGREDIENT",
	"sign.grove": "ICON-MAP-TRAVEL", "sign.fair": "ICON-MAP-MINIGAME", "sign.fair_stage": "ICON-MAP-QUIZ", "sign.scrapmore": "ICON-MAP-PUZZLE",
	"sign.beanstalk_rule": "ICON-MAP-TRAVEL", "sign.stream": "ICON-MAP-TRAVEL", "sign.stream_warning": "ICON-NODE-ELITE", "sign.bridge_west": "ICON-MAP-TRAVEL",
	"sign.bridge_center": "ICON-MAP-TRAVEL", "sign.bridge_east": "ICON-MAP-TRAVEL", "sign.bank": "ICON-MAP-TRAVEL", "sign.dam": "ICON-MAP-PUZZLE",
	"sign.stable_2": "ICON-MAP-QUEST", "sign.barricade": "ICON-NODE-LOCKED", "sign.rust": "ICON-RES-IRON", "sign.landfill": "ICON-MAP-SIDEDUNGEON",
	"sign.main_dungeon": "ICON-MAP-DUNGEON", "sign.inspector_note": "ICON-NODE-ELITE", "sign.seed_shrine": "ICON-NODE-TREASURE", "sign.scree": "ICON-MAP-TRAVEL",
	"sign.scree_rule": "ICON-NODE-ELITE", "sign.junk_menu": "ICON-RES-GARBAGE", "sign.log_note": "ICON-NODE-TREASURE",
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
		if HeapLayout.TREASURE_CHESTS.has(id):
			_dress_treasure_chest(chest, pos)


## Fable Nov 14 (Part 3.4): a treasure chest stands out from a hidden one: half as big again, raised on a mossy stone plinth, turned to face
## the camera, with a warm lantern glow over it (no shadow; the ground decal keeps the pool on Low).
const TREASURE_SCALE: float = 1.5
const TREASURE_PLINTH: float = 0.22


func _dress_treasure_chest(chest: Node3D, pos: Vector3) -> void:
	chest.scale = Vector3.ONE * ChestKit.SCALE * TREASURE_SCALE
	chest.rotation_degrees.y = 0.0
	chest.position = pos + Vector3(0.0, TREASURE_PLINTH, 0.0)
	chest.set_meta(&"treasure", true)
	var plinth: Node3D = Node3D.new()
	plinth.name = "TreasurePlinth"
	plinth.position = pos
	root.add_child(plinth)
	B.box(plinth, Vector3(1.3, TREASURE_PLINTH, 1.0), H.flat(H.STONE), Vector3(0, TREASURE_PLINTH * 0.5, 0))
	B.box(plinth, Vector3(1.5, 0.08, 1.2), H.flat(H.STONE.darkened(0.25)), Vector3(0, 0.04, 0))
	B.box(plinth, Vector3(0.5, 0.03, 0.4), H.flat(H.MOSS), Vector3(-0.35, TREASURE_PLINTH + 0.01, 0.28))
	B.box(plinth, Vector3(0.36, 0.03, 0.3), H.flat(H.MOSS), Vector3(0.42, TREASURE_PLINTH + 0.01, -0.3))
	var glow: OmniLight3D = OmniLight3D.new()
	glow.name = "TreasureGlow"
	glow.light_color = Color("ffb45a")
	glow.light_energy = 0.9
	glow.omni_range = 3.2
	glow.shadow_enabled = false
	glow.position = Vector3(0.0, 1.3, 0.3)
	plinth.add_child(glow)


# ---- Animation --------------------------------------------------------------------------------------------


func animate(delta: float) -> void:
	time += delta
	for hub: Node3D in _spinners:
		hub.rotation.z += 0.35 * delta
	_pulse_heart()
	for node: Node3D in _bobbers:
		var phase: float = float(node.get_meta("phase", 0.0))
		node.position.y = float(node.get_meta("level", HeapLayout.WATER_LEVEL)) + 0.08 + sin(time * 1.6 + phase) * 0.04
	H.water().emission_energy_multiplier = 0.1 + 0.05 * sin(time * 1.3)


## The Rotheart's slow heartbeat (and its root gate's, in step): the glows and the light swell and ease about once every five seconds (a double beat, gentle).
func _pulse_heart() -> void:
	var beat: float = 0.5 + 0.5 * sin(time * 1.25)
	beat = beat * beat * (0.8 + 0.2 * sin(time * 2.5 + 0.6))
	for node: Node3D in [rotheart, landmarks.get("HEAP-ROOT-GATE") as Node3D]:
		var material: StandardMaterial3D = node.get_meta("heart", null) as StandardMaterial3D if node != null else null
		if material != null:
			material.albedo_color = (material.get_meta("base_color", Color.WHITE) as Color) * (0.72 + 0.42 * beat)
	if heart_light != null:
		heart_light.light_energy = float(heart_light.get_meta("base_energy", 2.2)) * (0.65 + 0.55 * beat)


# ---- The back of the valley: floating rock pillars and giant trees (docs/art/verdant_dump_v2.md, Part E) ---------------------


## Views beyond the north rim, never culled or faded: three rock pillars hanging in the violet haze (the stand-in kit's island with a tree on top) and three
## giant tree cards on the wooded rim, so the plateau's horizon is the reference's ancient trees and floating rocks, not open sky.
func _build_pillars() -> void:
	var pillars: Array = [[Vector3(12.0, 20.0, -16.0), 9.0, 0.0], [Vector3(90.0, 24.0, -26.0), 11.0, 40.0], [Vector3(26.0, 28.0, -46.0), 8.0, 200.0]]
	for index: int in range(pillars.size()):
		var p: Array = pillars[index] as Array
		var at: Vector3 = p[0] as Vector3
		var width: float = float(p[1])
		var pillar: Node3D = LandmarkKit.build({"id": "HEAP-PILLAR-%d" % index, "kind": "island", "size": [width, width * 0.7, width]})
		if pillar == null:
			continue
		pillar.name = "Pillar%d" % index
		root.add_child(pillar)
		pillar.position = Vector3(at.x, at.y - width * 0.7, at.z)
		pillar.rotation_degrees.y = float(p[2])
		var crown: MeshInstance3D = KitFoliage.card("DUMP-TREE-OAK", Vector2(4.48, 6.2) * 1.4, false)
		crown.name = "PillarTree%d" % index
		root.add_child(crown)
		crown.position = Vector3(at.x, at.y - 0.3, at.z)
		_never_cull(pillar, true)
		crown.set_meta(&"no_range_cull", true)
		crown.set_meta(&"no_occlusion_fade", true)
	var giants: Array = [Vector2(-4.0, -8.0), Vector2(104.0, -14.0), Vector2(64.0, -60.0), Vector2(-10.0, 40.0), Vector2(100.0, 60.0)]
	for index: int in range(giants.size()):
		var g: Vector2 = giants[index]
		var card: MeshInstance3D = KitFoliage.card("DUMP-TREE-OAK" if index % 2 == 0 else "DUMP-TREE-BIRCH", Vector2(4.48, 6.2) * 3.4, false)
		card.name = "GiantTree%d" % index
		root.add_child(card)
		card.position = Vector3(g.x, layout.ground_height(g.x, g.y) - 0.5, g.y)
		card.set_meta(&"no_range_cull", true)
		card.set_meta(&"no_occlusion_fade", true)
