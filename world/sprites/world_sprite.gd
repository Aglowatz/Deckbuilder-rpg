class_name WorldSprite
extends Node3D
## A painted 2.5D character standing in the 3D world (docs/art/world_look_test.md, docs/art/world_rollout.md): an upright camera-facing card that picks one of eight drawn
## directions from where its body points relative to the camera, walks with a four-frame cycle paced by its speed, breathes when still, and is lit, rim-lit and shadowed by
## the scene. Art: five drawn directions (FRONT, FRONTSIDE, SIDE, BACKSIDE, BACK; the art looks LEFT, the other side is mirrored). NPCs may have only FRONT / SIDE / BACK.
##
## Use: `setup("PLAYER", camera, sun)`, then every frame `follow(world_pos, delta)` (movers) and `look_toward(direction)` (standing characters); `talking = true` shows the
## TALK pose when the character has one. A sprite that is a child of the thing that moves (`SpriteActor`) sets `local_mode` and calls `follow_parent(delta)`.
##
## Cosmetics: `set_character("PLAYER_CLOAK_<NAME>")` swaps the whole sprite set (a cloak), `set_hat("<NAME>")` lays a hat card on the head (placed from the head anchor of
## the current frame, so it follows the head through every walk and idle frame, mirrored with the body), `set_dye(color)` recolours the cloak by hue.

const SHADER: String = "res://world/sprites/world_sprite.gdshader"
const SHADOW_SHADER: String = "res://world/sprites/world_sprite_shadow.gdshader"
## World height of a character whose relative height is 1.0 (the player), in metres.
const PLAYER_HEIGHT: float = StorybookScale.HERO_HEIGHT
## One full walk cycle (two steps) covers this many character heights.
const STRIDE_HEIGHTS: float = 1.5
const MAX_CYCLES_PER_SECOND: float = 3.2
const MOVING_SPEED: float = 0.35
## The direction names and the angle (degrees from facing the camera) each is drawn at.
const DIR_ANGLES: Dictionary = {"FRONT": 0.0, "FRONTSIDE": 45.0, "SIDE": 90.0, "BACKSIDE": 135.0, "BACK": 180.0}
## How far in front of the body card (towards the camera, metres) a hat card is drawn.
const HAT_NUDGE: float = 0.03

var character: String = ""
var camera: Camera3D
## World direction the body points (unit, on the ground).
var heading: Vector3 = Vector3(0.0, 0.0, 1.0)
var talking: bool = false
var world_height: float = 1.0
## What the last update chose, for tests and the HUD.
var current_dir: String = "FRONT"
var current_key: String = "FRONT_IDLE"
var current_flip: bool = false
var walking: bool = false
var speed: float = 0.0
## Screenshot aid (RoamerLineup): when > 0 the figure walks on the spot at this speed (m/s) in the way it faces.
var demo_walk_speed: float = 0.0
## Nov 3-4, Part A5: when > 0 the figure runs on the spot at this many walk cycles per second, past the normal cap (the Gainlands wheel).
var run_cycles: float = 0.0
## Overnight Oct 28-29: a rim colour that wins over the zone's key light (roaming enemies: a warm hostile edge); alpha 0 = follow the light.
var rim_override: Color = Color(0.0, 0.0, 0.0, 0.0)
## Sound pass, Part C: emitted on each foot contact of the walk cycle. With `footsteps` on, the sprite also plays the footstep of the ground under it
## (`Audio.footstep`): full level for the hero (`is_hero`), quieter and shorter-reaching for everyone else.
signal stepped
var footsteps: bool = true
var is_hero: bool = false
## How fast the body swings round towards its target heading.
var turn_rate_degrees: float = 540.0
## True for a sprite that is a child of the thing that moves (a `SpriteActor`): its position stays local and the speed is measured on the parent.
var local_mode: bool = false
## Tumble about the body's middle (radians), set by effects that spin the character.
var roll_radians: float = 0.0
## Where the hat card sits relative to the feet, as the last update placed it (for tests): Rect2(left, bottom, width, height) in metres.
var hat_rect: Rect2 = Rect2()
var hat_visible: bool = false
## Overnight Oct 29 (hat fit): a frame key forced by a tool or test ("SIDE_WALK2"); "" = the frame the movement picks.
var forced_key: String = ""
var _hat_rot: float = 0.0

