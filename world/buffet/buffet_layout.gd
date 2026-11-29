class_name BuffetLayout
extends RefCounted
## The Endless Buffet's map as plain data (no scene nodes), so it can be unit-tested headless: the
## rounded-rectangle table the whole zone sits on, the Gravy River with its crossings (crouton rafts and a
## rotating lazy susan), the pancake / cheese / butter mesas that only the jelly bounce pads reach, the picket
## fence of giant forks with its three golem gates, anchors, hidden chests, enemy homes, props and signs.
## `BuffetBuilder` turns it into meshes; `BuffetScene` makes it playable.
##
## Coordinates: metres, x east, z south, y up. The hub (The Grand Pantry, the Grand Dining Hall of the paint-overs) is in the south, reached over the biscuit
## bridge from town; the river cuts the table in two; the three northern districts (Cheddar Cliffs, Layer-Cake Town, Pancake Plateau) lie beyond the river
## AND behind a golem gate each. Laid out by the declutter rules of docs/art/zone_rollout_playbook.md section 5 (docs/art/buffet_slice.md, Part B).

const MIN_CORNER: Vector2 = Vector2(4.0, 4.0)
const MAX_CORNER: Vector2 = Vector2(96.0, 76.0)
const CORNER_RADIUS: float = 12.0
## Terrain mesh resolution (metres per cell).
const TERRAIN_STEP: float = 1.25
const CLIFF_WIDTH: float = 1.6
## The river: centre line z(x), half width, and the soup surface height.
const RIVER_BASE_Z: float = 44.0
const RIVER_HALF_WIDTH: float = 3.4
const SOUP_LEVEL: float = -0.35
## Fable Nov 20: the beach at the table's edge - its height over the gravy at the edge, the level it reaches SHORE_BEACH metres in, and
## how far in the "never under the gravy" floor holds (fully to SHORE_HOLD, fading out by SHORE_FADE).
const SHORE_RISE: float = 0.12
const SHORE_DIP: float = 0.08
const SHORE_LEVEL: float = -0.05
const SHORE_BEACH: float = 2.6
const SHORE_HOLD: float = 5.0
const SHORE_FADE: float = 13.0
const RIVER_BED: float = -1.3
## Rafts and the lazy susan.
const RAFT_RADIUS: float = 1.7
const RAFT_MOVE: float = 5.0
const RAFT_PAUSE: float = 3.0
const SUSAN_RADIUS: float = 4.3
const SUSAN_PILLAR: float = 1.2
const SUSAN_OMEGA: float = 0.42
## The picket fence line (z) with the three gates, and the half width of every gap.
const FENCE_Z: float = 30.0
const GATE_HALF_WIDTH: float = 2.5
const GATE_BLOCKER_RADIUS: float = 2.2
const GATE_XS: Array[float] = [22.0, 50.0, 78.0]
## The declutter rules (docs/art/zone_rollout_playbook.md section 5): main roads four hero-widths, spurs a little less, nothing solid near a route edge, open
## ground round every anchor, an empty plaza round the hub with the hub's things on its rim.
const MAIN_PATH_WIDTH: float = 4.2
const SIDE_PATH_WIDTH: float = 3.6
const PATH_CLEARANCE: float = 2.4
const ANCHOR_CLEARANCE: float = 5.5
const PLAZA_RADIUS: float = 8.5
## The way in from town (Part B): a biscuit bridge over the gravy moat from the table's south edge to its far landing. The hero arrives on it and walks north
## into the Grand Dining Hall; walking off the far end leaves for town. Deck BRIDGE_HALF_WIDTH either side of x = BRIDGE_X, z from BRIDGE_Z0 (on the rim) to
## BRIDGE_Z1; the kerbs BRIDGE_RAIL wide hold the hero on the deck.
const BRIDGE_X: float = 50.0
const BRIDGE_HALF_WIDTH: float = 2.3
const BRIDGE_Z0: float = 74.0
const BRIDGE_Z1: float = 92.0
const BRIDGE_RAIL: float = 0.3
## The hero landmarks (docs/art/buffet_slice.md, Part A): where each concept model stands and its size (w, h, d). The Test Kitchen towers beyond the north rim
## behind the main_dungeon spot (its threshold slab reaches the FORECOURT, flat table ground); Potato Peak is a view beyond the north-west corner (the
## hills and forest cameras look north and see it on the left, as the paint-overs do, BF-18); the Cake Cathedral stands in the bakery square, the Broccoli Giant at the forest's west edge, the Omakase Pavilion over the Walk-In Freezer door.
const TEST_KITCHEN: Vector2 = Vector2(57.0, -14.5)
const TEST_KITCHEN_SIZE: Vector3 = Vector3(60.0, 30.0, 34.0)
const FORECOURT: Rect2 = Rect2(49.0, 4.0, 16.0, 10.0)
const POTATO_PEAK: Vector2 = Vector2(-9.0, -3.0)
const POTATO_PEAK_SIZE: Vector3 = Vector3(36.0, 22.0, 36.0)
const CAKE_CATHEDRAL: Vector2 = Vector2(36.0, 22.0)
const CAKE_CATHEDRAL_SIZE: Vector3 = Vector3(10.0, 20.0, 10.0)
const BROCCOLI_GIANT: Vector2 = Vector2(6.8, 64.0)
const BROCCOLI_GIANT_SIZE: Vector3 = Vector3(16.0, 18.0, 16.0)
## Fable Nov 21 (Part 7.1): the sushi spot ("The Raw Deal") moved from beside the Test Kitchen to the east district, which is sealed by
## the dividers and entered only through Colonel Casserole's gate (x 78): he must be beaten to reach it.
const OMAKASE_PAVILION: Vector2 = Vector2(72.0, 6.0)
const OMAKASE_PAVILION_SIZE: Vector3 = Vector3(8.0, 7.0, 5.0)
## Batch 18 (Nov 20): the painted front BUFF-HERO-RAWDEAL-FRONT stands on the pavilion's front edge. RAWDEAL_FRONT_WIDTH metres wide (its
## white stone base is the pavilion's 8 m); its steel freezer door is RAWDEAL_DOOR_AT of the way across, which is where the way in stands.
const RAWDEAL_FRONT_WIDTH: float = 9.4
const RAWDEAL_DOOR_AT: float = 0.28
const RAWDEAL_DOOR: Vector2 = Vector2(OMAKASE_PAVILION.x + (RAWDEAL_DOOR_AT - 0.5) * RAWDEAL_FRONT_WIDTH, OMAKASE_PAVILION.y + OMAKASE_PAVILION_SIZE.z * 0.5 + 1.1)
## Where each region paint-over was painted from (the camera looks north): `bash tools/shot.sh res://scenes/buffet_zone.tscn <name> --at=po_<region>`.
## Not anchors: they are neither destinations of the walkability probe nor kept-clear ground.
const PO_CAMERAS: Dictionary = {"po_hub": Vector2(50.0, 70.5), "po_hills": Vector2(34.0, 52.0), "po_forest": Vector2(19.0, 73.0), "po_bakery": Vector2(44.5, 33.0), "po_omakase": Vector2(46.0, 14.5)}
## Flat, kept-clear ground under the region landmarks: (x, z, radius).
const LANDMARK_SPOTS: Array[Vector3] = [Vector3(36.0, 22.0, 7.0), Vector3(72.0, 6.0, 4.6), Vector3(6.8, 64.0, 3.0)]
## What the region landmarks block, as layout data (x, z, radius), so a layout-only reader (the walkability probe, the chest scan) sees them too: the Cathedral's
## plinth, the Pavilion's stone base in three circles, the Giant's trunk. The builder adds the models' own circles on top.
const LANDMARK_BLOCKERS: Array[Vector3] = [Vector3(36.0, 22.0, 6.6), Vector3(70.0, 6.0, 2.15), Vector3(72.0, 6.0, 2.25), Vector3(74.0, 6.0, 2.15), Vector3(6.8, 64.0, 2.9)]

