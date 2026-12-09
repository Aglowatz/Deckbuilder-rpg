class_name StartingAreaScene
extends Node3D
## Where a new campaign begins: the hero wakes up alone in a small forest clearing, talks to
## themselves, and the only way forward is the cave mouth into the Forgotten Cave. Entering
## it for the first time asks which element (`ElementChoiceScreen`, Part C) before the dungeon
## actually starts. No town access from here - see docs/design/starting_deck_and_affinity.md.

const STORY_PATH: String = "res://data/story/intro_story.tres"
const CAMERA_OFFSET: Vector3 = Vector3(0.0, 2.12, 5.83)

## Screenshot only: `--cam=x,y,z` replaces the camera offset and the camera then looks at the hero (any yaw).
var _camera_offset: Vector3 = WorldLookRig.base_offset()
var look_rig: WorldLookRig
var _custom_camera: bool = false
const INTERACT_RADIUS: float = 1.7
## Fable Nov 9 (RC1 critic #1): the cave arch answers E from the whole doorway and the bottom step, not only from the small ring in front
## of the stairs - a new player standing under the arch saw no prompt and read the forest as a soft-lock.
const GATE_RADIUS: float = 3.0
## How close (in screen pixels) a click has to land to the gate's marker to count as clicking it.
const CLICK_PICK_RADIUS: float = 90.0
## New brief (third), Part D: the hidden tunnel's interact radius - tight, like the town's hidden
## chests, since the only tell it exists at all is this prompt appearing once genuinely close.
const TUNNEL_RADIUS: float = 1.5
## Polish round: the treeline nooks' hidden chests use the same tight radius.
const CHEST_RADIUS: float = ChestKit.REACH
## Story v2: how close to the treeline the hero may get before talking themselves back to the cave.
const EDGE_PROBE: float = 0.7

var area: StartingAreaBuilder = StartingAreaBuilder.new()
var player: TownPlayer
var dialogue: DialogueBox
var _camera: Camera3D
var _overlay_layer: Control
var _prompt_panel: PanelContainer
var _prompt_label: Label
var _gate_marker: Node3D
## Fresh eyes Oct 30: the cave beacon (a QuestMarkerLayer with a fixed objective) and the HUD host it draws its edge pointer on.
var _beacon: QuestMarkerLayer
## Fix pass Nov 7 (item 14): the postgame forest's quest markers (tracker goal pin, edge pointer).
var _postgame_markers: QuestMarkerLayer
var _beacon_on: bool = false
var _hud_host: Control
var _near_gate: bool = false
var _near_tunnel: bool = false
var _chest_near: String = ""
## Overnight Oct 20: every change of the hero lock goes to the game log (GameLog), so a tester's log shows a lock that never let go.
var _locked: bool = false:
	set(value):
		if value != _locked:
			GameLog.info("lock", "%s: hero %s" % [name, "locked" if value else "free"])
		_locked = value
var _screenshot_args: Dictionary = {}
var minimap: MinimapHud
## Polish round: the endless forest around the clearing (visual only).
var forest: StartingForest
## Opening Forest: the light and air (lantern, cave glow, mist, rays, hero light) and the silhouette leaves at the screen's corners.
var atmosphere: OpeningForestAtmosphere
var frame: OpeningForestFrame
## The painted texture look (data/art/texture_presets.json); Shift+T toggles it in debug builds.
var painted_world: PaintedWorld
var _worn_path_node: MeshInstance3D
var _lab_trail_node: MeshInstance3D
var _rescuer: Node3D
var _maren: Node3D
var _self_talk_cooldown: float = 0.0
var _self_talk_index: int = 0
## Fresh eyes round 2 (Oct 31): the hero's treeline self-talk bubble (an `NpcBarks` with the hero as its only speaker).
var _barks: NpcBarks


## The treeline line on screen right now ("" when none), for the smokes.
func self_talk_line() -> String:
	return _barks.current_line() if _barks != null else ""
## Postgame (Story v2 Part H): Rip's forest station, the freed Rescuer and the Lab hatch.
var _station: FastTravelStation
var _rip: Node3D
var _rescuer_npc: Node3D
var _post_near: String = ""


func screenshot_prepare(args: Dictionary) -> void:
	_screenshot_args = args


func _enter_tree() -> void:
	ZoneCamera.apply("forest")


func _exit_tree() -> void:
	ZoneCamera.clear()


