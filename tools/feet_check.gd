class_name FeetCheck
extends RefCounted
## Nov 29 night (Part D.1): the walk smokes' feet check. While a smoke walks, `note(scene)` compares the hero's feet with the
## ground as it is drawn under him (`GroundProbe`); at the end `ok()` says whether he stayed on it and `summary()` says how far
## off he ever was, and where. The Buffet's smoke has had its own since Nov 29 (it asks the Buffet's builder); every other walk
## smoke uses this one, which asks the scene and so needs to know nothing about the area.
##
## A sample passes within GroundProbe.TOLERANCE. Stairs are drawn as steps and walked as a ramp, so on a staircase the feet are up
## to half a riser off (17 cm in the Gainlands, 25 cm in the Dump): a walk passes while no sample is further off than STAIR and no
## more than MAX_SHARE of the samples are outside the tolerance.

const STAIR: float = 0.3
const MAX_SHARE: float = 0.08
const MIN_SAMPLES: int = 40

var samples: int = 0
var outside: int = 0
var bare: int = 0
var worst: float = 0.0
var worst_at: Vector3 = Vector3.ZERO
var worst_scene: String = ""

var _probe: GroundProbe
var _scene_id: int = 0
var _built_at: int = 0


## One walking sample. Places with a floor of their own (bridges, rafts, the turntable, water) are left out.
## (`from` is untyped on purpose: a walk that leaves the area hands over a scene that has just been freed, and a typed argument
## makes that a script error that stops the walk with its keys held down.)
func note(from: Variant) -> void:
	if not is_instance_valid(from) or not (from is Node):
		return
	var scene: Node = from as Node
	if not (scene.get("player") is Node3D):
		return
	var player: Node3D = scene.get("player") as Node3D
	var pos: Vector3 = player.position
	if not GroundProbe.plain_ground(scene, pos):
		return
	if _probe == null or scene.get_instance_id() != _scene_id:
		_index(scene, player)
	var gap: float = _probe.gap_near(pos)
	if (is_nan(gap) or absf(gap) > GroundProbe.TOLERANCE) and Time.get_ticks_msec() - _built_at > 4000:
		# an area still building when it was indexed (Crosspath arrives in stages): read it again before calling it a miss
		_index(scene, player)
		gap = _probe.gap_near(pos)
	samples += 1
	if is_nan(gap):
		bare += 1
		return
	if absf(gap) > GroundProbe.TOLERANCE:
		outside += 1
	if absf(gap) > absf(worst):
		worst = gap
		worst_at = pos
		worst_scene = str(scene.name)


func _index(scene: Node, player: Node3D) -> void:
	var skip: Array[Node] = [player]
	_probe = GroundProbe.of(scene, skip)
	_scene_id = scene.get_instance_id()
	_built_at = Time.get_ticks_msec()


func ok() -> bool:
	if samples < MIN_SAMPLES:
		return false
	return absf(worst) <= STAIR and float(outside + bare) / float(samples) <= MAX_SHARE


func summary() -> String:
	if samples == 0:
		return "the hero's feet against the drawn ground: no walking sample was taken"
	return "the hero's feet stayed on the drawn ground (%d walking samples, %d outside %.0f cm, %d with no ground drawn, worst %+.2f m at (%.1f, %.1f) in %s)" % [
		samples, outside, GroundProbe.TOLERANCE * 100.0, bare, worst, worst_at.x, worst_at.z, worst_scene]
