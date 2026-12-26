class_name TownBuilder
extends WalkableArea
## Builds the starter town island from KayKit hex pieces and describes where things are:
## which cells can be walked on, where the obstacles are and where the interactable spots sit.
## Used by the title backdrop (just visuals) and by the playable town scene.

## '.' water, '#' grass, 'T' grass with trees, 'M' mountain (blocked), 'R' rocks,
## K market, D deck station, W wellspring, G dungeon gate, H/h houses, S spawn, F windmill,
## C church, Y hall of records (codex), Z hidden vendor, X sealed vault (locked-gate secret).
## New brief, Part C: the original town (rows 0-9, cols 0-14 below - unchanged except opening 3
## cells of col 0 so the West Woods can reach it) is now the center of a ~3x-area island with 5
## districts around it, one per zone entrance (Part E's corrupted NPCs lock/unlock these; see
## `docs/design/open_questions.md` D65):
##   - **North Uplands** (rows -5..-1): a mountain-pass overlook leading to the Final entrance
##     (gold, open from the start) at the true north edge.
##   - **West Woods** (cols -6..-1, rows 0-9): winding forest leading to the Refusemancer entrance at the
##     west edge.
##   - **Harbor Dock** (cols 15-20, rows 0-9): the Harbor Quarter's canal continuing out to the
##     Gourmand entrance at the east edge.
##   - **Beefcake Flats** (rows 10-14): open ground south of the Secluded Grove leading to the Beefcake
##     entrance at the south edge.
##   - **Grave Hollow** (the southwest corner: rows 10-12, cols -6..-1): a misty pocket off the
##     Beefcake Flats leading to the Grave entrance at the west edge.
## `ROW_OFFSET`/`COL_OFFSET` convert a string's own (row, col) index into world-space coordinates,
## so the original 10x15 core keeps exactly the same world coordinates (and thus the same
## anchors/spawn/every other unchanged reference) it always had - it is simply no longer the
## outer edge of the map.
const ROW_OFFSET: int = 5
const COL_OFFSET: int = 6

const MAP: Array[String] = [
	"......R.#T##TM##.#MR#......",
	"......###M#T##M#R.M##......",
	"......M##R######T#TR#......",
	"......##TM#T.##.###.#......",
	"......###.###.##TT##R......",
	"#.#T..##############MR##T#T",
	"#R#MT###############T#MRM.#",
	"##.###################T###R",
	"RR##################T#####T",
	"####################T######",
	"R##TTT##############T##.#.#",
	"RTT#T####################T#",
	"#T##T#############....#TTMM",
	"T#T#R##############..RTTT#.",
	"M##################..#MM#.#",
	"#.##T###############T......",
	"####################M......",
	"T#T#.TT###############R##..",
	"......##############T......",
	"......T#############.......",
	"......###############......",
	"......T#############T......",
	"......##############T......",
	"......T#############M......",
	"......###############......",
	"......T#############T......",
	"......##############R......",
	"......M#############M......",
]

## The town is spread out: every hex cell is SCALE times its tile size (tiles are scaled, props are not), so there are wide walkways between buildings.
const SCALE: float = 1.8

## Cells (col, row) planted with a clump of trees framing the town's centre, clear of every road of `TownLayout` and every storefront.
const TREE_CLUMPS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1), Vector2i(11, 0), Vector2i(13, 0), Vector2i(13, 1),
	Vector2i(1, 8), Vector2i(0, 9), Vector2i(1, 10), Vector2i(13, 10), Vector2i(12, 11), Vector2i(13, 12),
	Vector2i(2, 14), Vector2i(1, 15),
]

## Where the original giant chest stands (hex cell, world coordinates): the end of the peninsula that reaches out from the south-east shore (see MAP row 17).
const GIANT_CHEST_CELL: Vector2i = Vector2i(18, 12)
## Brief 16, Group G: the old vault's lever (hex cell) and the mountain cell the new Four-Seal Vault is set into.
const LEVER_CELL: Vector2i = Vector2i(1, 17)
const FOUR_SEAL_CELL: Vector2i = Vector2i(0, -3)

const OBSTACLE_TREE: float = 0.32
const OBSTACLE_ROCK: float = 0.35

## Grid cells the player may stand on.
var walkable: Dictionary = {}
## Circular obstacles as Vector3(x, z, radius).
var obstacles: Array[Vector3] = []
## Named world positions: "spawn", "market", "well", "gate", "deck", plus NPC spots.
var anchors: Dictionary = {}
var root: Node3D
## The decorative clouds (a scene may hand them to a `CloudFader`).
var clouds: Array[Node3D] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## The map after `_prepare_map`: MAP with the roads of `TownLayout` carved through anything that would block them.
var _map: Array[String] = []


func build(parent: Node3D, decorate_far: bool = true) -> void:
	use_solid_mask("town")  # Dec 26 (Part B): what draws stops the hero (SolidMask)
	_rng.seed = 7
	root = Node3D.new()
	root.name = "Town"
	parent.add_child(root)
	_prepare_map()
	LoadTiming.detail("town: _prepare_map")
	_plan_connectors()
	LoadTiming.detail("town: _plan_connectors")
	_build_water()
	LoadTiming.detail("town: _build_water")
	for row: int in range(_map.size()):
		var line: String = _map[row]
		for col: int in range(line.length()):
			_build_cell(col - COL_OFFSET, row - ROW_OFFSET, line[col])
	if decorate_far and not hub_land:
		_build_far_scenery()
	_build_props()
	LoadTiming.detail("town: _build_props")
	_build_zone_portals()
	LoadTiming.detail("town: _build_zone_portals")
	_build_tree_fields()
	LoadTiming.detail("town: _build_tree_fields")


## Copies MAP and carves the town's roads through it: mountains, trees and rocks within 3 m of a road become plain grass, and so does water inside the
## town centre (so a road never ends at a shore). Also plants the few decorative tree clumps framing the centre.
func _prepare_map() -> void:
	var rows: Array[PackedStringArray] = []
	for line: String in MAP:
		var chars: PackedStringArray = PackedStringArray()
		for index: int in range(line.length()):
			chars.append(line[index])
		rows.append(chars)
	for cell: Vector2i in TREE_CLUMPS:
		var map_row: int = cell.y + ROW_OFFSET
		var map_col: int = cell.x + COL_OFFSET
		if map_row >= 0 and map_row < rows.size() and map_col >= 0 and map_col < rows[map_row].size() and rows[map_row][map_col] == "#":
			rows[map_row][map_col] = "T"
	# Crosspath pass, Part C: the ground in front of every door is cleared like the roads (the Forgotten Cave's door faced a rocky cell).
	var carve: Array[Vector3] = TownLayout.road_points(1.0)
	for shop: TownLayout.Shop in TownLayout.shops():
		if shop.kind == "kit":
			carve.append(shop.door_spot())
	for point: Vector3 in carve:
		var around: Vector2i = HexGrid.world_to_cell(point / SCALE)
		for d_row: int in range(-2, 3):
			for d_col: int in range(-2, 3):
				var cell: Vector2i = Vector2i(around.x + d_col, around.y + d_row)
				if cell_center(cell.x, cell.y).distance_to(point) > 3.8:
					continue
				var map_row: int = cell.y + ROW_OFFSET
				var map_col: int = cell.x + COL_OFFSET
				if map_row < 0 or map_row >= rows.size() or map_col < 0 or map_col >= rows[map_row].size():
					continue
				var symbol: String = rows[map_row][map_col]
				if symbol == "M" or symbol == "T" or symbol == "R":
					rows[map_row][map_col] = "#"
				elif symbol == "." and cell.x >= 0 and cell.x <= 14 and cell.y >= -5 and cell.y <= 22:
					rows[map_row][map_col] = "#"
	_map.clear()
	for chars: PackedStringArray in rows:
		_map.append("".join(chars))


