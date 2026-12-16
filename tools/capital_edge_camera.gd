class_name CapitalEdgeCamera
extends RefCounted
## Dec 16 (Part A1): the camera along the Capital's four edges. The owner: near Kestrel, on the outside's southern edge, "the camera
## turns and shows the view from underground" (the rim south of the edge climbed under the lens; it is flat now, `CapitalRim.height_at`).
## The hero is stood every STEP metres along each edge of the outside or of the city, on the walkable cell nearest that edge, with the
## Cinematic angle and with the Low angle (the flattest: the one that sinks first), and the lens must ride above the ground under it,
## trail south of the hero and look north and down. Used by the Capital walk smoke (`tools/capital_walk_smoke.gd`, both halves) and by
## `tools/capital_edge_camera_probe.gd`.

const STEP: float = 8.0
## The lens stays at least this far above the ground under it (the scene aims for `ZoneScene.CAMERA_GROUND_CLEARANCE`, 1.1 m, and eases there).
const MIN_GAP: float = 0.5
const SETTLE_FRAMES: int = 30
const ANGLES: Array[int] = [0, 3]


## The standing points of one half of the map: [{"edge", "pos"}]. `city` = inside the walls (north, west, east); else the outside
## (south, west, east).
static func points(zone: CapitalScene, city: bool) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var z0: int = 2 if city else CapitalLayout.WALL_Z1 + 1
	var z1: int = CapitalLayout.WALL_Z0 - 1 if city else CapitalLayout.OUT_Z1
	var x0: int = 2
	var x1: int = 117
	var x: float = float(x0) + 1.0
	while x <= float(x1):
		_add(result, zone, "north" if city else "south", int(x), z0 if city else z1, Vector2i(0, 1 if city else -1))
		x += STEP
	var z: float = float(z0) + 1.0
	while z <= float(z1):
		_add(result, zone, "west", x0, int(z), Vector2i(1, 0))
		_add(result, zone, "east", x1, int(z), Vector2i(-1, 0))
		z += STEP
	return result


## The walkable cell nearest the edge cell (cx, cz), looking inward (up to 8 cells).
static func _add(result: Array[Dictionary], zone: CapitalScene, edge: String, cx: int, cz: int, inward: Vector2i) -> void:
	for step: int in range(9):
		var cell: Vector2i = Vector2i(cx, cz) + inward * step
		var spot: Vector3 = Vector3(float(cell.x) + 0.5, 0.0, float(cell.y) + 0.5)
		if zone.capital.layout.cell_at(cell.x, cell.y) == CapitalLayout.Cell.GROUND and zone.builder.is_walkable(spot, 0.3):
			result.append({"edge": edge, "pos": spot})
			return


## What is wrong with the lens right now ("" = nothing): under or too near the ground, north of the hero, looking south or looking up.
static func problem(zone: CapitalScene) -> String:
	var lens: Vector3 = zone._camera.global_position
	var hero: Vector3 = zone.player.global_position
	var gap: float = lens.y - zone._camera_ground(lens)
	if gap < MIN_GAP:
		return "the lens is %.2f m over the ground at (%.1f, %.1f) (under %.1f m: it is in or under the land)" % [gap, lens.x, lens.z, MIN_GAP]
	if lens.z < hero.z - 0.5:
		return "the lens is north of the hero (it has turned round)"
	var forward: Vector3 = -zone._camera.global_transform.basis.z
	if forward.z > -0.2:
		return "the lens does not look north (forward %.2f, %.2f, %.2f)" % [forward.x, forward.y, forward.z]
	if forward.y > 0.35:
		return "the lens looks up (forward y %.2f)" % forward.y
	return ""


static func gap(zone: CapitalScene) -> float:
	var lens: Vector3 = zone._camera.global_position
	return lens.y - zone._camera_ground(lens)


## Stands the hero on every point of `city`'s half with each angle of ANGLES and reports {"checked", "failures": Array[String],
## "lowest": float, "lowest_at": String}. `frames` waits (a Callable taking a frame count, awaited).
static func sweep(zone: CapitalScene, city: bool, frames: Callable) -> Dictionary:
	var failures: Array[String] = []
	var checked: int = 0
	var lowest: float = INF
	var lowest_at: String = ""
	var kept: int = Settings.camera_angle
	for angle: int in ANGLES:
		Settings.set_camera_angle(angle)
		await frames.call(6)
		for point: Dictionary in points(zone, city):
			var pos: Vector3 = point["pos"] as Vector3
			pos.y = zone.builder.height_at(pos)
			zone.player.position = pos
			zone._spawn_grace = 100000.0
			zone._invulnerable = 100000.0
			zone._camera.position = zone.player.position + CameraRig.shape(zone.camera_offset)
			# every frame of the settle counts: the view from underground was a moment of the glide, not only where it ended
			for frame: int in range(SETTLE_FRAMES):
				await frames.call(1)
				if frame < 2:
					continue  # the snap above is the raw offset; the scene's own camera takes over on the next frame
				var found: String = problem(zone)
				var now: float = gap(zone)
				if now < lowest:
					lowest = now
					lowest_at = "%s edge (%.0f, %.0f), angle %d" % [str(point["edge"]), pos.x, pos.z, angle]
				if not found.is_empty():
					failures.append("%s edge at (%.0f, %.0f), angle %d: %s" % [str(point["edge"]), pos.x, pos.z, angle, found])
					break
			checked += 1
	Settings.set_camera_angle(kept)
	await frames.call(6)
	return {"checked": checked, "failures": failures, "lowest": lowest, "lowest_at": lowest_at}
