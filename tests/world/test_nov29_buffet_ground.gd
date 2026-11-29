extends GutTest
## Nov 29 (Parts A.2 and A.3): the Endless Buffet - the decorative bakery on the river bank is gone, the district wall follows the ground
## (a run was one straight box that hung in the air over a dip: the owner's shot, the hero's feet under the wall at the back left), and
## the hero's feet never stand under the ground that is drawn.

var builder: BuffetBuilder


func before_all() -> void:
	var host: Node3D = Node3D.new()
	add_child(host)
	builder = BuffetBuilder.new()
	builder.build(host)


func after_all() -> void:
	if builder != null and is_instance_valid(builder.root):
		builder.root.get_parent().queue_free()


func _posts() -> Array[Vector3]:
	var posts: Array[Vector3] = []
	for prop: BuffetLayout.Prop in builder.layout.props:
		if prop.kind == "fence_fork" or prop.kind == "divider":
			posts.append(Vector3(prop.pos.x, builder.visible_ground_at(prop.pos.x, prop.pos.z), prop.pos.z))
	return posts


func test_the_drawn_ground_matches_the_terrain_mesh() -> void:
	# `visible_ground_at` is the mesh's own height: checked against the real triangles under a handful of points
	var table: MeshInstance3D = builder.root.find_child("Table", false, false) as MeshInstance3D
	assert_not_null(table)
	var faces: PackedVector3Array = table.mesh.get_faces()
	var checked: int = 0
	for point: Vector2 in [Vector2(12.3, 30.4), Vector2(8.1, 29.7), Vector2(50.2, 61.3), Vector2(36.4, 12.2), Vector2(70.9, 44.1), Vector2(22.0, 52.6)]:
		for index: int in range(0, faces.size(), 3):
			var a: Vector3 = faces[index]
			var b: Vector3 = faces[index + 1]
			var c: Vector3 = faces[index + 2]
			if point.x < minf(a.x, minf(b.x, c.x)) or point.x > maxf(a.x, maxf(b.x, c.x)) or point.y < minf(a.z, minf(b.z, c.z)) or point.y > maxf(a.z, maxf(b.z, c.z)):
				continue
			var hit: Variant = Geometry3D.ray_intersects_triangle(Vector3(point.x, 50.0, point.y), Vector3.DOWN, a, b, c)
			if hit == null:
				continue
			assert_almost_eq(builder.visible_ground_at(point.x, point.y), (hit as Vector3).y, 0.002, "the mesh under (%.1f, %.1f)" % [point.x, point.y])
			checked += 1
			break
	assert_eq(checked, 6, "every sample point found its triangle")


func test_no_piece_of_the_district_wall_hangs_over_the_ground() -> void:
	var segments: Array[Array] = BuffetLandmarks.wall_segments(_posts())
	assert_gt(segments.size(), 100, "the fence and the two dividers, post by post")
	var worst_gap: float = -INF
	var worst_at: Vector3 = Vector3.ZERO
	var most_buried: float = -INF
	for segment: Array in segments:
		var from: Vector3 = segment[0] as Vector3
		var to: Vector3 = segment[1] as Vector3
		var across: Vector3 = Vector3(-(to.z - from.z), 0.0, to.x - from.x).normalized()
		for step: int in range(5):
			var on_line: Vector3 = from.lerp(to, float(step) / 4.0)
			for side: float in [-0.6, -0.35, 0.0, 0.35, 0.6]:
				var p: Vector3 = on_line + across * side
				var ground: float = builder.visible_ground_at(p.x, p.z)
				var bottom: float = on_line.y - BuffetLandmarks.WALL_SKIRT
				if bottom - ground > worst_gap:
					worst_gap = bottom - ground
					worst_at = p
				if side == 0.0:
					most_buried = maxf(most_buried, ground - (on_line.y + BuffetLandmarks.WALL_HEIGHT))
	assert_lt(worst_gap, -0.1, "the wall's foot is under the drawn ground everywhere beside it (closest %.2f m at (%.1f, %.1f))" % [worst_gap, worst_at.x, worst_at.z])
	assert_lt(most_buried, -0.25, "and the ground never swallows the wall: at least a hand of it stands clear (%.2f m)" % -most_buried)