func cell_center(col: int, row: int) -> Vector3:
	return HexGrid.cell_to_world(col, row) * SCALE


## `pad` cells of open water surround the island past its actual (map-size-derived) edges, so
## this keeps working regardless of how big MAP is instead of a hand-tuned bounding box.
const WATER_PAD: int = 5


func _build_water() -> void:
	# Crosspath pass, Part B: in the one-country hub the painted land and the lake (BoundaryKit) are the ground; the 1200 KayKit water tiles under it are gone.
	if hub_land:
		return
	for row: int in range(-ROW_OFFSET - WATER_PAD, MAP.size() - ROW_OFFSET + WATER_PAD):
		for col: int in range(-COL_OFFSET - WATER_PAD, MAP[0].length() - COL_OFFSET + WATER_PAD):
			var map_row: int = row + ROW_OFFSET
			var map_col: int = col + COL_OFFSET
			var inside: bool = map_row >= 0 and map_row < _map.size() and map_col >= 0 and map_col < _map[0].length() and _map[map_row][map_col] != "."
			if inside:
				continue
			if _blocked_cells.has(Vector2i(col, row)) and _island_cells.has(Vector2i(col, row)):
				continue
			var water: Node3D = ModelKit.tile("hex_water")
			ModelKit.place(root, water, cell_center(col, row), 0.0, SCALE)
	_build_connector_water()


## Brief 16, Group D: what lies beyond each passageway (see TownConnectors). The plans are made first so the water and the far scenery leave room for them.
var _connector_plans: Dictionary = {}
var _island_cells: Dictionary = {}
var _blocked_cells: Dictionary = {}


func _plan_connectors() -> void:
	_connector_plans.clear()
	_island_cells.clear()
	_blocked_cells.clear()
	for zone_id: String in PORTAL_CELLS.keys():
		var cell: Vector2i = PORTAL_CELLS[zone_id] as Vector2i
		var out: Vector3 = PORTAL_OUT.get(zone_id, Vector3(0, 0, -1)) as Vector3
		var plan: Dictionary = TownConnectors.plan(cell_center(cell.x, cell.y), out)
		_connector_plans[zone_id] = plan
		for island_cell: Variant in plan["cells"] as Array:
			_island_cells[island_cell as Vector2i] = true
			_blocked_cells[island_cell as Vector2i] = true
		for corridor_cell: Variant in plan["corridor"] as Array:
			_blocked_cells[corridor_cell as Vector2i] = true


## Water around each island where the usual pad of water tiles does not reach.
func _build_connector_water() -> void:
	var row_low: int = -ROW_OFFSET - WATER_PAD
	var row_high: int = MAP.size() - ROW_OFFSET + WATER_PAD
	var col_low: int = -COL_OFFSET - WATER_PAD
	var col_high: int = MAP[0].length() - COL_OFFSET + WATER_PAD
	var placed: Dictionary = {}
	for plan: Variant in _connector_plans.values():
		var center_cell: Vector2i = (plan as Dictionary)["center_cell"] as Vector2i
		for row: int in range(center_cell.y - TownConnectors.WATER_RADIUS, center_cell.y + TownConnectors.WATER_RADIUS + 1):
			for col: int in range(center_cell.x - TownConnectors.WATER_RADIUS - 1, center_cell.x + TownConnectors.WATER_RADIUS + 2):
				var key: Vector2i = Vector2i(col, row)
				if placed.has(key) or _island_cells.has(key):
					continue
				if row >= row_low and row < row_high and col >= col_low and col < col_high:
					continue
				placed[key] = true
				ModelKit.place(root, ModelKit.tile("hex_water"), cell_center(col, row), 0.0, SCALE)


func _build_cell(col: int, row: int, symbol: String) -> void:
	if symbol == ".":
		return
	# Vertical slice: every cell draws from its own seeded stream, so moving a road (which converts trees and rocks to grass round it) never reshuffles the rest of the island.
	_rng.seed = 7 + (col + 40) * 1009 + (row + 40) * 7919
	var center: Vector3 = cell_center(col, row)
	# Oct 16: in the one-country hub the painted ground (and HubLand beyond it) is the whole floor; the flat hex tiles would show their corners.
	if not hub_land:
		ModelKit.place(root, ModelKit.tile("hex_grass"), center, 0.0, SCALE)
	var yaw: float = float(_rng.randi_range(0, 5)) * 60.0
	match symbol:
		"M":
			if hub_land:
				# Oct 16: in the one-country hub the old rocky rim blocks become a dense clump of trees. Crosspath pass, Part D: the ground is walkable
				# (TownBounds decides), so each tree has a solid trunk and none stands on a building, a street or the loop lane.
				for i: int in range(3):
					var spot: Vector3 = _scatter(center, 0.3 * SCALE, 0.8 * SCALE)
					if not _near_special(spot, 1.9) and not _hides_town(spot) and not _keeps_clear(spot):
						_tree_entries.append({"kind": ["pine", "oak", "birch"][(i + col + row) % 3], "pos": spot, "scale": 0.8 + 0.1 * float(i), "near": false})
						obstacles.append(Vector3(spot.x, spot.z, OBSTACLE_TREE * 1.3))
				return
			var mountain: String = ["mountain_A_grass_trees", "mountain_B_grass_trees", "mountain_C_grass_trees"][_rng.randi() % 3]
			ModelKit.place(root, ModelKit.nature(mountain), center, yaw, SCALE)
			return
		"T":
			walkable[Vector2i(col, row)] = true
			for i: int in range(3):
				var offset: Vector3 = _scatter(center, 0.4 * SCALE, 0.85 * SCALE)
				# Vertical slice: painted tree cards (ENV-TREE-*) instead of the old cone-like KayKit trees; the random draws stay in the same order so nothing else on the island moves.
				var kind_roll: int = _rng.randi() % 2
				var spin: float = _rng.randf() * 360.0
				var size_roll: float = _rng.randf_range(1.1, 1.5)
				var kinds: Array[String] = ["oak", "pine", "birch", "fruit"]
				var kind: String = kinds[(i + kind_roll + col + row) % kinds.size()]
				# Nothing blocks a chest, a lever or a portal mouth: trees that would stand on or hug one are left out (they could cut it off).
				if _near_special(offset, 1.9):
					continue
				# Crosspath pass, Part C: never inside a building, on the square or on a street
				if hub_land and _keeps_clear(offset):
					continue
				var near: bool = Vector2(offset.x - TownLayout.PLAZA.x, offset.z - TownLayout.PLAZA.z).length() < 26.0
				_tree_entries.append({"kind": kind, "pos": offset, "scale": 0.62 + 0.3 * (size_roll - 1.1) / 0.4, "near": near})
				var _spin: float = spin
				obstacles.append(Vector3(offset.x, offset.z, OBSTACLE_TREE * 1.3))
		"R":
			walkable[Vector2i(col, row)] = true
			var rock_pos: Vector3 = _scatter(center, 0.2 * SCALE, 0.7 * SCALE)
			var rock_model: int = _rng.randi() % 5
			var rock_spin: float = _rng.randf() * 360.0
			# Crosspath pass, Part B: the blocky KayKit rocks stay out of the hub (the random draws are kept so nothing else moves).
			if not hub_land:
				ModelKit.place(root, ModelKit.nature("rock_single_%s" % ["A", "B", "C", "D", "E"][rock_model]), rock_pos, rock_spin, 1.3)
			# Polish round: small decorative rocks never block the hero (OBSTACLE_ROCK is kept for the doc of what it used to be).
		_:
			walkable[Vector2i(col, row)] = true


