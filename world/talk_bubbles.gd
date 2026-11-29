class_name TalkBubbles
extends Node3D
## Nov 28 (Part A.2, the owner's request): a small "..." speech bubble over NPCs you can talk to who have no quest for you.
## - Painted-UI look: a cream bubble with a dark outline and three dots, smaller and quieter than the quest marks ("!" / "?").
## - Shows only while the hero is near (NEAR metres, fading out by FAR), so a town does not fill with icons; quest marks keep their range.
## - One marker per NPC: a quest to hand in, then a quest to offer, then the bubble (`TalkMemory.marker`); a spot that wears a quest mark or a
##   goal chevron (`QuestMarkerLayer.is_marked`) shows no bubble. Shops and services are never registered (they keep their own icons).
## - Something new to say (`TalkMemory.State.NEW`): bright, with a gentle bob and a twinkle now and then. Everything heard: dimmed and still.

const NEAR: float = 6.5
const FAR: float = 8.0
const FADE_SPEED: float = 5.0
## The bubble's width in metres (the quest marks are 0.55 m tall; the bubble is smaller and quieter).
const WIDTH: float = 0.46
const HEARD_ALPHA: float = 0.5
const HEARD_TINT: Color = Color(0.82, 0.8, 0.76)
const STATE_EVERY: float = 0.5
const CREAM: Color = Color("f6ecd2")
const INK: Color = Color("2a1d17")

var hero: Node3D
var quest_layer: QuestMarkerLayer
## True while bubbles must stay hidden (dialogue, a menu, a cutscene).
var blocked: Callable = Callable()
## key -> {"figure": Node3D, "spot": spot id, "preview": Callable -> Array[String], "sprite": Sprite3D, "spark": Sprite3D, "alpha": float, "state": TalkMemory.State}
var _entries: Dictionary = {}
var _state_timer: float = 0.0
var _time: float = 0.0
static var _texture: ImageTexture
static var _spark_texture: ImageTexture


static func install(parent: Node, hero_node: Node3D, markers: QuestMarkerLayer, blocked_check: Callable = Callable()) -> TalkBubbles:
	var layer: TalkBubbles = TalkBubbles.new()
	layer.name = "TalkBubbles"
	layer.hero = hero_node
	layer.quest_layer = markers
	layer.blocked = blocked_check
	parent.add_child(layer)
	return layer


func _ready() -> void:
	set_meta(StyleToon.META_NO_TOON, true)


## Adds an NPC: `key` is its saved talk key (`Session.talk_heard`), `spot_id` its quest spot, `preview` what it would say now ([] = unknown).
func register(key: String, figure: Node3D, spot_id: String, preview: Callable = Callable()) -> void:
	if key == "" or figure == null:
		return
	unregister(key)
	var sprite: Sprite3D = Sprite3D.new()
	sprite.name = "TalkBubble_%s" % key.replace(":", "_")
	sprite.texture = bubble_texture()
	sprite.pixel_size = WIDTH / float(sprite.texture.get_width())
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.no_depth_test = true
	sprite.shaded = false
	sprite.render_priority = 3
	sprite.transparent = true
	sprite.modulate.a = 0.0
	sprite.visible = false
	sprite.set_meta(StyleToon.META_NO_TOON, true)
	sprite.set_meta(&"no_occlusion_fade", true)
	add_child(sprite)
	var spark: Sprite3D = Sprite3D.new()
	spark.name = "Twinkle"
	spark.texture = spark_texture()
	spark.pixel_size = 0.16 / float(spark.texture.get_width())
	spark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	spark.no_depth_test = true
	spark.shaded = false
	spark.render_priority = 4
	spark.transparent = true
	spark.position = Vector3(WIDTH * 0.42, WIDTH * 0.3, 0.0)
	spark.modulate.a = 0.0
	spark.set_meta(StyleToon.META_NO_TOON, true)
	sprite.add_child(spark)
	_entries[key] = {"figure": figure, "spot": spot_id, "preview": preview, "sprite": sprite, "spark": spark, "alpha": 0.0, "state": TalkMemory.State.NONE, "phase": float(absi(key.hash()) % 628) / 100.0}


func unregister(key: String) -> void:
	if _entries.has(key):
		var sprite: Sprite3D = (_entries[key] as Dictionary)["sprite"] as Sprite3D
		if is_instance_valid(sprite):
			sprite.queue_free()
		_entries.erase(key)


func keys() -> Array:
	return _entries.keys()