var _info: Dictionary = {}
var _dirs: Array[String] = []
var _walk_dirs: Array[String] = []
## True when some walk direction has no idle of its own (Elowen: FRONTSIDE / BACKSIDE walks beside FRONT / SIDE / BACK idles).
var _walk_only: bool = false
var _mesh: MeshInstance3D
var _material: ShaderMaterial
var _shadow_material: ShaderMaterial
var _blob: MeshInstance3D
var _target_heading: Vector3 = Vector3(0.0, 0.0, 1.0)
var _phase: float = 0.0
var _time: float = 0.0
var _seed: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO
var _have_last: bool = false
var _canvas_world: Vector2 = Vector2.ONE
var _canvas_px: Vector2 = Vector2.ONE
var _px_to_world: float = 0.003
var _bottom_pad: float = 16.0
var _feet_lift: float = 0.0
var _hat_mesh: MeshInstance3D
## Fable pass Nov 1: an x-ray silhouette of the card (drawn over everything) for the moments the hero stands behind a landmark that never fades.
var _silhouette: MeshInstance3D
var _silhouette_material: ShaderMaterial
var _hat_material: ShaderMaterial
var _hat_art: String = ""
var _dye_color: Color = Color.WHITE
var _dye_amount: float = 0.0
var _body_scale: Vector2 = Vector2.ONE
var _sun_world: Vector3 = Vector3(-0.42, 0.62, 0.67)
var _sun_known: bool = false
var _bob: float = 0.0
var _tint: Color = Color.WHITE
var _hover: float = 0.0
var _hover_amplitude: float = 0.0


func setup(character_id: String, cam: Camera3D, sun_direction: Vector3 = Vector3.ZERO) -> bool:
	camera = cam
	_seed = randf() * 10.0
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE
	quad.center_offset = Vector3(0.0, 0.5, 0.0)
	_material = ShaderMaterial.new()
	_material.shader = load(SHADER) as Shader
	_shadow_material = ShaderMaterial.new()
	_shadow_material.shader = load(SHADOW_SHADER) as Shader
	_material.next_pass = _shadow_material
	if not _load_character(character_id):
		return false
	set_sun(sun_direction)
	_sun_known = sun_direction.length() > 0.01
	_mesh = MeshInstance3D.new()
	_mesh.mesh = quad
	_mesh.material_override = _material
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_mesh.set_meta(StyleToon.META_NO_TOON, true)
	_mesh.set_meta(&"no_occlusion_fade", true)
	_mesh.extra_cull_margin = 4.0
	add_child(_mesh)
	_blob = ContactShadow.attach(self, ContactShadow.SPRITE_RADIUS * world_height)
	_apply("FRONT_IDLE", false)
	return true


## Reads the character's manifest entry into the sprite (canvas, direction lists, size). False when the character is unknown.
func _load_character(character_id: String) -> bool:
	var entry: Dictionary = SpriteLibrary.info(character_id)
	if entry.is_empty():
		return false
	character = character_id
	_info = entry
	_dirs.clear()
	_walk_dirs.clear()
	for dir_name: Variant in _info["dirs"] as Array:
		_dirs.append(str(dir_name))
	for dir_name: Variant in _info["walk_dirs"] as Array:
		_walk_dirs.append(str(dir_name))
	_walk_only = false
	for dir_name: String in _walk_dirs:
		if not _dirs.has(dir_name):
			_walk_only = true
	var canvas: Array = _info["canvas"] as Array
	var fig_h: float = float(_info["fig_h"])
	world_height = NpcSprites.rel_height(character_id, float(_info["rel_height"])) * PLAYER_HEIGHT
	_px_to_world = world_height / fig_h
	_canvas_px = Vector2(float(canvas[0]), float(canvas[1]))
	_canvas_world = _canvas_px * _px_to_world
	_bottom_pad = float(_info["bottom_pad"])
	_feet_lift = _bottom_pad * _px_to_world
	for target: ShaderMaterial in [_material, _shadow_material]:
		target.set_shader_parameter("card_size", _canvas_world)
		target.set_shader_parameter("feet_lift", _feet_lift)
	_material.set_shader_parameter("pivot_y", world_height * 0.5)
	var hue: Array = SpriteLibrary.cloak_hue(character_id)
	if hue.size() == 2:
		_material.set_shader_parameter("dye_hue", float(hue[0]))
		_material.set_shader_parameter("dye_width", float(hue[1]))
	return true