## A tall tree at `spot` would hide walkable town from the camera (which looks north): walkable ground lies just north of it.
func _hides_town(spot: Vector3) -> bool:
	for d: float in [2.0, 4.5, 7.0, 9.5]:
		if walkable.has(HexGrid.world_to_cell((spot + Vector3(0.0, 0.0, -d)) / SCALE)):
			return true
	return false


func _building(model: String, center: Vector3, yaw: float, model_scale: float, radius: float) -> void:
	ModelKit.place(root, ModelKit.building(model), center, yaw, model_scale)
	obstacles.append(Vector3(center.x, center.z, radius))


func _scatter(center: Vector3, min_radius: float, max_radius: float) -> Vector3:
	var angle: float = _rng.randf() * TAU
	var distance: float = _rng.randf_range(min_radius, max_radius)
	return center + Vector3(cos(angle), 0.0, sin(angle)) * distance


func _build_far_scenery() -> void:
	# A mountain range behind the island, hills at the sides, drifting clouds overhead - pushed
	# out past the real (now ~3x bigger) island edges rather than a fixed old-map-sized box.
	var west_edge: int = -COL_OFFSET
	var east_edge: int = MAP[0].length() - COL_OFFSET
	var north_edge: int = -ROW_OFFSET
	var far_row: int = north_edge - 2
	for col: int in range(west_edge - 2, east_edge + 3):
		if _blocked_cells.has(Vector2i(col, far_row)):
			continue
		var far: Vector3 = cell_center(col, far_row)
		ModelKit.place(root, ModelKit.tile("hex_grass"), far, 0.0, SCALE)
		var mountain: String = ["mountain_A_grass_trees", "mountain_B_grass_trees", "mountain_C_grass_trees"][_rng.randi() % 3]
		ModelKit.place(root, ModelKit.nature(mountain), far, float(_rng.randi_range(0, 5)) * 60.0, 1.4 * SCALE)
	var hill_cells: Array[Vector2i] = [
		Vector2i(west_edge - 2, 1), Vector2i(west_edge - 2, 6), Vector2i(west_edge - 2, 11),
		Vector2i(east_edge + 2, 2), Vector2i(east_edge + 2, 7), Vector2i(east_edge + 2, 0),
	]
	for cell: Vector2i in hill_cells:
		if _blocked_cells.has(cell):
			continue
		var pos: Vector3 = cell_center(cell.x, cell.y)
		ModelKit.place(root, ModelKit.tile("hex_grass"), pos, 0.0, SCALE)
		ModelKit.place(root, ModelKit.nature(["hills_A_trees", "hills_B_trees"][_rng.randi() % 2]), pos, float(_rng.randi_range(0, 5)) * 60.0, SCALE)
# Few, small and high (they used to be huge and drift in front of the camera); CloudFader fades any that still get between the camera and the hero.	for i: int in range(5):		var cloud: Node3D = ModelKit.nature("cloud_big" if i % 2 == 0 else "cloud_small")		var cloud_scale: float = 0.9 if i % 2 == 0 else 0.65		ModelKit.place(root, cloud, Vector3(_rng.randf_range(west_edge - 3, east_edge + 5) * SCALE, _rng.randf_range(24, 30), _rng.randf_range(far_row - 3, 14) * SCALE), 0.0, cloud_scale)		clouds.append(cloud)


