extends GutTest
## Dec 16 (docs/prompts/fable_dec16_capital.md), Parts A, B1, B2, C5 and D1: the Capital's flat southern edge, the Old Service Tunnels
## open from the start and pointed out only once Kestrel tells of them, the Crease's tunnel coming up beside their mouth, plain compost
## heaps, the bigger wheels with their runners, Rollo's sixteen hours, no welcome pop-up, Bag of Rubbish and Rift-Empowered, the naming
## (Pathordia the country, Pathwork the use of the Paths, Path-ology its study) and Agnes Overdue the ghost.

var layout: CapitalLayout


func before_all() -> void:
	layout = CapitalLayout.new()
	layout.build()


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func _story() -> ZoneStoryText:
	return ZoneStoryText.for_zone(CapitalZone.ID)


# ---- A1: the southern edge --------------------------------------------------------------------------------------------------------

func test_the_land_south_of_the_outside_is_flat_and_the_camera_is_clamped_last() -> void:
	var holder: Node3D = Node3D.new()
	add_child_autofree(holder)
	var rim: CapitalRim = CapitalRim.build(holder, layout)
	var kestrel: Vector3 = layout.anchors["kestrel"] as Vector3
	for dx: int in [-30, -8, 0, 8, 30]:
		for south: int in [0, 1, 2, 5, 9, 14, 20]:
			var z: int = CapitalRim.south_edge() + south
			assert_lt(rim.height_at(int(kestrel.x) + dx, z), 0.01, "flat %d m south of the edge at x %d" % [south, int(kestrel.x) + dx])
	for x: int in range(0, 120, 6):
		assert_lt(rim.height_at(x, CapitalRim.south_edge() + 6), 0.01, "the whole southern edge is flat (x %d)" % x)
	var source: String = FileAccess.get_file_as_string("res://world/zone/zone_scene.gd")
	var bounds: int = source.find("_camera_soft_bounds(", source.find("func _update_camera"))
	assert_gt(bounds, 0)
	assert_gt(source.find("_camera_ground(target) + CAMERA_GROUND_CLEARANCE", bounds), bounds, "the lens is lifted over the ground AFTER the edge pull-in")


# ---- A2 + A3: the Old Service Tunnels --------------------------------------------------------------------------------------------

func test_the_old_service_tunnels_are_open_from_the_very_start() -> void:
	assert_true(Session.side_unlocked("S-CAP"), "no quest holds the key")
	assert_false(Session.side_unlocked("S-GOUR"), "the other side dungeons keep their locks")
	assert_not_null(QuestCatalog.find(ZoneQuestDefinitions.SIDE_CAP), "Kestrel's older quest is still there, and still pays")


func test_the_mouth_is_pointed_out_only_once_kestrel_has_told_of_it() -> void:
	assert_false(CapitalInteractables.tunnel_known({}, []), "a new game: nothing points at it")
	assert_false(CapitalScene.tunnel_known())
	assert_true(CapitalInteractables.tunnel_known({str(CapitalZone.FLAG_TUNNEL_TOLD): true}, []))
	assert_true(CapitalInteractables.tunnel_known({}, [CapitalZone.QUEST_PATROLS]), "a save that already handed in her three patrols")
	assert_true(CapitalInteractables.tunnel_known({}, [ZoneQuestDefinitions.SIDE_CAP]), "a save that did her older quest")
	assert_true(CapitalInteractables.tunnel_known({str(DungeonCatalog.side_unlock_flag("S-CAP")): true}, []))
	assert_true(CapitalInteractables.tunnel_known({"cap_mini_cleared": true}, []), "a save that cleared the tunnels")
	var patrols: QuestData = QuestCatalog.find(CapitalZone.QUEST_PATROLS)
	assert_not_null(patrols)
	assert_eq(patrols.giver_npc, CapitalZone.NPC_KESTREL)
	assert_true(patrols.reward_unlock_flags.has(str(CapitalZone.FLAG_TUNNEL_TOLD)), "handing in her three roamers sets the flag")
	var ready: Array = DungeonCatalog.text_lines("quest.cap_patrol_thinning.ready")
	assert_eq(ready.size(), 2)
	assert_string_contains(str(ready[1]), "old service tunnel")
	assert_string_contains(str(ready[1]), "sneak around")
	Session.set_flag(CapitalZone.FLAG_TUNNEL_TOLD)
	assert_true(CapitalScene.tunnel_known())