enum Surface { VOID, GROUND, MESA, CLIFF, SOUP, BRIDGE }


class Mesa:
	extends RefCounted
	var id: String = ""
	var title: String = ""
	var center: Vector2 = Vector2.ZERO
	var radius: float = 5.0
	var height: float = 5.0
	## "pancake", "cheese" or "butter" - decides the cliff's look.
	var style: String = "pancake"


class Pad:
	extends RefCounted
	var id: String = ""
	var pos: Vector2 = Vector2.ZERO
	var radius: float = 1.25
	## Layout anchor the pad launches you to.
	var dest_anchor: String = ""
	var color: Color = Color(1.0, 0.4, 0.75)
	var title: String = ""


class Raft:
	extends RefCounted
	var id: String = ""
	## Ferry end points (centre of the raft at each stop): a = south bank end, b = north bank end.
	var a: Vector2 = Vector2.ZERO
	var b: Vector2 = Vector2.ZERO
	## Seconds into the cycle where this raft starts (so the two ferries are not in sync).
	var offset: float = 0.0
	var title: String = ""


class Susan:
	extends RefCounted
	var id: String = ""
	var center: Vector2 = Vector2.ZERO
	var radius: float = SUSAN_RADIUS
	var omega: float = SUSAN_OMEGA
	var title: String = ""


class Prop:
	extends RefCounted
	## Food Kit based: "broccoli", "cauliflower", "fork", "knife", "spoon", "cake", "donut", "pie", "pancakes",
	## "cheese", "loaf", "plate", "pot", "mug", "shaker", "lollipop", "jar", "cupcake", "layer_cake", "icecream",
	## "pudding"; procedural: "stall", "oven", "fountain", "table", "gazebo", "stage", "freezer", "kitchen_door",
	## "arch", "wheel", "salt_flat", "candy_jar", "bread_hollow", "counter", "cabinet", "signal"
	var kind: String = ""
	var pos: Vector3 = Vector3.ZERO
	var yaw: float = 0.0
	var model_scale: float = 1.0
	## Blocks movement within this radius (0 = decoration only).
	var radius: float = 0.0
	var variant: int = 0


class Sign:
	extends RefCounted
	var key: String = ""
	var pos: Vector3 = Vector3.ZERO
	## 180 = the front faces the camera (south).
	var yaw: float = 180.0
	var size: float = 1.0
	## "sign" (post sign), "poster" (framed), "memo" (small note), "menu" (chalkboard).
	var style: String = "sign"


class Area:
	extends RefCounted
	var id: String = ""
	var title: String = ""
	var center: Vector2 = Vector2.ZERO
	var radius: float = 10.0


var mesas: Array[Mesa] = []
var pads: Array[Pad] = []
var rafts: Array[Raft] = []
var susans: Array[Susan] = []
var props: Array[Prop] = []
var signs: Array[Sign] = []
var areas: Array[Area] = []
## Soup ponds: [Vector3(x, z, radius)].
var ponds: Array[Vector3] = []
## Named world positions (xz meaningful; y is 0 here, the builder adds the ground height).
var anchors: Dictionary = {}
## [{type, home, patrol}] for the roaming enemies.
var enemy_spawns: Array[Dictionary] = []
## Hidden chest positions by id (never on the map).
var chests: Dictionary = {}
## Walking paths: [{line, width}].
var paths: Array[Dictionary] = []
## Places where the terrain is levelled flat at height 0: [Vector3(x, z, radius)].
var flat_spots: Array[Vector3] = []
## Static obstacles (x, z, radius) from props, the fence, the dividers and the susan pillar.
var obstacles: Array[Vector3] = []
## Where each golem gate's guardian stands: gate id -> Vector3(x, 0, z).
var gate_positions: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func build() -> void:
	_rng.seed = 4242
	_mesas()
	_pads()
	_ponds()
	_platforms()
	_anchors()
	_chests()
	_enemies()
	_areas()
	_paths()
	_flat_spots()
	_features()
	_fence()
	_signs()
	_scatter()
	_index_obstacles()


# ---- Ground ----------------------------------------------------------------------------------


## Metres from the nearest route EDGE (negative on the route itself, positive out on the mash): nothing solid stands inside PATH_CLEARANCE.
func path_edge_distance(x: float, z: float) -> float:
	var best: float = 1e9
	for path: Dictionary in paths:
		var line: PackedVector2Array = path["line"] as PackedVector2Array
		var half: float = float(path["width"]) * 0.5
		for i: int in range(line.size() - 1):
			var closest: Vector2 = Geometry2D.get_closest_point_to_segment(Vector2(x, z), line[i], line[i + 1])
			best = minf(best, closest.distance_to(Vector2(x, z)) - half)
	return best


## Metres from the table's edge (positive inside the rounded rectangle).
static func edge_distance(x: float, z: float) -> float:
	var center: Vector2 = (MIN_CORNER + MAX_CORNER) * 0.5
	var half: Vector2 = (MAX_CORNER - MIN_CORNER) * 0.5
	var q: Vector2 = Vector2(absf(x - center.x), absf(z - center.y)) - (half - Vector2(CORNER_RADIUS, CORNER_RADIUS))
	var outside: float = Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length()
	var inside: float = minf(maxf(q.x, q.y), 0.0)
	return -(outside + inside - CORNER_RADIUS)


## The river's centre line z at x.
static func river_z(x: float) -> float:
	return RIVER_BASE_Z + 2.2 * sin(0.065 * x + 0.4)


## How deep into the river (x, z) is: positive in the soup, negative on land.
func soup_depth(x: float, z: float) -> float:
	var best: float = RIVER_HALF_WIDTH - absf(z - river_z(x))
	for pond: Vector3 in ponds:
		best = maxf(best, pond.z - Vector2(x - pond.x, z - pond.y).length())
	return best


func mesa_at(x: float, z: float) -> Mesa:
	for mesa: Mesa in mesas:
		if Vector2(x - mesa.center.x, z - mesa.center.y).length() <= mesa.radius:
			return mesa
	return null