func _build_props() -> void:
	_build_centre()
	# New brief, Part E: 4 corrupted NPCs, one per element district, close enough to their own
	# path. Visual corruption (tint + particle effect) is TownScene's job, not the builder's.
	anchors["npc_beefcake"] = cell_center(6, 20) + Vector3(0.3, 0, 0.4)
	anchors["npc_gourmand"] = cell_center(16, 3) + Vector3(-0.3, 0, 0.4)
	anchors["npc_refusemancer"] = cell_center(-3, 2) + Vector3(0.3, 0, -0.3)
	anchors["npc_necrocrat"] = cell_center(-3, 11) + Vector3(0.3, 0, 0.3)
	# Brief 16: the giant chest (Shiro Swindle's original trap) sits at the tip of a lonely peninsula in the south-east, in the middle of nowhere,
	# far from every building and NPC; the old lever that seals the vault stays near the Secluded Grove.
	var chest_pos: Vector3 = cell_center(GIANT_CHEST_CELL.x, GIANT_CHEST_CELL.y) + Vector3(0.1, 0, 0.0)
	harbor_chest_node = GiantChestEvent.make_chest(root, chest_pos, 200.0)
	obstacles.append(Vector3(chest_pos.x, chest_pos.z, 0.5))
	anchors["chest"] = chest_pos + Vector3(0.0, 0, 1.5)
	# Nov 3-4, Part A4: the chest opens from the back too (the same chest, once) - players walk round it on the peninsula.
	anchors["chest_back"] = chest_pos + Vector3(0.0, 0, -1.5)
	anchors["chest_centre"] = chest_pos
	# Brief 16: the old vault's lever now sits far from it (the south-west of the long southern strip), where only an explorer finds it.
	var lever_pos: Vector3 = cell_center(LEVER_CELL.x, LEVER_CELL.y) + Vector3(0.3, 0, 0.2)
	# Crosspath pass, Part B: a lever in a stone block (the old KayKit ladder stood in for it).
	# Import Nov 8 (Batch 13): the painted lever (LEVER-LOCKED / -OPEN, a brass badge: no Path) when imported.
	# Dec 9 night (Part A9): one model is built, not two. The stone lever was built first and then dropped for the painted one without
	# being freed: a stray 3D model (mesh, four materials) alive until the game closed, which is what ended the process abnormally
	# when quitting from Crosspath.
	var lever_model: Node3D = null
	if hub_land and LeverKit.has_art():
		lever_model = LeverKit.build(LeverKit.NEUTRAL_BADGE)
		LeverKit.set_pulled(lever_model, Session.flag(&"vault_lever_pulled"))
	else:
		lever_model = HubRelics.lever() if hub_land else ModelKit.prop("ladder")
	old_lever_node = ModelKit.place(root, lever_model, lever_pos, 0.0 if LeverKit.is_painted(lever_model) else 90.0, 1.0)
	obstacles.append(Vector3(lever_pos.x, lever_pos.z, 0.2))
	anchors["lever"] = lever_pos + Vector3(0.4, 0, 0.2)
	# Brief 16: the Four-Seal Vault - a door in the south face of the mountain at FOUR_SEAL_CELL, reached from the open ground south of it.
	var vault4_mountain: Vector3 = cell_center(FOUR_SEAL_CELL.x, FOUR_SEAL_CELL.y)
	anchors["vault4_mouth"] = vault4_mountain + Vector3(0, 0, 1.5)
	anchors["vault4"] = (anchors["vault4_mouth"] as Vector3) + Vector3(0, 0, 1.4)
	# Fable Nov 16b (Part 4): the vault is a cellar door in a grassy bank (FourSealVault): its stone face, the bank behind it and the
	# hedges beside it are solid; the stepping stones in front are the way in.
	for circle: Vector3 in FourSealVault.SOLID:
		obstacles.append(Vector3(vault4_mountain.x + circle.x, vault4_mountain.z + 1.5 + circle.y, circle.z))
	_build_hidden_chests()
	_build_well_key_chest()
	expansion = TownExpansion.build(root, self)
	_build_dev_shrine()
	_build_graveyard()


## The town's centre (`TownLayout`): every shop, civic building and the arena, with the anchors the scene and the tests use.
func _build_centre() -> void:
	anchors["plaza"] = TownLayout.PLAZA
	anchors["spawn"] = TownLayout.SPAWN
	for shop: TownLayout.Shop in TownLayout.shops():
		_place_shop(shop)
	_build_alley()
	# Grand Clashatorium: a colosseum at the end of Champions' Road, its gate facing north onto the avenue. Oct 16: in the hub the Arena went
	# underground (The Undercroft): an abandoned cottage with a cellar hatch stands there instead.
	var arena_center: Vector3 = TownLayout.ARENA_CENTER
	if hub_land:
		undercroft = UndercroftHouse.build(root, self, arena_center, Session.arena_unlocked())
		anchors["arena"] = undercroft.hatch_spot
		anchors["arena_gate"] = undercroft.hatch_spot
		anchors["npc_arena"] = undercroft.hatch_spot + Vector3(1.4, 0, -0.3)
		return
	ArenaBuilding.build(root, arena_center)
	var arena_radius: float = ArenaBuilding.world_radius()
	obstacles.append(Vector3(arena_center.x, arena_center.z, arena_radius + 0.15))
	anchors["arena"] = arena_center + Vector3(0, 0, -(arena_radius + 0.95))
	anchors["arena_gate"] = arena_center + Vector3(0, 0, -(arena_radius + 0.2))
	anchors["npc_arena"] = arena_center + Vector3(1.8, 0, -(arena_radius + 0.9))


## Crosspath pass, Part C: the Secret Dealer's alley off the square's north-east corner (`TownLayout.ALLEY`): a narrow lane of trodden dirt between
## Fenwick's shop and the north-east house, darker than the square (soft shade pools on the ground, no street lamp), a crate counter at the far end where
## the dealer stands once the giant chest has been opened, one small lantern under the eaves at the mouth and a stack of crates beside it as the hint.
func _build_alley() -> void:
	var alley: Rect2 = TownLayout.ALLEY
	var x: float = alley.get_center().x
	for index: int in range(3):
		var z: float = alley.end.y - 1.2 - float(index) * 2.2
		PathTool.patch(root, Vector3(x, 0.0, z), 1.5, "dirt", float(index) * 40.0, 70 + index)
		add_ao_blob(Vector3(x, 0.0, z), 1.7, 0.5, 0.3)
	# the dealer's counter: two crates and a sack against the far end
	var counter_z: float = alley.position.y + 1.0
	for item: Array in [["crate", Vector3(x - 0.62, 0, counter_z), 8.0], ["crate_small", Vector3(x + 0.55, 0, counter_z + 0.1), -12.0], ["sack", Vector3(x + 0.85, 0, counter_z + 0.75), 30.0]]:
		var prop: Node3D = PropKit.make(str(item[0]), 3.2, 5)
		ModelKit.place(root, prop, item[1] as Vector3, float(item[2]), 1.0)
		obstacles.append(Vector3((item[1] as Vector3).x, (item[1] as Vector3).z, 0.42))
	# the hint: a stack of crates and a barrel on the corner by the mouth, and one lantern hanging under the north-east house's eave
	# Fable big pass Nov 23: on Fenwick's corner (the west side of the mouth): the east side is the way to the Shuffle House now
	var mouth: Vector3 = Vector3(alley.position.x - 0.45, 0.0, alley.end.y + 1.0)
	for item: Array in [["crate", mouth, 15.0], ["crate_small", mouth + Vector3(0.05, 0.86, 0.0), -20.0], ["barrel", mouth + Vector3(0.1, 0, 1.1), 0.0]]:
		var prop: Node3D = PropKit.make(str(item[0]), 3.2, 9)
		ModelKit.place(root, prop, item[1] as Vector3, float(item[2]), 1.0)
	obstacles.append(Vector3(mouth.x, mouth.z, 0.5))
	obstacles.append(Vector3(mouth.x + 0.1, mouth.z + 1.1, 0.42))
	var lantern: Node3D = PropKit.hanging_lantern()
	ModelKit.place(root, lantern, Vector3(alley.position.x + 0.35, 2.55, alley.end.y - 0.6), 0.0, 0.85)  # under Fenwick's eave (the north-east house is gone)
	add_glow(Vector3(alley.position.x + 0.4, 0.0, alley.end.y - 0.8), 1.6, Color("ffb45a"), 0.12)
	add_glow(Vector3(x, 0.0, counter_z + 1.4), 1.3, Color("ffb45a"), 0.06)


func _shop_for(key: String) -> TownLayout.Shop:
	for shop: TownLayout.Shop in TownLayout.shops():
		if shop.key == key:
			return shop
	return null


