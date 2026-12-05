extends GutTest
## Dec 5, Part D. D1: the wheel works' two side wheels are run by the Gainlands' own enemies as painted sprites (the jacked
## mountain goat = the Quota Spotter, the hamster = the Sprinting Energy Sprite), sized to their wheel, running on the spot;
## the ball built from two boulders is gone. D2: Gary is stuck on his bench: his sprite shows one drawing always, before and
## after his quest, whatever the hero and the camera do. No other NPC is drawn seated or stuck.

var builder: GainlandsBuilder


func before_all() -> void:
	var host: Node3D = Node3D.new()
	add_child(host)
	builder = GainlandsBuilder.new()
	builder.build(host)


func after_all() -> void:
	builder.root.get_parent().queue_free()


func before_each() -> void:
	Session.save_enabled = false


func _meshes(node: Node) -> int:
	return node.find_children("*", "MeshInstance3D", true, false).size()


func test_a_wheel_with_a_runner_has_a_place_for_it_and_no_ball() -> void:
	var plain: Node3D = GainlandsProps.wheel(4.2, false)
	var with_runner: Node3D = GainlandsProps.wheel(4.2, true)
	autofree(plain)
	autofree(with_runner)
	assert_false(with_runner.has_meta("bobber"), "the boulder hamster is gone")
	assert_eq(_meshes(with_runner), _meshes(plain), "no boulders: the same wheel, plus a marked place")
	assert_true(with_runner.has_meta("runner_spot"))
	var spot: Node3D = with_runner.get_meta("runner_spot") as Node3D
	assert_almost_eq(spot.position.y, 0.5 + 0.24, 0.01, "on the floor of the drum, under the axle")
	assert_almost_eq(spot.position.x, 0.0, 0.001)
	assert_false(plain.has_meta("runner_spot"), "the wheel you run yourself has no runner")


func test_the_two_side_wheels_are_run_by_the_goat_and_the_hamster() -> void:
	assert_eq(builder.wheel_runners.size(), 2, "the wheel works' two side wheels")
	var seen: Dictionary = {}
	for entry: Array in builder.wheel_runners:
		var actor: SpriteActor = entry[0] as SpriteActor
		assert_not_null(actor)
		seen[actor.character] = actor
	assert_true(seen.has("FOE_QUOTA_SPOTTER"), "the jacked mountain goat (the Quota Spotter)")
	assert_true(seen.has("FOE_SPRINTING_ENERGY_SPRITE"), "the hamster (the Sprinting Energy Sprite)")
	for id: Variant in GainlandsBuilder.WHEEL_RUNNERS.values():
		assert_true(SpriteLibrary.has_character(str(id)), "%s is an imported sprite set" % id)
		assert_true(GainlandsEnemies.IDS.size() == 3, "the area's roaming enemies")
	assert_false((SpriteLibrary.info("FOE_QUOTA_SPOTTER").get("walk_dirs", []) as Array).is_empty(), "the goat has walk frames: it runs")
	assert_true((SpriteLibrary.info("FOE_SPRINTING_ENERGY_SPRITE").get("walk_dirs", []) as Array).is_empty(), "the hamster is drawn standing only: it hops")


func test_each_runner_stands_inside_its_wheel_and_fits_it() -> void:
	var wheels: Array[Node3D] = []
	for node: Node in builder.root.get_children():
		if node is Node3D and node.has_meta("runner_spot"):
			wheels.append(node as Node3D)
	assert_eq(wheels.size(), 2)
	for entry: Array in builder.wheel_runners:
		var actor: SpriteActor = entry[0] as SpriteActor
		var home: Node3D = null
		for wheel: Node3D in wheels:
			if Vector2(wheel.position.x - actor.position.x, wheel.position.z - actor.position.z).length() < 0.05:
				home = wheel
		assert_not_null(home, "%s stands under the axle of a wheel" % actor.character)
		if home == null:
			continue
		var radius: float = float(home.get_meta("radius")) * home.scale.x
		var room: float = 2.0 * GainlandsProps.drum_inner_radius(float(home.get_meta("radius"))) * home.scale.x
		var floor_y: float = home.position.y + (radius + 0.5 * home.scale.x) - room * 0.5
		assert_almost_eq(actor.position.y, floor_y, 0.05, "its feet are on the drum's floor")
		var height: float = GainlandsBuilder.wheel_runner_natural_height(actor.character) * actor.scale.y / actor.natural_scale
		assert_between(height, room * 0.3, room * 0.6, "%s is %.1f m tall in %.1f m of room: it fits, and it is not lost in it" % [actor.character, height, room])
		assert_gt(height, 1.8, "a colossal wheel's runner is bigger than the hero")
		# it faces along the wheel (across its axle), never out of the side
		var facing: Vector3 = Vector3(sin(actor.rotation.y), 0.0, cos(actor.rotation.y))
		var axle: Vector3 = home.transform.basis.orthonormalized() * Vector3(0, 0, 1)
		assert_almost_eq(absf(facing.dot(axle)), 0.0, 0.01)


