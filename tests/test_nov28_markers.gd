extends GutTest
## Nov 28 (Part A): markers over the figure they belong to (A.1) and the "..." talk bubble (A.2).


func before_each() -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.talk_heard = {}


## A figure for the tests: a 0.6 x 1.8 x 0.6 box standing with its feet at `at` (a 3D model's bounds).
func _figure(at: Vector3) -> Node3D:
	var holder: Node3D = Node3D.new()
	add_child_autofree(holder)
	holder.position = at
	var body: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3(0.6, 1.8, 0.6)
	body.mesh = box
	body.position = Vector3(0.0, 0.9, 0.0)
	holder.add_child(body)
	return holder


# ---- A.1: the cause and the anchor ---------------------------------------------------------------------------------------------


## The cause: a talk spot stands where the player stands, beside the NPC (Tarragon's 0.9 m to his side). The marker followed the spot.
func test_the_cause_talk_spots_stand_beside_their_npcs() -> void:
	var tarragon: Dictionary = {}
	for entry: Dictionary in BuffetZone.build_def().spots:
		if str(entry["id"]) == "tarragon":
			tarragon = entry
	assert_false(tarragon.is_empty(), "Tarragon has a talk spot")
	assert_gt((tarragon["offset"] as Vector3).length(), 0.5, "his spot is off his anchor - a marker over the spot is not over him")


## MarkerAnchor: the top centre of a figure's visible meshes.
func test_the_anchor_is_the_top_centre_of_the_figure() -> void:
	var figure: Node3D = _figure(Vector3(4.0, 0.5, -2.0))
	var head: Vector3 = MarkerAnchor.head(figure)
	assert_almost_eq(head.x, 4.0, 0.01, "centred over the figure (x)")
	assert_almost_eq(head.z, -2.0, 0.01, "centred over the figure (z)")
	assert_almost_eq(head.y, 2.3, 0.01, "at the top of its visible art")
	assert_almost_eq(MarkerAnchor.feet(figure).y, 0.5, 0.01, "its feet on the ground")


## Shadow blobs, glows and rings are not part of the figure.
func test_the_anchor_leaves_out_shadows_and_glows() -> void:
	var figure: Node3D = _figure(Vector3.ZERO)
	var glow: MeshInstance3D = MeshInstance3D.new()
	glow.name = "NpcGlow"
	var tall: BoxMesh = BoxMesh.new()
	tall.size = Vector3(4.0, 6.0, 4.0)
	glow.mesh = tall
	figure.add_child(glow)
	assert_almost_eq(MarkerAnchor.head(figure).y, 1.8, 0.01, "the glow does not raise the head")


## The quest markers' resolver marks the figure, not the spot: a spot 0.9 m beside its NPC resolves to the NPC's feet, with the head height.
func test_the_resolver_marks_the_figure_not_the_spot() -> void:
	var figure: Node3D = _figure(Vector3(10.0, 0.0, 5.0))
	var spot: ZoneSpot = ZoneSpot.new()
	spot.id = "tarragon"
	spot.position = Vector3(10.9, 0.0, 5.0)
	spot.is_npc = true
	spot.figure = figure
	var where: Dictionary = QuestMarkerLayer.resolve_in([spot], "tarragon")
	assert_almost_eq((where["pos"] as Vector3).x, 10.0, 0.01, "over the NPC, not the spot 0.9 m beside him")
	assert_almost_eq(float(where["top"]), 1.8 + MarkerAnchor.GAP, 0.01, "just above his head")
	assert_eq(where.get("figure"), figure, "the layer can follow him")


## An object spot marks the object's top centre (the table, not the ground in front of it); a door keeps its marker at the door.
func test_an_object_spot_marks_the_object() -> void:
	var boxes: Array[AABB] = [AABB(Vector3(-1.0, 0.0, -0.5), Vector3(2.0, 0.9, 1.0)), AABB(Vector3(-40.0, 0.0, -40.0), Vector3(80.0, 0.1, 80.0))]
	var top: Vector3 = MarkerAnchor.object_top(boxes, Vector3(0.2, 0.0, 0.0))
	assert_almost_eq(top.y, 0.9, 0.01, "the table's top")
	assert_almost_eq(top.x, 0.0, 0.01, "centred on the table")
	assert_eq(MarkerAnchor.object_top(boxes, Vector3(10.0, 0.0, 10.0)), Vector3.INF, "nothing stands there")
	var spot: ZoneSpot = ZoneSpot.new()
	spot.id = "heal"
	spot.position = Vector3(0.0, 0.0, 1.6)
	spot.object_top = top
	var where: Dictionary = QuestMarkerLayer.resolve_in([spot], "heal")
	assert_almost_eq((where["pos"] as Vector3).z, 0.0, 0.01, "over the table, not the spot in front of it")
	assert_true("exit" in MarkerAnchor.DOOR_KINDS and "main_dungeon" in MarkerAnchor.DOOR_KINDS, "doors keep their marker at the door")


