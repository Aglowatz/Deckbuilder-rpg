extends GutTest
## Dec 22, Part A (the owner): the lamp post in front of Foil Fenwick's shop is gone and his pack sign hangs on a post of its own
## where it stood, clear of the house; the Draft House (the Shuffle House) sign stands further left at the mouth of its path and
## is larger; the path is half as wide again. Walking to both stays open.


var _root: Node3D = null


## The town with its square (streets, lamps, signs and shop fronts), as the scene builds it.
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


func _to_path(pos: Vector3) -> float:
	var nearest: float = 99.0
	for point: Vector3 in TownLayout.sample(TownShuffleHouse.PATH, 0.2):
		nearest = minf(nearest, _flat(point, pos))
	return nearest


func test_the_lamp_in_front_of_fenwicks_shop_is_gone() -> void:
	var post: Vector3 = TownLayout.pack_sign_post()
	for lamp: Vector3 in TownLayout.lamps():
		assert_gt(_flat(lamp, post), 3.0, "no lamp post where the sign post stands")
	var on_square: int = 0
	for lamp: Vector3 in TownLayout.lamps():
		if _flat(lamp, TownLayout.PLAZA) < TownLayout.PLAZA_RADIUS:
			on_square += 1
	assert_eq(on_square, 3, "the square's other three lamps stay")


func test_fenwicks_sign_is_off_his_wall_and_clear_of_the_house() -> void:
	var front: Array = (BuildingPresets.spec("pack_shop").get("faces", {}) as Dictionary).get("front", []) as Array
	for socket: Variant in front:
		assert_ne(str((socket as Dictionary).get("type", "")), "sign", "no sign on the shop's wall any more")
	var post: Vector3 = TownLayout.pack_sign_post()
	var shop: TownLayout.Shop = _fenwick()
	assert_false(TownLayout.in_footprint(post, 2.0), "the post stands clear of every house")
	assert_gt(post.z, shop.center.z + shop.footprint.y * 0.5 + 3.0, "in front of the shop, well clear of its roof")
	assert_lt(absf(post.x - shop.center.x), shop.footprint.x * 0.5 + TownLayout.PACK_SIGN_WIDTH, "in front of his shop, not a neighbour's")
	assert_lt(_flat(post, TownLayout.PLAZA), TownLayout.PLAZA_RADIUS, "on the square, where the lamp stood")


func test_fenwicks_sign_is_built_on_its_post_with_a_light() -> void:
	var town: TownBuilder = _town()
	var post: Vector3 = TownLayout.pack_sign_post()
	var board: MeshInstance3D = _root.find_child("PackSignBoard", true, false) as MeshInstance3D
	assert_not_null(board, "the pack sign hangs on the post")
	assert_not_null(_root.find_child("PackSignPost", true, false), "its post")
	if board != null:
		var size: Vector2 = (board.mesh as QuadMesh).size
		assert_gt(board.global_position.y - size.y * 0.5, 2.0, "the hero walks under it")
		assert_almost_eq(board.global_basis.z.z, 1.0, 0.01, "it faces the square and the usual camera")
		assert_lt(_flat(board.global_position, post), TownLayout.PACK_SIGN_WIDTH, "beside its post")
	var light: OmniLight3D = _root.find_child("PackSignLight", true, false) as OmniLight3D
	assert_not_null(light, "a small warm light where the lamp's was")
	var solid: bool = false
	for circle: Vector3 in town.obstacles:
		if Vector2(circle.x - post.x, circle.y - post.z).length() < 0.05:
			solid = true
			assert_lt(circle.z, 0.3, "only the post is solid")
	assert_true(solid, "the post is solid")


