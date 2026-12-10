class_name HeapBeanProbe
extends RefCounted
## Dec 9 night (Part B8): the Verdant Dump's Magic Beans against the places that need one. Every vine growth spot (a sprout
## mound: two vine bridges, two beanstalks) takes one bean, so the zone must lay out at least one bean per mound plus a spare, and
## each bean must be findable: on ground the hero can stand beside, and each mound with a bean of its own on its terrace.
##   bash tools/run_bean_probe.sh        (also run by tests/test_dec09n_beans.gd)

## The fewest spare beans.
const SPARE: int = 1
## How close the hero must be able to stand to a bean (the pickup spot's reach).
const REACH: float = 1.4
## A mound's own bean lies at most this far away, on the same terrace.
const NEAR: float = 16.0


## {"beans": n, "mounds": n, "rows": [text], "problems": [text]}
static func run() -> Dictionary:
	var problems: Array[String] = []
	var rows: Array[String] = []
	var builder: HeapBuilder = HeapBuilder.new()
	builder.layout.build()
	builder._index_obstacles()
	var beans: Dictionary = {}
	for pickup_id: String in HeapZone.PICKUPS.keys():
		if HeapZone.pickup_kind(pickup_id) != "bean":
			continue
		var at: Vector3 = builder.anchor("pickup_" + pickup_id)
		beans[pickup_id] = at
		var standable: bool = false
		for step: int in range(16):
			var angle: float = TAU * float(step) / 16.0
			for distance: float in [0.0, 0.7, 1.2]:
				if builder.is_walkable(at + Vector3(cos(angle), 0.0, sin(angle)) * distance, 0.35):
					standable = true
		rows.append("bean %s at (%.1f, %.1f), terrace %d, %s" % [pickup_id, at.x, at.z, HeapLayout.tier_at(at.x, at.z), "reachable" if standable else "NOT reachable"])
		if not standable:
			problems.append("%s at (%.1f, %.1f): the hero cannot stand within %.1f m of it" % [pickup_id, at.x, at.z, REACH])
	var mounds: int = 0
	var taken: Dictionary = {}
	for growth: HeapGrowth.Growth in HeapGrowth.all():
		if growth.how != "bean":
			continue
		mounds += 1
		var mound: Vector3 = builder.anchor(growth.anchor)
		var tier: int = HeapLayout.tier_at(mound.x, mound.z)
		var best: String = ""
		var best_distance: float = INF
		for pickup_id: String in beans.keys():
			var at: Vector3 = beans[pickup_id] as Vector3
			var distance: float = Vector2(at.x - mound.x, at.z - mound.z).length()
			if not taken.has(pickup_id) and HeapLayout.tier_at(at.x, at.z) == tier and distance < best_distance:
				best = pickup_id
				best_distance = distance
		if best.is_empty() or best_distance > NEAR:
			problems.append("%s (%s) on terrace %d has no bean of its own within %.0f m" % [growth.id, growth.title, tier, NEAR])
			rows.append("mound %s on terrace %d: NO bean nearby" % [growth.id, tier])
		else:
			taken[best] = true
			rows.append("mound %s on terrace %d: %s, %.1f m away" % [growth.id, tier, best, best_distance])
	if beans.size() < mounds + SPARE:
		problems.append("%d beans for %d growth spots: at least %d are needed (one each and %d spare)" % [beans.size(), mounds, mounds + SPARE, SPARE])
	return {"beans": beans.size(), "mounds": mounds, "rows": rows, "problems": problems}
