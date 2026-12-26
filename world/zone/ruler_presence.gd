class_name RulerPresence
extends RefCounted
## Part D: the ruler's presence in a zone's hub. While the zone is oppressed: a looming statue of the
## ruler with a plaque, and tall banners in the ruler's colors. Once it is freed the ruler is gone: the
## statue lies toppled (with a new plaque), and cheerful bunting hangs where the banners were.
## G-03: no lettering in the world. The banners and the plinth carry the ruler's emblem (an icon); the plaque's words (`ruler.statue`, `ruler.statue.freed` in the zone's story file)
## are read by using the statue (`ZoneScene` adds a "plaque" spot at `statue_position`).

const EMBLEM_ICON: String = "ICON-NODE-BOSS"

const STATUE_NAME: String = "RulerStatue"
const BANNERS_NAME: String = "RulerBanners"


## Builds the statue and banners (oppressed) or the toppled statue and bunting (freed) around `hub`.
static func build(parent: Node3D, builder: ZoneMap, zone_def: ZoneDef, story: ZoneStoryText, hub: Vector3, freed: bool) -> void:
	var statue: Node3D = _statue(zone_def.ruler_tint, freed, zone_def.id)
	statue.name = STATUE_NAME
	var statue_pos: Vector3 = hub + zone_def.statue_offset
	statue_pos.y = builder.height_at(statue_pos)
	parent.add_child(statue)
	statue.position = statue_pos
	# Dec 26 (Part B): the plinth is 1.8 m square and stands in both states (the hero walked through its corners, and through all
	# of it once the zone was freed: the blocker was a 0.9 m circle, and only while oppressed).
	builder.add_blocker(statue_pos, 1.0)
	var banners: Node3D = Node3D.new()
	banners.name = BANNERS_NAME
	parent.add_child(banners)
	if freed:
		banners.add_child(_bunting(zone_def.ruler_tint, bunting_spans(zone_def, hub, builder)))
		return
	for offset: Vector3 in zone_def.banner_offsets:
		var pos: Vector3 = hub + offset
		pos.y = builder.height_at(pos)
		var banner: Node3D = _banner(zone_def.ruler_tint)
		banners.add_child(banner)
		banner.position = pos
		var emblem: MeshInstance3D = banner.find_child("Emblem", false, false) as MeshInstance3D
		if emblem != null and emblem.material_override is ShaderMaterial:
			# the emblem hangs with its cloth (the toon shaders' hang mode, Gainlands v2 Part E): the cloth's top and length in the emblem's own frame
			emblem.set_instance_shader_parameter("hang", Vector4(0, 0, 1, BANNER_CLOTH.y))
			emblem.set_instance_shader_parameter("hang_top_phase", Vector2(BANNER_TOP - emblem.position.y, StyleToon.hang_phase(banner.global_position if banner.is_inside_tree() else banner.position)))


## Where the statue stands for a zone whose hub is `hub` (the plaque spot goes here).
static func statue_position(zone_def: ZoneDef, hub: Vector3) -> Vector3:
	return hub + zone_def.statue_offset


## True when `parent` currently has the oppressive ruler props (a test hook).
static func has_ruler_props(parent: Node) -> bool:
	var statue: Node = parent.get_node_or_null(STATUE_NAME)
	return statue != null and not bool(statue.get_meta("toppled", false))


