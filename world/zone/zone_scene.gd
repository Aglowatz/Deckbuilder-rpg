class_name ZoneScene
extends Node3D
## The shared zone framework: everything a zone scene does that is not specific to one zone. A zone
## (the D.N.A., the Gainlands, future ones) is a `ZoneDef` (data) + a `ZoneMap` (layout) + a story file,
## plus a thin subclass for its own look and its own interactables. This base provides the hub (heal
## spot, vendor, quest NPCs), the zone HP rules and 0-HP respawn (`ZoneRun`), roaming enemies,
## hidden chests, the quiz master / minigame / puzzle launchers, the mini dungeon entrance, the
## main-dungeon placeholder, the HUD, overlays, dialogue and the minimap.
##
## Subclasses override the `_zone_*` / `_make_*` hooks below.

## The approved world-look framing (WorldLookRig.base_offset() for the F5 values: pitch 20, distance 6.2); scenes read the live value.
const CAMERA_OFFSET: Vector3 = Vector3(0.0, 2.12, 5.83)
const CLICK_PICK_RADIUS: float = 90.0
const HIDDEN_CHEST_RADIUS: float = ChestKit.REACH
const SPAWN_GRACE: float = 3.0
## Meshes farther than this from the (low) camera are not drawn: the low camera sees the whole map to the horizon, which the old high camera never did (docs/art/world_rollout.md).
const CULL_DISTANCE: float = 48.0

var def: ZoneDef
var builder: ZoneMap
var player: TownPlayer
var hud: TownHud
var hp_bar: ZoneHpBar
var dialogue: DialogueBox
var minimap: MinimapHud
## Overnight Oct 16: "!" / "?" over quest givers and the tracked quest's objective marker (with its edge-of-screen pointer).
var quest_markers: QuestMarkerLayer
var spots: Array[ZoneSpot] = []
var enemies: Array[ZoneEnemy] = []
var story: ZoneStoryText
var camera_offset: Vector3 = WorldLookRig.base_offset()
## The world look (post pass, sky, scenery, foliage); null with NO_STYLE.
var look_rig: WorldLookRig
var _camera: Camera3D
var style_rig: StyleRig
var _overlay_layer: Control
var _overlay: Control
var _flash: ColorRect
var _banner: Label
var _banner_tween: Tween
var _near: ZoneSpot
var _npcs: Dictionary = {}
var _strollers: Array[SpriteStroller] = []
var _talking_id: String = ""
## Life for the painted NPCs (a gentle turn toward the hero when close).
var npc_hp: NpcHp
var _time: float = 0.0
## Overnight Oct 20: every change of the hero lock goes to the game log (GameLog), so a tester's log shows a lock that never let go.
var _locked: bool = false:
	set(value):
		if value != _locked:
			GameLog.info("lock", "%s: hero %s" % [name, "locked" if value else "free"])
		_locked = value
var _invulnerable: float = 0.0
## Oct 21: a short pause before a story scene that waits for the hero (the lieutenant has fled, the regulation lawn...), so it never
## starts on the first frame of an arrival.
var _scene_cooldown: float = 1.0
var _spawn_grace: float = SPAWN_GRACE
var _chest_near: String = ""
var _area_id: String = ""
var _screenshot_args: Dictionary = {}
var _fainting: bool = false
var _last_fee: int = 0
var _station: FastTravelStation
var _arrived_by_rift: bool = false
## Brief 16: this zone's giant chest (Shiro Swindle's trap), null in a zone without one.
var giant_chest_node: Node3D
## Brief 16, Group G: this zone's hidden vault lever (null in a zone without one) and the camera shake the lever and other big events use.
var vault_lever_node: Node3D
var _cam_shake_power: float = 0.0
var _cam_shake_time: float = 0.0


# ---- Hooks for subclasses --------------------------------------------------------------------


## Which zone this scene is (a `ZoneDefs` id).
func _zone_id() -> String:
	return DnaZone.ID


func _make_map() -> ZoneMap:
	return ZoneMap.new()


## Adds the environment/sun/etc. (called before the map is built).
func _build_environment() -> void:
	pass


## G-03: hub signs carry a pictogram only. Each sign in the builder's layout (`layout.signs`: key + pos) gets a hidden spot; using it reads the old words.
func _build_sign_spots() -> void:
	var layout: Object = builder.get("layout") as Object
	if layout == null or not layout.get("signs") is Array:
		return
	var index: int = 0
	for sign: Object in layout.get("signs") as Array:
		var pos: Vector3 = sign.get("pos") as Vector3
		var key: String = str(sign.get("key"))
		var title: String = "Sign"
		# Dec 4 (Part D1): an arrow sign names the place it points to, and is aimed at it once its board is built
		if ARROW_SIGN_PLACES.has(key):
			var place: Dictionary = arrow_sign_place(key)
			if not place.is_empty():
				title = "Signpost: %s" % str(place["name"])
				_arrow_signs.append({"key": key, "pos": pos, "target": place["pos"], "name": place["name"]})
		_add_spot("sign_%d" % index, title, Vector3(pos.x, 0.0, pos.z), 1.4, "Read the sign", false, "sign", {"hidden": true, "key": key})
		index += 1


## Dec 4 (Part D1, the owner): the arrow signs (the `IconSign.ARROW_ICON` pictogram) and the real place each points to, as the id
## of a spot of the zone: every zone's own "sign.exit" stands by the road back to Crosspath, and the Capital's "EXIT RULES" board
## in the Outskirts points down the same road. A board that shows the arrow and is not listed here points nowhere: it loses its
## arrow (`_aim_arrow_signs`).
const ARROW_SIGN_PLACES: Dictionary = {"sign.exit": "exit", "sign.out_exit_rules": "exit"}

## The arrow signs still to aim: {key, pos, target, name}. Their boards are built in stages, so the aiming waits for them.
var _arrow_signs: Array[Dictionary] = []
var _arrow_tries: int = 40
var _arrow_wait: float = 0.5
## What became of every arrow sign of the zone: {key, verdict ("right" / "left" / "none" / "missing"), name, pos, target}.
var arrow_sign_report: Array[Dictionary] = []


## The place an arrow sign points to: {"name", "pos"} of the zone spot `ARROW_SIGN_PLACES` names ({} when the zone has none).
func arrow_sign_place(key: String) -> Dictionary:
	var spot_id: String = str(ARROW_SIGN_PLACES.get(key, ""))
	for spot: ZoneSpot in spots:
		if spot.id == spot_id:
			return {"name": spot.title, "pos": spot.position}
	return {}


## The sign pictures (`IconSign.NODE_NAME`) that show the arrow pictogram, anywhere in the built zone.
func arrow_pictures() -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	for node: Node in find_children(IconSign.NODE_NAME, "MeshInstance3D", true, false):
		var picture: MeshInstance3D = node as MeshInstance3D
		if str(picture.get_meta(&"icon_id", "")) == IconSign.ARROW_ICON:
			result.append(picture)
	return result


## Aims every arrow sign at its place (mirrored when the place is to its left; a map instead of an arrow when it lies ahead or
## behind), and takes the arrow off any board that has no place to point to. Runs until every listed sign's board exists.
func _aim_arrow_signs(delta: float) -> void:
	if _arrow_tries <= 0:
		return
	_arrow_wait -= delta
	if _arrow_wait > 0.0:
		return
	_arrow_wait = 0.5
	_arrow_tries -= 1
	var pictures: Array[MeshInstance3D] = arrow_pictures()
	var open: Array[Dictionary] = []
	for sign: Dictionary in _arrow_signs:
		var board: MeshInstance3D = null
		var sign_pos: Vector3 = sign["pos"] as Vector3
		for picture: MeshInstance3D in pictures:
			var at: Vector3 = picture.global_position
			if Vector2(at.x - sign_pos.x, at.z - sign_pos.z).length() <= 1.2:
				board = picture
		if board == null:
			open.append(sign)
			continue
		pictures.erase(board)
		arrow_sign_report.append({"key": sign["key"], "verdict": IconSign.aim(board, sign["target"] as Vector3), "name": sign["name"], "pos": board.global_position, "target": sign["target"]})
	_arrow_signs = open
	# a board with the arrow and no place: no arrow (once every listed sign has found its board, or the wait is over)
	if open.is_empty() or _arrow_tries == 0:
		for picture: MeshInstance3D in pictures:
			if not picture.has_meta(IconSign.META_ARROW):
				IconSign.no_arrow(picture)
				arrow_sign_report.append({"key": "", "verdict": IconSign.ARROW_NONE, "name": "", "pos": picture.global_position, "target": Vector3.ZERO})
		for sign: Dictionary in open:
			arrow_sign_report.append({"key": sign["key"], "verdict": "missing", "name": sign["name"], "pos": sign["pos"], "target": sign["target"]})
		_arrow_tries = 0


## Called after the map, player, NPCs, spots and enemies exist (lights, ambience, extra props).
func _build_zone_extras() -> void:
	pass


var _soundscape_timer: float = 0.0


## Sound pass, Part C: the Verdant Dump grows eerier toward the Rotheart (a low drone and a heartbeat-like pulse rise with the corruption parameter).
func _update_soundscape(delta: float) -> void:
	_soundscape_timer -= delta
	if _soundscape_timer > 0.0 or def == null or def.id != "refusemancer" or player == null:
		return
	_soundscape_timer = 0.5
	Audio.ambience.set_param("corruption", ZoneSoundscape.heap_corruption(player.position))


## Per-frame zone-specific work (flicker, wind, falling checks).
func _zone_process(_delta: float) -> void:
	pass


## Handles a spot whose kind is "zone" (interactables, travel points...).
func _interact_zone(_spot: ZoneSpot) -> void:
	pass


## A shrine (SR-7): one offering per campaign, a card (or a little gold) from the zone's own chest table (`ZoneShrine`); afterwards it only speaks
## (story key "shrine.used"). The same flow as a hidden chest: the reward popup, then the hero is given back.
func _use_shrine(spot: ZoneSpot) -> void:
	player.face(spot.position)
	var used: StringName = ZoneShrine.flag(def.id, spot.id)
	if Session.flag(used):
		_say("", story.get_lines("shrine.used"))
		return
	Session.set_flag(used)
	var reward: Dictionary = ZoneShrine.reward(def.chest_rewards, "%s:%s" % [def.id, spot.id])
	var summary: RewardSummary = Session.grant_chest_reward(reward, spot.title)
	hud.set_gold(Session.gold)
	Session.save_game()
	_locked = true
	player.input_enabled = false
	Audio.sfx(&"chest_open")
	await get_tree().create_timer(0.5).timeout
	var popup: RewardPopup = RewardPopup.make(summary)
	_open_overlay(popup)
	popup.finished.connect(_close_overlay)


## The puzzle screen of this zone (must have `closed` and `solved` signals).
func _make_puzzle_screen() -> OverlayScreen:
	return null


## The minigame screen of this zone.
func _make_minigame_screen() -> OverlayScreen:
	return null


## Extra minimap points of interest (travel points, interactables...). Never chests or secrets.
func _extra_pois() -> Array[MapPoi]:
	return []


## Extra grading applied to a roaming enemy model (the zone's look).
func _grade_enemy(_model: Node3D) -> void:
	pass


# ---- Completion state (Part D) ----------------------------------------------------------------


## The zone as it should look right now: oppressed (the ruler's statue and banners, dim tinted light)
## or freed (a toppled statue, bunting, the freed leader at the hub, brighter light).
func _build_completion_state() -> void:
	var freed: bool = Session.is_zone_completed(def.id)
	ZoneCompletionLook.apply(self, def, freed)
	var hub: Vector3 = builder.anchor(def.hub_anchor)
	hub.y = builder.height_at(hub)
	RulerPresence.build(self, builder, def, story, hub, freed)
	# The plaque has no lettering any more (G-03): using the statue reads it out.
	var plinth: Vector3 = RulerPresence.statue_position(def, hub) + Vector3(0.0, 0.0, 1.2)
	_add_spot("ruler_statue", "Statue", plinth, 1.8, "Read the plaque", false, "plaque", {"hidden": true, "key": "ruler.statue.freed" if freed else "ruler.statue"})
	if freed:
		_build_freed_npcs(hub)
	_build_hob()


# ---- Old Hob, just measuring (Oct 21) ---------------------------------------------------------------------------------------------

const OLD_HOB_KEY: String = "old_hob"


## Old Hob (secretly Death) turns up near every zone's hub with his shovel and his appointment book (OldHob.cameo_scene).
func _build_hob() -> void:
	if OldHob.cameo_scene(def.id, Session.flags).is_empty() or not SpriteLibrary.has_character(OldHob.SPRITE):
		return
	var pos: Vector3 = _hob_position()
	if pos == Vector3.INF:
		return
	pos.y = builder.height_at(pos)
	# Import Nov 8 (Part 2, C2b F5): his own key - the Dump's Granny Gristle has the legacy id "hob", and sharing it put Hob's name tag over her
	# stall and swapped the two NPCs' records.
	var entry: Dictionary = {"id": OLD_HOB_KEY, "npc_id": OldHob.NPC_ID, "model": "Rogue", "anchor": "", "yaw": 200.0, "tint": Color.WHITE}
	_npcs[OLD_HOB_KEY] = _make_npc(entry, pos, "Idle")
	builder.add_blocker(pos, 0.4)
	_add_spot(OLD_HOB_KEY, "Old Hob", pos, 1.7, "Talk", true, "hob", {"npc": OLD_HOB_KEY, "npc_id": OldHob.NPC_ID, "speaker": "Old Hob"})


## Where Hob stands: the first open ground a few steps off the hub (Vector3.INF when there is none). The Capital puts him in Grave Row.
func _hob_position() -> Vector3:
	var hub: Vector3 = builder.anchor(def.hub_anchor)
	for offset: Vector3 in [Vector3(4.5, 0, 3.5), Vector3(-4.5, 0, 3.5), Vector3(4.5, 0, -3.5), Vector3(-4.5, 0, -3.5), Vector3(6.0, 0, 0), Vector3(-6.0, 0, 0), Vector3(0, 0, 6.0)]:
		var at: Vector3 = hub + offset
		if builder.is_walkable(at, 0.6) and _clear_of_spots(at, 2.2):
			return at
	return Vector3.INF


func _clear_of_spots(at: Vector3, distance: float) -> bool:
	for spot: ZoneSpot in spots:
		if Vector2(spot.position.x - at.x, spot.position.z - at.z).length() < distance:
			return false
	return true


func _talk_hob() -> void:
	_face_npc(OLD_HOB_KEY)
	StoryScenePlayer.play(dialogue, OldHob.cameo_scene(def.id, Session.flags))


## Overnight Nov 19 (Part 2.7): the freed NPCs that are not already standing somewhere in the zone - a character is never in two places
## at once (the D.N.A.'s Agnes Overdue stayed at her front desk AND appeared by the hub once the zone was freed).
static func freed_npcs_to_build(zone_def: ZoneDef) -> Array[Dictionary]:
	var present: Dictionary = {}
	for entry: Dictionary in zone_def.npcs:
		var npc_id: String = str(entry.get("npc_id", ""))
		if not npc_id.is_empty():
			present[npc_id] = true
	var result: Array[Dictionary] = []
	for entry: Dictionary in zone_def.freed_npcs:
		var npc_id: String = str(entry.get("npc_id", ""))
		if not npc_id.is_empty() and present.has(npc_id):
			continue
		present[npc_id] = true
		result.append(entry)
	return result


func _build_freed_npcs(hub: Vector3) -> void:
	for entry: Dictionary in freed_npcs_to_build(def):
		var pos: Vector3 = hub + (entry["offset"] as Vector3)
		pos.y = builder.height_at(pos)
		var npc: Node3D = _make_npc(entry, pos, "Idle")
		_npcs[str(entry["id"])] = npc
		builder.add_blocker(pos, 0.4)
		# Phase 2 cycle 16: the freed leaders say a passing line too, like everyone else
		if npc_barks != null and not str(entry.get("npc_id", "")).is_empty():
			npc_barks.register(npc, str(entry["npc_id"]))
		_add_spot("freed_%s" % str(entry["id"]), str(entry["name"]), pos, 1.9, "Talk", true, "freed_npc", {"npc": str(entry["id"]), "speaker": str(entry["speaker"]), "npc_id": str(entry.get("npc_id", ""))})

# ---- Setup -----------------------------------------------------------------------------------


func screenshot_prepare(args: Dictionary) -> void:
	_screenshot_args = args


## The blocking circles (x, z, radius) and anchors the top-down plan view draws (`--top --plan`); a zone with them overrides these.
func _plan_obstacles() -> Array[Vector3]:
	return [] as Array[Vector3]


func _plan_anchors() -> Dictionary:
	return {}


## Fable Nov 19 (Part 2): the place's default camera (data/camera/zone_camera.json). A scene parked for a battle leaves the tree and
## comes back, so the camera is applied on entering it and cleared on leaving.
func _enter_tree() -> void:
	apply_zone_camera()


func _exit_tree() -> void:
	ZoneCamera.clear()


func apply_zone_camera() -> void:
	ZoneCamera.apply(_zone_id())
	if _screenshot_args.has("pitch_bonus"):
		CameraRig.zone_pitch_bonus = float(_screenshot_args["pitch_bonus"])
		CameraRig.zone_pitch_target = CameraRig.zone_pitch_bonus
	if _screenshot_args.has("zone_dist"):
		CameraRig.zone_distance = float(_screenshot_args["zone_dist"])
		CameraRig.zone_distance_target = CameraRig.zone_distance


