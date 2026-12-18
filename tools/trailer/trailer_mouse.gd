class_name TrailerMouse
extends UiDriver
## Dec 17 night (the trailer generator, Part A2): the bots' mouse (`UiDriver`), moved like a hand. With `smooth` on, every click, drag
## and hover of a script - and of the built-in battle player, which uses the same driver - glides to its target over a fraction of a
## second: a slow start and stop, a slight bow in the path, a few pixels of overshoot that settle back, and a short rest before the
## button goes down. Nothing teleports. With `smooth` off it is the plain driver.
## The moves are counted in frames, so a shot filmed at a fixed 60 fps moves the same way every time.

const FPS: float = 60.0

var smooth: bool = false
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


## How long a move of `distance` canvas pixels takes: quick for a short hop, never slower than a relaxed sweep across the screen.
static func glide_seconds(distance: float) -> float:
	return clampf(0.2 + distance * 0.00042, 0.26, 0.85)


## Where the pointer is `t` (0..1) of the way through a glide: minimum-jerk easing toward a point a little past the target, bowed
## sideways by `bow` pixels at the middle. (The settle back onto the target is a second, short move.)
static func glide_point(from: Vector2, to: Vector2, t: float, bow: float, overshoot: float) -> Vector2:
	var span: Vector2 = to - from
	var distance: float = span.length()
	if distance < 0.001:
		return to
	var along: Vector2 = span / distance
	var eased: float = t * t * t * (t * (6.0 * t - 15.0) + 10.0)
	return from.lerp(to + along * overshoot, eased) + Vector2(-along.y, along.x) * bow * sin(PI * t)


func glide(to: Vector2, seconds: float = -1.0) -> void:
	var from: Vector2 = mouse
	var distance: float = from.distance_to(to)
	if not smooth or distance < 3.0:
		await super.move_to(to)
		return
	var time: float = seconds if seconds > 0.0 else glide_seconds(distance)
	var steps: int = maxi(3, int(round(time * FPS)))
	var bow: float = distance * rng.randf_range(0.015, 0.05) * (1.0 if rng.randf() < 0.5 else -1.0)
	var overshoot: float = minf(12.0, distance * 0.03)
	for step: int in range(1, steps + 1):
		await super.move_to(glide_point(from, to, float(step) / float(steps), bow, overshoot))
	var past: Vector2 = mouse
	for step: int in range(1, 7):
		var back: float = float(step) / 6.0
		await super.move_to(past.lerp(to, 1.0 - (1.0 - back) * (1.0 - back)))


func move_to(pos: Vector2) -> void:
	await glide(pos)


func click(pos: Vector2, button_index: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	await glide(pos)
	if smooth:
		await frames(5)
	await press(pos, button_index)
	if smooth:
		await frames(4)
	await release(pos, button_index)


func drag(from: Vector2, to: Vector2) -> void:
	await glide(from)
	if smooth:
		await frames(6)
	await press(from)
	if smooth:
		await frames(3)
		await glide(to, glide_seconds(from.distance_to(to)) * 1.35)
		await frames(5)
	else:
		for step: int in range(1, 7):
			await super.move_to(from.lerp(to, float(step) / 6.0))
	await release(to)