func _place_shop(shop: TownLayout.Shop) -> void:
	var front: Vector3 = shop.front()
	var right: Vector3 = shop.right()
	var extent: float = shop.front_extent()
	var base: Vector3 = shop.center + right * shop.door_offset
	match shop.kind:
		"building":
			_building(shop.model, shop.center, shop.yaw, shop.scale_value, shop.radius)
		"kit":
			kit_buildings[shop.key if shop.key != "" else "row_%d" % kit_buildings.size()] = TownKit.place_building(root, self, shop)
		"bare":
			if shop.key == "deck":
				TownCardStall.build(root, shop.center, shop.yaw, obstacles)
				add_glow(shop.door_spot(), 1.4, Color("ffb45a"), 0.08)
			if shop.key == TownShuffleHouse.KEY:
				TownShuffleHouse.build(root, obstacles)  # Fable big pass Nov 23
				# Fable Nov 24 (Part 1): the round house's weight on the grass (the same soft skirt every kit building has)
				add_ao_footprint(shop.center + Vector3(0.0, 0.0, TownShuffleHouse.FRONT_Z - TownShuffleHouse.DEPTH * 0.5), Vector2(TownShuffleHouse.WIDTH + 0.5, TownShuffleHouse.DEPTH + 0.5), 0.0, 0.5, 1.5)  # Nov 25: the box of the 3D house
				add_glow(shop.door_spot(), 1.8, Color("ffc56a"), 0.1)
			if shop.key == "well":
				var well_cluster: Node3D = PropClusters.make("well_corner")
				root.add_child(well_cluster)
				well_cluster.position = shop.center
				for circle: Variant in well_cluster.get_meta("circles") as Array:
					obstacles.append(Vector3(shop.center.x + (circle as Vector3).x, shop.center.z + (circle as Vector3).y, (circle as Vector3).z))
	if shop.key.is_empty():
		return
	var spot: Vector3 = shop.door_spot()
	anchors[shop.key] = spot
	match shop.key:
		"rift_station":
			anchors["rift_station"] = shop.center
			anchors["npc_rift_station"] = shop.center + Vector3(-2.0, 0.0, 0.9)
		TownShuffleHouse.KEY:
			anchors["npc_shuffle_house"] = TownShuffleHouse.host_spot()
		"tailor":
			anchors["npc_tailor"] = base + front * (shop.npc_offset() - 0.15) + right * 0.8
			anchors["tailor_mannequin"] = base + front * (shop.npc_offset() - 0.1) - right * 1.2  # Fixes Oct 26: off the window wall (was -0.35)
		"alchemist":
			anchors["npc_alchemist"] = base + front * (extent + 0.9) + right * 1.5
			anchors["alchemist_door"] = base + front * (extent + 0.05)
		"gate":
			anchors["npc_gate"] = base + front * (shop.npc_offset() - 0.1) + right * 1.9
			# Overnight Nov 19 (Part 8.2): the Forgotten Cave comes out at a brush-covered mouth on the north edge (the hut is a plain house).
			anchors["cave"] = TownCaveMouth.SPOT
			TownCaveMouth.build(root, obstacles)
		"elder_home":
			anchors["npc_elder"] = base + front * (shop.npc_offset() + 0.15)
			anchors["npc_well"] = anchors["npc_elder"]
		"well":
			anchors["well"] = shop.center + front * 0.9
		"hidden_vendor", "vault", "church", "deck", "codex", "storeroom":
			pass
		_:
			anchors["npc_%s" % shop.key] = base + front * shop.npc_offset()


## New brief (third), Part E: a debug-only "Dev Shrine" at the very bottom (south) edge of the
## town map, Beefcake Flats row - each interaction grants one level via the real level-up flow.
## Gated by DevTools.shrine_enabled() here, at the builder level, so it does not exist as a 3D
## object at all (not just an unreachable interaction) once DevTools says no - see D88 for why
## that matters for an exported release build specifically.
func _build_dev_shrine() -> void:
	if not DevTools.shrine_enabled():
		return
	var pos: Vector3 = cell_center(13, 14)
	if hub_land:
		# Crosspath pass, Part D: a kit-stone plinth with a glowing crystal (the KayKit tower was a toy in the hub)
		ModelKit.place(root, HubRelics.dev_shrine(), pos, 0.0, 1.0)
		obstacles.append(Vector3(pos.x, pos.z, 0.7))
	else:
		_building("tower_B", pos, 0.0, 1.1, 0.85)
	# Row 14 is the map's southmost data row (open water beyond it) - approach from the north,
	# the walkable side, not south like most buildings default to.
	anchors["dev_shrine"] = pos + Vector3(0, 0, -1.05)


## Fourth brief, Part F: the Graveyard - a small, atmospheric pocket carved into Grave Hollow
## (fog, dead trees, makeshift grave markers, same asset family - no dedicated tombstone/coffin
## model exists in either approved pack, see docs/design/open_questions.md), built around The
## Restless Cairn (the "ominous object" that starts the scripted battle). Placed in the
## already-proven-safe Grave Hollow district (D67), at cells clear of the district's existing
## chest/NPC/portal anchors. Fog is TownScene's job (a particle effect), not the builder's - same
## split as the corrupted NPCs' corruption particles.
const GRAVEYARD_CENTER_CELL: Vector2i = Vector2i(-3, 10)