func test_the_zone_scene_keeps_a_quiet_spot_off_the_markers_the_map_and_the_arrow() -> void:
	var source: String = FileAccess.get_file_as_string("res://world/zone/zone_scene.gd")
	assert_string_contains(source, "if not def.poi_kinds.has(spot.id) or spot.quiet:")
	assert_string_contains(source, "if spot.id == spot_id and (_marker_spot_done(spot) or spot.quiet):")
	assert_string_contains(source, "spot.beacon.visible = shown")
	var spot: ZoneSpot = ZoneSpot.new()
	assert_false(spot.quiet)
	assert_eq(ZoneDefs.get_def(CapitalZone.ID).spot_def(CapitalZone.TUNNEL_SPOT).get("kind", ""), "mini_dungeon")


func test_the_crease_tunnel_comes_up_beside_the_old_service_tunnels_on_open_ground() -> void:
	var mouth: Vector3 = layout.anchors[CapitalZone.TUNNEL_SPOT] as Vector3
	var out: Vector3 = CapitalScene.tunnel_exit_spot(mouth)
	assert_gt(out.z, mouth.z + 2.5, "south of the mouth: he faces south, away from it")
	assert_lt(out.distance_to(mouth), 5.0, "and beside it")
	var radius: float = float(ZoneDefs.get_def(CapitalZone.ID).spot_def(CapitalZone.TUNNEL_SPOT).get("radius", 2.0))
	assert_gt(out.distance_to(mouth), radius, "outside the mouth's own prompt")
	for dx: int in range(-2, 3):
		for dz: int in range(-1, 3):
			var cell: Vector2i = layout.cell_of(out.x + float(dx), out.z + float(dz))
			assert_eq(layout.cell_at(cell.x, cell.y), CapitalLayout.Cell.GROUND, "open ground round the arrival (%d, %d)" % [dx, dz])
	for prop: CapitalLayout.Prop in layout.props:
		assert_gt(Vector2(prop.pos.x - out.x, prop.pos.z - out.z).length(), prop.radius + 0.8, "no %s on the arrival" % prop.kind)
	var source: String = FileAccess.get_file_as_string("res://world/capital/capital_scene.gd")
	assert_string_contains(source, "await _travel_to(tunnel_exit_spot(builder.anchor(CapitalZone.TUNNEL_SPOT)), \"fx.tunnel_out\")")
	assert_string_contains(source, "player.face(player.position + Vector3(0, 0, 4.0))")


# ---- A4, A6, A7 ------------------------------------------------------------------------------------------------------------------

func test_the_compost_heaps_are_plain_compost() -> void:
	for key: String in ["fx.pickup_compost", "quest.cap_untidy.offer", "quest.cap_untidy.active", "npc.fern.return", "npc.fern.intro"]:
		var text: String = " ".join(_story().get_lines(key))
		assert_false(text.begins_with("[missing"), key)
		for word: String in ["alive", "gratitude", "they think", "told to wait"]:
			assert_false(text.to_lower().contains(word), "%s: no '%s'" % [key, word])
	assert_string_contains(" ".join(_story().get_lines("fx.pickup_compost")), "compost heap")