func _ready() -> void:
	SceneManager.pause_allowed = true
	Audio.play_music(MusicDirector.forest())
	Audio.set_ambience("forest")
	ZoneStyles.use_preset(StylePresets.START)
	if not _screenshot_args.is_empty() and str(_screenshot_args.get("fresh", "false")) == "true":
		Session.new_game()
	elif Session.profile == null and not Session.flag(&"awakened"):
		Session.new_game()
	# Screenshot helper (`--postgame=1`): a finished game, Rip's forest open, the Lab revealed and the Rescuer freed.
	if _screenshot_args.has("postgame"):
		Session.ensure_game()
		for name: StringName in [&"primm_defeated", &"rescuer_met", &"rip_forest_tip", PathologyLab.FLAG_FOREST_OPEN, PathologyLab.FLAG_REVEALED, PathologyLab.FLAG_RESCUER_FREED]:
			Session.set_flag(name)
	# Fix pass Nov 7 (item 14, C5 F1 - postgame blocker): the Lab's path opens with the postgame itself. It used to wait for Rip's tip in
	# Crosspath, so a hero who reached the forest any other way (the cave gate, the map) met the old bramble thicket and its collider.
	if Session.flag(&"primm_defeated") and not Session.flag(PathologyLab.FLAG_REVEALED):
		Session.set_flag(PathologyLab.FLAG_REVEALED)
	area.lab_open = Session.flag(PathologyLab.FLAG_REVEALED)
	if Session.flag(&"primm_defeated") and not Session.flag(StringName(QuestDefinitions.FLAG_FOREST_ARRIVED)):
		Session.set_flag(StringName(QuestDefinitions.FLAG_FOREST_ARRIVED))  # Fix pass Nov 4 (B): "Under the Forest" - back in the forest
		Session.refresh_quests()
	area.build(self)
	if _screenshot_args.has("cam"):
		var cam: PackedStringArray = str(_screenshot_args["cam"]).split(",")
		_camera_offset = Vector3(float(cam[0]), float(cam[1]), float(cam[2]))
		_custom_camera = true
	_build_actors()
	_build_ui()
	_build_postgame()
	ChestKit.apply_saved(area.chest_nodes, StartingAreaScene._chest_secret)
	if _screenshot_args.has("pos"):
		var pos: PackedStringArray = str(_screenshot_args["pos"]).split(",")
		player.position = Vector3(float(pos[0]), 0.0, float(pos[1]))
		_camera.position = player.position + CameraRig.shape(_camera_offset)
	if str(_screenshot_args.get("nohud", "false")) == "true":
		for child: Node in get_children():
			if child is CanvasLayer:
				(child as CanvasLayer).visible = false
	# Screenshot helpers: show the Rescuer or Elder Maren without playing their scenes.
	if str(_screenshot_args.get("show", "")) == "rescuer":
		_spawn_rescuer()
		if _screenshot_args.has("walk") and _rescuer != null:  # Batch 16 (Nov 16): her own masked walk, held mid-stride for a shot (no fade)
			NpcSprites.walk_off(self, _rescuer, RESCUER_LEAVE * 3.0, RESCUER_LEAVE_SECONDS * 6.0, 0.0)
	elif str(_screenshot_args.get("show", "")) == "maren":
		var mouth: Vector3 = area.anchors.get("gate", Vector3.ZERO) as Vector3
		_maren = _make_maren()
		ModelKit.place(self, _maren, mouth + Vector3(0.0, 0.0, 2.3), 180.0, TownPlayer.MODEL_SCALE)
		OpeningForestAtmosphere.npc_light(_maren)
		player.position = mouth + Vector3(0.0, 0.0, 0.5)
	if Session.cave_exit_pending and Session.profile != null and not _screenshot_args.has("quiet"):
		Session.cave_exit_pending = false
		_begin_cave_exit.call_deferred()
	elif not Session.flag(&"rescuer_met") and Session.profile == null and not _screenshot_args.has("quiet"):
		_play_awakening.call_deferred()
	elif Session.profile != null and not Session.flag(&"trial_cleared") and not _screenshot_args.has("quiet"):
		# A returning profile before the cave is cleared (a lost first duel): the goal is marked at once.
		_show_cave_beacon.call_deferred()
	ZoneTitleCard.show_in(self, Areas.START, _screenshot_args.is_empty() or _screenshot_args.has("card"))
	Session.save_game()


func _build_actors() -> void:
	var spawn: Vector3 = area.anchors.get("spawn", Vector3.ZERO) as Vector3
	if Session.has_start_return_position:
		spawn = Session.start_return_position
		Session.has_start_return_position = false
	player = TownPlayer.new()
	add_child(player)
	# Overnight Oct 17, Part 14: footstep puffs (the forest keeps its own fireflies and mist).
	AmbientFx.add(self, "", player)
	player.setup(area, "Hero", spawn)
	# Opening Forest, Part C: the lantern's amber pool, the cave's faint cool glow, the glowing mushrooms, mist, rays and the hero's light replace the
	# old spawn light and the beacon column (the cave mouth itself is the landmark now).
	atmosphere = OpeningForestAtmosphere.build(self, area.layout, player, Settings.graphics_quality)
	_gate_marker = Node3D.new()
	_gate_marker.position = (area.anchors.get("gate", Vector3.ZERO) as Vector3) + Vector3(0, 1.6, 0)
	add_child(_gate_marker)
	_camera = Camera3D.new()
	_camera.fov = 40.0
	add_child(_camera)
	_camera.current = true
	_camera.position = player.position + CameraRig.shape(_camera_offset)
	_camera.look_at(player.position + Vector3(0, 0.4, 0), Vector3.UP)
	if not _screenshot_args.has("noframe"):
		frame = OpeningForestFrame.attach(_camera)
	var rig: StyleRig = StyleRig.install(self, StylePresets.START, _camera, player)
	if rig != null:
		look_rig = WorldLookRig.install(self, _camera, player, rig, area)
	if rig != null and rig.ambience != null:
		rig.ambience.focus(0.45, 1.5)
	var fader: CloudFader = CloudFader.new()
	fader.camera = _camera
	fader.target = player
	add_child(fader)
	for cloud: Node3D in area.clouds:
		fader.adopt(cloud, 2.0)
	if rig != null:
		_worn_path()
	# The Opening Forest dresses itself (OpeningForestModels); the generic ZoneDressing scatter is off (playbook step 22).
	forest = StartingForest.build(self, area.layout, spawn, Settings.graphics_quality)
	if rig != null:
		painted_world = PaintedWorld.apply(self, area, StylePresets.START, PaintedContexts.start(self))


