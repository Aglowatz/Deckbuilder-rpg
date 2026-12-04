class_name IconSign
extends RefCounted
## G-03 (Art Bible): no readable text in the world. A sign board, poster or prop front carries one pictogram from the icon set; the old words are read by
## using the sign (the zone scenes add a hidden "sign" spot that shows them as a dialogue). Shared by every hub builder.

const NODE_NAME: String = "SignIcon"
const FALLBACK: String = "ICON-MAP-QUEST"


## Dec 4 (Part D1, the owner): an arrow sign stays only if it points accurately toward a real place. `ARROW_ICON` is the one
## pictogram with an arrow (a signpost pointing right). `aim` turns a sign picture that shows it toward `target`: mirrored when the
## place lies to the picture's left, and swapped for `NO_ARROW_ICON` (a map) when the place lies in front of the board or behind it,
## where no left-or-right arrow can point. A sign with no place to point to takes the map too (`no_arrow`).
const ARROW_ICON: String = "ICON-MAP-EXIT"
const NO_ARROW_ICON: String = "ICON-UI-MAP"
const META_ARROW: StringName = &"arrow"
const ARROW_RIGHT: String = "right"
const ARROW_LEFT: String = "left"
const ARROW_NONE: String = "none"
## How far off the board's own left-right line the place may lie (the cosine of the angle): within about 55 degrees.
const ARROW_MIN_COS: float = 0.57


## True when `picture` shows the arrow pictogram (aimed or not).
static func shows_arrow(picture: MeshInstance3D) -> bool:
	return picture != null and str(picture.get_meta(&"icon_id", "")) == ARROW_ICON and str(picture.get_meta(META_ARROW, "")) != ARROW_NONE


## The arrow of `picture` as it must be to point from `from` to `target`: ARROW_RIGHT, ARROW_LEFT, or ARROW_NONE when a left-or-right
## arrow on this board cannot point there. `right` is the picture's own right-hand direction in the world (its basis x).
static func arrow_toward(right: Vector3, from: Vector3, target: Vector3) -> String:
	var across: Vector3 = Vector3(right.x, 0.0, right.z)
	var to: Vector3 = Vector3(target.x - from.x, 0.0, target.z - from.z)
	if across.length() < 0.001 or to.length() < 0.5:
		return ARROW_NONE
	var cosine: float = across.normalized().dot(to.normalized())
	if absf(cosine) < ARROW_MIN_COS:
		return ARROW_NONE
	return ARROW_RIGHT if cosine > 0.0 else ARROW_LEFT


## Aims the arrow sign `picture` (in the tree) at `target` and returns what it shows now (see above).
static func aim(picture: MeshInstance3D, target: Vector3) -> String:
	var verdict: String = arrow_toward(picture.global_transform.basis.x, picture.global_position, target)
	if verdict == ARROW_NONE:
		return no_arrow(picture)
	var material: StandardMaterial3D = picture.material_override as StandardMaterial3D
	if material != null:
		# the pictogram points right as drawn: mirrored for a place to the left
		material.uv1_scale = Vector3(-1.0 if verdict == ARROW_LEFT else 1.0, 1.0, 1.0)
		material.uv1_offset = Vector3(1.0 if verdict == ARROW_LEFT else 0.0, 0.0, 0.0)
	picture.set_meta(META_ARROW, verdict)
	picture.set_meta(&"arrow_target", target)
	return verdict


## Swaps an arrow sign's picture for the map pictogram: the sign still marks the way out, with no arrow that points wrong.
static func no_arrow(picture: MeshInstance3D) -> String:
	var material: StandardMaterial3D = picture.material_override as StandardMaterial3D
	if material != null:
		# a board with its own art for "no arrow" (the D.N.A.'s brass plaques) takes that; the others take the map pictogram
		var own: Texture2D = picture.get_meta(&"no_arrow_texture") as Texture2D if picture.has_meta(&"no_arrow_texture") else null
		material.albedo_texture = own if own != null else IconArt.texture(resolve(NO_ARROW_ICON), 128.0)
		material.uv1_scale = Vector3.ONE
		material.uv1_offset = Vector3.ZERO
	picture.set_meta(META_ARROW, ARROW_NONE)
	return ARROW_NONE


## An unshaded icon quad facing +z (no toon conversion, no shadow), named `SignIcon`.
static func picture(size: Vector2, icon_id: String, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = NODE_NAME
	var quad: QuadMesh = QuadMesh.new()
	quad.size = size
	node.mesh = quad
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = IconArt.texture(resolve(icon_id), 128.0)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.set_meta(StyleToon.META_NO_TOON, true)
	node.material_override = material
	node.set_meta(StyleToon.META_NO_TOON, true)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = pos
	node.set_meta(&"icon_id", resolve(icon_id))  # Dec 4: what the board shows (the arrow audit reads it)
	return node


## Adds a pictogram to `parent` (helper for prop fronts that used to carry a Label3D).
static func attach(parent: Node3D, icon_id: String, pos: Vector3, size: float) -> MeshInstance3D:
	var node: MeshInstance3D = picture(Vector2(size, size), icon_id, pos)
	parent.add_child(node)
	return node


## The icon a sign key shows: the zone's own map first, then `FALLBACK`. Unknown icon ids fall back too.
static func icon_for(key: String, icons: Dictionary) -> String:
	return resolve(str(icons.get(key, FALLBACK)))


static func resolve(icon_id: String) -> String:
	return icon_id if IconArt.has(icon_id) else FALLBACK


## The board size the old sign styles get now that they hold one square picture instead of lines of text.
static func board_size(style: String, size: float) -> Vector2:
	match style:
		"memo":
			return Vector2(1.0, 1.0)
		"poster":
			return Vector2(1.7, 1.9)
		"menu":
			return Vector2(1.6, 1.6)
	return Vector2(1.5, 1.5) * size
