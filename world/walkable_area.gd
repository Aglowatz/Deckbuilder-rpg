class_name WalkableArea
extends RefCounted
## Common interface for the hex-grid areas `TownPlayer` can walk around in (`TownBuilder`,
## `StartingAreaBuilder`): whether a world position may be stood on. Lets one player controller
## and its collision/sliding logic be shared by every walkable 3D scene.


## Dec 26 (Part B): what draws in this area and must stop the hero, baked from the geometry (SolidMask; null when none is baked).
## Each area sets it by its id and asks `masked(pos)` first in `is_walkable`.
var solid_mask: SolidMask
var solid_freed: bool = false
## The mask stops the hero only once the world is fully built and shown (`SolidMask.go_live`, from SceneManager's reveal): while an
## area builds, its dressing asks `is_walkable` where it may put things, and must get the builder's own answer.
var solid_live: bool = false


func use_solid_mask(area_id: String) -> void:
	solid_mask = SolidMask.for_area(area_id)
	solid_freed = SolidMask.freed_state(area_id)


## True when something that draws stands where the hero's centre would be (the baked mask of the area).
func masked(pos: Vector3) -> bool:
	return solid_live and solid_mask != null and SolidMask.enabled and solid_mask.blocks(pos, solid_freed)


## True when a character may stand at `pos` (on a walkable cell and clear of obstacles).
func is_walkable(_pos: Vector3, _body_radius: float = StorybookScale.BODY_RADIUS) -> bool:
	return false


## Dec 26: true on a built way up or down (stairs, a ramp, a ladder). The baked solid mask leaves these alone: a stair's own steps
## rise above the walk line and would count as a wall across it.
func on_sloped_way(_pos: Vector3) -> bool:
	return false


## Height of the ground at `pos` (hills, floating islands). Flat areas stay at 0.
func height_at(_pos: Vector3) -> float:
	return 0.0


## True when there is ground (of any kind, ignoring props and NPCs) at `pos` - the minimap draws it.
func is_floor_at(_pos: Vector3) -> bool:
	return false


## The footstep surface at `pos` (sound pass, Part C): grass, dirt, cobble, wood, carpet, stone, marble, tile, pastel, ash, mashed, junk, gravel or metal
## (the bank's step_<surface> events). Areas override it from their own ground data.
func surface_at(_pos: Vector3) -> StringName:
	return &"grass"


## World-space xz rectangle covering everything walkable (the minimap's extent).
func map_bounds() -> Rect2:
	return Rect2()