## Swaps the whole sprite set (a cloak is a full alternate set). Unknown characters are ignored; frames the set lacks fall back to the default hero's.
func set_character(character_id: String) -> bool:
	if character_id == character or _material == null:
		return false
	var previous: String = character
	if not _load_character(character_id):
		character = previous
		return false
	_apply(current_key, current_flip)
	return true


# ---- Cosmetics -------------------------------------------------------------------------------------------------------------------


## Puts the hat `art_name` (COS-HAT-<NAME>) on the head; "" takes it off. A hat whose art is not imported is silently left off.
func set_hat(art_name: String) -> void:
	_hat_art = art_name if art_name != "" and SpriteLibrary.has_hat(art_name) else ""
	if _hat_art != "" and _hat_mesh == null and _material != null:
		_build_hat_card()
	hat_visible = false
	if _hat_mesh != null:
		_hat_mesh.visible = false
	_update_hat()


func hat_name() -> String:
	return _hat_art


## Recolours the cloak to `color` (the shader finds the cloak by its hue); `amount` 0 = natural colours.
func set_dye(color: Color, amount: float = 1.0) -> void:
	_dye_color = color
	_dye_amount = amount
	if _material != null:
		_material.set_shader_parameter("dye_color", color)
		_material.set_shader_parameter("dye_amount", amount)
		if current_key != "":
			_apply(current_key, current_flip)  # the mask of the frame on show


func _build_hat_card() -> void:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE
	quad.center_offset = Vector3(0.0, 0.5, 0.0)
	_hat_material = ShaderMaterial.new()
	_hat_material.shader = load(SHADER) as Shader
	_hat_material.set_shader_parameter("feet_lift", 0.0)
	_hat_material.set_shader_parameter("depth_nudge", HAT_NUDGE)
	_hat_material.set_shader_parameter("pivot_y", world_height * 0.5)
	_hat_mesh = MeshInstance3D.new()
	_hat_mesh.name = "Hat"
	_hat_mesh.mesh = quad
	_hat_mesh.material_override = _hat_material
	_hat_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hat_mesh.set_meta(StyleToon.META_NO_TOON, true)
	_hat_mesh.set_meta(&"no_occlusion_fade", true)
	_hat_mesh.extra_cull_margin = 4.0
	_hat_mesh.visible = false
	add_child(_hat_mesh)
	_sent_stretch = Vector2(-1.0, -1.0)
	_sent_rim = Vector2.ZERO


## Places the hat card for the frame that is showing: the head anchor of this frame (the same frame key of the default hero when the cloak set has none) turned into
## metres from the feet, the hat sized from the head's width, mirrored with the body.
func _update_hat() -> void:
	if _hat_mesh == null or _hat_art == "":
		hat_visible = false
		if _hat_mesh != null:
			_hat_mesh.visible = false
		return
	var dir_name: String = current_key.get_slice("_", 0)
	var texture: Texture2D = SpriteLibrary.hat_texture(_hat_art, dir_name)
	var head: Array = SpriteLibrary.hat_anchor(character, current_key)
	if head.is_empty():
		head = SpriteLibrary.hat_anchor("PLAYER", current_key)
	if texture == null or head.size() < 3:
		hat_visible = false
		_hat_mesh.visible = false
		return
	var fit: Dictionary = SpriteLibrary.hat_fit(_hat_art, dir_name)
	var head_w: float = float(head[2]) * _px_to_world
	var width: float = head_w * float(fit["width"]) * float(fit["scale"])
	var height: float = width * float(texture.get_height()) / float(texture.get_width())
	var x: float = (float(head[0]) - _canvas_px.x * 0.5) * _px_to_world + float(fit["dx"]) * head_w
	var y: float = (_canvas_px.y - _bottom_pad - float(head[1])) * _px_to_world - float(fit["sink"]) * head_w + float(fit["dy"]) * head_w
	if current_flip:
		x = -x
	hat_rect = Rect2(x - width * 0.5, y, width, height)
	hat_visible = true
	_hat_mesh.visible = true
	_hat_material.set_shader_parameter("tex", texture)
	_hat_material.set_shader_parameter("flip_h", current_flip)
	_hat_material.set_shader_parameter("card_size", Vector2(width, height))
	_hat_material.set_shader_parameter("offset", Vector2(x, y))
	# Art import Oct 31: fit "behind" (per direction, behind_<DIR>) draws the card behind the body - a wreath painted as its front arc only, seen from behind,
	# is on the far side of the head, so the hair covers it and only what sticks out past the head shows.
	_hat_material.set_shader_parameter("depth_nudge", -HAT_NUDGE if float(fit.get("behind", 0.0)) > 0.5 else HAT_NUDGE)
	# Overnight Oct 29: a per-hat, per-direction tilt (fit "rot", degrees, positive = the front dips) about the hat card's own middle; mirrored with the body.
	_hat_rot = deg_to_rad(float(fit.get("rot", 0.0))) * (-1.0 if current_flip else 1.0)
	_hat_material.set_shader_parameter("pivot_x", x)
	_hat_material.set_shader_parameter("pivot_y", y + height * 0.5)
	_hat_material.set_shader_parameter("roll", roll_radians + _hat_rot)
	_sent_roll = roll_radians + 1e9  # the next update resends the roll (the body's and the hat's)


