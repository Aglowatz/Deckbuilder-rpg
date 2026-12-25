extends GutTest
## Dec 25 (the owner): Foil Fenwick's pack sign stands further back than on Dec 22: directly in front of his house, by its left
## corner (left from the usual camera, which looks north), close to the house and clipping nothing: a small gap from the wall,
## the roof's edge and the window box. It faces the square, keeps its small warm light, and stays clear of the door, Fenwick,
## the talk spot and the corner's arrow signpost. Nobody snags on it.


var _root: Node3D = null


func _town() -> TownBuilder:
	_root = Node3D.new()
	add_child_autofree(_root)
	var town: TownBuilder = TownBuilder.new()
	town.build(_root, false)
	TownSquare.build(_root, town, GraphicsQuality.Level.MEDIUM)
	return town


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _fenwick() -> TownLayout.Shop:
	for shop: TownLayout.Shop in TownLayout.shops():
		if shop.key == "pack_vendor":
			return shop
	return null


func _spec() -> Dictionary:
	var shop: TownLayout.Shop = _fenwick()
	return BuildingPresets.spec(shop.preset, shop.overrides)


## The front wall's z, and the z of the thatch's front edge (the shop faces south, +z).
func _wall_z() -> float:
	var shop: TownLayout.Shop = _fenwick()
	return shop.center.z + shop.footprint.y * 0.5


func _roof_edge_z() -> float:
	return _wall_z() + float((_spec().get("roof", {}) as Dictionary).get("overhang", 0.75))


func test_the_post_stands_in_front_of_the_house_by_its_left_corner() -> void:
	var shop: TownLayout.Shop = _fenwick()
	var post: Vector3 = TownLayout.pack_sign_post()
	assert_eq(shop.yaw, 0.0, "the shop faces the square (south), so its left from the camera is -x")
	var left_corner: float = shop.center.x - shop.footprint.x * 0.5
	assert_gt(post.x, left_corner, "in front of the house, not beside it")
	assert_lt(post.x, left_corner + 0.6, "by the left corner")
	assert_gt(post.z, _wall_z() + 0.3, "a gap from the front wall")
	assert_lt(post.z, _wall_z() + 1.5, "close to the house")
	assert_gt(_flat(post, TownLayout.PLAZA), TownLayout.PLAZA_RADIUS, "back off the square, where it stood on Dec 22")
	assert_false(TownLayout.in_footprint(post, 0.5), "clear of every house's walls")
	assert_false(TownLayout.is_paved(post, 0.1), "off the paving of the square and the Gate Road")


func test_the_board_clips_nothing_on_the_house() -> void:
	_town()
	var shop: TownLayout.Shop = _fenwick()
	var post: Vector3 = TownLayout.pack_sign_post()
	var board: MeshInstance3D = _root.find_child("PackSignBoard", true, false) as MeshInstance3D
	assert_not_null(board, "the pack sign hangs on the post")
	if board == null:
		return
	var size: Vector2 = (board.mesh as QuadMesh).size
	var bottom: float = board.global_position.y - size.y * 0.5
	var left: float = board.global_position.x - size.x * 0.5
	var right: float = board.global_position.x + size.x * 0.5
	assert_almost_eq(board.global_basis.z.z, 1.0, 0.01, "it faces the square, the path and the usual camera")
	# the roof: the thatch's front edge hangs lower than the board, so the board and the post stand past it
	assert_gt(board.global_position.z, _roof_edge_z() + 0.2, "a gap between the board and the roof's edge")
	assert_gt(post.z - 0.08, _roof_edge_z() + 0.15, "a gap between the post and the roof's edge")
	assert_lt(board.global_position.z, _roof_edge_z() + 0.6, "and no further out than it needs")
	# the window box and the awning are on the wall, under the eave; the board is in front of them and above head height
	assert_gt(bottom, 2.3, "nobody's head reaches the board")
	# clear of the door and of Fenwick: the board ends left of the door frame and of where he stands
	var door_x: float = shop.center.x + TownKit.door_u(_spec())
	assert_lt(right, door_x - 0.9, "the board hangs left of the door and its awning")
	assert_gt(left, shop.center.x - shop.footprint.x * 0.5, "and inside the house's own front")
	var light: OmniLight3D = _root.find_child("PackSignLight", true, false) as OmniLight3D
	assert_not_null(light, "the small warm light from Dec 22")
	if light != null:
		assert_lt(_flat(light.global_position, board.global_position), 1.2, "moved with the sign")
		assert_gt(light.global_position.z, board.global_position.z, "in front of the board, lighting its face")


