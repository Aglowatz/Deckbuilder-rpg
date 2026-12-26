class_name MapAudit
extends Node
## Dec 26 (Part C): what each area's painted map (M) should show. Loads Crosspath, the four zones and the Capital and writes, for each,
## the walk grid (0.5 m: land, land the hero can stand on), every map marker with its world place, the named spots, the world rectangle
## the painting covers (FullMapScreen.PAINTED_MAPS) and, for the D.N.A., its rooms. `python tools/art/map_audit.py` then draws each
## painting with the real walkable outline and the markers on it (docs/art_review/maps/) and the D.N.A.'s labelled floor plan
## (docs/art_requests/refs/MAP-DNA-LAYOUT.png).
##   bash tools/run_map_audit.sh        Data: _screenshots/map_audit/<area>.json. Headless, under the save guard.

const OUT_DIR: String = "res://_screenshots/map_audit/"
const TAG: String = "map_audit"
const AREAS: Array[String] = ["town", "beefcake", "gourmand", "necrocrat", "refusemancer", "final"]
const STEP: float = 0.5

var driver: UiDriver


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
	var done: int = 0
	for area_id: String in AREAS:
		var previous: Node = get_tree().current_scene
		if area_id == "town":
			SceneManager.go_to_town()
		else:
			Session.enter_zone(area_id)
		var scene: Node = await _wait_for_world(previous)
		if scene == null:
			print("%s: FAIL  %s did not load" % [TAG, area_id])
			continue
		await driver.seconds(2.0)
		var area: WalkableArea = CollisionProbe.area_of(scene)
		var bounds: Rect2 = area.map_bounds().grow(2.0)
		var w: int = int(bounds.size.x / STEP) + 1
		var h: int = int(bounds.size.y / STEP) + 1
		var rows: PackedStringArray = []
		for row: int in range(h):
			var line: String = ""
			for column: int in range(w):
				var pos: Vector3 = Vector3(bounds.position.x + float(column) * STEP, 0.0, bounds.position.y + float(row) * STEP)
				line += "2" if area.is_walkable(pos) else ("1" if area.is_floor_at(pos) else "0")
			rows.append(line)
		var pois: Array = []
		for poi: MapPoi in scene.call("_collect_pois") as Array[MapPoi]:
			pois.append({"kind": MapPoi.Kind.keys()[poi.kind], "label": poi.label, "x": snappedf(poi.pos.x, 0.01), "z": snappedf(poi.pos.z, 0.01)})
		var spots: Array = []
		var listed: Variant = scene.get("spots")
		if listed is Array:
			for spot: Variant in listed as Array:
				var place: Vector3 = (spot as Object).get("position") as Vector3
				spots.append({"id": str((spot as Object).get("id")), "title": str((spot as Object).get("title")), "x": snappedf(place.x, 0.01), "z": snappedf(place.z, 0.01)})
		var rooms: Array = []
		var dna: DnaBuilder = area as DnaBuilder
		if dna != null:
			for room: DnaLayout.Room in dna.layout.rooms:
				rooms.append({"id": room.id, "title": room.title, "x": room.rect.position.x, "z": room.rect.position.y, "w": room.rect.size.x, "h": room.rect.size.y})
		var painted: Dictionary = {}
		if FullMapScreen.PAINTED_MAPS.has(area_id):
			var spec: Dictionary = FullMapScreen.PAINTED_MAPS[area_id] as Dictionary
			var rect: Rect2 = spec["rect"] as Rect2
			painted = {"path": str(spec["path"]), "x": rect.position.x, "z": rect.position.y, "w": rect.size.x, "h": rect.size.y}
		var file: FileAccess = FileAccess.open("%s%s.json" % [OUT_DIR, area_id], FileAccess.WRITE)
		file.store_string(JSON.stringify({"area": area_id, "x0": bounds.position.x, "z0": bounds.position.y, "step": STEP, "w": w, "h": h, "rows": rows, "pois": pois, "spots": spots,
			"rooms": rooms, "painted": painted}))
		file.close()
		done += 1
		print("%s: %s - %d markers, %d spots, %d rooms" % [TAG, area_id, pois.size(), spots.size(), rooms.size()])
	print("%s: %s - %d areas" % [TAG, "OK" if done == AREAS.size() else "FAILED", done])
	get_tree().quit(0 if done == AREAS.size() else 1)


func _wait_for_world(previous: Node) -> Node:
	var started: int = Time.get_ticks_msec()
	await driver.frames(10)
	while Time.get_ticks_msec() - started < 90000:
		var scene: Node = get_tree().current_scene
		if scene != null and scene != previous and not SceneManager.busy and scene.get("player") != null:
			return scene
		await driver.frames(5)
	return null