# ---- Light and motion ----------------------------------------------------------------------------------------------------------


## `sun_direction` is the direction the light travels (the light node's forward). Sets the rim side and the ground shadow's length and direction.
func set_sun(sun_direction: Vector3) -> void:
	if _material == null:
		return
	var d: Vector3 = sun_direction.normalized() if sun_direction.length() > 0.01 else Vector3(0.42, -0.62, -0.67).normalized()
	var horizontal: Vector2 = Vector2(d.x, d.z)
	var elevation_tan: float = maxf(-d.y, 0.2) / maxf(horizontal.length(), 0.05)
	var ground: Vector2 = horizontal.normalized() * minf(1.0 / elevation_tan, 2.2)
	_shadow_material.set_shader_parameter("shadow_ground", ground)
	_sun_world = -d


## The directions this character has walk strips for (empty for an idle-only set).
func walk_dirs() -> Array[String]:
	return _walk_dirs


## Where the card's feet are (the node position without the walking bob).
func feet_position() -> Vector3:
	return position - Vector3(0.0, _bob, 0.0)


## For a character that moves: called every frame with its world position. The body turns towards the direction of travel; speed comes from the position change.
func follow(world_pos: Vector3, delta: float) -> void:
	var moved: Vector3 = (world_pos - _last_pos) if _have_last else Vector3.ZERO
	_last_pos = world_pos
	_have_last = true
	moved.y = 0.0
	speed = moved.length() / maxf(delta, 0.0001)
	if speed > MOVING_SPEED:
		_target_heading = moved.normalized()
	if demo_walk_speed > 0.0:
		speed = demo_walk_speed
	_update(world_pos, delta)


## `follow` for a sprite that is a child of the mover: its world position is its parent's.
func follow_parent(delta: float) -> void:
	var parent: Node3D = get_parent() as Node3D
	if parent == null:
		return
	follow(parent.global_position, delta)


## For a character standing in place: the direction its body should turn towards.
func look_toward(direction: Vector3) -> void:
	direction.y = 0.0
	if direction.length() > 0.01:
		_target_heading = direction.normalized()


## Jumps the body to face `direction` immediately (spawning, teleporting) and forgets the last position so no phantom speed is measured.
func snap_heading(direction: Vector3) -> void:
	direction.y = 0.0
	if direction.length() > 0.01:
		heading = direction.normalized()
		_target_heading = heading
	_have_last = false


## Squash / stretch from the thing the sprite stands in for (a bounce pad's squash, a shrink): 1 = natural.
func set_body_scale(factor: Vector2) -> void:
	_body_scale = factor