## True on the bridge deck (kerbs included); the deck overlaps the rim so the walk from mash to biscuit is seamless.
static func on_bridge(x: float, z: float) -> bool:
	return absf(x - BRIDGE_X) <= BRIDGE_HALF_WIDTH and z >= BRIDGE_Z0 and z <= BRIDGE_Z1


func surface_at(x: float, z: float) -> Surface:
	if on_bridge(x, z):
		return Surface.BRIDGE
	if edge_distance(x, z) < 0.0:
		return Surface.VOID
	for mesa: Mesa in mesas:
		var distance: float = Vector2(x - mesa.center.x, z - mesa.center.y).length()
		if distance <= mesa.radius:
			return Surface.MESA
		if distance <= mesa.radius + CLIFF_WIDTH:
			return Surface.CLIFF
	if soup_depth(x, z) > 0.0:
		return Surface.SOUP
	return Surface.GROUND


func _hills(x: float, z: float) -> float:
	return 0.85 * sin(x * 0.085 + 0.7) * cos(z * 0.10 + 0.3) + 0.35 * sin(x * 0.17 + z * 0.06 + 1.0) + 0.3 * cos(z * 0.15 - x * 0.05)


## Rolling mashed-potato hills, flat around buildings and the hub, carved down in the river, a steep wall
## around each mesa, a rolled-down rim at the table's edge.
func ground_height(x: float, z: float) -> float:
	if on_bridge(x, z):
		return 0.0
	var edge: float = edge_distance(x, z)
	if edge < 0.0:
		return -5.0 + edge * 0.6
	if FORECOURT.has_point(Vector2(x, z)):
		# the Test Kitchen's forecourt: level with its threshold slab (the rim's roll-off would dip under it)
		return maxf(_base_height(x, z), 0.0)
	for mesa: Mesa in mesas:
		var distance: float = Vector2(x - mesa.center.x, z - mesa.center.y).length()
		if distance <= mesa.radius:
			return mesa.height
		if distance < mesa.radius + CLIFF_WIDTH:
			var t: float = smoothstep(0.0, 1.0, (distance - mesa.radius) / CLIFF_WIDTH)
			return lerpf(mesa.height, _base_height(x, z), t)
	return _base_height(x, z)


func _base_height(x: float, z: float) -> float:
	var flat: float = 1.0
	for spot: Vector3 in flat_spots:
		var distance: float = Vector2(x - spot.x, z - spot.y).length()
		flat = minf(flat, smoothstep(spot.z * 0.7, spot.z * 1.3, distance))
	var hills: float = _hills(x, z) * flat * smoothstep(1.0, 5.0, -soup_depth(x, z))
	var edge: float = clampf(edge_distance(x, z) / 4.0, 0.0, 1.0)
	var land: float = hills - (1.0 - edge) * 0.9
	# Fable Nov 20 (Part 5.3): near the table's edge the ground never lies under the gravy round it. Where the hills dip (the west side,
	# worst at the north end past the river) the land ran a metre and more under the gravy's level and the gravy stood over it like a
	# slab. Now the last metres rise to a low beach a hand's breadth over the gravy at the very edge (the shore mesh carries it on
	# under the water line), level with the rest of the zone a few steps in; further in the hills are as they were.
	var from_edge: float = maxf(edge_distance(x, z), 0.0)
	# the water line wanders: at the very edge the beach lies a hand over the gravy in one place and a finger under it in the next
	# (little bays, never more than a step deep; the gravy's sheet starts 0.9 m inside the edge and is covered from there on)
	var wander: float = 0.5 + 0.3 * sin(x * 0.83 + z * 1.27) + 0.2 * sin(x * 2.1 - z * 1.7 + 1.3)
	var beach: float = lerpf(SOUP_LEVEL - 0.03 + lerpf(-SHORE_DIP, SHORE_RISE, wander), SHORE_LEVEL, smoothstep(0.0, SHORE_BEACH, from_edge))
	var hold: float = 1.0 - smoothstep(SHORE_HOLD, SHORE_FADE, from_edge)
	land = lerpf(land, maxf(land, beach), hold)
	var depth: float = soup_depth(x, z)
	if depth > -1.8:
		# Banks slope into the soup; the bed is below the soup surface.
		var bank: float = smoothstep(-1.8, 0.4, depth)
		return lerpf(land, RIVER_BED + 0.3 * clampf(depth, 0.0, 2.0), bank)
	return land


## Height of the surface a character stands on: ground, a mesa top, or the soup's raft/susan level (0).
func standing_height(x: float, z: float) -> float:
	return ground_height(x, z)


func area_at(x: float, z: float) -> Area:
	var best: Area = null
	for area: Area in areas:
		if Vector2(x - area.center.x, z - area.center.y).length() <= area.radius:
			if best == null or area.radius < best.radius:
				best = area
	return best


func path_weight(x: float, z: float) -> float:
	var best: float = 0.0
	for path: Dictionary in paths:
		var line: PackedVector2Array = path["line"] as PackedVector2Array
		var half: float = float(path["width"]) * 0.5
		for i: int in range(line.size() - 1):
			var closest: Vector2 = Geometry2D.get_closest_point_to_segment(Vector2(x, z), line[i], line[i + 1])
			var distance: float = closest.distance_to(Vector2(x, z))
			best = maxf(best, 1.0 - smoothstep(half * 0.7, half * 1.2, distance))
	return best


# ---- Dynamic platforms ------------------------------------------------------------------------


## Where a raft's centre is `time` seconds into the game: waits at each bank, then glides across.
func raft_position(raft: Raft, time: float) -> Vector2:
	var cycle: float = 2.0 * (RAFT_MOVE + RAFT_PAUSE)
	var phase: float = fposmod(time + raft.offset, cycle)
	var u: float = 0.0
	if phase < RAFT_PAUSE:
		u = 0.0
	elif phase < RAFT_PAUSE + RAFT_MOVE:
		u = smoothstep(0.0, 1.0, (phase - RAFT_PAUSE) / RAFT_MOVE)
	elif phase < 2.0 * RAFT_PAUSE + RAFT_MOVE:
		u = 1.0
	else:
		u = 1.0 - smoothstep(0.0, 1.0, (phase - 2.0 * RAFT_PAUSE - RAFT_MOVE) / RAFT_MOVE)
	return raft.a.lerp(raft.b, u)


## Fable pass Nov 10 (Part 1.6): true on a ferry's line - a raft's track between its two banks or the lazy susan's disc - the river's
## crossings, for the goal arrows' route (a crossing in its own time, not a place to stand).
func on_ferry_line(x: float, z: float) -> bool:
	var p: Vector2 = Vector2(x, z)
	for raft: Raft in rafts:
		if Geometry2D.get_closest_point_to_segment(p, raft.a, raft.b).distance_to(p) <= RAFT_RADIUS * 0.8:
			return true
	for susan: Susan in susans:
		if p.distance_to(susan.center) <= susan.radius * 0.9:
			return true
	return false


