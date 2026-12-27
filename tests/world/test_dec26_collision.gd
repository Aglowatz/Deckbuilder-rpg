extends GutTest
## Dec 26, Part B: the barriers match what you see. The collision probe's rules (what counts as solid, how a penetration and an
## invisible wall are found), the baked solid masks every area asks first, and the Gainlands cliff by Brock and the squat racks.


## A flat square of ground 20 x 20 m with whatever obstacle circles the test gives it.
class FlatArea:
	extends WalkableArea
	var circles: Array[Vector3] = []

	func is_walkable(pos: Vector3, body_radius: float = StorybookScale.BODY_RADIUS) -> bool:
		if not is_floor_at(pos) or masked(pos):
			return false
		for circle: Vector3 in circles:
			if Vector2(pos.x - circle.x, pos.z - circle.y).length() < circle.z + body_radius:
				return false
		return true

	func is_floor_at(pos: Vector3) -> bool:
		return pos.x >= 0.0 and pos.z >= 0.0 and pos.x <= 20.0 and pos.z <= 20.0

	func map_bounds() -> Rect2:
		return Rect2(0.0, 0.0, 20.0, 20.0)


func _box(parent: Node3D, name: String, at: Vector3, size: Vector3) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = StandardMaterial3D.new()
	parent.add_child(node)
	node.position = at
	return node


func _scene() -> Node3D:
	var scene: Node3D = Node3D.new()
	add_child_autofree(scene)
	return scene


func after_each() -> void:
	SolidMask.enabled = true


func test_a_wall_the_hero_can_walk_into_is_a_penetration() -> void:
	var scene: Node3D = _scene()
	_box(scene, "Wall", Vector3(10.0, 1.0, 10.0), Vector3(4.0, 2.0, 1.0))
	var area: FlatArea = FlatArea.new()
	var result: Dictionary = CollisionProbe.check(scene, area, Vector3(2.0, 0.0, 2.0))
	var found: Array = result["penetrations"] as Array
	assert_eq(found.size(), 1, "one wall with no collision: one finding")
	var at: Vector3 = (found[0] as Dictionary)["at"] as Vector3
	assert_lt(Vector2(at.x - 10.0, at.z - 10.0).length(), 2.6, "it is at the wall")
	assert_gt(int((found[0] as Dictionary)["behind"]), 0, "the inside of the wall counts with it")
	assert_string_contains(str((found[0] as Dictionary)["what"]), "Wall")


func test_a_wall_with_collision_a_body_away_is_clean() -> void:
	var scene: Node3D = _scene()
	_box(scene, "Pillar", Vector3(10.0, 1.0, 10.0), Vector3(1.0, 2.0, 1.0))
	var area: FlatArea = FlatArea.new()
	area.circles.append(Vector3(10.0, 10.0, 0.72))  # the box's corners are 0.71 m out
	var result: Dictionary = CollisionProbe.check(scene, area, Vector3(2.0, 0.0, 2.0))
	assert_eq((result["penetrations"] as Array).size(), 0)
	assert_eq((result["invisible"] as Array).size(), 0, "the pillar explains the blocked ground")


func test_low_things_things_overhead_and_soft_things_do_not_stop_the_hero() -> void:
	var scene: Node3D = _scene()
	_box(scene, "Kerb", Vector3(5.0, 0.15, 5.0), Vector3(3.0, 0.3, 0.4))  # ankle high
	_box(scene, "Lintel", Vector3(10.0, 2.4, 5.0), Vector3(3.0, 0.5, 0.4))  # over the head
	_box(scene, "GrassClump", Vector3(15.0, 0.5, 5.0), Vector3(1.0, 1.0, 1.0))  # soft by its name
	var marked: MeshInstance3D = _box(scene, "Thing", Vector3(15.0, 0.5, 15.0), Vector3(1.0, 1.0, 1.0))
	marked.set_meta(&"walk_through", true)
	var glass: MeshInstance3D = _box(scene, "Pane", Vector3(5.0, 1.0, 15.0), Vector3(2.0, 2.0, 0.1))
	var see_through: StandardMaterial3D = StandardMaterial3D.new()
	see_through.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	see_through.albedo_color = Color(1, 1, 1, 0.3)
	glass.material_override = see_through
	var result: Dictionary = CollisionProbe.check(scene, FlatArea.new(), Vector3(2.0, 0.0, 2.0))
	assert_eq((result["penetrations"] as Array).size(), 0)


func test_blocked_open_ground_with_nothing_drawn_is_an_invisible_wall() -> void:
	var scene: Node3D = _scene()
	var area: FlatArea = FlatArea.new()
	area.circles.append(Vector3(10.0, 10.0, 1.2))  # a blocker with no mesh
	var result: Dictionary = CollisionProbe.check(scene, area, Vector3(2.0, 0.0, 2.0))
	var found: Array = result["invisible"] as Array
	assert_eq(found.size(), 1)
	var at: Vector3 = (found[0] as Dictionary)["at"] as Vector3
	assert_lt(Vector2(at.x - 10.0, at.z - 10.0).length(), 1.6)
	# the same blocker under a roof is the inside of something, not open ground
	_box(scene, "Roof", Vector3(10.0, 3.0, 10.0), Vector3(4.0, 0.2, 4.0))
	result = CollisionProbe.check(scene, area, Vector3(2.0, 0.0, 2.0))
	assert_eq((result["invisible"] as Array).size(), 0)