func _update(world_pos: Vector3, delta: float) -> void:
	# The scene's own sun (the style rig puts its key light in the group `style_sun`), found once the sprite is in the tree.
	if not _sun_known and is_inside_tree():
		var sun: Node = get_tree().get_first_node_in_group(&"style_sun")
		if sun is DirectionalLight3D:
			set_sun(-(sun as DirectionalLight3D).global_basis.z)
			_sun_known = true
			# Graphics Tier 1: the rim takes the zone's key light colour (a warm gold in Crosspath, teal in the forest) so the figure pops off its own background.
			var rim: Color = (sun as DirectionalLight3D).light_color.lerp(Color.WHITE, 0.25)
			if rim_override.a > 0.0:
				rim = rim_override
			for target: ShaderMaterial in [_material, _hat_material]:
				if target != null:
					target.set_shader_parameter("rim_color", Vector3(rim.r, rim.g, rim.b))
	if camera == null:
		camera = get_viewport().get_camera_3d() if is_inside_tree() else null
		if camera == null:
			return
	# Performance pass Oct 25: a figure outside the camera's view updates every OFFSCREEN_EVERY frames with the time it missed (its walk cycle,
	# footsteps and turning catch up); only its place is kept every frame. The hero always updates.
	var middle: Vector3 = world_pos + Vector3(0.0, world_height * 0.5, 0.0)
	if not is_hero and camera.global_position.distance_squared_to(middle) > 9.0 and not camera.is_position_in_frustum(middle):
		_offscreen_delta += delta
		_offscreen_frames += 1
		if _offscreen_frames < OFFSCREEN_EVERY:
			if not local_mode:
				position = world_pos + Vector3(0.0, _bob, 0.0)
			return
	if _offscreen_frames > 0:
		delta = _offscreen_delta if _offscreen_frames >= OFFSCREEN_EVERY else delta + _offscreen_delta
		_offscreen_delta = 0.0
		_offscreen_frames = 0
	_time += delta
	_turn(delta)
	# Batch 15 (Elowen's walk): a set may have walk-only directions (three-quarter walks with no idle); while it moves the direction is picked among its walks.
	var wants_walk: bool = speed > MOVING_SPEED or run_cycles > 0.0
	var best: String = _choose_direction(_walk_dirs if wants_walk and _walk_only else _dirs)
	var moving: bool = wants_walk and _walk_dirs.has(best)
	walking = moving
	var key: String
	if forced_key != "":
		best = forced_key.get_slice("_", 0)
		key = forced_key
	elif talking and _info.get("has_talk", false):
		best = "FRONT"
		key = "FRONT_TALK"
		current_flip = false
	elif moving:
		var cycles: float = run_cycles if run_cycles > 0.0 else minf(speed / (STRIDE_HEIGHTS * world_height), MAX_CYCLES_PER_SECOND)
		var before: float = _phase
		_phase = fposmod(_phase + cycles * delta, 1.0)
		# Sound pass, Part C: a footstep on each foot contact, the low point of the bob in the WALK1 and WALK3 frames (ghosts float, so they never step).
		if _hover <= 0.05 and (_crossed(before, _phase, 0.125) or _crossed(before, _phase, 0.625)):
			stepped.emit()
			if footsteps and is_inside_tree():
				Audio.footstep(global_position - Vector3(0.0, _bob, 0.0), is_hero)
		key = "%s_WALK%d" % [best, int(_phase * 4.0) % 4 + 1]
	else:
		_phase = 0.0
		key = "%s_IDLE" % best
	current_dir = best
	var flip_now: bool = _flip_for(best) if forced_key == "" else false
	if key != _applied_key or flip_now != _applied_flip:
		_apply(key, flip_now)
	else:
		current_key = key
		current_flip = flip_now
	var stretch: Vector2 = _body_scale
	_bob = 0.0
	_bob = _hover + _hover_amplitude * (0.5 + 0.5 * sin(_time * 1.35 + _seed))
	if moving:
		_bob += 0.018 * world_height * (0.5 + 0.5 * cos(4.0 * PI * (_phase - 0.375)))
	else:
		var breath: float = sin(_time * 1.9 + _seed)
		stretch *= Vector2(1.0 - 0.005 * breath, 1.0 + 0.011 * breath)
	if stretch != _sent_stretch or roll_radians != _sent_roll:
		_sent_stretch = stretch
		_sent_roll = roll_radians
		for target: ShaderMaterial in _materials():
			target.set_shader_parameter("stretch", stretch)
			target.set_shader_parameter("roll", roll_radians + (_hat_rot if target == _hat_material else 0.0))
	position = Vector3(0.0, _bob, 0.0) if local_mode else world_pos + Vector3(0.0, _bob, 0.0)
	_blob.position = Vector3(0.0, 0.085 - _bob, 0.0)
	_update_rim()


func _materials() -> Array[ShaderMaterial]:
	var list: Array[ShaderMaterial] = [_material, _shadow_material]
	if _hat_material != null:
		list.append(_hat_material)
	return list