## The raft carrying (x, z) at `time`, or null.
func raft_under(x: float, z: float, time: float, margin: float = 0.0) -> Raft:
	for raft: Raft in rafts:
		if raft_position(raft, time).distance_to(Vector2(x, z)) <= RAFT_RADIUS + margin:
			return raft
	return null


func susan_under(x: float, z: float, margin: float = 0.0) -> Susan:
	for susan: Susan in susans:
		var distance: float = susan.center.distance_to(Vector2(x, z))
		if distance <= susan.radius + margin and distance > SUSAN_PILLAR - 0.2:
			return susan
	return null


# ---- Mesas, pads, ponds, platforms -----------------------------------------------------------


func _mesa(id: String, title: String, center: Vector2, radius: float, height: float, style: String) -> void:
	var mesa: Mesa = Mesa.new()
	mesa.id = id
	mesa.title = title
	mesa.center = center
	mesa.radius = radius
	mesa.height = height
	mesa.style = style
	mesas.append(mesa)


func _mesas() -> void:
	_mesa("butte", "Butter Butte", Vector2(68.0, 54.0), 4.2, 3.0, "butter")
	_mesa("cheddar", "Cheddar Overlook", Vector2(14.0, 14.0), 5.2, 5.0, "cheese")
	_mesa("pancake", "Pancake Summit", Vector2(82.0, 16.0), 7.0, 6.5, "pancake")


func _pad(id: String, title: String, pos: Vector2, dest: String, color: Color) -> void:
	var pad: Pad = Pad.new()
	pad.id = id
	pad.title = title
	pad.pos = pos
	pad.dest_anchor = dest
	pad.color = color
	pads.append(pad)


func _pads() -> void:
	var pink: Color = Color(1.0, 0.38, 0.72)
	var lime: Color = Color(0.5, 1.0, 0.35)
	var orange: Color = Color(1.0, 0.65, 0.2)
	_pad("pad_butte", "Strawberry Jelly Pad", Vector2(61.0, 58.5), "land_butte", pink)
	_pad("pad_butte_back", "Strawberry Jelly Pad (down)", Vector2(70.6, 56.2), "land_butte_down", pink)
	_pad("pad_cheddar", "Lime Jelly Pad", Vector2(23.0, 20.0), "land_cheddar", lime)
	_pad("pad_cheddar_back", "Lime Jelly Pad (down)", Vector2(16.8, 16.2), "land_cheddar_down", lime)
	_pad("pad_pancake", "Orange Jelly Pad", Vector2(73.0, 22.0), "land_pancake", orange)
	_pad("pad_pancake_back", "Orange Jelly Pad (down)", Vector2(86.5, 12.0), "land_pancake_down", orange)


func _ponds() -> void:
	ponds = [Vector3(29.0, 66.0, 3.0)] as Array[Vector3]


func _raft(id: String, title: String, x: float, offset: float) -> void:
	var raft: Raft = Raft.new()
	raft.id = id
	raft.title = title
	var z: float = river_z(x)
	raft.a = Vector2(x, z + 2.5)
	raft.b = Vector2(x, z - 2.5)
	raft.offset = offset
	rafts.append(raft)


func _platforms() -> void:
	_raft("raft_west", "Crouton Raft (west crossing)", 22.0, 0.0)
	_raft("raft_east", "Crouton Raft (east crossing)", 78.0, 5.5)
	var susan: Susan = Susan.new()
	susan.id = "susan_center"
	susan.title = "The Lazy Susan"
	susan.center = Vector2(50.0, river_z(50.0))
	susans.append(susan)


# ---- Anchors, chests, enemies -----------------------------------------------------------------


func _at(name: String, x: float, z: float) -> void:
	anchors[name] = Vector3(x, 0.0, z)


func _anchors() -> void:
	# The Grand Dining Hall (hub, south centre). The hero arrives on the bridge from town (Part B) and walks north into the plaza; the exit is the
	# bridge's far landing (walking off it leaves by itself).
	_at("spawn", BRIDGE_X, BRIDGE_Z1 - 6.0)
	_at("rift_station", 44.0, 67.0)
	_at("hub", 50.0, 64.0)
	_at("plaza", 50.0, 70.5)  # where the hub paint-over was painted from (the old spawn): the zone_shots camera
	_at("exit", BRIDGE_X, BRIDGE_Z1 - 2.0)
	_at("heal", 41.0, 62.0)
	_at("dolcetta", 60.5, 63.5)
	# Brief 16: Shiro Swindle's giant chest, down at the table's front edge, west of the hub.
	_at("giant_chest", 28.8, 72.6)
	# Brief 16: the hidden vault lever, in the far south-east corner of the table.
	_at("vault_lever", 86.4, 74.4)
	_at("odalys", 57.5, 58.5)  # Nov 9-10 (mid critic #3): east of the soup fountain; Fable pass Nov 10 (Part 1.3): further east, clear of the entrance bridge's gate (the Low camera stood inside it)
	_at("tarragon", 39.0, 71.0)  # Fixes Oct 26: on open ground near the Rift Express (he stood inside the station at 43.5, 67); Fable pass Nov 10 (Part 1.3): west of the bridge gate, which hid his name plate; 1.6: 3 m further west, clear of Rip at the station (they stood 1.1 m apart)
	_at("oven", 58.0, 69.5)
	_at("soup_fountain", 50.0, 64.5)
	_at("fortune_cookie", 65.0, 67.5)
	_at("old_meatloaf", 36.0, 68.0)
	# Broccoli Forest (south-west).
	_at("quiz", 19.0, 62.0)
	_at("pickup_truffle", 9.0, 56.0)
	_at("pickup_basil", 14.0, 60.0)
	# Candy Field (south-east).
	_at("minigame", 82.0, 62.0)
	_at("taste_test", 88.0, 55.0)
	_at("pickup_saffron", 92.0, 69.0)
	# Salt flats and the meadow in between.
	_at("pickup_sea_salt", 38.0, 51.5)
	# Butter Butte.
	_at("land_butte", 68.0, 54.8)
	_at("land_butte_down", 62.5, 61.5)
	_at("pickup_honey", 69.5, 52.8)
	# Gravy Bank (north of the river), reached by raft or the lazy susan.
	_at("land_west", 22.0, river_z(22.0) - 5.6)
	_at("land_center", 50.0, river_z(50.0) - 5.6)
	_at("land_east", 78.0, river_z(78.0) - 5.6)
	_at("bank_west", 22.0, river_z(22.0) + 5.6)
	_at("bank_center", 50.0, river_z(50.0) + 5.6)
	_at("bank_east", 78.0, river_z(78.0) + 5.6)
	_at("pickup_hot_pepper", 62.0, 36.0)
	# The three golem gates (the guardians stand in the gaps of the picket fence).
	_at("gate_ingredient", 22.0, FENCE_Z)
	_at("gate_quest", 50.0, FENCE_Z)
	_at("gate_battle", 78.0, FENCE_Z)
	# Cheddar Cliffs (north-west).
	_at("land_cheddar", 13.5, 15.5)
	_at("land_cheddar_down", 22.0, 24.5)
	# Layer-Cake Town (north-centre).
	_at("mini_dungeon", RAWDEAL_DOOR.x, RAWDEAL_DOOR.y)  # Batch 18: in front of the painted freezer door (was 67.5, 10.0)
	_at("main_dungeon", 57.0, 10.0)
	# Pancake Plateau (north-east).
	_at("puzzle", 82.0, 13.5)
	_at("land_pancake", 79.5, 18.5)
	_at("land_pancake_down", 74.5, 26.5)