## A quest mark's lower edge sits on the head: lifted by half its own height.
func test_a_quest_mark_sits_on_the_head() -> void:
	var sprite: Sprite3D = Sprite3D.new()
	sprite.texture = TalkBubbles.bubble_texture()
	sprite.pixel_size = 0.005
	assert_almost_eq(QuestMarkerLayer.mark_lift(sprite), maxf(0.3, 80.0 * 0.005 * 0.5 + 0.05), 0.001)
	sprite.free()


## The probe and its runner exist and check the default and the steepest camera.
func test_the_marker_probe_checks_both_cameras() -> void:
	var source: String = FileAccess.get_file_as_string("res://tools/marker_probe.gd")
	assert_true(source.contains("\"steepest\", \"angle\": 2"), "the Overview preset (45 degrees) is the steepest")
	assert_true(source.contains("\"default\", \"angle\": 0"))
	assert_eq(CameraRig.ANGLE_PITCH.max(), CameraRig.ANGLE_PITCH[2], "index 2 is the steepest pitch")
	assert_true(FileAccess.file_exists("res://tools/run_marker_probe.sh"))


# ---- A.2: the talk bubble ---------------------------------------------------------------------------------------------------


## Priority: a quest to hand in, then one to offer, then the talk bubble; shops and services get none.
func test_priority_hand_in_then_offer_then_talk() -> void:
	assert_eq(TalkMemory.marker(QuestMarkers.MARK_TURN_IN, true, TalkMemory.State.NEW), TalkMemory.Marker.TURN_IN)
	assert_eq(TalkMemory.marker(QuestMarkers.MARK_OFFER, true, TalkMemory.State.NEW), TalkMemory.Marker.OFFER)
	assert_eq(TalkMemory.marker("", true, TalkMemory.State.NEW), TalkMemory.Marker.TALK_NEW)
	assert_eq(TalkMemory.marker("", true, TalkMemory.State.HEARD), TalkMemory.Marker.TALK_HEARD)
	assert_eq(TalkMemory.marker("", false, TalkMemory.State.NEW), TalkMemory.Marker.NONE, "a shop keeps its own icon")
	assert_eq(TalkMemory.marker("goal", true, TalkMemory.State.NEW), TalkMemory.Marker.NONE, "a goal chevron wins too: one marker per NPC")


## New and heard: with a preview, any line not heard yet is new; once all of it is heard the NPC is heard.
func test_new_until_every_line_is_heard() -> void:
	var heard: Dictionary = {}
	var intro: Array[String] = ["Hello there.", "Mind the gravy."]
	assert_eq(TalkMemory.state(heard, "gourmand:tarragon", intro, 0), TalkMemory.State.NEW, "never talked to")
	TalkMemory.record(heard, "gourmand:tarragon", intro, 0)
	assert_eq(TalkMemory.state(heard, "gourmand:tarragon", intro, 0), TalkMemory.State.HEARD, "everything heard")
	var changed: Array[String] = ["Hello there.", "The pantry is full again!"]
	assert_eq(TalkMemory.state(heard, "gourmand:tarragon", changed, 0), TalkMemory.State.NEW, "a line changed by story progress is new")


## Without a preview (a scripted scene), an NPC is new until talked to, and again once the story moves on.
func test_without_a_preview_the_story_progress_decides() -> void:
	var heard: Dictionary = {}
	var none: Array[String] = []
	assert_eq(TalkMemory.state(heard, "town:guard", none, 2), TalkMemory.State.NEW)
	TalkMemory.record(heard, "town:guard", none, 2)
	assert_eq(TalkMemory.state(heard, "town:guard", none, 2), TalkMemory.State.HEARD)
	assert_eq(TalkMemory.state(heard, "town:guard", none, TalkMemory.stamp(2, false)), TalkMemory.State.NEW, "a zone freed since")
	assert_gt(TalkMemory.stamp(0, true), TalkMemory.stamp(0, false), "Primm's fall moves the story on")