func test_the_old_single_box_did_hang_in_the_air() -> void:
	# the measurement behind the fix: the west run of the fence (x 5 to 19, the back left) as one straight box from end post to end post
	var run: Array[Vector3] = []
	for post: Vector3 in _posts():
		if absf(post.z - BuffetLayout.FENCE_Z) < 0.1 and post.x < BuffetLayout.GATE_XS[0]:
			run.append(post)
	run.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
	assert_gt(run.size(), 8)
	var first: Vector3 = run[0]
	var last: Vector3 = run[run.size() - 1]
	var worst: float = 0.0
	for post: Vector3 in run:
		var t: float = (post.x - first.x) / (last.x - first.x)
		for dz: float in [-0.5, 0.0, 0.5]:
			worst = maxf(worst, lerpf(first.y, last.y, t) - builder.visible_ground_at(post.x, post.z + dz))
	gut.p("the old straight box stood up to %.2f m over the ground on the west run" % worst)
	assert_gt(worst, 0.05, "the straight box left a gap (this is what the owner saw)")


func test_feet_never_stand_under_the_drawn_ground() -> void:
	# everywhere the hero can stand on the table's ground: the walking height against the mesh that is drawn
	var worst_under: float = 0.0
	var under_at: Vector2 = Vector2.ZERO
	var worst_over: float = 0.0
	var samples: int = 0
	var x: float = BuffetLayout.MIN_CORNER.x
	while x <= BuffetLayout.MAX_CORNER.x:
		var z: float = BuffetLayout.MIN_CORNER.y
		while z <= BuffetLayout.MAX_CORNER.y:
			var pos: Vector3 = Vector3(x, 0.0, z)
			var surface: BuffetLayout.Surface = builder.layout.surface_at(x, z)
			if builder.is_walkable(pos) and surface != BuffetLayout.Surface.SOUP and surface != BuffetLayout.Surface.BRIDGE and builder.susan_height_at(pos) == -INF:
				samples += 1
				var feet: float = builder.height_at(pos)
				var drawn: float = builder.visible_ground_at(x, z)
				if drawn - feet > worst_under:
					worst_under = drawn - feet
					under_at = Vector2(x, z)
				worst_over = maxf(worst_over, feet - drawn)
			z += 0.37
		x += 0.37
	gut.p("%d standing points: feet at most %.3f m under the drawn ground (at %.1f, %.1f), at most %.3f m over it" % [samples, worst_under, under_at.x, under_at.y, worst_over])
	assert_gt(samples, 20000)
	assert_lt(worst_under, BuffetBuilder.FEET_TOLERANCE, "feet never sink into the ground that is drawn")
	assert_lt(worst_over, 0.12, "and never float over it")


func test_the_riverside_bakery_is_gone() -> void:
	var bakeries: int = 0
	var buildings: int = 0
	for prop: BuffetLayout.Prop in builder.layout.props:
		if prop.kind != "building":
			continue
		buildings += 1
		if BuffetBuilder.BUILDING_PRESETS[prop.variant % BuffetBuilder.BUILDING_PRESETS.size()] == "buffet_bakery":
			bakeries += 1
	assert_eq(bakeries, 0, "the bakery was scenery only (no quest, NPC, shop, event or script used it): removed")
	assert_eq(buildings, 2, "the cake square's cottage and the pancake end's kitchen house stay")
	# nothing blocks the bank where it stood
	for offset: Vector2 in [Vector2(0, 0), Vector2(2, 1), Vector2(-2, -1), Vector2(3, -2)]:
		var pos: Vector3 = Vector3(13.5 + offset.x, 0.0, 42.0 + offset.y)
		if builder.layout.surface_at(pos.x, pos.z) != BuffetLayout.Surface.SOUP:
			assert_true(builder.is_walkable(pos), "open ground at (%.1f, %.1f)" % [pos.x, pos.z])