func _ready() -> void:
	apply_zone_camera()
	def = ZoneDefs.get_def(_zone_id())
	SceneManager.pause_allowed = true
	# Overnight Oct 18, Phase 2 cycle 29: the zone shop's stage art is warmed like Crosspath's (its first open loaded it on the spot, ~45 ms). The
	# Capital's shop is the black market and is left as it is.
	var stages: Array[String] = []
	if not def.vendor_screen_id.is_empty() and def.id != CapitalZone.ID:
		stages.append(def.vendor_screen_id)
	add_child(UiArtWarmup.make(stages))
	# Dec 5 night (Part C2): the zone's painted map is read on a loader thread while the zone builds (the first M press read it on the
	# main thread: a 330 ms frame)
	var map_warmup: SceneWarmup = SceneWarmup.new()
	map_warmup.name = "MapWarmup"
	add_child(map_warmup)
	map_warmup.add_path(FullMapScreen.painted_map_path(_zone_id()))
	ZoneStyles.use_preset(StylePresets.for_zone(def.id))
	if def.id != CapitalZone.ID:
		# A Path's zone: exploration, or the freed arrangement once its own completion flag is set (the Capital picks by district, `CapitalScene`).
		Audio.play_music(MusicDirector.zone_area(def.id, Session.flags))
		Audio.set_ambience(ZoneSoundscape.zone_profile(def.id))
	story = ZoneStoryText.for_zone(def.id)
	if not _screenshot_args.is_empty():
		Session.ensure_game()
		if Session.zone_run == null:
			Session.begin_zone_visit(def.id)
		if _screenshot_args.has("damage"):
			Session.zone_run.damage(int(_screenshot_args["damage"]))
		# Overnight Oct 22, Part 5: --wear=cloak_royal,hat_wizard owns and wears those pieces (hats and cloaks walking in every zone).
		for wear_id: String in str(_screenshot_args.get("wear", "")).split(",", false):
			var wear: CosmeticData = CosmeticCatalog.find(wear_id)
			if wear != null:
				Session.cosmetics.grant(wear_id)
				Session.cosmetics.equip(wear.slot, wear_id)
		if _screenshot_args.has("freed"):
			Session.complete_zone(def.id)
		# --flags=a,b: story flags for a shot (art import Oct 29: Primm in the Crease after his fall needs primm_defeated)
		for flag: String in str(_screenshot_args.get("flags", "")).split(",", false):
			Session.set_flag(StringName(flag))
		if _screenshot_args.has("announce"):
			Session.pending_zone_result = {"kind": "zone_freed", "arena_opened": true, "alchemist_opened": Session.completed_zone_count() >= ZoneCompletion.ALCHEMIST_UNLOCK_COUNT}
	if Session.zone_run == null:
		# Reached some other way (a dev launch): start a fresh visit.
		Session.ensure_game()
		Session.begin_zone_visit(def.id)
	_ensure_input_actions()
	# Phase 2 (stability): a mark per build step - the game log shows where a zone load spends its time, and each mark lets the window
	# answer Windows during the long build frame (KeepAlive).
	builder = _make_map()
	LoadTiming.mark("zone: map")
	_build_environment()
	LoadTiming.mark("zone: environment")
	builder.build(self)
	LoadTiming.mark("zone: builder")
	_build_player()
	_build_npcs()
	_build_spots()
	_build_giant_chest()
	_build_vault_lever()
	_build_fast_travel()
	ChestKit.apply_saved(builder.chest_nodes, _chest_secret)
	LoadTiming.mark("zone: player, NPCs, spots")
	if not _screenshot_args.has("noroamers"):  # Nov 25: `--noroamers=true` keeps roaming enemies out of a shot
		_build_enemies()
	LoadTiming.mark("zone: enemies")
	_build_sign_spots()
	_build_zone_extras()
	LoadTiming.mark("zone: extras")
	ZoneSoundscape.add_emitters(self, def.id)
	_build_completion_state()
	_build_camera()
	_build_ui()
	_build_talk_bubbles()
	_find_object_tops.call_deferred()
	LoadTiming.mark("zone: camera, UI")
	hud.set_objective(story.text("hud.objective"))
	hud.show_zone_effects(ZoneEffects.for_zone(def.id), def.display_name)
	if _screenshot_args.is_empty():
		_warn_rival_path()
		_tell_high_alert()
	EventBus.zone_hp_changed.emit(Session.zone_run.hp, Session.zone_run.max_hp())
	_apply_pending_result.call_deferred()
	if _arrived_by_rift:
		_show_rift_arrival.call_deferred()
	if _screenshot_args.has("at"):
		_teleport(str(_screenshot_args["at"]))
	_apply_colour_keep()
	if _screenshot_args.has("cam"):
		var cam: PackedStringArray = str(_screenshot_args["cam"]).split(",")
		camera_offset = Vector3(float(cam[0]), float(cam[1]), float(cam[2]))
	if _screenshot_args.has("yaw") or _screenshot_args.has("dist"):
		# Nov 18 evening: `--yaw=deg` swings the camera round the hero (+ = from the east), `--dist=ratio` pulls it in / out (side and close/far shots)
		camera_offset = camera_offset.rotated(Vector3.UP, deg_to_rad(float(_screenshot_args.get("yaw", 0.0)))) * float(_screenshot_args.get("dist", 1.0))
	if _screenshot_args.has("pos"):
		var pos: PackedStringArray = str(_screenshot_args["pos"]).split(",")
		player.position = Vector3(float(pos[0]), 0.0, float(pos[1]))
		_camera.position = player.position + CameraRig.shape(camera_offset)
	if _screenshot_args.has("at_statue"):
		# Overnight Nov 18 (Batch 17 statues): the hero stands in front of the ruler's statue
		var hub_at: Vector3 = builder.anchor(def.hub_anchor)
		player.position = RulerPresence.statue_position(def, hub_at) + Vector3(0.6, 0.0, 3.2)
		_camera.position = player.position + CameraRig.shape(camera_offset)
	if str(_screenshot_args.get("nohud", "false")) == "true":
		for child: Node in get_children():
			if child is CanvasLayer:
				(child as CanvasLayer).visible = false
	if _screenshot_args.has("open"):
		_screenshot_open.call_deferred(str(_screenshot_args["open"]))
	if _screenshot_args.has("roamer_brief"):
		# Fable Nov 15 (Part 4, screenshots): `--roamer_brief=officer[:rift]` shows that roamer's "Before the fight" card
		var brief: PackedStringArray = str(_screenshot_args["roamer_brief"]).split(":")
		Session.zone_empower_next = brief.size() > 1 and brief[1] == "rift"
		var shown: BattleContext = Session.make_zone_battle(brief[0], "shot")
		RulesBrief.open.call_deferred(self, shown.rule_badges, "Before the fight: %s" % shown.enemy_name, Callable())
	if _screenshot_args.has("lineup"):
		var only: Array = []
		for type: String in str(_screenshot_args.get("lineup_kinds", "")).split(",", false):
			only.append(ZoneEnemies.info(def.id, type))
		RoamerLineup.install(self, player, enemies, str(_screenshot_args["lineup"]), only)
	if _screenshot_args.has("ninja") and giant_chest_node != null:
		GiantChestEvent.screenshot_run(self, def.id, giant_chest_node, _screenshot_args)
	if _screenshot_args.has("lever") and vault_lever_node != null:
		VaultLeverEvent.screenshot_run(self, def.id, vault_lever_node)
	# Fable Nov 16c: `--hide=Name,Name` hides nodes by name for a shot (to find which mesh draws a line or a slab)
	for hidden_name: String in str(_screenshot_args.get("hide", "")).split(",", false):
		for node: Node in find_children(hidden_name, "Node3D", true, false):
			(node as Node3D).visible = false
	# Capital pass: the top-down audit view (`--top=x,z,size [--plan=true]`, PlanView) and the sway log (`--windlog=true`), as in town
	if _screenshot_args.has("top"):
		if _screenshot_args.has("nofog"):
			for node: Node in find_children("*", "WorldEnvironment", true, false):
				var env: Environment = (node as WorldEnvironment).environment
				if env != null:
					env.fog_enabled = false
					env.volumetric_fog_enabled = false
					env.glow_enabled = false
		var top_spec: String = str(_screenshot_args["top"])
		if top_spec == "auto":
			# Overnight Nov 18 (Part 6): the whole walkable map, square, for the painter's plan (`--top=auto --size=2048x2048`)
			var bounds: Rect2 = builder.map_bounds()
			top_spec = "%f,%f,%f" % [bounds.get_center().x, bounds.get_center().y, maxf(bounds.size.x, bounds.size.y) + 6.0]
			player.position = Vector3(bounds.get_center().x, player.position.y, bounds.get_center().y)
			_spawn_grace = 1.0e6  # no roamer starts a fight under the plan camera
			print("PLAN-TOP %s %s" % [def.id, top_spec])  # the plan's world square (tools/art/world_map_fit.py reads it)
		PlanView.install(self, builder, _plan_obstacles(), _plan_anchors(), top_spec, str(_screenshot_args.get("plan", "false")) == "true")
	if _screenshot_args.has("windlog"):
		# after the style rig has turned the materials into its toon and card shaders
		get_tree().create_timer(1.5).timeout.connect(func() -> void:
			var lines: PackedStringArray = PlanView.swaying(self)
			print("SWAY-COUNT ", lines.size())
			for line: String in lines:
				print("SWAY ", line))
	ZoneTitleCard.show_in(self, Areas.key_for_zone(def.id), _screenshot_args.is_empty() or _screenshot_args.has("card"))
	var hp_notice: String = Session.hp_pool_notice()  # Overnight Oct 31 - Nov 1: a zone whose max HP differs says so once per visit
	if hp_notice != "":
		hud.queue_toast(hp_notice, Color("e06a5a"))
	var freed_notice: String = Session.freed_zone_notice()
	if freed_notice != "":
		hud.queue_toast(freed_notice, UIStyle.GOOD)
	Session.save_game()


func _ensure_input_actions() -> void:
	if not InputMap.has_action(&"interact"):
		InputMap.add_action(&"interact")
		var key: InputEventKey = InputEventKey.new()
		key.physical_keycode = KEY_E
		InputMap.action_add_event(&"interact", key)


func _build_player() -> void:
	var run: ZoneRun = Session.zone_run
	var spawn: Vector3 = builder.anchor("spawn")
	if run.has_return_position:
		spawn = run.return_position
		run.has_return_position = false
	if Session.arrive_at_station:
		Session.arrive_at_station = false
		if builder.has_anchor(FastTravel.ANCHOR):
			# Fix pass Nov 7 (Part 5, C5 F11): land 3 m in front of the station (at 2.4 m the next E reopened the Rift Express); nearer if blocked
			for step: float in [3.2, 2.8, 2.4]:
				var landing: Vector3 = builder.anchor(FastTravel.ANCHOR) + Vector3(0.0, 0.0, step)
				if builder.is_walkable(landing):
					spawn = landing
					_arrived_by_rift = true
					break
	player = TownPlayer.new()
	add_child(player)
	player.setup(builder, "Hero", spawn)
	player.position.y = builder.height_at(spawn)


## Overnight Oct 17, Part 11: the zone's NPCs say a line when the hero walks past (`NpcBarks`, lines from data/npcs/npcs.json).
var npc_barks: NpcBarks
var ambient_fx: AmbientFx
## Zone id -> its `AmbientFx` preset.
const AMBIENT_KEYS: Dictionary = {"beefcake": "gainlands", "necrocrat": "dna", "gourmand": "buffet", "refusemancer": "heap", "final": "capital"}


## Playtest v0.4.0 Part A: floating name labels as screen UI (vendors with what they sell and quest givers always, others when close) and a
## glow at the feet of vendors and quest givers. Fig Sly (the black market) keeps no label and no glow.
var npc_labels: NpcLabels


func _labels() -> NpcLabels:
	if npc_labels == null:
		npc_labels = NpcLabels.install(self, player, _camera, func() -> bool: return _locked or (dialogue != null and dialogue.active))
		npc_labels.boost = func(key: String) -> bool: return quest_markers != null and quest_markers.is_marked(key)
	return npc_labels


## Nov 18 evening (Parts 1.5, 1.6): a place (not a person) wearing a screen label like a shop's - the D.N.A.'s healing couch ("Breakroom:
## rest here") and the Waiting Room of Eternity's elevator. Same fade-in radius as every label.
func _place_label(marker: Node3D, text: String, key: String) -> void:
	if is_instance_valid(marker):
		_labels().register(marker, text, "vendor", true, 0.3, key)


func _label_spot(spot: ZoneSpot, marker: Node3D) -> void:
	if not is_instance_valid(marker):
		return
	var npc_id: String = str(spot.data.get("npc_id", ""))
	var kind: String = NpcLabels.kind_for(npc_id) if not npc_id.is_empty() else ("vendor" if spot.kind == "vendor" else "npc")
	# Fable Nov 12d (critic 2): Fig Sly's stall in the Crease stood unnamed beside an identical stall while a main quest sends every
	# player to it. Down there he is no secret: he gets a shop label. (A black-market dealer anywhere else stays unlabelled.)
	var crease_market: bool = spot.id == "fig" and spot.title.to_lower().contains("fig sly")
	if (kind.is_empty() or spot.title.to_lower().contains("fig sly")) and not crease_market:
		return
	if crease_market:
		_labels().register(marker, "Fig Sly - Black Market", "vendor", true, 0.3, spot.id)
		return
	if spot.kind.begins_with("vendor") and kind == "npc":
		kind = "vendor"
	elif (spot.kind.contains("quest") or bool(spot.data.get("quest", false))) and kind == "npc":
		kind = "quest"
	# Fable pass Nov 1: a spot NPC without a list id shows its short title ("Nurse Hesper Dray"), like a list NPC shows its short name.
	var text: String = NpcLabels.text_for(npc_id, spot.title) if not npc_id.is_empty() else NpcLabels.short_title(spot.title)
	if kind == "vendor" and not text.contains(" - "):
		text = "%s - Shop" % spot.title
	_labels().register(marker, text, kind, kind != "npc", 0.3, spot.id)
	if kind != "npc":
		var npc_key: String = str(spot.data.get("npc", spot.id))
		if _npcs.has(npc_key):
			NpcGlow.attach(_npcs[npc_key] as Node3D, NpcGlow.VENDOR if kind == "vendor" else NpcGlow.QUEST)


func _build_npcs() -> void:
	npc_barks = NpcBarks.new()
	add_child(npc_barks)
	npc_barks.target = player
	npc_barks.freed = Session.flag(&"primm_defeated") if def.id == CapitalZone.ID else Session.is_zone_completed(def.id)
	npc_barks.blocked = func() -> bool: return _locked or (dialogue != null and dialogue.active)
	# Overnight Oct 17, Part 14: the zone's light atmosphere (dust, steam, ghost motes, gnats, ash) and footstep puffs.
	ambient_fx = AmbientFx.add(self, str(AMBIENT_KEYS.get(def.id, "")), player)
	for entry: Dictionary in def.npcs:
		# Fixes Oct 26: an entry may stand a little off its anchor ("offset"): the Capital's exit clerk beside the booth he shares an anchor with
		var pos: Vector3 = builder.anchor(str(entry["anchor"])) + (entry.get("offset", Vector3.ZERO) as Vector3)
		pos.y = builder.height_at(pos)
		var npc: Node3D = _make_npc(entry, pos, str(entry.get("anim", "Idle")))
		_npcs[str(entry["id"])] = npc
		if not str(entry.get("npc_id", "")).is_empty():
			npc_barks.register(npc, str(entry["npc_id"]))
		elif entry.has("lines") and story != null:  # Fixes Oct 25: an ambient worker's passing lines from the zone's story file
			npc_barks.register_lines(npc, str(entry["id"]), story.get_lines(str(entry["lines"])))
		if not (npc is SpriteStroller):
			builder.add_blocker(pos, float(entry.get("blocker", 0.3)))


# ---- The talk bubble (Nov 28, Part A.2) -------------------------------------------------------------------------------------------


## The spot kinds that are people to chat with (shops and services - vendors, the quiz, the minigame host, the card sharp, the draft host -
## keep their own icons and get no bubble).
const TALK_KINDS: Array[String] = ["quest_npc", "freed_npc", "hob", "zone"]
var talk_bubbles: TalkBubbles
## The talk key of the conversation just started ("" none): the next `_say` records its lines as heard.
var _talk_key: String = ""


## Nov 28 (Part A.1): the zone's object spots (a table, an oven, a fountain, a chest) mark the object, not the ground in front of it where the
## player stands: one pass over the scene's small meshes, then each spot's anchor column. Doors and roads out keep their marker at the door.
func _find_object_tops() -> void:
	if not is_inside_tree() or builder == null:
		return
	var started: int = Time.get_ticks_usec()
	var boxes: Array[AABB] = MarkerAnchor.object_boxes(self)
	for spot: ZoneSpot in spots:
		if spot.is_npc or spot.kind in MarkerAnchor.DOOR_KINDS or bool(spot.data.get("hidden", false)) or not spot.data.has("anchor") or spot.marker == null:
			continue
		var at: Vector3 = builder.anchor(str(spot.data["anchor"]))
		at.y = builder.height_at(at)
		var top: Vector3 = MarkerAnchor.object_top(boxes, at)
		if top == Vector3.INF:
			continue
		spot.object_top = top
		spot.marker.position.x = top.x
		spot.marker.position.z = top.z
		spot.label_height = top.y + OBJECT_MARKER_GAP - _spot_ground(spot)
		spot.marker.position.y = _spot_ground(spot) + spot.label_height
	LoadTiming.mark("zone: object tops (%d boxes, %d ms)" % [boxes.size(), (Time.get_ticks_usec() - started) / 1000])


## Metres from an object's top to its marker's middle.
const OBJECT_MARKER_GAP: float = 0.3


## Nov 28 (Part A): true while an icon stands on this spot's head (a quest mark or the talk bubble), so its name label rises above it.
func _spot_shows_icon(spot: ZoneSpot) -> bool:
	if quest_markers != null and quest_markers.marks().has(spot.id):
		return true
	return talk_bubbles != null and talk_bubbles.is_showing(talk_key(spot))


## An NPC's saved talk key: "<zone>:<spot id>".
func talk_key(spot: ZoneSpot) -> String:
	return "%s:%s" % [def.id, spot.id]


func _build_talk_bubbles() -> void:
	talk_bubbles = TalkBubbles.install(self, player, quest_markers, func() -> bool: return _locked or (dialogue != null and dialogue.active))
	for spot: ZoneSpot in spots:
		if spot.is_npc and spot.figure != null and spot.kind in TALK_KINDS and not bool(spot.data.get("hidden", false)):
			var held: ZoneSpot = spot
			talk_bubbles.register(talk_key(spot), spot.figure, spot.id, func() -> Array[String]: return talk_preview(held))


