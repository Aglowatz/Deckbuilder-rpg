class_name FeetProbe
extends Node
## Nov 29 night (Part D.1): does the hero walk on the ground as it is drawn? Crosspath, the four Path zones and the Capital are each
## loaded, and over every walkable metre (a grid of STEP) the height the hero walks at (the area's own `height_at`) is compared
## with the drawn ground there (`GroundProbe`). The Buffet was fixed this way on Nov 29 (its two heights differed by up to 1.5 m at
## the plateaus' edges); the other areas had not been measured.
##   bash tools/run_feet_probe.sh        (FEET_AREAS=beefcake,town to limit it)
## Report: _screenshots/feet_probe/report.md (per area: samples, the worst sunk and the worst floating spot, a histogram).

const OUT_DIR: String = "res://_screenshots/feet_probe/"
const TAG: String = "feet_probe"
const AREAS: Array[String] = ["town", "beefcake", "necrocrat", "gourmand", "refusemancer", "final"]
const STEP: float = 1.0
## The share of walkable samples that may miss the tolerance before an area fails (a prop's top under a sample, a decal's edge).
const MAX_BAD_SHARE: float = 0.01

var driver: UiDriver
var _lines: PackedStringArray = []
var _failures: PackedStringArray = []


func run() -> void:
	if not SaveGuard.test_mode():
		print("%s: FAILED - not started under the save guard (use tools/run_feet_probe.sh)" % TAG)
		get_tree().quit(1)
		return
	Session.save_enabled = false
	SceneManager.show_loading_screens = false
	driver = UiDriver.new(get_tree())
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.flags[QuestDefinitions.LEGACY_FLAG] = true
	for zone_id: String in Gatekeepers.IDS:
		Session.set_flag(CorruptedNpcs.unlock_flag(zone_id))
	Session.set_flag(CapitalZone.FLAG_GATE_OPEN)
	Session.set_flag(CapitalZone.FLAG_INSIDE)
	Session.set_flag(CapitalZone.FLAG_HUB_KNOWN)
	await driver.frames(5)
	var wanted: String = OS.get_environment("FEET_AREAS")
	_lines.append("# Feet probe (Nov 29 night)\n\nThe height the hero walks at against the ground as it is drawn, over every walkable metre (a %.1f m grid). Gap = walking height minus drawn ground: negative is sunk, positive is floating. Within %.2f m passes.\n" % [STEP, GroundProbe.TOLERANCE])
	_lines.append("| Area | Walkable samples | No ground drawn | Outside %.0f cm | Worst sunk | Worst floating | Median |" % (GroundProbe.TOLERANCE * 100.0))
	_lines.append("|---|---:|---:|---:|---|---|---:|")
	var details: PackedStringArray = []
	for area: String in AREAS:
		if wanted != "" and not wanted.split(",").has(area):
			continue
		details.append_array(await _area(area))
	_lines.append("")
	_lines.append_array(details)
	var report: FileAccess = FileAccess.open(OUT_DIR + "report.md", FileAccess.WRITE)
	if report != null:
		report.store_string("\n".join(_lines) + "\n")
		report.close()
	print("%s: %s - %d area(s) failed" % [TAG, "PASSED" if _failures.is_empty() else "FAILED", _failures.size()])
	for failure: String in _failures:
		print("%s:   %s" % [TAG, failure])
	get_tree().quit(0 if _failures.is_empty() else 1)


