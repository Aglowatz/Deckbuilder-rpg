class_name NpcSprites
extends RefCounted
## Which painted sprite set draws which list NPC (docs/art/world_rollout.md, "NPC sprites"). The set is the manifest key `SpriteLibrary` imported from the batch
## sheet (`tools/import_npc_sprites.sh`): the NPC ID without its prefix (NPC-HOB -> HOB, V-SABLE -> SABLE). Anything without a set stays a 3D model.

## List NPCs whose art carries another key. Empty since Batch 12 (Nov 6): Rollo walked as Gus (SPR-GUS) until his own set SPR-ROLLO.
const KEY_ALIASES: Dictionary = {}
## Characters that appear in the world as someone else's look (the Doppelganger in the Buffet is disguised as Escoffina).
const DISGUISES: Dictionary = {"NPC-DOPPEL": "ESCOFFINA"}
## The four ghosts: opacity, how high they float above the ground and how far they drift (metres).
const GHOSTS: Dictionary = {
	"ECTOMUND": {"alpha": 0.74, "hover": 0.16, "bob": 0.07},
	"KYLE": {"alpha": 0.7, "hover": 0.14, "bob": 0.07},
	"GERALD": {"alpha": 0.72, "hover": 0.15, "bob": 0.06},
	"AGNES": {"alpha": 0.72, "hover": 0.15, "bob": 0.06},
}
## Dec 17 (Part E): a ghost whose world sprite was redrawn as a ghost (Batch 24: the sheet AGNES-SPRITE-GHOST, imported as the set
## AGNES_GHOST, files SPR-AGNES_GHOST-*). Once the set is in, it draws her and the see-through look in code is off: she keeps the
## float and the slow bob, at full opacity (the painting is the ghost).
const GHOST_SETS: Dictionary = {"AGNES": "AGNES_GHOST"}
## The throwers are Big Hurl's set, the portal rippers and Beefcake station operators Rip Tearson's.
const THROWER: String = "HURL"
const RIPPER: String = "RIP"
## The facade citizens' subtle per-copy tints (a coat that is a shade off, never a different colour).
const CITIZEN_TINTS: Array[Color] = [
	Color(1.0, 1.0, 1.0), Color(1.0, 0.92, 0.9), Color(0.92, 0.97, 1.0), Color(0.96, 1.0, 0.92), Color(1.0, 0.96, 0.86),
	Color(0.94, 0.92, 1.0), Color(1.0, 0.9, 0.96), Color(0.9, 1.0, 0.98), Color(1.0, 0.94, 0.9),
]
## The corrupted four of the town are the same figures in their corrupted look (the freed look has no art yet).
const CORRUPTED: Dictionary = {"beefcake": "NPC-BRONSON", "gourmand": "NPC-GRAVOIS", "refusemancer": "NPC-MULLIGAN", "necrocrat": "NPC-PALLOR"}
## Fixes Oct 25, Part 3: heights (relative to the hero) that override the batch sheet's, which a re-import would bring back. Old Man
## Mountain is a yeti: the sheet's 0.6 drew him smaller than the hero; 1.5 reads as big beside the hero and still fits under the gym's lintel.
const HEIGHT_OVERRIDES: Dictionary = {"MOUNTAIN": 1.5}
## Meters above the top of a figure where a plate or quest marker floats.
const LABEL_GAP: float = 0.3


## The relative height (hero = 1.0) a character is drawn at: an override, else the manifest's `fallback`.
static func rel_height(character: String, fallback: float) -> float:
	return float(HEIGHT_OVERRIDES.get(character, fallback))


## The sprite character of a list NPC ID, "" when the NPC has no world sprite set (or the art is not imported).
static func character_for(npc_id: String) -> String:
	if npc_id == "" or npc_id == NpcRegistry.PLAYER_ID:
		return ""
	var source: String = str(DISGUISES.get(npc_id, ""))
	var key: String = painted_ghost(source if source != "" else str(KEY_ALIASES.get(npc_id, npc_id.substr(npc_id.find("-") + 1))))
	if key == "PLAYER" or key == "VILLAGER" or not SpriteLibrary.has_character(key):
		return ""
	return key


## The character a zone / town NPC entry is drawn with: an explicit `sprite` key, else the list NPC ID's set. "" keeps the 3D model.
static func character_for_entry(entry: Dictionary) -> String:
	var explicit: String = str(entry.get("sprite", ""))
	if explicit != "":
		explicit = painted_ghost(explicit)
		return explicit if SpriteLibrary.has_character(explicit) else ""
	return character_for(str(entry.get("npc_id", "")))


