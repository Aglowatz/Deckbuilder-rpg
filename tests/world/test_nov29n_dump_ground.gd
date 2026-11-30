extends GutTest
## Nov 29 night (Part D.1): the Verdant Dump's hero walks on the land as it is drawn. The feet probe (`tools/feet_probe.gd`, every
## walkable metre of every area) found the Dump alone off its drawn ground: its walking height was the layout's formula, and at the
## lip of a bank or a terrace the formula steps within a metre while the 1.25 m terrain grid cannot. `HeapBuilder.height_at` now
## returns the terrain mesh's own height (`visible_ground_at`), as the Buffet's does since Nov 29.

var builder: HeapBuilder


func before_all() -> void:
	builder = HeapBuilder.new()
	builder.layout.build()


func after_all() -> void:
	builder = null


func test_the_drawn_height_is_the_formula_at_the_grids_own_points() -> void:
	var step: float = HeapLayout.TERRAIN_STEP
	var x0: float = HeapLayout.MIN_CORNER.x - HeapBuilder.TERRAIN_MARGIN
	var z0: float = HeapLayout.MIN_CORNER.y - HeapBuilder.TERRAIN_MARGIN - 15.0
	for col: int in range(34, 80, 3):
		for row: int in range(44, 150, 5):
			var x: float = x0 + float(col) * step
			var z: float = z0 + float(row) * step
			assert_almost_eq(builder.visible_ground_at(x, z), builder.layout.ground_height(x, z), 0.001, "(%.2f, %.2f)" % [x, z])


func test_between_grid_points_it_is_the_triangle_not_the_formula() -> void:
	# the west end of the stream's south bank, where the probe found the hero a metre over the slope
	var formula: float = builder.layout.ground_height(20.0, 102.0)
	var drawn: float = builder.visible_ground_at(20.0, 102.0)
	assert_gt(formula - drawn, 0.5, "the formula stands well over the drawn bank here (%.2f against %.2f)" % [formula, drawn])
	assert_almost_eq(builder.height_at(Vector3(20.0, 0.0, 102.0)), drawn, 0.001, "and the hero walks at the drawn height")


func test_the_hero_walks_at_the_drawn_height_on_all_open_ground() -> void:
	var samples: int = 0
	var worst: float = 0.0
	var x: float = HeapLayout.MIN_CORNER.x + 0.37
	while x < HeapLayout.MAX_CORNER.x:
		var z: float = HeapLayout.MIN_CORNER.y + 0.41
		while z < HeapLayout.MAX_CORNER.y:
			var surface: HeapLayout.Surface = builder.layout.surface_at(x, z)
			if (surface == HeapLayout.Surface.GROUND or surface == HeapLayout.Surface.PEAK) and builder.layout.bridge_at(x, z) == null:
				samples += 1
				worst = maxf(worst, absf(builder.height_at(Vector3(x, 0.0, z)) - builder.visible_ground_at(x, z)))
			z += 1.7
		x += 1.7
	assert_gt(samples, 1500, "open ground sampled")
	assert_lt(worst, 0.001, "feet on the drawn land everywhere (worst %.3f m)" % worst)


func test_on_flat_ground_nothing_moved() -> void:
	# the plaza where the hero wakes: flat, so the drawn height and the formula agree
	var hub: Vector2 = HeapLayout.PLAZA_CENTER
	for offset: Vector2 in [Vector2.ZERO, Vector2(2.3, 1.1), Vector2(-3.4, 2.2), Vector2(1.9, -2.6)]:
		var at: Vector2 = hub + offset
		assert_almost_eq(builder.height_at(Vector3(at.x, 0.0, at.y)), builder.layout.ground_height(at.x, at.y), 0.02, "the plaza at %s" % str(at))


func test_the_entrance_bridge_keeps_its_deck() -> void:
	var z: float = (HeapLayout.ENTRANCE_Z0 + HeapLayout.ENTRANCE_Z1) * 0.5
	assert_eq(builder.layout.surface_at(HeapLayout.ENTRANCE_X, z), HeapLayout.Surface.BRIDGE)
	assert_eq(builder.height_at(Vector3(HeapLayout.ENTRANCE_X, 0.0, z)), 0.0, "the deck's own height, not the pool under it")


## Part E: a walk that leaves the area hands the feet check a scene that has just been freed. That is no sample and no error (the
## hub walk smoke stopped with its keys held down on it).
func test_the_feet_check_takes_a_freed_scene_quietly() -> void:
	var check: FeetCheck = FeetCheck.new()
	var gone: Node = Node.new()
	gone.free()
	check.note(gone)
	check.note(null)
	assert_eq(check.samples, 0)
	assert_false(check.ok(), "and a walk with no samples does not pass")
