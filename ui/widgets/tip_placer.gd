class_name TipPlacer
extends RefCounted
## Dec 30 (Part A): where a tutorial tip goes. A tip sits right next to the thing it explains, with an arrow to it, and never on it
## nor on anything the player needs to see (the caller's `hard` list: units, the hand, the turn panel, the buttons, the counters,
## the rules list). The order:
##   1. each side of the target, the side facing the centre of the screen first, sliding along that side;
##   2. the same with the tip a little smaller (SCALES);
##   3. the nearest free corner of the screen, then the nearest free spot anywhere;
##   4. only if the screen has no free spot at all: the spot that covers least.
## `soft` rectangles (piles, the log's button) are avoided when a side spot allows it and given up before the tip is shrunk.
## Everything is in canvas units. Used by the battle's TutorialLayer and by TipPanel (shops, the Deck Station, packs, maps).

const GAP: float = 36.0
const MARGIN: float = 16.0
## Kept clear around every protected rectangle.
const PAD: float = 6.0
const SCALES: Array[float] = [1.0, 0.88, 0.78]
const SLIDE_STEP: float = 40.0
const SCAN_STEP: float = 40.0

## How the last answer was found: "side", "shrunk", "corner", "dock" or "overlap" (tests and the tip check read it).
const MODE_SIDE: String = "side"
const MODE_SHRUNK: String = "shrunk"
const MODE_CORNER: String = "corner"
const MODE_DOCK: String = "dock"
const MODE_OVERLAP: String = "overlap"


## {"position": Vector2 (top-left), "scale": float, "mode": String}. `size` is the tip's size at scale 1.
static func place(target: Rect2, size: Vector2, hard: Array[Rect2], soft: Array[Rect2], screen: Rect2 = Rect2(0, 0, 1920, 1080)) -> Dictionary:
	var blockers: Array[Rect2] = _solid(hard)
	if target.has_area():
		blockers.append(target)
	var both: Array[Rect2] = blockers.duplicate()
	both.append_array(_solid(soft))
	var inside: Rect2 = screen.grow(-MARGIN)
	if target.has_area():
		for scale: float in SCALES:
			var box: Vector2 = size * scale
			var spots: Array[Vector2] = side_spots(target, box, inside, screen.get_center())
			for avoid: Array[Rect2] in [both, blockers]:
				for spot: Vector2 in spots:
					if is_clear(Rect2(spot, box), avoid, inside):
						return {"position": spot, "scale": scale, "mode": MODE_SIDE if is_equal_approx(scale, 1.0) else MODE_SHRUNK}
	var from: Vector2 = target.get_center() if target.has_area() else screen.get_center()
	for scale: float in SCALES:
		var box: Vector2 = size * scale
		for spot: Vector2 in corner_spots(box, inside, from):
			if is_clear(Rect2(spot, box), blockers, inside):
				return {"position": spot, "scale": scale, "mode": MODE_CORNER}
		var free: Vector2 = nearest_free(box, blockers, inside, from)
		if free.x > -INF:
			return {"position": free, "scale": scale, "mode": MODE_DOCK}
	# Nothing is free at any size: cover as little as possible.
	var small: Vector2 = size * SCALES[SCALES.size() - 1]
	var best: Vector2 = inside.position
	var least: float = INF
	var y: float = inside.position.y
	while y <= inside.end.y - small.y:
		var x: float = inside.position.x
		while x <= inside.end.x - small.x:
			var covered: float = overlap_area(Rect2(Vector2(x, y), small), blockers)
			if covered < least:
				least = covered
				best = Vector2(x, y)
			x += SCAN_STEP
		y += SCAN_STEP
	return {"position": best, "scale": SCALES[SCALES.size() - 1], "mode": MODE_OVERLAP}


static func _solid(rects: Array[Rect2]) -> Array[Rect2]:
	var result: Array[Rect2] = []
	for rect: Rect2 in rects:
		if rect.has_area():
			result.append(rect)
	return result


## True when `box` is fully inside `inside` and touches none of `avoid` (each grown by PAD).
static func is_clear(box: Rect2, avoid: Array[Rect2], inside: Rect2) -> bool:
	if not inside.grow(0.5).encloses(box):
		return false
	for rect: Rect2 in avoid:
		if rect.has_area() and box.intersects(rect.grow(PAD)):
			return false
	return true


