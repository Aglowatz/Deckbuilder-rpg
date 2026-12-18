class_name TownPlayer
extends Node3D
## The walkable hero: WASD / arrow movement on the town's hex tiles with simple circle
## collisions (TownBuilder.is_walkable), turning, idle/walk animations and footstep sounds.

const SPEED: float = StorybookScale.WALK_SPEED
const MODEL_SCALE: float = StorybookScale.MODEL_SCALE

var town: WalkableArea
var input_enabled: bool = true
var model: Node3D
var _animation: AnimationPlayer
var _current_animation: StringName = &""
var _step_timer: float = 0.0
var _velocity: Vector3 = Vector3.ZERO
## Camera yaw the movement keys are relative to (the town camera never rotates).
var move_yaw: float = 0.0
## While true (thrown, falling, fading) the scene drives the position, including its height.
var airborne: bool = false
## When set, the hero plays this animation and ignores input (running in the hamster wheel).
var forced_animation: StringName = &""
## Brief 8: 1.0 on foot; a mount makes it faster. `moving` is true while a movement key is held this frame.
var speed_multiplier: float = 1.0
## Overnight Oct 16: gear outside battle (Gotta-Go Galoshes: OVERWORLD_SPEED_PERCENT), re-read from the equipped pieces twice a second.
var gear_speed: float = 1.0
var _gear_timer: float = 0.0
var moving: bool = false
## Overnight Oct 30-31, Part 3: sprinting this frame (Shift held, a controller's left-stick click until the hero stops, or Settings > Always
## sprint, where holding Shift walks). Not on a mount (it is faster already) and not in scripted moves.
var sprinting: bool = false
var _pad_sprint: bool = false
## Dec 18 (trailer v2, "Tessar stands in people"): the people of the scene (the figures of its talk spots), re-read twice a second. The
## hero keeps PERSON_SPACE metres from each one's middle (it was 0.6 m: the two painted figures drew over each other), and when a talk
## starts while he covers the person or stands behind them, he steps to their side and the two turn to face each other.
const PERSON_SPACE: float = 0.85
const TALK_REACH: float = 1.7
const TALK_OVERLAP: float = 0.75
const TALK_SIDE: float = 1.05
const TALK_TOWARD_CAMERA: float = 0.25
var _people: Array[Node3D] = []
var _talking: bool = false
var _stance: Vector3 = Vector3.INF
var _stance_person: Node3D


func setup(town_builder: WalkableArea, model_name: String, start: Vector3) -> void:
	town = town_builder
	Audio.set_ground(town_builder)
	position = start
	if model_name == "Hero":
		model = _hero_model()
		# World sounds are heard from the hero (AudioManager places the listener here).
		add_to_group(&"audio_hero")
	else:
		model = ModelKit.character(model_name)
	if model_name == "Hero" and model.has_meta("hero_model") and not EventBus.cosmetics_changed.is_connected(_on_cosmetics_changed):
		EventBus.cosmetics_changed.connect(_on_cosmetics_changed)
	add_child(model)
	model.scale = Vector3.ONE * MODEL_SCALE
	_animation = ModelKit.animation_player(model)
	_play(&"Idle")


## The hero is the painted 2.5D sprite (`SpriteActor`, docs/art/world_rollout.md); the 3D rogue is only the fallback when the sprite art is missing.
func _hero_model() -> Node3D:
	if SpriteLibrary.has_character("PLAYER"):
		var actor: SpriteActor = SpriteActor.new()
		actor.name = "HeroSprite"
		actor.character = "PLAYER"
		actor.natural_scale = MODEL_SCALE
		return actor
	return HeroModel.build(Session.cosmetics)


