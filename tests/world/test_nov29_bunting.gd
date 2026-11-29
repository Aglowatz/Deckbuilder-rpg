extends GutTest
## Nov 29 (Part A.1): every string of flags runs from one fixing to the next, attached at both ends, with one sag and one spacing
## (`Bunting`), and `BuntingCheck` can tell when an end meets nothing. The freed zones' hub bunting was one pole with five loose flags.

const ZONES: Array[String] = ["beefcake", "gourmand", "necrocrat", "refusemancer"]


func test_a_rope_starts_and_ends_on_its_fixings_and_sags_by_one_share() -> void:
	for pair: Array in [[Vector3(0, 4, 0), Vector3(8.8, 4, 0)], [Vector3(-3, 5, 2), Vector3(9, 6.5, -4)], [Vector3(1, 3, 1), Vector3(1.5, 3, 5)]]:
		var from: Vector3 = pair[0] as Vector3
		var to: Vector3 = pair[1] as Vector3
		var rope: PackedVector3Array = Bunting.rope(from, to, 16)
		assert_almost_eq(rope[0].distance_to(from), 0.0, 0.0001, "it starts on its first fixing")
		assert_almost_eq(rope[rope.size() - 1].distance_to(to), 0.0, 0.0001, "and ends on its second")
		var middle: Vector3 = Bunting.point(from, to, 0.5)
		assert_almost_eq(from.lerp(to, 0.5).y - middle.y, from.distance_to(to) * Bunting.SAG_RATIO, 0.0001, "the same share of sag for every span")
		for index: int in range(1, rope.size() - 1):
			assert_lt(rope[index].y, from.lerp(to, float(index) / 16.0).y, "it hangs below the straight line")


func test_pennants_hang_on_the_rope_at_even_spacing_from_end_to_end() -> void:
	var from: Vector3 = Vector3(2, 4.6, 1)
	var to: Vector3 = Vector3(10.8, 4.6, 1)
	var width: float = 0.44
	var slots: Array[Dictionary] = Bunting.slots(from, to, width)
	assert_eq(slots.size(), roundi(8.8 / (width * Bunting.GAP_RATIO)))
	var step: float = ((slots[1]["at"] as Vector3).x - (slots[0]["at"] as Vector3).x)
	for index: int in range(slots.size()):
		var at: Vector3 = slots[index]["at"] as Vector3
		assert_almost_eq(at.x, from.x + step * (float(index) + 0.5), 0.001, "pennant %d sits a whole step from its neighbours" % index)
		var t: float = (at.x - from.x) / (to.x - from.x)
		assert_almost_eq(at.y, Bunting.point(from, to, t).y, 0.001, "on the rope itself")
		var corners: Array[Vector3] = Bunting.pennant(slots[index], width, 0.56)
		for corner: Vector3 in [corners[0], corners[1]]:
			var ct: float = (corner.x - from.x) / (to.x - from.x)
			assert_lt(absf(corner.y - Bunting.point(from, to, ct).y), 0.03, "its top edge follows the rope")
		assert_almost_eq(corners[2].y, at.y - 0.56, 0.001)
	# the first and the last sit half a step inside the poles: no pennant past an end, no bare stretch
	assert_almost_eq((slots[0]["at"] as Vector3).x - from.x, step * 0.5, 0.001)
	assert_almost_eq(to.x - (slots[slots.size() - 1]["at"] as Vector3).x, step * 0.5, 0.001)


func _presence(zone_id: String) -> Node3D:
	var parent: Node3D = Node3D.new()
	add_child_autofree(parent)
	var def: ZoneDef = ZoneDefs.get_def(zone_id)
	RulerPresence.build(parent, ZoneMap.new(), def, ZoneStoryText.for_zone(zone_id), Vector3(50, 0, 60), true)
	return parent


func test_every_freed_zones_bunting_runs_from_pole_to_pole() -> void:
	for zone_id: String in ZONES:
		var parent: Node3D = _presence(zone_id)
		var bunting: Node3D = parent.get_node("%s/%s" % [RulerPresence.BANNERS_NAME, RulerPresence.BUNTING_NAME]) as Node3D
		assert_not_null(bunting, "%s: the freed zone has its bunting" % zone_id)
		var rows: Array[Dictionary] = BuntingCheck.check_all(parent)
		assert_gt(rows.size(), 0, "%s: at least one string" % zone_id)
		for row: Dictionary in rows:
			assert_true(bool(row["ok"]), "%s: both ends meet a pole (gaps %.2f and %.2f m)" % [zone_id, float(row["gap_from"]), float(row["gap_to"])])
			assert_lte(float(row["span"]), RulerPresence.BUNTING_MAX_SPAN + 0.5, "%s: no string longer than one span" % zone_id)
		# every banner spot's pole carries a string: none stands alone with flags trailing from it
		var def: ZoneDef = ZoneDefs.get_def(zone_id)
		for offset: Vector3 in def.banner_offsets:
			var foot: Vector3 = Vector3(50, 0, 60) + offset
			var held: bool = false
			for row: Dictionary in rows:
				for end: Vector3 in [row["from"] as Vector3, row["to"] as Vector3]:
					if Vector2(end.x - foot.x, end.z - foot.z).length() < 0.2:
						held = true
			assert_true(held, "%s: the pole at %s holds a string" % [zone_id, str(offset)])