## What this NPC would say if spoken to now, without saying it ([] when it cannot be told: a scripted scene, a quest to give or hand in).
func talk_preview(spot: ZoneSpot) -> Array[String]:
	var none: Array[String] = []
	match spot.kind:
		"quest_npc":
			var npc_name: String = str(spot.data.get("npc_name", ""))
			if not Session.quests_ready_for(npc_name).is_empty() or not Session.quests_offered_by(npc_name).is_empty():
				return none
			for active_quest: QuestData in Session.quests_active_for(npc_name):
				var active_lines: Array[String] = story.get_lines("quest.%s.active" % active_quest.id)
				if not active_lines.is_empty():
					return active_lines
			var npc_id: String = str(spot.data.get("npc", ""))
			if not Session.flag(def.flag_met(npc_id)):
				return story.get_lines("npc.%s.intro" % npc_id)
			var lines: Array[String] = story.get_lines("npc.%s.return" % npc_id)
			lines.append_array(_hook_lines(npc_id))
			return lines
		"freed_npc":
			return story.get_lines("freed_npc.%s" % str(spot.data.get("npc", "")))
	return none


## One NPC of a zone entry: a painted sprite when its list NPC has a sprite set (`NpcSprites`; `wander` entries with a walking set stroll about their anchor), else the tinted
## 3D model. Sprites take their size from the art's relative height, so the entry's model `scale` does not apply to them.
func _make_npc(entry: Dictionary, pos: Vector3, anim_name: String) -> Node3D:
	var character: String = NpcSprites.character_for_entry(entry)
	if character != "":
		var walk_dirs: Array = SpriteLibrary.info(character).get("walk_dirs", []) as Array
		# Overnight Oct 31 - Nov 1 (answer 8): `pace` entries walk a fixed beat about their post until `pace_until_flag` is set; then they stand.
		var pacing: bool = entry.has("pace") and not Session.flag(StringName(str(entry.get("pace_until_flag", ""))))
		if pacing and str(entry.get("pace_sprite", "")) != "" and SpriteLibrary.has_character(str(entry["pace_sprite"])):
			character = str(entry["pace_sprite"])
			walk_dirs = SpriteLibrary.info(character).get("walk_dirs", []) as Array
		if (bool(entry.get("wander", false)) or pacing) and not walk_dirs.is_empty():
			var stroller: SpriteStroller = SpriteStroller.new()
			stroller.character = character
			stroller.tint = entry.get("sprite_tint", Color.WHITE) as Color
			stroller.name = "Stroller_%s" % str(entry["id"])
			stroller.radius = float(entry.get("stroll_radius", stroller.radius))
			if pacing:
				for offset: Variant in entry["pace"] as Array:
					stroller.pace.append(offset as Vector3)
				stroller.home_facing = Vector3(sin(deg_to_rad(float(entry["yaw"]))), 0.0, cos(deg_to_rad(float(entry["yaw"]))))
			add_child(stroller)
			stroller.setup(pos, func(p: Vector3) -> bool: return builder.is_walkable(p, 0.25), hash(str(entry["id"])))
			_strollers.append(stroller)
			return stroller
		var actor: SpriteActor = NpcSprites.make_actor(character, entry.get("sprite_tint", Color.WHITE) as Color)
		# Dec 5 (Part D2): a "still" entry is drawn stuck to something (Gary on his bench, under his barbell): it shows its one front
		# drawing whatever happens. It does not turn to the hero who walks up or talks to it, and it does not change drawing as the
		# camera moves round it.
		actor.still = bool(entry.get("still", false))
		ModelKit.place(self, actor, pos, float(entry["yaw"]), TownPlayer.MODEL_SCALE)
		if actor.still:
			return actor
		if npc_hp == null:
			npc_hp = NpcHp.new()
			npc_hp.target = player
			add_child(npc_hp)
		npc_hp.register(actor, float(entry["yaw"]))
		return actor
	var npc: Node3D = ModelKit.character(str(entry["model"]))
	ModelKit.tint(npc, entry["tint"] as Color)
	ModelKit.place(self, npc, pos, float(entry["yaw"]), TownPlayer.MODEL_SCALE * float(entry.get("scale", 1.0)))
	var animation: AnimationPlayer = ModelKit.animation_player(npc)
	if animation != null and not animation.has_animation(anim_name):
		anim_name = "Idle"
	if animation != null and animation.has_animation(anim_name):
		animation.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
		animation.play(anim_name)
		animation.seek(randf() * 1.5)
	return npc


## Strollers walk and their talk spots follow them; a painted NPC shows its TALK pose while the hero talks to them.
var _stroller_spots: Array[ZoneSpot] = []
var _stroller_spots_count: int = -1


func _update_sprite_npcs(delta: float) -> void:
	if npc_hp != null and npc_hp.target == null:
		npc_hp.target = player
	var talking: bool = dialogue != null and dialogue.active
	if not talking:
		_talking_id = ""
	for id: Variant in _npcs.keys():
		var actor: SpriteActor = _npcs[id] as SpriteActor
		if actor != null:
			actor.talking = talking and str(id) == _talking_id
	Hitch.start("zone.strollers")
	for stroller: SpriteStroller in _strollers:
		stroller.frozen = talking and _npcs.get(_talking_id) == stroller
		stroller.tick(delta, player.position)
	Hitch.stop("zone.strollers")
	# Performance pass Oct 25: the spots that follow a strolling NPC, found again only when the spot list changes.
	if _stroller_spots_count != spots.size():
		_stroller_spots_count = spots.size()
		_stroller_spots.clear()
		for spot: ZoneSpot in spots:
			if _npcs.get(str(spot.data.get("npc", ""))) is SpriteStroller:
				_stroller_spots.append(spot)
	for spot: ZoneSpot in _stroller_spots:
		var moving: SpriteStroller = _npcs.get(str(spot.data.get("npc", ""))) as SpriteStroller
		if moving != null:
			spot.position = moving.world_position()
			var head: Vector3 = MarkerAnchor.head(moving)  # Nov 28 (Part A.1): over the head's visible middle
			spot.marker.position.x = head.x if head != Vector3.INF else spot.position.x
			spot.marker.position.z = head.z if head != Vector3.INF else spot.position.z
			spot.plate.position = spot.marker.position + Vector3(0.0, 0.34, 0.0)


func _add_spot(id: String, title: String, pos: Vector3, radius: float, prompt: String, npc: bool = false, kind: String = "zone", data: Dictionary = {}) -> ZoneSpot:
	var spot: ZoneSpot = ZoneSpot.new()
	spot.id = id
	spot.title = title
	spot.position = pos
	spot.radius = radius
	# Overnight Oct 30-31 (mid-game critic #7): a zone's shopkeeper answers E from as far as their bark carries, as in Crosspath
	# (TownScene.VENDOR_REACH). The Capital's dealer (the black market) keeps its reach.
	if kind.begins_with("vendor") and def.id != CapitalZone.ID:
		spot.radius = maxf(radius, TownScene.VENDOR_REACH)
	spot.prompt = prompt
	spot.is_npc = npc
	spot.kind = kind
	spot.data = data
	var ground: float = builder.height_at(pos)
	if not bool(data.get("hidden", false)):
		match kind:
			"mini_dungeon", "main_dungeon":
				spot.beacon = StyleBeacon.build(self, Vector3(pos.x, ground, pos.z), Color(1.0, 0.78, 0.4), 5.0, 0.12)
			"exit":
				spot.beacon = StyleBeacon.build(self, Vector3(pos.x, ground, pos.z), Color(0.8, 0.9, 1.0), 4.0, 0.08)
	var marker: MeshInstance3D = MeshInstance3D.new()
	var mesh: PrismMesh = PrismMesh.new()
	mesh.size = Vector3(0.2, 0.3, 0.2)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = UIStyle.GOLD
	material.emission_enabled = true
	material.emission = UIStyle.GOLD
	material.emission_energy_multiplier = 1.6
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = material
	marker.mesh = mesh
	marker.rotation_degrees.x = 180.0
	spot.label_height = NpcSprites.label_height(_npcs.get(str(data.get("npc", ""))) as Node, 0.0) if npc else 0.0
	# Fable Nov 20 (Part 5.2): the marker's height is the ground's plus the head's, once. `pos` already stands on the ground, so on high
	# ground (the Gainlands' plateau, 4 m up) the ground was counted twice until the hero came near, and every quest mark made before
	# that floated 4 m and more over the head it belonged to.
	marker.position = Vector3(pos.x, ground + (spot.label_height if spot.label_height > 0.0 else (1.45 if npc else 1.7)), pos.z)
	# Nov 28 (Part A.1): an NPC's talk spot stands where the player stands (Sous-Chef Tarragon's 0.9 m to his side); the marker, the quest mark
	# and the name label hang over the NPC's own head (`MarkerAnchor`), centred on the figure.
	spot.figure = _npcs.get(str(data.get("npc", ""))) as Node3D if npc else null
	if spot.figure != null and is_instance_valid(spot.figure) and spot.figure.is_inside_tree():
		marker.position = MarkerAnchor.head(spot.figure) + Vector3(0.0, NpcSprites.LABEL_GAP, 0.0)
		spot.label_height = marker.position.y - ground
	add_child(marker)
	spot.marker = marker
	var plate: Label3D = Label3D.new()
	# Playtest v0.4.0 Part A: names are screen UI now (`NpcLabels`); the plate stays as an empty anchor so the old fade code is harmless.
	plate.text = ""
	plate.visible = false
	if npc and not bool(data.get("hidden", false)) and not bool(data.get("no_plate", false)):
		_label_spot.call_deferred(spot, marker)
	elif data.has("place_label"):
		_place_label.call_deferred(marker, str(data["place_label"]), id)
	plate.font = UIStyle.font_title()
	plate.font_size = 46
	plate.pixel_size = 0.0045
	plate.outline_size = 14
	plate.outline_modulate = Color(0.04, 0.07, 0.07, 0.95)
	plate.modulate = UIStyle.PARCHMENT
	plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plate.no_depth_test = true
	plate.position = marker.position + Vector3(0, 0.34, 0)
	add_child(plate)
	spot.plate = plate
	if bool(data.get("hidden", false)):
		marker.visible = false
		plate.visible = false
	if bool(data.get("no_plate", false)):
		# a spot whose place carries its own pictogram (the House of Gains gate): the marker stays, the lettered plate never shows (the HUD prompt names it)
		plate.visible = false
		plate.modulate.a = 0.0
	spots.append(spot)
	_apply_quiet(spot)
	return spot


## Dec 16 (Part A2): a spot that works but is not pointed out yet (the Capital's Old Service Tunnels until Kestrel speaks of them): no
## marker, no glow, no map entry, no quest arrow. A zone overrides this; `refresh_quiet_spots` re-reads it when the answer may have changed.
func _spot_quiet(_spot: ZoneSpot) -> bool:
	return false


func _apply_quiet(spot: ZoneSpot) -> void:
	spot.quiet = _spot_quiet(spot)
	var shown: bool = not spot.quiet and not bool(spot.data.get("hidden", false))
	if spot.marker != null and is_instance_valid(spot.marker):
		spot.marker.visible = shown
	if spot.beacon != null and is_instance_valid(spot.beacon):
		spot.beacon.visible = shown


func refresh_quiet_spots() -> void:
	for spot: ZoneSpot in spots:
		if spot.quiet != _spot_quiet(spot):
			_apply_quiet(spot)


func _build_spots() -> void:
	for entry: Dictionary in def.spots:
		var pos: Vector3 = builder.anchor(str(entry["anchor"])) + (entry["offset"] as Vector3)
		var spot: ZoneSpot = _add_spot(str(entry["id"]), str(entry["title"]), pos, float(entry["radius"]), str(entry["prompt"]), entry.has("npc"), str(entry["kind"]), entry)
		if spot.kind == "reward_chest":
			_build_reward_chest(spot)


# ---- The zone's reward chest (Fable Nov 16c) ---------------------------------------------------------------------


## Where the reward chest stands from its spot (the hero stands on the spot, the chest just north of it), and how much bigger than a hidden chest it is.
const REWARD_CHEST_OFFSET: Vector3 = Vector3(0.0, 0.0, -1.5)
const REWARD_CHEST_SCALE: float = 2.4

## The zone's reward chest (null in a zone without one).
var reward_chest_node: Node3D


## Fable Nov 16c (Part 1): the three one-time puzzles (the Gainlands' hamster-wheel Power Grid, the Buffet's Mystery Stew Pot, the Dump's Seed
## Shrine) are gone; each one's one-time reward (`ZoneDef.puzzle_equipment_id`, flag `flag_puzzle_solved`) lies in a chest at the same spot.
## A save that solved the puzzle finds the chest open and empty.
func _build_reward_chest(spot: ZoneSpot) -> void:
	var chest: Node3D = ModelKit.dungeon_prop("chest_gold")
	chest.name = "RewardChest"
	add_child(chest)
	var pos: Vector3 = spot.position + REWARD_CHEST_OFFSET
	chest.position = Vector3(pos.x, builder.height_at(pos), pos.z)
	chest.scale = Vector3.ONE * ChestKit.SCALE * REWARD_CHEST_SCALE
	builder.add_blocker(pos, ChestKit.FOOTPRINT * REWARD_CHEST_SCALE)
	reward_chest_node = chest
	if Session.flag(def.flag_puzzle_solved):
		ChestKit.set_open(chest, true)
		spot.prompt = "Look in the chest"
		if spot.marker != null:
			spot.marker.visible = false


func _open_reward_chest(spot: ZoneSpot) -> void:
	if reward_chest_node != null:
		player.face(reward_chest_node.position)
	if Session.flag(def.flag_puzzle_solved):
		hud.toast("The chest is empty. You have already taken what was in it.", UIStyle.PARCHMENT)
		return
	Session.set_flag(def.flag_puzzle_solved)
	Audio.sfx(&"chest_open")
	ChestKit.open_animated(reward_chest_node)
	var piece: EquipmentData = Session.content.equipment_piece(def.puzzle_equipment_id)
	if piece != null and Session.grant_equipment(piece):
		# Fable Nov 21 (Part 5.5): the reward box, which waits for a click (it was a line that faded: the Head Chef's Ladle "only flashed")
		Session.queue_reward_box(spot.title, "The chest holds a piece of gear.", 0, 0, [piece.id] as Array[String], "NEW GEAR!")
	else:
		hud.toast("The chest is empty.", UIStyle.PARCHMENT)
	spot.prompt = "Look in the chest"
	if spot.marker != null:
		spot.marker.visible = false
	Session.refresh_quests()
	Session.save_game()


# ---- The Beefcake Rift Express (brief 10b) -----------------------------------------------------------------------


## The zone's Rift Station beside its hub: a squat-rack frame with a torn-open rift, a Beefcake operator, and a spot to use it.
func _build_fast_travel() -> void:
	if not builder.has_anchor(FastTravel.ANCHOR):
		return
	var travel: StoryText = StoryText.shared()
	var pos: Vector3 = builder.anchor(FastTravel.ANCHOR)
	pos.y = builder.height_at(pos)
	_station = FastTravelStation.new()
	add_child(_station)
	_station.position = pos
	_station.build(travel.get_lines("travel.sign.zone"), Session.fast_travel_unlocked(def.id))
	if _station_layer() != 1:
		_station.set_render_layer(_station_layer())
	if _station_layer() == 1:
		StyleBeacon.build(self, pos, _station_beacon_color(), 6.0, 0.18)
	builder.add_blocker(pos, 1.3)
	var rip: Dictionary = NpcSprites.rift_operator()
	var operator: Node3D = rip["node"] as Node3D
	var operator_pos: Vector3 = pos + _rift_operator_offset()
	ModelKit.place(self, operator, operator_pos, _rift_operator_yaw(), TownPlayer.MODEL_SCALE * float(rip["scale"]))
	var animation: AnimationPlayer = ModelKit.animation_player(operator)
	if animation != null and animation.has_animation("Idle"):
		animation.play("Idle")
		animation.seek(randf() * 1.5)
	_npcs["rift_operator"] = operator
	if npc_hp == null:
		npc_hp = NpcHp.new()
		npc_hp.target = player
		add_child(npc_hp)
	if npc_hp != null:
		npc_hp.register(operator, _rift_operator_yaw())  # Overnight Nov 19 (Part 8.1): Rip turns to the hero in every zone
	builder.add_blocker(operator_pos, 0.35)
	_add_spot("rift_station", travel.text("travel.title"), pos + Vector3(0.0, 0.0, 1.6), 2.0, travel.text("travel.prompt"), false, "rift_station")


## Where Rip, the Rift Express operator, stands from the station, and which way he faces (a zone whose dressing crowds that spot overrides them).
func _rift_operator_offset() -> Vector3:
	return Vector3(-2.4, 0.0, 0.8)


func _rift_operator_yaw() -> float:
	return 50.0


## The light pillar colour over the Rift Express (a zone with its own accent colour overrides it).
func _station_beacon_color() -> Color:
	return Color(0.55, 0.95, 1.0)


## The visual layer of the station (the Capital puts its underground hideout on layer 2).
func _station_layer() -> int:
	return 1


func _rift_operator() -> String:
	return StoryText.shared().text("travel.operator.%s" % def.id)


## Reaching the zone's town (walking up to its station) unlocks the station for good.
func _update_station() -> void:
	if _station == null or Session.fast_travel_unlocked(def.id) or _locked or dialogue.active or _fainting:
		return
	var offset: Vector3 = player.position - _station.position
	if Vector2(offset.x, offset.z).length() > FastTravel.UNLOCK_RADIUS:
		return
	if Session.unlock_fast_travel(def.id):
		_station.set_active(true)
		Audio.sfx(&"level_up")
		_say(_rift_operator(), StoryText.shared().get_lines("travel.unlock.%s" % def.id))


func _show_rift_arrival() -> void:
	if not dialogue.active:
		_say(_rift_operator(), StoryText.shared().get_lines("travel.arrive.%s" % def.id))


func _use_rift_station() -> void:
	var travel: StoryText = StoryText.shared()
	_face_npc("rift_operator")
	if Session.unlock_fast_travel(def.id):
		_station.set_active(true)
	var met: StringName = StringName("rift_met_%s" % def.id)
	var lines: Array[String] = travel.get_lines("travel.return.zone")
	if not Session.flag(met):
		Session.set_flag(met)
		lines = travel.get_lines("travel.intro.final" if def.id == CapitalZone.ID else "travel.intro.zone")
	_say(_rift_operator(), lines, _open_rift_screen)