func test_the_runners_run_and_keep_pace_with_the_wheel() -> void:
	await wait_frames(3)
	builder.wheel_speed = 0.45
	builder.animate(0.1)
	var goat: SpriteActor = null
	var hamster: SpriteActor = null
	var hamster_floor: float = 0.0
	for entry: Array in builder.wheel_runners:
		if (entry[0] as SpriteActor).character == "FOE_QUOTA_SPOTTER":
			goat = entry[0] as SpriteActor
		else:
			hamster = entry[0] as SpriteActor
			hamster_floor = float(entry[1])
	assert_not_null(goat.sprite)
	var slow: float = goat.sprite.run_cycles
	assert_gt(slow, 0.9, "the goat runs on the spot")
	assert_false(goat.sprite.footsteps, "no footstep sounds from inside the wheel")
	builder.wheel_speed = 1.8
	builder.animate(0.1)
	assert_gt(goat.sprite.run_cycles, slow, "faster when the wheel is powered")
	var highest: float = 0.0
	for _step: int in range(30):
		builder.animate(0.03)
		highest = maxf(highest, hamster.position.y - hamster_floor)
		assert_gte(hamster.position.y, hamster_floor - 0.001, "it never sinks through the floor")
	assert_gt(highest, 0.08, "the hamster hops along")
	assert_eq(hamster.sprite.run_cycles, 0.0)


# ---- D2: Gary ------------------------------------------------------------------------------------------------------------------------


func test_garys_entry_is_marked_still_and_no_other_is() -> void:
	var still: Array[String] = []
	for zone_id: String in ZoneDefs.all_ids():
		var def: ZoneDef = ZoneDefs.get_def(zone_id)
		if def == null:
			continue
		for entry: Dictionary in def.npcs + def.freed_npcs:
			if bool(entry.get("still", false)):
				still.append("%s/%s" % [zone_id, str(entry["id"])])
			# a figure with a lying or sitting pose is a stuck one: it must be marked
			if str(entry.get("anim", "")).begins_with("Lie") or str(entry.get("anim", "")).begins_with("Sit"):
				assert_true(bool(entry.get("still", false)), "%s/%s lies or sits: it does not turn" % [zone_id, str(entry["id"])])
	assert_eq(still, ["beefcake/gary"] as Array[String], "Gary is the only figure drawn stuck to something")


func _gainlands(quest_done: bool) -> GainlandsScene:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	if quest_done:
		Session.set_flag(GainlandsZone.FLAG_SPOTTED)
	var scene: GainlandsScene = (load("res://scenes/gainlands_zone.tscn") as PackedScene).instantiate() as GainlandsScene
	scene.screenshot_prepare({"nohud": "true"})
	add_child_autofree(scene)
	return scene


func _gary_never_turns(quest_done: bool) -> void:
	var scene: GainlandsScene = _gainlands(quest_done)
	await wait_frames(4)
	var gary: SpriteActor = scene._npcs.get("gary") as SpriteActor
	assert_not_null(gary, "Gary is a painted figure")
	if gary == null:
		return
	assert_true(gary.still)
	var yaw: float = gary.rotation.y
	var frames: Dictionary = {}
	# the hero walks all the way round him, close enough for anyone else to turn and look
	for step: int in range(12):
		var angle: float = TAU * float(step) / 12.0
		scene.player.position = gary.position + Vector3(sin(angle), 0.0, cos(angle)) * 1.6
		await wait_frames(3)
		frames[gary.sprite.current_key] = true
		assert_false(gary.sprite.current_flip, "never mirrored")
		assert_almost_eq(gary.rotation.y, yaw, 0.0001, "he does not turn to the hero (step %d)" % step)
	assert_eq(frames.keys(), ["FRONT_IDLE"], "one drawing from every side")
	# talking to him turns the hero, not him, and shows no other pose
	scene._face_npc("gary")
	gary.talking = true
	await wait_frames(3)
	assert_almost_eq(gary.rotation.y, yaw, 0.0001, "a conversation does not turn him")
	assert_eq(gary.sprite.current_key, "FRONT_IDLE")
	gary.talking = false
	# the camera moving round him changes nothing either
	var camera: Camera3D = scene.get_viewport().get_camera_3d()
	if camera != null:
		var home: Vector3 = camera.global_position
		for side: Vector3 in [Vector3(12, 0, 0), Vector3(-12, 0, 0), Vector3(0, 0, -25)]:
			camera.global_position = home + side
			await wait_frames(2)
			assert_eq(gary.sprite.current_key, "FRONT_IDLE", "the same drawing from the camera's other sides")
		camera.global_position = home


func test_gary_never_turns_before_his_quest() -> void:
	await _gary_never_turns(false)


func test_gary_never_turns_after_his_quest() -> void:
	await _gary_never_turns(true)


func test_everyone_else_still_turns_to_the_hero() -> void:
	var scene: GainlandsScene = _gainlands(false)
	await wait_frames(4)
	var other: SpriteActor = null
	for id: Variant in scene._npcs.keys():
		var actor: SpriteActor = scene._npcs[id] as SpriteActor
		if actor != null and not actor.still:
			other = actor
			break
	assert_not_null(other, "a standing painted NPC")
	if other == null:
		return
	assert_false(other.still)
	var before: float = other.rotation.y
	scene.player.position = other.position + Vector3(sin(before + 2.0), 0.0, cos(before + 2.0)) * 1.5
	await wait_seconds(0.6)
	assert_ne(snappedf(other.rotation.y, 0.01), snappedf(before, 0.01), "a standing NPC turns towards the hero as before")


func test_a_still_actor_alone_shows_only_its_front_drawing() -> void:
	var actor: SpriteActor = NpcSprites.make_actor("GARY")
	actor.still = true
	add_child_autofree(actor)
	await wait_frames(2)
	for yaw: float in [0.0, 1.2, 2.4, 3.6, 5.0]:
		actor.rotation.y = yaw
		actor.talking = true
		actor.step(0.1)
		assert_eq(actor.sprite.forced_key, SpriteActor.STILL_FRAME)
	actor.still = false
	actor.step(0.1)
	assert_eq(actor.sprite.forced_key, "", "and an actor freed again moves as the others do")
