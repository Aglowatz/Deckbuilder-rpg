extends GutTest
## Dec 18 (trailer v2, "Tessar stands in people"): the hero keeps his distance from the people he talks to, and steps to their side
## when a talk starts while the two figures cover each other.

const RIGHT: Vector3 = Vector3(1, 0, 0)
const TOWARD_CAMERA: Vector3 = Vector3(0, 0, 1)


func _person(at: Vector3) -> Node3D:
	var node: Node3D = Node3D.new()
	add_child_autofree(node)
	node.global_position = at
	return node


func _always(_at: Vector3) -> bool:
	return true


func test_the_hero_keeps_his_distance_from_a_person() -> void:
	var people: Array[Node3D] = [_person(Vector3(5, 0, 5))]
	assert_false(TownPlayer.clear_of_people(Vector3(5, 0, 5.6), people), "0.6 m (the old stop) is too close: the figures drew over each other")
	assert_false(TownPlayer.clear_of_people(Vector3(5.5, 0, 5.5), people))
	assert_true(TownPlayer.clear_of_people(Vector3(5, 0, 5.9), people), "a step back is fine")
	assert_true(TownPlayer.clear_of_people(Vector3(5, 0, 5.6), [] as Array[Node3D]))
	# already inside somebody's space (a companion at his heels): steps out are free, steps in are not
	assert_true(TownPlayer.clear_of_people(Vector3(5, 0, 5.5), people, TownPlayer.PERSON_SPACE, Vector3(5, 0, 5.4)), "walking out")
	assert_false(TownPlayer.clear_of_people(Vector3(5, 0, 5.3), people, TownPlayer.PERSON_SPACE, Vector3(5, 0, 5.4)), "walking further in")


func test_a_walk_slides_round_a_person_and_never_ends_inside() -> void:
	var people: Array[Node3D] = [_person(Vector3(0, 0, 0))]
	var at: Vector3 = Vector3(0.45, 0, 3)
	for frame: int in range(400):
		at += TownPlayer.slide_step(at, Vector3(0, 0, -0.1), func(to: Vector3) -> bool: return TownPlayer.clear_of_people(to, people, TownPlayer.PERSON_SPACE, at))
		assert_gte(Vector2(at.x, at.z).length(), TownPlayer.PERSON_SPACE - 0.001, "never inside the person's space")
	assert_lt(at.z, -1.0, "and the hero got past them: a person is walked round, not a wall")


func test_talk_stance_moves_a_hero_who_covers_the_person() -> void:
	var there: Vector3 = Vector3(10, 0, 10)
	var in_front: Vector3 = TownPlayer.talk_stance(Vector3(10.2, 0, 10.85), there, RIGHT, TOWARD_CAMERA, _always)
	assert_ne(in_front, Vector3.INF, "standing in front of them (covering them) moves")
	assert_almost_eq(in_front.x, 10.0 + TownPlayer.TALK_SIDE, 0.001, "to the side he is nearer to")
	assert_almost_eq(in_front.z, 10.0 + TownPlayer.TALK_TOWARD_CAMERA, 0.001)
	var behind: Vector3 = TownPlayer.talk_stance(Vector3(9.9, 0, 9.1), there, RIGHT, TOWARD_CAMERA, _always)
	assert_almost_eq(behind.x, 10.0 - TownPlayer.TALK_SIDE, 0.001, "behind them and a little left: he comes round to their left")
	assert_gte(Vector2(in_front.x - there.x, in_front.z - there.z).length(), TownPlayer.PERSON_SPACE, "the stance is outside the person's space")


func test_talk_stance_leaves_a_hero_who_is_already_beside_them_or_far_away() -> void:
	var there: Vector3 = Vector3(10, 0, 10)
	assert_eq(TownPlayer.talk_stance(Vector3(11.0, 0, 10.3), there, RIGHT, TOWARD_CAMERA, _always), Vector3.INF, "already beside them")
	assert_eq(TownPlayer.talk_stance(Vector3(10.0, 0, 13.0), there, RIGHT, TOWARD_CAMERA, _always), Vector3.INF, "a talk from further off (a scene, a shout) moves nobody")


func test_talk_stance_takes_the_other_side_when_one_is_blocked_and_stays_when_both_are() -> void:
	var there: Vector3 = Vector3(10, 0, 10)
	var left_only: Callable = func(at: Vector3) -> bool: return at.x < 10.0
	var spot: Vector3 = TownPlayer.talk_stance(Vector3(10.2, 0, 10.85), there, RIGHT, TOWARD_CAMERA, left_only)
	assert_almost_eq(spot.x, 10.0 - TownPlayer.TALK_SIDE, 0.001)
	assert_eq(TownPlayer.talk_stance(Vector3(10.2, 0, 10.85), there, RIGHT, TOWARD_CAMERA, func(_at: Vector3) -> bool: return false), Vector3.INF)


func test_people_are_the_figures_of_the_talk_spots() -> void:
	var scene: Node3D = Node3D.new()
	add_child_autofree(scene)
	scene.set_script(load("res://tests/world/talk_stance_scene.gd"))
	var figure: Node3D = Node3D.new()
	scene.add_child(figure)
	var with_person: TownScene.Spot = TownScene.Spot.new()
	with_person.figure = figure
	var chest: TownScene.Spot = TownScene.Spot.new()
	scene.set("spots", [with_person, chest])
	assert_eq(TownPlayer.people_of(scene), [figure] as Array[Node3D], "a chest or a door has no figure and is not a person")
