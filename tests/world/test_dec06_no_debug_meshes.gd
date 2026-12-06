extends GutTest
## Dec 6, Part B: the pale green floating double cones of the Gainlands (the old "energy crystal" decoration, one on each
## island) are gone, and the debug-mesh rule (tools/debug_mesh_probe.gd, `DebugMeshProbe.scan`) finds one if it ever comes back,
## along with the other shapes that only belong in an editor.


func _cone(parent: Node3D, at: Vector3, flipped: bool, material: Material) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 0.4
	mesh.height = 1.1
	mesh.radial_segments = 5
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	if flipped:
		instance.rotation_degrees = Vector3(180, 0, 0)
	parent.add_child(instance)
	return instance


func _glow() -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 1.0, 0.8, 0.85)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return material


## The crystal exactly as GainlandsProps.crystal() built it until Dec 6.
func _old_crystal(parent: Node3D) -> Node3D:
	var root: Node3D = Node3D.new()
	parent.add_child(root)
	var holder: Node3D = Node3D.new()
	holder.position = Vector3(0, 1.4, 0)
	root.add_child(holder)
	_cone(holder, Vector3(0, 0.55, 0), false, _glow())
	_cone(holder, Vector3(0, -0.55, 0), true, _glow())
	return root


func test_the_gainlands_layout_places_no_crystal() -> void:
	var layout: GainlandsLayout = GainlandsLayout.new()
	layout.build()
	var kinds: Dictionary = {}
	for prop: GainlandsLayout.Prop in layout.props:
		kinds[prop.kind] = true
	assert_false(kinds.has("crystal"), "no crystal prop on any island")
	assert_true(kinds.has("mirror"), "the islands' real dressing (the mirror on Pec Perch) is still placed")
	assert_false(GainlandsProps.new().has_method("crystal"), "and the prop itself is gone")
	assert_false(FileAccess.get_file_as_string("res://world/gainlands/gainlands_builder.gd").contains("\"crystal\""), "the builder no longer knows the kind")


func test_the_built_gainlands_has_no_floating_double_cone() -> void:
	var host: Node3D = Node3D.new()
	add_child_autofree(host)
	var builder: GainlandsBuilder = GainlandsBuilder.new()
	builder.build(host)
	await wait_process_frames(2)
	var problems: PackedStringArray = DebugMeshProbe.scan(host)
	assert_eq(problems.size(), 0, "the built Gainlands is clean: %s" % ", ".join(problems))


func test_the_rule_finds_the_old_crystal() -> void:
	var host: Node3D = Node3D.new()
	add_child_autofree(host)
	var crystal: Node3D = _old_crystal(host)
	crystal.position = Vector3(89, 14, -14)
	await wait_process_frames(1)
	var problems: PackedStringArray = DebugMeshProbe.scan(host)
	assert_eq(problems.size(), 1, "one problem: %s" % ", ".join(problems))
	assert_string_contains(problems[0], "double cone")
	crystal.visible = false
	assert_eq(DebugMeshProbe.scan(host).size(), 0, "hidden: nothing draws, nothing to report")


func test_one_cone_alone_is_not_a_gizmo() -> void:
	var host: Node3D = Node3D.new()
	add_child_autofree(host)
	# a quest chevron (one cone, point down) and two traffic cones side by side (both point up)
	_cone(host, Vector3(0, 2, 0), true, _glow())
	var road: Node3D = Node3D.new()
	host.add_child(road)
	_cone(road, Vector3(-2.6, 0.45, 2.2), false, _glow())
	_cone(road, Vector3(2.6, 0.45, 2.2), false, _glow())
	# two opposite cones far apart are not one diamond either
	var apart: Node3D = Node3D.new()
	host.add_child(apart)
	_cone(apart, Vector3(0, 0, 0), false, _glow())
	_cone(apart, Vector3(0, -6, 0), true, _glow())
	await wait_process_frames(1)
	assert_eq(DebugMeshProbe.scan(host).size(), 0, ", ".join(DebugMeshProbe.scan(host)))


func test_the_rule_finds_the_other_editor_only_shapes() -> void:
	var host: Node3D = Node3D.new()
	add_child_autofree(host)
	var bare: MeshInstance3D = MeshInstance3D.new()
	bare.name = "Crate"
	bare.mesh = BoxMesh.new()
	host.add_child(bare)
	var loud: MeshInstance3D = MeshInstance3D.new()
	loud.name = "Slab"
	loud.mesh = BoxMesh.new()
	var magenta: StandardMaterial3D = StandardMaterial3D.new()
	magenta.albedo_color = Color(1, 0, 1)
	magenta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	loud.material_override = magenta
	host.add_child(loud)
	var holder: Node3D = Node3D.new()
	holder.name = "DebugWaypoints"
	host.add_child(holder)
	var dot: MeshInstance3D = MeshInstance3D.new()
	dot.name = "Dot"
	dot.mesh = SphereMesh.new()
	dot.material_override = _glow()
	holder.add_child(dot)
	var tagged: MeshInstance3D = MeshInstance3D.new()
	tagged.name = "Post"
	tagged.mesh = BoxMesh.new()
	tagged.material_override = _glow()
	tagged.set_meta(&"editor_only", true)
	host.add_child(tagged)
	var note: Label3D = Label3D.new()
	note.name = "Sign"
	note.text = "TODO: move this"
	host.add_child(note)
	var fine: MeshInstance3D = MeshInstance3D.new()
	fine.name = "Rock"
	fine.mesh = BoxMesh.new()
	fine.material_override = _glow()
	host.add_child(fine)
	var sign: Label3D = Label3D.new()
	sign.name = "RoadSign"
	sign.text = "Glute Garden"
	host.add_child(sign)
	await wait_process_frames(1)
	var problems: String = "\n".join(DebugMeshProbe.scan(host))
	assert_string_contains(problems, "no material")
	assert_string_contains(problems, "pure debug colour")
	assert_string_contains(problems, "named like a debug aid (\"DebugWaypoints\")")
	assert_string_contains(problems, "meta on Post")
	assert_string_contains(problems, "debug note")
	assert_false(problems.contains("Rock"), "an ordinary mesh with a material is fine")
	assert_false(problems.contains("RoadSign"), "an ordinary sign is fine")
	assert_eq(DebugMeshProbe.scan(host).size(), 5)
	assert_eq(DebugMeshProbe.engine_debug(get_tree()).size(), 0, "the engine's own debug drawing is off")
