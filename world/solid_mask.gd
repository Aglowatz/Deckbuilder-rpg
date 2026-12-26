class_name SolidMask
extends Resource
## Dec 26 (Part B): where the hero's centre may not stand because something that draws is in the way: one bit per 10 cm of an area,
## baked from the geometry by the collision probe (`bash tools/run_collision_bake.sh`, tools/collision_probe.gd) and kept in
## `data/collision/<area>.res`. Every walkable area asks it first (`WalkableArea.masked`), so the hero stops a body's width short of
## what is drawn, even where a builder's own obstacle circle is smaller than its mesh (the eaves of a house, the corner of a cliff, a
## tree's trunk). A mask only ever adds; it holds nothing where the hero already could not stand, nothing that is drawn in only one
## state of the game (before or after a zone is freed) and nothing that would close a passage.
## After moving or adding solid things run the bake again; the nightly collision probe fails when the mask is out of date.

const DIR: String = "res://data/collision/"
const CELL: float = 0.1

## The world x, z of the corner of cell (0, 0); the size in cells; the bits, row by row.
@export var origin: Vector2 = Vector2.ZERO
@export var width: int = 0
@export var height: int = 0
@export var bits: PackedByteArray = PackedByteArray()
## What only stands there before the area is freed, and only after (the corruption's clutter, the celebration's stalls): added to `bits`
## by `blocks(pos, freed)`. Empty when the area looks the same in both states.
@export var bits_before: PackedByteArray = PackedByteArray()
@export var bits_freed: PackedByteArray = PackedByteArray()
## What the bake saw, for the report and the tests: {"cells": blocked cells, "date": ..., "findings": ...}.
@export var info: Dictionary = {}

## Off while the probe measures an area as its builder made it (the bake, and tests of the bare builders).
static var enabled: bool = true
static var _cache: Dictionary = {}


## The mask of `area_id` ("town", "forest", "beefcake", "necrocrat", "gourmand", "refusemancer", "final"), or null when none is baked.
static func for_area(area_id: String) -> SolidMask:
	if not _cache.has(area_id):
		var path: String = "%s%s.res" % [DIR, area_id]
		_cache[area_id] = load(path) as SolidMask if ResourceLoader.exists(path) else null
	return _cache[area_id] as SolidMask


## Forgets the loaded masks (after a bake).
static func reload() -> void:
	_cache.clear()


static func empty(bounds: Rect2) -> SolidMask:
	var mask: SolidMask = SolidMask.new()
	mask.origin = bounds.position
	mask.width = int(ceilf(bounds.size.x / CELL)) + 1
	mask.height = int(ceilf(bounds.size.y / CELL)) + 1
	mask.bits.resize((mask.width * mask.height + 7) / 8)
	return mask


func cell_of(x: float, z: float) -> Vector2i:
	return Vector2i(int(floorf((x - origin.x) / CELL)), int(floorf((z - origin.y) / CELL)))


func cell_centre(cell: Vector2i) -> Vector2:
	return origin + (Vector2(cell) + Vector2(0.5, 0.5)) * CELL


func has_cell(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= width or cell.y >= height:
		return false
	var index: int = cell.y * width + cell.x
	return (bits[index >> 3] & (1 << (index & 7))) != 0


func set_cell(cell: Vector2i, on: bool = true) -> void:
	if cell.x < 0 or cell.y < 0 or cell.x >= width or cell.y >= height:
		return
	var index: int = cell.y * width + cell.x
	if on:
		bits[index >> 3] = bits[index >> 3] | (1 << (index & 7))
	else:
		bits[index >> 3] = bits[index >> 3] & ~(1 << (index & 7))


## True when the hero's centre may not stand at `pos` (`freed`: the area's state, see `freed_state`).
func blocks(pos: Vector3, freed: bool = false) -> bool:
	var x: int = int(floorf((pos.x - origin.x) / CELL))
	var z: int = int(floorf((pos.z - origin.y) / CELL))
	if x < 0 or z < 0 or x >= width or z >= height:
		return false
	var index: int = z * width + x
	if (bits[index >> 3] & (1 << (index & 7))) != 0:
		return true
	var extra: PackedByteArray = bits_freed if freed else bits_before
	return not extra.is_empty() and (extra[index >> 3] & (1 << (index & 7))) != 0


## The world in `scene` is built and on screen: its area's mask starts stopping the hero (see `WalkableArea.solid_live`).
static func go_live(scene: Node) -> void:
	if scene == null:
		return
	var player: Object = scene.get("player") as Object
	if player == null:
		return
	var area: WalkableArea = player.get("town") as WalkableArea
	if area != null:
		area.solid_live = true


## Whether `area_id` is in its freed state now (a Path zone that is completed, the Capital once it is freed); the town and the
## forest have one state. Read from the Session autoload, so the builders need not know it.
static func freed_state(area_id: String) -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var session: Node = tree.root.get_node_or_null("Session") if tree != null else null
	if session == null or area_id == "town" or area_id == "forest":
		return false
	if area_id == "final":
		return bool(session.call("flag", &"zone_final_completed"))
	return bool(session.call("is_zone_completed", area_id))


func count() -> int:
	var total: int = 0
	for byte: int in bits:
		while byte != 0:
			total += byte & 1
			byte >>= 1
	return total