func _chests() -> void:
	chests = {
		"chest_loaf": Vector3(11.5, 0.0, 68.5),
		"chest_butte": Vector3(66.0, 0.0, 52.8),
		"chest_candy": Vector3(73.5, 0.0, 71.5),
		"chest_salt": Vector3(27.5, 0.0, 52.0),
		"chest_cheddar": Vector3(11.5, 0.0, 12.0),
		"chest_wheel": Vector3(29.0, 0.0, 8.4),
		"chest_pancake": Vector3(87.0, 0.0, 17.0),
		"chest_cake": Vector3(60.5, 0.0, 22.0),
		# Polish round: a second chest on two mesas and four tucked into the table's corners and edges.
		"chest_pancake_2": Vector3(76.8, 0.0, 11.4),
		"chest_cheddar_2": Vector3(16.8, 0.0, 18.0),
		"chest_meadow_ne": Vector3(90.6, 0.0, 6.6),
		"chest_cliffs_w": Vector3(5.4, 0.0, 11.4),
		"chest_crust": Vector3(42.6, 0.0, 4.8),
		"chest_edge_sw": Vector3(4.8, 0.0, 24.6),
	}


func _enemies() -> void:
	enemy_spawns = [
		{"type": "loaf", "home": Vector3(24.0, 0.0, 56.0), "patrol": 3.5},
		{"type": "jelly", "home": Vector3(80.0, 0.0, 69.0), "patrol": 3.0},
		{"type": "meatball", "home": Vector3(76.0, 0.0, 50.5), "patrol": 5.0},
		# Overnight Nov 10-11 (Part 1.2): every roamer keeps 10 m (plus its patrol) from the Test Kitchen's door, the side dungeon and the three
		# golem gates (tests/world/test_roamer_doors_nov11.gd): the loaf was (28.5, 20.5), the jelly (50, 20) - it camped the Test Kitchen's door
		# - and the hub-side meatball (40, 34), 6 m from Sir Loin's gate.
		{"type": "loaf", "home": Vector3(29.5, 0.0, 19.5), "patrol": 3.5},  # (was 32, 22: the Cake Cathedral stands there now, BF-20)
		{"type": "jelly", "home": Vector3(36.0, 0.0, 32.0), "patrol": 3.0},
		{"type": "meatball", "home": Vector3(84.0, 0.0, 17.0), "patrol": 4.0},  # Nov 21: it stood 2 m from the Raw Deal's door; Nov 20 day: 3 m further east, the way in moved to the painted door
		{"type": "meatball", "home": Vector3(36.0, 0.0, 40.0), "patrol": 4.0},
	]


func _area(id: String, title: String, x: float, z: float, radius: float) -> void:
	var area: Area = Area.new()
	area.id = id
	area.title = title
	area.center = Vector2(x, z)
	area.radius = radius
	areas.append(area)


func _areas() -> void:
	_area("hub", "The Grand Pantry", 50.0, 64.0, 12.0)
	_area("forest", "Broccoli Forest", 17.0, 61.0, 15.0)
	_area("candy", "Candy Field", 82.0, 62.0, 14.0)
	_area("salt", "The Salt Flats", 36.0, 52.0, 8.0)
	_area("butte", "Butter Butte", 68.0, 54.0, 5.8)
	_area("river", "The Gravy River", 50.0, 44.0, 6.0)
	_area("bank", "Gravy Bank", 50.0, 35.0, 14.0)
	_area("cheddar_top", "Cheddar Overlook", 14.0, 14.0, 6.8)
	_area("cheddar", "Cheddar Cliffs", 20.0, 17.0, 16.0)
	_area("cake", "Layer-Cake Town", 50.0, 17.0, 14.0)
	_area("pancake_top", "Pancake Summit", 82.0, 16.0, 8.6)
	_area("pancake", "Pancake Plateau", 80.0, 18.0, 15.0)
	_area("meadow", "Mashed Potato Meadow", 50.0, 45.0, 60.0)


func _paths() -> void:
	# Routes are wide and clear (GC-1): main roads MAIN_PATH_WIDTH, spurs SIDE_PATH_WIDTH, nothing solid within PATH_CLEARANCE of their edges; every
	# region hangs on a loop (hub - forest - west crossing - bank road - susan - hub; hub - show kitchen - east crossing - bank road).
	var hub: Vector2 = Vector2(50.0, 62.0)
	var wz: float = river_z(22.0)
	var cz: float = river_z(50.0)
	var ez: float = river_z(78.0)
	paths = [
		{"line": PackedVector2Array([hub, Vector2(50.0, 70.0), Vector2(50.0, 75.0)]), "width": MAIN_PATH_WIDTH},
		{"line": PackedVector2Array([hub, Vector2(36.0, 56.0), Vector2(24.0, 60.0), Vector2(19.0, 62.0)]), "width": MAIN_PATH_WIDTH},
		{"line": PackedVector2Array([hub, Vector2(70.0, 62.0), Vector2(82.0, 62.0)]), "width": MAIN_PATH_WIDTH},
		{"line": PackedVector2Array([hub, Vector2(50.0, 54.0), Vector2(50.0, cz + 4.0)]), "width": MAIN_PATH_WIDTH},
		{"line": PackedVector2Array([Vector2(36.0, 56.0), Vector2(26.0, 52.0), Vector2(22.0, wz + 4.0)]), "width": SIDE_PATH_WIDTH},
		{"line": PackedVector2Array([Vector2(36.0, 56.0), Vector2(36.5, 53.5)]), "width": SIDE_PATH_WIDTH},
		{"line": PackedVector2Array([Vector2(70.0, 60.0), Vector2(76.0, 53.0), Vector2(78.0, ez + 4.0)]), "width": SIDE_PATH_WIDTH},
		{"line": PackedVector2Array([Vector2(22.0, wz - 4.0), Vector2(22.0, 34.0), Vector2(50.0, 34.0), Vector2(78.0, 34.0), Vector2(78.0, ez - 4.0)]), "width": MAIN_PATH_WIDTH},
		{"line": PackedVector2Array([Vector2(50.0, cz - 4.0), Vector2(50.0, 34.0)]), "width": MAIN_PATH_WIDTH},
		{"line": PackedVector2Array([Vector2(22.0, 34.0), Vector2(22.0, 22.0), Vector2(23.0, 20.0)]), "width": SIDE_PATH_WIDTH},
		{"line": PackedVector2Array([Vector2(50.0, 34.0), Vector2(50.0, 16.0), Vector2(57.0, 12.0), Vector2(57.0, 9.0)]), "width": MAIN_PATH_WIDTH},
		{"line": PackedVector2Array([Vector2(78.0, 28.0), Vector2(70.5, 27.0), Vector2(68.0, 20.0), Vector2(68.0, 12.5)]), "width": SIDE_PATH_WIDTH},
		{"line": PackedVector2Array([Vector2(78.0, 34.0), Vector2(78.0, 24.0), Vector2(73.0, 22.0)]), "width": SIDE_PATH_WIDTH},
		{"line": PackedVector2Array([hub, Vector2(56.0, 60.0), Vector2(61.0, 58.5)]), "width": SIDE_PATH_WIDTH},
		{"line": PackedVector2Array([hub, Vector2(58.0, 68.0), Vector2(65.0, 67.5)]), "width": SIDE_PATH_WIDTH},
		{"line": PackedVector2Array([hub, Vector2(42.0, 68.0), Vector2(36.0, 68.0)]), "width": SIDE_PATH_WIDTH},
	]