## Fable Nov 15 (Part 3): the statue's figure was a capsule with a ball for a head (a placeholder person). It is the ruler's own painted
## figure now, carved in stone: the boss's entrance cut-out (CUT-*, `Portraits`) through the stone-statue shader, standing on the plinth
## while the zone is oppressed and lying beside it once the zone is freed. Zone id -> cut-out id.
const RULER_CUTOUTS: Dictionary = {"beefcake": "CUT-CLENCH", "gourmand": "CUT-DOPPEL", "necrocrat": "CUT-MORTIMER", "refusemancer": "CUT-ROTHEART", "final": "CUT-PRIMM"}
const STATUE_SHADER: String = "res://assets/shaders/stone_statue.gdshader"
## Fable Nov 16c (Part 4.4): the stone a zone's statue is carved from, where the default pale blue-grey reads wrong. In the Endless
## Buffet's warm light it read as a grey, washed-out portrait of a lady (the owner's words), not as a statue: there it is a warm, darker
## sandstone.
const RULER_STONE: Dictionary = {"gourmand": Color(0.6, 0.5, 0.4)}
const FIGURE_NAME: String = "RulerFigure"
## The carved figure's height on its plinth (metres) and the plinth's top.
const FIGURE_HEIGHT: float = 3.1
const PLINTH_TOP: float = 0.7


## The ruler's painted figure as a stone carving `height` metres tall, its feet at the node's origin, facing +z (the camera); null when
## the zone has no cut-out imported.
static func ruler_figure(zone_id: String, tint: Color, height: float = FIGURE_HEIGHT) -> MeshInstance3D:
	var cutout_id: String = str(RULER_CUTOUTS.get(zone_id, ""))
	if cutout_id.is_empty() or not Portraits.has_portrait(cutout_id):
		return null
	var picture: Texture2D = Portraits.texture_for(cutout_id)
	if picture == null:
		return null
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(height * float(picture.get_width()) / maxf(1.0, float(picture.get_height())), height)
	quad.center_offset = Vector3(0.0, height * 0.5, 0.0)
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(STATUE_SHADER) as Shader
	material.set_shader_parameter("picture", picture)
	material.set_shader_parameter("accent", tint)
	if RULER_STONE.has(zone_id):
		material.set_shader_parameter("stone", RULER_STONE[zone_id] as Color)
		material.set_shader_parameter("brightness", 0.94)
	material.set_meta(StyleToon.META_NO_TOON, true)
	var figure: MeshInstance3D = MeshInstance3D.new()
	figure.name = FIGURE_NAME
	figure.mesh = quad
	figure.material_override = material
	figure.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	figure.set_meta(StyleToon.META_NO_TOON, true)
	figure.set_meta(PaintedClasses.META_NO_PAINT, true)
	figure.set_meta(&"no_wind", true)
	return figure


## Overnight Nov 18 (Batch 17): the five rulers' painted stone statues, standing (oppressed) and toppled (freed), from each zone kit.
## Same scale for all five: a standing statue is STATUE_HEIGHT tall on the plinth; a toppled one TOPPLED_HEIGHT tall, lying beside it.
const RULER_STATUES: Dictionary = {
	"beefcake": ["GAIN-STATUE-CLENCH-STANDING", "GAIN-STATUE-CLENCH-TOPPLED"],
	"gourmand": ["BUFF-STATUE-GRANDCHEF-STANDING", "BUFF-STATUE-GRANDCHEF-TOPPLED"],
	"necrocrat": ["DNA-STATUE-MORTIMER-STANDING", "DNA-STATUE-MORTIMER-TOPPLED"],
	"refusemancer": ["DUMP-STATUE-COMPOSTELLA-STANDING", "DUMP-STATUE-COMPOSTELLA-TOPPLED"],
	"final": ["CAP-STATUE-PRIMM-STANDING", "CAP-STATUE-PRIMM-TOPPLED"],
}
const STATUE_HEIGHT: float = 3.3
const TOPPLED_HEIGHT: float = 1.5


