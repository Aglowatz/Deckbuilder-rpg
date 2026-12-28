extends GutTest
## Dec 27: things that move are not new collision findings. The Gainlands' energy pulses are light (named so, the probe leaves them
## out), and its turning wheels are known over their whole width (a known-list row with a reach of its own, "near").

const KNOWN: String = "res://tools/collision_known.json"


func _run_known(findings: Array) -> int:
	var path: String = ProjectSettings.globalize_path("res://_logs/dec27_known_test.json")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(findings))
	file.close()
	var output: Array = []
	var code: int = OS.execute("python", [ProjectSettings.globalize_path("res://tools/collision_known.py"), path], output, true)
	DirAccess.remove_absolute(path)
	return code


func test_a_pulse_in_the_pipes_is_light_to_the_probe() -> void:
	var scene: Node3D = Node3D.new()
	add_child_autofree(scene)
	var pulse: MeshInstance3D = MeshInstance3D.new()
	pulse.name = "EnergyPulseGlow_0"
	scene.add_child(pulse)
	assert_ne(CollisionProbe.soft_reason(scene, pulse), "", "the probe does not count a pulse as a thing")
	var source: String = FileAccess.get_file_as_string("res://world/gainlands/gainlands_builder.gd")
	assert_true(source.contains("pulse.name = \"EnergyPulseGlow_%d\" % k"), "the builder names its pulses so")


func test_the_three_wheels_are_known_over_their_width() -> void:
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string(KNOWN)) as Array
	var wide: Array = rows.filter(func(row: Dictionary) -> bool: return row.has("near"))
	assert_eq(wide.size(), 3, "one row per wheel")
	var layout: GainlandsLayout = GainlandsLayout.new()
	layout.build()
	var wheels: Array = layout.props.filter(func(prop: Variant) -> bool: return str(prop.kind) == "wheel")
	assert_eq(wheels.size(), 3)
	for wheel: Variant in wheels:
		var found: bool = false
		for row: Dictionary in wide:
			if str(row["area"]) == "beefcake" and absf(float(row["x"]) - wheel.pos.x) <= 1.0 and absf(float(row["z"]) - wheel.pos.z) <= 1.0:
				found = true
		assert_true(found, "a row stands at the wheel at (%.0f, %.0f)" % [wheel.pos.x, wheel.pos.z])


func test_a_spoke_anywhere_on_a_wheel_is_known_and_a_new_place_is_not() -> void:
	var spoke: Dictionary = {"area": "beefcake", "state": "mid", "kind": "penetration", "x": 96.6, "z": 37.8, "m2": 0.7, "what": "a spoke"}
	var other: Dictionary = {"area": "beefcake", "state": "freed", "kind": "penetration", "x": 89.3, "z": 32.8, "m2": 0.22, "what": "a spoke"}
	assert_eq(_run_known([spoke, other]), 0, "the wheels' spokes are known wherever they are")
	var fresh: Dictionary = {"area": "beefcake", "state": "mid", "kind": "penetration", "x": 60.0, "z": 50.0, "m2": 0.7, "what": "something new"}
	assert_eq(_run_known([spoke, fresh]), 1, "a finding somewhere else still fails")
	var wall: Dictionary = {"area": "beefcake", "state": "mid", "kind": "invisible", "x": 99.0, "z": 37.5, "m2": 2.0, "what": ""}
	assert_eq(_run_known([wall]), 1, "an invisible wall at a wheel is not excused by the spokes' row")