func _open_rift_screen() -> void:
	var screen: FastTravelScreen = FastTravelScreen.new()
	screen.here = def.id
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)
	screen.destination_chosen.connect(func(station_id: String) -> void:
		_close_overlay()
		_locked = true
		RiftTrip.run(self, _overlay_layer, dialogue, _station, _rift_operator(), station_id))


func _build_enemies() -> void:
	var run: ZoneRun = Session.zone_run
	var index: int = 0
	for spawn: Dictionary in builder.enemy_spawns():
		var instance_id: String = str(spawn.get("id", "%s_%d" % [str(spawn["type"]), index]))
		index += 1
		if run.is_defeated(instance_id):
			continue
		var enemy: ZoneEnemy = ZoneEnemy.new()
		add_child(enemy)
		enemy.setup(ZoneEnemies.info(def.id, str(spawn["type"])), instance_id, spawn["home"] as Vector3, float(spawn["patrol"]), builder, player, _grade_enemy)
		# Fable pass Nov 1 (Part 5): a freed zone's hostile roamers stand down (touch-damage ones wander, no chase, no hit).
		enemy.peaceful = ZoneEnemies.is_peaceful(def.id, str(spawn["type"]), ZoneEnemies.is_freed(def.id, Session.flags))
		if float(spawn.get("guard", 0.0)) > 0.0:
			enemy.make_guard(float(spawn["guard"]), int(spawn.get("escorts", 0)))  # a road guard (the Gainlands' middle road, v2 Part G)
		enemy.touched.connect(_on_enemy_touched)
		enemies.append(enemy)
	_ensure_exit_roamer(run)


## Fix pass Nov 7 (item 7, C2b F6): a roaming foe within sight of the hub's exit, so a player arriving in a zone sees a fight to take on
## foot at once. Only when no roamer already lives within EXIT_ROAMER_SIGHT of the exit; the zone's most common roamer type, a few metres in
## from the exit on walkable ground. The Capital (no roamers of its own here) is left alone.
const EXIT_ROAMER_SIGHT: float = 32.0  # Fable Nov 14: 22 -> 32 with the 20 m entrance rule (the roamer lives 23.5-29 m out)
const EXIT_ROAMER_ID: String = "exit_roamer"


func _ensure_exit_roamer(run: ZoneRun) -> void:
	if def.id == CapitalZone.ID or run == null or run.is_defeated(EXIT_ROAMER_ID):
		return
	# Fable Nov 12 (Part 2.7): once beaten it stays beaten (the wayfinding critic met it on every one of 20 entries; the zone's own roamers
	# still return with each visit).
	if Session.flag(StringName("exit_roamer_beaten_%s" % def.id)):
		return
	var spawns: Array = builder.enemy_spawns()
	if spawns.is_empty():
		return
	var exit_pos: Vector3 = Vector3.INF
	for spot: ZoneSpot in spots:
		if spot.kind == "exit":
			exit_pos = spot.position
			break
	if exit_pos == Vector3.INF:
		return
	for enemy: ZoneEnemy in enemies:
		if Vector2(enemy.global_position.x - exit_pos.x, enemy.global_position.z - exit_pos.z).length() <= EXIT_ROAMER_SIGHT:
			return
	# Fable Nov 14 (Part 3.3): 20 m in from the exit is the hub itself in three zones, so the roamer must also stand clear of every person
	# and service there; where nowhere fits, the zone gets no exit roamer (its own roamers are further in).
	var people: Array[Vector3] = []
	for spot: ZoneSpot in spots:
		if spot.kind in EXIT_ROAMER_KEEPS_OFF:
			people.append(spot.position)
	var home: Vector3 = exit_roamer_home(exit_pos, player.position if player != null else exit_pos, func(at: Vector3) -> bool: return builder.is_walkable(at, 0.5) and exit_roamer_clear_of(at, people))
	if home == Vector3.INF:
		return
	var enemy: ZoneEnemy = ZoneEnemy.new()
	add_child(enemy)
	enemy.setup(ZoneEnemies.info(def.id, most_common_type(spawns)), EXIT_ROAMER_ID, home, EXIT_ROAMER_PATROL, builder, player, _grade_enemy)
	enemy.peaceful = ZoneEnemies.is_peaceful(def.id, most_common_type(spawns), ZoneEnemies.is_freed(def.id, Session.flags))
	enemy.touched.connect(_on_enemy_touched)
	enemies.append(enemy)


## The roamer type most of `spawns` use (ties: the first seen). Pure.
static func most_common_type(spawns: Array) -> String:
	var counts: Dictionary = {}
	var best: String = ""
	for spawn: Variant in spawns:
		var kind: String = str((spawn as Dictionary).get("type", ""))
		counts[kind] = int(counts.get(kind, 0)) + 1
		if best == "" or int(counts[kind]) > int(counts[best]):
			best = kind
	return best


## Overnight Nov 10-11 (Part 1.2, the exported-build critic's #2): no roamer camps a door. A roamer's wander area (home +/- patrol) stays at
## least this far from every dungeon door, gate and zone exit; `tests/world/test_roamer_doors_nov11.gd` checks every zone's spawn table.
const ROAMER_DOOR_CLEARANCE: float = 10.0
## Fable Nov 14 (Part 3.3, the owner's playtest: the junk gull flock at the Verdant Dump's entrance): no roamer's wander area comes within
## this of the arrival point or of a zone entrance or exit, in any zone. The same test checks it.
const ROAMER_ENTRANCE_CLEARANCE: float = 20.0
const EXIT_ROAMER_PATROL: float = 3.0
## The exit roamer's home keeps this far from every person and service of the hub (its 3 m patrol plus a touch radius and room to talk).
const EXIT_ROAMER_PEOPLE_CLEARANCE: float = 9.0
const EXIT_ROAMER_KEEPS_OFF: Array[String] = ["quest_npc", "vendor_npc", "heal", "rift_station", "quiz", "freed_npc", "shrine", "puzzle", "reward_chest", "main_dungeon", "mini_dungeon", "giant_chest", "vault_lever", "hob"]


static func exit_roamer_clear_of(at: Vector3, people: Array[Vector3]) -> bool:
	for person: Vector3 in people:
		if Vector2(at.x - person.x, at.z - person.z).length() < EXIT_ROAMER_PEOPLE_CLEARANCE:
			return false
	return true


## Where the exit roamer lives: 23.5-29 m from the exit toward the arrival point (the hub side), then round it, on walkable ground and as
## far from the arrival point too, so its 3 m patrol keeps ROAMER_ENTRANCE_CLEARANCE from both. INF when nowhere fits. Pure.
static func exit_roamer_home(exit_pos: Vector3, toward: Vector3, walkable: Callable) -> Vector3:
	var inward: Vector3 = Vector3(toward.x - exit_pos.x, 0.0, toward.z - exit_pos.z)
	inward = inward.normalized() if inward.length() > 0.5 else Vector3.FORWARD
	# Overnight Nov 10-11 (Part 1.2): 14-17 m out, so with its 3 m patrol it never comes within ROAMER_DOOR_CLEARANCE of the exit spot (which
	# sits up to 0.8 m off the anchor; it was 9-15 m).
	var keep: float = ROAMER_ENTRANCE_CLEARANCE + EXIT_ROAMER_PATROL + 0.5
	for distance: float in [keep, keep + 1.5, keep + 3.5, keep + 5.5, keep + 7.5]:
		for degrees: float in [0.0, 25.0, -25.0, 50.0, -50.0, 80.0, -80.0, 100.0, -100.0]:
			var at: Vector3 = exit_pos + inward.rotated(Vector3.UP, deg_to_rad(degrees)) * distance
			if Vector2(at.x - toward.x, at.z - toward.z).length() < keep - 0.5:
				continue
			if bool(walkable.call(at)):
				return Vector3(at.x, 0.0, at.z)
	return Vector3.INF


func _build_camera() -> void:
	_camera = Camera3D.new()
	_camera.fov = 38.0
	add_child(_camera)
	_camera.current = true
	_camera.position = player.position + CameraRig.shape(camera_offset)
	_camera.look_at(player.position + Vector3(0, 0.4, 0), Vector3.UP)
	style_rig = StyleRig.install(self, _style_preset(), _camera, player, 0.0 if _screenshot_args.has("nocull") else CULL_DISTANCE)  # Overnight Nov 18: --nocull for the whole-map plan shots
	if style_rig != null:
		style_rig.set_outline_floor(_outline_floor())
	LoadTiming.detail("zone: StyleRig")
	if style_rig != null:
		look_rig = WorldLookRig.install(self, _camera, player, style_rig, builder)
		LoadTiming.detail("zone: look rig")
	if style_rig != null and style_rig.ambience != null:
		style_rig.ambience.focus(0.5, 1.6)
	if style_rig != null:
		_dress_zone()
		LoadTiming.detail("zone: dressing")
		_paint_zone()
		LoadTiming.detail("zone: painted")


## Overnight Oct 18, Phase 2 cycle 5: the first time a hero walks into a zone whose debuff hits their own Path, a longer toast says so and
## names the zone that favours their Path (shown after the arrival card; once per hero per zone).
func _warn_rival_path() -> void:
	if Session.profile == null:
		return
	var key: StringName = StringName("rival_warned_" + def.id)
	var text: String = ZoneEffects.rival_warning(def.id, Session.deck_main_path())  # Dec 4: the deck you play, not the Path you started on
	if text.is_empty() or Session.flag(key):
		return
	Session.set_flag(key)
	while SceneManager.busy:
		await get_tree().process_frame
	await get_tree().create_timer(4.6).timeout
	if is_inside_tree() and hud != null:
		Audio.sfx(&"enemy_alert", -10.0)
		hud.toast(text, UIStyle.GOLD, 6.0)