## The painted statue card of a zone (standing or toppled), its foot at the origin, facing +z; null when the art is not in the game.
static func statue_card(zone_id: String, toppled: bool) -> MeshInstance3D:
	var ids: Array = RULER_STATUES.get(zone_id, []) as Array
	if ids.size() != 2:
		return null
	var id: String = str(ids[1 if toppled else 0])
	if not EnvKit.has(id) or not EnvKit.has_art(id):
		return null
	var height: float = TOPPLED_HEIGHT if toppled else STATUE_HEIGHT
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(height * EnvKit.aspect(id), height)
	quad.center_offset = Vector3(0.0, height * 0.5, 0.0)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = EnvKit.texture(id)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	material.alpha_scissor_threshold = 0.45
	# the painting carries its own stone light; lit flat it went navy in the Gainlands' backlight
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.86, 0.85, 0.83)
	material.set_meta(StyleToon.META_NO_TOON, true)
	material.set_meta(PaintedClasses.META_NO_PAINT, true)
	var card: MeshInstance3D = MeshInstance3D.new()
	card.name = FIGURE_NAME
	card.mesh = quad
	card.material_override = material
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.set_meta(StyleToon.META_NO_TOON, true)
	card.set_meta(PaintedClasses.META_NO_PAINT, true)
	card.set_meta(&"no_wind", true)
	card.set_meta("statue_art", id)
	return card


static func _statue(tint: Color, toppled: bool, zone_id: String = "") -> Node3D:
	var root: Node3D = Node3D.new()
	root.set_meta("toppled", toppled)
	var stone: StandardMaterial3D = _material(Color(0.42, 0.42, 0.45), 0.9)
	var pedestal: MeshInstance3D = _box(Vector3(1.8, PLINTH_TOP, 1.8), stone)
	pedestal.position.y = PLINTH_TOP * 0.5
	root.add_child(pedestal)
	var painted: MeshInstance3D = statue_card(zone_id, toppled)
	if painted != null:
		root.add_child(painted)
		if toppled:
			# the painted statue lying on the ground beside its empty plinth (the art shows it fallen), a broken stump left on top
			painted.position = Vector3(1.9, 0.0, 0.7)
			var stump_p: MeshInstance3D = _box(Vector3(0.9, 0.22, 0.5), stone)
			stump_p.position = Vector3(0.0, PLINTH_TOP + 0.11, 0.0)
			root.add_child(stump_p)
		else:
			painted.position = Vector3(0.0, PLINTH_TOP - 0.06, 0.05)
		root.add_child(_emblem(Vector2(0.5, 0.5), Vector3(0, 0.38, 0.91)))
		return root
	var figure: MeshInstance3D = ruler_figure(zone_id, tint)
	if figure != null:
		root.add_child(figure)
		if toppled:
			# pulled down: the carving lies on its back beside the plinth, a little askew, its broken base toward the plinth
			figure.rotation_degrees = Vector3(-88.0, 24.0, 0.0)
			figure.position = Vector3(1.5, 0.09, 0.6)
			var stump: MeshInstance3D = _box(Vector3(0.9, 0.22, 0.5), stone)
			stump.position = Vector3(0.0, PLINTH_TOP + 0.11, 0.0)
			stump.rotation_degrees.y = 12.0
			root.add_child(stump)
		else:
			figure.position = Vector3(0.0, PLINTH_TOP - 0.04, 0.0)
	else:
		# no painted figure for this zone: a plain stone marker (never a stand-in person)
		var marker: MeshInstance3D = _box(Vector3(0.9, 0.6 if toppled else 2.4, 0.9), stone)
		marker.position.y = PLINTH_TOP + (0.3 if toppled else 1.2)
		root.add_child(marker)
	root.add_child(_emblem(Vector2(0.5, 0.5), Vector3(0, 0.38, 0.91)))
	return root