func test_the_mask_stops_the_hero_a_body_short_and_only_in_its_state() -> void:
	var mask: SolidMask = SolidMask.empty(Rect2(0.0, 0.0, 20.0, 20.0))
	mask.set_cell(mask.cell_of(10.05, 10.05))
	assert_true(mask.blocks(Vector3(10.05, 0.0, 10.05)))
	assert_false(mask.blocks(Vector3(10.25, 0.0, 10.05)), "one cell is 10 cm")
	assert_false(mask.blocks(Vector3(-5.0, 0.0, 400.0)), "nothing outside the grid")
	assert_eq(mask.count(), 1)
	mask.bits_freed = PackedByteArray()
	mask.bits_freed.resize(mask.bits.size())
	var index: int = mask.cell_of(4.05, 4.05).y * mask.width + mask.cell_of(4.05, 4.05).x
	mask.bits_freed[index >> 3] = 1 << (index & 7)
	assert_false(mask.blocks(Vector3(4.05, 0.0, 4.05), false), "what stands there only once the area is freed")
	assert_true(mask.blocks(Vector3(4.05, 0.0, 4.05), true))
	var area: FlatArea = FlatArea.new()
	area.solid_mask = mask
	assert_true(area.is_walkable(Vector3(10.05, 0.0, 10.05)), "not while the area builds: its dressing asks the builder itself")
	SolidMask.go_live(null)
	area.solid_live = true  # what SceneManager's reveal does (SolidMask.go_live)
	assert_false(area.is_walkable(Vector3(10.05, 0.0, 10.05)))
	# a hero who starts inside the rim (an old save beside a wall, a teleport) is never trapped: he walks out
	var from: Vector3 = Vector3(10.05, 0.0, 10.05)
	var step: Vector3 = Vector3(0.12, 0.0, 0.0)
	assert_eq(TownPlayer.slide_step(from, step, func(at: Vector3) -> bool: return area.is_walkable(at)), step)
	assert_true(area.is_walkable(from + step * 2.0))
	SolidMask.enabled = false
	assert_true(area.is_walkable(Vector3(10.05, 0.0, 10.05)), "the probe can measure the bare builder")


func test_every_area_has_a_baked_mask() -> void:
	for area_id: String in CollisionProbe.AREAS:
		var mask: SolidMask = SolidMask.for_area(area_id)
		assert_not_null(mask, "data/collision/%s.res" % area_id)
		if mask == null:
			continue
		assert_gt(mask.count(), 0, "%s blocks something" % area_id)
		assert_eq(mask.bits.size(), (mask.width * mask.height + 7) / 8)
		assert_lt((mask.info.get("opened", []) as Array).size(), 20, "%s: few passages needed opening" % area_id)


func test_the_bake_keeps_a_passage_open() -> void:
	# two rooms joined by a doorway one cell wide, the doorway masked: the room beyond must stay reachable, however small it is
	var grid: SolidMask = SolidMask.empty(Rect2(0.0, 0.0, 20.0, 12.0))
	var w: int = grid.width
	var h: int = grid.height
	var legit: PackedByteArray = PackedByteArray()
	legit.resize(w * h)
	var mask: PackedByteArray = PackedByteArray()
	mask.resize(w * h)
	for z: int in range(1, h - 1):
		for x: int in range(1, 112):
			if x != 100 or z == 60:
				legit[z * w + x] = 1  # the far room is 11 cells wide: about 13 m2, far under the old 40 m2 rule
	mask[60 * w + 100] = 1
	var opened: Array = CollisionProbe._open_pinches(grid, legit, mask, 20 * w + 20)
	assert_eq(opened.size(), 1)
	assert_eq(mask[60 * w + 100], 0, "the doorway is walkable again")
	# ground reached only through something solid (the inside of a rock) is not in `legit`: the mask stays shut round it
	var rock: PackedByteArray = PackedByteArray()
	rock.resize(w * h)
	var shut: PackedByteArray = PackedByteArray()
	shut.resize(w * h)
	for z: int in range(1, h - 1):
		for x: int in range(1, 100):
			rock[z * w + x] = 1
	for z: int in range(1, h - 1):
		shut[z * w + 99] = 1
	assert_eq(CollisionProbe._open_pinches(grid, rock, shut, 20 * w + 20).size(), 0)
	assert_eq(shut[60 * w + 99], 1)