func _build_ui() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var host: Control = UIKit.layer_host(layer)
	host.add_child(UIKit.vignette(0.7))
	_flash = ColorRect.new()
	_flash.color = Color(0.9, 0.05, 0.05, 0.0)
	UIKit.full_rect(_flash)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.name = "Flash"
	host.add_child(_flash)
	hud = TownHud.new()
	host.add_child(hud)
	hud.character_pressed.connect(_open_character_screen)
	hud.deck_pressed.connect(_open_deck_builder)
	hud.quests_pressed.connect(_open_quest_log)
	hud.wardrobe_pressed.connect(_open_wardrobe)
	hud.packs_pressed.connect(_open_packs)
	EventBus.quest_notice.connect(_on_quest_notice)
	EventBus.flag_set.connect(_on_flag_set)
	hp_bar = ZoneHpBar.new()
	hp_bar.position = Vector2(790, 24)
	host.add_child(hp_bar)
	_banner = UIKit.label("", &"TitleLabel", 54, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	_banner.position = Vector2(360, 190)
	_banner.size = Vector2(1200, 80)
	_banner.modulate.a = 0.0
	host.add_child(_banner)
	dialogue = DialogueBox.new()
	host.add_child(dialogue)
	dialogue.stand_behind(hud)
	minimap = MinimapHud.new()
	host.add_child(minimap)
	minimap.setup(def.id, builder, player, _collect_pois)
	minimap.full_map_requested.connect(_open_full_map)
	quest_markers = QuestMarkerLayer.install(self, def.id, _camera, _resolve_marker_spot, host)
	quest_markers.hush = func() -> bool: return _locked or (dialogue != null and dialogue.active)  # Dec 8 (Part C1): no arrows over a conversation
	# Fable pass Nov 10 (Part 1.6): the goal arrows follow a walkable route over this zone's ground, and the map's goal rows name their area
	quest_markers.set_routing(_route_walkable, _route_through_gates, builder.map_bounds(), _route_grid(), _route_budget_usec())
	quest_markers.area_namer = func(at: Vector3) -> String:
		var names: Array[String] = builder.area_at(at)
		return names[1] if names.size() > 1 else ""
	var overlay_canvas: CanvasLayer = CanvasLayer.new()
	overlay_canvas.layer = 8
	add_child(overlay_canvas)
	_overlay_layer = UIKit.layer_host(overlay_canvas)


## Fable pass Nov 10 (Part 1.1): the quest markers' spot lookup: this zone's spots (a spot already used up - a pickup taken this visit, an
## animal herded, a wheel crew freed - answers {} so its marker drops), plus two groups: every live hostile roamer (`QuestMarkers.SPOT_ROAMERS`,
## "roamers": they move, so the layer follows them) and every hidden stash still shut (`QuestMarkers.SPOT_CHESTS`, "chests").
func _resolve_marker_spot(spot_id: String) -> Dictionary:
	if spot_id == QuestMarkers.SPOT_ROAMERS or spot_id == QuestMarkers.SPOT_ROAMERS_WEST:
		var roamers: Array[Dictionary] = []
		for enemy: ZoneEnemy in enemies:
			if not is_instance_valid(enemy) or not enemy.is_inside_tree() or not enemy.visible or enemy.peaceful:
				continue
			# Nov 18 evening (Part 3.1): only the roamers a quest counts - duel foes of the area's everyday types; never the hazards that only
			# hurt on contact (the D.N.A.'s couriers were marked for Kyle's Hall Monitor), the elites, bosses or blockers
			if enemy.info == null or enemy.info.kind != ZoneEnemyInfo.Kind.BATTLE or not ZoneQuestDefinitions.is_ordinary(def.id, enemy.info.id, enemy.instance_id):
				continue
			if spot_id == QuestMarkers.SPOT_ROAMERS_WEST and not DnaZone.is_west_wing(enemy.instance_id):
				continue
			roamers.append({"pos": enemy.position, "top": 1.6, "title": enemy.info.display_name if enemy.info != null else "A roaming enemy", "key": enemy.instance_id})
		return QuestMarkerLayer.group(roamers, true)
	if spot_id == QuestMarkers.SPOT_CHESTS:
		var stashes: Array[Dictionary] = []
		var chests: Dictionary = builder.chest_positions() if builder != null else {}
		for id: String in chests.keys():
			if Session.found_secret(_chest_secret(id)):
				continue
			stashes.append({"pos": chests[id] as Vector3, "top": 1.2, "title": "A hidden stash", "key": id})
		return QuestMarkerLayer.group(stashes)
	for spot: ZoneSpot in spots:
		if spot.id == spot_id and (_marker_spot_done(spot) or spot.quiet):
			return {}
	var found: Dictionary = QuestMarkerLayer.resolve_in(spots, spot_id)
	if found.is_empty() and builder != null and builder.has_anchor(spot_id):
		# a layout anchor with no spot of its own (the Dump's junk barricade): the marker stands on the anchor
		var at: Vector3 = builder.anchor(spot_id)
		at.y = builder.height_at(at) if builder.has_method("height_at") else at.y
		found = {"pos": at, "top": 1.6, "title": spot_id.replace("_", " ").capitalize()}
	return found


## True when the thing at this spot is already taken or done (no marker for it): the zones override it for their pickups and animals.
func _marker_spot_done(_spot: ZoneSpot) -> bool:
	return false


## Fable pass Nov 10 (Part 1.6): the ground the goal arrows route over - what the hero can walk now, less what hurts (a zone with a river or
## a stream narrows it to the crossings)...
func _route_walkable(at: Vector3) -> bool:
	return builder.is_walkable(at, ROUTE_BODY)


## The body the routes keep clear of props: wider than the hero's own, so the dotted line never grazes a fountain the hero then stops against
## (the exported-build critic walked the line into the Soup Fountain).
const ROUTE_BODY: float = 0.6


## ...and the same with the zone's gates counted open (an ungrown vine bridge, a shut golem gate, a junk barricade), so where a gate shuts
## the road the arrow leads to the gate, where the sign and the gatekeeper say what opens it.
func _route_through_gates(at: Vector3) -> bool:
	return _route_walkable(at)


## Overnight Nov 10-11 (Part 2.1, inbox 11): the route grid (m) and the planning budget per frame (usec) for this zone's arrows; a big zone
## with a long failing strict search (the Dump) plans coarser and with more of each frame so the arrow follows the route within a second.
func _route_grid() -> float:
	return RouteGuide.STEP


func _route_budget_usec() -> int:
	return RouteGuide.BUDGET_USEC


# ---- Frame update ----------------------------------------------------------------------------


func _process(delta: float) -> void:
	_time += delta
	_aim_arrow_signs(delta)
	_invulnerable = maxf(0.0, _invulnerable - delta)
	# Batch 15 pass (Part 3.2): the grace period after an arrival counts only while the hero can move. On a real entry the arrival card,
	# the fade and any first conversation ran it out before the player had control, so a roamer could hit at once.
	if _world_active():
		_spawn_grace = maxf(0.0, _spawn_grace - delta)
	if _world_active():
		_scene_cooldown = maxf(0.0, _scene_cooldown - delta)
	Hitch.start("zone.camera")
	_update_camera(delta)
	Hitch.stop("zone.camera")
	Hitch.start("zone.visibility")
	builder.update_visibility(player.position)
	Hitch.stop("zone.visibility")
	Hitch.start("zone.process")
	_zone_process(delta)
	Hitch.stop("zone.process")
	Hitch.start("zone.soundscape")
	_update_soundscape(delta)
	Hitch.stop("zone.soundscape")
	var world_active: bool = _world_active()
	if world_active and not Session.pending_draft_result.is_empty():
		# Draft mode: back from a draft fight - the table opens again on the result
		var draft_result: Dictionary = Session.pending_draft_result
		Session.pending_draft_result = {}
		_open_draft(draft_result)
		world_active = false
	elif world_active and not Session.pending_popups.is_empty() and not _screenshot_args.has("nopopups"):  # --nopopups: a shot of the place, not of the reward pop-ups its flags queue
		var popup: RewardPopup = RewardPopup.make(Session.pending_popups.pop_front() as RewardSummary)
		_open_overlay(popup)
		popup.finished.connect(_close_overlay)
		world_active = false
	elif world_active and _scene_cooldown <= 0.0 and _play_pending_story_scene():
		world_active = false
	elif world_active and not Session.pending_level_ups.is_empty():
		var gained: Array[LevelData] = Session.pending_level_ups.duplicate()
		Session.pending_level_ups.clear()
		var screen: LevelUpScreen = LevelUpScreen.new()
		screen.setup(gained)
		_open_overlay(screen)
		screen.finished.connect(_close_overlay)
		world_active = false
	player.input_enabled = world_active and not player.airborne
	player.model.visible = _invulnerable <= 0.0 or int(_time * 14.0) % 2 == 0
	Hitch.start("zone.spots")
	for enemy: ZoneEnemy in enemies:
		enemy.active = world_active
		if _spawn_grace > 0.0 and enemy.cooldown < _spawn_grace:
			enemy.cooldown = _spawn_grace
	Hitch.stop("zone.spots")
	Hitch.start("zone.markers")
	# Performance pass Oct 25: a marker bobs and turns only while the camera can see it, and the name plate is written only when its fade
	# changes (setting a Label3D property every frame re-queued it for drawing).
	_near_timer -= delta
	if _near_timer <= 0.0 or _near_count != spots.size() or player.position.distance_to(_near_from) > 6.0:
		_refresh_near_spots()
	for spot: ZoneSpot in _near_spots:
		if bool(spot.data.get("hidden", false)) or spot.quiet:
			continue
		var distance: float = Vector2(player.position.x - spot.position.x, player.position.z - spot.position.z).length()
		var base_y: float = _spot_ground(spot) + (spot.label_height if spot.label_height > 0.0 else (1.45 if spot.is_npc else 1.7))
		if spot.figure != null and distance < MARKER_MOTION_RANGE and is_instance_valid(spot.figure):
			# Nov 28 (Part A.1): over the head's visible middle as the camera turns (a figure off the middle of its card)
			var head: Vector3 = MarkerAnchor.head(spot.figure)
			if head != Vector3.INF:
				spot.marker.position.x = head.x
				spot.marker.position.z = head.z
				base_y = head.y + NpcSprites.LABEL_GAP  # the figure's own floor (the D.N.A. office stands above the street)
				if _spot_shows_icon(spot):
					base_y += MarkerAnchor.ICON_CLEARANCE  # the name rises over the quest mark / talk bubble on the head
		if distance < MARKER_MOTION_RANGE and _camera.is_position_in_frustum(Vector3(spot.position.x, base_y, spot.position.z)):
			spot.marker.position.y = base_y + sin(_time * 2.4 + spot.position.x) * 0.07
			spot.marker.rotation_degrees.y += 60.0 * delta
		elif absf(spot.marker.position.y - base_y) > 0.08:
			spot.marker.position.y = base_y  # a spot that moved while far (a strolling NPC) keeps its marker at the right height
		if bool(spot.data.get("no_plate", false)):
			continue
		var alpha: float = clampf(1.0 - (distance - 2.4) / 1.6, 0.0, 1.0)
		if alpha != spot.plate.modulate.a:
			spot.plate.modulate.a = alpha
			spot.plate.outline_modulate.a = alpha
			spot.plate.visible = alpha > 0.02
	Hitch.stop("zone.markers")
	Hitch.start("zone.npcs")
	_update_sprite_npcs(delta)
	Hitch.stop("zone.npcs")
	Hitch.start("zone.prompts")
	_update_nearest()
	_update_chest_prompt()
	Hitch.stop("zone.prompts")
	Hitch.start("zone.banner")
	_update_area_banner()
	_update_station()
	Hitch.stop("zone.banner")


## Performance pass Oct 25: markers farther than this from the hero hold still (a 7 cm bob is a pixel or two out there; every moving marker
## re-sent its transform to the renderer each frame).
const MARKER_MOTION_RANGE: float = 32.0


## Performance pass Oct 25: the spots close enough to the hero to need a frame update (a moving marker or a fading plate), found 4 times a
## second; a far spot only has its marker kept at its ground height here (a strolling NPC's marker follows them).
var _near_spots: Array[ZoneSpot] = []
var _near_timer: float = 0.0
var _near_count: int = -1
const NEAR_SPOT_RANGE: float = MARKER_MOTION_RANGE + 8.0


var _near_from: Vector3 = Vector3(1.0e9, 0.0, 0.0)


func _refresh_near_spots() -> void:
	_near_timer = 0.25
	_near_count = spots.size()
	_near_from = player.position
	_near_spots.clear()
	for spot: ZoneSpot in spots:
		var distance: float = Vector2(player.position.x - spot.position.x, player.position.z - spot.position.z).length()
		if distance < NEAR_SPOT_RANGE:
			_near_spots.append(spot)
		elif spot.marker != null and not bool(spot.data.get("hidden", false)):
			var base_y: float = _spot_ground(spot) + (spot.label_height if spot.label_height > 0.0 else (1.45 if spot.is_npc else 1.7))
			if absf(spot.marker.position.y - base_y) > 0.08:
				spot.marker.position.y = base_y
			if spot.plate != null and spot.plate.visible and not bool(spot.data.get("no_plate", false)):
				spot.plate.modulate.a = 0.0
				spot.plate.outline_modulate.a = 0.0
				spot.plate.visible = false


## Performance pass Oct 25: the ground height under a spot, worked out again only when the spot moves (height_at is a layout query; the
## markers asked for it every frame).
func _spot_ground(spot: ZoneSpot) -> float:
	if spot.has_meta(&"ground_at") and (spot.get_meta(&"ground_at") as Vector3) == spot.position:
		return float(spot.get_meta(&"ground_y"))
	var y: float = builder.height_at(spot.position)
	spot.set_meta(&"ground_at", spot.position)
	spot.set_meta(&"ground_y", y)
	return y


## Oct 21: a story scene waiting in this zone (pending_story_scene), played as soon as the hero is free. True when one started.
func _play_pending_story_scene() -> bool:
	var scene: String = pending_story_scene()
	if scene.is_empty():
		return false
	_scene_cooldown = 1.0
	StoryScenePlayer.play(dialogue, scene)
	return true


## The story scene waiting for the hero here: the lieutenant who fled this freed zone (Lieutenants.fled_scene). The Capital adds its own.
func pending_story_scene() -> String:
	return Lieutenants.fled_scene(def.id, Session.flags)


func _world_active() -> bool:
	return not _locked and not dialogue.active and not _fainting


## Overnight Oct 23 (boss entrances): the camera pushes in before an elite's or lieutenant's fight (1 = normal).
var _battle_push: float = 1.0


const CAMERA_GROUND_CLEARANCE: float = 1.1


## The height of whatever ground lies under the lens at `p` (a zone with land beyond its walkable map - the Capital's rim - overrides it).
func _camera_ground(p: Vector3) -> float:
	return builder.height_at(p) if builder != null else 0.0


func _update_camera(delta: float) -> void:
	# Overnight Nov 2-3, Part 5: the Capital's city camera (Raised / Low) shapes its own offset, trails a little in Low and pulls in out of buildings
	var target: Vector3 = player.position + CityCamera.shape(camera_offset) * _battle_push
	if CityCamera.mode() == CityCamera.LOW:
		target = CityCamera.pull_in(player.position, target, _camera_blocked)
	# Fable Nov 12 (art critic #9, the Resistance Camp on the Low camera): the lens never sinks into rising ground behind the hero - it showed
	# the terrain from underneath. It rides CAMERA_GROUND_CLEARANCE over the ground where it stands.
	target.y = maxf(target.y, _camera_ground(target) + CAMERA_GROUND_CLEARANCE)
	target = _camera_soft_bounds(target)
	# Dec 16 (Part A1): once more after the bounds - they may slide the lens to a spot the clamp above never looked at (the Capital's
	# south edge pulled it in over the rim's rise, and the view came from under the ground)
	target.y = maxf(target.y, _camera_ground(target) + CAMERA_GROUND_CLEARANCE)
	_camera.position = _camera.position.lerp(target, 1.0 - exp(-CityCamera.follow_rate() * delta))
	_camera.rotation_degrees = Vector3(-atan2(camera_offset.y, camera_offset.z) * 180.0 / PI, 0.0, 0.0)
	if _cam_shake_time > 0.0:
		_cam_shake_time = maxf(0.0, _cam_shake_time - delta)
		_camera.position += Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * _cam_shake_power * 0.14 * minf(1.0, _cam_shake_time * 3.0)


## Fable Nov 16c: the world height below which the outline pass draws nothing (the Buffet: just under its gravy). Far below by default.
func _outline_floor() -> float:
	return -100000.0


## Batch 15 pass (Part 3.3): a zone may hold the camera's target back from a wall the hero hugs (the Capital's Crease), so the wall does
## not fill half the frame; the hero then stands off-centre. The default changes nothing.
func _camera_soft_bounds(target: Vector3) -> Vector3:
	return target


## Overnight Nov 2-3, Part 5: whether the camera's lens may not stand at ground point `p` (the city camera's pull-in): a building, not a
## prop's blocker (the occlusion fader handles those). A zone with a cell grid overrides it.
func _camera_blocked(_p: Vector3) -> bool:
	return false


## Signs (G-03 read spots) count as this much farther away, so any other spot in range wins the E.
const SIGN_YIELD: float = 3.0


## Fable pass Nov 1 (the play driver's `scene` line): the hero's position and every spot within 4 m with its distance and E reach.
func where_am_i() -> String:
	var pos: Vector3 = player.position
	var parts: PackedStringArray = []
	for spot: ZoneSpot in spots:
		var distance: float = Vector2(pos.x - spot.position.x, pos.z - spot.position.z).length()
		var body: Vector3 = npc_body_position(spot)
		if body.x < 1.0e8:
			distance = minf(distance, Vector2(pos.x - body.x, pos.z - body.z).length())
		if distance < 4.0:
			parts.append("%s %.1f/%.1f at (%.1f, %.1f)" % [spot.id, distance, spot.radius * StorybookScale.INTERACT_FACTOR, spot.position.x, spot.position.z])
	return "hero at (%.1f, %.1f); near: %s; E -> %s" % [pos.x, pos.z, ", ".join(parts) if not parts.is_empty() else "nothing", _near.id if _near != null else "-"]


## The spot E would use from `pos`: the closest one in reach; a sign counts as SIGN_YIELD farther, so it never steals the E from a spot beside it.
func _nearest_spot(pos: Vector3) -> ZoneSpot:
	var best: ZoneSpot = null
	var best_distance: float = 1e9
	var best_quest: ZoneSpot = null
	var best_quest_distance: float = 1e9
	# Performance pass Oct 25: only the spots near the hero (refreshed 4 times a second and after a jump; a far one cannot be in reach).
	var candidates: Array[ZoneSpot] = _near_spots if _near_count == spots.size() and pos.distance_to(_near_from) < 6.0 else spots
	for spot: ZoneSpot in candidates:
		var distance: float = Vector2(pos.x - spot.position.x, pos.z - spot.position.z).length()
		# Overnight Oct 31 - Nov 1 (postgame critic #2, late critic #14): an NPC's talk spot sits in front of them, so a hero standing at their
		# side got no prompt (Old Man Mountain, Captain Spotless). The NPC's own body counts as well.
		var body: Vector3 = npc_body_position(spot)
		if body.x < 1.0e8:
			distance = minf(distance, Vector2(pos.x - body.x, pos.z - body.z).length())
		var reach: float = spot.radius * StorybookScale.INTERACT_FACTOR
		if spot.kind == "sign":
			distance += SIGN_YIELD
			reach += SIGN_YIELD
		# Overnight Nov 10-11 (Part 1.7, the exported-build critic's #7): a person with a quest to give or take reaches a little further
		if _has_quest_business(spot):
			reach += QUEST_NPC_REACH_BONUS
		if distance <= reach and distance < best_distance:
			best = spot
			best_distance = distance
		if distance <= reach and _has_quest_business(spot) and (best_quest == null or distance < best_quest_distance):
			best_quest = spot
			best_quest_distance = distance
	# the quest NPC wins over a plaque, a sign or a prop in reach ("[E] Read the plaque" with Tarragon 2.8 m away); never over a door or an exit
	if best_quest != null and best != best_quest and best != null and best.kind in QUEST_NPC_BEATS:
		return best_quest
	return best


## Overnight Nov 10-11 (Part 1.7): the spot kinds a quest NPC in reach wins the E prompt from.
const QUEST_NPC_BEATS: Array[String] = ["plaque", "sign", "zone", "freed_npc"]
const QUEST_NPC_REACH_BONUS: float = 0.8


## True for a talk spot whose person has a quest to offer or to hand in right now.
func _has_quest_business(spot: ZoneSpot) -> bool:
	if not spot.is_npc or not spot.data.has("npc_name"):
		return false
	var npc_name: String = str(spot.data["npc_name"])
	return not Session.quests_offered_by(npc_name).is_empty() or not Session.quests_ready_for(npc_name).is_empty()


## Where the NPC a talk spot belongs to stands (a strolling NPC: where they walk), or x = 1e9 for a spot without one.
func npc_body_position(spot: ZoneSpot) -> Vector3:
	var npc: Node = _npcs.get(str(spot.data.get("npc", ""))) as Node
	if npc is SpriteStroller:
		return (npc as SpriteStroller).world_position()
	if npc is Node3D and is_instance_valid(npc):
		return (npc as Node3D).position
	return Vector3(1.0e9, 0.0, 0.0)


func _update_nearest() -> void:
	if _locked or dialogue.active or _fainting or player.airborne:
		hud.hide_prompt()
		_near = null
		return
	var best: ZoneSpot = _nearest_spot(player.position)
	if best != _near:
		_near = best
		if best != null:
			Audio.sfx(&"ui_tick", -10.0)
	if _near == null:
		if _chest_near.is_empty():
			hud.hide_prompt()
	else:
		hud.show_prompt("[E]  %s" % _prompt_for(_near))
	# Fable pass Nov 10 (Part 1.3): a prop between the lens and the person in reach dissolves (OcclusionFader.talk_focus)
	OcclusionFader.talk_focus = npc_body_position(_near) if _near != null and _near.data.has("npc") and npc_body_position(_near).x < 1.0e8 else Vector3.INF
	# Fable pass Nov 1 (Part 7): a clicked spot - talk once the walk brings it in reach (or drop it if the walk ended elsewhere).
	if _auto_spot != null and (_near == _auto_spot or not player.auto_walking):
		var target: ZoneSpot = _auto_spot
		_auto_spot = null
		player.stop_walking()
		if _near == target:
			_interact(target)


## Fable pass Nov 1 (Part 7): the visible spot whose marker is under `screen_pos` (within CLICK_PICK_RADIUS; the closest wins), or null.
var _auto_spot: ZoneSpot


func _spot_under(screen_pos: Vector2) -> ZoneSpot:
	var best: ZoneSpot = null
	var best_distance: float = CLICK_PICK_RADIUS
	for spot: ZoneSpot in spots:
		if bool(spot.data.get("hidden", false)) or spot.marker == null or not is_instance_valid(spot.marker) or spot.kind == "sign":
			continue
		var at: Vector3 = spot.marker.global_position
		if _camera.is_position_behind(at):
			continue
		var distance: float = _camera.unproject_position(at).distance_to(screen_pos)
		if distance <= best_distance:
			best = spot
			best_distance = distance
	return best


## How far E looks for a person to walk up to when nobody is in reach (metres).
const E_WALK_REACH: float = 6.0


## The nearest talkable person (a spot with an NPC) within `limit` metres whose body is on screen, or null.
func _nearest_talkable_in_view(limit: float) -> ZoneSpot:
	var best: ZoneSpot = null
	var best_distance: float = limit
	for spot: ZoneSpot in spots:
		if not spot.data.has("npc") or bool(spot.data.get("hidden", false)) or spot.marker == null or not is_instance_valid(spot.marker):
			continue
		var body: Vector3 = npc_body_position(spot)
		if body.x > 1.0e8:
			body = spot.position
		var distance: float = Vector2(player.position.x - body.x, player.position.z - body.z).length()
		if distance >= best_distance or _camera.is_position_behind(body) or not _camera.is_position_in_frustum(body + Vector3(0, 1.0, 0)):
			continue
		best = spot
		best_distance = distance
	return best


## Walks the hero to `spot` (stopping a little short, on the hero's side; an NPC's body counts) and talks on arrival.
func _walk_to_spot(spot: ZoneSpot) -> void:
	_auto_spot = spot
	var goal: Vector3 = spot.position
	var body: Vector3 = npc_body_position(spot)
	if body.x < 1.0e8:
		goal = body
	var toward: Vector3 = player.position - goal
	toward.y = 0.0
	var stop_at: Vector3 = goal + (toward.normalized() * minf(spot.radius * 0.6, toward.length()) if toward.length() > 0.01 else Vector3.ZERO)
	player.walk_to(stop_at)
	Audio.sfx(&"ui_tick", -14.0)


func _prompt_for(spot: ZoneSpot) -> String:
	return spot.prompt


## Hidden stashes: no marker, no plate - the prompt is the only tell, and only up close.
func _update_chest_prompt() -> void:
	if _locked or dialogue.active or _fainting or player.airborne:
		_chest_near = ""
		return
	var found: String = ""
	if _chest_spots.is_empty():
		_chest_spots = builder.chest_positions()  # Performance pass Oct 25: fixed for the visit (some zones built the dictionary every frame)
	var chests: Dictionary = _chest_spots
	for id: String in chests.keys():
		if Session.found_secret(_chest_secret(id)):
			continue
		var pos: Vector3 = chests[id] as Vector3
		if Vector2(player.position.x - pos.x, player.position.z - pos.z).length() <= HIDDEN_CHEST_RADIUS:
			found = id
			break
	if found != _chest_near:
		_chest_near = found
		if not found.is_empty():
			Audio.sfx(&"ui_tick", -10.0)
	if not found.is_empty():
		hud.show_prompt("[E]  Open the chest")


var _chest_spots: Dictionary = {}


## True when the hidden chest in reach is closer to the player than `spot` (so E opens the chest).
func _chest_closer_than(spot: ZoneSpot) -> bool:
	var chest: Vector3 = builder.chest_positions().get(_chest_near, Vector3.ZERO) as Vector3
	var to_chest: float = Vector2(player.position.x - chest.x, player.position.z - chest.z).length()
	var to_spot: float = Vector2(player.position.x - spot.position.x, player.position.z - spot.position.z).length()
	return to_chest <= to_spot


func _chest_secret(id: String) -> String:
	return "%s%s" % [def.secret_prefix, id]


func _update_area_banner() -> void:
	var area: Array[String] = builder.area_at(player.position)
	if area.is_empty() or area[0] == _area_id:
		return
	var arriving: bool = _area_id.is_empty()
	_area_id = area[0]
	# Dec 30 (Part C4): the zone's title card already names the place on arrival; the area's own line under it printed the name
	# twice ("THE GAINLANDS" over "THE GAINLANDS"). The first area is not announced, and never one named like the zone itself.
	if arriving or names_the_zone(area[1], def.display_name) or get_node_or_null("ZoneTitleCard") != null:
		return
	show_banner(area[1])


static func names_the_zone(area_name: String, zone_name: String) -> bool:
	return area_name.to_lower().trim_prefix("the ").strip_edges() == zone_name.to_lower().trim_prefix("the ").strip_edges()


func show_banner(text: String) -> void:
	_banner.text = text
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, 0.4)
	_banner_tween.tween_interval(1.6)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.8)