## Saves keep what has been heard (through JSON, where the hashes come back as floats).
func test_saves_keep_what_has_been_heard() -> void:
	var lines: Array[String] = ["A line worth hearing once."]
	Session.record_talk("gourmand:tarragon", lines)
	assert_eq(Session.talk_state("gourmand:tarragon", lines), TalkMemory.State.HEARD)
	var data: Dictionary = JSON.parse_string(JSON.stringify(Session.to_dict())) as Dictionary
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	assert_eq(Session.talk_state("gourmand:tarragon", lines), TalkMemory.State.NEW, "a new game has heard nothing")
	assert_true(Session.from_dict(data))
	assert_eq(Session.talk_state("gourmand:tarragon", lines), TalkMemory.State.HEARD, "the loaded game remembers")


## Range: full inside NEAR (6.5 m), fading out by FAR (8 m); the quest marks keep their own range.
func test_the_bubble_shows_only_near() -> void:
	assert_eq(TalkBubbles.range_alpha(2.0), 1.0)
	assert_eq(TalkBubbles.range_alpha(TalkBubbles.NEAR), 1.0)
	assert_almost_eq(TalkBubbles.range_alpha((TalkBubbles.NEAR + TalkBubbles.FAR) * 0.5), 0.5, 0.01)
	assert_eq(TalkBubbles.range_alpha(TalkBubbles.FAR + 0.1), 0.0)
	assert_between(TalkBubbles.NEAR, 6.0, 8.0, "about 6-8 m")


## The layer in the world: near and new it shows bright; far it fades; a quest mark on the spot hides it; heard, it is dimmed.
func test_the_layer_shows_hides_and_dims() -> void:
	var hero: Node3D = Node3D.new()
	add_child_autofree(hero)
	var figure: Node3D = _figure(Vector3(3.0, 0.0, 0.0))
	var markers: QuestMarkerLayer = QuestMarkerLayer.new()
	autofree(markers)
	var layer: TalkBubbles = TalkBubbles.install(self, hero, markers)
	autofree(layer)
	layer.register("test:baker", figure, "baker")
	await wait_frames(30)
	assert_true(layer.is_showing("test:baker"), "near and never talked to: shown")
	assert_eq(layer.marker_for("test:baker"), TalkMemory.Marker.TALK_NEW)
	var sprite: Sprite3D = layer.bubble("test:baker")
	assert_almost_eq(sprite.global_position.x, 3.0, 0.01, "centred over the figure")
	assert_gt(sprite.global_position.y, 1.8, "above its head")
	Session.record_talk("test:baker", [] as Array[String])
	await wait_seconds(0.7)
	assert_eq(layer.marker_for("test:baker"), TalkMemory.Marker.TALK_HEARD)
	assert_lt(sprite.modulate.a, 0.75, "heard: dimmed")
	markers._marks = {"baker": QuestMarkers.MARK_OFFER}
	await wait_seconds(0.9)
	assert_eq(layer.marker_for("test:baker"), TalkMemory.Marker.OFFER, "a quest to offer wins")
	assert_false(layer.is_showing("test:baker"), "and the bubble goes: one marker per NPC")
	markers._marks = {}
	hero.position = Vector3(30.0, 0.0, 0.0)
	await wait_seconds(0.9)
	assert_false(layer.is_showing("test:baker"), "far away: hidden")


## The towns and zones register their talkers but never a shop or a service; the map's legend explains the bubble.
func test_shops_and_services_get_no_bubble() -> void:
	for kind: String in ["vendor_npc", "quiz", "minigame", "cardsharp", "drafthost"]:
		assert_false(kind in ZoneScene.TALK_KINDS, "%s keeps its own icon" % kind)
	for shop: String in ["vendor", "item_vendor", "equipment_vendor", "pack_vendor", "tailor", "hidden_vendor"]:
		assert_false(shop in TownScene.TALK_SPOT_IDS, "%s keeps its own icon" % shop)
	assert_true(FileAccess.get_file_as_string("res://ui/minimap/full_map_screen.gd").contains("TalkLegendRow"), "the legend has the bubble")


## The Glossary's Terms tab explains the marks (the map's legend shows the bubble too).
func test_the_glossary_explains_the_marks() -> void:
	assert_true(GlossaryPanel.MARKS_TEXT.contains("speech bubble"))
	assert_true(GlossaryPanel.MARKS_TEXT.contains("hand in") and GlossaryPanel.MARKS_TEXT.contains("on offer"))
	assert_true(FileAccess.get_file_as_string("res://ui/screens/glossary_panel.gd").contains("\"Marks over people\""))
