class_name MarkerProbe
extends Node
## Nov 28 (Part A.1): every marker over the figure or object it belongs to. In Crosspath, the four Path zones and the Capital, for every NPC
## with a talk spot and every object spot with a marker, at the DEFAULT camera and the STEEPEST one (Overview, 45 degrees):
## - the hero stands a few metres from it (toward the camera), the camera settles;
## - the interaction marker / name-label anchor, a quest mark ("!", made for the probe where none stands) and the "..." talk bubble (where it
##   shows) are projected to the screen with the figure's head (the top centre of its visible art, `MarkerAnchor.head`);
## - PASS when each is centred over the head within CENTRE_PX pixels and its lower edge sits above the head by 0..GAP_MAX_PX pixels.
## The old placement (over the talk spot, the pre-Nov 28 rule) is measured too, for the before/after table.
##   bash tools/run_marker_probe.sh     (MARKER_AREAS=gourmand,town to limit it; MARKER_SHOTS=1 for a shot per NPC and camera)
## Report: _screenshots/marker_probe/report.md

const OUT_DIR: String = "res://_screenshots/marker_probe/"
const TAG: String = "marker_probe"
const AREAS: Array[String] = ["town", "beefcake", "necrocrat", "gourmand", "refusemancer", "final"]
const CAMERAS: Array[Dictionary] = [{"name": "default", "angle": 0}, {"name": "steepest", "angle": 2}]
const CENTRE_PX: float = 6.0
const GAP_MAX_PX: float = 70.0
const SETTLE_SECONDS: float = 1.4
const STAND: float = 3.0

var driver: UiDriver
var _rows: PackedStringArray = []
var _failures: PackedStringArray = []
var _old_errors: Array[float] = []
var _new_errors: Array[float] = []
var _settings_before: Dictionary = {}


func run() -> void:
	Session.save_enabled = false
	SceneManager.show_loading_screens = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.flags[QuestDefinitions.LEGACY_FLAG] = true
	for zone_id: String in Gatekeepers.IDS:
		Session.set_flag(CorruptedNpcs.unlock_flag(zone_id))
	Session.set_flag(CapitalZone.FLAG_GATE_OPEN)
	Session.set_flag(CapitalZone.FLAG_INSIDE)
	Session.set_flag(CapitalZone.FLAG_HUB_KNOWN)
	_settings_before = {"angle": Settings.camera_angle, "city": Settings.city_camera}
	driver = UiDriver.new(get_tree())
	await driver.frames(5)
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var wanted: String = OS.get_environment("MARKER_AREAS")
	for area: String in AREAS:
		if wanted != "" and not wanted.split(",").has(area):
			continue
		await _area(area)
	Settings.camera_angle = int(_settings_before["angle"])
	Settings.city_camera = int(_settings_before["city"])
	var report: FileAccess = FileAccess.open(OUT_DIR + "report.md", FileAccess.WRITE)
	if report != null:
		report.store_string("# Marker probe (Nov 28)\n\nEach marker projected with the figure's head (top centre of its visible art). dx = sideways error in pixels; gap = pixels from the head's top up to the marker's lower edge. 'old dx' = where the pre-Nov 28 rule (over the talk spot) put it.\n\nOld rule: mean sideways error %.1f px, worst %.1f px. New: mean %.1f px, worst %.1f px.\n\n| Area | Spot | Camera | Marker | dx | gap | old dx | Result |\n|---|---|---|---|---:|---:|---:|---|\n%s\n" % [_mean(_old_errors), _worst(_old_errors), _mean(_new_errors), _worst(_new_errors), "\n".join(_rows)])
		report.close()
	_finish(_failures.is_empty(), "%d checks, %d failed; old rule mean %.1f px / worst %.1f px, new mean %.1f px / worst %.1f px" % [_rows.size(), _failures.size(), _mean(_old_errors), _worst(_old_errors), _mean(_new_errors), _worst(_new_errors)])