func _build_graveyard() -> void:
	var center: Vector3 = cell_center(GRAVEYARD_CENTER_CELL.x, GRAVEYARD_CENTER_CELL.y)
	if hub_land:
		_build_kit_graveyard(center)
		return
	var cairn: Node3D = Node3D.new()
	cairn.name = "RestlessCairn"
	# First tint pass (0.35, 0.35, 0.38) still read as a plain yellowish rock at a real distance,
	# not "dark, ominous stone" - screenshotted before deciding, not guessed (same discipline as
	# D61/D69). Multiplicative tint can't shift the model's own warm hue, only darken it, so this
	# leans much darker to actually win against the base texture, closer in spirit to D69's
	# "lightened+boosted" fix for the opposite problem (there, too pale; here, too bright).
	var base: Node3D = ModelKit.nature("rock_single_E")
	ModelKit.tint(base, Color(0.12, 0.11, 0.13))
	cairn.add_child(base)
	var top: Node3D = ModelKit.nature("rock_single_D")
	ModelKit.tint(top, Color(0.09, 0.08, 0.1))
	top.position = Vector3(0.05, 0.35, -0.05)
	top.scale = Vector3.ONE * 0.7
	cairn.add_child(top)
	ModelKit.place(root, cairn, center, _rng.randf() * 360.0, 1.15)
	obstacles.append(Vector3(center.x, center.z, 0.45))
	anchors["graveyard_cairn"] = center + Vector3(0.0, 0, 1.1)
	# Grave markers: no dedicated tombstone model exists in either approved pack, so plain rocks
	# stand in for them (an honest reuse, same spirit as the equipment vendor's blacksmith
	# building or Bertram Beetsworth's Knight model) - tinted a flatter grey so they read as worked
	# stone rather than wayside boulders.
	# Kept inside roughly one cell's own footprint (HexGrid.WIDTH is 2.0, ROW_SPACING ~1.73), and
	# entirely on the north/east/west sides (z <= -0.3, or |z| small with large |x|) - the south
	# corridor (positive z, small |x|) leading to the interact anchor above must stay clear, or
	## the approach (real player or the crude WASD test bot) gets blocked.
	var marker_offsets: Array[Vector3] = [
		Vector3(-0.9, 0, -0.3), Vector3(0.9, 0, -0.3), Vector3(-0.6, 0, -0.95),
		Vector3(0.6, 0, -0.95), Vector3(0.0, 0, -1.25),
	]
	var marker_models: Array[String] = ["rock_single_A", "rock_single_B", "rock_single_C"]
	for offset: Vector3 in marker_offsets:
		var marker: Node3D = ModelKit.nature(marker_models[_rng.randi() % marker_models.size()])
		ModelKit.tint(marker, Color(0.5, 0.5, 0.52))
		var pos: Vector3 = center + offset
		ModelKit.place(root, marker, pos, _rng.randf() * 360.0, 0.9)
		obstacles.append(Vector3(pos.x, pos.z, 0.3))
	# Dead trees: the pack's own bare/leafless "_cut" tree variant, no new asset needed - kept to
	# the east/west sides, clear of the south approach corridor.
	for offset: Vector3 in [Vector3(-1.15, 0, 0.05), Vector3(1.15, 0, 0.05)]:
		var pos: Vector3 = center + offset
		ModelKit.place(root, ModelKit.nature("tree_single_A_cut"), pos, _rng.randf() * 360.0, 1.2)
		obstacles.append(Vector3(pos.x, pos.z, 0.35))



## Crosspath pass, Part B: the same graveyard (same spots, same solid circles, the south approach to the cairn kept clear) from kit stone: the cairn a
## dark stack of fieldstones, the markers worn headstones in two short rows behind it, the dead trees twisted painted ones.
func _build_kit_graveyard(center: Vector3) -> void:
	var cairn: Node3D = HubRelics.cairn()
	ModelKit.place(root, cairn, center, 20.0, 1.0)
	obstacles.append(Vector3(center.x, center.z, 0.45))
	anchors["graveyard_cairn"] = center + Vector3(0.0, 0, 1.1)
	var marker_offsets: Array[Vector3] = [
		Vector3(-0.9, 0, -0.3), Vector3(0.9, 0, -0.3), Vector3(-0.6, 0, -0.95),
		Vector3(0.6, 0, -0.95), Vector3(0.0, 0, -1.25),
	]
	for index: int in range(marker_offsets.size()):
		var pos: Vector3 = center + marker_offsets[index] * 1.25
		ModelKit.place(root, HubRelics.headstone(index), pos, float(index * 7 % 11) - 5.0, 1.0)
		obstacles.append(Vector3(pos.x, pos.z, 0.3))
	for offset: Vector3 in [Vector3(-1.6, 0, 0.05), Vector3(1.6, 0, 0.05)]:
		var pos: Vector3 = center + offset
		_tree_entries.append({"kind": "dump_twisted", "pos": pos, "scale": 0.7, "near": false})
		obstacles.append(Vector3(pos.x, pos.z, 0.35))


## New brief, Part D: 5 hidden chests, scaled to 1/4 of the D38 chest above (0.9 -> 0.225) and
## tucked into real alcoves across the (now bigger) town - among trees, in a back alley, in a
## misty hollow, on a quiet overlook, in a stand of trees off the Beefcake Flats - not clustered in
## one district. No marker, glow or name plate (see TownScene._build_hidden_chests/_process - a
## separate, quieter system from the regular Spot the D38 chest above uses, which does have a
## marker): the only tell is the standard interact prompt, and only once the player is genuinely
## close. Exact locations and contents are also written to docs/design/secrets.md (a spoiler
## file) - see D67 (also D67 for why none of the 5 sit in the original 10x15 core: a real, still-
## unexplained rendering bug specific to that area, not a design choice - avoided rather than
## shipped).
## Fourth brief, Part E: 2 more hidden chests (equipment this time - see docs/design/secrets.md),
## same rules as the 5 above - one more in an already-proven-safe district (D67) rather than a
## new one, at a cell well clear of every existing anchor/chest in that district.
const HIDDEN_CHEST_CELLS: Dictionary = {
	"beefcake_flats": Vector2i(9, 12), "west_woods": Vector2i(-4, 5), "harbor_dock": Vector2i(17, 6),
	"grave_hollow": Vector2i(-4, 12), "uplands": Vector2i(8, -2),
	"uplands_ridge": Vector2i(11, -3), "harbor_dock_back": Vector2i(16, 2),
	# Polish round: 4 hard-to-find chests out on the shores and ridges (see docs/design/secrets.md).
	"clashatorium_west": Vector2i(0, 20), "harbor_pier": Vector2i(20, 0),
	"southeast_shore": Vector2i(14, 17), "northeast_ridge": Vector2i(14, -5),
}
const HIDDEN_CHEST_OFFSETS: Dictionary = {
	"west_woods": Vector3(0.35, 0, -0.25), "harbor_dock": Vector3(1.4, 0, 1.7),
	"grave_hollow": Vector3(0.3, 0, 0.3), "uplands": Vector3(-0.25, 0, -0.35),
	"beefcake_flats": Vector3(0.3, 0, -0.3),
	"uplands_ridge": Vector3(0.3, 0, 0.25), "harbor_dock_back": Vector3(-0.25, 0, 0.3),
	"clashatorium_west": Vector3(-1.8, 0, -0.55), "harbor_pier": Vector3(-1.8, 0, -0.6),
	"southeast_shore": Vector3(-1.2, 0, 0.6), "northeast_ridge": Vector3(1.8, 0, 0.6),
}


## id -> the chest's Node3D, so TownScene can play an open animation on the real model.
var hidden_chest_nodes: Dictionary = {}
## The Secluded Grove's big chest (the D38 one), so the scene can show it open once it has been looted.
var harbor_chest_node: Node3D
## Import Nov 8: the old lever by the Secluded Grove (the painted LeverKit lever, or the HubRelics block without the art), so the scene can show it pulled.
var old_lever_node: Node3D
## Polish round: label -> world position of every added cottage, shed, stall and well (TownExpansion).
var expansion: Dictionary = {}
## Vertical slice: the BuildingKit buildings of the centre (anchor key, or "row_n" for the fillers) and their warm lights, registered with the style rig by the scene.
var kit_buildings: Dictionary = {}
var kit_lights: Array[OmniLight3D] = []


