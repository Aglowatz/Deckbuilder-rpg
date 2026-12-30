class_name CollisionProbe
extends Node
## Dec 26 (Part B): the barriers match what you see. For every walkable area (the opening forest, Crosspath and its outskirts, the four
## Path zones, the Capital) the probe compares where the hero may stand (`WalkableArea.is_walkable`, the same test the player's
## controller uses) with the geometry that draws:
##
##  1. Everything that draws is cut into horizontal slices 15 cm apart and drawn into a 10 cm grid (painted cards by their opaque
##     pixels, camera-facing cards as a disc as wide as their opaque part at that height). That is "what looks solid, and how high".
##  2. The ground the hero can reach is flood-filled from where the hero stands, 15 cm apart. At every such place the probe looks at
##     body height (0.4 to 1.45 m above the ground: knee to shoulder) for geometry nearer the hero's centre than the body radius
##     less TOLERANCE. That is a PENETRATION: the hero's body is visibly inside something. Places that can only be reached by walking
##     through a penetration (the inside of a rock, the back of a wall) count with it. Neighbouring places form one finding.
##  3. Ground that looks open (floor, away from the edge of the land) where the hero may not stand, with nothing drawn within
##     reach between ankle and head height, is an INVISIBLE WALL. Neighbouring places form one finding.
##
## Soft things the hero is meant to brush through are not solid: grass, flowers, reeds and low shrubs (SOFT_WORDS, or a node with the
## meta `walk_through`), water, light shafts, glows, smoke, and anything see-through. People and enemies move and have their own rule.
##
##   bash tools/run_collision_probe.sh      (COLLISION_AREAS=beefcake,town to limit it; COLLISION_DUMP=1 lists what each finding touches)
## Report: _screenshots/collision_probe/report.md and report.json. Windowed, under the save guard (test saves only).

const OUT_DIR: String = "res://_screenshots/collision_probe/"
const TAG: String = "collision_probe"
const AREAS: Array[String] = ["forest", "town", "beefcake", "necrocrat", "gourmand", "refusemancer", "final"]

## The grid the geometry is drawn into, and the spacing of the horizontal slices.
const CELL: float = 0.1
## Dec 30 (Part C1): area -> [name, place]: where the hero must never be able to stand, whatever is drawn there. The Undercroft
## cottage at the end of Champions' Road (the critic's "hero under the roof"): its middle and just inside its eaves on every side.
const NO_STANDING: Dictionary = {
	"town": [
		["the Undercroft cottage (middle)", Vector3(25.2, 0.0, 46.5)],
		["the Undercroft cottage (under the north eaves)", Vector3(25.2, 0.0, 43.75)],
		["the Undercroft cottage (under the south eaves)", Vector3(25.2, 0.0, 49.25)],
		["the Undercroft cottage (under the west eaves)", Vector3(22.25, 0.0, 46.5)],
		["the Undercroft cottage (under the east eaves)", Vector3(28.15, 0.0, 46.5)],
	],
}
const SLICE: float = 0.15
## Body height: knee to shoulder above the ground.
const BAND_LOW: float = 0.4
const BAND_HIGH: float = 1.45
## Anything from ankle to well over the head explains why the hero cannot stand somewhere.
const SEEN_LOW: float = 0.12
const SEEN_HIGH: float = 2.6
## A flat painted card (a tree, a stall, a cart: anything alpha-tested) stops the hero where it is opaque up to this height only:
## its trunk, legs and body. Branches, awnings and crowns that reach out over the ground at chest height do not make a wall.
const CARD_TOP: float = 0.9
## The hero's body may come this much nearer to a surface than its radius before it is a finding ("a small tolerance").
const TOLERANCE: float = 0.12
## Spacing of the places the hero is stood on.
const STEP: float = 0.15
## Spacing of the open-ground test, how near something drawn must be to explain a blocked place, and how near the land's edge is "the edge".
const OPEN_STEP: float = 0.3
const EXPLAIN_REACH: float = 0.85
const EDGE_REACH: float = 1.2
## The smallest findings that count: a penetration of this many places (15 cm each), an invisible wall of this many (30 cm each).
const MIN_PENETRATION_CELLS: int = 3
const MIN_OPEN_CELLS: int = 8
## A pocket behind a penetration larger than this (15 cm places: 40 m2) is land beyond a pinched passage, not the inside of a thing.
const MAX_POCKET_CELLS: int = 1800
## Words in a node's name (or a parent's, or its mesh's or texture's file) that mark something soft or not a thing at all.
const SOFT_WORDS: Array[String] = ["grass", "flower", "clump", "reed", "fern", "tuft", "petal", "leaf", "leaves", "weed", "ivy", "vine", "moss", "wheat", "crop", "lily",
	"water", "pool", "puddle", "river", "sea", "foam", "ripple", "wave", "fall", "mist", "fog", "smoke", "steam", "cloud", "sky", "glow", "light", "shaft", "ray", "beam", "halo",
	"sparkle", "shimmer", "dust", "mote", "spark", "ember", "flame", "fire", "shadow", "blob", "decal", "stain", "crack", "path", "road", "floor", "ground", "carpet", "rug",
	"marker", "arrow", "ring", "aura", "bubble", "label", "outline", "ghost", "wisp", "paper", "confetti", "ribbon", "rope", "bunting", "pennant", "flag", "banner", "cobweb", "web",
	"snow", "rain", "bird", "butterfly", "firefly", "fireflies", "critter", "flock", "foliage", "scenery", "backdrop", "distant", "horizon", "skyline",
	"rose", "lupin", "herb", "plant", "orbit", "shard", "susan", "raft", "stroller", "citizen", "baker", "farmer", "worker", "townsfolk"]
## Soft things that are still something to see where they stand: they explain why the hero cannot walk there (a pond, a flower bed).
const SEEN_WORDS: Array[String] = ["grass", "flower", "clump", "reed", "fern", "tuft", "weed", "ivy", "vine", "moss", "wheat", "crop", "lily", "water", "pool", "puddle", "river", "sea",
	"foliage", "plant", "rose", "lupin", "herb", "carpet", "rug", "web", "paper", "flag", "banner", "critter", "flock", "stroller", "citizen", "baker", "farmer", "worker", "townsfolk", "path", "road", "decal", "stain", "glow"]

## Shaders that build an upright card facing the camera from the instance's origin and scale (one card per instance).
const BILLBOARD_SHADERS: Array[String] = ["kit_card.gdshader", "world_sprite.gdshader"]

var driver: UiDriver
var _rows: PackedStringArray = []
var _all: Array[Dictionary] = []
var _failed: bool = false


# ---- the raster -------------------------------------------------------------------------------------------------------------------


## What draws in one area, sliced: `marks` maps a packed (cell x, cell z, slice word) key to a bit per slice; `owners` a packed
## (cell x, cell z) key to the index (in `names`) of a node that drew there at body height.
class Raster:
	var marks: Dictionary = {}
	var owners: Dictionary = {}
	var names: PackedStringArray = []
	var triangles: int = 0
	var meshes: int = 0
	var skipped: Dictionary = {}
	var bounds: Rect2 = Rect2(-1.0e6, -1.0e6, 2.0e6, 2.0e6)
	## Soft things and people (water, flower beds, a person): cells of OPEN_STEP they stand on.
	var soft: Dictionary = {}
	## Cells of OPEN_STEP with something overhead (a roof, a canopy, an arch): the ground under it is inside or in shade, not open.
	var cover: Dictionary = {}
	var empty_surfaces: int = 0
	var raw_triangles: int = 0
	var owner_marks: Dictionary = {}

	static func key(cx: int, cz: int, word: int) -> int:
		return (cx + 32768) | ((cz + 32768) << 16) | ((word + 512) << 32)

	func mark(x: float, y: float, z: float, owner: int) -> void:
		var k: int = int(roundf(y / CollisionProbe.SLICE))
		var cx: int = int(floorf(x / CollisionProbe.CELL))
		var cz: int = int(floorf(z / CollisionProbe.CELL))
		var at: int = key(cx, cz, k >> 5)
		marks[at] = int(marks.get(at, 0)) | (1 << (k & 31))
		owners[key(cx, cz, 0)] = owner
		owner_marks[owner] = int(owner_marks.get(owner, 0)) + 1

	## True when something is drawn in cell (cx, cz) between heights `low` and `high`.
	func has(cx: int, cz: int, low: float, high: float) -> bool:
		var k0: int = int(ceilf(low / CollisionProbe.SLICE))
		var k1: int = int(floorf(high / CollisionProbe.SLICE))
		var word0: int = k0 >> 5
		var word1: int = k1 >> 5
		for word: int in range(word0, word1 + 1):
			var bits: Variant = marks.get(key(cx, cz, word))
			if bits == null:
				continue
			var from: int = maxi(k0, word << 5) & 31
			var to: int = mini(k1, (word << 5) + 31) & 31
			var mask: int = ((1 << (to - from + 1)) - 1) << from
			if (int(bits) & mask) != 0:
				return true
		return false

	func owner_name(cx: int, cz: int) -> String:
		var index: Variant = owners.get(key(cx, cz, 0))
		return names[int(index)] if index != null else ""


