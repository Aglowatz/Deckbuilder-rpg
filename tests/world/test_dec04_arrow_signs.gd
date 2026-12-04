extends GutTest
## Dec 4, Part D1: the Capital's Exit Interview signs are gone, and an arrow sign stays only where it points accurately toward a
## real place. The zones' arrow signs are aimed at build time (tools/run_arrow_sign_probe.sh checks the built zones); here: the
## aiming rule itself, the lists, and Crosspath's signposts, whose boards now point down their real roads.


func test_the_capitals_exit_interview_signs_are_removed() -> void:
	var layout: CapitalLayout = CapitalLayout.new()
	if layout.has_method(&"build"):
		layout.call(&"build")
	var keys: Array[String] = []
	for sign: Variant in layout.signs:
		keys.append(str((sign as Object).get("key")))
	assert_gt(keys.size(), 10, "the Capital's signs were read")
	assert_does_not_have(keys, "sign.gate_exit_inside")
	assert_does_not_have(keys, "sign.plaza_exit_interview")
	var source: String = FileAccess.get_file_as_string("res://world/capital/capital_layout.gd")
	assert_false(source.contains("_sign(\"sign.plaza_exit_interview\"") or source.contains("_sign(\"sign.gate_exit_inside\""))
	# the booth itself and its clerk stay
	assert_true(source.contains("_anchor(\"exit_booth\""))


func test_an_arrow_points_right_left_or_not_at_all() -> void:
	var right: Vector3 = Vector3.RIGHT  # a board facing the camera: its picture's right is east
	var at: Vector3 = Vector3(10, 0, 10)
	assert_eq(IconSign.arrow_toward(right, at, Vector3(20, 0, 10)), IconSign.ARROW_RIGHT, "a place to the east")
	assert_eq(IconSign.arrow_toward(right, at, Vector3(0, 0, 10)), IconSign.ARROW_LEFT, "a place to the west: mirrored")
	assert_eq(IconSign.arrow_toward(right, at, Vector3(10, 0, 30)), IconSign.ARROW_NONE, "a place straight ahead of the board: no arrow can point there")
	assert_eq(IconSign.arrow_toward(right, at, Vector3(10, 0, -30)), IconSign.ARROW_NONE, "nor behind it")
	assert_eq(IconSign.arrow_toward(right, at, Vector3(16, 0, 14)), IconSign.ARROW_RIGHT, "34 degrees off the board's line still reads as right")
	assert_eq(IconSign.arrow_toward(right, at, Vector3(13, 0, 20)), IconSign.ARROW_NONE, "73 degrees off does not")
	assert_eq(IconSign.arrow_toward(right, at, at), IconSign.ARROW_NONE, "no place, no arrow")


func test_aiming_mirrors_the_picture_or_takes_the_arrow_away() -> void:
	var holder: Node3D = Node3D.new()
	add_child_autofree(holder)
	var picture: MeshInstance3D = IconSign.picture(Vector2.ONE, IconSign.ARROW_ICON)
	holder.add_child(picture)
	assert_eq(str(picture.get_meta(&"icon_id")), IconSign.ARROW_ICON)
	var material: StandardMaterial3D = picture.material_override as StandardMaterial3D
	var arrow: Texture2D = material.albedo_texture
	assert_eq(IconSign.aim(picture, Vector3(9, 0, 1)), IconSign.ARROW_RIGHT)
	assert_eq(material.uv1_scale.x, 1.0)
	assert_eq(IconSign.aim(picture, Vector3(-9, 0, 1)), IconSign.ARROW_LEFT)
	assert_eq(material.uv1_scale.x, -1.0, "mirrored")
	assert_eq(material.uv1_offset.x, 1.0)
	assert_eq(material.albedo_texture, arrow, "still the arrow")
	assert_true(IconSign.shows_arrow(picture))
	assert_eq(IconSign.aim(picture, Vector3(0, 0, 9)), IconSign.ARROW_NONE)
	assert_ne(material.albedo_texture, arrow, "a fitting sign with no arrow (the map)")
	assert_eq(material.uv1_scale.x, 1.0)
	assert_false(IconSign.shows_arrow(picture))
	assert_true(IconArt.has(IconSign.NO_ARROW_ICON))
	# a rotated board: its own right-hand side counts, not the world's
	holder.rotation_degrees.y = 90.0
	var turned: MeshInstance3D = IconSign.picture(Vector2.ONE, IconSign.ARROW_ICON)
	holder.add_child(turned)
	var along: Vector3 = turned.global_transform.basis.x
	assert_eq(IconSign.aim(turned, turned.global_position + along * 8.0), IconSign.ARROW_RIGHT)
	assert_eq(IconSign.aim(turned, turned.global_position - along * 8.0), IconSign.ARROW_LEFT)