func test_the_post_keeps_clear_of_the_door_fenwick_the_talk_spot_and_the_signpost() -> void:
	var town: TownBuilder = _town()
	var post: Vector3 = TownLayout.pack_sign_post()
	var shop: TownLayout.Shop = _fenwick()
	assert_gt(_flat(post, shop.door_spot()), 2.2, "clear of the door")
	assert_gt(_flat(post, town.anchors["npc_pack_vendor"] as Vector3), 2.2, "clear of Fenwick and the talk spot")
	# the corner's arrow signpost: its post is beside this one, its boards point north (away), and its reading spot stays open
	var arrow_post: Vector3 = Vector3.INF
	for sign_data: Dictionary in TownLayout.signposts():
		if _flat(sign_data["pos"] as Vector3, post) < _flat(arrow_post, post):
			arrow_post = sign_data["pos"] as Vector3
	assert_gt(_flat(post, arrow_post), 0.1 + 0.08 + 0.3, "the two posts do not touch")
	assert_gt(post.x, arrow_post.x + 0.3, "the board hangs to the right, away from the arrow boards")
	assert_true(town.is_walkable(arrow_post + Vector3(0.0, 0.0, 1.2)), "the arrow signpost's reading spot is open")
	var solid: int = 0
	for circle: Vector3 in town.obstacles:
		if Vector2(circle.x - post.x, circle.y - post.z).length() < 0.05:
			solid += 1
			assert_lt(circle.z, 0.3, "only the post is solid")
	assert_eq(solid, 1, "the post is solid, once")


func test_nobody_snags_on_the_post() -> void:
	var town: TownBuilder = _town()
	var post: Vector3 = TownLayout.pack_sign_post()
	var shop: TownLayout.Shop = _fenwick()
	# no pocket: from every spot a body can stand on within 1.6 m of the post, a straight walk reaches the open square
	# (or, from the strip beside the shop's west wall, the Gate Road)
	var open: Array[Vector3] = [post + Vector3(-1.2, 0.0, 2.6), post + Vector3(0.4, 0.0, 2.6), post + Vector3(2.0, 0.0, 2.6), post + Vector3(-2.2, 0.0, 0.0), post + Vector3(-2.2, 0.0, -1.2)]
	for target: Vector3 in open:
		assert_true(town.is_walkable(target), "the ground round the post is open at %s" % str(target))
	var checked: int = 0
	for ix: int in range(-8, 9):
		for iz: int in range(-8, 9):
			var from: Vector3 = post + Vector3(float(ix) * 0.2, 0.0, float(iz) * 0.2)
			if _flat(from, post) > 1.6 or not town.is_walkable(from):
				continue
			checked += 1
			var free: bool = false
			for target: Vector3 in open:
				var clear: bool = true
				for step: int in range(1, 16):
					if not town.is_walkable(from.lerp(target, float(step) / 15.0)):
						clear = false
						break
				if clear:
					free = true
					break
			assert_true(free, "a body standing at %s walks straight out to the square" % str(from))
	assert_gt(checked, 20, "there is ground to stand on round the post")
	# the walk along the shop front, from the Gate Road's side to Fenwick's door, passes in front of the post
	var door: Vector3 = TownKit.front_point(shop, TownKit.door_u(_spec()), 1.6)
	var start: Vector3 = Vector3(post.x - 1.6, 0.0, post.z + 1.3)
	for step: int in range(21):
		var p: Vector3 = start.lerp(door, float(step) / 20.0)
		assert_true(town.is_walkable(p), "the way along the shop front is open at %s" % str(p))
	# and no post stands on the square where it stood on Dec 22
	var corner: Vector3 = TownLayout._plaza_corner(TownLayout.PACK_SIGN_CORNER)
	for circle: Vector3 in town.obstacles:
		assert_gt(Vector2(circle.x - corner.x, circle.y - corner.z).length(), 0.3, "nothing solid is left where the post stood")