func test_the_endless_buffets_two_poles_share_one_string() -> void:
	var def: ZoneDef = ZoneDefs.get_def(BuffetZone.ID)
	var spans: Array[Array] = RulerPresence.bunting_spans(def, Vector3.ZERO, ZoneMap.new())
	assert_eq(spans.size(), 1, "one string between the two poles of the owner's shot")
	assert_almost_eq(((spans[0][0] as Vector3) - def.banner_offsets[0]).length(), 0.0, 0.01)
	assert_almost_eq(((spans[0][1] as Vector3) - def.banner_offsets[1]).length(), 0.0, 0.01)


func test_poles_too_far_apart_each_get_a_second_pole() -> void:
	var def: ZoneDef = ZoneDef.new()
	def.banner_offsets = [Vector3(-12, 0, 6), Vector3(12, 0, 6)] as Array[Vector3]
	var spans: Array[Array] = RulerPresence.bunting_spans(def, Vector3.ZERO, ZoneMap.new())
	assert_eq(spans.size(), 2)
	for span: Array in spans:
		assert_almost_eq((span[0] as Vector3).distance_to(span[1] as Vector3), RulerPresence.BUNTING_PARTNER, 0.01)
	def.bunting_partner_offsets = [Vector3(-12, 0, 2), Vector3(12, 0, 2)] as Array[Vector3]
	spans = RulerPresence.bunting_spans(def, Vector3.ZERO, ZoneMap.new())
	assert_almost_eq(((spans[0][1] as Vector3) - Vector3(-12, 0, 2)).length(), 0.0, 0.01, "or the spot the zone names")


func _all_ok(root: Node3D, what: String, least: int = 1) -> void:
	var rows: Array[Dictionary] = BuntingCheck.check_all(root)
	assert_gte(rows.size(), least, "%s: its strings are recorded" % what)
	for row: Dictionary in rows:
		assert_true(bool(row["ok"]), "%s: both ends of %s meet something solid (gaps %.2f and %.2f m)" % [what, str(row["node"]), float(row["gap_from"]), float(row["gap_to"])])


func test_the_bridges_shacks_and_arches_hang_their_strings_from_both_ends() -> void:
	var buffet_bridge: Node3D = BuffetLandmarks.entrance_bridge(12.0, 4.4)
	add_child_autofree(buffet_bridge)
	_all_ok(buffet_bridge, "the Buffet's bridge gate")
	var heap_bridge: Node3D = HeapLandmarks.entrance_bridge(10.0, 4.0)
	add_child_autofree(heap_bridge)
	_all_ok(heap_bridge, "the Dump's bridge gate")
	var shack: Node3D = HeapKitProps.shack(Vector3(7.0, 4.8, 4.6), 0, "ICON-ENERGY-R")
	add_child_autofree(shack)
	_all_ok(shack, "a Dump shack")
	var shed: Node3D = CapitalDistricts.tram_shed(Vector3(18.0, 7.0, 8.0), true)
	add_child_autofree(shed)
	_all_ok(shed, "the restored tram shed", 3)
	var kitchen: Node3D = BuffetLandmarks.build({"id": "BUFF-HERO-TEST-KITCHEN", "size": [60.0, 34.0, 30.0]})
	add_child_autofree(kitchen)
	_all_ok(kitchen, "the Test Kitchen's gate", 2)


func test_the_buffet_bridges_pennants_sit_on_the_rope() -> void:
	# before: a straight rod with the pennants sagging up to 0.25 m beneath it
	var bridge: Node3D = BuffetLandmarks.entrance_bridge(12.0, 4.4)
	add_child_autofree(bridge)
	var strings: Array[Dictionary] = Bunting.strings_under(bridge)
	assert_eq(strings.size(), 1)
	var from: Vector3 = strings[0]["from"] as Vector3
	var to: Vector3 = strings[0]["to"] as Vector3
	var cloth: MeshInstance3D = bridge.get_node("Bunting") as MeshInstance3D
	var faces: PackedVector3Array = cloth.mesh.get_faces()
	assert_gt(faces.size(), 0)
	var lowest: float = INF
	for corner: Vector3 in faces:
		var world: Vector3 = cloth.global_transform * corner
		assert_true(BuntingCheck.in_curtain(world, from, to), "every corner of the cloth mesh hangs under the rope, between the posts")
		lowest = minf(lowest, world.y)
	assert_almost_eq(lowest, Bunting.point(from, to, 0.5).y - 0.55, 0.12, "the lowest tip is a pennant's drop under the sagging rope")


func test_the_check_fails_a_string_that_stops_short() -> void:
	# the old freed-zone bunting in miniature: one pole, the string's far end in the air
	var root: Node3D = Node3D.new()
	add_child_autofree(root)
	var poles: KitMesh = KitMesh.new()
	poles.set_material("wood", StandardMaterial3D.new())
	poles.tube("wood", Vector3.ZERO, Vector3(0, 4, 0), 0.08, 8, true)
	Bunting.kit(poles, "wood", ["wood"] as Array[String], Vector3(0, 3.95, 0), Vector3(3, 3.95, 0), 0.4, 0.5)
	root.add_child(poles.instance("Poles"))
	Bunting.record(root, Vector3(0, 3.95, 0), Vector3(3, 3.95, 0))
	var rows: Array[Dictionary] = BuntingCheck.check_all(root)
	assert_eq(rows.size(), 1)
	assert_lte(float(rows[0]["gap_from"]), BuntingCheck.TOLERANCE, "the end at the pole is held")
	assert_gt(float(rows[0]["gap_to"]), BuntingCheck.TOLERANCE, "the loose end is caught (its own rope and pennants do not count)")
	assert_false(bool(rows[0]["ok"]))