## The banner's cloth (width, length) and the height of its top edge (it hangs from the crossbar): the hang mode keeps that edge still.
## Fixes Oct 26: a proper banner - a swallowtail cloth (two tails, SWALLOW_NOTCH deep in the middle) of the painted canvas in the ruler's colour with a
## darker trim down both sides and along the tails and a hem at the top, on a crossbar with a cap, a gilt finial on the pole, the emblem centred in
## the cloth's upper third. Cloth, trim and emblem share one hang frame (top BANNER_TOP, length BANNER_CLOTH.y), so they swing as one.
const BANNER_CLOTH: Vector2 = Vector2(1.3, 2.6)
const BANNER_TOP: float = 4.9
const BANNER_X: float = 0.72
const SWALLOW_NOTCH: float = 0.6
const TRIM_WIDTH: float = 0.1
const EMBLEM_SIZE: float = 0.84
const CLOTH_TEXTURE: String = "ENV-PROP-CANVAS"
const GILT: Color = Color("c9a227")
## The cloth's two faces stand this far either side of its plane: one plane drawn both ways shadowed itself (the sun's map cannot tell the faces apart).
const CLOTH_HALF_THICKNESS: float = 0.015


static func _banner(tint: Color) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "RulerBanner"
	var iron: StandardMaterial3D = _material(Color(0.2, 0.2, 0.22), 0.6)
	var gilt: StandardMaterial3D = _material(GILT, 0.35)
	gilt.metallic = 0.6
	var pole: MeshInstance3D = _mesh(CylinderMesh.new(), iron)
	pole.name = "Pole"  # rigid: the pole never bends (only the cloth sways, Gainlands v2 Part E)
	(pole.mesh as CylinderMesh).top_radius = 0.07
	(pole.mesh as CylinderMesh).bottom_radius = 0.09
	(pole.mesh as CylinderMesh).height = 5.0
	pole.position.y = 2.5
	root.add_child(pole)
	# the finial: a gilt ball and spike on the pole's top ("Pole" in the names keeps them rigid)
	var ball: MeshInstance3D = _mesh(SphereMesh.new(), gilt)
	ball.name = "FinialPole"
	(ball.mesh as SphereMesh).radius = 0.13
	(ball.mesh as SphereMesh).height = 0.26
	ball.position.y = 5.1
	root.add_child(ball)
	var spike: MeshInstance3D = _mesh(CylinderMesh.new(), gilt)
	spike.name = "FinialSpikePole"
	(spike.mesh as CylinderMesh).top_radius = 0.0
	(spike.mesh as CylinderMesh).bottom_radius = 0.06
	(spike.mesh as CylinderMesh).height = 0.32
	spike.position.y = 5.36
	root.add_child(spike)
	# the crossbar the cloth hangs from, with a gilt cap at its end
	var bar_length: float = BANNER_X + BANNER_CLOTH.x * 0.5 + 0.12
	var bar: MeshInstance3D = _mesh(CylinderMesh.new(), iron)
	bar.name = "CrossbarPole"
	(bar.mesh as CylinderMesh).top_radius = 0.035
	(bar.mesh as CylinderMesh).bottom_radius = 0.035
	(bar.mesh as CylinderMesh).height = bar_length
	bar.rotation_degrees.z = 90.0
	bar.position = Vector3(bar_length * 0.5, BANNER_TOP + 0.04, 0.0)
	root.add_child(bar)
	var cap: MeshInstance3D = _mesh(SphereMesh.new(), gilt)
	cap.name = "CrossbarCapPole"
	(cap.mesh as SphereMesh).radius = 0.06
	(cap.mesh as SphereMesh).height = 0.12
	cap.position = Vector3(bar_length, BANNER_TOP + 0.04, 0.0)
	root.add_child(cap)
	var canvas: Texture2D = EnvKit.texture(CLOTH_TEXTURE) if EnvKit.has(CLOTH_TEXTURE) else null
	root.add_child(_hanging("BannerCloth", _cloth_mesh(), _cloth_material(_dyed(tint), canvas)))
	root.add_child(_hanging("BannerTrim", _trim_mesh(), _cloth_material(tint.darkened(0.5), canvas)))
	root.add_child(_emblem(Vector2(EMBLEM_SIZE, EMBLEM_SIZE), Vector3(BANNER_X, BANNER_TOP - BANNER_CLOTH.y / 6.0 - 0.06, CLOTH_HALF_THICKNESS + 0.03), true))
	return root