## Offsets (in cells) of a disc of `radius` metres, nearest first: [Vector3i(dx, dz, distance in mm)].
static func disc(radius: float) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	var reach: int = int(ceilf(radius / CELL))
	for dz: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var distance: float = Vector2(float(dx), float(dz)).length() * CELL
			if distance <= radius:
				result.append(Vector3i(dx, dz, int(distance * 1000.0)))
	result.sort_custom(func(a: Vector3i, b: Vector3i) -> bool: return a.z < b.z)
	return result


## The distance (metres) from `pos` to the nearest thing drawn between `low` and `high` above `ground`, among `offsets`; 1e9 when none.
static func nearest(raster: Raster, pos: Vector3, ground: float, low: float, high: float, offsets: Array[Vector3i]) -> float:
	var cx: int = int(floorf(pos.x / CELL))
	var cz: int = int(floorf(pos.z / CELL))
	for offset: Vector3i in offsets:
		if raster.has(cx + offset.x, cz + offset.y, ground + low, ground + high):
			return float(offset.z) / 1000.0
	return 1.0e9


# ---- what counts as solid ---------------------------------------------------------------------------------------------------------


## "" when `node` is something the hero should be stopped by; otherwise why it is not (soft, see-through, not a thing).
static func soft_reason(scene: Node, node: Node) -> String:
	var at: Node = node
	while at != null and at != scene:
		if bool(at.get_meta(&"walk_through", false)):
			return "meta walk_through"
		if bool(at.get_meta(&"collision_solid", false)):
			return ""
		var lower: String = str(at.name).to_snake_case()
		for word: String in SOFT_WORDS:
			if _has_word(lower, word):
				return "named %s" % word
		if at is CharacterBody3D or at is SpriteActor or at is ZoneEnemy or at is SpriteStroller or at is TownPlayer:
			return "a person"
		at = at.get_parent()
	return ""


static func _has_word(lower: String, word: String) -> bool:
	for part: String in lower.split("_", false):
		if part == word or part == word + "s" or (part.begins_with(word) and part.substr(word.length()).is_valid_int()):
			return true
	return false


## How a surface draws: {"skip": reason} or {"alpha": PackedByteArray, "w", "h"} (an alpha mask to test) or {} (plain solid);
## "billboard": true when the card turns to face the camera.
static func surface_kind(material: Material, cache: Dictionary) -> Dictionary:
	if material == null:
		return {}
	if cache.has(material):
		return cache[material] as Dictionary
	var result: Dictionary = {}
	var standard: BaseMaterial3D = material as BaseMaterial3D
	var shader_material: ShaderMaterial = material as ShaderMaterial
	if standard != null:
		var path: String = standard.albedo_texture.resource_path.get_file().to_snake_case() if standard.albedo_texture != null else ""
		if standard.blend_mode != BaseMaterial3D.BLEND_MODE_MIX:
			result = {"skip": "additive"}
		elif standard.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			if standard.albedo_color.a < 0.6:
				result = {"skip": "see-through"}
			elif standard.albedo_texture != null:
				result = _alpha_of(standard.albedo_texture)
		if not result.has("skip") and standard.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
			result["billboard"] = true
		if not result.has("skip") and _soft_file(path):
			result = {"skip": "soft texture"}
	elif shader_material != null and shader_material.shader != null:
		var code: String = shader_material.shader.code
		var shader_file: String = shader_material.shader.resource_path.get_file().to_snake_case()
		if code.contains("blend_add") or _soft_file(shader_file):
			result = {"skip": "additive or soft shader"}
		else:
			var texture: Texture2D = null
			for uniform: Dictionary in shader_material.shader.get_shader_uniform_list():
				var value: Variant = shader_material.get_shader_parameter(str(uniform["name"]))
				if value is Texture2D and texture == null and not (value is GradientTexture1D) and not (value is NoiseTexture2D):
					texture = value as Texture2D
			var uses_alpha: bool = code.contains("ALPHA")
			if uses_alpha and texture != null:
				if _soft_file(texture.resource_path.get_file().to_snake_case()):
					result = {"skip": "soft texture"}
				else:
					result = _alpha_of(texture)
			elif uses_alpha:
				result = {"skip": "see-through shader"}
			if not result.has("skip") and BILLBOARD_SHADERS.has(shader_file):
				result["billboard"] = true
	cache[material] = result
	return result


static func _soft_file(file: String) -> bool:
	var lower: String = file.get_basename().replace("-", "_")
	for word: String in SOFT_WORDS:
		if _has_word(lower, word):
			return true
	return false


static func _alpha_of(texture: Texture2D) -> Dictionary:
	var image: Image = texture.get_image()
	if image == null or image.is_empty():
		return {}
	if image.is_compressed():
		if image.decompress() != OK:
			return {}
	if image.detect_alpha() == Image.ALPHA_NONE:
		return {}
	var width: int = mini(image.get_width(), 128)
	var height: int = mini(image.get_height(), 128)
	image = image.duplicate() as Image
	image.resize(width, height, Image.INTERPOLATE_BILINEAR)
	image.convert(Image.FORMAT_RGBA8)
	var data: PackedByteArray = image.get_data()
	var alpha: PackedByteArray = PackedByteArray()
	alpha.resize(width * height)
	for i: int in range(width * height):
		alpha[i] = data[i * 4 + 3]
	return {"alpha": alpha, "w": width, "h": height}


static func _opaque(kind: Dictionary, uv: Vector2) -> bool:
	if not kind.has("alpha"):
		return true
	var w: int = int(kind["w"])
	var h: int = int(kind["h"])
	var x: int = clampi(int(fposmod(uv.x, 1.0) * float(w)), 0, w - 1)
	var y: int = clampi(int(fposmod(uv.y, 1.0) * float(h)), 0, h - 1)
	return (kind["alpha"] as PackedByteArray)[y * w + x] > 110


# ---- drawing the geometry ---------------------------------------------------------------------------------------------------------