func _area(area: String) -> PackedStringArray:
	var details: PackedStringArray = []
	if area == "town":
		SceneManager.go_to_town()
	else:
		Session.enter_zone(area)
	var scene: Node = await _wait_for_world()
	if scene == null:
		_failures.append("%s: the scene did not load" % area)
		return details
	await driver.seconds(3.0)
	var walker: Variant = scene.get("builder")
	for other: String in ["town", "town_builder", "map", "walkable", "bounds"]:
		if walker == null or not (walker is Object) or not (walker as Object).has_method("is_walkable"):
			walker = scene.get(other)
	var player: Node3D = scene.get("player") as Node3D
	if walker == null or player == null or not (walker as Object).has_method("is_walkable"):
		_failures.append("%s: no walkable area to ask" % area)
		return details
	var skip: Array[Node] = [player]
	var probe: GroundProbe = GroundProbe.of(scene, skip)
	var bounds: Rect2 = _bounds(walker as Object, player.position)
	if OS.get_environment("FEET_DEBUG") != "":
		for spot: String in OS.get_environment("FEET_DEBUG").split(";", false):
			var at: Vector3 = Vector3(float(spot.get_slice(",", 0)), 0.0, float(spot.get_slice(",", 1)))
			at.y = float((walker as Object).call("height_at", at)) if (walker as Object).has_method("height_at") else player.position.y
			var found: PackedStringArray = []
			GroundProbe.meshes_over(scene, at.x, at.z, at.y + 3.0, at.y - 3.0, found, skip)
			print("%s: debug %s at %s (walks at %.3f):" % [TAG, area, spot, at.y])
			for line: String in found:
				print("%s:    %s" % [TAG, line])
	# only where the hero can walk to from where he arrives (a walkable patch behind a fence or a wall is not his problem)
	var reach: Dictionary = _reachable(walker as Object, player.position, bounds)
	var unreachable: int = 0
	var gaps: Array[float] = []
	var bad: Array[Dictionary] = []
	var bare: int = 0
	var bare_spots: Array[Vector3] = []
	var samples: int = 0
	var x: float = bounds.position.x
	while x <= bounds.end.x:
		var z: float = bounds.position.y
		while z <= bounds.end.y:
			var pos: Vector3 = Vector3(x, 0.0, z)
			if bool((walker as Object).call("is_walkable", pos)) and not reach.has(Vector2i(roundi((x - bounds.position.x) / STEP), roundi((z - bounds.position.y) / STEP))):
				unreachable += 1
			elif bool((walker as Object).call("is_walkable", pos)) and GroundProbe.plain_ground(scene, pos):
				pos.y = float((walker as Object).call("height_at", pos)) if (walker as Object).has_method("height_at") else player.position.y
				samples += 1
				var gap: float = probe.gap_near(pos)
				if is_nan(gap):
					bare += 1
					if bare_spots.size() < 12:
						bare_spots.append(pos)
				else:
					gaps.append(gap)
					if absf(gap) > GroundProbe.TOLERANCE:
						bad.append({"pos": pos, "gap": gap})
			z += STEP
		x += STEP
	gaps.sort()
	var worst_sunk: Dictionary = {}
	var worst_float: Dictionary = {}
	for row: Dictionary in bad:
		if float(row["gap"]) < 0.0 and (worst_sunk.is_empty() or float(row["gap"]) < float(worst_sunk["gap"])):
			worst_sunk = row
		if float(row["gap"]) > 0.0 and (worst_float.is_empty() or float(row["gap"]) > float(worst_float["gap"])):
			worst_float = row
	var median: float = gaps[gaps.size() / 2] if not gaps.is_empty() else 0.0
	_lines.append("| %s | %d | %d | %d (%.1f %%) | %s | %s | %+.3f |" % [area, samples, bare, bad.size(), 100.0 * float(bad.size()) / float(maxi(samples, 1)),
		_spot(worst_sunk), _spot(worst_float), median])
	details.append("## %s\n\n%d meshes, %d upward triangles indexed; grid %s to %s.\n" % [area, probe.meshes, probe.triangles, str(bounds.position), str(bounds.end)])
	details.append("%d walkable grid points the hero cannot reach from where he arrives were left out.\n" % unreachable)
	var buckets: Dictionary = {}
	for row: Dictionary in bad:
		var key: String = "%+.1f" % (snappedf(float(row["gap"]), 0.1))
		buckets[key] = int(buckets.get(key, 0)) + 1
	var keys: Array = buckets.keys()
	keys.sort()
	if not keys.is_empty():
		var parts: PackedStringArray = []
		for key: Variant in keys:
			parts.append("%s m: %d" % [str(key), int(buckets[key])])
		details.append("Outside the tolerance, by gap: %s.\n" % ", ".join(parts))
	bad.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(float(a["gap"])) > absf(float(b["gap"])))
	for index: int in range(mini(bad.size(), 25)):
		var at: Vector3 = bad[index]["pos"] as Vector3
		details.append("- (%.1f, %.1f): walks at %.2f, drawn %.2f (gap %+.2f)" % [at.x, at.z, at.y, at.y - float(bad[index]["gap"]), float(bad[index]["gap"])])
	for at: Vector3 in bare_spots:
		details.append("- (%.1f, %.1f): walks at %.2f, no ground drawn within reach" % [at.x, at.z, at.y])
	details.append("")
	print("%s: %s: %d walkable samples, %d outside %.0f cm, %d with no ground drawn, worst sunk %s, worst floating %s" % [TAG, area, samples, bad.size(),
		GroundProbe.TOLERANCE * 100.0, bare, _spot(worst_sunk), _spot(worst_float)])
	if float(bad.size() + bare) / float(maxi(samples, 1)) > MAX_BAD_SHARE:
		_failures.append("%s: %d of %d walkable samples are off the drawn ground" % [area, bad.size() + bare, samples])
	return details