## The bubble of `key` (tests and the probe read it), or null.
func bubble(key: String) -> Sprite3D:
	return (_entries[key] as Dictionary)["sprite"] as Sprite3D if _entries.has(key) else null


## What `key` shows now: TalkMemory.Marker (TURN_IN / OFFER when a quest mark wins, TALK_NEW / TALK_HEARD, NONE).
func marker_for(key: String) -> TalkMemory.Marker:
	if not _entries.has(key):
		return TalkMemory.Marker.NONE
	var entry: Dictionary = _entries[key]
	var mark: String = ""
	if quest_layer != null and is_instance_valid(quest_layer):
		var spot_id: String = str(entry["spot"])
		mark = str(quest_layer.marks().get(spot_id, ""))
		if mark == "" and quest_layer.is_marked(spot_id):
			mark = "goal"
	return TalkMemory.marker(mark, true, state_of(key))


## NEW or HEARD for `key`, from the saved record and the NPC's preview.
func state_of(key: String) -> TalkMemory.State:
	if not _entries.has(key):
		return TalkMemory.State.NONE
	var preview: Array[String] = []
	var call: Callable = (_entries[key] as Dictionary)["preview"] as Callable
	if call.is_valid():
		preview.assign(call.call() as Array)
	return Session.talk_state(key, preview)


## The alpha the bubble fades toward at `distance` metres from the hero.
static func range_alpha(distance: float) -> float:
	if distance <= NEAR:
		return 1.0
	return clampf(1.0 - (distance - NEAR) / (FAR - NEAR), 0.0, 1.0)


func _process(delta: float) -> void:
	_time += delta
	_state_timer -= delta
	var refresh_state: bool = _state_timer <= 0.0
	if refresh_state:
		_state_timer = STATE_EVERY
	var hidden_all: bool = hero == null or not is_instance_valid(hero) or (blocked.is_valid() and bool(blocked.call()))
	for key: Variant in _entries.keys():
		var entry: Dictionary = _entries[key]
		var sprite: Sprite3D = entry["sprite"] as Sprite3D
		var figure: Node3D = entry["figure"] as Node3D if is_instance_valid(entry["figure"]) else null
		if figure == null or not figure.is_inside_tree() or not figure.is_visible_in_tree():
			sprite.visible = false
			continue
		if refresh_state or int(entry["state"]) == TalkMemory.State.NONE:
			entry["marker"] = marker_for(str(key))
			entry["state"] = TalkMemory.State.NEW if entry["marker"] == TalkMemory.Marker.TALK_NEW else TalkMemory.State.HEARD
		var shown: bool = not hidden_all and (entry["marker"] == TalkMemory.Marker.TALK_NEW or entry["marker"] == TalkMemory.Marker.TALK_HEARD)
		var feet: Vector3 = MarkerAnchor.feet(figure)
		var target: float = 0.0
		if shown:
			target = range_alpha(Vector2(hero.global_position.x - feet.x, hero.global_position.z - feet.z).length())
		var alpha: float = move_toward(float(entry["alpha"]), target, FADE_SPEED * delta)
		entry["alpha"] = alpha
		sprite.visible = alpha > 0.01
		if not sprite.visible:
			continue
		var fresh: bool = entry["marker"] == TalkMemory.Marker.TALK_NEW
		var head: Vector3 = MarkerAnchor.head(figure)
		var half: float = float(sprite.texture.get_height()) * sprite.pixel_size * 0.5
		var phase: float = float(entry["phase"])
		var bob: float = sin(_time * 2.2 + phase) * 0.04 if fresh else 0.0
		sprite.position = head + Vector3(0.0, MarkerAnchor.GAP + half + bob, 0.0)
		var tint: Color = Color.WHITE if fresh else HEARD_TINT
		sprite.modulate = Color(tint, alpha * (1.0 if fresh else HEARD_ALPHA))
		var spark: Sprite3D = entry["spark"] as Sprite3D
		# a twinkle about every three seconds while there is something new
		var cycle: float = fmod(_time + phase, 3.0)
		var twinkle: float = clampf(1.0 - absf(cycle - 0.35) / 0.35, 0.0, 1.0) if fresh else 0.0
		spark.modulate.a = twinkle * alpha
		spark.scale = Vector3.ONE * (0.6 + 0.6 * twinkle)
		spark.visible = twinkle > 0.01