## Everything that draws under `scene`, sliced into a raster. `height_at` gives the ground under a place.
static func rasterize(scene: Node, height_at: Callable, bounds: Rect2 = Rect2(-1.0e6, -1.0e6, 2.0e6, 2.0e6)) -> Raster:
	var raster: Raster = Raster.new()
	raster.bounds = bounds.grow(2.0)
	var cache: Dictionary = {}
	var open: Array[Node] = [scene]
	while not open.is_empty():
		var node: Node = open.pop_back()
		for child: Node in node.get_children():
			open.append(child)
		if (node is SpriteBase3D or node is Label3D) and (node as Node3D).is_visible_in_tree():
			var where: Vector3 = (node as Node3D).global_position
			_mark_soft(raster, AABB(where - Vector3(0.5, 0.0, 0.5), Vector3(1.0, 1.0, 1.0)))
		var visual: GeometryInstance3D = node as GeometryInstance3D
		if visual == null or not visual.is_visible_in_tree() or visual.transparency > 0.5:
			continue
		var instance: MeshInstance3D = node as MeshInstance3D
		var multi: MultiMeshInstance3D = node as MultiMeshInstance3D
		var mesh: Mesh = null
		if instance != null:
			mesh = instance.mesh
		elif multi != null and multi.multimesh != null:
			mesh = multi.multimesh.mesh
		if mesh == null:
			continue
		var reason: String = soft_reason(scene, node)
		if reason.is_empty() and _soft_file(mesh.resource_path.get_file().to_snake_case()):
			reason = "soft mesh file"
		if not reason.is_empty():
			raster.skipped[reason] = int(raster.skipped.get(reason, 0)) + 1
			if _seen_reason(reason):
				if instance != null:
					_mark_soft(raster, instance.global_transform * mesh.get_aabb())
				else:
					var box: AABB = mesh.get_aabb()
					for i: int in range(multi.multimesh.visible_instance_count if multi.multimesh.visible_instance_count >= 0 else multi.multimesh.instance_count):
						_mark_soft(raster, (multi.global_transform * multi.multimesh.get_instance_transform(i)) * box)
			continue
		var transforms: Array[Transform3D] = []
		if instance != null:
			transforms.append(instance.global_transform)
		else:
			for i: int in range(multi.multimesh.visible_instance_count if multi.multimesh.visible_instance_count >= 0 else multi.multimesh.instance_count):
				transforms.append(multi.global_transform * multi.multimesh.get_instance_transform(i))
		raster.names.append(str(scene.get_path_to(node)))
		var owner: int = raster.names.size() - 1
		raster.meshes += 1
		for surface: int in range(mesh.get_surface_count()):
			var material: Material = visual.material_override
			if material == null and instance != null:
				material = instance.get_active_material(surface)
			if material == null:
				material = mesh.surface_get_material(surface)
			var kind: Dictionary = surface_kind(material, cache)
			if kind.has("skip"):
				raster.skipped[kind["skip"]] = int(raster.skipped.get(kind["skip"], 0)) + 1
				continue
			if mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES if mesh is ArrayMesh else false:
				continue
			var arrays: Array = mesh.surface_get_arrays(surface)
			if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
				raster.empty_surfaces += 1
				continue
			raster.raw_triangles += ((arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if arrays[Mesh.ARRAY_INDEX] != null else (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3 * transforms.size()
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
			var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] as PackedInt32Array if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var has_uv: bool = uvs.size() == vertices.size() and kind.has("alpha")
			for xform: Transform3D in transforms:
				if kind.has("billboard"):
					_draw_billboard(raster, owner, xform, vertices, uvs, kind, height_at)
					continue
				var world: PackedVector3Array = xform * vertices
				var count: int = indices.size() if not indices.is_empty() else world.size()
				var t: int = 0
				while t + 2 < count:
					var ia: int = indices[t] if not indices.is_empty() else t
					var ib: int = indices[t + 1] if not indices.is_empty() else t + 1
					var ic: int = indices[t + 2] if not indices.is_empty() else t + 2
					t += 3
					_draw_triangle(raster, owner, world[ia], world[ib], world[ic], uvs[ia] if has_uv else Vector2.ZERO, uvs[ib] if has_uv else Vector2.ZERO,
						uvs[ic] if has_uv else Vector2.ZERO, kind if has_uv else {}, height_at)
	return raster


static func _seen_reason(reason: String) -> bool:
	if reason == "a person":
		return true
	for word: String in SEEN_WORDS:
		if reason == "named %s" % word:
			return true
	return false


static func _mark_soft(raster: Raster, box: AABB) -> void:
	if box.size.x > 60.0 or box.size.z > 60.0:
		return
	for cz: int in range(int(floorf(box.position.z / OPEN_STEP)), int(ceilf(box.end.z / OPEN_STEP)) + 1):
		for cx: int in range(int(floorf(box.position.x / OPEN_STEP)), int(ceilf(box.end.x / OPEN_STEP)) + 1):
			raster.soft[Vector2i(cx, cz)] = true


static func _draw_triangle(raster: Raster, owner: int, a: Vector3, b: Vector3, c: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, kind: Dictionary, height_at: Callable) -> void:
	var low: float = minf(a.y, minf(b.y, c.y))
	var high: float = maxf(a.y, maxf(b.y, c.y))
	var x_low: float = minf(a.x, minf(b.x, c.x))
	var z_low: float = minf(a.z, minf(b.z, c.z))
	var x_high: float = maxf(a.x, maxf(b.x, c.x))
	var z_high: float = maxf(a.z, maxf(b.z, c.z))
	if x_high - x_low < 6.0 and z_high - z_low < 6.0 and (x_high - x_low) * (z_high - z_low) > 0.02 and raster.bounds.has_point(Vector2(x_low, z_low)):
		var under: float = float(height_at.call((a + b + c) / 3.0))
		if low > under + 1.9 and low < under + 14.0:
			for cz: int in range(int(floorf(z_low / OPEN_STEP)), int(ceilf(z_high / OPEN_STEP)) + 1):
				for cx: int in range(int(floorf(x_low / OPEN_STEP)), int(ceilf(x_high / OPEN_STEP)) + 1):
					raster.cover[Vector2i(cx, cz)] = true
	if high - low < 0.02:
		return  # a flat face: a floor, a table top, a roof slab (their sides are drawn by their own faces)
	if not raster.bounds.intersects(Rect2(x_low, z_low, maxf(a.x, maxf(b.x, c.x)) - x_low + 0.001, maxf(a.z, maxf(b.z, c.z)) - z_low + 0.001)):
		return  # scenery beyond the land
	var mid: Vector3 = (a + b + c) / 3.0
	var ground_a: float = float(height_at.call(a))
	var ground_b: float = float(height_at.call(b))
	var ground_c: float = float(height_at.call(c))
	var ground_m: float = float(height_at.call(mid))
	var ground_low: float = minf(minf(ground_a, ground_b), minf(ground_c, ground_m))
	var ground_high: float = maxf(maxf(ground_a, ground_b), maxf(ground_c, ground_m))
	var from: float = maxf(low, ground_low + SEEN_LOW)
	var to: float = minf(high, ground_high + (SEEN_HIGH if kind.is_empty() else CARD_TOP))
	if from > to:
		return
	raster.triangles += 1
	var k: int = int(ceilf(from / SLICE))
	var k_end: int = int(floorf(to / SLICE))
	while k <= k_end:
		var y: float = float(k) * SLICE
		k += 1
		# where the plane y cuts the triangle's edges
		var points: Array[Vector3] = []
		var texes: Array[Vector2] = []
		_cut(a, b, ua, ub, y, points, texes)
		_cut(b, c, ub, uc, y, points, texes)
		_cut(c, a, uc, ua, y, points, texes)
		if points.size() < 2:
			continue
		var p: Vector3 = points[0]
		var q: Vector3 = points[1]
		var length: float = Vector2(q.x - p.x, q.z - p.z).length()
		var steps: int = maxi(1, int(ceilf(length / (CELL * 0.5))))
		for i: int in range(steps + 1):
			var f: float = float(i) / float(steps)
			if not kind.is_empty() and not _opaque(kind, texes[0].lerp(texes[1], f)):
				continue
			var x: float = lerpf(p.x, q.x, f)
			var z: float = lerpf(p.z, q.z, f)
			if raster.bounds.has_point(Vector2(x, z)):
				raster.mark(x, y, z, owner)


static func _cut(a: Vector3, b: Vector3, ua: Vector2, ub: Vector2, y: float, points: Array[Vector3], texes: Array[Vector2]) -> void:
	if (a.y < y) == (b.y < y):
		return
	var f: float = (y - a.y) / (b.y - a.y)
	points.append(a.lerp(b, f))
	texes.append(ua.lerp(ub, f))


## A card that turns to face the camera: at each slice it is as wide as its opaque pixels at that height, round its upright axis.
static func _draw_billboard(raster: Raster, owner: int, xform: Transform3D, vertices: PackedVector3Array, uvs: PackedVector2Array, kind: Dictionary, height_at: Callable) -> void:
	if vertices.is_empty():
		return
	var box: AABB = AABB(vertices[0], Vector3.ZERO)
	for vertex: Vector3 in vertices:
		box = box.expand(vertex)
	var scale: Vector3 = xform.basis.get_scale()
	var half_width: float = maxf(box.size.x, box.size.z) * 0.5 * maxf(scale.x, scale.z)
	var base: Vector3 = xform * Vector3(box.get_center().x, box.position.y, box.get_center().z)
	var height: float = box.size.y * scale.y
	if height < 0.05:
		return
	var ground: float = float(height_at.call(base))
	# which way the picture's v runs: the vertex at the top of the card has the top v
	var v_top: float = 0.0
	var v_bottom: float = 1.0
	if uvs.size() == vertices.size():
		for i: int in range(vertices.size()):
			if vertices[i].y >= box.end.y - 0.001:
				v_top = uvs[i].y
			if vertices[i].y <= box.position.y + 0.001:
				v_bottom = uvs[i].y
	raster.triangles += 1
	if height > 2.2 and raster.bounds.has_point(Vector2(base.x, base.z)):
		# a tall card (a tree): its crown shades the ground round the trunk
		var crown: int = int(ceilf(half_width * 0.8 / OPEN_STEP))
		for dz: int in range(-crown, crown + 1):
			for dx: int in range(-crown, crown + 1):
				if dx * dx + dz * dz <= crown * crown:
					raster.cover[Vector2i(int(roundf(base.x / OPEN_STEP)) + dx, int(roundf(base.z / OPEN_STEP)) + dz)] = true
	var k: int = int(ceilf(maxf(base.y, ground + SEEN_LOW) / SLICE))
	var k_end: int = int(floorf(minf(base.y + height, ground + CARD_TOP) / SLICE))
	while k <= k_end:
		var y: float = float(k) * SLICE
		k += 1
		var v: float = lerpf(v_bottom, v_top, (y - base.y) / height)
		var reach: float = 0.0
		if kind.has("alpha"):
			for i: int in range(33):
				var u: float = float(i) / 32.0
				if _opaque(kind, Vector2(u, v)):
					reach = maxf(reach, absf(u - 0.5) * 2.0 * half_width)
		else:
			reach = half_width
		if reach <= 0.0:
			continue
		# the game's camera always looks north, so a card that faces it stands along the x axis
		if not raster.bounds.has_point(Vector2(base.x, base.z)):
			continue
		var cells: int = int(ceilf(reach / (CELL * 0.5)))
		for dx: int in range(-cells, cells + 1):
			var u: float = 0.5 + float(dx) * CELL * 0.5 / (half_width * 2.0)
			if not kind.has("alpha") or _opaque(kind, Vector2(u, v)):
				raster.mark(base.x + float(dx) * CELL * 0.5, y, base.z, owner)


# ---- the two tests ----------------------------------------------------------------------------------------------------------------


## The findings of one built area: {"penetrations": [...], "invisible": [...], "stood": places tested, "raster": Raster}.
## Each finding: {"at": Vector3, "cells": int, "area": m2, "depth": m (penetrations: how far inside, at least), "what": the node drawn there}.
static func check(scene: Node, area: WalkableArea, start: Vector3) -> Dictionary:
	var height_at: Callable = func(at: Vector3) -> float: return area.height_at(at)
	var raster: Raster = rasterize(scene, height_at, area.map_bounds())
	return check_raster(raster, area, start)


static func check_raster(raster: Raster, area: WalkableArea, start: Vector3) -> Dictionary:
	var bounds: Rect2 = area.map_bounds()
	var can_stand: Callable = func(at: Vector3) -> bool: return area.is_walkable(at)
	# 1. every place the hero can reach
	var reached: Dictionary = WalkProbe.flood(can_stand, start, bounds, STEP)
	var body: Array[Vector3i] = disc(StorybookScale.BODY_RADIUS - TOLERANCE)
	var inside: Dictionary = {}  # cell -> depth
	for cell: Vector2i in reached.keys():
		var pos: Vector3 = Vector3(float(cell.x) * STEP, 0.0, float(cell.y) * STEP)
		var ground: float = area.height_at(pos)
		var distance: float = nearest(raster, pos, ground, BAND_LOW, BAND_HIGH, body)
		if distance < 1.0e8:
			inside[cell] = StorybookScale.BODY_RADIUS - distance
	# places reached only by walking through a penetration
	var clean: Dictionary = WalkProbe.flood(func(at: Vector3) -> bool:
		return area.is_walkable(at) and not inside.has(Vector2i(int(roundf(at.x / STEP)), int(roundf(at.z / STEP)))), start, bounds, STEP)
	var cut_off: Dictionary = {}
	for cell: Vector2i in reached.keys():
		if not clean.has(cell) and not inside.has(cell):
			cut_off[cell] = 0.0
	# a small pocket behind a penetration is the inside of a thing; a large one is the rest of the land beyond a pinched passage
	var behind: Dictionary = {}
	for pocket: Array in _clusters(cut_off):
		if pocket.size() <= MAX_POCKET_CELLS:
			for cell: Vector2i in pocket:
				behind[cell] = true
	var penetrations: Array[Dictionary] = []
	var merged: Dictionary = inside.duplicate()
	for cell: Vector2i in behind.keys():
		merged[cell] = 0.0
	for cluster: Array in _clusters(merged):
		var deepest: float = 0.0
		var sum: Vector2 = Vector2.ZERO
		var worst: Vector2i = cluster[0] as Vector2i
		var touching: int = 0
		var hidden: int = 0
		for cell: Vector2i in cluster:
			sum += Vector2(cell)
			if inside.has(cell):
				touching += 1
				if float(inside[cell]) > deepest:
					deepest = float(inside[cell])
					worst = cell
			else:
				hidden += 1
		if touching < MIN_PENETRATION_CELLS:
			continue
		var at: Vector3 = Vector3(float(worst.x) * STEP, 0.0, float(worst.y) * STEP)
		at.y = area.height_at(at)
		var centre: Vector2 = sum / float(cluster.size()) * STEP
		# what the hero is inside of: the nodes drawn nearest the places of this finding, most often first
		var tally: Dictionary = {}
		var stride: int = maxi(1, cluster.size() / 400)
		for index: int in range(0, cluster.size(), stride):
			var cell: Vector2i = cluster[index] as Vector2i
			if inside.has(cell):
				var name: String = _owner_near(raster, Vector3(float(cell.x) * STEP, 0.0, float(cell.y) * STEP))
				tally[name] = int(tally.get(name, 0)) + 1
		var names: Array = tally.keys()
		names.sort_custom(func(a: String, b: String) -> bool: return int(tally[a]) > int(tally[b]))
		penetrations.append({"at": at, "centre": centre, "cells": cluster.size(), "area": float(cluster.size()) * STEP * STEP, "depth": deepest, "behind": hidden,
			"what": " + ".join(PackedStringArray(names.slice(0, 3)))})
	# 2. open-looking ground the hero cannot stand on
	var explain: Array[Vector3i] = disc(EXPLAIN_REACH)
	var blocked: Dictionary = {}
	var columns: int = int(bounds.size.x / OPEN_STEP) + 1
	var rows: int = int(bounds.size.y / OPEN_STEP) + 1
	var edge: int = int(ceilf(EDGE_REACH / OPEN_STEP))
	var floor_cache: Dictionary = {}
	var soft_reach: int = int(ceilf(EXPLAIN_REACH / OPEN_STEP))
	var is_floor: Callable = func(cell: Vector2i) -> bool:
		if not floor_cache.has(cell):
			floor_cache[cell] = area.is_floor_at(Vector3(float(cell.x) * OPEN_STEP, 0.0, float(cell.y) * OPEN_STEP))
		return bool(floor_cache[cell])
	var x0: int = int(floorf(bounds.position.x / OPEN_STEP))
	var z0: int = int(floorf(bounds.position.y / OPEN_STEP))
	for row: int in range(rows):
		for column: int in range(columns):
			var cell: Vector2i = Vector2i(x0 + column, z0 + row)
			if not bool(is_floor.call(cell)):
				continue
			var pos: Vector3 = Vector3(float(cell.x) * OPEN_STEP, 0.0, float(cell.y) * OPEN_STEP)
			if area.is_walkable(pos):
				continue
			var near_edge: bool = false
			for side: Vector2i in [Vector2i(edge, 0), Vector2i(-edge, 0), Vector2i(0, edge), Vector2i(0, -edge), Vector2i(edge, edge), Vector2i(-edge, edge), Vector2i(edge, -edge), Vector2i(-edge, -edge)]:
				if not bool(is_floor.call(cell + side)):
					near_edge = true
					break
			if near_edge:
				continue
			var ground: float = area.height_at(pos)
			if nearest(raster, pos, ground, SEEN_LOW, SEEN_HIGH, explain) < 1.0e8:
				continue
			if raster.cover.has(cell):
				continue
			var soft_near: bool = false
			for dz: int in range(-soft_reach, soft_reach + 1):
				for dx: int in range(-soft_reach, soft_reach + 1):
					if raster.soft.has(cell + Vector2i(dx, dz)):
						soft_near = true
			if soft_near:
				continue
			blocked[cell] = 0.0
	var invisible: Array[Dictionary] = []
	for cluster: Array in _clusters(blocked):
		if cluster.size() < MIN_OPEN_CELLS:
			continue
		var sum: Vector2 = Vector2.ZERO
		for cell: Vector2i in cluster:
			sum += Vector2(cell)
		var centre: Vector2 = sum / float(cluster.size()) * OPEN_STEP
		# the place of the finding is the cluster's cell nearest its centre (the centre of a ring is not in it)
		var best: Vector2i = cluster[0] as Vector2i
		for cell: Vector2i in cluster:
			if (Vector2(cell) * OPEN_STEP).distance_squared_to(centre) < (Vector2(best) * OPEN_STEP).distance_squared_to(centre):
				best = cell
		var at: Vector3 = Vector3(float(best.x) * OPEN_STEP, 0.0, float(best.y) * OPEN_STEP)
		at.y = area.height_at(at)
		# only ground the hero could walk up to counts: a blocked patch nobody can reach is not a wall anybody meets
		if WalkProbe.gap(reached, at, 3.0 + sqrt(float(cluster.size())) * OPEN_STEP, STEP) > 2.0 + sqrt(float(cluster.size())) * OPEN_STEP * 0.6:
			continue
		invisible.append({"at": at, "centre": centre, "cells": cluster.size(), "area": float(cluster.size()) * OPEN_STEP * OPEN_STEP, "depth": 0.0, "behind": 0, "what": ""})
	penetrations.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["area"]) * (0.2 + float(a["depth"])) > float(b["area"]) * (0.2 + float(b["depth"])))
	invisible.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["area"]) > float(b["area"]))
	return {"penetrations": penetrations, "invisible": invisible, "stood": reached.size(), "raster": raster, "reached": reached, "inside": inside, "behind": behind, "blocked": blocked}


