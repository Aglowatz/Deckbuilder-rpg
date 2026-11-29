class_name BuildingOverlapProbe
extends Node
## Nov 28 (Part B.4): no building fused into another. In Crosspath, the four Path zones and the Capital, every solid structure the builders
## mark with obstacle circles (meta "circles": kit buildings, landmarks, towers, clusters) is taken with its world footprint (the circles moved
## by the node's transform). Two TALL structures (over MIN_HEIGHT metres) whose circles cut into each other by more than DEPTH metres are an
## overlap - the owner's screenshot showed a Buffet tower grown into a house. Low clusters (fences, crates, hedges) may touch a house.
##   bash tools/run_building_overlap_probe.sh     (OVERLAP_AREAS=gourmand to limit it)     Report: _screenshots/building_overlap/report.md

const OUT_DIR: String = "res://_screenshots/building_overlap/"
const TAG: String = "building_overlap_probe"
const AREAS: Array[String] = ["town", "beefcake", "necrocrat", "gourmand", "refusemancer", "final"]
const MIN_HEIGHT: float = 3.0
const DEPTH: float = 0.5

var driver: UiDriver
var _rows: PackedStringArray = []
var _failures: PackedStringArray = []
var _counted: int = 0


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
	driver = UiDriver.new(get_tree())
	await driver.frames(5)
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var wanted: String = OS.get_environment("OVERLAP_AREAS")
	for area: String in AREAS:
		if wanted != "" and not wanted.split(",").has(area):
			continue
		await _area(area)
	var report: FileAccess = FileAccess.open(OUT_DIR + "report.md", FileAccess.WRITE)
	if report != null:
		report.store_string("# Building overlap probe (Nov 28)\n\nTall structures (over %.0f m) whose footprints (obstacle circles) cut into each other by more than %.1f m.\n\n%d structures checked.\n\n| Area | A | B | Where | Overlap (m) |\n|---|---|---|---|---:|\n%s\n" % [MIN_HEIGHT, DEPTH, _counted, "\n".join(_rows)])
		report.close()
	print("%s: %s - %d structures, %d overlaps" % [TAG, "OK" if _failures.is_empty() else "FAILED", _counted, _failures.size()])
	for failure: String in _failures:
		print("%s:   %s" % [TAG, failure])
	get_tree().quit(0 if _failures.is_empty() else 1)


func _area(area: String) -> void:
	if area == "town":
		SceneManager.go_to_town()
	else:
		Session.enter_zone(area)
	var scene: Node = await _wait_for_world()
	if scene == null:
		_failures.append("%s: the scene did not load" % area)
		return
	await driver.seconds(2.0)
	var found: Array[Dictionary] = structures(scene)
	_counted += found.size()
	print("%s: %s - %d tall structures" % [TAG, area, found.size()])
	for pair: Dictionary in overlaps(found, DEPTH):
		var a: Dictionary = pair["a"]
		var b: Dictionary = pair["b"]
		var where: Vector3 = pair["at"] as Vector3
		_rows.append("| %s | %s | %s | (%.1f, %.1f) | %.2f |" % [area, a["name"], b["name"], where.x, where.z, float(pair["depth"])])
		_failures.append("%s: %s and %s overlap by %.2f m at (%.1f, %.1f)" % [area, a["name"], b["name"], float(pair["depth"]), where.x, where.z])


## Every tall structure under `root` with obstacle circles: {"name", "node", "circles": [Vector3(x, z, r) world], "height"}.
static func structures(root: Node) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for node: Node in root.find_children("*", "Node3D", true, false):
		var item: Node3D = node as Node3D
		if not item.has_meta("circles") or not item.is_visible_in_tree():
			continue
		var local: Array = item.get_meta("circles", []) as Array
		if local.is_empty():
			continue
		var box: AABB = MarkerAnchor.visual_bounds(item)
		if box.size.y < MIN_HEIGHT:
			continue
		var world: Array[Vector3] = []
		var scale_xz: float = item.global_transform.basis.get_scale().x
		for circle: Variant in local:
			var c: Vector3 = circle as Vector3
			var at: Vector3 = item.global_transform * Vector3(c.x, 0.0, c.y)
			world.append(Vector3(at.x, at.z, c.z * scale_xz))
		result.append({"name": "%s (%s)" % [item.name, item.get_parent().name], "node": item, "circles": world, "height": box.size.y})
	return result


## Pairs of structures whose circles cut into each other by more than `depth` metres: [{"a", "b", "depth", "at"}].
static func overlaps(found: Array[Dictionary], depth: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for i: int in range(found.size()):
		for j: int in range(i + 1, found.size()):
			var a: Dictionary = found[i]
			var b: Dictionary = found[j]
			if (a["node"] as Node).is_ancestor_of(b["node"] as Node) or (b["node"] as Node).is_ancestor_of(a["node"] as Node):
				continue
			var worst: float = 0.0
			var at: Vector3 = Vector3.ZERO
			for ca: Vector3 in a["circles"] as Array[Vector3]:
				for cb: Vector3 in b["circles"] as Array[Vector3]:
					var cut: float = ca.z + cb.z - Vector2(ca.x - cb.x, ca.y - cb.y).length()
					if cut > worst:
						worst = cut
						at = Vector3((ca.x + cb.x) * 0.5, 0.0, (ca.y + cb.y) * 0.5)
			if worst > depth:
				result.append({"a": a, "b": b, "depth": worst, "at": at})
	return result


func _wait_for_world() -> Node:
	var elapsed: float = 0.0
	while elapsed < 40.0:
		var scene: Node = get_tree().current_scene
		if scene != null and (scene is TownScene or scene is ZoneScene) and not SceneManager.busy and scene.get("player") != null:
			return scene
		await driver.frames(5)
		elapsed += 5.0 / 60.0
	return null
