class_name BuffetSilver
extends RefCounted
## Nov 28 (Part B.2): the Endless Buffet's giant forks, spoons and knives are polished silver that catches the light, with a light twinkle now
## and then. Cheap by design: one shared material for every piece (the toon pass gives it its full gloss band), and ONE MultiMesh of small
## star cards for every twinkle in the zone (a single draw call; the shader times each star from its own phase, nothing runs per frame in
## script). No twinkles on the Low-end preset or under Reduce motion (the silver stays bright).

const SILVER: Color = Color(0.9, 0.92, 0.97)
## A faint glow so the silver stays bright in shade (the old Kenney colours read bronze under the warm light).
const SILVER_GLOW: Color = Color(0.32, 0.34, 0.4)
const STAR_SIZE: float = 0.55
const SHADER: String = "res://world/buffet/silver_twinkle.gdshader"

static var _material: StandardMaterial3D


## The shared polished-silver material.
static func material() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.albedo_color = SILVER
		_material.metallic = 0.75
		_material.metallic_specular = 1.0
		_material.roughness = 0.12
		_material.emission_enabled = true
		_material.emission = SILVER_GLOW
		_material.emission_energy_multiplier = 0.5
		_material.rim_enabled = true
		_material.rim = 0.6
		_material.rim_tint = 0.2
		_material.set_meta(StyleToon.META_GLOSS, 1.0)
		_material.set_meta(&"silver", true)
	return _material


## Gives every mesh under `node` the silver (and keeps the painted-texture pass off it, so the polish shows).
static func polish(node: Node) -> void:
	if node == null:
		return
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var item: Node = stack.pop_back()
		var mesh: MeshInstance3D = item as MeshInstance3D
		if mesh != null:
			mesh.material_override = material()
			mesh.set_meta(PaintedClasses.META_NO_PAINT, true)
		for child: Node in item.get_children():
			stack.append(child)


## The top of a placed piece (where a twinkle sits): the top centre of its meshes' bounds, a little in front of the blade or the bowl.
static func twinkle_point(node: Node3D) -> Vector3:
	var box: AABB = MarkerAnchor.visual_bounds(node)
	if box.size == Vector3.ZERO:
		return node.global_position + Vector3(0.0, 2.0, 0.0)
	var centre: Vector3 = box.get_center()
	return Vector3(centre.x, box.position.y + box.size.y * 0.82, centre.z)


static func twinkles_enabled() -> bool:
	return not GraphicsQuality.low_end and not Settings.reduce_motion


## One MultiMesh of star cards at `points` under `parent` (null with no points or twinkles off).
static func build_twinkles(parent: Node3D, points: Array[Vector3], seed_value: int = 28) -> MultiMeshInstance3D:
	if points.is_empty() or not twinkles_enabled() or parent == null:
		return null
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(STAR_SIZE, STAR_SIZE)
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.mesh = quad
	multi.instance_count = points.size()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var periods: PackedFloat32Array = []
	for index: int in range(points.size()):
		multi.set_instance_transform(index, Transform3D(Basis.IDENTITY, points[index]))
		# r: phase (0..1), g: the twinkle's period in seconds (5-9 s: a light, occasional glint), b: size jitter
		var period: float = rng.randf_range(5.0, 9.0)
		periods.append(period)
		multi.set_instance_custom_data(index, Color(rng.randf(), period, rng.randf_range(0.8, 1.2), 0.0))
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.name = "SilverTwinkles"
	node.multimesh = multi
	var shader_material: ShaderMaterial = ShaderMaterial.new()
	shader_material.shader = load(SHADER) as Shader
	node.material_override = shader_material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.set_meta(StyleToon.META_NO_TOON, true)
	node.set_meta(PaintedClasses.META_NO_PAINT, true)
	node.set_meta(&"no_occlusion_fade", true)
	node.set_meta(&"no_range_cull", true)
	node.custom_aabb = _bounds(points)
	node.set_meta(&"periods", periods)
	parent.add_child(node)
	return node


static func _bounds(points: Array[Vector3]) -> AABB:
	var box: AABB = AABB(points[0], Vector3.ZERO)
	for point: Vector3 in points:
		box = box.expand(point)
	return box.grow(1.0)
