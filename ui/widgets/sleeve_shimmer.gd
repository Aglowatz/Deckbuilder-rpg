class_name SleeveShimmer
extends RefCounted
## Dec 4 (Part A4): the subtle animated holo shimmer of the Path-ology sleeve (`Sleeves.has_shimmer`), on the sleeve's picture in the
## picker, on the Deck Station's Sleeve button and deck tiles, and on the top card of the draw pile in a duel. One shared material
## (res://ui/shaders/sleeve_shimmer.gdshader: one texture read per pixel of a card-back-sized rectangle), so it costs next to
## nothing; with "Reduce motion" on it holds still.

const SHADER: String = "res://ui/shaders/sleeve_shimmer.gdshader"

static var _material: ShaderMaterial


## The shared material (its speed follows the Reduce motion setting each time it is asked for).
static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load(SHADER) as Shader
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	var settings: Node = loop.root.get_node_or_null("Settings") if loop != null else null
	_material.set_shader_parameter("speed", 0.0 if settings != null and bool(settings.get("reduce_motion")) else 1.0)
	return _material


## Gives `picture` the shimmer when `sleeve_id` is a sleeve that has one, and takes it away otherwise. True when it shimmers.
static func apply(picture: CanvasItem, sleeve_id: String) -> bool:
	if picture == null:
		return false
	if Sleeves.has_shimmer(sleeve_id):
		picture.material = material()
		return true
	if picture.material == _material:
		picture.material = null
	return false


static func is_on(picture: CanvasItem) -> bool:
	return picture != null and _material != null and picture.material == _material
