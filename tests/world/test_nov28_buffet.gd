extends GutTest
## Nov 28 (Part B): the Endless Buffet - a brighter grade, polished silverware that twinkles, a smooth lazy susan, no fused buildings.

var _builder: BuffetBuilder


func _layout_builder() -> BuffetBuilder:
	var builder: BuffetBuilder = BuffetBuilder.new()
	builder.layout = BuffetLayout.new()
	builder.layout.build() if builder.layout.has_method("build") else null
	return builder


# ---- B.1 the grade --------------------------------------------------------------------------------------------------------------


func _luma(color: Color) -> float:
	return color.r * 0.299 + color.g * 0.587 + color.b * 0.114


## The brown cast is gone: brighter, clearer light and fog, a blue sky, more saturation, and still its own zone.
func test_the_buffet_grade_is_bright_and_its_own() -> void:
	var style: Dictionary = ZoneStyles.style("buffet")
	var light: Dictionary = style["light"] as Dictionary
	var grade: Dictionary = style["grade"] as Dictionary
	assert_gte(float(light["key_energy"]), 0.95, "a brighter sun (was 0.7)")
	assert_gte(float(light["ambient_energy"]), 0.75, "brighter fill (was 0.56)")
	assert_gte(float(grade["exposure"]), 1.0, "exposure up (was 0.93)")
	assert_gte(float(grade["saturation"]), 1.15, "saturated candy and food colours")
	assert_eq(str(grade["highlight_tint"]).to_lower(), "#ffffff", "clear whites (was a cream #fff0dc)")
	var fog: Color = Color.html(str((style["fog"] as Dictionary)["color"]))
	assert_gt(_luma(fog), 0.9, "a pale, clear fog (was peach #f4d2b0)")
	assert_lt(fog.r - fog.b, 0.06, "no brown in the fog")
	var preset: ZonePreset = StylePresets.get_preset(StylePresets.BUFFET)
	assert_gt(preset.sky_top.b, preset.sky_top.r, "a cheerful blue sky (was a red-orange top)")
	var town: ZonePreset = StylePresets.get_preset(StylePresets.TOWN)
	assert_ne(preset.sky_top, town.sky_top, "still its own sky")
	assert_ne(preset.fog_color, town.fog_color, "and its own fog")
	var looks: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://data/art/zone_looks.json")) as Dictionary)["buffet"] as Dictionary
	assert_ne(str((looks["sky"] as Dictionary)["panorama"]), "BUFF-SKY-DINNER", "the dinner-time panorama is gone (Nov 28 it was a 30 % wash; Batch 22 brought the candy sky)")
	assert_true(FileAccess.get_file_as_string("res://docs/art/batch22.csv").contains("BUFF-SKY-CANDY,"), "a bright sky painting is asked for")


# ---- B.2 the silverware ---------------------------------------------------------------------------------------------------------


func test_silverware_is_polished_and_shares_one_material() -> void:
	var fork: Node3D = BuffetModels.food("utensil-fork")
	add_child_autofree(fork)
	BuffetSilver.polish(fork)
	var meshes: Array[Node] = fork.find_children("*", "MeshInstance3D", true, false)
	assert_gt(meshes.size(), 0)
	for node: Node in meshes:
		var mesh: MeshInstance3D = node as MeshInstance3D
		assert_eq(mesh.material_override, BuffetSilver.material(), "one shared material")
		assert_true(bool(mesh.get_meta(PaintedClasses.META_NO_PAINT, false)), "the painted pass leaves the polish")
	var silver: StandardMaterial3D = BuffetSilver.material()
	assert_gt(_luma(silver.albedo_color), 0.85, "bright silver, not bronze")
	assert_lte(silver.roughness, 0.2, "polished")
	assert_eq(float(silver.get_meta(StyleToon.META_GLOSS)), 1.0, "the toon pass gives it its full highlight band")