func _process(delta: float) -> void:
	_gear_timer -= delta
	if _gear_timer <= 0.0:
		_gear_timer = 0.5
		gear_speed = 1.0 + float(ExpansionGear.equipped_total(Session.profile, Modifier.Kind.OVERWORLD_SPEED_PERCENT)) / 100.0
		_people = people_of(get_parent())
	_update_talk_stance(delta)
	if forced_animation != &"":
		_play(forced_animation)
		return
	var direction: Vector2 = _read_input() if input_enabled else Vector2.ZERO
	if direction != Vector2.ZERO:
		auto_walking = false
	elif auto_walking and input_enabled:
		direction = _auto_direction(delta)
	if direction != Vector2.ZERO:
		var world_dir: Vector3 = Vector3(direction.x, 0.0, direction.y).rotated(Vector3.UP, move_yaw).normalized()
		var was_sprinting: bool = sprinting
		sprinting = wants_sprint()
		if sprinting and not was_sprinting and input_enabled:
			Audio.sfx(&"sprint_start")  # Part 8: a short whoosh as the hero breaks into a run
		_velocity = world_dir * SPEED * speed_multiplier * gear_speed * minf(direction.length(), 1.0) * (SPRINT if sprinting else 1.0)
		moving = true
		_move(_velocity * delta)
		var target_yaw: float = atan2(world_dir.x, world_dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, target_yaw, 1.0 - exp(-14.0 * delta))
		_play(&"Walking_A")
		# The painted hero steps on its walk cycle's foot contacts (WorldSprite); only the 3D fallback model keeps the old timer.
		if not model is SpriteActor:
			_step_timer -= delta
			if _step_timer <= 0.0:
				_step_timer = 0.34
				Audio.footstep(position, true)
	else:
		_velocity = Vector3.ZERO
		moving = false
		sprinting = false
		_pad_sprint = false
		_play(&"Idle")
		_step_timer = 0.0
	if not airborne:
		var ground: float = town.height_at(position)
		if absf(position.y - ground) > 0.001:
			position.y = lerpf(position.y, ground, 1.0 - exp(-16.0 * delta))


## The walk direction: keys give a unit vector (diagonals normalised, as before); controller support (Oct 26): the left stick gives its tilt, so a
## half-tilted stick walks slower (never below MIN_STICK_SPEED, so the hero does not creep).
func _read_input() -> Vector2:
	var result: Vector2 = Vector2.ZERO
	if _key_held(&"move_up"):
		result.y -= 1.0
	if _key_held(&"move_down"):
		result.y += 1.0
	if _key_held(&"move_left"):
		result.x -= 1.0
	if _key_held(&"move_right"):
		result.x += 1.0
	if result != Vector2.ZERO:
		return result.normalized()
	var stick: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if stick == Vector2.ZERO:
		return stick
	return stick.normalized() * clampf(stick.length(), MIN_STICK_SPEED, 1.0)


const MIN_STICK_SPEED: float = 0.4
## Fable pass Nov 1 (Part 7): a click on an NPC or a spot walks the hero there (`walk_to`, from the town and zone scenes); any key or
## stick input cancels it, and a walk that makes no progress for AUTO_WALK_TIMEOUT seconds gives up.
const AUTO_WALK_TIMEOUT: float = 6.0
var auto_target: Vector3 = Vector3.ZERO
var auto_walking: bool = false
var _auto_time: float = 0.0


func walk_to(target: Vector3) -> void:
	auto_target = target
	auto_walking = true
	_auto_time = 0.0


func stop_walking() -> void:
	auto_walking = false


## The input-frame direction toward the auto-walk target (what `_read_input` would return), or zero once there.
func _auto_direction(delta: float) -> Vector2:
	var flat: Vector3 = Vector3(auto_target.x - position.x, 0.0, auto_target.z - position.z)
	_auto_time += delta
	if flat.length() < 0.35 or _auto_time > AUTO_WALK_TIMEOUT:
		auto_walking = false
		return Vector2.ZERO
	var local: Vector3 = flat.normalized().rotated(Vector3.UP, -move_yaw)
	return Vector2(local.x, local.z)
## Overnight Oct 30-31, Part 3: the sprint speed (x the walk; the walk animation plays faster to match).
const SPRINT: float = 1.65


## Whether the hero sprints now: Shift held (or not held with Always sprint), or a controller's left-stick click (latched until it stops).
## On foot only (`speed_multiplier` 1.0: a mount is faster already).
func wants_sprint() -> bool:
	if speed_multiplier != 1.0 or airborne:
		return false
	if InputMap.has_action(&"sprint") and Input.is_action_just_pressed(&"sprint") and InputDevice.using_pad():
		_pad_sprint = not _pad_sprint
	var held: bool = InputMap.has_action(&"sprint") and Input.is_action_pressed(&"sprint") and not InputDevice.using_pad()
	return _pad_sprint or (held != Settings.always_sprint)


