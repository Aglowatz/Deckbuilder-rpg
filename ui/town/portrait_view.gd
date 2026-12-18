class_name PortraitView
extends Control
## An NPC portrait for the visual-novel style dialogue box: it stands behind the box on one side, the waist tucked behind the box's top edge (the view is clipped
## a few pixels below that edge, so the box can be translucent), with a soft drop shadow, a slide + fade in/out and a gentle "talking" bob while a line types out.
## Everything is laid out in the 1920x1080 design viewport, so it scales with the window.

const HEIGHT_FRACTION: float = 0.64
const DESIGN_HEIGHT: float = 1080.0
## How far the portrait overhangs the box's side edge, how far its waist reaches below the box's top edge, and where the clip ends (hidden under the box border).
const OVERHANG: float = 90.0
const TUCK: float = 36.0
const CLIP_BELOW: float = 4.0
const SHADOW_PAD: float = 32.0
const SLIDE: float = 70.0
const IDLE_BRIGHTNESS: float = 0.9
## Overnight Oct 30-31, Part 6: the listener of a back-and-forth (the last speaker, waiting on the other side) is dimmed.
const LISTEN_BRIGHTNESS: float = 0.5

var _clip: Control
var _stage: Control
var _shadow: ColorRect
var _image: TextureRect
var _material: ShaderMaterial
var _tween: Tween
var _talking: bool = false
var _time: float = 0.0
var _brightness: float = IDLE_BRIGHTNESS
var _mirrored: bool = false
var _image_top: float = 0.0
var _image_size: Vector2 = Vector2.ZERO
var shown: bool = false
## Overnight Oct 30-31, Part 6: true while this portrait is the listener (dimmed, no bob).
var listening: bool = false
## Dec 16 (Part D1): a ghost's portrait (Agnes Overdue): see-through, pale blue, drifting slowly up and down, with a faint shadow. The
## same idea as the ghosts' world sprites (`NpcSprites.GHOSTS`: 72 % alpha and a slow bob) until her ghost portrait is redrawn (Batch 24).
const GHOST_IDS: Array[String] = ["NPC-AGNES"]
const GHOST_ALPHA: float = 0.74
const GHOST_TINT: Color = Color(0.8, 0.93, 1.0)
const GHOST_DRIFT: float = 6.0
var ghost: bool = false


static func is_ghost(portrait_id: String) -> bool:
	return is_ghost_with(portrait_id, Portraits.has_ghost_art(portrait_id))


## Dec 17 (Part E): the tint is only the stand-in for a ghost portrait that is not painted yet (`Portraits.GHOST_ART`).
static func is_ghost_with(portrait_id: String, redrawn: bool) -> bool:
	return GHOST_IDS.has(portrait_id) and not redrawn


func set_ghost(on: bool) -> void:
	ghost = on
	if _material != null:
		_material.set_shader_parameter("strength", 0.16 if on else 0.45)


func _ready() -> void:
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_clip = Control.new()
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_clip)
	_stage = Control.new()
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.add_child(_stage)
	_shadow = ColorRect.new()
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = ShaderMaterial.new()
	_material.shader = load("res://ui/shaders/portrait_shadow.gdshader") as Shader
	_shadow.material = _material
	_stage.add_child(_shadow)
	_image = TextureRect.new()
	_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_SCALE
	_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_stage.add_child(_image)


## The width a portrait takes in the design viewport (its aspect ratio at the standard height).
static func width_for(texture: Texture2D) -> float:
	if texture == null or texture.get_height() <= 0:
		return 0.0
	return DESIGN_HEIGHT * HEIGHT_FRACTION * float(texture.get_width()) / float(texture.get_height())