# ---- Input -----------------------------------------------------------------------------------


func _unhandled_input(event: InputEvent) -> void:
	# Controller support (Oct 26): a pad press meant for a focused menu control (the HUD menu) is not also a world action
	if UiInput.pad_focus_busy(event, self):
		return
	if _fainting:
		return
	if not _locked and not dialogue.active and UiInput.is_fresh_press(event):
		# Controller support (Oct 26): D-pad Up opens the HUD menu with its first entry focused
		if event.is_action_pressed(&"open_menu"):
			get_viewport().set_input_as_handled()
			hud.open_menu_focused()
			return
		if event.is_action_pressed(&"open_character"):
			get_viewport().set_input_as_handled()
			_open_character_screen()
			return
		if event.is_action_pressed(&"open_deck"):
			get_viewport().set_input_as_handled()
			_open_deck_builder()
			return
		if event.is_action_pressed(&"open_packs"):
			get_viewport().set_input_as_handled()
			_open_packs()
			return
		if event.is_action_pressed(&"open_wardrobe"):
			get_viewport().set_input_as_handled()
			_open_wardrobe()
			return
		if event.is_action_pressed(&"open_quests"):
			get_viewport().set_input_as_handled()
			_open_quest_log()
			return
		if event.is_action_pressed(&"open_map"):
			get_viewport().set_input_as_handled()
			_open_full_map()
			return
	if _locked or dialogue.active:
		return
	var interact: bool = event.is_action_pressed(&"interact")
	if interact and Time.get_ticks_msec() - dialogue.closed_msec < TownScene.REOPEN_GUARD_MS:
		get_viewport().set_input_as_handled()  # Fix pass Nov 7 (Part 5): the E that closed a conversation never reopens it
		return
	if interact:
		if not _chest_near.is_empty() and (_near == null or _chest_closer_than(_near)):
			get_viewport().set_input_as_handled()
			_open_chest(_chest_near)
			return
		if _near != null:
			get_viewport().set_input_as_handled()
			_interact(_near)
			return
		# Fable pass Nov 10 (Part 1.3, mid critic #3): E reaches as far as a click - with nobody in reach, the nearest person in view within
		# E_WALK_REACH is walked to and talked to on arrival, as a click on them would.
		var walk_target: ZoneSpot = _nearest_talkable_in_view(E_WALK_REACH)
		if walk_target != null:
			get_viewport().set_input_as_handled()
			_walk_to_spot(walk_target)
			return
	if event is InputEventMouseButton:
		var click: InputEventMouseButton = event as InputEventMouseButton
		if click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			if _near != null and _camera.unproject_position(_near.marker.position).distance_to(click.position) <= CLICK_PICK_RADIUS:
				get_viewport().set_input_as_handled()
				_interact(_near)
			else:
				# Fable pass Nov 1 (Part 7): a click on an NPC or a spot out of reach walks the hero there and talks on arrival.
				var target: ZoneSpot = _spot_under(click.position)
				if target != null:
					get_viewport().set_input_as_handled()
					_walk_to_spot(target)


# ---- Interactions ----------------------------------------------------------------------------


func _interact(spot: ZoneSpot) -> void:
	Audio.sfx(&"ui_select")
	_talk_key = ""
	if talk_bubbles != null and talk_bubbles.keys().has(talk_key(spot)):
		_talk_key = talk_key(spot)
		Session.record_talk(_talk_key, [] as Array[String])
	match spot.kind:
		"quest_npc":
			_talk_quest_npc(str(spot.data["npc"]), str(spot.data["npc_name"]), str(spot.data["speaker"]), Callable(), str(spot.data.get("npc_id", "")))
		"vendor_npc":
			_talk_quest_npc(str(spot.data["npc"]), str(spot.data["npc_name"]), str(spot.data["speaker"]), _open_vendor, str(spot.data.get("npc_id", "")))
		"heal":
			_use_heal_spot(spot)
		"rift_station":
			_use_rift_station()
		"exit":
			_ask_exit()
		"main_dungeon":
			_use_main_dungeon(spot)
		"mini_dungeon":
			_ask_mini_dungeon(spot)
		"puzzle":
			_open_puzzle(spot)
		"reward_chest":
			_open_reward_chest(spot)
		"shrine":
			_use_shrine(spot)
		"freed_npc":
			_face_npc(str(spot.data["npc"]))
			_say(str(spot.data["speaker"]), story.get_lines("freed_npc.%s" % str(spot.data["npc"])), Callable(), str(spot.data.get("npc_id", "")))
		"plaque", "sign":
			Audio.sfx_at(&"sign_read", spot.position)
			_say("", story.get_lines(str(spot.data["key"])))
		"hob":
			_talk_hob()
		"vault_lever":
			_pull_vault_lever()
		"giant_chest":
			_open_giant_chest()
		"quiz":
			_face_npc(str(spot.data["npc"]))
			_say(str(spot.data["speaker"]), story.get_lines("npc.quiz.return" if Session.flag(def.flag_met("quiz")) else "npc.quiz.intro"), _open_quiz, str(spot.data.get("npc_id", "")))
			Session.set_flag(def.flag_met("quiz"))
		"cardsharp":
			_talk_cardsharp()
		"drafthost":
			_talk_drafthost()
		"minigame":
			_face_npc(str(spot.data["npc"]))
			# Overnight Oct 22, Part 2: a long first introduction plays on its own; the game opens from the next talk.
			var host_first: bool = not Session.flag(def.flag_met(str(spot.data["npc"])))
			var host_lines: Array[String] = _greeting(str(spot.data["npc"]))
			if host_first and host_lines.size() > FIRST_TALK_BOXES:
				_say(str(spot.data["speaker"]), host_lines, func() -> void: _hint_talk_again(str(spot.data["speaker"]), "is ready when you are"), str(spot.data.get("npc_id", "")))
			else:
				_say(str(spot.data["speaker"]), host_lines, _open_minigame, str(spot.data.get("npc_id", "")))
		_:
			_interact_zone(spot)


## Fable Nov 16b (Part 2): `--mg=how|mid|win|lose` puts the open card minigame in that state for a shot (a fixed deal, no waits).
func _shot_card_game() -> void:
	var game_screen: CardGameScreen = _overlay as CardGameScreen
	if game_screen != null and _screenshot_args.has("mg"):
		game_screen.shot_state(str(_screenshot_args["mg"]))


func _open_puzzle(spot: ZoneSpot) -> void:
	player.face(spot.position)
	var screen: OverlayScreen = _make_puzzle_screen()
	if screen == null:
		return
	_open_overlay(screen)
	screen.connect("closed", _close_overlay)
	screen.connect("solved", func() -> void:
		Session.set_flag(def.flag_puzzle_solved)
		var piece: EquipmentData = Session.content.equipment_piece(def.puzzle_equipment_id)
		if piece != null and Session.grant_equipment(piece):
			Session.queue_reward_box("Puzzle solved!", "Your prize:", 0, 0, [piece.id] as Array[String], "NEW GEAR!")  # Fable Nov 21 (Part 5.5)
		Session.refresh_quests()
		Session.save_game())


## Overnight Nov 7-8, Part 6.3: Dex Shufflewick - the Circuit's lines, then his table for this zone (or the final table once all four are beaten).
func _talk_cardsharp() -> void:
	_face_npc("cardsharp")
	var first: bool = not Session.flag(StringName(CardMatchCircuit.MET_FLAG))
	var key: String = "cardsharp.intro" if first else "cardsharp.return"
	var table: String = def.id
	if Session.flag(StringName(CardMatchCircuit.flag_name(CardMatchCircuit.FINAL))):
		key = "cardsharp.done"
	elif CardMatchCircuit.final_open(Session.flags):
		key = "cardsharp.final"
		table = CardMatchCircuit.FINAL
	Session.set_flag(StringName(CardMatchCircuit.MET_FLAG))
	Session.offer_auto_quests()
	_say(CardMatchCircuit.SPEAKER, DungeonCatalog.text_lines(key) as Array[String], func() -> void: _open_card_match(table), CardMatchCircuit.portrait_id())


## Draft mode, Phase 1: Trey Pickett. His line for the moment, then his table (the draft screen).
func _talk_drafthost() -> void:
	_face_npc(DraftHost.SPOT_ID)
	var key: String = DraftHost.line_key(Session.flags, Session.draft != null)
	Session.set_flag(StringName(DraftHost.MET_FLAG))
	Session.offer_auto_quests()
	# he announces the open Shuffle House once, then greets as usual
	if key == "drafthost.arena":
		if Session.flag(&"drafthost_told_house"):
			key = "drafthost.return"
		else:
			Session.set_flag(&"drafthost_told_house")
	var lines: Array[String] = (DungeonCatalog.text_lines(key) as Array[String]).duplicate()
	# Fable big pass Nov 23: once a zone draft is won he says where the Shuffle House is and what opens it (until it is open)
	if key == "drafthost.return" and DraftChallenges.zone_drafts_won(Session.flags) >= 1 and not DraftArena.is_open(Session.flags):
		lines.append_array(DungeonCatalog.text_lines(DraftHost.HOUSE_HINT_KEY) as Array[String])
	_say(DraftHost.SPEAKER, lines, func() -> void: _open_draft({}), DraftHost.portrait_id())


func _open_draft(result: Dictionary) -> void:
	# Fable big pass Nov 23: Trey's menu and the next-opponent reveal are one screen, the picks / the deck / the rewards another;
	# each asks to be reopened when the draft moves to the other's faces
	var screen: OverlayScreen = DraftHubScreen.for_state(def.id, result)
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)
	screen.connect(&"reopen", func() -> void: _open_draft.call_deferred({}))


func _open_card_match(table: String) -> void:
	var screen: CardMatchScreen = CardMatchScreen.new()
	screen.table = table
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)


func _open_quiz() -> void:
	var screen: CardQuizScreen = CardQuizScreen.new()  # Fable Nov 16c: the card quiz (it was the classroom trivia, `QuizScreen`)
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)


func _open_minigame() -> void:
	var screen: OverlayScreen = _make_minigame_screen()
	if screen == null:
		return
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)


func _face_npc(id: String) -> void:
	var npc: Node3D = _npcs.get(id) as Node3D
	_talking_id = id
	if npc is SpriteStroller:
		(npc as SpriteStroller).face(player.position)
		player.face((npc as SpriteStroller).world_position())
	elif npc != null:
		var offset: Vector3 = player.position - npc.position
		if not (npc is SpriteActor and (npc as SpriteActor).still):  # Dec 5 (Part D2): a figure stuck in place does not turn to the hero
			npc.rotation.y = atan2(offset.x, offset.z)
		player.face(npc.position)


## `speaker_npc_id`: the list NPC (`NpcRegistry`) whose portrait shows; empty looks the speaker label up by name.
func _say(speaker: String, lines: Array[String], then: Callable = Callable(), speaker_npc_id: String = "") -> void:
	if _talk_key != "":
		Session.record_talk(_talk_key, lines)  # Nov 28 (Part A.2): what the NPC said is heard (their bubble dims once all of it is)
		_talk_key = ""
	dialogue.start(speaker, lines, speaker_npc_id)
	if then.is_valid():
		dialogue.finished.connect(then, CONNECT_ONE_SHOT)


## An NPC who gives and takes quests: hand-in first, then a new offer, then a reminder, then the
## plain greeting (intro the first time, "return" lines afterwards). `after` runs when the
## conversation ends (the vendor opens his shop).
func _talk_quest_npc(npc_id: String, npc_name: String, speaker: String, after: Callable = Callable(), portrait_npc: String = "") -> void:
	_face_npc(npc_id)
	var ready: Array[QuestData] = Session.quests_ready_for(npc_name)
	if not ready.is_empty():
		var quest: QuestData = ready[0]
		# A Capital Path NPC's major quest conclusion has its own cue (Pell, Rollo, Marlo, Fern) under the hand-in dialogue.
		var cue: String = MusicDirector.quest_conclusion(npc_id) if def.id == CapitalZone.ID else ""
		var cue_token: int = Audio.push_music(StringName(cue), 1.2, false) if not cue.is_empty() else 0
		_say(speaker, story.get_lines("quest.%s.ready" % quest.id), func() -> void:
			if cue_token != 0:
				Audio.pop_music(cue_token, 2.0)
			Session.turn_in_quest(quest.id)
			if after.is_valid():
				after.call(), portrait_npc)
		return
	var offered: Array[QuestData] = Session.quests_offered_by(npc_name)
	if not offered.is_empty():
		var quest: QuestData = offered[0]
		var offer: Array[String] = story.get_lines("quest.%s.offer" % quest.id)
		# Fable big pass Nov 23 (the owner): ONE conversation - the introduction (the first time), the quest's own lines, and the quest
		# is taken with its steps in the quest box when the talk ends. (Since Oct 22 a long first talk was split: the introduction
		# first, the favour on a second talk. No more talking twice.)
		var first: bool = not Session.flag(def.flag_met(npc_id))
		var greeting: Array[String] = []
		if first:
			greeting = _greeting(npc_id)
		_say(speaker, greeting + offer, func() -> void:
			Session.start_quest(quest.id)
			hud.clear_toast("has a favour to ask")  # Overnight Nov 10-11 (Part 1.9): the "Talk again" hint goes once the favour is taken
			if after.is_valid():
				after.call(), portrait_npc)
		return
	for active_quest: QuestData in Session.quests_active_for(npc_name):
		var active_lines: Array[String] = story.get_lines("quest.%s.active" % active_quest.id)
		if not active_lines.is_empty():
			_say(speaker, active_lines, after, portrait_npc)
			return
	_say(speaker, _greeting(npc_id), after, portrait_npc)


## Overnight Oct 22, Part 2: a first talk longer than this many boxes (intro + offer, or a minigame host's intro + the game) is split.
const FIRST_TALK_BOXES: int = 3


## After a split first talk: a short toast that the conversation goes on next time ("Granny Gristle has a favour to ask. Talk again.").
func _hint_talk_again(speaker: String, what: String) -> void:
	hud.toast("%s %s. Talk again." % [speaker, what], UIStyle.GOLD, 4.0)


func _greeting(npc_id: String) -> Array[String]:
	var flag_name: StringName = def.flag_met(npc_id)
	if not Session.flag(flag_name):
		Session.set_flag(flag_name)
		return story.get_lines("npc.%s.intro" % npc_id)
	var lines: Array[String] = story.get_lines("npc.%s.return" % npc_id)
	lines.append_array(_hook_lines(npc_id))
	return lines


## The quest hooks of the dungeon list that this NPC speaks (a main dungeon that is not cleared yet), as dialogue lines.
func _hook_lines(npc_id: String) -> Array[String]:
	var lines: Array[String] = []
	var list_id: String = str(def.spot_def(npc_id).get("npc_id", ""))
	if list_id.is_empty():
		return lines
	for hook: Dictionary in DungeonCatalog.hooks_for_npc(list_id):
		var plan: DungeonCatalog.Blueprint = DungeonCatalog.find(str(hook["dungeon"]))
		if plan != null and not Session.is_zone_completed(plan.zone_id):
			lines.append(str(hook["text"]))
	return lines


func _use_heal_spot(spot: ZoneSpot) -> void:
	player.face(spot.position)
	var healed: int = Session.zone_run.fully_heal()
	EventBus.zone_hp_changed.emit(Session.zone_run.hp, Session.zone_run.max_hp())
	Audio.sfx(&"heal")
	hud.toast(story.text("fx.heal_couch") if healed > 0 else story.text("fx.heal_already"), UIStyle.GOOD)


func _ask_mini_dungeon(spot: ZoneSpot) -> void:
	player.face(spot.position)
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.side_for_zone(def.id)
	if plan == null:
		return
	# A side dungeon opens once its quest is done (`ZoneQuestDefinitions.SIDE_QUESTS`); until then the entrance only drops the hook.
	if not Session.side_unlocked(plan.id):
		# Fable Nov 20 (Part 4.3): the entrance names itself (never "???") and says who to ask, in one line
		hud.toast(ZoneQuestDefinitions.sealed_message(plan.id), Color("ffcf70"))
		Audio.sfx(&"ui_error")
		return
	_locked = true
	var cleared: bool = Session.flag(def.flag_mini_cleared)
	var body: String = "%s

%s" % [plan.story, "You have been here before: a repeat clear pays gold and a pack." if cleared else "First clear: a unique card."]
	# Overnight Nov 4-5, Part 1: at the entrance the popup uses the real name - the prompt over the door already says it ("Enter the Iron Cave"), so
	# "???" there only contradicted it. Maps and lists still say "???" before the first visit (Nov 3-4, Part B8).
	var dialog: ConfirmDialog = ConfirmDialog.ask(_overlay_layer, def.mini.dungeon_name, body, "Enter", "Not yet").with_level_hint(plan.id)  # Day pass Nov 9: the usual traveller level
	dialog.add_note(LevelHints.later_note(def.id, Session.completed_zone_count()), LevelHints.AMBER)  # Dec 9 night (Part A2)
	dialog.confirmed.connect(func() -> void:
		DeckPicker.guard(_overlay_layer, func() -> void:
			var run: ZoneRun = Session.zone_run
			run.return_position = spot.position + Vector3(0, 0, 1.0)
			run.has_return_position = true
			Audio.sfx(&"dungeon_enter")
			Session.enter_mini_dungeon(), func() -> void: _locked = false))
	dialog.cancelled.connect(func() -> void: _locked = false)