func _turn(delta: float) -> void:
	var angle: float = heading.signed_angle_to(_target_heading, Vector3.UP)
	var step: float = deg_to_rad(turn_rate_degrees) * delta
	if absf(angle) <= step:
		heading = _target_heading
	else:
		heading = heading.rotated(Vector3.UP, signf(angle) * step)


## Angle (degrees, signed) of the body's heading relative to facing the camera: 0 = facing the camera, +90 = pointing to the screen's right, 180 = facing away.
func facing_angle() -> float:
	var basis: Basis = camera.global_basis
	var right: Vector3 = Vector3(basis.x.x, 0.0, basis.x.z).normalized()
	var toward: Vector3 = Vector3(basis.z.x, 0.0, basis.z.z).normalized()
	return rad_to_deg(atan2(heading.dot(right), heading.dot(toward)))


func _choose_direction(pool: Array[String] = _dirs) -> String:
	var angle: float = absf(facing_angle())
	var best: String = pool[0]
	var best_score: float = 1e9
	for dir_name: String in pool:
		# The direction already shown gets a few degrees of grace so an angle on a boundary does not flicker.
		var score: float = absf(angle - float(DIR_ANGLES[dir_name])) - (9.0 if dir_name == current_dir else 0.0)
		if score < best_score:
			best_score = score
			best = dir_name
	return best


func _flip_for(dir_name: String) -> bool:
	if dir_name == "FRONT" or dir_name == "BACK":
		return false
	return facing_angle() > 0.0


## Performance pass Oct 25: what the materials last received (the frame, its mirroring, the squash and the rim side); an update that would send the
## same values again sends nothing.
const OFFSCREEN_EVERY: int = 4
var _applied_key: String = ""
var _applied_flip: bool = false
var _sent_stretch: Vector2 = Vector2(-1.0, -1.0)
var _sent_roll: float = -1000.0
var _sent_rim: Vector2 = Vector2.ZERO
var _offscreen_delta: float = 0.0
var _offscreen_frames: int = 0


func _apply(key: String, flip: bool) -> void:
	current_key = key
	current_flip = flip
	_applied_key = key
	_applied_flip = flip
	var texture: Texture2D = SpriteLibrary.frame_or_default(character, key)
	if texture != null:
		for target: ShaderMaterial in [_material, _shadow_material]:
			target.set_shader_parameter("tex", texture)
		# Graphics Tier 1: the frame's normal map shapes the card under the sun, lanterns and effect lights (Medium and up; a frame without one stays flat).
		var normal: Texture2D = SpriteLibrary.normal_frame(character, key) if normals_wanted() else null
		if normal == null and normals_wanted() and character != "PLAYER" and SpriteLibrary.frame(character, key) == null:
			normal = SpriteLibrary.normal_frame("PLAYER", key)
		_material.set_shader_parameter("use_normal", normal != null)
		if normal != null:
			_material.set_shader_parameter("normal_tex", normal)
		# Nov 3-4, Part D3: the plain cloak's dye follows its painted mask frame by frame
		var mask: Texture2D = SpriteLibrary.dye_mask(character, key) if _dye_amount > 0.001 else null
		_material.set_shader_parameter("use_dye_mask", mask != null)
		if mask != null:
			_material.set_shader_parameter("dye_mask", mask)
	for target: ShaderMaterial in [_material, _shadow_material]:
		target.set_shader_parameter("flip_h", flip)
	_update_hat()


## Whether this card shades with its normal map (`GraphicsQuality.sprite_normals`; `NO_SPRITE_NORMALS=1` switches them off for A/B shots).
static func normals_wanted() -> bool:
	if OS.get_environment("NO_SPRITE_NORMALS") != "":
		return false
	var forced: String = OS.get_environment("STYLE_QUALITY")
	var level: int = clampi(int(forced), 0, 2) if forced != "" else Settings.graphics_quality
	return GraphicsQuality.sprite_normals(level)


## The rim light sits on the side of the figure that faces the sun, as seen from the camera.
func _update_rim() -> void:
	var basis: Basis = camera.global_basis
	var x: float = _sun_world.dot(basis.x)
	var y: float = _sun_world.dot(basis.y)
	var dir: Vector2 = Vector2(x, y)
	if dir.length() < 0.15:
		dir = Vector2(-0.6, 0.8)
	if dir.normalized() == _sent_rim:
		return
	_sent_rim = dir.normalized()
	_material.set_shader_parameter("rim_dir", dir.normalized())
	if _hat_material != null:
		_hat_material.set_shader_parameter("rim_dir", dir.normalized())