func test_a_legless_slab_in_the_air_is_found_and_the_lecture_log_has_none() -> void:
	var scene: Node3D = _scene()
	var board: MeshInstance3D = _box(scene, "Board", Vector3(5.0, 1.9, 5.0), Vector3(1.4, 0.9, 0.12))
	board.material_override = null
	(board.mesh as BoxMesh).material = StandardMaterial3D.new()
	var ground: Callable = func(_at: Vector3) -> float: return 0.0
	assert_eq(CollisionProbe.floating_slabs(scene, ground).size(), 1, "the old chalkboard: a plain slab with nothing under it")
	_box(scene, "Post", Vector3(5.0, 0.8, 5.0), Vector3(0.1, 1.6, 0.1))
	assert_eq(CollisionProbe.floating_slabs(scene, ground).size(), 0, "on a post it is a sign")
	var log: Node3D = GainlandsProps.lecture_log()
	add_child_autofree(log)
	assert_eq(CollisionProbe.floating_slabs(log, ground).size(), 0, "Professor Pump's lecture log")
	for child: Node in log.get_children():
		var mesh: MeshInstance3D = child as MeshInstance3D
		if mesh != null and mesh.mesh is BoxMesh:
			assert_lt(mesh.position.y, 1.5, "nothing hangs in the air over the log")


func test_the_cliff_beside_brock_stops_the_hero() -> void:
	var builder: GainlandsBuilder = GainlandsBuilder.new()
	builder.layout.build()
	builder._index_obstacles()
	var outline: PackedVector2Array = GainlandsBuilder.cave_cliff_outline()
	# every 20 cm inside the rock: the layout's own rectangle let the hero stand in its south-east bulge (beside Brock and the racks)
	var inside: Array[Vector3] = []
	for xi: int in range(0, 160):
		for zi: int in range(0, 120):
			var place: Vector2 = Vector2(0.1 + float(xi) * 0.2, 0.1 + float(zi) * 0.2)
			if Geometry2D.is_point_in_polygon(place, outline):
				inside.append(Vector3(place.x, 0.0, place.y))
	var open_before: int = 0
	for place: Vector3 in inside:
		if builder.is_walkable(place):
			open_before += 1
	assert_gt(open_before, 20, "the old barrier left ground inside the rock open (%d places)" % open_before)
	builder.add_polygon_blocker(outline)  # what _build_land does with the rock's outline
	var open_after: int = 0
	for place: Vector3 in inside:
		if builder.is_walkable(place):
			open_after += 1
	assert_eq(open_after, 0, "the rock's own outline stops the hero")
	# the ground around is still open: the yard in front of the cave, and a step from Brock
	var brock: Vector3 = builder.layout.anchors["thrower_pec"] as Vector3
	var near_brock: bool = false
	for offset: Vector3 in [Vector3(0, 0, 1.2), Vector3(1.2, 0, 0), Vector3(-1.2, 0, 0), Vector3(0, 0, -1.2)]:
		near_brock = near_brock or builder.is_walkable(brock + offset)
	assert_true(near_brock, "the ground by Brock is open")


func test_the_dump_stairs_and_ramps_carry_no_mask() -> void:
	# the reach smoke could not climb the central stairs: the steps counted as a wall across the way
	var heap: HeapBuilder = HeapBuilder.new()
	heap.layout.build_cached()
	var plain: WalkableArea = WalkableArea.new()
	assert_false(plain.on_sloped_way(Vector3.ZERO), "an area without stairs says so")
	var mask: SolidMask = load("res://data/collision/refusemancer.res") as SolidMask
	assert_not_null(mask, "the Dump has a baked mask")
	assert_gt(heap.layout.ramps.size(), 0, "the Dump has ways between its terraces")
	var blocked: int = 0
	var asked: int = 0
	for ramp: HeapLayout.Ramp in heap.layout.ramps:
		var rect: Rect2 = ramp.rect.grow_individual(-HeapBuilder.WAY_SIDE - 0.05, -0.15, -HeapBuilder.WAY_SIDE - 0.05, -0.15)
		var x: float = rect.position.x
		while x <= rect.end.x:
			var z: float = rect.position.y
			while z <= rect.end.y:
				var at: Vector3 = Vector3(x, 0.0, z)
				assert_true(heap.on_sloped_way(at), "a point on %s counts as a sloped way" % ramp.id)
				asked += 1
				if mask.blocks(at, false) or mask.blocks(at, true):
					blocked += 1
				z += 0.25
			x += 0.25
	assert_gt(asked, 100, "the ways were sampled")
	for bridge: HeapLayout.Bridge in heap.layout.bridges:
		for step: int in range(1, 10):
			var on: Vector2 = bridge.a.lerp(bridge.b, float(step) / 10.0)
			var at: Vector3 = Vector3(on.x, 0.0, on.y)
			assert_true(heap.on_sloped_way(at), "the deck of %s counts as a built way" % bridge.id)
			assert_false(mask.blocks(at, false) or mask.blocks(at, true), "no baked solid along the middle of %s" % bridge.id)
	var east: HeapLayout.Ramp = heap.layout.ramps[0]
	assert_false(heap.on_sloped_way(Vector3(east.rect.position.x + 0.1, 0.0, east.rect.get_center().y)), "the strip along a stair's side is not exempt: the wall beside it is real")
	assert_eq(blocked, 0, "no baked solid on any stair, ramp or ladder")