func _build_ui() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var host: Control = UIKit.layer_host(layer)
	_hud_host = host
	host.add_child(UIKit.vignette(0.6))
	dialogue = DialogueBox.new()
	host.add_child(dialogue)
	# Fresh eyes round 2 (Oct 31): the treeline self-talk is a speech bubble over the hero (the town's bark bubble), not a dialogue box -
	# it never stops the walk. Quiet while a real conversation or a cutscene runs.
	_barks = NpcBarks.new()
	_barks.name = "SelfTalk"
	_barks.blocked = func() -> bool: return _locked or dialogue.active
	add_child(_barks)
	_prompt_panel = UIKit.panel()
	_prompt_panel.position = Vector2(700, 900)
	_prompt_panel.visible = false
	host.add_child(_prompt_panel)
	_prompt_label = UIKit.label("", &"", 30, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	_prompt_panel.add_child(_prompt_label)
	var hints: Label = UIKit.label("", &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_RIGHT)
	hints.name = "HintLine"
	TownHud.bind_hints(hints, "WASD / arrows: move      E / Space / Click: interact      {open_map}: map      Esc: menu", false)  # Nov 9-10: M works here too
	hints.position = Vector2(1200, 1030)
	hints.size = Vector2(700, 30)
	host.add_child(hints)
	# Dec 4 (Part D2, the owner: back in the forest on the way to the Lab, the menu, the character screen and the equipment would
	# not open): once the opening is done the forest is an area like any other. It gets the same HUD as the town and the zones
	# (the quest tracker, the gold, the Menu button with Character, Deck, Quests, Wardrobe, Packs, Glossary, Feats and Settings)
	# and every hotkey works. During the opening it keeps its bare HUD: there is no kit to open yet.
	if opening_done():
		hud = TownHud.new()
		host.add_child(hud)
		dialogue.stand_behind(hud)
		hud.character_pressed.connect(func() -> void: _open_screen(CharacterScreen.new()))
		hud.deck_pressed.connect(_open_deck_builder)
		hud.quests_pressed.connect(_open_quest_log)
		hud.wardrobe_pressed.connect(func() -> void: _open_screen(WardrobeScreen.new()))
		hud.packs_pressed.connect(func() -> void: _open_screen(PacksScreen.new()))
		hints.visible = false  # the HUD has its own line
	# New brief, Part B: only shown once a deck actually exists (a returning profile - see
	# docs/design/open_questions.md D64); a brand-new arrival has nothing to edit yet.
	elif Session.deck != null:
		var deck_button: FancyButton = FancyButton.make("", &"", Vector2(180, 52))
		PromptText.bind(deck_button, "Deck ({open_deck})")
		# Fresh eyes Oct 30: left of the minimap ring (at x 1650 it sat under the ring's top edge).
		deck_button.position = Vector2(1440, 28)
		deck_button.pressed.connect(_open_deck_builder)
		host.add_child(deck_button)
	var overlay_canvas: CanvasLayer = CanvasLayer.new()
	overlay_canvas.layer = 8
	add_child(overlay_canvas)
	_overlay_layer = UIKit.layer_host(overlay_canvas)
	minimap = MinimapHud.new()
	host.add_child(minimap)
	minimap.setup("start", area, player, _collect_pois)
	minimap.full_map_requested.connect(_open_full_map)
	# Fix pass Nov 7 (item 14, C5 F2): in the postgame the forest is a normal zone - the quest tracker, J for the Quest Log, the goal pin on
	# the hatch (the quest marker layer resolves the "lab" spot).
	if Session.flag(&"primm_defeated"):
		if hud == null:  # Dec 4: the full HUD brings its own tracker
			var tracker: QuestTracker = QuestTracker.new()
			tracker.position = Vector2(24, 24)
			host.add_child(tracker)
		_postgame_markers = QuestMarkerLayer.install(self, Areas.START, _camera, _resolve_postgame_spot, host)
		_postgame_markers.hush = func() -> bool: return _locked or (dialogue != null and dialogue.active)  # Dec 8 (Part C1)
		if not _screenshot_args.has("plain"):
			_show_pending_popups.call_deferred()  # Dec 4: back from the Lab, its reward boxes open here
	if not _screenshot_args.is_empty():
		_shot_hooks.call_deferred()
		TownHud.bind_hints(hints, "WASD / arrows: move      E / Space / Click: interact      {open_quests}: quests      {open_map}: map      Esc: menu", false)


## Minimap points of interest: the cave gate only. The hidden tunnel is a secret and never shown. Fix pass Nov 7: in the postgame the Lab
## hatch and Rip's station too, and the tracked quest's goal pin.
func _collect_pois() -> Array[MapPoi]:
	var gate: MapPoi = MapPoi.make(MapPoi.Kind.DUNGEON, area.anchors.get("gate", Vector3.ZERO) as Vector3, "Cave gate")
	gate.objective = _beacon_on  # Fresh eyes Oct 30: the goal's dot shows through the fog and clamps to the minimap's edge
	var result: Array[MapPoi] = [gate] as Array[MapPoi]
	if area.lab_open and area.anchors.has("lab"):
		var hatch: MapPoi = MapPoi.make(MapPoi.Kind.DUNGEON, area.anchors["lab"] as Vector3, "The Lab hatch")
		hatch.dungeon_id = PathologyLab.DUNGEON_ID  # Day pass Nov 9: the map's level hint
		result.append(hatch)
	if area.anchors.has("station") and Session.flag(PathologyLab.FLAG_FOREST_OPEN):
		result.append(MapPoi.make(MapPoi.Kind.TRAVEL_PORTAL, area.anchors["station"] as Vector3, "Rift Express"))
	if _postgame_markers != null:
		_postgame_markers.add_map_pois(result)
	return result


## Fix pass Nov 7 (item 14): quest targets in the postgame forest ("lab": the hatch; "station": Rip's station).
func _resolve_postgame_spot(spot_id: String) -> Dictionary:
	if area.anchors.has(spot_id):
		return {"pos": area.anchors[spot_id] as Vector3, "top": 1.6}
	return {}


func _open_quest_log() -> void:
	if _locked or dialogue.active:
		return
	_locked = true
	var screen: QuestLogScreen = QuestLogScreen.new()
	_overlay_layer.add_child(screen)
	screen.closed.connect(func() -> void:
		screen.queue_free()
		_locked = false)


func _open_full_map() -> void:
	if _locked or dialogue.active:
		return
	_locked = true
	var screen: FullMapScreen = FullMapScreen.new()
	screen.setup("start", area, player, _collect_pois(), "The Awakening")
	_overlay_layer.add_child(screen)
	screen.closed.connect(func() -> void:
		screen.queue_free()
		_locked = false)


func _play_awakening() -> void:
	# A new game opens on the story still of the Wanderer waking up, before the first words.
	if not Session.flag(StoryStills.FLAG_WAKE_SEEN) and not _screenshot_args.has("quiet"):
		Session.set_flag(StoryStills.FLAG_WAKE_SEEN)
		_locked = true
		StoryStillScreen.play(self, StoryStills.opening_wake(), func() -> void:
			_locked = false
			_play_awakening())
		return
	_play_awakening_lines()



func _play_awakening_lines() -> void:
	var story: StoryText = load(STORY_PATH) as StoryText
	if story == null or story.awakening_lines.is_empty() or Session.flag(&"awakened"):
		_start_rescuer_scene()
		return
	Session.set_flag(&"awakened")
	Session.save_game()
	dialogue.start("", story.awakening_lines, NpcRegistry.PLAYER_ID)
	dialogue.finished.connect(_start_rescuer_scene, CONNECT_ONE_SHOT)


# ---- Story v2 prologue: the Rescuer ------------------------------------------------------------------------------------------------------


## A hooded Rescuer kneels beside the Wanderer, asks if they can still fight, has them choose the one Path they can carry (the starting deck), points to
## the Forgotten Cave and slips back into the trees.
func _start_rescuer_scene() -> void:
	_locked = true
	var rescuer_pos: Vector3 = _spawn_rescuer()
	player.face(rescuer_pos)
	_say_rescuer("prologue.rescuer.1", func() -> void:
		_say_wanderer("prologue.wanderer.1", func() -> void:
			_say_rescuer("prologue.rescuer.2", func() -> void:
				_say_wanderer("prologue.wanderer.2", func() -> void:
					_say_rescuer("prologue.rescuer.3", _choose_path_in_conversation)))))


## The hooded Rescuer, kneeling a step from the spot where the Wanderer woke. Returns where.
func _spawn_rescuer() -> Vector3:
	var spawn: Vector3 = area.anchors.get("spawn", Vector3.ZERO) as Vector3
	_rescuer = _elowen_figure(Color(0.62, 0.58, 0.7))
	# Opening Forest: standing beside the camp, behind the bedroll (the paint-over's hooded figure).
	var rescuer_pos: Vector3 = area.layout.mark("rescuer")
	ModelKit.place(self, _rescuer, rescuer_pos, rad_to_deg(atan2(spawn.x - rescuer_pos.x, spawn.z - rescuer_pos.z)), TownPlayer.MODEL_SCALE)
	OpeningForestAtmosphere.npc_light(_rescuer)
	var animation: AnimationPlayer = ModelKit.animation_player(_rescuer)
	if animation != null and animation.has_animation("Idle"):
		animation.play("Idle")
	return rescuer_pos


## Oct 21: the Rescuer is her painted sprite (ELOWEN; Apparel Part 4: the disguise RESCUER until she is named); the old hooded model only if the sprite is missing.
func _elowen_figure(model_tint: Color) -> Node3D:
	var key: String = NpcSprites.rescuer_key()
	if SpriteLibrary.has_character(key):
		return NpcSprites.make_actor(key)
	var model: Node3D = ModelKit.character("Rogue_Hooded")
	ModelKit.tint(model, model_tint)
	return model


func _say_rescuer(key: String, then: Callable) -> void:
	dialogue.start(RoyalFamily.fill("{rescuer}"), StoryText.shared().get_lines(key), "NPC-ELOWEN")
	dialogue.finished.connect(then, CONNECT_ONE_SHOT)


func _say_wanderer(key: String, then: Callable) -> void:
	dialogue.start("", StoryText.shared().get_lines(key), NpcRegistry.PLAYER_ID)
	dialogue.finished.connect(then, CONNECT_ONE_SHOT)


## The starting deck choice (moved here from the cave gate): the same four-tile screen, now asked in the Rescuer's conversation.
func _choose_path_in_conversation() -> void:
	var choice: ElementChoiceScreen = ElementChoiceScreen.new()
	_overlay_layer.add_child(choice)
	choice.chosen.connect(func(color: Affinity.Type) -> void:
		Audio.sfx(&"ui_confirm")
		choice.queue_free()
		Session.choose_starting_path(color)
		_say_rescuer("prologue.rescuer.4", _rescuer_leaves))


## Where the Rescuer walks to when she leaves the camp (from her mark), and how long it takes: a walking pace of about 1.1 m/s. North-west, into the
## trees: away from the cave path ("I'll draw them off the other way") and never across the hero.
const RESCUER_LEAVE: Vector3 = Vector3(-2.2, 0.0, -2.0)
const RESCUER_LEAVE_SECONDS: float = 2.6


func _rescuer_leaves() -> void:
	# Batch 15: she walks away (her walk frames, in the direction of her path) and fades into the trees over the last second.
	var fade: Tween = NpcSprites.walk_off(self, _rescuer, RESCUER_LEAVE, RESCUER_LEAVE_SECONDS, 1.1)
	fade.finished.connect(func() -> void:
		_rescuer.queue_free()
		_rescuer = null
		_say_wanderer("prologue.wanderer.3", func() -> void:
			_locked = false
			_show_cave_beacon()))


## Fresh eyes Oct 30: the first goal, marked. Once the Rescuer has gone (or on a return before the cave is cleared) the cave gate gets the
## quest objective's gold chevron and ground ring, the HUD's edge pointer while it is off screen, the minimap's objective dot, and the
## clearing's map is revealed. The critic walked into the treeline six times and never found the arch; a real player had no marker either.
func _show_cave_beacon() -> void:
	if _beacon != null or area == null:
		return
	_beacon_on = true
	if minimap != null:
		minimap.reveal_all()
		minimap.refresh_pois_now()
	var gate: Vector3 = area.anchors.get("gate", Vector3.ZERO) as Vector3
	_beacon = QuestMarkerLayer.install(self, Areas.START, _camera, func(_spot_id: String) -> Dictionary: return {}, _hud_host)
	_beacon.set_fixed_objective({"pos": gate, "top": 1.9})
	_beacon.hush = func() -> bool: return _locked or (dialogue != null and dialogue.active)  # Dec 8 (Part C1): the cave beacon and its arrow too


## Walking into the treeline (outside the nooks and the tunnel, which are secrets on purpose) makes the Wanderer talk themselves back to the cave. No exploring yet.
func _check_forest_edge(delta: float) -> void:
	_self_talk_cooldown = maxf(0.0, _self_talk_cooldown - delta)
	if _self_talk_cooldown > 0.0 or _locked or dialogue.active or not Session.flag(&"rescuer_met") or Session.flag(&"trial_cleared"):
		return
	for key: String in area.anchors.keys():
		if key.begins_with("hidden_chest_") or key == "tunnel":
			var secret: Vector3 = area.anchors[key] as Vector3
			if Vector2(player.position.x - secret.x, player.position.z - secret.z).length() < 2.2:
				return
	# The side nook is optional exploration: no talking back there either.
	if area.layout.is_quiet(Vector2(player.position.x, player.position.z)):
		return
	# Overnight Nov 4-5, Part 8 (fresh critic #3): the arch is at the floor's edge too - the bubble fired there and its nudge "back toward
	# the cave" pushed the hero out of the gate's reach, so E said a line instead of entering. No self-talk near the arch.
	if _near_gate or _gate_distance() <= GATE_RADIUS + 1.0:
		return
	var at_edge: bool = false
	for step: int in range(8):
		var angle: float = TAU * float(step) / 8.0
		var probe: Vector3 = player.position + Vector3(cos(angle), 0.0, sin(angle)) * EDGE_PROBE
		if not area.is_floor_at(probe):
			at_edge = true
			break
	if not at_edge:
		return
	_self_talk_cooldown = 9.0
	var lines: Array[String] = StoryText.shared().get_lines("prologue.self_talk")
	var line: String = lines[_self_talk_index % lines.size()]
	_self_talk_index += 1
	# Fresh eyes round 2 (Oct 31): a bubble over the hero's head instead of a dialogue box (the second critic sat with a held walk key and
	# an open text box). `self_talk_line()` says what is up, for the smokes.
	_barks.say(player, line)
	# Turned gently back toward the cave.
	var gate: Vector3 = area.anchors.get("gate", Vector3.ZERO) as Vector3
	var back: Vector3 = player.position.move_toward(Vector3(gate.x, player.position.y, gate.z + 1.2), 0.9)
	if area.is_walkable(back):
		player.position = back


# ---- Story v2: Elder Maren waits at the cave mouth ----------------------------------------------------------------------------------------


func _begin_cave_exit() -> void:
	_locked = true
	var gate: Vector3 = area.anchors.get("gate", Vector3.ZERO) as Vector3
	player.position = gate + Vector3(0.0, 0.0, 0.5)
	_camera.position = player.position + CameraRig.shape(_camera_offset)
	var maren_pos: Vector3 = gate + Vector3(0.0, 0.0, 2.3)
	_maren = _make_maren()
	ModelKit.place(self, _maren, maren_pos, 180.0, TownPlayer.MODEL_SCALE)
	OpeningForestAtmosphere.npc_light(_maren)
	player.face(maren_pos)
	_say_maren("cave_mouth.maren", func() -> void:
		_say_wanderer("cave_mouth.wanderer", func() -> void:
			_say_maren("cave_mouth.maren_end", func() -> void:
				Session.set_flag(&"maren_met")
				Session.save_game()
				SceneManager.go_to_town())))


## Elder Maren: the painted tortoise sprite (TALK pose while she speaks); the Mage model with a shell stays as the fallback when the sprite art is missing.
func _make_maren() -> Node3D:
	if SpriteLibrary.has_character("ELDER"):
		var actor: SpriteActor = SpriteActor.new()
		actor.character = "ELDER"
		actor.follow_cosmetics = false
		actor.natural_scale = TownPlayer.MODEL_SCALE
		actor.name = "Sprite_Maren"
		return actor
	var model: Node3D = ModelKit.character("Mage")
	TortoiseKit.add_shell(model)
	return model


func _say_maren(key: String, then: Callable) -> void:
	dialogue.start("Elder Maren", StoryText.shared().get_lines(key), "NPC-ELDER")
	dialogue.finished.connect(then, CONNECT_ONE_SHOT)


func _process(delta: float) -> void:
	var target: Vector3 = player.position + CameraRig.shape(_camera_offset)
	if _maren is SpriteActor:
		(_maren as SpriteActor).talking = dialogue != null and dialogue.active
	_camera.position = _camera.position.lerp(target, 1.0 - exp(-5.0 * delta))
	if _custom_camera:
		_camera.look_at(player.position + Vector3(0, 0.4, 0), Vector3.UP)
	else:
		_camera.rotation_degrees = Vector3(-atan2(CAMERA_OFFSET.y, CAMERA_OFFSET.z) * 180.0 / PI, 0.0, 0.0)
	_check_forest_edge(delta)
	_update_prompt()
	player.input_enabled = not _locked and not dialogue.active


## Both the cave gate and (on a brand-new profile only) the hidden tunnel share the one prompt
## panel - the gate wins if both were ever in range at once, which never happens in practice given
## how far apart they are.
## How far the hero stands from the cave arch, on the ground.
func _gate_distance() -> float:
	var gate: Vector3 = area.anchors.get("gate", Vector3.ZERO) as Vector3
	return Vector2(player.position.x - gate.x, player.position.z - gate.z).length()


func _update_prompt() -> void:
	if _locked or dialogue.active:
		_prompt_panel.visible = false
		_near_gate = false
		_near_tunnel = false
		_chest_near = ""
		_post_near = ""
		return
	var gate_distance: float = _gate_distance()
	var was_near_gate: bool = _near_gate
	_near_gate = gate_distance <= GATE_RADIUS
	var near_tunnel_now: bool = false
	if not Session.flag(&"trial_cleared") and area.anchors.has("tunnel"):
		var tunnel: Vector3 = area.anchors["tunnel"] as Vector3
		var tunnel_distance: float = Vector2(player.position.x - tunnel.x, player.position.z - tunnel.z).length()
		near_tunnel_now = tunnel_distance <= TUNNEL_RADIUS
	var was_near_tunnel: bool = _near_tunnel
	_near_tunnel = near_tunnel_now
	if (_near_gate and not was_near_gate) or (_near_tunnel and not was_near_tunnel):
		Audio.sfx(&"ui_tick", -10.0)
	_chest_near = _find_chest_in_reach()
	_post_near = _find_postgame_spot()
	if _near_gate:
		_prompt_label.text = "[E]  Enter the cave"
	elif _post_near != "":
		_prompt_label.text = _postgame_prompt(_post_near)
	elif _chest_near != "":
		_prompt_label.text = "[E]  Open the chest"
	elif _near_tunnel:
		_prompt_label.text = "[E]  Slip through the tunnel"
	else:
		_prompt_panel.visible = false
		return
	_prompt_label.text = PromptText.render(_prompt_label.text)  # controller support (Oct 26): "[A]" while a pad is in use
	_prompt_panel.visible = true
	_prompt_panel.reset_size()
	_prompt_panel.position.x = (1920.0 - _prompt_panel.size.x) * 0.5


func _unhandled_input(event: InputEvent) -> void:
	# Controller support (Oct 26): a pad press meant for a focused menu control (the HUD menu) is not also a world action
	if UiInput.pad_focus_busy(event, self):
		return
	# New brief, Part B: the deck builder hotkey works here too, once a deck actually exists to
	# edit (a returning profile after an abandoned run - a brand-new arrival has no deck yet,
	# see docs/design/open_questions.md D64).
	if not _locked and not dialogue.active and event.is_action_pressed(&"open_map"):
		get_viewport().set_input_as_handled()
		_open_full_map()
		return
	if not _locked and not dialogue.active and (Session.flag(&"primm_defeated") or opening_done()) and event.is_action_pressed(&"open_quests"):
		get_viewport().set_input_as_handled()
		_open_quest_log()
		return
	# Dec 4 (Part D2): after the opening, C, P and the wardrobe key open their screens here as everywhere
	if not _locked and not dialogue.active and opening_done():
		for action: StringName in MENU_SCREENS.keys():
			if event.is_action_pressed(action):
				get_viewport().set_input_as_handled()
				_open_screen(menu_screen(action))
				return
	if not _locked and not dialogue.active and Session.deck != null and event.is_action_pressed(&"open_deck"):
		get_viewport().set_input_as_handled()
		_open_deck_builder()
		return
	# Overnight Nov 17 (the first-30-minutes critic's #5: J, C and P did nothing here, with no word why): the hero says where they open
	if not _locked and not dialogue.active and not Session.flag(&"primm_defeated") and not opening_done():
		for action: StringName in [&"open_quests", &"open_character", &"open_packs", &"open_wardrobe"]:
			if event.is_action_pressed(action):
				get_viewport().set_input_as_handled()
				if _barks != null:
					_barks.say(player, "No quests, no kit, no packs out here. That all starts in town, past the cave.")
				return
	if _locked or dialogue.active:
		return
	# New brief (third), Part D: the hidden tunnel - E/Space only, like the town's hidden chests
	# (no marker to click on).
	if _chest_near != "" and not _near_gate and (event.is_action_pressed(&"interact")):
		get_viewport().set_input_as_handled()
		_open_chest(_chest_near)
		return
	if _post_near != "" and not _near_gate and (event.is_action_pressed(&"interact")):
		get_viewport().set_input_as_handled()
		_use_postgame(_post_near)
		return
	if _near_tunnel and not _near_gate:
		if event.is_action_pressed(&"interact"):
			get_viewport().set_input_as_handled()
			_enter_tunnel()
		return
	if not _near_gate:
		return
	if event.is_action_pressed(&"interact"):
		get_viewport().set_input_as_handled()
		_enter_gate()
		return
	if event is InputEventMouseButton:
		var click: InputEventMouseButton = event as InputEventMouseButton
		if click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			if _camera.unproject_position(_gate_marker.position).distance_to(click.position) <= CLICK_PICK_RADIUS:
				get_viewport().set_input_as_handled()
				_enter_gate()


## The id of the unopened hidden chest within CHEST_RADIUS of the hero, or "".
func _find_chest_in_reach() -> String:
	for id: String in StartingAreaBuilder.HIDDEN_CHESTS.keys():
		if Session.found_secret(_chest_secret(id)):
			continue
		var pos: Vector3 = area.anchors.get("hidden_chest_%s" % id, Vector3.ZERO) as Vector3
		if Vector2(player.position.x - pos.x, player.position.z - pos.z).length() <= CHEST_RADIUS:
			return id
	return ""


static func _chest_secret(id: String) -> String:
	return "hidden_chest_%s" % id


## Opens a nook chest: the lid swings up, then the reward box (gold only here - there is no profile yet) until the player confirms.
func _open_chest(id: String) -> void:
	var pos: Vector3 = area.anchors.get("hidden_chest_%s" % id, Vector3.ZERO) as Vector3
	player.face(pos)
	if Session.found_secret(_chest_secret(id)):
		return
	Session.discover_secret(_chest_secret(id))
	var reward: Dictionary = {"gold": int((StartingAreaBuilder.HIDDEN_CHESTS[id] as Dictionary)["gold"])}
	var summary: RewardSummary = Session.grant_chest_reward(reward, "Hidden chest")
	Session.save_game()
	_locked = true
	player.input_enabled = false
	Audio.sfx(&"chest_open")
	Audio.sfx(&"coins", 0.0, 0.05)
	ChestKit.open_animated(area.chest_nodes.get(id) as Node3D)
	await get_tree().create_timer(0.7).timeout
	var popup: RewardPopup = RewardPopup.make(summary)
	_overlay_layer.add_child(popup)
	Audio.sfx(&"ui_open")
	popup.finished.connect(func() -> void:
		popup.queue_free()
		_locked = false
		Audio.sfx(&"ui_close", -4.0))


func _enter_gate() -> void:
	Audio.sfx(&"ui_select")
	var dialog: ConfirmDialog = ConfirmDialog.ask(
		_overlay_layer, StoryText.shared().text("start.gate_title"),
		StoryText.shared().text("start.gate_prompt"),
		"Enter", "Not yet",
	)
	_locked = true
	dialog.confirmed.connect(_confirm_enter)
	dialog.cancelled.connect(func() -> void: _locked = false)


## New brief (third), Part D: the hidden tunnel - a short flavor line so it feels intentional (not
## a shortcut nobody wrote for), then the same element choice as the real gate, then straight to
## town: a legal 45-card deck, the tutorial's own total XP/gold, and the tutorial-complete flags
## (`Session.skip_tutorial_via_secret_tunnel`), no dungeon in between.
func _enter_tunnel() -> void:
	Audio.sfx(&"ui_select")
	_locked = true
	dialogue.start("", StoryText.shared().get_lines("start.tunnel"), NpcRegistry.PLAYER_ID)
	dialogue.finished.connect(func() -> void:
		if Session.profile != null:
			# The Path was already chosen in the Rescuer's conversation; the shortcut keeps it.
			Session.skip_tutorial_via_secret_tunnel(Session.profile.primary_affinity)
			SceneManager.go_to_town()
			return
		var choice: ElementChoiceScreen = ElementChoiceScreen.new()
		_overlay_layer.add_child(choice)
		choice.chosen.connect(func(color: Affinity.Type) -> void:
			Audio.sfx(&"ui_confirm")
			choice.queue_free()
			Session.skip_tutorial_via_secret_tunnel(color)
			SceneManager.go_to_town()), CONNECT_ONE_SHOT)


## Part C: the element is chosen once, before the very first attempt. A retry after an abandoned
## run (the profile already exists) skips straight back into the dungeon with that same element.
func _open_deck_builder() -> void:
	Audio.sfx(&"ui_open")
	_locked = true
	var screen: DeckbuilderScreen = DeckbuilderScreen.new()
	_overlay_layer.add_child(screen)
	screen.closed.connect(func() -> void:
		screen.queue_free()
		_locked = false
		Audio.sfx(&"ui_close", -4.0))


## Dec 4 (screenshots): `--stand=station` puts the hero in front of Rip's station, `--open=menu` opens the HUD's menu,
## `--open=character` the Character screen.
func _shot_hooks() -> void:
	if str(_screenshot_args.get("stand", "")) == "station" and area.anchors.has("station") and player != null:
		player.position = (area.anchors["station"] as Vector3) + Vector3(-1.6, 0.0, 2.4)
	match str(_screenshot_args.get("open", "")):
		"menu":
			if hud != null:
				hud.toggle_menu()
		"character":
			_open_screen(CharacterScreen.new())


## Dec 4 (Part D2): the town's HUD, here once the opening is done (null during the opening).
var hud: TownHud
## The screens the hotkeys open after the opening (the Deck Station and the Quest Log have their own functions).
const MENU_SCREENS: Dictionary = {&"open_character": "character", &"open_packs": "packs", &"open_wardrobe": "wardrobe"}


## True once the opening is over: the hero has a profile and has come through the Forgotten Cave (or the hidden tunnel). From then
## on the forest is a normal area, whenever and however the hero comes back to it.
static func opening_done() -> bool:
	return Session.profile != null and Session.profile.intro_dungeon_cleared


static func menu_screen(action: StringName) -> Control:
	match str(MENU_SCREENS.get(action, "")):
		"character":
			return CharacterScreen.new()
		"packs":
			return PacksScreen.new()
		"wardrobe":
			return WardrobeScreen.new()
	return null


## Opens a menu screen over the forest (it closes itself with its `closed` signal).
func _open_screen(screen: Control) -> void:
	if screen == null:
		return
	if _locked or dialogue.active or _popup_open:
		screen.free()
		return
	Audio.sfx(&"ui_open")
	_locked = true
	_overlay_layer.add_child(screen)
	screen.connect(&"closed", func() -> void:
		screen.queue_free()
		_locked = false
		Audio.sfx(&"ui_close", -4.0))


func _confirm_enter() -> void:
	Audio.sfx(&"door")
	if Session.flag(&"trial_cleared"):
		Session.begin_trial()
		return
	if Session.has_profile():
		Session.begin_intro_trial(Session.profile.primary_affinity)
		return
	var choice: ElementChoiceScreen = ElementChoiceScreen.new()
	_overlay_layer.add_child(choice)
	choice.chosen.connect(func(color: Affinity.Type) -> void:
		Audio.sfx(&"ui_confirm")
		choice.queue_free()
		Session.begin_intro_trial(color))


# ---- Story v2 Part H: the forest after Primm falls --------------------------------------------------------------------------------------


func _postgame_anchor(id: String) -> Vector3:
	match id:
		"station":
			return area.layout.mark("station")
		"rescuer":
			return area.layout.mark("rescuer_post")
	return area.anchors.get(id, Vector3.ZERO) as Vector3


## Once Rip has opened the forest: his rift station beside the cave, the hatch to the Path-ology Lab and (when freed) the Rescuer with their hood down.
func _build_postgame() -> void:
	if not Session.flag(PathologyLab.FLAG_FOREST_OPEN) or _screenshot_args.has("plain"):
		return
	var travel: StoryText = StoryText.shared()
	var pos: Vector3 = _postgame_anchor("station")
	_station = FastTravelStation.new()
	add_child(_station)
	_station.position = pos
	_station.icon_sign = true
	# Dec 4 (Part D3): the forest's station was built at 0.62 of the others' size; `build` gives every station the one size
	_station.build(travel.get_lines("travel.sign.forest"), true)
	area.obstacles.append(Vector3(pos.x, pos.z, FastTravelStation.FOOTPRINT))
	var rip: Dictionary = NpcSprites.rift_operator()
	_rip = rip["node"] as Node3D
	var rip_pos: Vector3 = pos + Vector3(1.9, 0.0, 0.6)  # Dec 4: beside the full-size station (he stood inside its frame at 1.2)
	ModelKit.place(self, _rip, rip_pos, -40.0, TownPlayer.MODEL_SCALE * (1.0 if _rip is SpriteActor else 1.2))
	area.obstacles.append(Vector3(rip_pos.x, rip_pos.z, 0.3))
	var animation: AnimationPlayer = ModelKit.animation_player(_rip)
	if animation != null and animation.has_animation("Idle"):
		animation.play("Idle")
	# Dec 4 (Part D3): the spot in front of the station (where the Rift Express sets the hero down, and where E reaches Rip) lies
	# outside the full-size station's blocked circle; at 1 m it was inside it, and no route led from there to the Lab's hatch
	area.anchors["station"] = pos + Vector3(0.0, 0.0, FastTravelStation.FOOTPRINT + 0.7)
	if Session.flag(PathologyLab.FLAG_RESCUER_FREED):
		_rescuer_npc = _elowen_figure(Color(0.78, 0.76, 0.86))
		var spot: Vector3 = _postgame_anchor("rescuer")
		var spawn: Vector3 = area.anchors.get("spawn", Vector3.ZERO) as Vector3
		ModelKit.place(self, _rescuer_npc, spot, rad_to_deg(atan2(spawn.x - spot.x, spawn.z - spot.z)), TownPlayer.MODEL_SCALE)
		OpeningForestAtmosphere.npc_light(_rescuer_npc)
		area.obstacles.append(Vector3(spot.x, spot.z, 0.3))
		area.anchors["rescuer"] = spot


## The postgame thing within reach: "station", "lab", "rescuer" or "".
func _find_postgame_spot() -> String:
	if not Session.flag(PathologyLab.FLAG_FOREST_OPEN):
		return ""
	var reach: Dictionary = {"station": 1.9, "lab": 1.6, "rescuer": 1.5}
	for id: String in reach.keys():
		if not area.anchors.has(id):
			continue
		var anchor: Vector3 = area.anchors[id] as Vector3
		if Vector2(player.position.x - anchor.x, player.position.z - anchor.z).length() <= float(reach[id]):
			if id == "lab" and not area.lab_open:
				continue
			return id
	return ""


func _postgame_prompt(id: String) -> String:
	match id:
		"station":
			return "[E]  Talk to Rip (Rift Express)"
		"lab":
			return "[E]  Descend into the Path-ology Lab"
		"rescuer":
			return "[E]  Talk to %s" % RoyalFamily.fill("{rescuer}")
	return ""


func _use_postgame(id: String) -> void:
	Audio.sfx(&"ui_select")
	match id:
		"station":
			_use_station()
		"lab":
			_enter_lab()
		"rescuer":
			var key: String = "postgame.rescuer.cleared" if Session.flag(PathologyLab.FLAG_CLEARED) else "postgame.rescuer.freed"
			# Dec 4 (Part C8): she takes the quest and gives the Lab's rewards; the boxes open when she has finished speaking
			if lab_hand_in_waits():
				key = "postgame.rescuer.hand_in"
			player.face(area.anchors["rescuer"] as Vector3)
			dialogue.start(RoyalFamily.fill("{rescuer}"), StoryText.shared().get_lines(key), "NPC-ELOWEN")
			dialogue.finished.connect(func() -> void:
				if Session.lab_hand_in():
					_show_pending_popups(), CONNECT_ONE_SHOT)


## Dec 4 (Part C8): true while Elowen has something to hand over (the quest is ready, the Lab's rewards wait, or an old save cleared
## the Lab and never got the Lens).
static func lab_hand_in_waits() -> bool:
	if Session.profile == null:
		return false
	if not Session.quests_ready_for(PathologyLab.TURN_IN_NPC).is_empty() or Session.flag(PathologyLab.FLAG_REWARD_WAITING):
		return true
	var piece: EquipmentData = Session.content.equipment_piece(PathologyLab.REWARD_EQUIPMENT_ID)
	return Session.flag(PathologyLab.FLAG_CLEARED) and piece != null and not Session.profile.owned_equipment.has(piece)


var _popup_open: bool = false


## Dec 4 (Part C8): the reward boxes that wait in the session (a quest handed in here, the Lab's first clear), one after another.
## The forest never showed them: they waited for the next visit to town.
func _show_pending_popups() -> void:
	if _popup_open or Session.pending_popups.is_empty() or not is_inside_tree():
		return
	_popup_open = true
	_locked = true
	var popup: RewardPopup = RewardPopup.make(Session.pending_popups.pop_front() as RewardSummary)
	_overlay_layer.add_child(popup)
	Audio.sfx(&"ui_open")
	popup.finished.connect(func() -> void:
		popup.queue_free()
		_popup_open = false
		_locked = false
		_show_pending_popups())


func _use_station() -> void:
	var travel: StoryText = StoryText.shared()
	var lines: Array[String] = travel.get_lines("travel.return.forest")
	if not Session.flag(&"rift_met_forest"):
		Session.set_flag(&"rift_met_forest")
		lines = travel.get_lines("travel.intro.forest")
	_locked = true
	dialogue.start(travel.text("travel.operator.forest"), lines)
	dialogue.finished.connect(func() -> void:
		var screen: FastTravelScreen = FastTravelScreen.new()
		screen.here = FastTravel.FOREST
		screen.destination_chosen.connect(func(station_id: String) -> void:
			screen.queue_free()
			RiftTrip.run(self, _overlay_layer, dialogue, _station, travel.text("travel.operator.forest"), station_id))
		screen.closed.connect(func() -> void:
			screen.queue_free()
			_locked = false)
		_overlay_layer.add_child(screen), CONNECT_ONE_SHOT)


func _enter_lab() -> void:
	if not Session.any_deck_valid():
		var problems: Array[DeckValidator.Issue] = Session.deck_issues()
		var message: String = problems[0].message if not problems.is_empty() else "Your deck is not legal."
		dialogue.start("", ["My deck is not ready for this. %s" % message] as Array[String], NpcRegistry.PLAYER_ID)
		return
	_locked = true
	var dialog: ConfirmDialog = ConfirmDialog.ask(
		_overlay_layer, "The Path-ology Lab",
		"A clean steel hatch, and below it a white staircase. This is where the Wanderer was kept. The place is far deadlier than the castle, and no room down there simply heals you: a few offer a little HP back, each at a price or a risk. Go down?",
		"Descend", "Not yet",
	).with_level_hint(PathologyLab.DUNGEON_ID)  # Day pass Nov 9
	dialog.confirmed.connect(func() -> void:
		DeckPicker.guard(_overlay_layer, func() -> void:
			Audio.sfx(&"door")
			Session.set_flag(StringName(QuestDefinitions.FLAG_LAB_ENTERED))
			Session.enter_lab(), func() -> void: _locked = false))
	dialog.cancelled.connect(func() -> void: _locked = false)


# ---- Screenshot helpers -----------------------------------------------------------------


func screenshot_ready() -> bool:
	return true


## The worn dirt path from the camp to the cave mouth (the flat look; the painted ground paints it from the same line), so the first thing the eye finds is where to go.
func _worn_path() -> void:
	var spawn: Vector3 = area.anchors.get("spawn", Vector3.ZERO) as Vector3
	var points: Array[Vector3] = [spawn]
	for p: Vector2 in OpeningForestLayout.PATH:
		points.append(Vector3(p.x, 0.0, p.y))
	_worn_path_node = GroundDecals.add_path(self, points, GroundDecals.Kind.WORN_PATH, OpeningForestLayout.PATH_HALF * 1.5, [Color("8a7458"), Color("6a5a48")], 3.0)
	if area.lab_open:
		# Overnight Nov 4-5, Part 1: the postgame trail south to the Lab hatch is worn dirt as well (the painted ground paints it from the same line)
		var trail: Array[Vector3] = []
		for p: Vector2 in OpeningForestLayout.LAB_PATH:
			trail.append(Vector3(p.x, 0.0, p.y))
		_lab_trail_node = GroundDecals.add_path(self, trail, GroundDecals.Kind.WORN_PATH, OpeningForestLayout.LAB_PATH_HALF * 1.6, [Color("8a7458"), Color("6a5a48")], 7.0)