static func _owner_near(raster: Raster, at: Vector3) -> String:
	var cx: int = int(floorf(at.x / CELL))
	var cz: int = int(floorf(at.z / CELL))
	for offset: Vector3i in disc(StorybookScale.BODY_RADIUS):
		var name: String = raster.owner_name(cx + offset.x, cz + offset.y)
		if not name.is_empty():
			return name
	return ""


## Groups of neighbouring cells (8 ways): [[Vector2i, ...], ...].
static func _clusters(cells: Dictionary) -> Array[Array]:
	var result: Array[Array] = []
	var seen: Dictionary = {}
	for cell: Vector2i in cells.keys():
		if seen.has(cell):
			continue
		var cluster: Array = []
		var queue: Array[Vector2i] = [cell]
		seen[cell] = true
		while not queue.is_empty():
			var at: Vector2i = queue.pop_back()
			cluster.append(at)
			for dz: int in range(-1, 2):
				for dx: int in range(-1, 2):
					var next: Vector2i = at + Vector2i(dx, dz)
					if cells.has(next) and not seen.has(next):
						seen[next] = true
						queue.append(next)
		result.append(cluster)
	return result


# ---- floating slabs (Part A.1) ----------------------------------------------------------------------------------------------------


## Flat, untextured, single-colour slabs that hang in the air with nothing holding them (the Gainlands' legless chalkboard was one):
## a box or quad thinner than 0.2 m and at least 0.5 m across, plain colour with no picture, whose underside is more than 0.6 m
## above the ground, and which touches no other small mesh (a post, a frame, a wall). One line each.
static func floating_slabs(scene: Node, height_at: Callable) -> PackedStringArray:
	var boxes: Array[AABB] = []
	var nodes: Array[MeshInstance3D] = []
	for node: Node in scene.find_children("*", "MeshInstance3D", true, false):
		var instance: MeshInstance3D = node as MeshInstance3D
		if instance.mesh == null or not instance.is_visible_in_tree():
			continue
		var box: AABB = instance.global_transform * instance.mesh.get_aabb()
		nodes.append(instance)
		boxes.append(box)
	var found: PackedStringArray = []
	for i: int in range(nodes.size()):
		var instance: MeshInstance3D = nodes[i]
		if not (instance.mesh is BoxMesh or instance.mesh is QuadMesh or instance.mesh is PlaneMesh):
			continue
		var material: BaseMaterial3D = instance.get_active_material(0) as BaseMaterial3D
		if material == null or material.albedo_texture != null or material.emission_enabled or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			continue
		if not soft_reason(scene, instance).is_empty():
			continue
		var box: AABB = boxes[i]
		var sizes: Array[float] = [box.size.x, box.size.y, box.size.z]
		sizes.sort()
		if sizes[0] > 0.2 or sizes[1] < 0.5:
			continue
		var ground: float = float(height_at.call(box.get_center()))
		if box.position.y - ground < 0.6 or box.position.y - ground > 12.0:
			continue
		var grown: AABB = box.grow(0.08)
		var held: bool = false
		for j: int in range(nodes.size()):
			if j == i or boxes[j].size.length() > 40.0:
				continue
			if grown.intersects(boxes[j]):
				held = true
				break
		if not held:
			found.append("%s at (%.1f, %.1f, %.1f): a plain %s slab %.1f x %.1f m, %.1f m above the ground" % [str(scene.get_path_to(instance)), box.get_center().x, box.get_center().y,
				box.get_center().z, material.albedo_color.to_html(false), sizes[2], sizes[1], box.position.y - ground])
	return found