## Shows `texture` on the left (`right_side` false) or right of a box whose top edge is at `panel_top` and which spans `box_left`..`box_right`.
## `slide` false: the portrait fades in where it stands (a listener staying on from the last line of a back-and-forth).
func present(texture: Texture2D, right_side: bool, panel_top: float, box_left: float, box_right: float, slide: bool = true) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_mirrored = right_side
	_image.flip_h = right_side
	_image.texture = texture
	_material.set_shader_parameter("portrait", texture)
	_material.set_shader_parameter("flip", right_side)
	var width: float = width_for(texture)
	var height: float = DESIGN_HEIGHT * HEIGHT_FRACTION
	_image_size = Vector2(width, height)
	var left: float = box_right + OVERHANG - width if right_side else box_left - OVERHANG
	_clip.position = Vector2(left - SHADOW_PAD, 0.0)
	_place(panel_top)
	_talking = false
	_time = 0.0
	_brightness = LISTEN_BRIGHTNESS if listening else IDLE_BRIGHTNESS
	_apply_look(0.0)
	visible = true
	shown = true
	modulate.a = 0.0
	var from_x: float = (SLIDE if right_side else -SLIDE) if slide else 0.0
	_stage.position.x = from_x
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(self, "modulate:a", 1.0, 0.28)
	_tween.tween_property(_stage, "position:x", 0.0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Dec 18 (trailer v2, the portraits that swapped sides): stays where it stands in a new role - the speaker who now listens, the listener
## who now speaks, or a speaker whose next box follows at once. No slide and no fade from nothing: a portrait that was on its way out
## comes back to full, and `_process` eases the brightness to the role.
func hold(as_listener: bool) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	listening = as_listener
	_talking = false
	shown = true
	visible = true
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(self, "modulate:a", 1.0, 0.12)
	_tween.tween_property(_stage, "position:x", 0.0, 0.12)


## The side it stands on (true = right of the box).
func on_right() -> bool:
	return _mirrored


## Moves the box's top edge (a taller box for a longer line); the waist stays tucked behind it.
func follow_panel_top(panel_top: float) -> void:
	if shown:
		_place(panel_top)


func _place(panel_top: float) -> void:
	_clip.size = Vector2(_image_size.x + SHADOW_PAD * 2.0, panel_top + CLIP_BELOW)
	_image_top = panel_top + TUCK - _image_size.y
	_image.position = Vector2(SHADOW_PAD, _image_top)
	_image.size = _image_size
	_shadow.position = Vector2(0.0, _image_top - SHADOW_PAD)
	_shadow.size = _image_size + Vector2(SHADOW_PAD * 2.0, SHADOW_PAD * 2.0)
	_material.set_shader_parameter("rect_size", _shadow.size)
	_material.set_shader_parameter("image_size", _image_size)
	_material.set_shader_parameter("pad", SHADOW_PAD)


## Another expression of the same character: a quick dip and return so the change reads.
func set_texture(texture: Texture2D) -> void:
	if texture == null or texture == _image.texture:
		return
	_image.texture = texture
	_material.set_shader_parameter("portrait", texture)
	_brightness = IDLE_BRIGHTNESS * 0.8


## True while the character is speaking (the line is typing out): full brightness and a slight bob.
func set_talking(talking: bool) -> void:
	_talking = talking


## Fades out (and slides a little away from the box), then hides.
func dismiss() -> void:
	if not shown:
		return
	shown = false
	_talking = false
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var to_x: float = SLIDE * 0.4 if _mirrored else -SLIDE * 0.4
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(self, "modulate:a", 0.0, 0.18)
	_tween.tween_property(_stage, "position:x", to_x, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.chain().tween_callback(func() -> void:
		if not shown:
			visible = false)


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	var target: float = 1.0 if _talking else (LISTEN_BRIGHTNESS if listening else IDLE_BRIGHTNESS)
	_brightness = move_toward(_brightness, target, delta * 2.5)
	_apply_look(sin(_time * 9.0) * 3.0 if _talking else 0.0)


func _apply_look(bob: float) -> void:
	if ghost:
		bob += sin(_time * 1.7) * GHOST_DRIFT
	_image.position.y = _image_top + bob
	_shadow.position.y = _image_top - SHADOW_PAD + bob
	_image.self_modulate = Color(_brightness * GHOST_TINT.r, _brightness * GHOST_TINT.g, _brightness * GHOST_TINT.b, GHOST_ALPHA) if ghost else Color(_brightness, _brightness, _brightness, 1.0)