## The zone's final dungeon (Part E): its entrance shows what waits inside, then enters it (HP carries in
## from the zone, like the mini dungeon).
func _use_main_dungeon(spot: ZoneSpot) -> void:
	player.face(spot.position)
	hud.toast(story.text("fx.main_dungeon"), Color("ffcf70"))
	if not MainDungeons.has_def(def.id):
		return
	_locked = true
	var cleared: bool = Session.is_zone_completed(def.id)
	var body: String = story.text("ui.main.body_cleared" if cleared else "ui.main.body")
	if def.id == CapitalZone.ID and not CapitalDebuffs.active(Session.flags).is_empty() and not Session.flag(&"primm_defeated"):
		# Oct 16: the Capital is open from the start, but storming the castle with services still broken is a speedrunner's dare.
		body = "%s\n\n%s (%d of 4 services still broken.)" % [StoryText.shared().text("capital.castle.warning"), body, CapitalDebuffs.active(Session.flags).size()]
	var main_plan: DungeonCatalog.Blueprint = DungeonCatalog.main_for_zone(def.id)
	# Overnight Nov 10-11 (wayfinding critic run 2): at the door the real name, as the mini dungeon's (the prompt over it already says
	# "Enter the House of Gains"; the dialog's "???" contradicted it). Maps and lists keep "???" before the first visit.
	var main_title: String = story.text("ui.main.title")
	if def.id == CapitalZone.ID:
		# Fix pass Nov 7 (Part 5, C4b F5): the castle's door is named (never "???"), and the broken-service line only while one is broken.
		main_title = story.text("ui.main.title")
		if CapitalDebuffs.active(Session.flags).is_empty():
			body = body.replace(" Your zone's broken-service debuffs apply to every duel.", " Every service is restored: no broken-service debuffs in here.")
	var dialog: ConfirmDialog = ConfirmDialog.ask(_overlay_layer, main_title, body, story.text("ui.main.button"), "Not yet")
	if main_plan != null:
		dialog.with_level_hint(main_plan.id)  # Day pass Nov 9: the usual traveller level (amber when 2+ levels under)
	dialog.confirmed.connect(func() -> void:
		DeckPicker.guard(_overlay_layer, func() -> void:
			var run: ZoneRun = Session.zone_run
			run.return_position = spot.position + Vector3(0, 0, 1.4)
			run.has_return_position = true
			Audio.sfx(&"dungeon_enter")
			Session.enter_main_dungeon(), func() -> void: _locked = false))
	dialog.cancelled.connect(func() -> void: _locked = false)


func _ask_exit() -> void:
	_locked = true
	var dialog: ConfirmDialog = ConfirmDialog.ask(_overlay_layer, story.text("ui.exit.title"), story.text("ui.exit.body"), "Leave", "Stay")
	dialog.confirmed.connect(func() -> void:
		Audio.sfx(&"door")
		Session.leave_zone())
	dialog.cancelled.connect(func() -> void: _locked = false)


func _open_vendor() -> void:
	if def.id == CapitalZone.ID and not Session.flag(StringName(QuestDefinitions.FLAG_BLACK_MARKET_SEEN)):
		# Fable Nov 12c (A8.3): the last step of "Under the Capital" - the Black Market has been found
		Session.set_flag(StringName(QuestDefinitions.FLAG_BLACK_MARKET_SEEN))
		Session.refresh_quests()
	# UI + economy fixes Oct 22, Part 5: a Path zone's vendor sells that Path - Commons and two Uncommons first, the rest of the Uncommons
	# and the Epics once the zone is freed, a Legendary in the postgame (VendorStocks.zone_shelf). The Capital's Black Market keeps its list.
	var path: Affinity.Type = PackRules.path_for_zone(def.id)
	var data: VendorData = VendorStocks.zone_shelf(Session.content, path, def.id, def.vendor_ids, def.vendor_name, Session.unlock_state()) if path != Affinity.Type.NEUTRAL else VendorData.new()
	if path == Affinity.Type.NEUTRAL:
		data.vendor_name = def.vendor_name
		for id: String in def.vendor_ids:
			data.add(id)
		SignatureCards.add_to_shop(data, def.id, Session.unlock_state())  # Overnight Nov 19 (Part 4.2): the Capital's two
	var screen: VendorScreen = VendorScreen.new()
	screen.stock = data
	screen.screen_title = def.vendor_title
	screen.vendor_screen_id = def.vendor_screen_id
	screen.gear_stock = ExpansionGear.zone_vendor_stock(def.id)
	Session.clear_vendor_new("zone_" + def.id)
	if def.id == CapitalZone.ID:
		screen.pack_vendor_id = PackData.VENDOR_BLACK_MARKET
		screen.pack_story_prefix = "pack.black_market"
		screen.item_stock = CapitalZone.black_market_items("Fig Sly's Black Market")  # Fable Nov 14 (Part 2): his items, beside his cards
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)


func _open_chest(id: String) -> void:
	var pos: Vector3 = builder.chest_positions().get(id, Vector3.ZERO) as Vector3
	player.face(pos)
	if Session.found_secret(_chest_secret(id)):
		return
	Session.discover_secret(_chest_secret(id))
	var reward: Dictionary = def.chest_rewards.get(id, {}) as Dictionary
	reward = ChestLoot.with_roll(reward, def.id, Session.owned_equipment_ids(), Session.rng)  # Oct 16: chests can roll gear or a pack by tier
	var summary: RewardSummary = Session.grant_chest_reward(reward, str(reward.get("title", "Hidden chest")))
	Session.bump_counter(def.counter_chests)
	hud.set_gold(Session.gold)
	Session.save_game()
	_locked = true
	player.input_enabled = false
	_animate_chest(id)
	await get_tree().create_timer(0.7).timeout
	var popup: RewardPopup = RewardPopup.make(summary)
	_open_overlay(popup)
	popup.finished.connect(_close_overlay)


func _animate_chest(id: String) -> void:
	Audio.sfx(&"chest_open")
	Audio.sfx(&"coins", 0.0, 0.05)
	ChestKit.open_animated(builder.chest_nodes.get(id) as Node3D)



# ---- The hidden vault lever (brief 16, Group G) ------------------------------------------------------------------------


## Builds this zone's vault lever where the layout's `vault_lever` anchor says: tucked away, no marker, no plate - only the prompt close up.
func _build_vault_lever() -> void:
	if not builder.has_anchor("vault_lever") or not VaultGuardian.is_lever_zone(def.id):
		return
	var pos: Vector3 = builder.anchor("vault_lever")
	pos.y = builder.height_at(pos)
	vault_lever_node = LeverKit.build(VaultLeverEvent.seal_color(def.id))
	add_child(vault_lever_node)
	vault_lever_node.position = pos
	vault_lever_node.rotation_degrees.y = 180.0
	builder.add_blocker(pos, 0.45)
	LeverKit.set_pulled(vault_lever_node, Session.vault_lever_pulled(def.id))
	_add_spot("vault_lever", "", pos, LeverKit.PROMPT_RADIUS, "Pull the lever", false, "vault_lever", {"hidden": true})


func _pull_vault_lever() -> void:
	if vault_lever_node == null:
		return
	VaultLeverEvent.play(self, def.id, vault_lever_node)


## A short camera shake (`power` ~0.5-1.5, `seconds`).
func shake_camera(power: float, seconds: float) -> void:
	_cam_shake_power = power
	_cam_shake_time = seconds


# ---- Shiro Swindle's giant chest (brief 16, Group B) -----------------------------------------------------------------


## Builds this zone's giant chest where the layout's `giant_chest` anchor says: a big chest (no marker, no plate) that stays open once opened.
func _build_giant_chest() -> void:
	if not builder.has_anchor("giant_chest") or not NinjaBoss.is_chest_id(def.id):
		return
	var pos: Vector3 = builder.anchor("giant_chest")
	pos.y = builder.height_at(pos)
	giant_chest_node = GiantChestEvent.make_chest(self, pos, 180.0)
	builder.add_blocker(pos, 0.55)
	GiantChestEvent.apply_look(giant_chest_node, def.id)
	_add_spot("giant_chest", "", pos, GiantChestEvent.PROMPT_RADIUS, "Open the chest", false, "giant_chest", {"hidden": true})


func _open_giant_chest() -> void:
	if giant_chest_node == null:
		return
	player.face(giant_chest_node.position)
	GiantChestEvent.play(self, def.id, giant_chest_node)


## GiantChestEvent hooks: the scene is locked while the scene plays; only the town has an original chest to wake.
func set_world_locked(on: bool) -> void:
	_locked = on


func on_ninja_ready() -> void:
	pass


# ---- Zone HP: enemies, damage, fainting ----------------------------------------------------


func _on_enemy_touched(enemy: ZoneEnemy) -> void:
	if _locked or dialogue.active or _fainting or _spawn_grace > 0.0 or player.airborne or enemy.peaceful:
		return
	if enemy.info.kind == ZoneEnemyInfo.Kind.DAMAGE:
		if _invulnerable > 0.0:
			return
		hit_player(enemy.info.damage, enemy.position, "knocked flat by a %s" % enemy.info.display_name, "roamer", "A %s" % enemy.info.display_name)
		Session.bestiary_meet(enemy.info.display_name)  # Part 10: roamers that never fight are met by touch
		enemy.retreat_from(player.position, ZoneEnemies.DAMAGE_RETREAT_TIME)
		return
	_start_enemy_battle(enemy)


## Fable Nov 15 (Part 4): false makes roamer fights start without the "Before the fight" card (drivers that cannot press Continue).
static var roamer_briefs: bool = true


func _start_enemy_battle(enemy: ZoneEnemy) -> void:
	_locked = true
	var run: ZoneRun = Session.zone_run
	var back: Vector3 = player.position + (player.position - enemy.position).normalized() * 0.6
	run.return_position = back if builder.is_walkable(back) else player.position
	run.has_return_position = true
	var rule_names: String = EncounterModifiers.names_line(EncounterModifiers.zone_key(Session.zone_run.zone_id if Session.zone_run != null else "", enemy.info.id))
	var zone_id: String = Session.zone_run.zone_id if Session.zone_run != null else ""
	if Session.is_zone_completed(zone_id) and not ZoneEnemies.freed_recipe(zone_id, enemy.info.id).is_empty():
		# Overnight Oct 23, Part 2: a freed zone's roamers want a friendly rematch, with two Paths this time.
		hud.toast("%s wants a rematch: two Paths this time!" % enemy.info.display_name, Color("ffd166"))
	else:
		hud.toast("%s wants a word...%s" % [enemy.info.display_name, ("  [%s]" % rule_names) if not rule_names.is_empty() else ""], Color("ff8a85"))
	Audio.sfx(&"enemy_alert")
	# Overnight Oct 23: an elite or a lieutenant (one with a board entrance) gets the camera push first.
	if BossIntro.wanted(enemy.info.display_name):
		create_tween().tween_property(self, "_battle_push", 0.55, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(0.7).timeout
	_battle_push = 1.0
	# Fable Nov 15 (Part 4): a roamer's fight that carries rules of its own (an encounter rule, a rift's empowering) shows the same
	# "Before the fight" card as a dungeon room, with every rule in effect; a fight with only the zone's standing rules starts at once.
	var context: BattleContext = Session.make_zone_battle(enemy.info.id, enemy.instance_id)
	if roamer_briefs and _screenshot_args.is_empty() and not RuleBadges.fight_specific(context.rule_badges).is_empty():
		RulesBrief.open(self, context.rule_badges, "Before the fight: %s" % enemy.info.display_name, func() -> void: Session.start_battle(context))
	else:
		Session.start_battle(context)


## Damage to the persistent zone HP: flash, shake, HUD update, knockback and a short
## invulnerability window. At 0 HP the player faints and wakes at the hub.
## Fable pass Nov 1 (Part 1): `source_key` / `source_name` let the toast name what hit you when the zone has an `fx.hit_<source_key>` line
## (the Capital: a rift, a named roamer); zones without one keep their plain `fx.hit` line.
func hit_player(amount: int, from: Vector3, cause: String = "knocked flat", source_key: String = "", source_name: String = "") -> void:
	var run: ZoneRun = Session.zone_run
	# Fable pass Nov 10 (Part 5): the Hall Pass Slippers - the bump still shoves, but no HP is lost
	var dealt: int = run.world_damage(amount)
	_invulnerable = ZoneEnemies.HIT_COOLDOWN
	EventBus.zone_hp_changed.emit(run.hp, run.max_hp())
	if dealt <= 0:
		Audio.sfx(&"ui_tick", -6.0)
		hud.toast(IMMUNE_TOAST, UIStyle.GOLD)
		_floating_text("Excused", UIStyle.GOLD)
	else:
		Audio.sfx(&"hero_hurt")
		hud.toast(story.hit_text(dealt, source_key, source_name), Color("ff8a85"))
		_flash.color.a = 0.38
		create_tween().tween_property(_flash, "color:a", 0.0, 0.45)
		_floating_text("-%d" % dealt, Color("ff6a60"))
	var away: Vector3 = player.position - from
	away.y = 0.0
	if away.length() < 0.01:
		away = Vector3(0, 0, 1)
	away = away.normalized()
	var target: Vector3 = player.position
	for step: int in range(8):
		var candidate: Vector3 = player.position + away * (ZoneEnemies.KNOCKBACK_DISTANCE * float(8 - step) / 8.0)
		if builder.is_walkable(candidate):
			target = candidate
			break
	var shove: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	shove.tween_property(player, "position", target, 0.22)
	if run.is_down():
		_faint(cause)


## Fable pass Nov 10 (Part 5): what the hero hears instead of a hit while wearing the Hall Pass Slippers.
const IMMUNE_TOAST: String = "Hall Pass Slippers: no harm done. The paperwork says you're excused."


func _floating_text(text: String, color: Color) -> void:
	var label: Label3D = Label3D.new()
	label.text = text
	label.font = UIStyle.font_title()
	label.font_size = 72
	label.pixel_size = 0.01
	label.modulate = color
	label.outline_size = 16
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.position = player.position + Vector3(0, 1.1, 0)
	add_child(label)
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y + 0.9, 0.9)
	tween.tween_property(label, "modulate:a", 0.0, 0.9)
	tween.chain().tween_callback(label.queue_free)


func _faint(cause: String) -> void:
	if _fainting:
		return
	_fainting = true
	var fade: ColorRect = ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	UIKit.full_rect(fade)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_layer.add_child(fade)
	var out: Tween = create_tween()
	out.tween_property(fade, "color:a", 1.0, 0.7)
	await out.finished
	_wake_at_hub(cause)
	var back: Tween = create_tween()
	back.tween_property(fade, "color:a", 0.0, 0.7)
	await back.finished
	fade.queue_free()
	_fainting = false
	_show_wake_dialogue(0)


## Where the player stands after waking at the hub.
func _hub_spawn() -> Vector3:
	var heal_pos: Vector3 = builder.anchor("heal") + Vector3(0.0, 0.0, -0.9)
	heal_pos.y = builder.height_at(heal_pos)
	return heal_pos


func _wake_at_hub(cause: String) -> void:
	_last_fee = Session.zone_wake_at_hub(cause)
	hud.set_gold(Session.gold)
	player.position = _hub_spawn()
	_camera.position = player.position + CameraRig.shape(camera_offset)
	_invulnerable = 2.0
	_spawn_grace = SPAWN_GRACE
	EventBus.zone_hp_changed.emit(Session.zone_run.hp, Session.zone_run.max_hp())


## Fix pass Nov 7 (owner decision D1): what a lost fight costs - nothing.
const DEFEAT_TOAST: String = "Back at the respawn point with full HP. The cards, gold and items you won are kept."  # Fable pass Nov 10 (Part 4.1): no "losing costs nothing" (the exported-build critic still met it here)


func _show_wake_dialogue(fee_override: int) -> void:
	var fee: int = _last_fee if fee_override == 0 else fee_override
	# Oct 21: Old Hob sends you back first ("Not on my list. Off you pop."); the fee is his handling fee.
	StoryScenePlayer.play(dialogue, OldHob.WAKE_SCENE, func() -> void: dialogue.start(def.wake_speaker, story.get_lines("fx.wake")))
	if fee >= 0:
		hud.toast(DEFEAT_TOAST, Color("ffcf70"))  # Fix pass Nov 7 (owner decision D1): losing costs nothing


## After returning from a zone battle: show what happened (rewards / woke at hub).
## Nov 2 pass, Part 3: the scene was kept alive out of the tree during a roamer battle (SceneManager parks it) and is back: the hero at the
## spot the fight began (the hub after a loss, by the pending result), the beaten roamer gone, the others given a breath, the ambience and
## the HUD's HP line fresh, then the result's toast or wake-up as after a rebuild.
func resume_after_battle() -> void:
	SceneManager.pause_allowed = true
	sync_world_flags()
	var run: ZoneRun = Session.zone_run
	if run != null and run.has_return_position and player != null:
		player.position = run.return_position
		player.position.y = builder.height_at(run.return_position)
		run.has_return_position = false
	for enemy: ZoneEnemy in enemies.duplicate():
		if run != null and run.is_defeated(enemy.instance_id):
			enemies.erase(enemy)
			enemy.queue_free()
		else:
			enemy.cooldown = maxf(enemy.cooldown, 2.0)
	_battle_push = 1.0
	_locked = false
	_spawn_grace = SPAWN_GRACE
	if _camera != null and player != null:
		_camera.position = player.position + CameraRig.shape(camera_offset)
	_resume_sound()
	AmbientEmitter.resume_in(self)
	if run != null:
		EventBus.zone_hp_changed.emit(run.hp, run.max_hp())
	_apply_pending_result.call_deferred()


## Fix pass Nov 4 (Part 1.6): puts the world in line with the story flags - a beaten blocker steps aside (`BossBlockers`). Runs on the
## return to a parked scene and whenever a flag is set while the scene is shown; zones with blockers override it.
func sync_world_flags() -> void:
	pass


func _on_flag_set(_name: StringName) -> void:
	if is_inside_tree():
		sync_world_flags()


## The area's ambience after a battle (the battle's song hands the area track back itself); the Capital picks per district.
func _resume_sound() -> void:
	Audio.set_ambience(ZoneSoundscape.zone_profile(def.id))