# ---- the run ----------------------------------------------------------------------------------------------------------------------


func run() -> void:
	Session.save_enabled = false
	SceneManager.show_loading_screens = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.flags[QuestDefinitions.LEGACY_FLAG] = true
	_baking = OS.get_environment("COLLISION_BAKE") == "1"
	SolidMask.enabled = not _baking and OS.get_environment("COLLISION_MASK") != "0"
	driver = UiDriver.new(get_tree())
	await driver.frames(5)
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var wanted: String = OS.get_environment("COLLISION_AREAS")
	if wanted.is_empty() or wanted.split(",").has("forest"):
		await _area("forest", "start")
	for zone_id: String in Gatekeepers.IDS:
		Session.set_flag(CorruptedNpcs.unlock_flag(zone_id))
	Session.set_flag(CapitalZone.FLAG_GATE_OPEN)
	Session.set_flag(CapitalZone.FLAG_INSIDE)
	Session.set_flag(CapitalZone.FLAG_HUB_KNOWN)
	for area: String in AREAS:
		if area != "forest" and (wanted.is_empty() or wanted.split(",").has(area)):
			await _area(area, "mid")
	if OS.get_environment("COLLISION_FREED") != "0":
		for zone_id: String in Gatekeepers.IDS:
			Session.complete_zone(zone_id)
		Session.set_flag(CapitalZone.FLAG_FREED)
		Session.set_flag(&"primm_defeated")
		for area: String in AREAS:
			if area != "forest" and (wanted.is_empty() or wanted.split(",").has(area)):
				await _area(area, "freed")
	if _baking:
		_finish_bakes()
		get_tree().quit(1 if _failed else 0)
		return
	var total_in: int = 0
	var total_open: int = 0
	var lines: PackedStringArray = []
	for finding: Dictionary in _all:
		if str(finding["kind"]) == "penetration":
			total_in += 1
		elif str(finding["kind"]) == "invisible":
			total_open += 1
		var at: Vector3 = finding["at"] as Vector3
		lines.append("| %s | %s | %s | (%.1f, %.1f) | %.2f | %.2f | %s |" % [finding["area_id"], finding["state"], finding["kind"], at.x, at.z, float(finding["area"]), float(finding["depth"]), str(finding["what"]).right(70)])
	var name: String = OS.get_environment("COLLISION_REPORT") if not OS.get_environment("COLLISION_REPORT").is_empty() else "report"
	var report: FileAccess = FileAccess.open(OUT_DIR + name + ".md", FileAccess.WRITE)
	if report != null:
		report.store_string("# Collision probe\n\nWhere the hero may stand against what draws (tools/collision_probe.gd)%s. A penetration: the hero's body more than %.2f m inside something at knee-to-shoulder height. An invisible wall: open-looking ground the hero may not stand on with nothing drawn within %.2f m.\n\n| Area | State | Places stood on | Meshes drawn | Penetrations | Invisible walls | Floating slabs |\n|---|---|---:|---:|---:|---:|---:|\n%s\n\n## Findings\n\n| Area | State | Kind | Where (x, z) | Size (m2) | Depth (m) | What |\n|---|---|---|---|---:|---:|---|\n%s\n" % [
			"" if SolidMask.enabled else ", WITHOUT the baked masks (the builders' own collision only)", TOLERANCE, EXPLAIN_REACH, "\n".join(_rows), "\n".join(lines)])
		report.close()
	var json: FileAccess = FileAccess.open(OUT_DIR + name + ".json", FileAccess.WRITE)
	if json != null:
		var plain: Array = []
		for finding: Dictionary in _all:
			var at: Vector3 = finding["at"] as Vector3
			plain.append({"area": finding["area_id"], "state": finding["state"], "kind": finding["kind"], "x": snappedf(at.x, 0.01), "y": snappedf(at.y, 0.01), "z": snappedf(at.z, 0.01), "m2": snappedf(float(finding["area"]), 0.01),
				"depth": snappedf(float(finding["depth"]), 0.01), "behind": finding["behind"], "what": finding["what"]})
		json.store_string(JSON.stringify(plain, "\t"))
		json.close()
	var ok: bool = total_in == 0 and total_open == 0 and not _failed
	print("%s: %s - %d area states, %d penetrations, %d invisible walls%s" % [TAG, "OK" if ok else "FAILED", _rows.size(), total_in, total_open, "" if SolidMask.enabled else " (masks off)"])
	get_tree().quit(0 if ok else 1)