## A movement action held at full strength (a key or a D-pad button); a stick reads weaker than 1 and goes through `Input.get_vector`.
func _key_held(action: StringName) -> bool:
	return Input.get_action_strength(action) >= 0.99


## Moves by `step`, sliding along obstacles when the full step is blocked (`slide_step`).
func _move(step: Vector3) -> void:
	position += slide_step(position, step, func(at: Vector3) -> bool: return town.is_walkable(at) and clear_of_people(at, _people, PERSON_SPACE, position))


## The figures of a scene's talk spots (`TownScene.Spot.figure`): the people the hero talks to. Wandering townsfolk are not in it; they
## keep their small core, so they never block the way.
static func people_of(scene: Node) -> Array[Node3D]:
	var result: Array[Node3D] = []
	if scene == null or not ("spots" in scene):
		return result
	for spot: Variant in scene.get("spots") as Array:
		var figure: Variant = spot.get("figure") if spot is Object and "figure" in spot else null
		if figure is Node3D and is_instance_valid(figure) and (figure as Node3D).is_inside_tree() and (figure as Node3D).visible and not result.has(figure):
			result.append(figure as Node3D)
	return result


## True when `at` keeps PERSON_SPACE from the middle of every person. With `from` (where the hero stands now), a person whose space he
## is already in only stops steps that go deeper: he can always walk out, and somebody who stands on him (a companion at his heels, a
## scene that placed him beside someone) never switches the rest of the walk rules off.
static func clear_of_people(at: Vector3, people: Array[Node3D], space: float = PERSON_SPACE, from: Vector3 = Vector3.INF) -> bool:
	for person: Node3D in people:
		if not is_instance_valid(person):
			continue
		var there: Vector3 = person.global_position
		var dx: float = at.x - there.x
		var dz: float = at.z - there.z
		var gap: float = dx * dx + dz * dz
		if gap >= space * space:
			continue
		if from == Vector3.INF:
			return false
		var fx: float = from.x - there.x
		var fz: float = from.z - there.z
		if gap < fx * fx + fz * fz - 0.000001:
			return false
	return true


## Where the hero should stand to talk to the person at `there`, or Vector3.INF to stay put. `right` and `toward_camera` are the screen's
## right and the direction to the lens on the ground. He moves only when he is within reach and covers them (or is covered by them) as
## the camera sees it: less than TALK_OVERLAP to the side. Then he takes the side he is already nearer to (the other when that is not
## walkable), TALK_SIDE across and a little toward the camera.
static func talk_stance(hero: Vector3, there: Vector3, right: Vector3, toward_camera: Vector3, walkable: Callable) -> Vector3:
	var offset: Vector3 = Vector3(hero.x - there.x, 0.0, hero.z - there.z)
	if offset.length() > TALK_REACH:
		return Vector3.INF
	var across: float = offset.dot(right)
	if absf(across) >= TALK_OVERLAP:
		return Vector3.INF
	var first: float = -1.0 if across < 0.0 else 1.0
	for side: float in [first, -first]:
		var spot: Vector3 = there + right * side * TALK_SIDE + toward_camera * TALK_TOWARD_CAMERA
		spot.y = hero.y
		if bool(walkable.call(spot)):
			return spot
	return Vector3.INF