## The grid points (as cells of `bounds`) the hero can walk to from `start`: a flood over walkable points, half a step at a time
## so a one-metre gap is not jumped.
func _reachable(walker: Object, start: Vector3, bounds: Rect2) -> Dictionary:
	var half: float = STEP * 0.5
	var seen: Dictionary = {}
	var first: Vector2i = Vector2i(roundi((start.x - bounds.position.x) / half), roundi((start.z - bounds.position.y) / half))
	var queue: Array[Vector2i] = [first]
	seen[first] = true
	var limit: Vector2i = Vector2i(roundi(bounds.size.x / half), roundi(bounds.size.y / half))
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for step: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next: Vector2i = cell + step
			if seen.has(next) or next.x < 0 or next.y < 0 or next.x > limit.x or next.y > limit.y:
				continue
			if bool(walker.call("is_walkable", Vector3(bounds.position.x + float(next.x) * half, 0.0, bounds.position.y + float(next.y) * half))):
				seen[next] = true
				queue.append(next)
	var result: Dictionary = {}
	for cell: Variant in seen.keys():
		if (cell as Vector2i).x % 2 == 0 and (cell as Vector2i).y % 2 == 0:
			result[Vector2i((cell as Vector2i).x / 2, (cell as Vector2i).y / 2)] = true
	return result


func _spot(row: Dictionary) -> String:
	if row.is_empty():
		return "-"
	var at: Vector3 = row["pos"] as Vector3
	return "%+.2f m at (%.1f, %.1f)" % [float(row["gap"]), at.x, at.z]


## The square to sample: grown from the hero's spot until a ring of it holds no walkable point (at most 260 m a side).
func _bounds(walker: Object, start: Vector3) -> Rect2:
	var reach: float = 20.0
	while reach < 130.0:
		var found: bool = false
		var edge: float = reach
		var t: float = -edge
		while t <= edge and not found:
			for corner: Vector3 in [Vector3(start.x + t, 0, start.z - edge), Vector3(start.x + t, 0, start.z + edge), Vector3(start.x - edge, 0, start.z + t), Vector3(start.x + edge, 0, start.z + t)]:
				if bool(walker.call("is_walkable", corner)):
					found = true
			t += 2.0
		if not found:
			break
		reach += 10.0
	return Rect2(start.x - reach, start.z - reach, reach * 2.0, reach * 2.0)


func _wait_for_world() -> Node:
	var elapsed: float = 0.0
	while elapsed < 90.0:
		var scene: Node = get_tree().current_scene
		if scene != null and (scene is TownScene or scene is ZoneScene) and not SceneManager.busy and scene.get("player") != null:
			return scene
		await driver.frames(5)
		elapsed += 5.0 / 60.0
	return null
