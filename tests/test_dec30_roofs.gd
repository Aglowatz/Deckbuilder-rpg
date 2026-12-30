extends GutTest
## Dec 30 (Part C): roofs fade smoothly as a whole (no hole, no dither), a house right under the lens fades too (the arrival
## view in Crosspath), the Undercroft cottage is solid out to its eaves, a zone's name is printed once on arrival, and the town
## shows a small road caption instead of a zone's title. The pictures are in docs/critic/after.


func _fader(lens: Vector3, hero_at: Vector3, box_size: Vector3, box_at: Vector3) -> Array:
	var root: Node3D = Node3D.new()
	add_child_autofree(root)
	var camera: Camera3D = Camera3D.new()
	root.add_child(camera)
	camera.position = lens
	var hero: Node3D = Node3D.new()
	root.add_child(hero)
	hero.position = hero_at
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = box_size
	var house: MeshInstance3D = MeshInstance3D.new()
	house.name = "House"
	house.mesh = mesh
	root.add_child(house)
	house.position = box_at + Vector3(0.0, box_size.y * 0.5, 0.0)
	var fader: OcclusionFader = OcclusionFader.new()
	fader.camera = camera
	fader.hero = hero
	fader.root = root
	fader.set_process(false)
	root.add_child(fader)
	fader.scan_now()
	return [fader, house]


func _run(fader: OcclusionFader, seconds: float) -> void:
	for _step: int in range(int(ceilf(seconds / 0.05))):
		fader._process(0.05)


func test_a_house_that_hides_the_hero_fades_as_a_whole_to_a_fifth_in_about_0_4_seconds() -> void:
	var made: Array = _fader(Vector3(0.0, 9.0, 17.0), Vector3.ZERO, Vector3(8.0, 6.0, 5.0), Vector3(0.0, 0.0, 6.0))
	var fader: OcclusionFader = made[0] as OcclusionFader
	var house: MeshInstance3D = made[1] as MeshInstance3D
	_run(fader, 0.2)
	assert_between(house.transparency, 0.05, 0.75, "half way: easing, no pop")
	_run(fader, 0.3)
	assert_almost_eq(house.transparency, OcclusionFader.ROOF_FADE, 0.01, "faded after about 0.4 s")
	assert_almost_eq(1.0 - house.transparency, 0.2, 0.05, "about 20 % opacity")
	# the hero walks clear: it fades back to solid (and to the solid pipeline: transparency exactly 0)
	fader.hero.position = Vector3(12.0, 0.0, 6.0)
	fader.camera.position = Vector3(12.0, 9.0, 23.0)
	_run(fader, 1.2)
	assert_eq(house.transparency, 0.0, "solid again")


func test_a_house_right_under_the_lens_fades_even_with_the_hero_in_plain_view() -> void:
	# the critic's arrival in Crosspath: the hero 12 m up the road, a shop's roof under the lens on one side of the road
	var made: Array = _fader(Vector3(0.0, 10.0, 12.0), Vector3.ZERO, Vector3(8.0, 7.0, 6.0), Vector3(-6.5, 0.0, 10.0))
	var fader: OcclusionFader = made[0] as OcclusionFader
	var house: MeshInstance3D = made[1] as MeshInstance3D
	_run(fader, 1.0)
	assert_almost_eq(house.transparency, OcclusionFader.ROOF_FADE, 0.01, "the foreground roof fades")
	# the same house well to the side of the lens is left alone
	var far: Array = _fader(Vector3(0.0, 10.0, 12.0), Vector3.ZERO, Vector3(8.0, 7.0, 6.0), Vector3(-16.0, 0.0, 10.0))
	_run(far[0] as OcclusionFader, 1.0)
	assert_eq((far[1] as MeshInstance3D).transparency, 0.0, "a house 12 m to the side stays solid")


func test_only_house_sized_things_near_the_lens_count_as_foreground() -> void:
	var under: Vector2 = Vector2(0.0, 10.0)
	assert_true(OcclusionFader.crowds_lens(AABB(Vector3(-10.5, 0, 7), Vector3(8, 7, 6)), under, 10.0), "a shop beside the lens")
	assert_false(OcclusionFader.crowds_lens(AABB(Vector3(-200, 0, 7), Vector3(400, 12, 6)), under, 10.0), "a city wall is not a house")
	assert_false(OcclusionFader.crowds_lens(AABB(Vector3(-10.5, 0, 7), Vector3(8, 2.0, 6)), under, 10.0), "a low shed far under the lens")
	assert_false(OcclusionFader.crowds_lens(AABB(Vector3(-30, 0, 7), Vector3(8, 7, 6)), under, 10.0), "a house down the street")


func test_names_and_prompts_are_screen_ui_drawn_over_any_roof() -> void:
	var labels: NpcLabels = NpcLabels.new()
	autofree(labels)
	assert_true(labels is CanvasLayer, "NPC names are a canvas layer: nothing in the world, faded or not, is drawn over them")


func test_the_undercroft_cottage_is_solid_out_to_its_eaves() -> void:
	assert_gte(UndercroftHouse.EAVES, 0.4)
	var probe: GDScript = load("res://tools/collision_probe.gd") as GDScript
	var spots: Array = (probe.get_script_constant_map()["NO_STANDING"] as Dictionary).get("town", []) as Array
	assert_gte(spots.size(), 5, "the collision probe checks the cottage's middle and its four eaves")
	# the same circles the town gets: every probe spot is inside one of them
	var spec: Dictionary = BuildingPresets.spec("cottage", {})
	for spot: Array in spots:
		var at: Vector3 = spot[1] as Vector3
		var blocked: bool = false
		for circle: Vector3 in BuildingKit.obstacle_circles(spec, UndercroftHouse.EAVES):
			var centre: Vector2 = Vector2(TownLayout.ARENA_CENTER.x + circle.x, TownLayout.ARENA_CENTER.z + circle.y)
			if centre.distance_to(Vector2(at.x, at.z)) < circle.z + StorybookScale.BODY_RADIUS:
				blocked = true
		assert_true(blocked, str(spot[0]))


func test_a_zone_prints_its_name_once_and_the_town_shows_a_road_caption() -> void:
	assert_true(ZoneScene.names_the_zone("The Gainlands", "The Gainlands"))
	assert_true(ZoneScene.names_the_zone("the gainlands", "The Gainlands"))
	assert_false(ZoneScene.names_the_zone("The Iron Yard", "The Gainlands"))
	var source: String = FileAccess.get_file_as_string("res://world/zone/zone_scene.gd")
	assert_string_contains(source, "if arriving or names_the_zone", "the first area of an arrival is never announced under the title card")
	assert_eq(TownScene.passage_caption("The Verdant Dump"), "Road to the Verdant Dump")
	assert_eq(TownScene.passage_caption("D.N.A."), "Road to D.N.A.")
	assert_lte(TownScene.PASSAGE_CAPTION_SIZE, 30, "a caption, not a title (it was 54)")