func _area(area_id: String, state: String) -> void:
	var previous: Node = get_tree().current_scene
	match area_id:
		"forest":
			SceneManager.go_to_start_area()
		"town":
			SceneManager.go_to_town()
		_:
			Session.enter_zone(area_id)
	var scene: Node = await _wait_for_world(previous)
	if scene == null:
		_failed = true
		print("%s: FAIL  %s (%s): the scene did not load" % [TAG, area_id, state])
		return
	await driver.seconds(3.0)
	var walkable: WalkableArea = area_of(scene)
	if walkable == null:
		_failed = true
		print("%s: FAIL  %s (%s): no walkable area" % [TAG, area_id, state])
		return
	var started: int = Time.get_ticks_msec()
	var start: Vector3 = (scene.get("player") as Node3D).global_position
	if _baking:
		var drawn: Raster = rasterize(scene, func(at: Vector3) -> float: return walkable.height_at(at), walkable.map_bounds())
		_bake_state(area_id, state, walkable, start, drawn)
		print("%s: baked %s (%s) in %d s" % [TAG, area_id, state, (Time.get_ticks_msec() - started) / 1000])
		return
	var result: Dictionary = check(scene, walkable, start)
	var raster: Raster = result["raster"] as Raster
	# Dec 30 (Part C1): named places the hero may never stand (under a roof, inside a house)
	for spot: Array in NO_STANDING.get(area_id, []) as Array:
		var at: Vector3 = spot[1] as Vector3
		if walkable.is_walkable(Vector3(at.x, walkable.height_at(at), at.z)):
			(result["penetrations"] as Array).append({"at": at, "area": 0.01, "depth": 1.0, "behind": 0, "what": "named place the hero must not stand on: %s" % spot[0]})
	var slabs: PackedStringArray = floating_slabs(scene, func(at: Vector3) -> float: return walkable.height_at(at))
	var penetrations: Array = result["penetrations"] as Array
	var invisible: Array = result["invisible"] as Array
	_rows.append("| %s | %s | %d | %d | %d | %d | %d |" % [area_id, state, int(result["stood"]), raster.meshes, penetrations.size(), invisible.size(), slabs.size()])
	print("%s: %s  %s (%s): %d places stood on, %d meshes (%d triangles) drawn, %d penetrations, %d invisible walls, %d floating slabs, %d s" % [TAG, "ok   " if penetrations.is_empty() and invisible.is_empty() else "FAIL ",
		area_id, state, int(result["stood"]), raster.meshes, raster.triangles, penetrations.size(), invisible.size(), slabs.size(), (Time.get_ticks_msec() - started) / 1000])
	if OS.get_environment("COLLISION_MAPS") != "0":
		plan(result, walkable, 2).save_png(ProjectSettings.globalize_path(OUT_DIR + "plan_%s_%s%s.png" % [area_id, state, "" if SolidMask.enabled else "_nomask"]))
	var classes: Dictionary = {}
	for finding: Dictionary in penetrations:
		var first: String = str(finding["what"]).split(" + ")[0]
		var short: String = ""
		for part: String in first.split("/"):
			var word: String = part.rstrip("0123456789")
			if not word.begins_with("@") and not word.is_empty():
				short = (short + "/" + word).trim_prefix("/")
		if short.is_empty():
			short = first.get_slice("/", 0) + "/..."
		classes[short] = int(classes.get(short, 0)) + 1
	var class_names: Array = classes.keys()
	class_names.sort_custom(func(a: String, b: String) -> bool: return int(classes[a]) > int(classes[b]))
	for name: String in class_names:
		print("%s:   class %s x%d" % [TAG, name, int(classes[name])])
	if OS.get_environment("COLLISION_DUMP") == "1":
		print("%s:   not solid: %s" % [TAG, str(raster.skipped)])
		print("%s:   %d triangles in all, %d surfaces with no data, %d cells marked" % [TAG, raster.raw_triangles, raster.empty_surfaces, raster.marks.size()])
		var order: Array = raster.owner_marks.keys()
		order.sort_custom(func(a: int, b: int) -> bool: return int(raster.owner_marks[a]) > int(raster.owner_marks[b]))
		for owner: int in order.slice(0, 25):
			print("%s:   drew %d: %s" % [TAG, int(raster.owner_marks[owner]), raster.names[owner]])
	for slab: String in slabs:
		print("%s:   slab  %s: %s" % [TAG, area_id, slab])
		_all.append({"area_id": area_id, "state": state, "kind": "floating slab", "at": Vector3.ZERO, "area": 0.0, "depth": 0.0, "behind": 0, "what": slab})
	for finding: Dictionary in penetrations:
		finding["area_id"] = area_id
		finding["state"] = state
		finding["kind"] = "penetration"
		_all.append(finding)
		var at: Vector3 = finding["at"] as Vector3
		print("%s:   in    %s (%.1f, %.1f): %.2f m2, %.2f m deep, %d places behind it; %s" % [TAG, area_id, at.x, at.z, float(finding["area"]), float(finding["depth"]), int(finding["behind"]), str(finding["what"]).right(90)])
	for finding: Dictionary in invisible:
		finding["area_id"] = area_id
		finding["state"] = state
		finding["kind"] = "invisible"
		_all.append(finding)
		var at: Vector3 = finding["at"] as Vector3
		print("%s:   open  %s (%.1f, %.1f): %.2f m2 of open-looking ground the hero cannot stand on" % [TAG, area_id, at.x, at.z, float(finding["area"])])


# ---- the bake (SolidMask) ---------------------------------------------------------------------------------------------------------


## How near (metres) something drawn may come to the hero's centre: nearer cells are blocked by the mask (the skin).
const MASK_REACH: float = 0.28
## A mask only grows round a penetration: cells within this of a place the probe would report.
const MASK_SPREAD: float = 0.45
## No mask within this of ground that is walkable in one state of the game and not in another (a gate, a barricade, a door).
const STATE_MARGIN: float = 0.6
## Hero centres nearer than this (mm) to something solid are inside it: a way that needs them is not a way.
const HARD_REACH: int = 100
## The smallest cut-off piece of ground worth opening the mask for (cells of 10 cm: a quarter of a square metre).
const POCKET_CELLS: int = 25
## A pocket larger than this (10 cm cells: 40 m2) cut off by the mask is a passage it closed: the mask is opened there.
const PINCH_CELLS: int = 4000

var _baking: bool = false
var _bakes: Dictionary = {}