func test_rollos_crews_pedalled_sixteen_hours_a_day_for_ten_years() -> void:
	var raw: String = FileAccess.get_file_as_string("res://data/story/capital_story.tres")
	assert_string_contains(" ".join(_story().get_lines("npc.rollo.intro")), "sixteen hours a day for ten years")
	assert_string_contains(" ".join(_story().get_lines("sign.transit_cardio")), "sixteen hours a day")
	assert_false(raw.contains("six hours"), "no other number of hours")
	var hours: RegEx = RegEx.create_from_string("(\\w+) hours a day")
	for found: RegExMatch in hours.search_all(raw):
		assert_eq(found.get_string(1), "sixteen", found.get_string(0))


func test_the_perfectly_ordinary_citizens_pop_up_is_gone() -> void:
	var source: String = FileAccess.get_file_as_string("res://world/capital/capital_scene.gd")
	for gone: String in ["_welcome_district", "_welcome_crowd", "_welcome_burst", "welcome_flag", "cap_welcome_"]:
		assert_false(source.contains("func " + gone) or source.contains(gone + "("), gone)
	# nothing counted on it: no quest, feat or counter reads the old flags
	for path: String in ["res://core/quests/zone_quest_definitions.gd", "res://core/quests/quest_definitions.gd", "res://data/feats/feats.json", "res://core/zone/capital_zone.gd"]:
		assert_false(FileAccess.get_file_as_string(path).contains("cap_welcome"), path)


# ---- A5: the wheels --------------------------------------------------------------------------------------------------------------

func test_the_wheels_are_bigger_and_each_has_a_runner_who_fits() -> void:
	assert_gt(CapitalProps.WHEEL_SCALE, 0.85, "was 0.6")
	var wheel: Node3D = CapitalProps.kit_energy_wheel(false)
	assert_true(wheel.has_meta("runner_spot"))
	var feet: Vector3 = wheel.get_meta("runner_spot") as Vector3
	var spin: Node3D = wheel.get_node("Spin") as Node3D
	assert_almost_eq(feet.y, spin.position.y - CapitalProps.WHEEL_INNER * CapitalProps.WHEEL_SCALE, 0.01, "the feet stand on the floor of the drum")
	assert_gt(float(spin.get_meta("spin_speed", 0.0)), 0.5, "it turns")
	wheel.free()
	for n: int in [1, 2, 3]:
		var spec: Array = CapitalBuilder.WHEEL_RUNNERS[n] as Array
		var character: String = str(spec[0])
		assert_true(SpriteLibrary.has_character(character), character)
		assert_true((SpriteLibrary.info(character).get("walk_dirs", []) as Array).has("SIDE"), "%s is drawn walking side-on" % character)
	var tall: float = CapitalProps.wheel_room() * CapitalBuilder.WHEEL_RUNNER_FILL
	assert_between(tall, 1.4, 2.2, "a runner about a person tall (%.2f m)" % tall)
	assert_lt(tall, CapitalProps.wheel_room() * 0.5, "the head stays under the hub")


func test_the_wheels_leave_their_talk_spots_and_the_yard_clear() -> void:
	var def: ZoneDef = ZoneDefs.get_def(CapitalZone.ID)
	var wheels: Array[CapitalLayout.Prop] = []
	for prop: CapitalLayout.Prop in layout.props:
		if prop.kind == "energy_wheel":
			wheels.append(prop)
	assert_eq(wheels.size(), 3)
	for n: int in [1, 2, 3]:
		var spot: Vector3 = layout.anchors["wheel_%d" % n] as Vector3
		var cell: Vector2i = layout.cell_of(spot.x, spot.z)
		assert_eq(layout.cell_at(cell.x, cell.y), CapitalLayout.Cell.GROUND)
		var reach: float = float(def.spot_def("wheel_%d" % n).get("radius", 2.0))
		for wheel: CapitalLayout.Prop in wheels:
			var gap: float = Vector2(wheel.pos.x - spot.x, wheel.pos.z - spot.z).length() - wheel.radius
			assert_gt(gap, StorybookScale.BODY_RADIUS + 0.3, "wheel %d's talk spot is clear of the wheel at x %.0f (%.2f m)" % [n, wheel.pos.x, gap])
			if absf(wheel.pos.x - spot.x) < 0.5:
				assert_lt(gap, reach + 1.0, "and the crew is in reach")
	for wheel: CapitalLayout.Prop in wheels:
		assert_lt(wheel.pos.z + CapitalProps.WHEEL_PLINTH_SIZE.y * 0.5, float(CapitalLayout.WALL_Z0), "the plinth stays north of the wall")
		for other: CapitalLayout.Prop in layout.props:
			if other == wheel or other.radius <= 0.0:
				continue
			assert_gt(Vector2(other.pos.x - wheel.pos.x, other.pos.z - wheel.pos.z).length(), 0.9 * (other.radius + wheel.radius) - 0.6, "%s does not stand in the wheel at x %.0f" % [other.kind, wheel.pos.x])
		var rollo: Vector3 = layout.anchors["rollo"] as Vector3
		assert_gt(Vector2(rollo.x - wheel.pos.x, rollo.z - wheel.pos.z).length(), wheel.radius + 1.5, "Rollo keeps his room")