func test_the_draft_house_sign_stands_left_at_the_mouth_of_the_path_and_is_larger() -> void:
	var post: Vector3 = TownShuffleHouse.SIGN_POST
	assert_lt(post.x, 37.2 - 1.5, "further left than it was")
	assert_gt(TownShuffleHouse.SIGN_WIDTH, 1.9 * 1.3, "larger")
	assert_gt(TownShuffleHouse.SIGN_HEIGHT, 3.4, "taller")
	assert_lt(_flat(post, TownShuffleHouse.PATH[0]), 3.5, "at the path's entrance")
	assert_lt(_flat(post, TownLayout.PLAZA), TownLayout.PLAZA_RADIUS + 2.5, "read from the square")
	assert_gt(_to_path(post), (TownShuffleHouse.PATH_WIDTH - 0.3) * 0.5, "the post is off the drawn paving (0.3 m narrower than the road, as on every cobbled road)")
	# no pocket between the post and the clutter beside it: a body does not fit between them, so nobody walks in and gets stuck
	var town: TownBuilder = _town()
	for circle: Vector3 in town.obstacles:
		var gap: float = Vector2(circle.x - post.x, circle.y - post.z).length() - circle.z - 0.25
		if gap > 0.01:
			assert_true(gap < 0.25 or gap > StorybookScale.BODY_RADIUS * 2.0 + 0.3, "no pocket beside the post (gap %.2f m to %s)" % [gap, str(circle)])
	assert_false(TownLayout.in_footprint(post, 0.4), "clear of the houses")
	assert_false(TownLayout.ALLEY.grow(0.4).has_point(Vector2(post.x, post.z)), "not in the alley's mouth")


func test_the_draft_house_path_is_half_as_wide_again() -> void:
	assert_almost_eq(TownLayout.road_width("shuffle_path"), 2.4 * 1.5, 0.01)
	assert_almost_eq(TownLayout.road_width("some_other_path"), 2.4, 0.001, "the other door paths keep their width")
	assert_eq(str(TownLayout.road_kinds().get("shuffle_path", "")), "cobble", "the same paving")
	var mid: Vector3 = TownShuffleHouse.PATH[2]
	var tangent: Vector3 = (TownShuffleHouse.PATH[3] - TownShuffleHouse.PATH[1]).normalized()
	var side: Vector3 = Vector3(-tangent.z, 0.0, tangent.x)
	assert_true(TownLayout.is_paved(mid + side * 1.7), "paved 1.7 m off the middle")
	assert_false(TownLayout.is_paved(mid + side * 2.2), "and not much further")


func test_the_walk_to_both_shops_is_open() -> void:
	var town: TownBuilder = _town()
	# the door path, three abreast: the middle and a body's width either side
	var points: Array[Vector3] = TownLayout.sample(TownShuffleHouse.PATH, 0.4)
	for index: int in range(points.size()):
		if points[index].z < TownShuffleHouse.PATH[4].z:
			continue  # the door steps
		assert_true(town.is_walkable(points[index]), "the path is open at %s" % str(points[index]))
	# from the fountain side of the square up to Fenwick's door, past the new sign post
	var shop: TownLayout.Shop = _fenwick()
	var door: Vector3 = TownKit.front_point(shop, TownKit.door_u(BuildingPresets.spec(shop.preset, shop.overrides)), 1.6)
	var from: Vector3 = TownLayout.pack_sign_post() + Vector3(1.2, 0.0, 2.0)  # (a quest plinth stands on the other side)
	for step: int in range(21):
		var p: Vector3 = from.lerp(door, float(step) / 20.0)
		assert_true(town.is_walkable(p), "the way to Fenwick's door is open at %s" % str(p))
	# past both sides of the post
	for dx: float in [-0.9, 0.9]:
		assert_true(town.is_walkable(TownLayout.pack_sign_post() + Vector3(dx, 0.0, 0.0)), "room beside the sign post")
	# the Draft House post stands by Fenwick's barrel on the verge: the square side and the path beside it stay open
	assert_true(town.is_walkable(TownShuffleHouse.SIGN_POST + Vector3(-0.9, 0.0, 0.9)), "room on the square side of the Draft House sign post")
	assert_true(town.is_walkable(TownShuffleHouse.SIGN_POST + Vector3(0.0, 0.0, 1.2)), "room in front of the Draft House sign post")