## When the scene's dialogue box opens next to a person, the hero takes his talk stance (see `talk_stance`) and the two face each other.
func _update_talk_stance(delta: float) -> void:
	var scene: Node = get_parent()
	var box: Variant = scene.get("dialogue") if scene != null and "dialogue" in scene else null
	var talking: bool = box is DialogueBox and (box as DialogueBox).active
	if talking and not _talking and not airborne and forced_animation == &"":
		var camera: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
		var nearest: Node3D = null
		for person: Node3D in people_of(scene):
			if nearest == null or position.distance_squared_to(person.global_position) < position.distance_squared_to(nearest.global_position):
				nearest = person
		if camera != null and nearest != null:
			var right: Vector3 = camera.global_transform.basis.x
			right.y = 0.0
			var back: Vector3 = camera.global_transform.basis.z
			back.y = 0.0
			if right.length() > 0.01 and back.length() > 0.01:
				_stance = talk_stance(position, nearest.global_position, right.normalized(), back.normalized(), func(at: Vector3) -> bool: return town.is_walkable(at))
				_stance_person = nearest if _stance != Vector3.INF else null
	_talking = talking
	if _stance == Vector3.INF:
		return
	if not talking or not is_instance_valid(_stance_person):
		_stance = Vector3.INF
		return
	var flat: Vector3 = Vector3(_stance.x - position.x, 0.0, _stance.z - position.z)
	var step: float = SPEED * 1.2 * delta
	if flat.length() <= step:
		position.x = _stance.x
		position.z = _stance.z
		_stance = Vector3.INF
		face(_stance_person.global_position)
		if _stance_person is SpriteActor:
			var toward: Vector3 = position - _stance_person.global_position
			_stance_person.rotation.y = atan2(toward.x, toward.z)
		return
	position += flat.normalized() * step
	model.rotation.y = lerp_angle(model.rotation.y, atan2(flat.x, flat.z), 1.0 - exp(-14.0 * delta))


## Fix pass Nov 7 (item 2): the hero's body is a circle (the walkability test's body radius) that SLIDES along whatever it meets. Blocked
## head-on, the step turns toward the wall's tangent in SLIDE_ANGLES steps (shortened by the cosine, like a projection onto the wall), so
## a bench, a lamp post, a plinth or a round fountain is walked round instead of stopping the hero dead; then the old axis slides. A hero
## already standing on blocked ground (a spawn inside a prop) may step out freely. Returns the offset actually moved.
const SLIDE_ANGLES: Array[float] = [15.0, 30.0, 45.0, 60.0, 75.0, 85.0]


static func slide_step(from: Vector3, step: Vector3, walkable: Callable) -> Vector3:
	if step == Vector3.ZERO:
		return Vector3.ZERO
	if bool(walkable.call(from + step)):
		return step
	if not bool(walkable.call(from)):
		return step  # stuck inside something: let the hero walk out
	for degrees: float in SLIDE_ANGLES:
		var radians: float = deg_to_rad(degrees)
		var scale: float = cos(radians)
		for sign: float in [1.0, -1.0]:
			var turned: Vector3 = step.rotated(Vector3.UP, radians * sign) * scale
			if bool(walkable.call(from + turned)):
				return turned
	for axis_step: Vector3 in [Vector3(step.x, 0.0, 0.0), Vector3(0.0, 0.0, step.z)]:
		if axis_step != Vector3.ZERO and bool(walkable.call(from + axis_step)):
			return axis_step
	return Vector3.ZERO


## Nov 3-4, Part A5: runs on the spot (the walk cycle at `cycles` per second) facing `direction`; 0 cycles = back to normal (idle when still).
func run_in_place(cycles: float, direction: Vector3 = Vector3.ZERO) -> void:
	if direction != Vector3.ZERO:
		model.rotation.y = atan2(direction.x, direction.z)
	var actor: SpriteActor = model as SpriteActor
	if actor == null or actor.sprite == null:
		forced_animation = &"Running_A" if cycles > 0.0 else &""  # the 3D fallback hero
		return
	if direction != Vector3.ZERO:
		actor.sprite.snap_heading(direction)
	actor.sprite.run_cycles = maxf(cycles, 0.0)


func face(target: Vector3) -> void:
	var offset: Vector3 = target - position
	model.rotation.y = atan2(offset.x, offset.z)


func _play(animation_name: StringName) -> void:
	if _animation == null or _current_animation == animation_name:
		return
	if not _animation.has_animation(animation_name):
		return
	_current_animation = animation_name
	_animation.play(animation_name, 0.2)


func _on_cosmetics_changed() -> void:
	if model != null and is_instance_valid(model) and model.has_meta("hero_model"):
		HeroModel.refresh(model, Session.cosmetics)


func _exit_tree() -> void:
	if EventBus.cosmetics_changed.is_connected(_on_cosmetics_changed):
		EventBus.cosmetics_changed.disconnect(_on_cosmetics_changed)