## True when `key`'s bubble is showing (any alpha) - the tests and the probe read it.
func is_showing(key: String) -> bool:
	var sprite: Sprite3D = bubble(key)
	return sprite != null and sprite.visible and sprite.modulate.a > 0.01


## The bubble picture: a cream rounded bubble with a dark outline, a tail at the lower left and three dark dots (drawn once, shared).
static func bubble_texture() -> ImageTexture:
	if _texture != null:
		return _texture
	var w: int = 96
	var h: int = 80
	var image: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var body: Rect2 = Rect2(6.0, 6.0, 84.0, 52.0)
	var radius: float = 24.0
	var outline: float = 4.5
	for y: int in range(h):
		for x: int in range(w):
			var p: Vector2 = Vector2(float(x) + 0.5, float(y) + 0.5)
			var d: float = minf(_rounded_box(p, body, radius), _tail(p))
			var color: Color = Color(0, 0, 0, 0)
			if d < 0.0:
				color = INK if d > -outline else CREAM
				# soft inner edge between the outline and the fill
				if d <= -outline and d > -outline - 1.0:
					color = INK.lerp(CREAM, -outline - d)
			elif d < 1.0:
				color = Color(INK, 1.0 - d)
			image.set_pixel(x, y, color)
	for i: int in range(3):
		var centre: Vector2 = Vector2(30.0 + 18.0 * float(i), 32.0)
		for y: int in range(int(centre.y) - 7, int(centre.y) + 8):
			for x: int in range(int(centre.x) - 7, int(centre.x) + 8):
				var dist: float = Vector2(float(x) + 0.5, float(y) + 0.5).distance_to(centre)
				if dist < 6.0:
					var edge: float = clampf(6.0 - dist, 0.0, 1.0)
					image.set_pixel(x, y, CREAM.lerp(INK, edge))
	_texture = ImageTexture.create_from_image(image)
	return _texture


## A small four-point star for the twinkle.
static func spark_texture() -> ImageTexture:
	if _spark_texture != null:
		return _spark_texture
	var size: int = 32
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y: int in range(size):
		for x: int in range(size):
			var p: Vector2 = Vector2(float(x) + 0.5 - 16.0, float(y) + 0.5 - 16.0).abs()
			var star: float = 1.0 - (sqrt(p.x) + sqrt(p.y)) / 4.2
			var a: float = clampf(star * 2.2, 0.0, 1.0)
			image.set_pixel(x, y, Color(1.0, 0.97, 0.82, a))
	_spark_texture = ImageTexture.create_from_image(image)
	return _spark_texture


static func _rounded_box(p: Vector2, box: Rect2, radius: float) -> float:
	var centre: Vector2 = box.get_center()
	var half: Vector2 = box.size * 0.5 - Vector2(radius, radius)
	var q: Vector2 = (p - centre).abs() - half
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - radius


## The tail: a small triangle from the bubble's lower left down to a point.
static func _tail(p: Vector2) -> float:
	var a: Vector2 = Vector2(24.0, 50.0)
	var b: Vector2 = Vector2(44.0, 54.0)
	var c: Vector2 = Vector2(18.0, 75.0)
	return _triangle(p, a, b, c)


static func _triangle(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> float:
	var e0: Vector2 = b - a
	var e1: Vector2 = c - b
	var e2: Vector2 = a - c
	var v0: Vector2 = p - a
	var v1: Vector2 = p - b
	var v2: Vector2 = p - c
	var pq0: Vector2 = v0 - e0 * clampf(v0.dot(e0) / e0.dot(e0), 0.0, 1.0)
	var pq1: Vector2 = v1 - e1 * clampf(v1.dot(e1) / e1.dot(e1), 0.0, 1.0)
	var pq2: Vector2 = v2 - e2 * clampf(v2.dot(e2) / e2.dot(e2), 0.0, 1.0)
	var s: float = signf(e0.x * e2.y - e0.y * e2.x)
	var d0: Vector2 = Vector2(pq0.dot(pq0), s * (v0.x * e0.y - v0.y * e0.x))
	var d1: Vector2 = Vector2(pq1.dot(pq1), s * (v1.x * e1.y - v1.y * e1.x))
	var d2: Vector2 = Vector2(pq2.dot(pq2), s * (v2.x * e2.y - v2.y * e2.x))
	var d: Vector2 = Vector2(minf(minf(d0.x, d1.x), d2.x), minf(minf(d0.y, d1.y), d2.y))
	return -sqrt(d.x) * signf(d.y)