## Fable Nov 21 (Part 1.5): the key of "The Door Under the Well" has a small chest of its own beside the Old Well (it lay in Shiro
## Swindle's prank chest, which cost 50 gold and started his questline). The offset is from the well's anchor: the hatch is on the other side.
## Fable big pass Nov 23 (the owner): further from the well - at 2.6 m the chest and the well shared one "E" (the well's reach is 1.7 m); 3.9 m now.
const WELL_KEY_CHEST_OFFSET: Vector3 = Vector3(2.2, 0.0, 3.2)
## Dec 8 (Part D1, the owner): the chest is on the OTHER side of Crosspath now, and Maren does not know where it is - the player looks for
## it. East of the square, on the open grass 2.4 m south of the Buffet road's paving and 31 m from the fountain (the well is 23 m west
## of it): in plain view from the road, behind nothing, 3.6 m from the nearest obstacle (`tools/dec08_chest_probe.gd`). The offset above
## is the old place, kept for the record.
const WELL_KEY_CHEST_SPOT: Vector3 = Vector3(56.0, 0.0, 17.5)
const WELL_KEY_CHEST_SCALE: float = ChestKit.SCALE * 1.25
var well_key_chest_node: Node3D


func _build_well_key_chest() -> void:
	if not anchors.has("well"):
		return
	var pos: Vector3 = WELL_KEY_CHEST_SPOT if hub_land else (anchors["well"] as Vector3) + WELL_KEY_CHEST_OFFSET
	well_key_chest_node = ModelKit.dungeon_prop("chest_gold")
	ModelKit.place(root, well_key_chest_node, pos, 200.0, WELL_KEY_CHEST_SCALE)
	obstacles.append(Vector3(pos.x, pos.z, ChestKit.FOOTPRINT * 1.25))
	anchors["well_key_chest"] = pos


func _build_hidden_chests() -> void:
	for id: String in HIDDEN_CHEST_CELLS.keys():
		var cell: Vector2i = HIDDEN_CHEST_CELLS[id] as Vector2i
		var offset: Vector3 = HIDDEN_CHEST_OFFSETS[id] as Vector3
		var pos: Vector3 = cell_center(cell.x, cell.y) + offset
		var chest: Node3D = ModelKit.dungeon_prop("chest_gold")
		ModelKit.place(root, chest, pos, _rng.randf() * 360.0, ChestKit.SCALE)
		obstacles.append(Vector3(pos.x, pos.z, ChestKit.FOOTPRINT))
		anchors["hidden_chest_%s" % id] = pos
		hidden_chest_nodes[id] = chest


## New brief, Part C: 5 entrances at the true edges of the map (a `tower_A` shape, tinted per-
## element like the hex grass tiles are, so each is visually distinct without new art) - one per
## element plus the final area, each a clearly readable gate at the edge of its own district
## (see the MAP legend above). Each leads to `ZonePlaceholderScene`, a reusable "coming soon"
## template (`Session.enter_zone_portal`); no real zone is built here. Locking (element entrances
## start locked until their corrupted NPC is defeated, Part E) is presentation state that lives in
## `TownScene`, not here - `TownBuilder` only places the structure and its anchor.
const PORTAL_CELLS: Dictionary = {
	"final": Vector2i(4, -7), "refusemancer": Vector2i(-6, 4), "gourmand": Vector2i(20, 4),
	"beefcake": Vector2i(7, 22), "necrocrat": Vector2i(-6, 11),
}


## Which way each passageway leads out of the map (a unit vector on the ground).
const PORTAL_OUT: Dictionary = {
	"final": Vector3(0, 0, -1), "refusemancer": Vector3(-1, 0, 0), "gourmand": Vector3(1, 0, 0),
	"beefcake": Vector3(0, 0, 1), "necrocrat": Vector3(-1, 0, 0),
}
## How far inside the passage mouth the hero's arrival anchor sits, and the radius at which walking in counts as taking the passage.
const PORTAL_ENTRY: float = 3.0
const PORTAL_TRIGGER: float = 0.9
## id -> the passage's root node (the scene dims the far glow of locked ones).
var passage_nodes: Dictionary = {}
## Overnight Oct 16: the town is part of one country (`HubLand`): no visual islands and bridges beyond the passages. The title backdrop keeps them.
var hub_land: bool = true
## The abandoned cottage over The Undercroft (hub only).
var undercroft: UndercroftHouse


func _build_zone_portals() -> void:
	for info: ZonePortals.Info in ZonePortals.all():
		var cell: Vector2i = PORTAL_CELLS.get(info.id, Vector2i.ZERO) as Vector2i
		var center: Vector3 = cell_center(cell.x, cell.y)
		var out: Vector3 = PORTAL_OUT.get(info.id, Vector3(0, 0, -1)) as Vector3
		var passage: Node3D = TownPassages.build(info.id, info.display_name, info.tint, false, hub_land and Gatekeepers.has(info.id), hub_land)
		ModelKit.place(root, passage, center, TownPassages.yaw_for(out), 1.0)
		passage_nodes[info.id] = passage
		if not hub_land:
			TownConnectors.build(root, info.id, center, out, _connector_plans[info.id] as Dictionary)
		var right: Vector3 = Vector3(-out.z, 0.0, out.x)
		for side: float in [-1.0, 1.0]:
			var post: Vector3 = center + right * side * (TownPassages.OPENING + 0.55)
			obstacles.append(Vector3(post.x, post.z, 0.55))
		anchors["portal_%s" % info.id] = center - out * PORTAL_ENTRY
		anchors["portal_%s_mouth" % info.id] = center
		if hub_land:
			# Oct 16: each gatekeeper stands at its obstacle, beside the road just in front of it; Brannoch keeps the imperial road.
			var keeper: Vector3 = center - out * 3.3 + right * 1.3
			if info.id == "gourmand":
				# Overnight Nov 7-8, Part 0 (critic CF #6): Fennel steps out of the orchard trees onto the open apron in front of the door.
				keeper = center - out * 4.6 + right * 0.2
			if Gatekeepers.has(info.id):
				anchors["npc_%s" % info.id] = keeper
			elif info.id == ZonePortals.FINAL_ID:
				# Overnight Nov 7-8, Part 1.8: Brannoch stands well back down the road, clear of the Capital travel trigger (its 3.4 m spot at the
				# road's entry), so talking to him can never start the journey.
				anchors["npc_gate"] = center - out * 7.5 + right * 3.2


func _prop(model: String, position: Vector3, yaw: float, model_scale: float, radius: float) -> void:
	ModelKit.place(root, ModelKit.prop(model), position, yaw, model_scale)
	if radius > 0.0:
		obstacles.append(Vector3(position.x, position.z, radius))


## True when a character may stand at `pos` (on a walkable cell and clear of obstacles).
func is_walkable(pos: Vector3, body_radius: float = StorybookScale.BODY_RADIUS) -> bool:
	if not is_floor_at(pos) or masked(pos):
		return false
	for obstacle: Vector3 in obstacles:
		var dx: float = pos.x - obstacle.x
		var dz: float = pos.z - obstacle.y
		var reach: float = obstacle.z + body_radius
		if dx * dx + dz * dz < reach * reach:
			return false
	return true