# ---- B1, B2 ----------------------------------------------------------------------------------------------------------------------

func test_bag_of_rubbish_gives_two_garbage() -> void:
	var item: Resource = load("res://data/items/bag_of_rubbish.tres")
	var text: String = ""
	for property: Dictionary in item.get_property_list():
		if typeof(item.get(str(property["name"]))) == TYPE_STRING:
			text += str(item.get(str(property["name"]))) + "\n"
	assert_string_contains(text, "2 Garbage")
	assert_false(text.contains("3 Garbage"))
	assert_string_contains(FileAccess.get_file_as_string("res://core/data/progression_content.gd"), "You create 2 Garbage.")


func test_rift_empowered_is_five_hp_and_says_nothing_of_sealing() -> void:
	assert_eq(CapitalRifts.EMPOWER_HP, 5)
	assert_eq(CapitalRifts.empower_text(), "This foe stood beside an open rift: its units get +1/+1 and it has 5 more HP.")
	assert_eq(CapitalRifts.empower_badge().text, CapitalRifts.empower_text(), "the Before the Fight card and the badge read the same line")
	assert_false(CapitalRifts.empower_text().to_lower().contains("seal"))
	# sealing still works: a foe beside a sealed rift is not empowered
	var rift: String = str(CapitalRifts.all()[0]["id"])
	assert_false(CapitalRifts.is_sealed(Session.flags, rift))
	Session.set_flag(CapitalRifts.sealed_flag(rift))
	assert_true(CapitalRifts.is_sealed(Session.flags, rift))


# ---- C5: the naming --------------------------------------------------------------------------------------------------------------

## Pathordia is the country, Pathwork is the use of the Paths, Path-ology is the study of Pathwork. Any text that makes Pathwork a
## place, or Pathordia a city, fails here. Kept on purpose: the Pathwork Throne (the seat of all four Paths' use), the Pathwork
## Waistcoat and Cloak (garments). Dec 16 night (the owner's answer): the level 30 title is "Legend of Pathordia"; the track is read
## by level, so a save that already holds level 30 shows the new name.
const NAMING_RULES: Array[String] = [
	"(?i)\\b(kingdom|realm|land|lands|country|nation|capital|prince|princess|king|queen|crown|people|citizens|folk|minister|improvements|protector|map|borders?|roads?|towns?|history|heir) of pathwork\\b",
	"(?i)\\bpathwork (kingdom|realm|crown|capital|border|countryside)\\b",
	"(?i)\\bpathwork'?s (king|queen|capital|borders?|people|crown|prince|towns?|roads?)\\b",
	"(?i)\\b(in|across|throughout|into|leave|leaving|rule[sd]?|ruling|save[sd]?|saving|conquer\\w*) (all of )?pathwork\\b",
	"(?i)\\bpathwork (is|was) (a|the|our|my|his|your) (kingdom|country|realm|land|home)\\b",
	"(?i)\\b(city|town|capital city) (called|named) pathordia\\b",
	"(?i)\\b(becomes|became|renamed|is now) \\*{0,2}pathordia\\b",
	"(?i)\\bpatchwork (kingdom|throne)\\b",
	"(?i)\\blegend of pathwork\\b",
]
const NAMING_ROOTS: Array[String] = ["res://data", "res://core", "res://ui", "res://world", "res://app"]
const NAMING_FILES: Array[String] = ["res://docs/design/canon.md", "res://docs/release/itch_page.md", "res://docs/release/itch_page/page.md", "res://README.md"]
const NAMING_SKIP: Array[String] = ["res://data/source", "res://data/art"]


