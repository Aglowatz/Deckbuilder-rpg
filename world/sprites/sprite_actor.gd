class_name SpriteActor
extends Node3D
## The painted 2.5D stand-in for a 3D character model: `TownPlayer.model` is one of these for the hero (docs/art/world_rollout.md). It is the node the scenes' effects drive
## the way they drove the 3D model: `rotation.y` is where the body points, `scale` squashes and shrinks it (relative to `TownPlayer.MODEL_SCALE`), `rotation.x` / `.z` tumble
## it (the bounce pads, the slides), `position.y` lifts it (a mount) and `visible` blinks it. The card itself is a `WorldSprite` child; hat, cloak and dye come from the
## session's cosmetics (`EventBus.cosmetics_changed` refreshes them).
## Reusable for NPCs: set `character` (and `follow_cosmetics = false`) before adding it to the tree.

var character: String = "PLAYER"
## True for the hero: hat, cloak and dye follow `Session.cosmetics`.
var follow_cosmetics: bool = true
## The scale the owning node applies to its model when nothing special happens (`TownPlayer.MODEL_SCALE`): a scale of this much is "natural".
var natural_scale: float = StorybookScale.MODEL_SCALE
var sprite: WorldSprite
## Shows the TALK pose while true (for characters that have one).
var talking: bool = false
## Keeps the TALK pose on whatever the dialogue does (a thrower winding up the throw).
var hold_talk: bool = false
## How fast the body swings round towards its yaw (the owner may smooth the yaw itself, as `NpcHp` does).
var turn_rate_degrees: float = 3000.0
## Colour multiplier of this copy (a crowd of identical citizens each wear a slightly different coat).
var tint: Color = Color.WHITE
## Dec 5 (Part D2): a figure drawn stuck to something (Gary on his bench): it always shows `STILL_FRAME`, never mirrored. Turning
## this node, the camera moving round it and a conversation change nothing about its drawing.
var still: bool = false
const STILL_FRAME: String = "FRONT_IDLE"


var _was_still: bool = false


func _ready() -> void:
	sprite = WorldSprite.new()
	sprite.local_mode = true
	# Only the hero steps at full level; every other actor (NPCs, mobs) steps quietly (sound pass, Part C).
	sprite.is_hero = follow_cosmetics and character == "PLAYER"
	sprite.turn_rate_degrees = turn_rate_degrees
	add_child(sprite)
	sprite.setup(character, null, Vector3.ZERO)
	sprite.snap_heading(Vector3(sin(rotation.y), 0.0, cos(rotation.y)))
	var ghost: Dictionary = NpcSprites.ghost_style(character)
	if not ghost.is_empty():
		sprite.set_ghost(float(ghost["alpha"]), float(ghost["hover"]), float(ghost["bob"]))
	if tint != Color.WHITE:
		sprite.set_tint(tint)
	if follow_cosmetics:
		apply_cosmetics()
		if not EventBus.cosmetics_changed.is_connected(apply_cosmetics):
			EventBus.cosmetics_changed.connect(apply_cosmetics)


func _exit_tree() -> void:
	if EventBus.cosmetics_changed.is_connected(apply_cosmetics):
		EventBus.cosmetics_changed.disconnect(apply_cosmetics)


func apply_cosmetics() -> void:
	if sprite != null and is_instance_valid(sprite):
		SpriteCosmetics.apply(sprite, Session.cosmetics)


func _process(delta: float) -> void:
	step(delta)


## One frame of the actor (its own _process, or the owner's when the owner turned processing off and drives it: ZoneEnemy, overnight Oct 28-29).
func step(delta: float) -> void:
	if sprite == null:
		return
	# The card never inherits this node's scale (the contact shadow would shrink with it): the squash goes in through the shader instead.
	var s: Vector3 = scale
	if absf(s.x) > 0.0001 and absf(s.y) > 0.0001 and absf(s.z) > 0.0001:
		sprite.scale = Vector3(1.0 / s.x, 1.0 / s.y, 1.0 / s.z)
	var relative: float = 1.0 / maxf(natural_scale, 0.0001)
	sprite.set_body_scale(Vector2(absf(s.x) * relative, absf(s.y) * relative))
	sprite.roll_radians = rotation.x + rotation.z
	sprite.talking = (talking or hold_talk) and not still
	if still:
		sprite.forced_key = STILL_FRAME
	elif _was_still:
		sprite.forced_key = ""
	_was_still = still
	if not still:
		sprite.look_toward(Vector3(sin(rotation.y), 0.0, cos(rotation.y)))
	sprite.follow_parent(delta)
	if absf(s.y) > 0.0001:
		sprite.position.y /= s.y  # the walking bob is in world metres, the parent scales its children


## Where the top of the figure is above the feet in world metres (the plate and quest marker sit above it).
func head_height() -> float:
	return sprite.head_height() if sprite != null else 1.25
