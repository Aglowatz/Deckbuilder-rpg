class_name ZoneSpot
extends RefCounted
## One interactable place or person in a zone: where it is, its prompt, and (once the scene has
## built it) the floating marker and name plate. `kind` picks the generic handler (see `ZoneDef.spots`).

var id: String = ""
var title: String = ""
var position: Vector3 = Vector3.ZERO
var radius: float = 1.5
var prompt: String = ""
var is_npc: bool = false
var kind: String = "zone"
var data: Dictionary = {}
var marker: Node3D
## The glow over a dungeon door or an exit (null for other spots).
var beacon: Node3D
## Dec 16: the spot works as ever but nothing points at it for now (no marker, no glow, no map entry, no quest arrow): `ZoneScene._spot_quiet`.
var quiet: bool = false
var plate: Label3D
## Metres above the ground the marker and plate hover at (a painted NPC's height); 0 = the default for the kind of spot.
var label_height: float = 0.0
## Nov 28 (Part A.1): the figure or object this spot belongs to (an NPC beside their talk spot, a chest); markers and labels hang over it
## (`MarkerAnchor`), not over the spot where the player stands. Null: the marker stays over the spot (a door, an exit).
var figure: Node3D
## Nov 28 (Part A.1): the top centre of the object this spot stands for (the Hearty Meal's table, the Soup Fountain), found after the scene
## is built (`MarkerAnchor.object_top`); Vector3.INF for a person, a door, or nothing found.
var object_top: Vector3 = Vector3.INF