static func _mean(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var total: float = 0.0
	for value: float in values:
		total += value
	return total / float(values.size())


static func _worst(values: Array[float]) -> float:
	var worst: float = 0.0
	for value: float in values:
		worst = maxf(worst, value)
	return worst


func _area(area: String) -> void:
	if area == "town":
		SceneManager.go_to_town()
	else:
		Session.enter_zone(area)
	var scene: Node = await _wait_for_world()
	if scene == null:
		_check(false, "%s: the scene loaded" % area)
		return
	await driver.seconds(3.0)
	await _dismiss(scene)
	for enemy: Variant in scene.get("enemies") as Array:
		if is_instance_valid(enemy):
			(enemy as Node).queue_free()
	(scene.get("enemies") as Array).clear()
	var player: TownPlayer = scene.get("player") as TownPlayer
	var camera: Camera3D = scene.get("_camera") as Camera3D
	var layer: QuestMarkerLayer = scene.get("quest_markers") as QuestMarkerLayer
	var bubbles: TalkBubbles = scene.get("talk_bubbles") as TalkBubbles
	var targets: Array[Dictionary] = _targets(scene)
	if targets.is_empty():
		_check(false, "%s: has spots to check" % area)
	for target: Dictionary in targets:
		for setup: Dictionary in CAMERAS:
			Settings.camera_angle = int(setup["angle"])
			if area == "final":
				Settings.city_camera = 1
			var stand: Vector3 = _stand_point(player, camera, target["feet"] as Vector3)
			player.position = stand
			player.stop_walking()
			player.face(target["feet"] as Vector3)
			await driver.seconds(0.4)
			await _dismiss(scene)
			await driver.seconds(SETTLE_SECONDS)
			await _dismiss(scene)
			_measure(area, target, setup["name"] as String, camera, layer, bubbles)
			if OS.get_environment("MARKER_SHOTS") != "":
				await _shot("%s_%s_%s" % [area, str(target["id"]), setup["name"]])


## The spots to check: {"id", "name", "figure": Node3D or null, "feet": Vector3, "head": Callable -> Vector3, "marker": Node3D, "old": Vector3, "spot_id", "talk_key"}.
func _targets(scene: Node) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if scene is TownScene:
		var town: TownScene = scene as TownScene
		for spot: TownScene.Spot in town.spots:
			if spot.figure == null or not is_instance_valid(spot.figure) or not spot.figure.is_visible_in_tree() or not spot.named:
				continue
			var figure: Node3D = spot.figure
			var old: Vector3 = spot.position + Vector3(0.0, spot.label_height, 0.0)
			result.append({"id": spot.id, "name": spot.title, "figure": figure, "feet": MarkerAnchor.feet(figure), "head": func() -> Vector3: return MarkerAnchor.head(figure), "marker": spot.marker, "old": old, "talk_key": "town:" + spot.id})
	elif scene is ZoneScene:
		var zone: ZoneScene = scene as ZoneScene
		for spot: ZoneSpot in zone.spots:
			if bool(spot.data.get("hidden", false)) or spot.marker == null:
				continue
			if spot.figure != null and is_instance_valid(spot.figure) and spot.figure.is_visible_in_tree():
				var figure: Node3D = spot.figure
				var old: Vector3 = Vector3(spot.position.x, spot.marker.position.y, spot.position.z)
				result.append({"id": spot.id, "name": spot.title, "figure": figure, "feet": MarkerAnchor.feet(figure), "head": func() -> Vector3: return MarkerAnchor.head(figure), "marker": spot.marker, "old": old, "talk_key": zone.talk_key(spot), "spot": spot, "scene": zone})
			elif spot.object_top != Vector3.INF:
				var top: Vector3 = spot.object_top
				var old_object: Vector3 = Vector3(spot.position.x, top.y, spot.position.z)
				result.append({"id": spot.id, "name": spot.title, "figure": null, "feet": Vector3(top.x, spot.position.y, top.z), "head": func() -> Vector3: return top, "marker": spot.marker, "old": old_object, "talk_key": ""})
	return result


## A walkable point STAND metres from `feet`, toward the camera first.
func _stand_point(player: TownPlayer, camera: Camera3D, feet: Vector3) -> Vector3:
	var toward: Vector3 = camera.global_position - feet
	toward.y = 0.0
	toward = toward.normalized() if toward.length() > 0.1 else Vector3(0, 0, 1)
	for turn: float in [0.0, 0.6, -0.6, 1.2, -1.2, 2.0, -2.0, PI]:
		for share: float in [1.0, 0.7, 1.4]:
			var at: Vector3 = feet + toward.rotated(Vector3.UP, turn) * STAND * share
			at.y = player.town.height_at(at) if player.town.has_method("height_at") else feet.y
			if player.town.is_walkable(at):
				return at
	return feet + toward * STAND


func _measure(area: String, target: Dictionary, camera_name: String, camera: Camera3D, layer: QuestMarkerLayer, bubbles: TalkBubbles) -> void:
	var head: Vector3 = (target["head"] as Callable).call() as Vector3
	if camera.is_position_behind(head):
		_rows.append("| %s | %s | %s | - | - | - | - | behind the camera |" % [area, target["name"], camera_name])
		return
	var head_px: Vector2 = camera.unproject_position(head)
	# 1. the interaction marker / name-label anchor (a point: its own height is the label's)
	var marker: Node3D = target["marker"] as Node3D
	if marker != null and is_instance_valid(marker):
		var at: Vector3 = marker.global_position
		var old_at: Vector3 = target["old"] as Vector3
		var old_dx: float = absf(camera.unproject_position(old_at).x - camera.unproject_position(Vector3(head.x, old_at.y, head.z)).x)
		_judge(area, target, camera_name, "label anchor", camera, at, 0.0, head_px, old_dx)
	# 2. a quest mark (made for the probe where none stands)
	if layer != null:
		var made: Sprite3D = null
		var spot_id: String = str(target["id"])
		var where: Dictionary = layer.resolve.call(spot_id) as Dictionary
		if not where.is_empty():
			made = layer._make_mark(QuestMarkers.MARK_OFFER, where)
			layer._follow_figure(made)
			made.position.y = float(made.get_meta(&"base_y"))
			var half: float = float(made.texture.get_height()) * made.pixel_size * 0.5 if made.texture != null else 0.27
			var old_mark: Vector3 = (target["old"] as Vector3)
			var old_dx2: float = absf(camera.unproject_position(old_mark).x - camera.unproject_position(Vector3(head.x, old_mark.y, head.z)).x)
			_judge(area, target, camera_name, "quest mark", camera, made.global_position, half, head_px, old_dx2)
			made.queue_free()
	# 3. the talk bubble, where it shows
	if bubbles != null and str(target["talk_key"]) != "" and bubbles.is_showing(str(target["talk_key"])):
		var bubble: Sprite3D = bubbles.bubble(str(target["talk_key"]))
		var half_b: float = float(bubble.texture.get_height()) * bubble.pixel_size * 0.5
		_judge(area, target, camera_name, "talk bubble", camera, bubble.global_position, half_b, head_px, -1.0)


## dx compares the marker with the point straight above the head at the marker's own height (vertical lines converge in perspective, so a
## marker exactly over a head off the middle of a steep picture is not at the head's screen x).
func _judge(area: String, target: Dictionary, camera_name: String, what: String, camera: Camera3D, centre: Vector3, half: float, head_px: Vector2, old_dx: float) -> void:
	var head: Vector3 = (target["head"] as Callable).call() as Vector3
	var centre_px: Vector2 = camera.unproject_position(centre)
	var above_px: Vector2 = camera.unproject_position(Vector3(head.x, centre.y, head.z))
	var bottom_px: Vector2 = camera.unproject_position(centre - Vector3(0.0, half, 0.0))
	var dx: float = absf(centre_px.x - above_px.x)
	var gap: float = head_px.y - bottom_px.y
	# a name label rises over an icon on the head (MarkerAnchor.ICON_CLEARANCE): it may stand higher than an icon does
	var gap_max: float = GAP_MAX_PX * (2.6 if what == "label anchor" else 1.0)
	var good: bool = dx <= CENTRE_PX and gap >= -2.0 and gap <= gap_max
	_new_errors.append(dx)
	if old_dx >= 0.0:
		_old_errors.append(old_dx)
	_rows.append("| %s | %s | %s | %s | %.1f | %.1f | %s | %s |" % [area, target["name"], camera_name, what, dx, gap, ("%.1f" % old_dx) if old_dx >= 0.0 else "-", "ok" if good else "**FAIL**"])
	_check(good, "%s: %s's %s at the %s camera - dx %.1f px, gap %.1f px (marker y %.2f, head y %.2f, half %.2f)" % [area, target["name"], what, camera_name, dx, gap, centre.y, head.y, half])


func _wait_for_world() -> Node:
	var elapsed: float = 0.0
	while elapsed < 40.0:
		var scene: Node = get_tree().current_scene
		if scene != null and (scene is TownScene or scene is ZoneScene) and not SceneManager.busy and scene.get("player") != null and scene.get("quest_markers") != null:
			return scene
		await driver.frames(5)
		elapsed += 5.0 / 60.0
	return null


## Closes a conversation or a tip that would freeze the camera (the NPC visibility probe's way).
func _dismiss(scene: Node) -> void:
	var dialogue: DialogueBox = scene.get("dialogue") as DialogueBox
	var guard: int = 0
	while dialogue != null and dialogue.active and guard < 40:
		guard += 1
		await driver.tap_key(KEY_E)
		await driver.seconds(0.15)
	guard = 0
	while (driver.find_button("Continue") != null or driver.find_button("Got it") != null) and guard < 10:
		guard += 1
		if driver.find_button("Got it") != null:
			await driver.click_button("Got it")
		else:
			await driver.tap_key(KEY_ENTER)
		await driver.seconds(0.4)


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.save_png(OUT_DIR + shot_name + ".png")


func _check(ok: bool, text: String) -> void:
	if not ok:
		_failures.append(text)
		print("%s: FAIL %s" % [TAG, text])


func _finish(passed: bool, summary: String) -> void:
	print("%s: %s - %s" % [TAG, "PASSED" if passed else "FAILED", summary])
	for failure: String in _failures.slice(0, 40):
		print("%s:   %s" % [TAG, failure])
	get_tree().quit(0 if passed else 1)
