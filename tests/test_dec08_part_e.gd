extends GutTest
## Dec 8 (Part E): Trey Pickett stands clear of the Rip station in the Verdant Dump; the Bloodsand Boots (whenever you are dealt
## damage, draw a card) are drafted only at the High Rollers table, by the player and by the opponents alike.

const P := Affinity.Type
const BOOTS: String = "bloodsand_boots"
const OTHER_KINDS: Array[String] = [DraftArena.KIND_ZONE, DraftArena.KIND_OPEN, DraftArena.KIND_PAIR, DraftArena.KIND_TRIO, DraftArena.KIND_QUAD, DraftArena.KIND_DAILY, DraftArena.KIND_DUNGEON, DraftArena.KIND_MYSTERY, DraftArena.KIND_HALLS]


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	for zone_id: String in ["beefcake", "gourmand", "necrocrat"]:
		Session.flags[str(ZoneCompletion.flag_name(zone_id))] = true
	Session.flags[str(MultiPathLock.FLAG_UNLOCKED)] = true


# ---- E1 ---------------------------------------------------------------------------------------------------------------------------


func test_trey_stands_a_comfortable_distance_from_the_rip_station_in_the_dump() -> void:
	var holder: Node3D = Node3D.new()
	add_child_autofree(holder)
	var heap: HeapBuilder = HeapBuilder.new()
	heap.build(holder)
	var spawn: Vector3 = heap.anchor("spawn")
	var trey: Vector3 = spawn + DraftHost.offset_for("refusemancer")
	var station: Vector3 = heap.anchor("rift_station")
	assert_gt(Vector2(trey.x - station.x, trey.z - station.z).length(), 10.0, "well clear of the Rift station (he stood 3 m from it)")
	assert_lt(Vector2(trey.x - spawn.x, trey.z - spawn.z).length(), 16.0, "still near where the hero arrives")
	assert_true(heap.is_walkable(trey, 0.4), "on open ground")
	for name: String in ["marigold", "compost_bin", "trough", "heal", "wren", "hub"]:
		var other: Vector3 = heap.anchor(name)
		assert_gt(Vector2(trey.x - other.x, trey.z - other.z).length(), 3.2, "not on top of %s" % name)


# ---- E2 ---------------------------------------------------------------------------------------------------------------------------


func test_it_is_the_piece_that_draws_when_you_take_damage() -> void:
	var piece: EquipmentData = Session.content.equipment_piece(BOOTS)
	assert_not_null(piece)
	assert_eq(piece.source_name, "Bloodsand Boots")
	assert_string_contains(piece.description, "Whenever you are dealt damage, draw a card")


func test_the_rule_keeps_the_boots_to_the_high_rollers_table_for_everyone() -> void:
	for kind: String in OTHER_KINDS:
		assert_true(DraftRules.equipment_excluded(kind).has(BOOTS), "not in the player's offers at a %s draft" % kind)
		assert_true(DraftRules.rival_equipment_excluded(kind).has(BOOTS), "nor an opponent's at a %s draft" % kind)
	assert_false(DraftRules.equipment_excluded(DraftArena.KIND_HIGH).has(BOOTS), "the player may draft them at High Rollers")
	assert_false(DraftRules.rival_equipment_excluded(DraftArena.KIND_HIGH).has(BOOTS), "and so may the opponents there")
	assert_true(DraftRules.rival_equipment_excluded(DraftArena.KIND_ZONE).has("hover_boots"), "the Hover Boots' rule is still there")
	assert_false(DraftRules.equipment_excluded(DraftArena.KIND_ZONE).has("hover_boots"), "and still only for opponents")
	assert_false(DraftRules.banned("banned_equipment").has(BOOTS), "limited to a table, not banned")


## Every equipment offer the player sees in one whole draft (always taking the first option).
func _offers(challenge: String, seed_value: int) -> Array[String]:
	var seen: Array[String] = []
	var state: DraftState = DraftEngine.start(Session.content, challenge, [int(P.BEEFCAKE), int(P.NECROCRAT)] as Array[int], 16, seed_value, true, true)
	var guard: int = 0
	while state.phase == DraftState.PHASE_PICK and guard < 120:
		guard += 1
		if str(state.offer.get("kind", "")) == DraftEngine.KIND_EQUIPMENT:
			for id: Variant in state.offer["options"] as Array:
				seen.append(str(id))
		DraftEngine.pick(Session.content, state, 0)
	return seen


func test_the_player_is_offered_the_boots_only_at_high_rollers() -> void:
	for challenge: String in ["zone:beefcake", DraftArena.CLASSIC_ID, DraftArena.daily_id(), DraftArena.MYSTERY_ID]:
		var equipment_offers: int = 0
		for seed_value: int in range(1, 61):
			var seen: Array[String] = _offers(challenge, seed_value * 131)
			equipment_offers += seen.size()
			assert_false(seen.has(BOOTS), "%s, seed %d: the Bloodsand Boots are never offered" % [challenge, seed_value])
		assert_gt(equipment_offers, 0, "%s: the drafts did offer equipment" % challenge)
	var found: bool = false
	for seed_value: int in range(1, 401):
		if _offers(DraftArena.HIGH_ID, seed_value * 131).has(BOOTS):
			found = true
			break
	assert_true(found, "at High Rollers the boots do come up")


func test_opponents_wear_the_boots_only_at_high_rollers() -> void:
	var tables: Dictionary = {"zone:beefcake": false, DraftArena.CLASSIC_ID: false, DraftArena.daily_id(): false, DraftArena.MYSTERY_ID: false}
	for challenge: String in tables.keys():
		for seed_value: int in range(1, 41):
			var state: DraftState = DraftState.new()
			state.challenge_id = challenge
			state.paths = [int(P.BEEFCAKE)] as Array[int]
			state.level = 16
			state.max_paths = 4
			state.seed = seed_value * 977
			for index: int in range(3):
				var rival: Dictionary = DraftRivals.build(Session.content, state, "rollo", "A rival", "aggressive", index)
				assert_false((rival["equipment"] as Array).has(BOOTS), "%s: no opponent wears the Bloodsand Boots" % challenge)
	# their offers at High Rollers can hold the boots (the pool the rival's offer is drawn from)
	var slot: int = int(Session.content.equipment_piece(BOOTS).slot)
	var ids: Array[String] = []
	for piece: EquipmentData in DraftEngine.equipment_pool(Session.content, slot, [] as Array[int], 99, DraftRules.rival_equipment_excluded(DraftArena.KIND_HIGH)):
		ids.append(piece.id)
	assert_true(ids.has(BOOTS), "a High Rollers opponent's pool holds them")
	for path: String in ["res://data/dungeons/dungeon_content.json", "res://data/encounters/modifiers.json", "res://data/encounters/encounter_scripts.json"]:
		assert_false(FileAccess.get_file_as_string(path).contains(BOOTS), "%s gives no hand-made foe the boots" % path.get_file())