## A standing painted NPC ready to be placed with `ModelKit.place(parent, actor, pos, yaw, TownPlayer.MODEL_SCALE)`.
static func make_actor(character: String, tint: Color = Color.WHITE) -> SpriteActor:
	var actor: SpriteActor = SpriteActor.new()
	actor.character = character
	actor.follow_cosmetics = false
	actor.natural_scale = TownPlayer.MODEL_SCALE
	actor.turn_rate_degrees = 420.0
	actor.tint = tint
	actor.name = "Sprite_%s" % character.capitalize()
	return actor


static func ghost_style(character: String) -> Dictionary:
	for base: Variant in GHOST_SETS.keys():
		if str(GHOST_SETS[base]) == character:
			# the painted ghost: no see-through in code, the same float and bob
			var style: Dictionary = (GHOSTS.get(base, {}) as Dictionary).duplicate()
			style["alpha"] = 1.0
			return style
	return GHOSTS.get(character, {}) as Dictionary


## The set that draws `character`: its ghost redraw when that set is imported, else itself. `has`: (set key) -> bool (tests pass
## their own; default `SpriteLibrary.has_character`).
static func painted_ghost(character: String, has: Callable = Callable()) -> String:
	var redraw: String = str(GHOST_SETS.get(character, ""))
	if redraw.is_empty():
		return character
	var present: bool = bool(has.call(redraw)) if has.is_valid() else SpriteLibrary.has_character(redraw)
	return redraw if present else character


## Height (metres above the feet) at which a name plate / quest marker of an NPC node sits; `fallback` for a 3D model.
static func label_height(node: Node, fallback: float) -> float:
	if not (node is SpriteActor or node is SpriteStroller):
		return fallback
	var sprite: WorldSprite = node.get("sprite") as WorldSprite
	return sprite.head_height() + LABEL_GAP if sprite != null else fallback


## The Beefcake who runs a Rift Express station: Rip Tearson's painted set when it is imported, else the tinted Barbarian model.
## Returns {"node": Node3D, "scale": float} - the multiplier on `TownPlayer.MODEL_SCALE` the caller places it with.
static func rift_operator() -> Dictionary:
	if SpriteLibrary.has_character(RIPPER):
		return {"node": make_actor(RIPPER), "scale": 1.0}
	var model: Node3D = ModelKit.character("Barbarian")
	ModelKit.tint(model, Color(1.0, 0.8, 0.65))
	return {"node": model, "scale": 1.3}


## Apparel Part 4: the Rescuer's sprite set: the disguise (SPR-RESCUER) until she is named at the castle gate, if it is imported; ELOWEN otherwise.
static func rescuer_key() -> String:
	return RescuerDisguise.sprite_key(SpriteLibrary.has_character(RescuerDisguise.SPRITE))


## Batch 15 (Elowen's walk): a painted figure walks off by `offset` over `seconds`, fading out over the last `fade_seconds`, then `then` runs (the caller frees it).
## The walk frames, their direction (from the path against the camera), the mirroring and the frame rate are the sprite's own (WorldSprite follows the node's
## movement); a figure that stops plays its idle again. Batch 16 (Nov 16): the Rescuer's disguise set has its own masked walk (SPR-RESCUER-*_WALK), so she
## walks away as herself; only a set with no walk frames at all still borrows Elowen's (`use_walk_set`).
static func walk_off(owner: Node, npc: Node3D, offset: Vector3, seconds: float, fade_seconds: float, then: Callable = Callable()) -> Tween:
	use_walk_set(npc)
	# Overnight Nov 19 (Part 2.4): she turns to the way she goes, so the walk frames carry her forward (facing the hero, she slid off sideways).
	if Vector2(offset.x, offset.z).length() > 0.01:
		npc.rotation.y = atan2(offset.x, offset.z)
		var actor: SpriteActor = npc as SpriteActor
		if actor != null and actor.sprite != null:
			actor.sprite.snap_heading(Vector3(offset.x, 0.0, offset.z))
	npc.set_meta("walking_off", true)
	var tween: Tween = owner.create_tween().set_parallel(true)
	tween.tween_property(npc, "position", npc.position + offset, seconds)
	for node: Node in npc.find_children("*", "GeometryInstance3D", true, false):
		tween.tween_property(node, "transparency", 1.0, fade_seconds).set_delay(maxf(0.0, seconds - fade_seconds))
	if then.is_valid():
		tween.finished.connect(then)
	return tween


## Gives a disguised Rescuer the set that can walk (see `walk_off`). True when the set was swapped.
static func use_walk_set(npc: Node3D) -> bool:
	var actor: SpriteActor = npc as SpriteActor
	if actor == null or actor.sprite == null or not actor.sprite.walk_dirs().is_empty():
		return false
	if actor.character != RescuerDisguise.SPRITE or not SpriteLibrary.has_character(RescuerDisguise.TRUE_SPRITE):
		return false
	if not actor.sprite.set_character(RescuerDisguise.TRUE_SPRITE):
		return false
	actor.character = RescuerDisguise.TRUE_SPRITE
	return true