func _naming_files(dir_path: String, out: Array[String]) -> void:
	if NAMING_SKIP.has(dir_path):
		return
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_naming_files(dir_path.path_join(sub), out)
	for file: String in dir.get_files():
		if file.get_extension() in ["gd", "json", "tres", "txt", "csv", "md"]:
			out.append(dir_path.path_join(file))


func naming_problems(text: String) -> Array[String]:
	var found: Array[String] = []
	for rule: String in NAMING_RULES:
		for hit: RegExMatch in RegEx.create_from_string(rule).search_all(text):
			found.append(hit.get_string(0))
	return found


func test_the_naming_audit_catches_the_old_uses() -> void:
	for bad: String in ["the kingdom of Pathwork", "The lost prince of Pathwork", "Protector of Pathwork", "all across Pathwork", "Pathwork's capital", "the Capital becomes **Pathordia**", "the Patchwork Throne", "Legend of Pathwork"]:
		assert_gt(naming_problems(bad).size(), 0, bad)
	for good: String in ["the Pathwork Throne", "Pathwork Waistcoat", "the kingdom of Pathordia", "She is skilled in the old ways; Pathwork is the use of the Paths.", "the Path-ology Lab", "Legend of Pathordia", "THE CAPITAL OF PATHORDIA"]:
		assert_eq(naming_problems(good).size(), 0, good)


func test_no_text_makes_pathwork_a_place_or_pathordia_a_city() -> void:
	var files: Array[String] = []
	for root: String in NAMING_ROOTS:
		_naming_files(root, files)
	files.append_array(NAMING_FILES)
	assert_gt(files.size(), 500)
	var hits: Array[String] = []
	for path: String in files:
		var text: String = FileAccess.get_file_as_string(path)
		if not text.to_lower().contains("pathwork") and not text.to_lower().contains("pathordia") and not text.to_lower().contains("patchwork"):
			continue
		for problem: String in naming_problems(text):
			hits.append("%s: %s" % [path, problem])
	assert_eq(hits.size(), 0, "\n".join(hits))
	var family: RoyalFamilyData = load("res://data/story/royal_family.tres") as RoyalFamilyData
	assert_eq(family.kingdom, "Pathordia", "the country")
	assert_ne(family.capital_liberated, "Pathordia", "the freed city is not named after the country")
	assert_eq(RoyalFamily.fill("Protector of {kingdom}"), "Protector of Pathordia")
	assert_eq(RoyalFamily.fill("WELCOME TO THE CAPITAL OF {KINGDOM}"), "WELCOME TO THE CAPITAL OF PATHORDIA")


# ---- C2, C3, C6 ------------------------------------------------------------------------------------------------------------------

func test_primm_never_mentions_hats_and_speaks_to_the_citizens() -> void:
	var raw: String = FileAccess.get_file_as_string("res://data/story/capital_story.tres")
	var hats: RegEx = RegEx.create_from_string("(?i)\\bhats?\\b")
	for line: String in raw.split("\n"):
		if line.begins_with("\"cutscene.primm") or line.begins_with("\"freed_npc.primm") or line.begins_with("\"boss.primm"):
			assert_null(hats.search(line), line.substr(0, 60))
	var last: String = " ".join(_story().get_lines("cutscene.primm_end.8"))
	assert_string_contains(last, "Tell the Citizens... tell them I am sorry about")
	assert_string_contains(last, "(He hears himself.) No. That is not the thing. I never learned how to say the thing.")
	assert_false(raw.contains("Tell the Wrinkles"))
	assert_false(FileAccess.get_file_as_string("res://data/feats/feats.json").contains("Hats"), "the feat that quoted him")