func test_the_twinkles_are_one_cheap_multimesh() -> void:
	var holder: Node3D = Node3D.new()
	add_child_autofree(holder)
	var points: Array[Vector3] = [Vector3(1, 2, 3), Vector3(5, 3, 1), Vector3(-2, 4, 0)]
	var twinkles: MultiMeshInstance3D = BuffetSilver.build_twinkles(holder, points)
	if not BuffetSilver.twinkles_enabled():
		assert_null(twinkles, "off on the Low-end preset / Reduce motion")
		return
	assert_not_null(twinkles)
	assert_eq(twinkles.multimesh.instance_count, 3, "one star per piece, one draw call for all")
	assert_eq(twinkles.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	assert_true((twinkles.material_override as ShaderMaterial).shader.code.contains("blend_add"), "additive, unshaded: no lights")
	var period: float = (twinkles.get_meta(&"periods") as PackedFloat32Array)[0]
	assert_between(period, 5.0, 9.0, "a light, occasional glint")
	assert_null(BuffetSilver.build_twinkles(holder, [] as Array[Vector3]), "nothing to twinkle: nothing built")


func test_the_builder_polishes_its_cutlery() -> void:
	assert_true("fork" in BuffetBuilder.SILVERWARE and "spoon" in BuffetBuilder.SILVERWARE and "knife" in BuffetBuilder.SILVERWARE)


# ---- B.3 the lazy susan ---------------------------------------------------------------------------------------------------------


## The hero's height stays within a few centimetres crossing on and off the disc at several angles (it dipped on the banks the disc covers).
func test_the_susan_is_flat_to_step_on_and_off() -> void:
	var builder: BuffetBuilder = _layout_builder()
	var susan: BuffetLayout.Susan = builder.layout.susans[0]
	for angle_deg: float in [80.0, 90.0, 100.0, 260.0, 270.0, 280.0]:
		var dir: Vector2 = Vector2(cos(deg_to_rad(angle_deg)), sin(deg_to_rad(angle_deg)))
		var last: float = NAN
		var biggest_step: float = 0.0
		var low: float = INF
		var high: float = -INF
		# from the pillar's edge out across the rim and onto the bank, in 5 cm steps
		var distance: float = BuffetLayout.SUSAN_PILLAR + 0.2
		while distance < susan.radius + BuffetBuilder.SUSAN_LIP:
			var at: Vector3 = Vector3(susan.center.x + dir.x * distance, 0.0, susan.center.y + dir.y * distance)
			if builder.is_in_soup(at):
				distance += 0.05
				continue
			var height: float = builder.height_at(at)
			if not is_nan(last):
				biggest_step = maxf(biggest_step, absf(height - last))
			last = height
			if distance <= susan.radius + 0.3:
				low = minf(low, height)
				high = maxf(high, height)
			distance += 0.05
		assert_lt(biggest_step, 0.04, "at %d degrees: no step over 4 cm between 5 cm paces (smooth on and off)" % int(angle_deg))
		assert_lt(high - low, 0.065, "at %d degrees: on the disc and its rim the height stays within a few centimetres (Nov 29: the bank is measured as it is drawn)" % int(angle_deg))


## On the disc the height is one flat value wherever the turning disc carries the hero (no bobbing as the banks pass under it).
func test_no_bobbing_while_it_spins() -> void:
	var builder: BuffetBuilder = _layout_builder()
	var susan: BuffetLayout.Susan = builder.layout.susans[0]
	var heights: Dictionary = {}
	for step: int in range(36):
		var angle: float = TAU * float(step) / 36.0
		var at: Vector3 = Vector3(susan.center.x + cos(angle) * (susan.radius - 0.3), 0.0, susan.center.y + sin(angle) * (susan.radius - 0.3))
		heights[snappedf(builder.height_at(at), 0.001)] = true
	assert_eq(heights.size(), 1, "one height round the whole disc")
	assert_almost_eq(float(heights.keys()[0]), BuffetBuilder.SUSAN_TOP, 0.001, "the platter's top")


# ---- B.4 overlapping buildings --------------------------------------------------------------------------------------------------


func test_the_overlap_check_finds_fused_footprints() -> void:
	var a: Node3D = Node3D.new()
	var b: Node3D = Node3D.new()
	autofree(a)
	autofree(b)
	var found: Array[Dictionary] = [
		{"name": "Tower", "node": a, "circles": [Vector3(0, 0, 2.0)] as Array[Vector3], "height": 9.0},
		{"name": "House", "node": b, "circles": [Vector3(3.0, 0, 2.0)] as Array[Vector3], "height": 6.0},
	]
	assert_eq(BuildingOverlapProbe.overlaps(found, 0.5).size(), 1, "2 + 2 m circles 3 m apart cut 1 m into each other")
	(found[1]["circles"] as Array[Vector3])[0] = Vector3(4.6, 0, 2.0)
	assert_eq(BuildingOverlapProbe.overlaps(found, 0.5).size(), 0, "0.6 m apart: no overlap")


## The brown came mostly from the oppressed look: an olive-brown gloom at full strength over the whole zone until it is freed. The Buffet keeps a
## light, non-brown touch of it; the other zones keep theirs at full strength.
func test_the_buffet_gloom_is_light_and_not_brown() -> void:
	var buffet: ZoneDef = BuffetZone.build_def()
	assert_lte(buffet.gloom_strength, 0.4, "a light touch")
	assert_gt(_luma(buffet.gloom_tint), 0.8, "a pale tint")
	assert_gte(buffet.gloom_tint.b, buffet.gloom_tint.r, "no brown or olive in it")
	var light: Dictionary = ZoneCompletionLook.oppressed_settings(buffet.gloom_strength)
	assert_gt(float(light["exposure"]), 0.95, "barely dimmed")
	assert_almost_eq(float(ZoneCompletionLook.oppressed_settings(1.0)["exposure"]), float(ZoneCompletionLook.OPPRESSED["exposure"]), 0.001, "full strength is the old look")
	assert_eq(GainlandsZone.build_def().gloom_strength, 1.0, "the other zones keep their own grade")