## Pass-through for scene mood: overall transparency (an occlusion fade).
func set_fade(value: float) -> void:
	for target: ShaderMaterial in _materials():
		target.set_shader_parameter("fade", value)


## Light response tweaks: `warm` multiplies the sun, `shade` is how strongly shadow cools the card.
func set_light_response(warm: float, shade: float, rim: float) -> void:
	for target: ShaderMaterial in [_material, _hat_material]:
		if target != null:
			target.set_shader_parameter("warm_gain", warm)
			target.set_shader_parameter("shade_amount", shade)
			target.set_shader_parameter("rim_strength", rim)


## A fixed rim colour and strength (roaming enemies stand out from busy ground and read as a threat).
func set_rim(color: Color, strength: float) -> void:
	rim_override = Color(color.r, color.g, color.b, 1.0)
	for target: ShaderMaterial in [_material, _hat_material]:
		if target != null:
			target.set_shader_parameter("rim_color", Vector3(color.r, color.g, color.b))
			target.set_shader_parameter("rim_strength", strength)


## A translucent, floating character (a ghost): `alpha` is the body's opacity, `hover` the height it floats above the ground (metres) and `bob` how far it drifts up and
## down. The ground shadow fades with it and the contact blob stays on the ground.
func set_ghost(alpha: float, hover: float, bob: float) -> void:
	_hover = hover
	_hover_amplitude = bob
	for target: ShaderMaterial in _materials():
		if target == _shadow_material:
			target.set_shader_parameter("fade", clampf(alpha * 0.55, 0.0, 1.0))
			continue
		target.set_shader_parameter("base_alpha", alpha)
		target.set_shader_parameter("scissor", 0.3 if alpha < 0.99 else 0.58)


## Multiplies the card's colours (per-copy variety for a crowd of identical citizens). White = natural.
func set_tint(color: Color) -> void:
	_tint = color
	for target: ShaderMaterial in [_material, _hat_material]:
		if target != null:
			target.set_shader_parameter("tint", Vector3(color.r, color.g, color.b))


func tint_color() -> Color:
	return _tint


## The height of the top of the figure above the feet, in metres (plates and quest markers sit above this).
func head_height() -> float:
	return world_height + _hover + _hover_amplitude


## Nov 28 (Part A.1): metres from the card's middle to the middle of the head's visible pixels, along the card (positive = toward the camera's
## right): the opaque pixels of the top HEAD_BAND of this facing's idle frame, mirrored with the body. A painted figure is not always centred on
## its canvas (a staff or a tray to one side), so a marker centred on the card sat beside the head. Measured once per character and facing.
const HEAD_BAND: float = 0.18
static var _head_x_cache: Dictionary = {}


func head_offset_x() -> float:
	var dir_name: String = current_key.get_slice("_", 0)
	var cache_key: String = "%s|%s" % [character, dir_name]
	if not _head_x_cache.has(cache_key):
		_head_x_cache[cache_key] = _measure_head_x(dir_name)
	var px: float = float(_head_x_cache[cache_key])
	return (-px if current_flip else px) * _px_to_world


## Pixels from the canvas middle to the head's middle in this facing's idle frame (0 when it cannot be read).
func _measure_head_x(dir_name: String) -> float:
	var texture: Texture2D = SpriteLibrary.frame_or_default(character, dir_name + "_IDLE")
	if texture == null:
		texture = SpriteLibrary.frame_or_default(character, current_key)
	if texture == null:
		return 0.0
	var image: Image = texture.get_image()
	if image == null or image.is_empty():
		return 0.0
	if image.is_compressed():
		image = image.duplicate() as Image
		if image.decompress() != OK:
			return 0.0
	var w: int = image.get_width()
	var h: int = image.get_height()
	# the figure's top row, then the band below it
	var top: int = -1
	for y: int in range(0, h, 2):
		for x: int in range(0, w, 3):
			if image.get_pixel(x, y).a > 0.5:
				top = y
				break
		if top >= 0:
			break
	if top < 0:
		return 0.0
	var band: int = maxi(4, int(float_fig_px() * HEAD_BAND))
	var lo: int = w
	var hi: int = -1
	for y: int in range(top, mini(h, top + band), 2):
		for x: int in range(0, w, 2):
			if image.get_pixel(x, y).a > 0.5:
				lo = mini(lo, x)
				hi = maxi(hi, x)
	if hi < 0:
		return 0.0
	return (float(lo + hi) * 0.5) - float(w) * 0.5