func test_the_city_gathers_sends_the_player_to_old_hob() -> void:
	var quest: QuestData = QuestCatalog.find(QuestDefinitions.CITY_GATHERS)
	var step: QuestObjective = quest.objectives[1]
	assert_eq(step.text, "Talk to Old Hob at the end of Grave Row")
	assert_eq(step.target_id, "old_hob", "and its marker stands on him")
	assert_eq(step.target_area, CapitalZone.ID)


# ---- D1: Agnes Overdue is a ghost ------------------------------------------------------------------------------------------------

func test_agnes_overdue_is_a_ghost_in_the_world_and_in_her_portrait() -> void:
	assert_true(NpcSprites.GHOSTS.has("AGNES"), "her world sprite: see-through, hovering")
	# Dec 17 day: her painted ghost portrait (Batch 24) is in, so the tint in code is off; without the painting it comes back
	assert_eq(PortraitView.is_ghost("NPC-AGNES"), not Portraits.has_portrait("NPC-AGNES-GHOST"))
	assert_true(PortraitView.is_ghost_with("NPC-AGNES", false), "no painting: tinted in code")
	assert_false(PortraitView.is_ghost("NPC-HOB"))
	var view: PortraitView = PortraitView.new()
	add_child_autofree(view)
	await get_tree().process_frame
	view.set_ghost(true)
	view._apply_look(0.0)
	assert_almost_eq(view._image.self_modulate.a, PortraitView.GHOST_ALPHA, 0.001, "see-through")
	assert_lt(view._image.self_modulate.r, view._image.self_modulate.b, "and pale blue")
	view.set_ghost(false)
	view._apply_look(0.0)
	assert_almost_eq(view._image.self_modulate.a, 1.0, 0.001, "the living are solid")
	var entry: NpcRegistry.Entry = NpcRegistry.find("NPC-AGNES")
	assert_eq(entry.species, "ghost")
	var notes: String = FileAccess.get_file_as_string("res://data/npcs/npcs.json")
	assert_false(notes.contains("walks them, and Agnes, home"), "Old Hob's note no longer walks her home with the king and queen")
	assert_false(FileAccess.get_file_as_string("res://data/story/story_scenes.json").contains("breathes on it"))
	assert_string_contains(" ".join(_story().get_lines("ending.beat.10")), "Agnes Overdue floats up")


func test_the_batch_24_requests_ask_for_the_graveside_scene_and_the_ghost_redraws() -> void:
	var text: String = FileAccess.get_file_as_string("res://docs/art_requests/batch24.csv")
	assert_string_contains(text, "\"ID\",\"Description\",\"Prompt-ready text\",\"Size\",\"Style ref\"")
	for id: String in ["STORY-GRAVESIDE", "NPC-AGNES-GHOST", "AGNES-SPRITE-GHOST"]:
		assert_string_contains(text, "\"%s\"" % id)
	for who: String in ["Old Hob", "Agnes Overdue", "tortoise elder", "FROM BEHIND", "GHOSTS of the king and queen", "sunset"]:
		assert_string_contains(text, who)


func test_the_level_30_title_is_legend_of_pathordia_for_new_and_old_saves() -> void:
	# Dec 16 night: the title is not stored in a save; every screen reads it from the track by level
	assert_eq(str(LevelTrack.level_entry(30).get("headline", "")), "Legend of Pathordia")
	assert_eq(ProgressionTable.row(30).headline, "Legend of Pathordia")
	assert_false(FileAccess.get_file_as_string("res://core/data/player_profile.gd").contains("headline"), "a save holds the level, never the title")