## One state of one area for the bake: which cells of the mask's grid the hero can reach, and which of them the geometry should block.
func _bake_state(area_id: String, state: String, area: WalkableArea, start: Vector3, raster: Raster) -> void:
	if not _bakes.has(area_id):
		var bounds: Rect2 = area.map_bounds().grow(1.0)
		bounds.position = (bounds.position / CELL).floor() * CELL
		_bakes[area_id] = {"grid": SolidMask.empty(bounds), "states": []}
	var entry: Dictionary = _bakes[area_id] as Dictionary
	var grid: SolidMask = entry["grid"] as SolidMask
	var w: int = grid.width
	var h: int = grid.height
	var reach: PackedByteArray = PackedByteArray()
	reach.resize(w * h)
	var first: Vector2i = grid.cell_of(start.x, start.z)
	var first_centre: Vector2 = grid.cell_centre(first)
	if not area.is_walkable(Vector3(first_centre.x, 0.0, first_centre.y)):
		for ring: int in range(1, 12):
			for dz: int in range(-ring, ring + 1):
				for dx: int in range(-ring, ring + 1):
					var centre: Vector2 = grid.cell_centre(first + Vector2i(dx, dz))
					if reach[first.y * w + first.x] == 0 and area.is_walkable(Vector3(centre.x, 0.0, centre.y)):
						first += Vector2i(dx, dz)
						reach[first.y * w + first.x] = 1
			if reach[first.y * w + first.x] == 1:
				break
	var start_index: int = first.y * w + first.x
	reach[start_index] = 1
	var seen: PackedByteArray = PackedByteArray()
	seen.resize(w * h)
	seen[start_index] = 1
	var stack: PackedInt32Array = PackedInt32Array([start_index])
	var origin: Vector2 = grid.origin + Vector2(0.5, 0.5) * CELL
	while not stack.is_empty():
		var index: int = stack[stack.size() - 1]
		stack.resize(stack.size() - 1)
		var cx: int = index % w
		var cz: int = index / w
		for side: int in range(4):
			var nx: int = cx + (1 if side == 0 else (-1 if side == 1 else 0))
			var nz: int = cz + (1 if side == 2 else (-1 if side == 3 else 0))
			if nx < 0 or nz < 0 or nx >= w or nz >= h:
				continue
			var next: int = nz * w + nx
			if seen[next] == 1:
				continue
			seen[next] = 1
			if area.is_walkable(Vector3(origin.x + float(nx) * CELL, 0.0, origin.y + float(nz) * CELL)):
				reach[next] = 1
				stack.append(next)
	# what the geometry should block: 2 = the probe would report it (nearer than the tolerance), 1 = inside the skin
	var level: PackedByteArray = PackedByteArray()
	level.resize(w * h)
	var skin: Array[Vector3i] = disc(MASK_REACH)
	var limit: int = int((StorybookScale.BODY_RADIUS - TOLERANCE) * 1000.0)
	var ox: int = int(roundf(grid.origin.x / CELL))
	var oz: int = int(roundf(grid.origin.y / CELL))
	var reported: PackedInt32Array = PackedInt32Array()
	for key: int in raster.owners.keys():
		var rx: int = (key & 0xFFFF) - 32768
		var rz: int = ((key >> 16) & 0xFFFF) - 32768
		for offset: Vector3i in skin:
			var gx: int = rx + offset.x - ox
			var gz: int = rz + offset.y - oz
			if gx < 0 or gz < 0 or gx >= w or gz >= h:
				continue
			var index: int = gz * w + gx
			var wanted: int = 3 if offset.z <= HARD_REACH else (2 if offset.z <= limit else 1)
			if reach[index] == 0 or level[index] >= wanted:
				continue
			var ground: float = area.height_at(Vector3(origin.x + float(gx) * CELL, 0.0, origin.y + float(gz) * CELL))
			if raster.has(rx, rz, ground + BAND_LOW, ground + BAND_HIGH):
				if wanted >= 2 and level[index] < 2:
					reported.append(index)
				level[index] = wanted
	# the ground the hero reaches without his centre crossing anything solid (level 3): every gap he can squeeze through counts.
	# What the mask may never cut off (`_open_pinches`); the inside of a rock or a house, reached only through its wall, is not in it.
	var legit: PackedByteArray = PackedByteArray()
	legit.resize(w * h)
	if level[start_index] < 3:
		legit[start_index] = 1
		var open: PackedInt32Array = PackedInt32Array([start_index])
		while not open.is_empty():
			var index: int = open[open.size() - 1]
			open.resize(open.size() - 1)
			for side: int in [1, -1, w, -w]:
				var next: int = index + side
				if next < 0 or next >= w * h or (absi(side) == 1 and next / w != index / w):
					continue
				if legit[next] == 0 and reach[next] == 1 and level[next] < 3:
					legit[next] = 1
					open.append(next)
	var wanted_mask: PackedByteArray = PackedByteArray()
	wanted_mask.resize(w * h)
	var spread: Array[Vector3i] = disc(MASK_SPREAD)
	for index: int in reported:
		var cx: int = index % w
		var cz: int = index / w
		for offset: Vector3i in spread:
			var gx: int = cx + offset.x
			var gz: int = cz + offset.y
			if gx < 0 or gz < 0 or gx >= w or gz >= h:
				continue
			if level[gz * w + gx] >= 1:
				wanted_mask[gz * w + gx] = 1
	# ramps and steps stay walkable: no mask on the layout's own stairs and ramps (a stair's steps rise above the walk line and would
	# count as a wall across it; the Verdant Dump's central stairs were left a sliver wide). Uneven ground elsewhere keeps its mask.
	var sloped: int = 0
	for index: int in range(w * h):
		if wanted_mask[index] == 0:
			continue
		if area.on_sloped_way(Vector3(origin.x + float(index % w) * CELL, 0.0, origin.y + float(index / w) * CELL)):
			wanted_mask[index] = 0
			sloped += 1
	(entry["states"] as Array).append({"state": state, "reach": reach, "legit": legit, "mask": wanted_mask, "start": start_index, "reported": reported.size()})


func _finish_bakes() -> void:
	DirAccess.make_dir_recursive_absolute(SolidMask.DIR)
	var lines: PackedStringArray = []
	for area_id: String in _bakes.keys():
		var entry: Dictionary = _bakes[area_id] as Dictionary
		var grid: SolidMask = entry["grid"] as SolidMask
		var states: Array = entry["states"] as Array
		var w: int = grid.width
		var h: int = grid.height
		var mask: PackedByteArray = (states[0] as Dictionary)["mask"] as PackedByteArray
		mask = mask.duplicate()
		var dropped_state: int = 0
		for i: int in range(1, states.size()):
			var other: PackedByteArray = (states[i] as Dictionary)["mask"] as PackedByteArray
			for index: int in range(w * h):
				if mask[index] == 0:
					continue
				if other[index] == 0:
					# the town has no layer per state: what is solid in one state where the other state's hero cannot come at all
					# (the strip behind the north row of shops) blocks in both - it can only matter in the state that reaches it
					if area_id == "town" and ((states[i] as Dictionary)["reach"] as PackedByteArray)[index] == 0:
						continue
					mask[index] = 0
					dropped_state += 1
					continue
				# solid, and reported, in both states: it blocks in both (what stands in one state only goes to that state's layer
				# below, and there never beside ground whose walkability differs between the states)
		if area_id == "town" and states.size() == 2:
			var first_reach: PackedByteArray = (states[0] as Dictionary)["reach"] as PackedByteArray
			var second: PackedByteArray = (states[1] as Dictionary)["mask"] as PackedByteArray
			for index: int in range(w * h):
				if second[index] == 1 and first_reach[index] == 0:
					mask[index] = 1
		var opened: Array = []
		for state: Dictionary in states:
			opened.append_array(_open_pinches(grid, state["legit"] as PackedByteArray, mask, int(state["start"])))
		var result: SolidMask = SolidMask.empty(Rect2(grid.origin, Vector2.ZERO))
		result.origin = grid.origin
		result.width = w
		result.height = h
		result.bits.resize((w * h + 7) / 8)
		var cells: int = 0
		for index: int in range(w * h):
			if mask[index] == 1:
				result.bits[index >> 3] = result.bits[index >> 3] | (1 << (index & 7))
				cells += 1
		# what stands there in one state only (not for the town, whose obstacles go one zone at a time): never near ground whose
		# walkability differs between the states, and never where it would close a passage
		var extra_cells: int = 0
		if states.size() == 2 and area_id != "town":
			var reach_a: PackedByteArray = (states[0] as Dictionary)["reach"] as PackedByteArray
			var reach_b: PackedByteArray = (states[1] as Dictionary)["reach"] as PackedByteArray
			var margin: Array[Vector3i] = disc(STATE_MARGIN)
			for which: int in range(2):
				var own: PackedByteArray = ((states[which] as Dictionary)["mask"] as PackedByteArray).duplicate()
				for index: int in range(w * h):
					if own[index] == 0:
						continue
					var cx: int = index % w
					var cz: int = index / w
					for offset: Vector3i in margin:
						var gx: int = cx + offset.x
						var gz: int = cz + offset.y
						if gx < 0 or gz < 0 or gx >= w or gz >= h:
							continue
						if reach_a[gz * w + gx] != reach_b[gz * w + gx]:
							own[index] = 0
							break
				for index: int in range(w * h):
					if mask[index] == 1:
						own[index] = 1
				opened.append_array(_open_pinches(grid, (states[which] as Dictionary)["legit"] as PackedByteArray, own, int((states[which] as Dictionary)["start"])))
				var layer: PackedByteArray = PackedByteArray()
				layer.resize((w * h + 7) / 8)
				for index: int in range(w * h):
					if own[index] == 1 and mask[index] == 0:
						layer[index >> 3] = layer[index >> 3] | (1 << (index & 7))
						extra_cells += 1
				if which == 0:
					result.bits_before = layer
				else:
					result.bits_freed = layer
		var reported: Array = []
		for state: Dictionary in states:
			reported.append("%s: %d" % [state["state"], int(state["reported"])])
		result.info = {"cells": cells, "state_cells": extra_cells, "opened": opened, "states": reported, "date": Time.get_date_string_from_system()}
		var error: Error = ResourceSaver.save(result, "%s%s.res" % [SolidMask.DIR, area_id], ResourceSaver.FLAG_COMPRESS)
		if error != OK:
			_failed = true
		var line: String = "%s: %d cells blocked (%.0f m2) and %d more in one state only, cells the probe would report %s, %d cells left out as state-dependent, %d passages kept open%s" % [area_id, cells, float(cells) * CELL * CELL, extra_cells,
			", ".join(PackedStringArray(reported)), dropped_state, opened.size(), "" if error == OK else " - SAVE FAILED"]
		print("%s: bake  %s" % [TAG, line])
		lines.append("- " + line)
		for place: Variant in opened:
			print("%s:   kept open at (%.1f, %.1f)" % [TAG, (place as Vector2).x, (place as Vector2).y])
			lines.append("  - kept open at (%.1f, %.1f): the passage there is narrower than the hero's body between what draws" % [(place as Vector2).x, (place as Vector2).y])
	var report: FileAccess = FileAccess.open(OUT_DIR + "bake.md", FileAccess.WRITE)
	if report != null:
		report.store_string("# Collision bake\n\nThe solid masks in data/collision (tools/collision_probe.gd, COLLISION_BAKE=1).\n\n%s\n" % "\n".join(lines))
		report.close()
	SolidMask.reload()
	print("%s: bake %s - %d areas" % [TAG, "FAILED" if _failed else "OK", _bakes.size()])


