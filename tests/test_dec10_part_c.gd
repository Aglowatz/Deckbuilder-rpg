extends GutTest
## Dec 10 (Part C): in the D.N.A. Trey Pickett stands in the Breakroom on the left of the lobby, clear of the Rift station (he stood on
## top of it), on open ground, with room round him.


func test_trey_stands_in_the_breakroom_clear_of_the_rift_station() -> void:
	var layout: DnaLayout = DnaLayout.new()
	layout.build()
	var spawn: Vector3 = layout.anchors["spawn"] as Vector3
	var trey: Vector3 = spawn + DraftHost.offset_for("necrocrat")
	var station: Vector3 = layout.anchors[FastTravel.ANCHOR] as Vector3
	assert_gt(Vector2(trey.x - station.x, trey.z - station.z).length(), 20.0, "far from the Rift station (he stood 1.3 m from it)")
	var breakroom: Rect2 = Rect2(18.0, 48.0, 17.0, 12.0)
	assert_true(breakroom.grow(-1.5).has_point(Vector2(trey.x, trey.z)), "inside the Breakroom, off its walls: %s" % str(trey))
	assert_lt(trey.x, spawn.x, "on the left of where the hero arrives")
	for name: String in ["coffee", "barnaby", "heal", "time_clock", "suggestion", "breakroom_center"]:
		var other: Vector3 = layout.anchors[name] as Vector3
		assert_gt(Vector2(trey.x - other.x, trey.z - other.z).length(), 3.2, "not on top of %s" % name)
	# his talk spot is a step in front of him (south, toward the camera), inside the room too
	var spot: Vector3 = spawn + (DraftHost.spot_entry("necrocrat")["offset"] as Vector3)
	assert_true(breakroom.grow(-1.0).has_point(Vector2(spot.x, spot.z)))


func test_his_spot_is_walkable_in_the_built_zone() -> void:
	var holder: Node3D = Node3D.new()
	add_child_autofree(holder)
	var dna: DnaBuilder = DnaBuilder.new()
	dna.build(holder)
	var trey: Vector3 = dna.anchor("spawn") + DraftHost.offset_for("necrocrat")
	assert_true(dna.is_walkable(trey, 0.4), "open ground where he stands")
	assert_true(dna.is_walkable(trey + Vector3(0, 0, 1.2), 0.4), "and where the hero stands to talk to him")
	for step: Vector3 in [Vector3(1.3, 0, 0), Vector3(-1.3, 0, 0), Vector3(0, 0, 1.3), Vector3(0, 0, -1.3)]:
		assert_true(dna.is_walkable(trey + step, 0.3), "1.3 m clear all round: %s" % str(step))


func test_the_other_zones_keep_their_spots() -> void:
	assert_eq(DraftHost.offset_for("beefcake"), Vector3(6.8, 0.0, -15.5))  # Dec 26: 1.8 m east, clear of the sign board in front of him
	assert_eq(DraftHost.offset_for("gourmand"), Vector3(-5.5, 0.0, -13.5))
	assert_eq(DraftHost.offset_for("refusemancer"), Vector3(8.0, 0.0, -11.0))


func test_the_npc_probe_checks_the_rift_station() -> void:
	var probe: String = FileAccess.get_file_as_string("res://tools/npc_visibility_probe.gd")
	assert_string_contains(probe, "func _station_clearance(")
	assert_string_contains(probe, "const STATION_CLEARANCE: float = 2.5")