## A hanging part of the banner, its top edge at BANNER_TOP: the hang mode reads its top and length from the meta (the cloth's own frame).
static func _hanging(node_name: String, mesh: ArrayMesh, material: StandardMaterial3D) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = Vector3(BANNER_X, BANNER_TOP, 0.0)
	instance.set_meta(&"hang", Vector2(0.0, BANNER_CLOTH.y))
	instance.set_meta(&"hang_normal", Vector3(0, 0, 1))
	return instance


## The cloth's colour on the canvas: the painted weave darkens what it multiplies (its average is well under white in linear light), so the ruler's
## colour is lifted in value - same hue - until the dyed cloth reads as bright as the old flat one.
static func _dyed(tint: Color) -> Color:
	return Color.from_hsv(tint.h, tint.s * 0.92, minf(tint.v * 1.6 + 0.12, 1.0))


static func _cloth_material(color: Color, texture: Texture2D) -> StandardMaterial3D:
	var material: StandardMaterial3D = _material(color, 0.85)
	material.albedo_texture = texture
	return material


## The cloth's bottom edge at `x` (-w/2..w/2): the two tails reach the full length at the sides, the notch rises SWALLOW_NOTCH in the middle.
static func _hem_y(x: float) -> float:
	var half: float = BANNER_CLOTH.x * 0.5
	return -BANNER_CLOTH.y + SWALLOW_NOTCH * (1.0 - absf(x) / half)


## The swallowtail cloth: a grid of quads from the top edge (y 0) down to the hem, both faces, UVs on the canvas (one tile across).
static func _cloth_mesh() -> ArrayMesh:
	var cols: int = 6
	var rows: int = 12
	var half: float = BANNER_CLOTH.x * 0.5
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [1.0, -1.0]:
		for i: int in range(cols):
			for j: int in range(rows):
				var quad: Array[Vector3] = []
				var uvs: Array[Vector2] = []
				for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
					var x: float = -half + BANNER_CLOTH.x * float(i + corner.x) / float(cols)
					var y: float = _hem_y(x) * float(j + corner.y) / float(rows)
					quad.append(Vector3(x, y, CLOTH_HALF_THICKNESS * side))
					uvs.append(Vector2((x + half) / BANNER_CLOTH.x, -y / BANNER_CLOTH.x))
				_quad(tool, quad, uvs, Vector3(0, 0, side))
	return tool.commit()


## The trim: bands TRIM_WIDTH wide down both sides, along both tails' edges and across the top (the hem), a hair in front of and behind the cloth.
static func _trim_mesh() -> ArrayMesh:
	var half: float = BANNER_CLOTH.x * 0.5
	var bands: Array[Array] = [
		[Vector2(-half, 0.0), Vector2(-half, _hem_y(-half))], [Vector2(half, 0.0), Vector2(half, _hem_y(half))],
		[Vector2(-half, _hem_y(-half)), Vector2(0.0, _hem_y(0.0))], [Vector2(0.0, _hem_y(0.0)), Vector2(half, _hem_y(half))],
		[Vector2(-half, 0.0), Vector2(half, 0.0)],
	]
	var middle: Vector2 = Vector2(0.0, -BANNER_CLOTH.y * 0.5)
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [1.0, -1.0]:
		for band: Array in bands:
			var a: Vector2 = band[0] as Vector2
			var b: Vector2 = band[1] as Vector2
			var along: Vector2 = (b - a).normalized()
			# the band lies on the cloth: it grows from the edge toward the cloth's middle
			var inward: Vector2 = Vector2(-along.y, along.x)
			if inward.dot(middle - (a + b) * 0.5) < 0.0:
				inward = -inward
			var steps: int = maxi(1, int(a.distance_to(b) / 0.2))
			for k: int in range(steps):
				var p0: Vector2 = a.lerp(b, float(k) / float(steps))
				var p1: Vector2 = a.lerp(b, float(k + 1) / float(steps))
				var z: float = (CLOTH_HALF_THICKNESS + 0.008) * side
				var quad: Array[Vector3] = [Vector3(p0.x, p0.y, z), Vector3(p1.x, p1.y, z), Vector3(p1.x + inward.x * TRIM_WIDTH, p1.y + inward.y * TRIM_WIDTH, z), Vector3(p0.x + inward.x * TRIM_WIDTH, p0.y + inward.y * TRIM_WIDTH, z)]
				var uvs: Array[Vector2] = []
				for q: Vector3 in quad:
					uvs.append(Vector2((q.x + half) / BANNER_CLOTH.x, -q.y / BANNER_CLOTH.x))
				_quad(tool, quad, uvs, Vector3(0, 0, side))
	return tool.commit()


