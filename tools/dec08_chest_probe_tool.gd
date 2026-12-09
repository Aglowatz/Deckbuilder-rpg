extends RefCounted
## Dec 8 (Part D1): where can the well key's chest stand on the east side of Crosspath? Prints the town's anchors and bounds, then for each
## candidate (--at=x,z;x,z...) whether it is walkable ground, reachable from the spawn, and how far the nearest obstacle, anchor and
## building are.   Godot --headless --path . -s res://tools/dec08_chest_probe.gd (the launcher; the work is here) -- --at=44,8;46,14
func run() -> bool:
	var t: TownBuilder = TownBuilder.new()
	var root: Node3D = Node3D.new()
	t.build(root)
	TownSquare.build(root, t, GraphicsQuality.Level.MEDIUM)
	var step: float = 0.45
	var start: Vector3 = t.anchors["spawn"] as Vector3
	var seen: Dictionary = {}
	var queue: Array[Vector2i] = [Vector2i(roundi(start.x / step), roundi(start.z / step))]
	seen[queue[0]] = true
	var head: int = 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if seen.has(n):
				continue
			if t.is_walkable(Vector3(float(n.x) * step, 0.0, float(n.y) * step)):
				seen[n] = true
				queue.append(n)
	print("probe: bounds ", t.map_bounds(), " reachable cells ", seen.size())
	var keys: Array = t.anchors.keys()
	keys.sort()
	for key: Variant in keys:
		var a: Vector3 = t.anchors[key] as Vector3
		print("probe: anchor %-30s %.1f, %.1f" % [str(key), a.x, a.z])
	for shop: TownLayout.Shop in TownLayout.shops():
		print("probe: shop %-18s %s centre %.1f, %.1f" % [shop.key, shop.kind, shop.center.x, shop.center.z])
	for arg: String in OS.get_cmdline_user_args():
		if not arg.begins_with("--at="):
			continue
		for pair: String in arg.substr(5).split(";", false):
			var at: Vector3 = Vector3(float(pair.get_slice(",", 0)), 0.0, float(pair.get_slice(",", 1)))
			var front: Vector3 = at + Vector3(0.0, 0.0, 1.3)
			var cell: Vector2i = Vector2i(roundi(front.x / step), roundi(front.z / step))
			var near_obstacle: float = 1e9
			for obstacle: Vector3 in t.obstacles:
				near_obstacle = minf(near_obstacle, Vector2(obstacle.x - at.x, obstacle.y - at.z).length() - obstacle.z)
			var near_anchor: float = 1e9
			var which: String = ""
			for key: Variant in keys:
				var a: Vector3 = t.anchors[key] as Vector3
				if Vector2(a.x - at.x, a.z - at.z).length() < near_anchor:
					near_anchor = Vector2(a.x - at.x, a.z - at.z).length()
					which = str(key)
			print("probe: at %.1f, %.1f floor %s walkable %s front reachable %s in building %s nearest obstacle %.1f nearest anchor %s %.1f plaza %.1f" % [at.x, at.z,
				t.is_floor_at(at), t.is_walkable(at), seen.has(cell), TownBuilder.in_building(at, 0.5), near_obstacle, which, near_anchor, Vector2(at.x - TownLayout.PLAZA.x, at.z - TownLayout.PLAZA.z).length()])
	return true