func _flat_spots() -> void:
	flat_spots = [Vector3(50.0, 64.0, 14.0)] as Array[Vector3]
	for key: Variant in anchors.keys():
		var anchor: Vector3 = anchors[key] as Vector3
		flat_spots.append(Vector3(anchor.x, anchor.z, 3.2))
	for pad: Pad in pads:
		flat_spots.append(Vector3(pad.pos.x, pad.pos.y, 2.2))
	for mesa: Mesa in mesas:
		flat_spots.append(Vector3(mesa.center.x, mesa.center.y, mesa.radius + CLIFF_WIDTH + 1.0))
	for spot: Vector3 in LANDMARK_SPOTS:
		flat_spots.append(spot)
	flat_spots.append(Vector3(57.0, 9.0, 6.0))
	flat_spots.append(Vector3(22.0, 34.0, 5.0))
	flat_spots.append(Vector3(50.0, 34.0, 5.0))
	flat_spots.append(Vector3(78.0, 34.0, 5.0))


# ---- Props -----------------------------------------------------------------------------------


func _prop(kind: String, x: float, z: float, yaw: float = 0.0, model_scale: float = 1.0, radius: float = 0.0, variant: int = 0) -> void:
	var prop: Prop = Prop.new()
	prop.kind = kind
	prop.pos = Vector3(x, 0.0, z)
	prop.yaw = yaw
	prop.model_scale = model_scale
	prop.radius = radius
	prop.variant = variant
	props.append(prop)


func _features() -> void:
	# The Grand Dining Hall: an empty plaza round the Soup Fountain with the hub's things on its rim (GC-7); the Dining Hall itself is two oven-brick kitchen
	# wings north of the plaza with the road to the river running between them under the hall's arch (Part B, BF-8). No poles, cutlery or donut arches.
	_prop("fountain", 50.0, 64.5, 0.0, 1.0, 1.9)
	_prop("table", 41.0, 62.0, 90.0, 1.0, 1.5)
	# Batch 15 (BUFF-PROP-STALL-01 / -02): the market stalls are painted cards that face the camera, so Madame Mirepoix's sweet stall stands
	# BEHIND her (north of her spot at z 63.5; it stood south of her, back to the camera, and the hero looked at her over its roof) and a
	# savoury stall stands beside it on the plaza's east rim.
	_prop("stall", 60.5, 62.0, 0.0, 1.0, 1.0)
	_prop("stall", 65.4, 62.3, 0.0, 1.0, 1.0, 1)
	_prop("oven", 58.0, 69.5, 180.0, 1.0, 1.6)
	_prop("dispenser", 65.0, 67.5, 200.0, 1.0, 0.8)
	_prop("broken_golem", 36.0, 68.0, 20.0, 1.0, 1.3)
	# (the west wing stands west of the salt flat: the sea-salt pickup and the bank leave no room for a wall and a table beside the road, BF-17)
	# Nov 28 (Part B.4, the overlap probe): the west wing is 1.5 m shorter at its west end (its wall stood over the west raft's landing stage)
	_prop("hall_wing", 31.0, 51.0, 0.0, 1.0, 0.0, 0)
	_prop("hall_wing", 60.0, 51.0, 0.0, 1.0, 0.0, 1)
	# Broccoli Forest: the hollowed bread loaf with the quiz master, a second loaf hiding a chest.
	_prop("gazebo", 19.0, 59.2, 0.0, 1.0, 2.2)
	_prop("bread_hollow", 11.5, 68.8, 20.0, 1.0, 0.0)
	# The show kitchen (the Candy Field): the Dinner in a Dash set, the taste-test station, a giant candy jar.
	_prop("stage", 82.0, 58.6, 0.0, 1.0, 1.8)
	_prop("taste_station", 88.0, 55.0, 0.0, 1.0, 1.1)
	_prop("candy_jar", 74.5, 74.0, 0.0, 1.0, 1.2)
	# The salt flats: a giant salt shaker on the bank (its twin went: the west wing stands where it stood, BF-17).
	_prop("shaker", 41.0, 49.6, -20.0, 1.0, 0.9, 1)
	# Butter Butte decoration.
	_prop("butter_pat", 66.5, 55.6, 0.0, 1.0, 0.0)
	# The three gated districts (Part C): a cottage in the cake square facing the bank road, the bakery at the cheese end, an oven-brick kitchen house at the
	# pancake end (the show kitchen's terrace is too full for a house: the cookie dispenser, the candy chest, the lever and the saffron leave no 8 m, BF-17).
	_prop("building", 58.1, 26.0, 0.0, 1.0, 2.5, 2)
	# Nov 28 (Part B.4, the owner's screenshot): the bakery stood at (30.6, 25.5), 3.4 m inside the Cake Cathedral's tower. Nowhere near the
	# cathedral keeps every rule (off the routes, clear of the chests, the anchors, the landmarks and the other houses) and also reads apart
	# from the plaza's camera, so it moves to the Gravy Bank's west end, facing the river: a riverside bakery 24 m from the cathedral
	_prop("building", 13.5, 42.0, 0.0, 1.0, 3.0, 0)
	_prop("building", 90.5, 23.0, -90.0, 1.0, 3.0, 1)
	# (the Walk-In Freezer stand-in and the taped kitchen door are gone: the Omakase Pavilion and the Test Kitchen hero models stand there, Part A)
	# Cheddar Cliffs: wheels of cheese.
	_prop("cheese_wheel", 29.5, 12.5, 20.0, 1.3, 2.7, 0)
	_prop("cheese_wheel", 8.5, 24.0, 10.0, 1.2, 3.0, 2)
	_prop("cheese_wheel", 31.0, 16.5, 0.0, 0.9, 2.3, 1)
	# Pancake Plateau: stacks of pancakes and the mystery stew pot on the summit.
	_prop("pancake_stack", 80.5, 6.0, 0.0, 1.0, 2.4, 0)
	_prop("pancake_stack", 85.0, 27.5, 0.0, 0.9, 2.1, 1)
	_prop("pancake_stack", 88.0, 7.5, 0.0, 0.8, 1.9, 2)
	# The susan's central pillar (a giant pepper mill).
	_prop("mill_pillar", 50.0, river_z(50.0), 0.0, 1.0, SUSAN_PILLAR)