## Two triangles facing `normal` (Godot's front faces wind clockwise seen from the front).
static func _quad(tool: SurfaceTool, points: Array[Vector3], uvs: Array[Vector2], normal: Vector3) -> void:
	var order: Array[int] = [0, 1, 2, 0, 2, 3]
	if (points[1] - points[0]).cross(points[2] - points[0]).dot(normal) > 0.0:
		order = [0, 2, 1, 0, 3, 2]
	for index: int in order:
		tool.set_normal(normal)
		tool.set_uv(uvs[index])
		tool.add_vertex(points[index])


## Nov 29 (Part A.1): the freed zone's bunting. It was one pole per banner spot with five loose flags trailing from its top: no string,
## no second pole (the owner's shot of the Endless Buffet). Now every string runs from one pole's top to the next pole's top, attached at
## both ends, with one sag and one spacing (`Bunting`).
## The longest gap one string spans; poles further apart each get a second pole of their own.
const BUNTING_MAX_SPAN: float = 14.0
## How far from its pole a pole's own second pole stands (when the zone names no spot for it).
const BUNTING_PARTNER: float = 4.2
const BUNTING_PENNANT: Vector2 = Vector2(0.44, 0.56)
const BUNTING_NAME: String = "Bunting"


## The height of the two poles of a string `span` metres long: taller for a longer string, so its sag still clears a head.
static func bunting_pole_height(span: float) -> float:
	return clampf(3.4 + span * 0.14, 4.0, 5.4)


## The freed zone's strings: [[foot a, foot b], ...] (pole feet on the ground, world space). The banner poles in a row are joined one
## to the next where they stand close enough; a pole left without a string gets a second pole of its own.
static func bunting_spans(zone_def: ZoneDef, hub: Vector3, builder: ZoneMap) -> Array[Array]:
	var feet: Array[Vector3] = []
	for offset: Vector3 in zone_def.banner_offsets:
		var foot: Vector3 = hub + offset
		foot.y = builder.height_at(foot)
		feet.append(foot)
	var spans: Array[Array] = []
	var strung: Dictionary = {}
	for index: int in range(feet.size() - 1):
		if Vector2(feet[index].x - feet[index + 1].x, feet[index].z - feet[index + 1].z).length() <= BUNTING_MAX_SPAN:
			spans.append([feet[index], feet[index + 1]])
			strung[index] = true
			strung[index + 1] = true
	for index: int in range(feet.size()):
		if strung.has(index):
			continue
		var partner: Vector3
		if index < zone_def.bunting_partner_offsets.size():
			partner = hub + zone_def.bunting_partner_offsets[index]
		else:
			var out: Vector3 = Vector3(feet[index].x - hub.x, 0.0, feet[index].z - hub.z)
			out = out.normalized() if out.length() > 0.1 else Vector3.RIGHT
			partner = feet[index] + out * BUNTING_PARTNER
		partner.y = builder.height_at(partner)
		spans.append([feet[index], partner])
	return spans