func test_every_arrow_sign_of_a_zone_has_a_real_place_to_point_to() -> void:
	var tables: Dictionary = {"gainlands": GainlandsBuilder.SIGN_ICONS, "buffet": BuffetBuilder.SIGN_ICONS, "heap": HeapBuilder.SIGN_ICONS, "capital": CapitalBuilder.SIGN_ICONS}
	var layouts: Dictionary = {"gainlands": "res://world/gainlands/gainlands_layout.gd", "buffet": "res://world/buffet/buffet_layout.gd", "heap": "res://world/heap/heap_layout.gd", "capital": "res://world/capital/capital_layout.gd"}
	for zone: String in tables.keys():
		var placed: String = FileAccess.get_file_as_string(str(layouts[zone]))
		for key: Variant in (tables[zone] as Dictionary).keys():
			if str((tables[zone] as Dictionary)[key]) != IconSign.ARROW_ICON or not placed.contains("_sign(\"%s\"" % str(key)):
				continue
			assert_true(ZoneScene.ARROW_SIGN_PLACES.has(str(key)), "%s: the arrow sign %s names the place it points to" % [zone, key])
	# the D.N.A.: one arrow plaque is left, the exit's
	var arrows: Array[String] = []
	for key: Variant in DnaBuilder.PLAQUE_BY_KEY.keys():
		if int(DnaBuilder.PLAQUE_BY_KEY[key]) == 3:
			arrows.append(str(key))
	assert_eq(arrows, ["sign.exit"] as Array[String], "the room-name boards carry no arrow any more")
	assert_true(ZoneScene.ARROW_SIGN_PLACES.has("sign.exit"))
	# each named place is a spot of that zone
	for zone_id: String in ["beefcake", "gourmand", "necrocrat", "refusemancer", CapitalZone.ID]:
		var def: ZoneDef = ZoneDefs.get_def(zone_id)
		var found: bool = false
		for spot: Variant in def.spots:
			found = found or str(spot.get("id") if spot is Dictionary else (spot as Object).get("id")) == "exit"
		assert_true(found, "%s has the place \"exit\" (the way back to Crosspath)" % zone_id)


func test_every_board_of_crosspaths_signposts_points_down_its_real_road() -> void:
	var roads: Dictionary = TownLayout.roads()
	var points: Array[Vector3] = []
	for road: Variant in roads.values():
		for point: Variant in road as Array:
			points.append(point as Vector3)
	var posts: Array[Dictionary] = TownLayout.signposts()
	assert_eq(posts.size(), 5)
	var boards: int = 0
	for post: Dictionary in posts:
		var at: Vector3 = post["pos"] as Vector3
		for entry: Variant in post["boards"] as Array:
			var board: Dictionary = entry as Dictionary
			boards += 1
			assert_true(IconArt.has(str(board["icon"])), "%s has a pictogram (%s)" % [board["text"], board["icon"]])
			var yaw: float = TownLayout.board_yaw(at, board)
			var pointing: Vector3 = Vector3(sin(deg_to_rad(yaw)), 0, cos(deg_to_rad(yaw)))
			var word: float = TownLayout.yaw_for_direction(str(board["dir"]))
			var named: Vector3 = Vector3(sin(deg_to_rad(word)), 0, cos(deg_to_rad(word)))
			assert_true(pointing.dot(named) > 0.7, "%s: the board points %s, as the popup says (%.0f degrees)" % [board["text"], board["dir"], yaw])
			if not board.has("to"):
				continue
			var to: Vector3 = board["to"] as Vector3
			assert_true(pointing.dot((to - at).normalized()) > 0.999, "%s: the board points straight at its road" % board["text"])
			# and that point is a real place: a bend or an end of one of the town's roads
			var real: bool = false
			for point: Vector3 in points:
				real = real or point.distance_to(to) < 0.05
			assert_true(real, "%s points at a point of a real road (%s)" % [board["text"], to])
	assert_eq(boards, 11)


func test_the_pointing_signpost_is_built_from_boards_not_from_the_painted_post() -> void:
	var directions: Array[float] = [-90.0, 45.0]
	var icons: Array[String] = ["ICON-ENERGY-R", "ICON-ENERGY-B"]
	var post: Node3D = PropKit.signpost(directions, icons, true)
	add_child_autofree(post)
	var mesh: MeshInstance3D = null
	for node: Node in post.find_children("*", "MeshInstance3D", true, false):
		mesh = node as MeshInstance3D
	if post is MeshInstance3D:
		mesh = post as MeshInstance3D
	assert_not_null(mesh)
	var box: AABB = mesh.get_aabb()
	# a board reaches about 1.6 m out along its direction: west (-x) for the first, south-east (+x, +z) for the second
	assert_true(box.position.x < -1.2, "a board reaches west (%s)" % str(box))
	assert_true(box.end.x > 0.8 and box.end.z > 0.8, "a board reaches south-east (%s)" % str(box))
	assert_true(box.position.z > -0.6, "and none points north")
	assert_true(FileAccess.get_file_as_string("res://world/town_streets.gd").contains("PropKit.signpost(directions, icons, true)"))