func _fence() -> void:
	# The picket fence of giant forks along z = FENCE_Z with a gap at each gate.
	var x: float = 5.0
	while x <= 95.0:
		var in_gap: bool = false
		for gate_x: float in GATE_XS:
			if absf(x - gate_x) < GATE_HALF_WIDTH - 0.01:
				in_gap = true
		if not in_gap:
			_prop("fence_fork", x, FENCE_Z, 0.0, 1.0, 0.5, int(x) % 3)
		x += 1.0
	# Dividers between the three northern districts.
	for divider_x: float in [36.0, 64.0]:
		var z: float = 5.0
		while z <= FENCE_Z - 1.0:
			# the Cake Cathedral's solid plinth takes over the west divider where it stands (the posts just outside it keep the districts sealed)
			if Vector2(divider_x - CAKE_CATHEDRAL.x, z - CAKE_CATHEDRAL.y).length() > CAKE_CATHEDRAL_SIZE.x * 0.5 + 1.0 - 0.1:
				_prop("divider", divider_x, z, 0.0, 1.0, 0.55, int(z) % 3)
			z += 1.0
	for gate_x: float in GATE_XS:
		var id: String = "ingredient" if gate_x < 30.0 else ("quest" if gate_x < 60.0 else "battle")
		gate_positions[id] = Vector3(gate_x, 0.0, FENCE_Z)


func _sign(key: String, x: float, z: float, yaw: float = 180.0, size: float = 1.0, style: String = "sign") -> void:
	var sign: Sign = Sign.new()
	sign.key = key
	sign.pos = Vector3(x, 0.0, z)
	sign.yaw = 180.0 + clampf(yaw - 180.0, -12.0, 12.0)
	sign.size = size
	sign.style = style
	signs.append(sign)


func _signs() -> void:
	# Boards only where they label something (GC-4, DN-5): the Dining Hall board and the Golem Oath on the hall's wings (the quiz answers), the exit at the
	# bridge head, the fountain, the two dungeon doors, the three golem gates, the river crossing and the jelly pad. 37 -> 11; every other board's words
	# stay in the story file.
	_sign("sign.hub_main", 33.0, 57.0, 180.0, 1.2)
	_sign("sign.golem_oath", 67.0, 57.0, 180.0, 1.0, "poster")
	_sign("sign.exit", 53.4, 73.0, 180.0)
	_sign("sign.fountain", 47.6, 67.0, 175.0)
	_sign("sign.main_dungeon", 52.4, 8.6, 180.0, 1.5)
	_sign("sign.mini_dungeon", RAWDEAL_DOOR.x - 2.1, RAWDEAL_DOOR.y + 0.3, 180.0)  # Batch 18: the painted hanging sign, left of the freezer door
	_sign("sign.gate_ingredient", 26.0, 33.0, 170.0)
	_sign("sign.gate_quest", 54.0, 33.0, 190.0)
	_sign("sign.gate_battle", 74.0, 33.0, 170.0)
	_sign("sign.river", 53.5, 50.2, 200.0)
	_sign("sign.butte", 64.5, 59.6, 190.0)


## Broccoli forest, candy lollipops, mashed-potato bushes and plates, kept clear of paths, anchors and features.
## Broccoli and cauliflower: the forest itself (south-west, dense), and framing groups at the edges of spaces only (the table's rim bands, the plaza's
## corners, the gate approaches); never on a route, never in the plaza, never within reach of an anchor (GC-1, GC-3). Nothing else is scattered.
func _scatter() -> void:
	var keep_clear: Array[Vector3] = keep_clear_spots()
	_scatter_kind("broccoli", Rect2(6.0, 50.0, 26.0, 24.0), 30, keep_clear, 1.6, 0.5, 0.95, 1.4)
	_scatter_kind("cauliflower", Rect2(6.0, 50.0, 26.0, 24.0), 12, keep_clear, 1.4, 0.55, 0.9, 1.2)
	# the rim bands: the east and west edges of the middle band, the north edge of the cheese and pancake ends
	_scatter_kind("broccoli", Rect2(5.0, 36.0, 5.0, 14.0), 4, keep_clear, 2.0, 0.5, 0.9, 1.3)
	_scatter_kind("broccoli", Rect2(90.0, 36.0, 5.0, 14.0), 4, keep_clear, 2.0, 0.5, 0.9, 1.3)
	_scatter_kind("cauliflower", Rect2(5.0, 5.0, 26.0, 4.0), 5, keep_clear, 2.0, 0.55, 0.9, 1.2)
	_scatter_kind("broccoli", Rect2(66.0, 5.0, 28.0, 4.0), 5, keep_clear, 2.0, 0.5, 0.9, 1.3)
	# framing groves: the plaza's south corners either side of the bridge head, the show kitchen's back, the bank road's junctions
	_grove("broccoli", Vector2(38.0, 72.5), 3, 2.6, keep_clear)
	_grove("broccoli", Vector2(62.0, 72.5), 3, 2.6, keep_clear)
	_grove("cauliflower", Vector2(90.0, 66.0), 3, 2.4, keep_clear)
	_grove("broccoli", Vector2(31.0, 40.0), 3, 2.6, keep_clear)
	_grove("broccoli", Vector2(69.0, 40.0), 3, 2.6, keep_clear)
	_grove("cauliflower", Vector2(12.0, 37.0), 3, 2.4, keep_clear)
	_grove("cauliflower", Vector2(92.0, 13.0), 3, 2.4, keep_clear)
	_entrance_forest()


## East of the entrance bridge the south rim is closed to walking (Fable Nov 14, Part 3.5: it was two rows of broccoli and cauliflower
## trees, trunk to trunk, from beside the entrance road to the candy jar's corner).
## Fable Nov 16c (Part 4.2, the owner's call): the trees stood between the camera and everything north of them and hid the path and
## the hub from the entrance. Most are gone. The same two lines are now a **knee-high hedge** (the district walls' low biscuit wall
## with herbs on top, `divider` posts) with the same solid width, so nobody walks through and the walk grid is as it was; only the
## last trees at the east end stay, where the stand runs into the big food forest of the east border. The framing grove on the
## plaza's south-east corner is gone too. (The builder still plants herbs and leeks between the two hedge lines.)
const ENTRANCE_FOREST: Rect2 = Rect2(53.6, 72.0, 17.7, 3.8)
const ENTRANCE_FOREST_RADIUS: float = 0.95
## From this x on the stand is still trees (it joins the east border's forest); west of it, the hedge.
const ENTRANCE_TREES_FROM_X: float = 67.0
## The view from the entrance to the hub: no broccoli or cauliflower stands here (the grove on the plaza's south-east corner did).
const ENTRANCE_VIEW: Rect2 = Rect2(52.5, 64.0, 14.0, 12.0)
## Fable Nov 20 (Part 5.3): Professor Pate and Dex Shufflewick stood behind a wall of broccoli: the camera looks north, so every tree
## south of them and of their path hid them. No tree stands in the clearing in front of them (QUIZ_CLEARING) or in the strip south of
## the path that leads to them (QUIZ_PATH_VIEW); the trees behind them, the forest's west half and its east border stay.
const QUIZ_CLEARING: Rect2 = Rect2(10.5, 59.0, 17.5, 17.5)
const QUIZ_PATH_VIEW: Rect2 = Rect2(28.0, 62.0, 6.5, 6.0)