## The poles (one per distinct foot) and the strings between their tops. Children: "Poles" and "Bunting" (the cloth, which may fade
## when it crosses the view of the hero). Meta `Bunting.META` on the root: every string's two ends.
static func _bunting(tint: Color, spans: Array[Array]) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = BUNTING_NAME
	root.set_meta(&"no_wind", true)  # small pennants on a line: they used to bend from their pole's foot
	var poles: KitMesh = KitMesh.new()
	poles.set_material("wood", _material(Color(0.55, 0.4, 0.25), 0.7))
	poles.set_material("cap", _material(Color("f2c14e"), 0.5))
	var line: KitMesh = KitMesh.new()
	line.set_material("rope", _material(Color(0.42, 0.3, 0.2), 0.9))
	var colours: Array[Color] = [Color("e8625a"), Color("f2c14e"), Color("6fbf73"), Color("5aa0e0"), tint.lightened(0.3)]
	var cloths: Array[String] = []
	for index: int in range(colours.size()):
		line.set_material("cloth%d" % index, _material(colours[index], 0.8))
		cloths.append("cloth%d" % index)
	var heights: Dictionary = {}  # foot -> the tallest pole asked of it (a pole shared by two strings)
	for span: Array in spans:
		var height: float = bunting_pole_height((span[0] as Vector3).distance_to(span[1] as Vector3))
		for foot: Variant in span:
			heights[foot] = maxf(float(heights.get(foot, 0.0)), height)
	for foot: Variant in heights.keys():
		var top: Vector3 = (foot as Vector3) + Vector3(0.0, float(heights[foot]), 0.0)
		poles.tube("wood", foot as Vector3, top, 0.075, 8, true)
		poles.blob("cap", top + Vector3(0.0, 0.08, 0.0), Vector3(0.13, 0.13, 0.13), 4, 8)
	for span: Array in spans:
		var from: Vector3 = (span[0] as Vector3) + Vector3(0.0, float(heights[span[0]]) - 0.06, 0.0)
		var to: Vector3 = (span[1] as Vector3) + Vector3(0.0, float(heights[span[1]]) - 0.06, 0.0)
		Bunting.kit(line, "rope", cloths, from, to, BUNTING_PENNANT.x, BUNTING_PENNANT.y, 0.025)
		Bunting.record(root, from, to)
	var pole_mesh: MeshInstance3D = poles.instance("Poles")
	pole_mesh.set_meta(&"no_occlusion_fade", true)
	root.add_child(pole_mesh)
	var cloth_mesh: MeshInstance3D = line.instance("Bunting")
	cloth_mesh.set_meta(&"occlusion_overhead", true)
	cloth_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(cloth_mesh)
	return root


const CLOTH_ICON_SHADER: String = "res://world/style/style_cloth_icon.gdshader"


## The ruler's emblem: an unshaded icon quad (no toon conversion), facing +z like the old lettering.
## `hanging`: the emblem is painted on a banner's cloth and moves with it (style_cloth_icon.gdshader, the toon shaders' hang mode).
static func _emblem(size: Vector2, pos: Vector3, hanging: bool = false) -> MeshInstance3D:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = size
	var material: Material = null
	if hanging:
		var cloth_icon: ShaderMaterial = ShaderMaterial.new()
		cloth_icon.shader = load(CLOTH_ICON_SHADER) as Shader
		cloth_icon.set_shader_parameter("icon", IconArt.texture(EMBLEM_ICON, 128.0))
		cloth_icon.set_meta(StyleToon.META_NO_TOON, true)
		material = cloth_icon
	else:
		var standard: StandardMaterial3D = StandardMaterial3D.new()
		standard.albedo_texture = IconArt.texture(EMBLEM_ICON, 128.0)
		standard.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		standard.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		standard.set_meta(StyleToon.META_NO_TOON, true)
		material = standard
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = "Emblem"
	instance.mesh = quad
	instance.material_override = material
	instance.set_meta(StyleToon.META_NO_TOON, true)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.position = pos
	return instance


static func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material


static func _mesh(mesh: Mesh, material: StandardMaterial3D) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	return instance


static func _box(size: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	return _mesh(mesh, material)