## Opens the mask wherever it cuts a large part of the reachable ground off: [Vector2 world place, ...] of the openings made.
static func _open_pinches(grid: SolidMask, legit: PackedByteArray, mask: PackedByteArray, start: int) -> Array:
	var w: int = grid.width
	var h: int = grid.height
	var opened: Array = []
	var sides: Array[int] = [1, -1, w, -w]
	var corridor: Array[Vector3i] = disc(0.2)
	# the start is never masked
	for offset: Vector3i in disc(0.3):
		var gx: int = start % w + offset.x
		var gz: int = start / w + offset.y
		if gx >= 0 and gz >= 0 and gx < w and gz < h:
			mask[gz * w + gx] = 0
	for attempt: int in range(12):
		# the ground still reached with the mask on
		var clean: PackedByteArray = PackedByteArray()
		clean.resize(w * h)
		clean[start] = 1
		var stack: PackedInt32Array = PackedInt32Array([start])
		while not stack.is_empty():
			var index: int = stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			for side: int in sides:
				var next: int = index + side
				if next < 0 or next >= w * h or (absi(side) == 1 and next / w != index / w):
					continue
				if clean[next] == 0 and legit[next] == 1 and mask[next] == 0:
					clean[next] = 1
					stack.append(next)
		# the ways through the mask from there, along ground the hero could always walk (never through anything solid)
		var parent: PackedInt32Array = PackedInt32Array()
		parent.resize(w * h)
		parent.fill(-2)
		var queue: PackedInt32Array = PackedInt32Array()
		for index: int in range(w * h):
			if mask[index] == 0 or legit[index] == 0:
				continue
			for side: int in sides:
				var next: int = index + side
				if next >= 0 and next < w * h and clean[next] == 1 and parent[index] == -2:
					parent[index] = -1
					queue.append(index)
		var head: int = 0
		while head < queue.size():
			var at: int = queue[head]
			head += 1
			for side: int in sides:
				var next: int = at + side
				if next < 0 or next >= w * h or (absi(side) == 1 and next / w != at / w):
					continue
				if mask[next] == 1 and legit[next] == 1 and parent[next] == -2:
					parent[next] = at
					queue.append(next)
		# every piece of that ground the mask cut off: open the shortest way to it
		var pocket: PackedByteArray = PackedByteArray()
		pocket.resize(w * h)
		var found_any: bool = false
		for index: int in range(w * h):
			if legit[index] == 0 or mask[index] == 1 or clean[index] == 1 or pocket[index] != 0:
				continue
			var cluster: PackedInt32Array = PackedInt32Array([index])
			pocket[index] = 1
			var entry: int = -1
			var at_head: int = 0
			while at_head < cluster.size():
				var at: int = cluster[at_head]
				at_head += 1
				for side: int in sides:
					var next: int = at + side
					if next < 0 or next >= w * h or (absi(side) == 1 and next / w != at / w):
						continue
					if entry < 0 and mask[next] == 1 and parent[next] != -2:
						entry = next
					if pocket[next] == 0 and legit[next] == 1 and mask[next] == 0 and clean[next] == 0:
						pocket[next] = 1
						cluster.append(next)
			if cluster.size() < POCKET_CELLS or entry < 0:
				continue
			found_any = true
			var middle: int = entry
			var at: int = entry
			while at >= 0:
				for offset: Vector3i in corridor:
					var gx: int = at % w + offset.x
					var gz: int = at / w + offset.y
					if gx >= 0 and gz >= 0 and gx < w and gz < h:
						mask[gz * w + gx] = 0
				at = parent[at]
			opened.append(grid.cell_centre(Vector2i(middle % w, middle / w)))
		if not found_any:
			break
	return opened


## A plan of one area, 1 pixel = STEP: ground the hero can reach (pale), other floor (grey), what draws at body height (black),
## penetrations (red, the places behind them orange) and invisible walls (blue). For reading the findings; `scale` enlarges it.
static func plan(result: Dictionary, area: WalkableArea, pixel: int = 1) -> Image:
	var bounds: Rect2 = area.map_bounds().grow(1.0)
	var raster: Raster = result["raster"] as Raster
	var width: int = int(bounds.size.x / STEP) + 1
	var height: int = int(bounds.size.y / STEP) + 1
	var image: Image = Image.create(width, height, false, Image.FORMAT_RGB8)
	var x0: int = int(floorf(bounds.position.x / STEP))
	var z0: int = int(floorf(bounds.position.y / STEP))
	var reached: Dictionary = result["reached"] as Dictionary
	var inside: Dictionary = result["inside"] as Dictionary
	var behind: Dictionary = result["behind"] as Dictionary
	var blocked: Dictionary = result["blocked"] as Dictionary
	for row: int in range(height):
		for column: int in range(width):
			var cell: Vector2i = Vector2i(x0 + column, z0 + row)
			var pos: Vector3 = Vector3(float(cell.x) * STEP, 0.0, float(cell.y) * STEP)
			var color: Color = Color(0.16, 0.2, 0.3)
			if reached.has(cell):
				color = Color(0.86, 0.9, 0.8)
			elif area.is_floor_at(pos):
				color = Color(0.55, 0.57, 0.55)
			var ground: float = area.height_at(pos)
			var cx: int = int(floorf(pos.x / CELL))
			var cz: int = int(floorf(pos.z / CELL))
			if raster.has(cx, cz, ground + BAND_LOW, ground + BAND_HIGH) or raster.has(cx + 1, cz, ground + BAND_LOW, ground + BAND_HIGH) or raster.has(cx, cz + 1, ground + BAND_LOW, ground + BAND_HIGH):
				color = Color(0.05, 0.05, 0.05)
			if inside.has(cell):
				color = Color(1.0, 0.1, 0.1) if color.r > 0.1 else Color(0.6, 0.0, 0.0)
			elif behind.has(cell):
				color = Color(1.0, 0.6, 0.1)
			var open: Vector2i = Vector2i(int(roundf(pos.x / OPEN_STEP)), int(roundf(pos.z / OPEN_STEP)))
			if blocked.has(open):
				color = Color(0.2, 0.4, 1.0)
			image.set_pixel(column, row, color)
	if pixel > 1:
		image.resize(width * pixel, height * pixel, Image.INTERPOLATE_NEAREST)
	return image


## The walkable area of a world scene (the object the player's controller asks).
static func area_of(scene: Node) -> WalkableArea:
	var player: TownPlayer = scene.get("player") as TownPlayer
	if player != null and player.town != null:
		return player.town
	for property: String in ["builder", "town", "area"]:
		var value: Variant = scene.get(property)
		if value is WalkableArea:
			return value as WalkableArea
	return null


func _wait_for_world(previous: Node) -> Node:
	var started: int = Time.get_ticks_msec()
	await driver.frames(10)
	while Time.get_ticks_msec() - started < 90000:
		var scene: Node = get_tree().current_scene
		if scene != null and scene != previous and not SceneManager.busy and scene.get("player") != null:
			return scene
		await driver.frames(5)
	return null