## The figure's height in pixels of its frames.
func float_fig_px() -> float:
	return float(_info.get("fig_h", 440.0)) if not _info.is_empty() else 440.0


## True when the walk phase passed `mark` going from `before` to `after` (it may wrap past 1.0).
static func _crossed(before: float, after: float, mark: float) -> bool:
	if after >= before:
		return before < mark and after >= mark
	return before < mark or after >= mark


## The hero's outline through whatever hides him (Fable Nov 19, Part 1; first built Nov 1 for the square's fountain): the same card drawn
## again as a flat, soft shape in `outline_color` with the depth test off, but ONLY where the scene in front of it is nearer than the card
## (it reads the depth texture), so the part of the figure that is in plain view is never tinted. Two callers: a scene that knows a painted
## landmark hides him (`set_silhouette`, called every frame while it should show) and the occlusion fader (`set_hidden_outline`).
var outline_tint: Color = Color(1.0, 0.96, 0.86)
var _outline_scene: float = 0.0
var _outline_fader: float = 0.0


func set_silhouette(shown: bool) -> void:
	_outline_scene = 1.0 if shown else 0.0
	_update_outline()


func set_hidden_outline(amount: float) -> void:
	_outline_fader = clampf(amount, 0.0, 1.0)
	_update_outline()


func _update_outline() -> void:
	var amount: float = maxf(_outline_scene, _outline_fader)
	if amount <= 0.0:
		if _silhouette != null:
			_silhouette.visible = false
		return
	if _silhouette == null:
		if _mesh == null or _material == null or _material.shader == null:
			return
		var code: String = _material.shader.code
		var open: int = code.find("render_mode ")
		var close: int = code.find(";", open)
		if open < 0 or close < 0:
			return
		code = code.substr(0, open) + "render_mode unshaded, cull_disabled, depth_test_disabled, blend_mix;
uniform sampler2D outline_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 outline_tint = vec3(1.0);
uniform float outline_amount = 1.0;" + code.substr(close + 1)
		var light_at: int = code.find("void light()")
		if light_at >= 0:
			code = code.substr(0, light_at)
		var scissor_at: int = code.find("ALPHA_SCISSOR_THRESHOLD")
		if scissor_at >= 0:
			code = code.substr(0, scissor_at) + "// " + code.substr(scissor_at)
		var fragment_end: int = code.rfind("}")
		if fragment_end < 0:
			return
		code = code.substr(0, fragment_end) + "	float scene_depth = texture(outline_depth, SCREEN_UV).r;
	vec4 scene_view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, scene_depth, 1.0);
	float scene_dist = -scene_view.z / scene_view.w;
	float behind = smoothstep(0.2, 0.5, -VERTEX.z - scene_dist);
	ALBEDO = outline_tint;
	ALPHA = step(0.5, ALPHA) * 0.45 * outline_amount * behind;
}
"
		var shader: Shader = Shader.new()
		shader.code = code
		_silhouette_material = ShaderMaterial.new()
		_silhouette_material.shader = shader
		_silhouette_material.render_priority = 20
		_silhouette = MeshInstance3D.new()
		_silhouette.name = "Silhouette"
		_silhouette.mesh = _mesh.mesh
		_silhouette.material_override = _silhouette_material
		_silhouette.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_silhouette.set_meta(StyleToon.META_NO_TOON, true)
		_silhouette.set_meta(&"no_occlusion_fade", true)
		_silhouette.extra_cull_margin = 4.0
		add_child(_silhouette)
	for uniform: Dictionary in _material.shader.get_shader_uniform_list():
		var uniform_name: String = str(uniform["name"])
		_silhouette_material.set_shader_parameter(uniform_name, _material.get_shader_parameter(uniform_name))
	_silhouette_material.set_shader_parameter("outline_tint", Vector3(outline_tint.r, outline_tint.g, outline_tint.b))
	_silhouette_material.set_shader_parameter("outline_amount", amount)
	_silhouette.transform = _mesh.transform
	_silhouette.visible = _mesh.visible


func silhouette_shown() -> bool:
	return _silhouette != null and _silhouette.visible