## Nov 3-4, Part A6: a building's walls are a row of obstacle circles, and a townsperson's sprite is wider than the hero's body, so NPC routes
## also keep clear of every kit building's rectangle (the square's shops and houses, the expansion sites) by `clearance` metres.
const NPC_CLEARANCE: float = 0.75
static var _building_rects: Array[TownLayout.Shop] = []


static func in_building(pos: Vector3, margin: float = 0.0) -> bool:
	if _building_rects.is_empty():
		for shop: TownLayout.Shop in TownLayout.shops():
			if shop.kind == "kit":
				_building_rects.append(shop)
		for shop: TownLayout.Shop in TownExpansion.shops():
			_building_rects.append(shop)
	for shop: TownLayout.Shop in _building_rects:
		if shop.covers(pos, margin):
			return true
	return false


## Where a townsperson may stand: walkable with a wider body than the hero's, and clear of every building's rectangle.
func npc_can_stand(pos: Vector3, clearance: float = NPC_CLEARANCE) -> bool:
	return is_walkable(pos, 0.45) and not in_building(pos, clearance)


## The town map's symbol under `pos` ("." outside the map: open land or water).
func map_char_at(pos: Vector3) -> String:
	var cell: Vector2i = HexGrid.world_to_cell(pos / SCALE)
	var row: int = cell.y + ROW_OFFSET
	var col: int = cell.x + COL_OFFSET
	if row < 0 or row >= MAP.size() or col < 0 or col >= MAP[0].length():
		return "."
	return MAP[row][col]


## Crosspath pass, Part D: in the hub the walkable country is TownBounds (the outline with its visible edges, minus the lake, plus the dock), not the old
## hex map; the title backdrop keeps the hex map.
func is_floor_at(pos: Vector3) -> bool:
	if hub_land:
		return TownBounds.contains(pos) and not TownBounds.in_lake(pos)
	return walkable.has(HexGrid.world_to_cell(pos / SCALE))


## Footsteps: cobbles on the paved streets and the plaza, grass everywhere else.
func surface_at(pos: Vector3) -> StringName:
	return &"cobble" if TownLayout.is_paved(pos, 0.2) else &"grass"


func map_bounds() -> Rect2:
	if hub_land:
		return TownBounds.rect().grow(1.0)
	var rect: Rect2 = HexGrid.bounds_of(walkable.keys())
	return Rect2(rect.position * SCALE, rect.size * SCALE)


## True when `pos` is within `radius` of a hidden chest, the giant chest, the lever, the Four-Seal Vault mouth, the graveyard cairn or a zone passage mouth.
func _near_special(pos: Vector3, radius: float) -> bool:
	if _special_points.is_empty():
		for id: String in HIDDEN_CHEST_CELLS.keys():
			var cell: Vector2i = HIDDEN_CHEST_CELLS[id] as Vector2i
			_special_points.append(cell_center(cell.x, cell.y) + (HIDDEN_CHEST_OFFSETS[id] as Vector3))
		_special_points.append(cell_center(GIANT_CHEST_CELL.x, GIANT_CHEST_CELL.y))
		_special_points.append(WELL_KEY_CHEST_SPOT)  # Dec 8: no tree on the well key's chest
		_special_points.append(cell_center(LEVER_CELL.x, LEVER_CELL.y))
		_special_points.append(cell_center(FOUR_SEAL_CELL.x, FOUR_SEAL_CELL.y))
		_special_points.append(cell_center(GRAVEYARD_CENTER_CELL.x, GRAVEYARD_CENTER_CELL.y))
		for zone_id: String in PORTAL_CELLS.keys():
			var portal: Vector2i = PORTAL_CELLS[zone_id] as Vector2i
			_special_points.append(cell_center(portal.x, portal.y))
	for point: Vector3 in _special_points:
		if Vector2(pos.x - point.x, pos.z - point.z).length() < radius:
			return true
	return false


var _special_points: Array[Vector3] = []
var _outskirt_rows: Array[TownLayout.Shop] = []


## Crosspath pass: where no tree of the old map may stand in the hub (buildings, streets, the square, the alley, the loop lane, the lake, outside the walkable country).
func _keeps_clear(pos: Vector3) -> bool:
	if hub_land and HubObstacles.in_dump_approach(pos):
		return true  # Fable Nov 16c (Part 2): no tree on the approach to the Dump's travel spot
	if TownLayout.is_paved(pos, 0.8) or TownLayout.in_footprint(pos, 1.0) or _in_outskirt(pos, 1.0):
		return true
	if hub_land and TownShuffleHouse.in_forecourt(pos):
		return true  # Fable Nov 24 (Part 1): the Shuffle House's lawn stays open, so the house is seen from the square and the path
	if TownLayout.ALLEY.grow(1.2).has_point(Vector2(pos.x, pos.z)) or not TownBounds.contains(pos) or TownBounds.in_lake(pos):
		return true
	return TownBounds.lane_distance(pos) < TownBounds.LANE_WIDTH * 0.5 + 0.8


func _in_outskirt(pos: Vector3, margin: float) -> bool:
	if _outskirt_rows.is_empty():
		_outskirt_rows = TownExpansion.shops()
	for shop: TownLayout.Shop in _outskirt_rows:
		if shop.covers(pos, margin):
			return true
	return false


## Painted trees, batched: every tree of a kind (near the square with shadows, far without) is one MultiMesh.
var _tree_entries: Array[Dictionary] = []


func _build_tree_fields() -> void:
	var groups: Dictionary = {}
	for entry: Dictionary in _tree_entries:
		var key: String = "%s|%s" % [str(entry["kind"]), str(entry["near"])]
		if not groups.has(key):
			groups[key] = [] as Array[Dictionary]
		(groups[key] as Array[Dictionary]).append(entry)
	for key: String in groups.keys():
		var parts: PackedStringArray = key.split("|")
		KitFoliage.tree_field(root, parts[0], groups[key] as Array[Dictionary], parts[1] == "true")
	_tree_entries.clear()


# ---- batched ground pools (KitPools): AO skirts under buildings and props, warm light pools -------------------------------------


var ao_pools: Array[Dictionary] = []
var glow_pools: Array[Dictionary] = []


func add_ao_footprint(center: Vector3, size: Vector2, yaw_degrees: float, strength: float = 0.42, margin: float = 1.1) -> void:
	ao_pools.append({"pos": center, "size": size, "yaw": yaw_degrees, "strength": strength, "margin": margin})


func add_ao_blob(pos: Vector3, radius: float, strength: float = 0.3, margin: float = 0.4) -> void:
	ao_pools.append({"pos": pos, "radius": radius, "strength": strength, "margin": margin})


func add_glow(pos: Vector3, radius: float, color: Color, strength: float) -> void:
	glow_pools.append({"pos": pos, "radius": radius, "color": color, "strength": strength})