static func in_quiz_clearing(at: Vector2) -> bool:
	return QUIZ_CLEARING.has_point(at) or QUIZ_PATH_VIEW.has_point(at)



func _entrance_forest() -> void:
	var index: int = 0
	var x: float = 55.2
	while x <= 70.3:
		if x >= ENTRANCE_TREES_FROM_X:
			_prop("broccoli" if index % 3 != 1 else "cauliflower", x, 73.0 + 0.25 * sin(float(index) * 1.7), float(index * 67 % 360), 1.05 + 0.2 * float(index % 3), ENTRANCE_FOREST_RADIUS)
		x += 1.8
		index += 1
	x = 54.6
	while x <= 69.7:
		if x >= ENTRANCE_TREES_FROM_X:
			_prop("cauliflower" if index % 3 == 0 else "broccoli", x, 74.7 + 0.2 * cos(float(index) * 1.3), float(index * 41 % 360), 1.15 + 0.2 * float(index % 2), ENTRANCE_FOREST_RADIUS)
		x += 1.8
		index += 1
	# the hedge: two lines where the two rows of trunks stood, a post every 0.9 m, as solid as the trunks were
	for row_z: float in [73.0, 74.7]:
		x = 54.6
		while x < ENTRANCE_TREES_FROM_X - 0.6:
			_prop("divider", x, row_z, 0.0, 1.0, ENTRANCE_FOREST_RADIUS, int(x) % 3)
			x += 0.9
	# no tree in the view from the entrance to the hub (the scatter's grove on the plaza's south-east corner; taken out after the
	# scatter, so no other tree moves)
	for at: int in range(props.size() - 1, -1, -1):
		var prop: Prop = props[at]
		if prop.kind in ["broccoli", "cauliflower"] and ENTRANCE_VIEW.has_point(Vector2(prop.pos.x, prop.pos.z)):
			props.remove_at(at)
		elif prop.kind in ["broccoli", "cauliflower"] and in_quiz_clearing(Vector2(prop.pos.x, prop.pos.z)):
			props.remove_at(at)


## A tight group of count trees round center (the edge of a space), each kept clear of routes and anchors like the scatter.
func _grove(kind: String, center: Vector2, count: int, radius: float, keep_clear: Array[Vector3]) -> void:
	_scatter_kind(kind, Rect2(center - Vector2(radius, radius), Vector2(radius * 2.0, radius * 2.0)), count, keep_clear, 1.3, 0.5, 0.9, 1.3)


## Where nothing scattered may stand: round every anchor, chest, feature, enemy home and sign, the plaza, the bridge head, the forecourt and the landmarks.
func keep_clear_spots() -> Array[Vector3]:
	var keep_clear: Array[Vector3] = []
	for key: Variant in anchors.keys():
		var anchor: Vector3 = anchors[key] as Vector3
		keep_clear.append(Vector3(anchor.x, anchor.z, ANCHOR_CLEARANCE))
	for chest_id: Variant in chests.keys():
		var chest: Vector3 = chests[chest_id] as Vector3
		keep_clear.append(Vector3(chest.x, chest.z, 2.0))
	for feature: Prop in props:
		if feature.kind == "fence_fork" or feature.kind == "divider":
			keep_clear.append(Vector3(feature.pos.x, feature.pos.z, 1.2))
		else:
			keep_clear.append(Vector3(feature.pos.x, feature.pos.z, 4.5 if feature.radius > 0.0 else 3.0))
	for spawn: Dictionary in enemy_spawns:
		var home: Vector3 = spawn["home"] as Vector3
		keep_clear.append(Vector3(home.x, home.z, 3.0))
	for pad: Pad in pads:
		keep_clear.append(Vector3(pad.pos.x, pad.pos.y, 3.0))
	for sign: Sign in signs:
		keep_clear.append(Vector3(sign.pos.x, sign.pos.z, 2.5))
	keep_clear.append(Vector3(50.0, 64.0, PLAZA_RADIUS + 2.5))
	keep_clear.append(Vector3(BRIDGE_X, BRIDGE_Z0, 6.0))
	keep_clear.append(Vector3(57.0, 9.0, 8.0))
	for spot: Vector3 in LANDMARK_SPOTS:
		keep_clear.append(Vector3(spot.x, spot.y, spot.z + 1.0))
	return keep_clear


func _scatter_kind(kind: String, area: Rect2, count: int, keep_clear: Array[Vector3], gap: float, radius: float, scale_min: float, scale_max: float) -> void:
	var placed: int = 0
	var attempts: int = 0
	while placed < count and attempts < 600:
		attempts += 1
		var x: float = _rng.randf_range(area.position.x, area.end.x)
		var z: float = _rng.randf_range(area.position.y, area.end.y)
		if edge_distance(x, z) < 2.2 or soup_depth(x, z) > -1.6 or surface_at(x, z) != Surface.GROUND or FORECOURT.has_point(Vector2(x, z)):
			continue
		if not _is_clear(x, z, keep_clear):
			continue
		_prop(kind, x, z, _rng.randf() * 360.0, _rng.randf_range(scale_min, scale_max), radius, _rng.randi() % 4)
		keep_clear.append(Vector3(x, z, gap + radius))
		placed += 1


func _is_clear(x: float, z: float, keep_clear: Array[Vector3]) -> bool:
	for spot: Vector3 in keep_clear:
		if Vector2(x - spot.x, z - spot.y).length() < spot.z:
			return false
	for path: Dictionary in paths:
		var line: PackedVector2Array = path["line"] as PackedVector2Array
		for i: int in range(line.size() - 1):
			var closest: Vector2 = Geometry2D.get_closest_point_to_segment(Vector2(x, z), line[i], line[i + 1])
			if closest.distance_to(Vector2(x, z)) < float(path["width"]) * 0.5 + PATH_CLEARANCE:
				return false
	return true


# ---- Obstacles -------------------------------------------------------------------------------


func _index_obstacles() -> void:
	obstacles.clear()
	for prop: Prop in props:
		if prop.radius > 0.0:
			obstacles.append(Vector3(prop.pos.x, prop.pos.z, prop.radius))
	for chest_id: Variant in chests.keys():
		var chest: Vector3 = chests[chest_id] as Vector3
		obstacles.append(Vector3(chest.x, chest.z, ChestKit.FOOTPRINT))
	for blocker: Vector3 in LANDMARK_BLOCKERS:
		obstacles.append(blocker)