## The area of `box` that lies on any of `rects` (overlaps between them counted twice: it is only used to compare spots).
static func overlap_area(box: Rect2, rects: Array[Rect2]) -> float:
	var total: float = 0.0
	for rect: Rect2 in rects:
		var shared: Rect2 = box.intersection(rect)
		total += shared.get_area()
	return total


## The first rectangle of `rects` that `box` touches (no padding), or an empty one: what the tip check reports.
static func first_overlap(box: Rect2, rects: Array[Rect2]) -> Rect2:
	for rect: Rect2 in rects:
		if rect.has_area() and box.intersects(rect):
			return rect
	return Rect2()


## Spots beside the target, best first: the four sides ordered by how much they face `centre`, each side centred on the target
## first and then slid along it in SLIDE_STEP steps (the tip keeps touching the target's span, so it stays "next to" it).
static func side_spots(target: Rect2, box: Vector2, inside: Rect2, centre: Vector2) -> Array[Vector2]:
	var toward: Vector2 = centre - target.get_center()
	var sides: Array[Vector2] = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
	sides.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.dot(toward) > b.dot(toward))
	var result: Array[Vector2] = []
	var middle: Vector2 = target.get_center()
	for side: Vector2 in sides:
		var slides: Array[float] = [0.0]
		var reach: float = (target.size.y + box.y if side.x != 0.0 else target.size.x + box.x) * 0.5 - 30.0
		var step: float = SLIDE_STEP
		while step <= reach:
			slides.append(step)
			slides.append(-step)
			step += SLIDE_STEP
		for slide: float in slides:
			var spot: Vector2
			if side == Vector2.LEFT:
				spot = Vector2(target.position.x - GAP - box.x, middle.y - box.y * 0.5 + slide)
			elif side == Vector2.RIGHT:
				spot = Vector2(target.end.x + GAP, middle.y - box.y * 0.5 + slide)
			elif side == Vector2.UP:
				spot = Vector2(middle.x - box.x * 0.5 + slide, target.position.y - GAP - box.y)
			else:
				spot = Vector2(middle.x - box.x * 0.5 + slide, target.end.y + GAP)
			# A slide may be pulled back inside the screen along its side; never across the gap.
			if side.x != 0.0:
				spot.y = clampf(spot.y, inside.position.y, maxf(inside.position.y, inside.end.y - box.y))
			else:
				spot.x = clampf(spot.x, inside.position.x, maxf(inside.position.x, inside.end.x - box.x))
			if not result.has(spot):
				result.append(spot)
	return result


## The four corners of the screen, the one nearest `from` first.
static func corner_spots(box: Vector2, inside: Rect2, from: Vector2) -> Array[Vector2]:
	var result: Array[Vector2] = [
		inside.position,
		Vector2(inside.end.x - box.x, inside.position.y),
		Vector2(inside.position.x, inside.end.y - box.y),
		inside.end - box,
	]
	result.sort_custom(func(a: Vector2, b: Vector2) -> bool: return (a + box * 0.5).distance_squared_to(from) < (b + box * 0.5).distance_squared_to(from))
	return result


## The free spot whose middle is nearest `from`, on a SCAN_STEP grid; Vector2(-INF, -INF) when there is none.
static func nearest_free(box: Vector2, avoid: Array[Rect2], inside: Rect2, from: Vector2) -> Vector2:
	var best: Vector2 = Vector2(-INF, -INF)
	var best_distance: float = INF
	var y: float = inside.position.y
	while y <= inside.end.y - box.y + 0.5:
		var x: float = inside.position.x
		while x <= inside.end.x - box.x + 0.5:
			var spot: Vector2 = Vector2(x, y)
			var distance: float = (spot + box * 0.5).distance_squared_to(from)
			if distance < best_distance and is_clear(Rect2(spot, box), avoid, inside):
				best = spot
				best_distance = distance
			x += SCAN_STEP
		y += SCAN_STEP
	return best


## Where the arrow leaves the tip: the point of `box` nearest the target's middle, kept off the tip's corners.
static func arrow_start(box: Rect2, target: Rect2) -> Vector2:
	var tip: Vector2 = target.get_center()
	var inset: Vector2 = Vector2(minf(30.0, box.size.x * 0.5), minf(20.0, box.size.y * 0.5))
	return Vector2(clampf(tip.x, box.position.x + inset.x, box.end.x - inset.x), clampf(tip.y, box.position.y + inset.y, box.end.y - inset.y))