func _apply_pending_result() -> void:
	var result: Dictionary = Session.pending_zone_result
	Session.pending_zone_result = {}
	if result.is_empty():
		return
	if bool(result.get("woke_at_hub", false)):
		player.position = _hub_spawn()
		_camera.position = player.position + CameraRig.shape(camera_offset)
		_last_fee = int(result.get("fee", 0))
		_show_wake_dialogue(maxi(_last_fee, 0) if _last_fee > 0 else 0)
		return
	if str(result.get("kind", "")) == "zone_freed":
		_show_zone_freed(result)
		return
	if str(result.get("kind", "")) == "main":
		if bool(result.get("cleared", false)):
			var pack_lines: Array[String] = PackRewards.dungeon_lines(result, StoryText.shared())
			hud.toast("%s survived again. %s" % [ZoneDefs.get_def(def.id).full_name, pack_lines[0] if not pack_lines.is_empty() else "HP carries over."], UIStyle.GOOD)
		else:
			hud.toast("You leave the dungeon with %d HP." % Session.zone_run.hp, Color("ffcf70"))
		return
	if str(result.get("kind", "")) == "mini":
		if bool(result.get("first_clear", false)):
			Audio.sting(&"STG-DUNGEON")
			var gear_text: String = (" New gear: %s." % str(result["equipment"])) if result.has("equipment") else ""
			hud.toast("%s cleared! Unique card: %s.%s" % [def.mini.dungeon_name, str(result.get("card", "")), gear_text], UIStyle.GOLD)
		elif bool(result.get("cleared", false)):
			Audio.sting(&"STG-DUNGEON")
			hud.toast("%s cleared again: +%d gold. HP carries over." % [def.mini.dungeon_name, int(result.get("gold", 0))], UIStyle.GOOD)
		else:
			hud.toast("You leave %s with %d HP." % [def.mini.dungeon_name, Session.zone_run.hp], Color("ffcf70"))
		return
	if bool(result.get("won", false)):
		hud.toast("Won! +%d gold, +%d XP. HP stays as it is." % [int(result.get("gold", 0)), int(result.get("xp", 0))], UIStyle.GOLD)


## Overnight Nov 19 (Part 2.8): "New equipment at Clerk Ledgerbone's (the D.N.A.'s shop): Notary Seal" - the pieces the freeing put on the zone
## shop's Gear shelf ("" when none).
static func freed_shop_line(zone_def: ZoneDef) -> String:
	var names: Array[String] = []
	var stock: EquipmentVendorData = ExpansionGear.zone_vendor_stock(zone_def.id)
	for entry: EquipmentVendorEntry in stock.entries:
		if entry.unlock != null and entry.unlock.kind == Condition.Kind.FLAG_SET and entry.unlock.key == str(ZoneCompletion.flag_name(zone_def.id)):
			var piece: EquipmentData = Session.content.equipment.get(entry.equipment_id) as EquipmentData if Session.content != null else null
			names.append(piece.source_name if piece != null else entry.equipment_id.capitalize())
	if names.is_empty():
		return ""
	var keeper: String = zone_def.vendor_name if not zone_def.vendor_name.is_empty() else "the zone's shop"
	for spot: Dictionary in zone_def.spots:
		if str(spot.get("kind", "")) == "vendor_npc":
			keeper = str(spot.get("title", keeper))
			break
	return "New equipment at %s (Gear): %s" % [keeper, ", ".join(names)]


## The announcement after the zone's final boss falls: the zone is free; what just unlocked.
func _show_zone_freed(result: Dictionary) -> void:
	var story_text: StoryText = StoryText.shared()
	var lines: Array[String] = []
	lines.append(ZoneCompletion.progress_text(Session.flags))
	if result.has("equipment"):
		lines.append("New gear: %s" % str(result["equipment"]))
	# Overnight Nov 19 (Part 2.8): the zone shop's new pieces, with the vendor's name (the map marks the shop NEW).
	var shop_line: String = freed_shop_line(def)
	if not shop_line.is_empty():
		lines.append(shop_line)
	if bool(result.get("arena_opened", false)):
		Session.set_flag(&"arena_announced")
	if bool(result.get("alchemist_opened", false)):
		Session.set_flag(&"alchemist_announced")
	if bool(result.get("arena_opened", false)):
		lines.append(story_text.text("town.arena.unlock_line"))
	if bool(result.get("alchemist_opened", false)):
		lines.append(story_text.text("town.alchemist.unlock_line"))
	lines.append_array(PackRewards.dungeon_lines(result, story_text))
	var screen: AnnouncementScreen = AnnouncementScreen.make(story_text.text("zone.complete.%s.title" % def.id), story_text.text("zone.complete.%s.body" % def.id), lines)
	screen.sting = MusicDirector.zone_freed_sting(def.id)
	_locked = true
	_overlay_layer.add_child(screen)
	screen.finished.connect(func() -> void:
		_locked = false
		_show_primm_alert()
		_show_high_alert())


## Dec 8 (Part A): after the first zone is freed, a broadcast in Percival Plume's voice: Primm has heard, and no zone is Caught Unprepared
## any more. Once per save (`GameSession.take_primm_alert`).
var primm_alert_screen: AnnouncementScreen = null


func _show_primm_alert() -> void:
	if not Session.take_primm_alert():
		return
	var story_text: StoryText = StoryText.shared()
	primm_alert_screen = AnnouncementScreen.make(story_text.text("zone.primm_alert.title"), story_text.text("zone.primm_alert.body"), [story_text.text("zone.primm_alert.line")] as Array[String], Color("e06a5a"))
	primm_alert_screen.sting = "none"
	_locked = true
	_overlay_layer.add_child(primm_alert_screen)
	primm_alert_screen.finished.connect(func() -> void:
		primm_alert_screen.queue_free()
		_locked = false)
	Session.save_game()


## Dec 12 (Part C): after the third zone is freed, a second broadcast in Percival Plume's voice: Primm orders the last zone to full
## readiness (High Alert, `HighAlert`). Once per save (`GameSession.take_high_alert`).
var high_alert_screen: AnnouncementScreen = null


func _show_high_alert() -> void:
	if not Session.take_high_alert():
		return
	var story_text: StoryText = StoryText.shared()
	high_alert_screen = AnnouncementScreen.make(story_text.text("zone.high_alert.title"), story_text.text("zone.high_alert.body"), [story_text.text("zone.high_alert.line")] as Array[String], Color("e06a5a"))
	high_alert_screen.sting = "none"
	_locked = true
	_overlay_layer.add_child(high_alert_screen)
	high_alert_screen.finished.connect(func() -> void:
		high_alert_screen.queue_free()
		_locked = false)
	Session.save_game()


## Dec 12 (Part C): a save that already had three zones free never saw that broadcast; it is told once, as a toast, the first time the
## hero walks into a zone (after the arrival card).
func _tell_high_alert() -> void:
	if Session.profile == null or HighAlert.zone_on_alert(Session.flags).is_empty() or Session.flag(HighAlert.NOTICE_FLAG):
		return
	while SceneManager.busy:
		await get_tree().process_frame
	await get_tree().create_timer(5.2).timeout
	while is_inside_tree() and _locked:  # a zone-freed announcement is up: its own broadcast comes after it
		await get_tree().process_frame
	if is_inside_tree() and hud != null and Session.take_high_alert():
		Audio.sfx(&"enemy_alert", -10.0)
		hud.toast(StoryText.shared().text("zone.high_alert.line"), Color("e06a5a"), 7.0)
		Session.save_game()

# ---- Minimap ---------------------------------------------------------------------------------


## Every point of interest the map may show: the spots the def lists as POIs plus the zone's extras.
## Hidden chests are never here (`MapPoi.Kind` has no chest kind and chests are not spots).
func _collect_pois() -> Array[MapPoi]:
	var result: Array[MapPoi] = []
	for spot: ZoneSpot in spots:
		if not def.poi_kinds.has(spot.id) or spot.quiet:
			continue
		var poi_kind: MapPoi.Kind = def.poi_kinds[spot.id] as MapPoi.Kind
		var marker: bool = false
		var turn_in: bool = false
		if poi_kind == MapPoi.Kind.QUEST_GIVER:
			var npc_name: String = str(spot.data.get("npc_name", ""))
			marker = not Session.quests_ready_for(npc_name).is_empty() or not Session.quests_offered_by(npc_name).is_empty()
			turn_in = not Session.quests_ready_for(npc_name).is_empty()
		var label: String = spot.title
		var poi: MapPoi = MapPoi.make(poi_kind, spot.position, label, marker)
		poi.turn_in = turn_in
		if spot.kind == "vendor_npc" or poi_kind == MapPoi.Kind.VENDOR:
			poi.new_mark = Session.vendor_is_new("zone_" + def.id)  # Overnight Nov 19 (Part 2.8)
		# Day pass Nov 9: the map names the dungeon's usual traveller level (LevelHints) on hover and in "Where to?".
		if poi_kind == MapPoi.Kind.DUNGEON or poi_kind == MapPoi.Kind.MINI_DUNGEON:
			var plan: DungeonCatalog.Blueprint = DungeonCatalog.main_for_zone(def.id) if poi_kind == MapPoi.Kind.DUNGEON else DungeonCatalog.side_for_zone(def.id)
			poi.dungeon_id = plan.id if plan != null else ""
		result.append(poi)
	for spot: ZoneSpot in spots:
		if spot.id == "rift_station":
			# Overnight Nov 9-10 (mid critic #9): "The Beefcake Rift Express" read as a Beefcake place on another zone's map; the map says the plain name.
			result.append(MapPoi.make(MapPoi.Kind.TRAVEL_PORTAL, spot.position, "Rift Express station"))
	result.append_array(_extra_pois())
	if quest_markers != null:
		quest_markers.add_map_pois(result)
	return result


func _open_full_map() -> void:
	if _locked or dialogue.active:
		return
	var screen: FullMapScreen = FullMapScreen.new()
	screen.setup(def.id, builder, player, _collect_pois(), def.display_name)
	# Batch 15 pass (Part 3.5): a zone's builder may name its districts and set a part of the map apart as an inset (the Capital)
	if builder.has_method("map_districts"):
		screen.districts.assign(builder.call("map_districts") as Array)
	if builder.has_method("map_inset"):
		screen.inset = builder.call("map_inset") as Dictionary
	if FastTravel.is_unlocked(Session.flags, def.id):
		screen.travel_from = def.id
		screen.travel_requested.connect(_open_map_travel)
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)


## Overnight Oct 30-31, Part 3: fast travel from the map (M) once this zone's station is reached: the Rift Express list, a pick goes
## straight there.
func _open_map_travel() -> void:
	var screen: FastTravelScreen = FastTravelScreen.new()
	screen.here = def.id
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)
	screen.destination_chosen.connect(func(station_id: String) -> void:
		_close_overlay()
		_locked = true
		Audio.sfx(&"rift_open")
		Session.fast_travel_to(station_id))


# ---- Overlays and screens --------------------------------------------------------------------


func _open_overlay(screen: Control) -> void:
	RewardPopup.requeue_if_unanswered(_overlay)
	_close_overlay()
	_locked = true
	_overlay = screen
	_overlay_layer.add_child(screen)
	Audio.sfx(&"ui_open")


func _close_overlay() -> void:
	var was_open: bool = _overlay != null  # Overnight Nov 9, Part 2: no close sound when nothing was open
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
	_locked = false
	hud.set_gold(Session.gold)
	# Nov 28 (soak, seed 5): a reward pop-up can open while no zone run is set (back from a Shuffle House or a fight that ended the run);
	# the HP bar is only refreshed when there is a run
	if Session.zone_run != null:
		EventBus.zone_hp_changed.emit(Session.zone_run.hp, Session.zone_run.max_hp())
	Session.save_game()
	if was_open:
		Audio.sfx(&"ui_close", -4.0)


func _open_character_screen() -> void:
	if _locked or dialogue.active:
		return
	var screen: CharacterScreen = CharacterScreen.new()
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)


func _open_deck_builder() -> void:
	if _locked or dialogue.active:
		return
	var screen: DeckbuilderScreen = DeckbuilderScreen.new()
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)


func _open_quest_log() -> void:
	if _locked or dialogue.active:
		return
	var screen: QuestLogScreen = QuestLogScreen.new()
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)


func _on_quest_notice(text: String, is_new: bool) -> void:
	# A finished quest gets its own "Quest Complete" box (Session.pending_popups), so only new quests toast (Fixes Oct 25: the banner does it now).
	if is_new and SceneManager.quest_notices == null:
		hud.queue_toast(text, UIStyle.GOLD)


# ---- Screenshot helpers ----------------------------------------------------------------------


func _teleport(anchor_name: String) -> void:
	var pos: Vector3 = Vector3.ZERO
	if anchor_name == "courier":
		for enemy: ZoneEnemy in enemies:
			if enemy.info.kind == ZoneEnemyInfo.Kind.DAMAGE:
				player.position = enemy.position + Vector3(3.0, 0, 0.0)
				_camera.position = player.position + CameraRig.shape(camera_offset)
				_spawn_grace = 0.3
				for other: ZoneEnemy in enemies.duplicate():
					if other != enemy:
						enemies.erase(other)
						other.queue_free()
				return
	if anchor_name.begins_with("enemy:"):
		for enemy: ZoneEnemy in enemies:
			if enemy.info.id == anchor_name.trim_prefix("enemy:"):
				player.position = enemy.position + Vector3(2.6, 0, 1.2)
				player.position.y = builder.height_at(player.position)
				_camera.position = player.position + CameraRig.shape(camera_offset)
				_spawn_grace = 30.0
				return
		return
	if anchor_name == "rift_station_view" and builder.has_anchor(FastTravel.ANCHOR):
		anchor_name = FastTravel.ANCHOR
		pos = builder.anchor(anchor_name) + Vector3(0.0, 0.0, 1.0)
		player.position = pos
		player.position.y = builder.height_at(pos)
		_camera.position = player.position + CameraRig.shape(camera_offset)
		_spawn_grace = 12.0
		return
	if anchor_name.begins_with("beside:") and builder.has_anchor(anchor_name.trim_prefix("beside:")):  # Fixes Oct 25 shots: the hero beside an NPC, not in front
		player.position = builder.anchor(anchor_name.trim_prefix("beside:")) + Vector3(1.5, 0.0, 0.9)
		player.position.y = builder.height_at(player.position)
		_camera.position = player.position + CameraRig.shape(camera_offset)
		_spawn_grace = 12.0
		return
	if anchor_name.begins_with("xz:"):
		# Fable Nov 15b (shots): any ground spot in any zone, "xz:<x>,<z>" (the Dump had its own)
		var parts: PackedStringArray = anchor_name.trim_prefix("xz:").split(",")
		player.position = Vector3(float(parts[0]), 0.0, float(parts[1]) if parts.size() > 1 else 0.0)
		player.position.y = builder.height_at(player.position)
		_camera.position = player.position + CameraRig.shape(camera_offset)
		_spawn_grace = 30.0
		return
	if builder.has_anchor(anchor_name):
		pos = builder.anchor(anchor_name)
	elif builder.chest_positions().has(anchor_name):
		pos = builder.chest_positions()[anchor_name] as Vector3
	else:
		return
	player.position = pos + Vector3(0.0, 0.0, 1.2)
	if not builder.is_walkable(player.position):
		player.position = pos
	player.position.y = builder.height_at(player.position)
	_camera.position = player.position + CameraRig.shape(camera_offset)
	_spawn_grace = 12.0


func _screenshot_open(what: String) -> void:
	match what:
		"vendor":
			_open_vendor()
		"supplies":
			if has_method("_open_supplies"):
				call("_open_supplies")
		"vendor_items":
			_open_vendor()
			for screen: Node in find_children("*", "VendorScreen", true, false):
				(screen as VendorScreen).open_category(VendorCategories.Kind.ITEMS)
		"vendor_packs":  # Fable Nov 15 (Part 4b): the vendor's Card Packs page (Fig Sly's Gilded Goods in the Capital)
			_open_vendor()
			for screen: Node in find_children("*", "VendorScreen", true, false):
				(screen as VendorScreen).open_category(VendorCategories.Kind.PACKS)
		"quests":
			_open_quest_log()
		"puzzle":
			for spot: ZoneSpot in spots:
				if spot.kind == "puzzle":
					_open_puzzle(spot)
			_shot_card_game()
		"quiz":
			_open_quiz()
			_shot_card_game()
		"matching", "minigame":
			_open_minigame()
			_shot_card_game()
		"card_match":
			_open_card_match(def.id)  # Batch 15: Dex's table (MG-BG-MATCHTABLE, UI-CARDBACK-DEX)
		"map":
			_open_full_map()
		"reveal", "map_all":
			minimap.reveal_all_for_screenshot()
			if what == "map_all":
				_open_full_map()
		"dialogue":
			for spot: ZoneSpot in spots:
				if spot.kind == "quest_npc":
					_talk_quest_npc(str(spot.data["npc"]), str(spot.data["npc_name"]), str(spot.data["speaker"]), Callable(), str(spot.data.get("npc_id", "")))
					return
		_:
			pass


func screenshot_ready() -> bool:
	return true


## The lighting/environment preset this zone uses (docs/art/style_guide.md, section 11). The Capital overrides it with its state.
func _style_preset() -> StringName:
	return StylePresets.for_zone(def.id)


## In the near-monochrome zones (the D.N.A.) colour is reserved for the hero, the people, the enemies and the key objects (docs/art/style_guide.md, section 11):
## they keep their colours, and enemies also get the zone's accent (red) rim.
func _apply_colour_keep() -> void:
	if style_rig == null or style_rig.preset.desaturate < 0.3:
		return
	StyleToon.keep_colour(player)
	for npc: Variant in _npcs.values():
		StyleToon.keep_colour(npc as Node)
	for enemy: ZoneEnemy in enemies:
		StyleToon.keep_colour(enemy, 1.0)
	if _station != null:
		StyleToon.keep_colour(_station)


## The wardrobe (hotkey T): hats, cloaks and dyes, purely cosmetic.
func _open_wardrobe() -> void:
	if _locked or dialogue.active:
		return
	var screen: WardrobeScreen = WardrobeScreen.new()
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)


## The Packs menu entry (hotkey P): unopened packs with Open buttons.
func _open_packs() -> void:
	if _locked or dialogue.active or not Session.has_profile():
		return
	var screen: PacksScreen = PacksScreen.new()
	_open_overlay(screen)
	screen.closed.connect(_close_overlay)


## The painted texture look of the zone (data/art/texture_presets.json): ground, cliff and decals. Shift+T toggles it in debug builds.
var painted_world: PaintedWorld


func _paint_zone() -> void:
	painted_world = PaintedWorld.apply(self, builder, style_rig.preset_id, PaintedContexts.zone(self, style_rig.preset_id))


## Generic foliage/clutter dressing for the zone's preset; a zone with two moods (the Capital) overrides it.
func _dress_zone() -> void:
	ZoneDressing.build(self, builder, style_rig.preset_id, Settings.graphics_quality)
