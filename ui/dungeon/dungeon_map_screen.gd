class_name DungeonMapScreen
extends Control
## The dungeon node map: nodes joined by paths over a 3D diorama, the party marker, the run's
## HP bar, and the entry points for battles, the challenge and the shrine.

const MAP_ORIGIN: Vector2 = Vector2(120.0, 150.0)
const MAP_EXTENT: Vector2 = Vector2(1680.0, 880.0)
## Big maps (Primm's Castle, 30 nodes) draw their nodes smaller so the rows and columns do not overlap.
const DENSE_NODE_COUNT: int = 18
const DENSE_NODE_SCALE: float = 0.78

var map: DungeonMap
var run: DungeonRun
var _buttons: Dictionary = {}
var _paths: MapPaths
var _marker: Control
var _info_title: Label
var _info_body: RichTextLabel
var _hp_label: Label
var _hp_bar: ProgressBar
var _modal: Control
var _busy: bool = false
var _screenshot_args: Dictionary = {}
var _dialogue: DialogueBox
## Set while inside a zone's final dungeon (Part E): its data (foes, events, backdrop).
var _main_def: MainDungeonDef
## The dungeon list entry of this map and its painted map (null when the dungeon has no image yet: the placeholder diorama is used then).
var _plan: DungeonCatalog.Blueprint
var _art: Texture2D
## Where the painted map sits on the 1920x1080 screen: as large as fits, never cropped (3:2 art leaves a band at each side).
var _art_rect: Rect2 = Rect2(0.0, 0.0, 1920.0, 1080.0)
## The `Audio.push_music` token of a story node's cue (0 = none).
var _story_music: int = 0
var _info_panel: PanelContainer
var _rules_panel: PanelContainer


func screenshot_prepare(args: Dictionary) -> void:
	_screenshot_args = args


func _ready() -> void:
	PadFocus.register(self)  # controller support (Oct 26): the pad focuses this screen's buttons
	SceneManager.pause_allowed = true
	Audio.play_music(StringName(MusicDirector.dungeon_exploration(MusicDirector.session_dungeon_id())))
	Audio.set_ambience(ZoneSoundscape.dungeon_profile(MusicDirector.session_dungeon_id()))  # Overnight Oct 30-31, Part 8: a quiet bed per dungeon
	if not Session.in_dungeon() and _screenshot_args.has("dungeon"):
		_prepare_dungeon_for_screenshot()
	elif not Session.in_dungeon() and _screenshot_args.has("main"):
		_prepare_main_dungeon_for_screenshot()
	elif not Session.in_dungeon() and _screenshot_args.has("mini"):
		_prepare_mini_dungeon_for_screenshot()
	elif not Session.in_dungeon():
		Session.ensure_game()
		Session.dungeon_map = TrialOfTheHollow.build_map()
		Session.run = DungeonRun.enter(Session.profile, Session.deck, [] as Array[ModifierSource])
		var progress: int = int(_screenshot_args.get("progress", 0))
		for step: int in range(progress):
			Session.dungeon_map.complete(Session.dungeon_map.available()[0].id)
			if _screenshot_args.has("damage"):
				Session.run.lose_hp(int(_screenshot_args["damage"]))
	map = Session.dungeon_map
	run = Session.run
	if Session.main_dungeon_active or Session.mini_active:
		_main_def = MainDungeons.def(Session.dungeon_key)
	_plan = _find_plan()
	_note_fog()
	_art = MapArt.texture_for(_plan.map_id) if _plan != null else null
	if _art != null:
		_build_art()
	else:
		# No painted map for this dungeon yet: the placeholder diorama backdrop.
		if Session.main_dungeon_active:
			add_child(DungeonBackdrop.make(_main_def.backdrop))
		else:
			var backdrop: ArenaBackdrop = ArenaBackdrop.new()
			backdrop.zone_id = Session.zone_run.zone_id if (Session.mini_active and Session.zone_run != null) else "hollow"
			add_child(backdrop)
		var dim: ColorRect = ColorRect.new()
		dim.color = Color(0.03, 0.02, 0.07, 0.25)
		UIKit.full_rect(dim)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dim)
		add_child(UIKit.vignette(0.85))
	_build_board()
	_build_hud()
	_build_nodes()
	if _screenshot_args.has("scroll"):  # `--scroll=top|bottom|<pixels>`: a shot of a scrolling map at that place
		var where: String = str(_screenshot_args["scroll"])
		set_scroll(0.0 if where == "top" else (_scroll_max if where == "bottom" else float(where)))
	_refresh_hp()
	_build_dungeon_extras()
	_dialogue = DialogueBox.new()
	_dialogue.z_index = 150
	add_child(_dialogue)
	# Nov 11 (late critic #7): the hovered node's info panel poked out from behind the box through a whole scene (Primm's Model Room).
	_dialogue.visibility_changed.connect(func() -> void:
		if _dialogue.visible and _info_panel != null:
			_info_panel.visible = false)
	if _screenshot_args.has("open"):
		_open_from_screenshot.call_deferred(str(_screenshot_args["open"]))
	EventBus.tutorial_event.emit(&"map_entered")
	if _screenshot_args.is_empty() or _screenshot_args.has("tip"):
		# Fix pass Nov 7: the tip sits low (item 5, C1 F4: at y 140 it was under the title scroll) and states the dungeon rule (owner
		# decision D2) and the no-cost defeat (D1).
		TipPanel.show_once(self, &"tip_map", "The dungeon map", map_tip_text(), Vector2(560, 800), _next_steps_rect, [], 700.0)
	if not _screenshot_args.has("quiet"):  # `--quiet=true`: a shot of the bare map (no story scene, no after-fight event)
		_play_pending_after_story.call_deferred()
		_play_start_talk.call_deferred()
	_show_draft_pick.call_deferred()
	_offer_silver_reserve.call_deferred()
	if Session.boss_phase_pending and Session.main_dungeon_active:
		_begin_boss_phase.call_deferred()


## Nov 25 night (Part D.2): the Shattered Gallery's Silver Reserve - at the Cracked Frame, before the first fight, the player picks one of
## three boons (drawn from `ShatteredGallery.SILVER_BOONS` by the run's seed). It lasts for the run, so it is offered once.
func _offer_silver_reserve() -> void:
	if Session.dungeon_key != ShatteredGallery.DUNGEON_ID or run == null or ShatteredGallery.has_silver(run) or _modal != null:
		return
	if not _screenshot_args.is_empty() and not _screenshot_args.has("silver"):
		return
	if story_busy():
		_after_story(_offer_silver_reserve)  # Dec 17 (Part B): never under the gate's own scene
		return
	var start: DungeonMap.MapNode = map.nodes[0] if not map.nodes.is_empty() else null
	_open_modal(EventScreen.make(ShatteredGallery.silver_event(Session.silver_seed()), Session.dungeon_key), start.id if start != null else 0)


## Fable big pass Nov 23: a dungeon draft's offer on the table (the pick of three after a fight, the Trade Counter, the Chained
## Vault) opens over the map as the draft table; taking, swapping or passing closes it.
## Dec 17 (Part B, the owner's report: after Vivienne Quota fell in a House of Gains draft, her box and portrait stayed over "A
## champion's prize: take one of three", covered the cards and took no clicks until the next screen). The map started the
## after-fight story and this table in the same frame; the table lay under the box (z 100 against 150) but over it for the
## mouse, so no click reached the story. The table now waits until the story is over (every box of the scene read or skipped, a
## cutscene closed), then opens. `PickGuard` is the net under it and under every other pick screen.
func _show_draft_pick() -> void:
	if not Session.draft_dungeon_active or Session.draft == null or Session.draft.offer.is_empty() or _modal != null:
		return
	if story_busy() and not PickGuard.old_fault:
		_after_story(_show_draft_pick)
		return
	var screen: DraftScreen = DraftScreen.new()
	screen.name = "DraftPick"
	PickGuard.register(screen, not PickGuard.old_fault)
	screen.dungeon_mode = true
	screen.covers_world = false
	screen.z_index = 100
	_modal = screen
	add_child(screen)
	screen.closed.connect(func() -> void:
		if is_instance_valid(screen):
			screen.queue_free()
		_modal = null
		_refresh_hp())


## True while the map is telling something: a conversation box is up, a chain of story steps is running (between two of its
## boxes too), or a cutscene is open.
func story_busy() -> bool:
	if _story_steps > 0 or (_dialogue != null and (_dialogue.active or _dialogue.has_meta(StoryScenePlayer.PLAYING))):
		return true
	for child: Node in get_children():
		if child is CutsceneScreen and not child.is_queued_for_deletion():
			return true
	return false


## Dec 17 (Part B, the controller's half of the stuck box): a focused room button takes the pad's A (and Space / Enter) before the
## dialogue box can, so a scene on the map could not be read with a controller once a room had the focus (the pad focuses the
## next room as the map opens). While the map tells something no control of the map keeps the focus; the pad's next direction
## press after the story brings it back (`PadFocus`).
func _keep_focus_off_the_map_while_telling() -> void:
	if _dialogue == null or not _dialogue.active:
		return
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused == null or not is_ancestor_of(focused) or _dialogue.is_ancestor_of(focused):
		return
	if _modal != null and (_modal == focused or _modal.is_ancestor_of(focused)):
		return
	for child: Node in get_children():
		if child is ConfirmDialog and (child == focused or child.is_ancestor_of(focused)):
			return  # "Skip this scene?" keeps its buttons
	focused.release_focus()


## Calls `then` once the story in hand is over (one waiter per callable; nothing when the map has gone).
func _after_story(then: Callable) -> void:
	var key: String = str(then.get_method())
	if _story_waiters.has(key):
		return
	_story_waiters[key] = true
	while is_inside_tree() and story_busy():
		await get_tree().process_frame
	_story_waiters.erase(key)
	if is_inside_tree():
		then.call()


## Brief 10: between the final boss's phases the map plays the scene (`primm_p1` / `primm_p2`) and then starts the next duel.
func _begin_boss_phase() -> void:
	var boss: DungeonMap.MapNode = map.boss()
	if boss == null:
		return
	_busy = true
	var scene_id: String = "primm_p%d" % Session.boss_phase
	Session.boss_phase_pending = false
	var start: Callable = func() -> void:
		Audio.sfx(&"door")
		Session.start_battle(Session.make_dungeon_battle(boss))
	if CutsceneDefs.has_scene(scene_id):
		_show_cutscene(start, scene_id)
	else:
		start.call()


## Screenshot/dev only: enter any dungeon of the dungeon list by ID (`--dungeon=D-HOG`, `S-TOWN`... plus `--progress=N`); D-TUT is the Forgotten Cave.
func _prepare_dungeon_for_screenshot() -> void:
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.find(str(_screenshot_args["dungeon"]))
	if plan == null:
		return
	Session.ensure_game()
	if plan.type == DungeonCatalog.TYPE_TUTORIAL:
		Session.dungeon_map = TrialOfTheHollow.build_map()
		Session.run = DungeonRun.enter(Session.profile, Session.deck, [] as Array[ModifierSource])
		for step: int in range(int(_screenshot_args.get("progress", 0))):
			Session.dungeon_map.complete(Session.dungeon_map.available()[0].id)
		return
	if not plan.is_side() and not plan.is_postgame() and ZoneDefs.has_def(plan.zone_id):  # Nov 25: the Shuffled Halls have no zone (the generic branch below)
		_screenshot_args["main"] = plan.zone_id
		_prepare_main_dungeon_for_screenshot()
	elif ZoneDefs.has_def(plan.zone_id) and not plan.is_postgame():
		_screenshot_args["mini"] = plan.zone_id
		_prepare_mini_dungeon_for_screenshot()
	else:
		Session.dungeon_key = plan.id
		Session.dungeon_map = MainDungeons.build_map(plan.id)
		Session.run = DungeonRun.enter(Session.profile, Session.deck, [] as Array[ModifierSource])
		Session.mini_active = true
		Session.town_side_active = true
		for step: int in range(int(_screenshot_args.get("progress", 0))):
			var choices: Array[DungeonMap.MapNode] = Session.dungeon_map.available()
			if choices.is_empty():
				break
			Session.dungeon_map.complete(choices[0].id)


## Screenshot/dev only: enter a zone's mini dungeon directly (`--mini=<zone id> --progress=N`).
func _prepare_mini_dungeon_for_screenshot() -> void:
	Session.ensure_game()
	var zone_id: String = str(_screenshot_args.get("mini", "necrocrat"))
	Session.zone_run = ZoneRun.enter(zone_id, Session.profile, Session.deck)
	Session.dungeon_key = DungeonCatalog.side_for_zone(zone_id).id
	Session.dungeon_map = MiniDungeon.build_map(zone_id)
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.mini_active = true
	for step: int in range(int(_screenshot_args.get("progress", 0))):
		var choices: Array[DungeonMap.MapNode] = Session.dungeon_map.available()
		if choices.is_empty():
			break
		Session.dungeon_map.complete(choices[0].id)


## Screenshot/dev only: enter a zone's final dungeon directly (`--main=<zone id> --progress=N`).
func _prepare_main_dungeon_for_screenshot() -> void:
	Session.ensure_game()
	var zone_id: String = str(_screenshot_args.get("main", "beefcake"))
	Session.zone_run = ZoneRun.enter(zone_id, Session.profile, Session.deck)
	Session.dungeon_key = zone_id
	Session.dungeon_map = MainDungeons.build_map(zone_id)
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.main_dungeon_active = true
	for step: int in range(int(_screenshot_args.get("progress", 0))):
		var choices: Array[DungeonMap.MapNode] = Session.dungeon_map.available()
		if choices.is_empty():
			break
		Session.dungeon_map.complete(choices[int(_screenshot_args.get("branch", 0)) % choices.size()].id)
	if _screenshot_args.has("damage"):
		Session.run.lose_hp(int(_screenshot_args["damage"]))
	if _screenshot_args.has("boon") and MainDungeons.def(zone_id).boon != null:
		Session.run.add_dungeon_source(MainDungeons.def(zone_id).boon)
	# Fixes Oct 27: `--boons=Cut the Line|atk=1;Marked Difficult|max_hp=-1` - the run's boons and curses, for the rules panel's shots
	for spec: String in str(_screenshot_args.get("boons", "")).split(";", false):
		Session.run.add_dungeon_source(DungeonBuilder.boon_from(spec))


func _build_board() -> void:
	if _art == null:
		_build_placeholder_board()
	_paths = MapPaths.new()
	_paths.position = Vector2.ZERO
	_paths.size = Vector2(1920.0, maxf(1080.0, _art_rect.end.y))
	_paths.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paths.style = DungeonCatalog.path_style(_plan.id) if _plan != null else "full"
	if _plan != null and _art != null:
		_paths.art_rect = _art_rect
		# Nov 26 day (Part A): straight lines from room to room on every map. The traced curves and the painted-walkway list
		# (Fable big pass Nov 23, Batch 19) are no longer read for drawing; see MapPaths.FOLLOW_CURVES to bring them back.
		if MapPaths.FOLLOW_CURVES:
			var drawn: Dictionary = DungeonCatalog.drawn_links(_plan.id)
			_paths.painted_walkways = bool(drawn["listed"])
			_paths.drawn_links = drawn["links"] as Dictionary
			_paths.curves = DungeonCatalog.curves(_plan.id)
	_map_parent().add_child(_paths)


func _build_placeholder_board() -> void:
	var board: Panel = Panel.new()
	board.position = MAP_ORIGIN - Vector2(30, 20)
	board.size = MAP_EXTENT + Vector2(60, 40)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_theme_stylebox_override("panel", UIStyle.box(Color(0.06, 0.04, 0.1, 0.5), Color(UIStyle.GOLD_DIM, 0.6), 3, 26, 20))
	add_child(board)


func _node_position(node: DungeonMap.MapNode) -> Vector2:
	if _art != null:
		return _art_rect.position + node.position * _art_rect.size
	return MAP_ORIGIN + Vector2(node.position.x * MAP_EXTENT.x, node.position.y * MAP_EXTENT.y - 60.0)


## Overnight Nov 3-4, Part B8: the dungeon fog key (the blueprint id) and what the player knows. Entering marks the dungeon entered and every
## node stood on so far (cleared, or the current one) as seen; a node never stepped on in this save shows "?" - locked or reachable alike,
## the boss too - and keeps its secrets in the hover text.
func fog_key() -> String:
	return _plan.id if _plan != null else ""


func _note_fog() -> void:
	var key: String = fog_key()
	if key.is_empty() or map == null:
		return
	Session.note_dungeon_entered(key)
	for node: DungeonMap.MapNode in map.nodes:
		if map.is_cleared(node.id) or node.id == map.current:
			Session.note_node_seen(key, node.id)


func node_known(node: DungeonMap.MapNode) -> bool:
	if Session.node_revealed(fog_key(), node.id) or map.is_cleared(node.id) or node.id == map.current:
		return true
	# Fable Nov 21 castle (Part 2): the castle's whole map is known from the gate - working out the best route (the allies, the heals,
	# the treasure, the hard fights) is the game there.
	if fog_key() in ROUTE_PLANNING and not _screenshot_args.has("fog"):  # `--fog=true`: a shot of the map as a fogged dungeon shows it
		return true
	# Fix pass Nov 7 (item 14, C4b F3): the castle's 20-odd rooms show their type once a neighbour is cleared (no more "???" all the way up).
	# Fix pass Nov 7 (item 10, C4c F12): the castle's boss node is always shown as what it is (the Model Room), never "???".
	if fog_key() in NEIGHBOUR_REVEAL and node.kind == DungeonMap.Kind.BOSS:
		return true
	# Fable Nov 12c (A10a): ... and one step further - the rooms behind the ones the party can walk into now
	return fog_key() in NEIGHBOUR_REVEAL and map.known_one_step_ahead(node.id)


## Dec 31 (Part F): the first words of an unvisited room's hover text - its kind, when the map shows it.
const UNVISITED_TEXT: Dictionary = {
	DungeonMap.Kind.BATTLE: "A fight.",
	DungeonMap.Kind.ELITE: "An elite fight: tougher than this dungeon's ordinary fights.",
	DungeonMap.Kind.BOSS: "The boss of this dungeon.",
	DungeonMap.Kind.SHRINE: "A place to rest: it restores HP.",
	DungeonMap.Kind.EVENT: "An event: something to decide, not to fight.",
	DungeonMap.Kind.TREASURE: "Treasure.",
}


static func unvisited_text(kind: int) -> String:
	return str(UNVISITED_TEXT.get(kind, "Unknown."))


## Dec 31 (Part F): the map key - one row for each usual kind of room this dungeon has (its medallion and its name), and
## "Secret" for the "?" while a room of another kind has not been stepped on. [kind, label] rows; kind -1 is the "?".
func map_key_rows() -> Array[Array]:
	var rows: Array[Array] = []
	if map == null:
		return rows
	var present: Dictionary = {}
	var secret: bool = false
	for node: DungeonMap.MapNode in map.nodes:
		if node.hidden or node.kind == DungeonMap.Kind.START:
			continue
		if MapNodeButton.shows_kind_unvisited(node.kind):
			present[node.kind] = true
		elif not node_known(node):
			secret = true
	for kind: int in MapNodeButton.KEY_ORDER:
		if present.has(kind):
			rows.append([kind, str(MapNodeButton.KIND_LABELS[kind])])
	if secret:
		rows.append([-1, MapNodeButton.SECRET_LABEL])
	return rows


const KEY_ICON: float = 30.0


## The key as a small dark panel, `width` pixels wide (the side band of a painted map; the corner of a drawn one).
func _build_map_key(width: float) -> PanelContainer:
	var rows: Array[Array] = map_key_rows()
	if rows.is_empty():
		return null
	var panel: PanelContainer = UIKit.panel(&"DarkPanel")
	panel.name = "MapKey"
	panel.custom_minimum_size = Vector2(width, 0.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column: VBoxContainer = UIKit.vbox(3)
	panel.add_child(column)
	var heading: Label = UIKit.label("Map key", &"", 16, UIStyle.GOLD)
	heading.add_theme_font_override("font", UIStyle.font_bold())
	column.add_child(heading)
	for row: Array in rows:
		var line: HBoxContainer = UIKit.hbox(6)
		line.name = "Key_%s" % str(row[1]).replace(" ", "")
		if int(row[0]) < 0:
			var mark: Label = UIKit.label("?", &"", 24, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
			mark.add_theme_font_override("font", UIStyle.font_title())
			mark.custom_minimum_size = Vector2(KEY_ICON, KEY_ICON)
			mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			line.add_child(mark)
		else:
			var icon: Control = MapNodeButton.kind_icon(int(row[0]), KEY_ICON)
			icon.custom_minimum_size = Vector2(KEY_ICON, KEY_ICON)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			line.add_child(icon)
		var word: Label = UIKit.label(str(row[1]), &"", 16, UIStyle.PARCHMENT)
		word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		line.add_child(word)
		column.add_child(line)
	return panel


## Fable Nov 21 castle: the dungeons whose every room is shown from the start.
const ROUTE_PLANNING: Array[String] = ["D-PC"]  # Fable Nov 24 (Part 4): the Shuffled Halls show "?" for a room never stepped on, like the other dungeons


## Fix pass Nov 7 (item 14): the dungeons whose rooms show their type once a neighbouring room is cleared.
const NEIGHBOUR_REVEAL: Array[String] = ["D-PC"]


func _build_nodes() -> void:
	var available_ids: Array[int] = []
	for node: DungeonMap.MapNode in map.available():
		available_ids.append(node.id)
	for node: DungeonMap.MapNode in map.nodes:
		var button: MapNodeButton = MapNodeButton.new()
		button.name = "Room_%d" % node.number  # Fable Nov 24: a room has a name (play scripts click it: `node Room_3`)
		button.fogged = not node_known(node)
		button.ahead = fog_key() in ROUTE_PLANNING and map.reachable_from(map.current).has(node.id)
		button.setup(node, available_ids.has(node.id), map.is_cleared(node.id))
		_map_parent().add_child(button)
		button.focus_entered.connect(_keep_in_view.bind(node.id))
		button.position = _node_position(node) - Vector2(MapNodeButton.DIAMETER, MapNodeButton.DIAMETER) * 0.5
		button.visible = not node.hidden
		if _dense():
			button.scale = Vector2.ONE * DENSE_NODE_SCALE
		button.hovered.connect(_on_node_hovered)
		button.unhovered.connect(func(_id: int) -> void:
			_hovered_id = -1
			_show_default_info())
		button.chosen.connect(_on_node_chosen)
		_buttons[node.id] = button
	if _dense():
		_paths.trim_radius = 62.0 * DENSE_NODE_SCALE
	_paths.setup(map, func(id: int) -> Vector2: return (_buttons[id] as MapNodeButton).center_point())
	_marker = _make_marker()
	_map_parent().add_child(_marker)
	var from_id: int = int(Session.flags.get("map_marker", 0)) if Session.in_dungeon() else 0
	if from_id >= map.nodes.size() or not _screenshot_args.is_empty():
		from_id = map.current
	_marker.position = (_buttons[from_id] as MapNodeButton).center_point() - _marker.size * 0.5 - Vector2(0, 62)
	Session.flags["map_marker"] = map.current
	# Fable Nov 25: a scrolling map opens on the party's room and follows the marker as it walks on
	scroll_to_node(from_id)
	if from_id != map.current:
		scroll_to_node(map.current, 0.9, 0.4)
		var target: Vector2 = (_buttons[map.current] as MapNodeButton).center_point() - _marker.size * 0.5 - Vector2(0, 62)
		var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tween.tween_interval(0.4)
		tween.tween_property(_marker, "position", target, 0.9)
		tween.tween_callback(func() -> void: Audio.sfx(&"footstep"))
	_bob_marker()
	_show_default_info()


func _make_marker() -> Control:
	var marker: Control = Control.new()
	marker.size = Vector2(56, 56)
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marker.z_index = 10
	var disc: Panel = Panel.new()
	disc.size = Vector2(56, 56)
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.add_theme_stylebox_override("panel", UIStyle.box(UIStyle.GOLD.darkened(0.6), UIStyle.GOLD, 4, 28, 10))
	marker.add_child(disc)
	marker.add_child(_glyph_at(CardIcons.ui("magic"), Vector2(8, 8), Vector2(40, 40)))
	return marker


func _glyph_at(texture: Texture2D, pos: Vector2, glyph_size: Vector2) -> TextureRect:
	var glyph: TextureRect = CardIcons.glyph(texture, UIStyle.GOLD, glyph_size)
	glyph.position = pos
	glyph.size = glyph_size
	return glyph


func _bob_marker() -> void:
	var glow: Tween = create_tween().set_loops()
	glow.tween_property(_marker, "scale", Vector2(1.08, 1.08), 0.8).set_trans(Tween.TRANS_SINE)
	glow.tween_property(_marker, "scale", Vector2.ONE, 0.8).set_trans(Tween.TRANS_SINE)


func _build_hud() -> void:
	if _art != null:
		_build_art_hud()
		return
	var title: Label = UIKit.label(map.dungeon_name, &"TitleLabel", 58, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(360, 26)
	title.size = Vector2(1200, 80)
	add_child(title)
	var hp_panel: PanelContainer = UIKit.panel(&"DarkPanel")
	hp_panel.position = Vector2(34, 28)
	hp_panel.custom_minimum_size = Vector2(320, 0)
	add_child(hp_panel)
	var hp_column: VBoxContainer = UIKit.vbox(6)
	hp_panel.add_child(hp_column)
	var top: HBoxContainer = UIKit.hbox(8)
	var heart: BattleHud.HeartIcon = BattleHud.HeartIcon.new()
	heart.custom_minimum_size = Vector2(34, 34)
	top.add_child(heart)
	_hp_label = UIKit.label("", &"", 30, UIStyle.PARCHMENT)
	_hp_label.add_theme_font_override("font", UIStyle.font_title())
	top.add_child(_hp_label)
	hp_column.add_child(top)
	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(0, 16)
	_hp_bar.show_percentage = false
	UiSkin.skin_bar(_hp_bar, "hp", 44.0, UIStyle.GOOD)
	hp_column.add_child(_hp_bar)
	hp_column.add_child(UIKit.label("HP carries from fight to fight.", &"MutedLabel", 18))
	var gold_panel: PanelContainer = UIKit.panel(&"DarkPanel")
	gold_panel.position = Vector2(1650, 28)
	add_child(gold_panel)
	var gold_row: HBoxContainer = UIKit.hbox(10)
	gold_panel.add_child(gold_row)
	gold_row.add_child(IconArt.glyph_or("ICON-GOLD", CardIcons.ui("coins"), UIStyle.GOLD, 34.0))
	var gold: Label = UIKit.label(str(Session.gold), &"", 30, UIStyle.GOLD)
	gold.add_theme_font_override("font", UIStyle.font_title())
	gold_row.add_child(gold)
	var plain_key: PanelContainer = _build_map_key(150.0)  # Dec 31 (Part F): the map key, under the HP panel
	if plain_key != null:
		plain_key.position = Vector2(34, 130)
		add_child(plain_key)
	var info: PanelContainer = UIKit.panel()
	info.position = Vector2(400, 900)
	info.custom_minimum_size = Vector2(1120, 150)
	add_child(info)
	var info_column: VBoxContainer = UIKit.vbox(4)
	info.add_child(info_column)
	_info_title = UIKit.label("", &"HeadingLabel", 30)
	info_column.add_child(_info_title)
	_info_body = UIKit.rich("", 23)
	_info_body.custom_minimum_size = Vector2(1080, 0)
	info_column.add_child(_info_body)
	var retreat: FancyButton = FancyButton.make("Retreat", &"DangerButton", Vector2(220, 56))
	retreat.position = Vector2(60, 960)
	retreat.pressed.connect(_ask_retreat)
	add_child(retreat)


func _refresh_hp() -> void:
	_hp_label.text = ("%d / %d" if _art != null else "HP  %d / %d") % [run.hp, run.max_hp()]
	_hp_bar.max_value = run.max_hp()
	_hp_bar.value = run.hp
	var ratio: float = float(run.hp) / float(maxi(run.max_hp(), 1))
	UiSkin.set_bar_fill(_hp_bar, UIStyle.GOOD if ratio > 0.6 else (Color("e0b03a") if ratio > 0.3 else UIStyle.HP_RED))


# ---- Info panel -------------------------------------------------------------------------


func _show_default_info() -> void:
	if _art != null:
		_info_panel.visible = false
		return
	if map.is_complete():
		_info_title.text = "%s is quiet" % map.dungeon_name
		_info_body.text = "Every room is cleared."
		return
	_info_title.text = "Choose your path"
	_info_body.text = "Glowing nodes are next. [color=#a89bb5]Hover a node to see what waits there.[/color]"


## The last line of an open node's preview: how to go there (the pad's confirm button while a controller is in use).
static func node_go_hint() -> String:
	var how: String = "Press %s to go." % Keybinds.confirm_key() if InputDevice.using_pad() else "Click it or press E to go."
	return "[color=#ffcf70][b]%s[/b][/color]" % how


## Fable pass Nov 1 (late critic #1): the node under the mouse, so the confirm key can go there (keyboard players had only the click).
var _hovered_id: int = -1


func _on_node_hovered(id: int) -> void:
	_hovered_id = id
	var node: DungeonMap.MapNode = map.node(id)
	if not node_known(node):
		# Dec 31 (Part F): a room of a usual kind says what kind it is; the rest stays unknown
		_info_title.text = MapNodeButton.unvisited_title(node.kind)
		var what: String = unvisited_text(node.kind)
		# Fable Nov 12d (critic): "Step on it" on a room that cannot be reached yet invited a click that does nothing.
		if map.is_available(id):
			_info_body.text = "%s Step on it to find out what waits there." % what + ("\n" + node_go_hint() if not _busy else "")
		else:
			_info_body.text = "%s You can't reach it yet: clear a room that leads to it." % what
		if _art != null:
			_place_info(node)
		return
	_info_title.text = node.title
	var text: String = node.blurb
	if not node.section.is_empty():
		text = "[color=#a89bb5](%s)[/color]  %s" % [node.section, text]
	match node.kind:
		DungeonMap.Kind.BATTLE, DungeonMap.Kind.BOSS, DungeonMap.Kind.ELITE:
			var prize: String = "a choice of card" if node.card_choices > 0 else "no card choice"
			if node.kind == DungeonMap.Kind.BOSS and node.enemy_name == PrimmBoss.BOSS_FOE:
				# Overnight Nov 9-10 (late critic #8): the final boss is three duels in a row, and its prize is not a gold line.
				text += "\n[b]%s[/b]: three duels in a row (%d, %d and %d HP), your HP carried between them.  At stake: the kingdom." % [node.enemy_name, PrimmBoss.hp_for(0, CastleAllies.earned(Session.run).size()), PrimmBoss.hp_for(1, CastleAllies.earned(Session.run).size()), PrimmBoss.hp_for(2, CastleAllies.earned(Session.run).size())]
				# Fable Nov 21 castle (Part 3): who stands with you so far
				var with_you: Array[String] = CastleAllies.earned(Session.run)
				if with_you.is_empty():
					text += "\n[color=#ffd166]No leader stands with you yet (win a leader's room on the way).[/color]"
				for zone_id: String in with_you:
					text += "\n[color=#6fbf73]%s[/color]: %s" % [str(CastleAllies.LEADERS[zone_id]), CastleAllies.help_text(zone_id)]
			else:
				text += "\n[b]%s[/b], %d HP.  Reward: %d gold and XP, %s." % [node.enemy_name, node.enemy_hp, node.gold_reward, prize]
			# Rebalance Part E / Playtest v0.4.0 Part F: the fight's one-sided rules, before the player commits (same colours as the badges).
			for badge: RuleBadges.Badge in RuleBadges.for_encounter(_node_rules(node)):
				text += "\n[color=%s]%s[/color]: %s" % [badge.color().to_html(false), badge.name, badge.text]
		DungeonMap.Kind.EVENT:
			text += "\nA story event: choose how to deal with it."
		DungeonMap.Kind.RESCUE:
			text += "\nA rescue: free the prisoner and they fight beside you."
		DungeonMap.Kind.TREASURE:
			text += "\nTreasure: gold, XP and an item."
		DungeonMap.Kind.CHALLENGE:
			# Fable Nov 12c (A1): the Hollow Well is an offer, not a test.
			if node.challenge_id == TrialOfTheHollow.CHALLENGE_ID and _main_def == null:
				text += "\nAn offer: sacrifice a random card from your deck for the rest of this dungeon and heal %d HP. You may leave it." % ChallengeExamples.WELL_HEAL
			else:
				text += "\nA deck challenge: the outcome depends on the cards you draw."
		DungeonMap.Kind.SHRINE:
			# Fresh eyes Oct 30: a full heal is written as such ("Restore 999 HP" read as a placeholder).
			text += "\nRestore [b]all[/b] your HP." if node.heal_amount >= run.max_hp() else "\nRestore [b]%d[/b] HP." % node.heal_amount
	# Fable Nov 21 castle (Part 3): an ally room says who waits there, the objective and the help against Primm
	for ally_line: String in CastleAllies.room_lines(Session.flags, Session.run, Session.dungeon_key, node.number):
		text += "\n[color=#ffd166]%s[/color]" % ally_line
	if map.is_cleared(id):
		text += "  [color=#6fbf73](cleared)[/color]"
	elif fog_key() in ROUTE_PLANNING and not map.is_available(id) and id != map.current and not map.reachable_from(map.current).has(id):
		text += "\n[color=#a89bb5]Behind you: this route no longer leads there.[/color]"
	# Overnight Oct 31 - Nov 1 (wish list): an open node says how to go (the mid-game critic read the preview as the whole answer).
	if map.is_available(id) and not _busy:
		text += "\n" + node_go_hint()
	elif not map.is_cleared(id) and id != map.current and (not (fog_key() in ROUTE_PLANNING) or map.reachable_from(map.current).has(id)):
		text += "\n[color=#a89bb5]Not reachable yet: clear a node next to it first.[/color]"  # Fix pass Nov 7 (Part 5, C4b F7)
	_info_body.text = text
	if _art != null:
		_place_info(node)


# ---- Entering nodes ---------------------------------------------------------------------


func _on_node_chosen(id: int) -> void:
	if _busy or _modal != null or (_dialogue != null and _dialogue.active):
		return
	# Overnight Nov 9: never start a second node while a node's cutscene is still playing (a stacked copy each time)
	if not find_children("*", "CutsceneScreen", false, false).is_empty():
		return
	var node: DungeonMap.MapNode = map.node(id)
	Audio.sfx(&"ui_select")
	Session.note_node_seen(fog_key(), node.id)  # Nov 3-4, Part B8: stepped on - known on every later run in this save
	_play_before(node, _run_node.bind(node))


## Every rule that applies in this run at node `node_number` (0 = all): zone effects, dungeon rules, boons (Playtest v0.4.0 Part F).
func _run_badges(node_number: int) -> Array[RuleBadges.Badge]:
	var zone_id: String = Session.zone_run.zone_id if Session.zone_run != null else ""
	var key: String = Session.dungeon_key if (Session.main_dungeon_active or Session.mini_active) else ""
	var badges: Array[RuleBadges.Badge] = RuleBadges.for_run(zone_id, key, run.dungeon_sources if run != null else ([] as Array[ModifierSource]), node_number)
	if zone_id == CapitalZone.ID:
		badges.append_array(RuleBadges.for_capital(Session.flags))
	return badges


## A short brief of the rules (the icon row plus one line each) with a Continue button: when a run starts, and before each battle with
## that fight's one-sided rules added. `then` runs when it closes (a battle brief starts the fight).
var _brief: Control


func _show_rules_brief(badges: Array[RuleBadges.Badge], title: String, then: Callable, node: DungeonMap.MapNode = null) -> void:
	if badges.is_empty():
		if then.is_valid():
			then.call()
		return
	if _brief != null and is_instance_valid(_brief):
		_brief.queue_free()
	# Fable Nov 12c (Part B): the one illustrated card (`RulesBrief` on `NodeCard`), as a child of the map: the foe's picture over this
	# room's corner of the map, a row per rule.
	_brief = RulesBrief.open(self, badges, title, func() -> void:
		_brief = null
		if then.is_valid():
			then.call(), false, node)


## A fight node's one-sided rules; Primm's chamber shows the rules of the phase about to be fought (Daytime Oct 19).
func _node_rules(node: DungeonMap.MapNode) -> Array[EncounterModifiers.Rule]:
	if node.kind == DungeonMap.Kind.BOSS and node.enemy_name == PrimmBoss.BOSS_FOE:
		return EncounterModifiers.rules(PrimmBoss.rules_key(Session.boss_phase))
	return EncounterModifiers.rules(node.enemy_name)


## What entering a node does, after its story and scene have played.
func _run_node(node: DungeonMap.MapNode) -> void:
	match node.kind:
		DungeonMap.Kind.BATTLE, DungeonMap.Kind.BOSS, DungeonMap.Kind.ELITE:
			var badges: Array[RuleBadges.Badge] = _run_badges(node.number)
			badges.append_array(RuleBadges.for_encounter(_node_rules(node)))
			var fight: Callable = func() -> void:
				_busy = true
				Audio.sfx(&"door")
				Session.start_battle(Session.make_dungeon_battle(node))
			if badges.is_empty() or not _screenshot_args.is_empty():
				fight.call()
			else:
				_show_rules_brief(badges, "Before the fight: %s" % node.enemy_name, fight, node)
		DungeonMap.Kind.CHALLENGE:
			_open_modal(ChallengeScreen.new(), node.id)
		DungeonMap.Kind.SHRINE:
			_open_modal(ShrineScreen.new(), node.id)
		DungeonMap.Kind.EVENT, DungeonMap.Kind.RESCUE:
			var event: DungeonEvent = _main_def.event(node.event_id) if _main_def != null else null
			if event != null:
				_open_modal(EventScreen.make(event, Session.dungeon_key), node.id)
		DungeonMap.Kind.TREASURE:
			_open_modal(TreasureScreen.make(node), node.id)


## Story keys with a `.met` variant -> the flag that says the player has met the speaker (Agnes at the D.N.A. front desk).
const MET_VARIANTS: Dictionary = {"dungeon.ha_number.before": "dna_met_dolores"}


## The node's story lines (placeholder dialogue), then its cutscene if any, then `then`.
func _play_before(node: DungeonMap.MapNode, then: Callable) -> void:
	var steps: Array[Callable] = []
	# Fable Nov 21 castle (Part 3): the leader who waits in an ally room speaks first (only when that zone is freed)
	var ally_before: String = CastleAllies.scene_before(Session.flags, Session.dungeon_key, node.number)
	if not ally_before.is_empty():
		steps.append(_play_talk.bind(ally_before))
	var talk_before: String = BossTalks.before_boss(node, Session.dungeon_key, Session.run)
	if StoryScenes.should_play(talk_before, Session.flags):
		steps.append(_play_talk.bind(talk_before))
	if not node.story_before.is_empty() and _main_def != null:
		var before_key: String = HouseOfGainsDungeon.boss_story_key(node.story_before, Session.run)
		# Overnight Oct 22, Part 2: a node whose speaker the player already met in the zone reads its `.met` variant (Agnes in the Hall).
		var met_flag: String = str(MET_VARIANTS.get(before_key, ""))
		if not met_flag.is_empty() and Session.flag(StringName(met_flag)) and ZoneStoryText.for_zone(_main_def.zone_id).lines.has(before_key + ".met"):
			before_key += ".met"
		var story_cue: String = MusicDirector.story_node(node.story_before)
		if not story_cue.is_empty():
			steps.append(_push_story_cue.bind(story_cue))
		steps.append(_show_story.bind(ZoneStoryText.for_zone(_main_def.zone_id).get_lines(before_key), NpcRegistry.story_speaker(node.story_before), str(COVER_SPEAKERS.get(node.story_before, ""))))
		if not story_cue.is_empty():
			steps.append(_pop_story_cue)
	# The Forgotten Cave's guardian grumbles that the Wanderer smells familiar (the tutorial has no zone story file).
	if _main_def == null and node.kind == DungeonMap.Kind.BOSS and map != null and map.dungeon_name == TrialOfTheHollow.DUNGEON_NAME:
		steps.append(_show_story.bind(StoryText.shared().get_lines("tutorial.warden.before"), "NPC-WARDEN"))
	# Grandmaster Flex only throws off his coat when he is actually there (the rescue happened).
	var skip_flex: bool = node.scene == "flex" and _main_def != null and not HouseOfGainsDungeon.rescued(Session.run)
	if not node.scene.is_empty() and CutsceneDefs.has_scene(node.scene) and not skip_flex:
		steps.append(_show_cutscene.bind(node.scene))
	# Rushing the castle: with fewer than four zones freed the Wanderer does not know who he is, so Primm tells him.
	# Fable Nov 14 (1.1): only at Primm's own door. The test was "any boss in the Capital's zone", so the Old Service Tunnels and the
	# Paste Works cut to Primm and the Wanderer (and handed out the freed leaders' boons) before their own bosses.
	if _is_primm_boss(node) and Session.completed_zone_count() < ZoneCompletion.TOTAL_ZONES and not Session.flag(MemoryDefs.FLAG_REVEALED):
		steps.append(_show_reveal)
	if _is_primm_boss(node):
		steps.append(_show_leaders)
	_run_steps(steps, then)


## True for the boss node of Primm's Castle itself (not a side dungeon that merely lies in the Capital's zone).
func _is_primm_boss(node: DungeonMap.MapNode) -> bool:
	return is_primm_boss_node(node.kind, Session.dungeon_key)


static func is_primm_boss_node(kind: DungeonMap.Kind, dungeon_key: String) -> bool:
	return kind == DungeonMap.Kind.BOSS and dungeon_key == PrimmsCastleDungeon.ZONE_ID


## Primm tells the Wanderer who he is (`primm_reveal`), and the flag is set so the name, Maren and the posters all change.
func _show_reveal(done: Callable) -> void:
	var scene: CutsceneScreen = CutsceneScreen.make("primm_reveal")
	add_child(scene)
	scene.finished.connect(func() -> void:
		Session.set_flag(MemoryDefs.FLAG_REVEALED)
		done.call(), CONNECT_ONE_SHOT)

## Who stands with you before the final fight (the leaders won over in the castle: `CastleAllies.door_lines`).
func _show_leaders(done: Callable) -> void:
	var lines: Array[String] = Session.begin_primm_fight()
	_dialogue.start("The Freed Leaders", lines)
	_dialogue.finished.connect(done, CONNECT_ONE_SHOT)


## Dec 17 (Part B): chains of story steps in hand (`story_busy`), and who waits for them to end.
var _story_steps: int = 0
var _story_waiters: Dictionary = {}


func _run_steps(steps: Array[Callable], then: Callable, counted: bool = false) -> void:
	if not counted:
		_story_steps += 1
	if steps.is_empty():
		_story_steps -= 1
		then.call()
		return
	var first: Callable = steps[0]
	var rest: Array[Callable] = steps.slice(1)
	first.call(func() -> void: _run_steps(rest, then, true))


## `speaker_npc_id`: the NPC who speaks the beat (`NpcRegistry.story_speaker`); empty for narration.
## Fix pass Nov 7 (Part 5, C3 F8): a scene whose speaker is still in disguise is captioned with the cover name (the Test Kitchen's opening
## read "THE DOPPELGANGER" before the mask came off).
const COVER_SPEAKERS: Dictionary = {"dungeon.tk_boss.before": "The Grand Chef"}


func _show_story(done: Callable, lines: Array[String], speaker_npc_id: String = "", label: String = "") -> void:
	_dialogue.start(label, lines, speaker_npc_id)
	_dialogue.finished.connect(done, CONNECT_ONE_SHOT)


## A story node's own cue (the Archive, the Gallery, the Lab's cell and rescue) lies under its lines and hands back to the map's music after them.
func _push_story_cue(done: Callable, cue: String) -> void:
	_story_music = Audio.push_music(StringName(cue), 1.2, false)
	done.call()


func _pop_story_cue(done: Callable) -> void:
	Audio.pop_music(_story_music, 1.5)
	_story_music = 0
	done.call()


func _exit_tree() -> void:
	if _story_music != 0:
		Audio.pop_music(_story_music, 0.8)
		_story_music = 0


func _show_cutscene(done: Callable, scene_id: String) -> void:
	var scene: CutsceneScreen = CutsceneScreen.make(scene_id)
	add_child(scene)
	scene.finished.connect(done, CONNECT_ONE_SHOT)


## A story scene (StoryScenes) in the map's dialogue box.
func _play_talk(done: Callable, scene_id: String) -> void:
	StoryScenePlayer.play(_dialogue, scene_id, done)


## Oct 21: the start node's scene plays when a run's map first opens (the castle gate: Plume has the Rescuer seized).
func _play_start_talk() -> void:
	if map == null or not map.cleared.is_empty() or map.last_cleared >= 0:
		return
	var start: DungeonMap.MapNode = map.node(map.current)
	if start == null or start.kind != DungeonMap.Kind.START or Session.dungeon_story_seen.has(-1 - start.id):
		return
	if not StoryScenes.should_play(start.talk_before, Session.flags):
		return
	Session.dungeon_story_seen.append(-1 - start.id)
	StoryScenePlayer.play(_dialogue, start.talk_before)


## After returning to the map: the story line of the node just cleared (once per run).
func _play_pending_after_story() -> void:
	if map == null:
		return
	var node: DungeonMap.MapNode = map.node(map.last_cleared if map.last_cleared >= 0 else map.current)
	if Session.dungeon_story_seen.has(node.id) or not map.is_cleared(node.id):
		return
	var talk: bool = StoryScenes.should_play(node.talk_after, Session.flags) and node.kind != DungeonMap.Kind.BOSS
	# Fable Nov 21 castle (Parts 3 and 4): a won ally room - the leader's scene (when that zone is freed), then the Mimic's hoard
	var ally_after: String = CastleAllies.scene_after(Session.flags, Session.dungeon_key, node.number) if DungeonMap.is_battle_kind(node.kind) else ""
	var spoils: DungeonEvent = _spoils_event(node)
	if not talk and ally_after.is_empty() and spoils == null and (node.story_after.is_empty() or _main_def == null):
		return
	Session.dungeon_story_seen.append(node.id)
	var steps: Array[Callable] = []
	if talk:
		steps.append(_play_talk.bind(node.talk_after))
	if not ally_after.is_empty():
		steps.append(_play_talk.bind(ally_after))
	if not node.story_after.is_empty() and _main_def != null:
		steps.append(_show_story.bind(ZoneStoryText.for_zone(_main_def.zone_id).get_lines(node.story_after), NpcRegistry.story_speaker(node.story_after)))
	_run_steps(steps, func() -> void:
		if spoils != null:
			run.used_challenges.append(spoils.id)
			_open_modal(EventScreen.make(spoils, Session.dungeon_key), node.id))


## The Pantry Mimic's hoard: the pick of one boon after its fight is won, once per run (null for any other room).
func _spoils_event(node: DungeonMap.MapNode) -> DungeonEvent:
	if _main_def == null or run == null or Session.dungeon_key != CastleAllies.DUNGEON_KEY or not DungeonMap.is_battle_kind(node.kind):
		return null
	# Fable Nov 22 night: the Archivists' Kettle after the fight of room 11 works the same way (the "heal 6 for a cost" stop)
	var event_id: String = CastleAllies.SPOILS_EVENT if node.number == CastleAllies.PANTRY_ROOM else (CastleAllies.REST_EVENT if node.number == CastleAllies.REST_ROOM else "")
	if event_id.is_empty() or run.used_challenges.has(event_id):
		return null
	return _main_def.event(event_id)


## Part E: the zone effects, the boons earned in this dungeon and the current section under the title.
func _build_dungeon_extras() -> void:
	# Overnight Oct 18, Part 4: a title card when a run starts (arriving from outside, not back from one of its battles).
	if _screenshot_args.is_empty() and SceneManager.previous_area != Areas.DUNGEON and map != null:
		var run_zone: String = Session.zone_run.zone_id if Session.zone_run != null else ""
		var card: ZoneTitleCard = ZoneTitleCard.make_dungeon(map.dungeon_name, run_zone, map.dungeon_name == TrialOfTheHollow.DUNGEON_NAME or Session.dungeon_key == PathologyLab.DUNGEON_ID)
		if card != null:
			add_child(card)
	if _art != null:
		_build_art_extras()
		return
	if _main_def == null and not Session.mini_active:
		return
	var zone_id: String = Session.zone_run.zone_id if Session.zone_run != null else ""
	# Playtest v0.4.0 Part F: the zone effects, the dungeon's rules and the boons as one icon row under the title (hover for the text,
	# click for the full list); the Rules button still opens the long form.
	var badges: Array[RuleBadges.Badge] = _run_badges(0)
	if badges.is_empty():
		return
	var row: RuleIconRow = RuleIconRow.make(badges, "Rules of %s" % map.dungeon_name)
	row.name = "MapRuleRow"
	row.position = Vector2(34, 150)
	row.z_index = 20
	add_child(row)
	if not Session.dungeon_rules_intro_seen and _screenshot_args.is_empty():
		Session.dungeon_rules_intro_seen = true
		_show_rules_brief.call_deferred(badges, "Entering %s" % map.dungeon_name, Callable())
	return



func _open_modal(screen: Control, node_id: int) -> void:
	_modal = screen
	screen.z_index = 100
	screen.set_meta("node_id", node_id)
	add_child(screen)
	screen.tree_exited.connect(func() -> void: _modal = null)
	screen.connect("finished", _on_modal_finished.bind(node_id))


func _on_modal_finished(node_id: int) -> void:
	if _modal != null:
		_modal.queue_free()
		_modal = null
	map.complete(node_id)
	# Fable Nov 24 (Part 4): the Counting Halls - the player cashed out, so the run ends here (part of the prize, not a win)
	if Session.draft_dungeon_active and Session.draft_cash_out_pending:
		Session.finish_draft_cash_out()
		return
	Session.save_game()
	if run.failed:
		Session.abandon_run("You were carried out of %s. Your collection is safe." % map.dungeon_name)
		return
	SceneManager.change_scene("res://scenes/dungeon_map.tscn", 0.25)


## Dec 30 (Part A): the glowing next steps on screen (what the map's first tip points at).
func _next_steps_rect() -> Rect2:
	var result: Rect2 = Rect2()
	for id: Variant in _buttons.keys():
		var button: MapNodeButton = _buttons[id] as MapNodeButton
		if button != null and button.available and button.is_visible_in_tree():
			result = button.get_global_rect() if not result.has_area() else result.merge(button.get_global_rect())
	return result


## Controller support (Oct 26): the pad starts on a node the hero can walk to next (PadFocus), not on the Retreat button.
func pad_first_focus() -> Control:
	if _modal != null or story_busy():
		return null  # Dec 17 (Part B): while the map tells something the pad's A belongs to the dialogue box
	for id: Variant in _buttons.keys():
		var button: MapNodeButton = _buttons[id] as MapNodeButton
		if button != null and button.available and button.is_visible_in_tree():
			return button
	return UiInput.focus_first(self)


## Overnight Nov 4-5, Part 2.4: no deck changes inside a dungeon - the run is played with the deck it entered with (the Deck button, the B
## hotkey and the in-dungeon Deck Station are gone; cards won here go to the collection, except in the tutorial cave, where they join the deck).
func _unhandled_input(event: InputEvent) -> void:
	if _scroll_key(event):
		get_viewport().set_input_as_handled()
		return
	# Fix pass Nov 7 (item 13, C7 F4): Esc closes the open Rules panel (the topmost thing) before anything else.
	if _rules_panel != null and _rules_panel.visible and _modal == null and UiInput.is_back(event):
		get_viewport().set_input_as_handled()
		_toggle_rules()
		return
	if _hovered_id >= 0 and map.is_available(_hovered_id) and not InputDevice.using_pad() and UiInput.is_confirm(event):
		get_viewport().set_input_as_handled()
		_on_node_chosen(_hovered_id)


## Fix pass Nov 7 (owner decision D2): leaving partway starts the dungeon over - replaying is the way to farm cards and gold.
const RETREAT_WARNING: String = "Leaving resets this dungeon. Cards and gold you've won are kept."


## The dungeon map's first-visit tip: the routes, HP, the reset rule (D2) and what a loss costs (D1: nothing).
static func map_tip_text() -> String:
	return "Glowing nodes are your next steps, and some of them are real choices between routes. [b]HP carries from fight to fight[/b], and healing is scarce: a rest room mends a little, for a price. [b]%s[/b] Lose a duel and you wake at the respawn point with full HP, and the dungeon starts over." % RETREAT_WARNING


func _ask_retreat() -> void:
	if _busy or _modal != null:
		return
	var dialog: ConfirmDialog = ConfirmDialog.ask(self, "Retreat from %s?" % map.dungeon_name, RETREAT_WARNING, "Retreat", "Stay", true)
	dialog.confirmed.connect(func() -> void: Session.abandon_run("You retreated from %s." % map.dungeon_name))


func _open_from_screenshot(what: String) -> void:
	match what:
		"rules":
			_toggle_rules()
		"brief":
			# Fable Nov 12c (Part B): the pre-fight panel of the next open fight (or of the boss with --brief_boss)
			var target: DungeonMap.MapNode = map.boss() if _screenshot_args.has("brief_boss") else null
			# Nov 26 day: `--brief_room=N` - the panel of room N (the dungeon list's number)
			for candidate: DungeonMap.MapNode in map.nodes:
				if target == null and candidate.number == int(_screenshot_args.get("brief_room", -1)):
					target = candidate
			for candidate: DungeonMap.MapNode in map.nodes:
				if target == null and DungeonMap.is_battle_kind(candidate.kind) and not map.is_cleared(candidate.id):
					target = candidate
			if target != null:
				var shown_badges: Array[RuleBadges.Badge] = _run_badges(target.number)
				shown_badges.append_array(RuleBadges.for_encounter(_node_rules(target)))
				_show_rules_brief(shown_badges, "Before the fight: %s" % target.enemy_name, Callable(), target)
		"challenge":
			var well: ChallengeScreen = ChallengeScreen.new()
			# Dec 4 (screenshots): `--challenge_room=6` is that room's own test (the Lab's Decontamination), `--hp=9` sets the run's HP
			# first, and `--reveal=true` presses Reveal
			var room_id: int = 2
			for candidate: DungeonMap.MapNode in map.nodes:
				if candidate.number == int(_screenshot_args.get("challenge_room", -1)):
					room_id = candidate.id
			if _screenshot_args.has("hp") and Session.run != null:
				Session.run.hp = int(_screenshot_args["hp"])
			_open_modal(well, room_id)
			if _screenshot_args.has("accept"):  # Fable Nov 12c: the shot after the offer is taken
				well.call_deferred(&"_on_offer_accept")
			if _screenshot_args.has("reveal"):
				well.call_deferred(&"_on_reveal")
		"shrine":
			_open_modal(ShrineScreen.new(), 4)
		"event":
			var shown: DungeonEvent = _main_def.event(str(_screenshot_args.get("event_id", ""))) if _main_def != null else null
			if shown != null:
				_open_modal(EventScreen.make(shown, Session.dungeon_key), 1)
		"treasure":
			for candidate: DungeonMap.MapNode in map.nodes:
				if candidate.kind == DungeonMap.Kind.TREASURE:
					_open_modal(TreasureScreen.make(candidate), candidate.id)
					break
		"cutscene":
			var scene: CutsceneScreen = CutsceneScreen.make(str(_screenshot_args.get("scene_id", "flex")))
			add_child(scene)
			for beat: int in range(int(_screenshot_args.get("beat", 0))):
				scene.advance()
				scene.advance()


# ---- The painted map ----------------------------------------------------------------------------------


func _find_plan() -> DungeonCatalog.Blueprint:
	if Session.main_dungeon_active or Session.mini_active:
		return MainDungeons.blueprint(Session.dungeon_key)
	return DungeonCatalog.find(DungeonCatalog.TUTORIAL_ID)


## The largest centred rectangle of the screen with `size` aspect ratio: the map is shown whole, never cropped.
static func fit_rect(size: Vector2) -> Rect2:
	var scale: float = minf(1920.0 / size.x, 1080.0 / size.y)
	var fitted: Vector2 = size * scale
	return Rect2((Vector2(1920.0, 1080.0) - fitted) * 0.5, fitted)


func _build_art() -> void:
	var black: ColorRect = ColorRect.new()
	black.color = Color(0.02, 0.015, 0.03)
	UIKit.full_rect(black)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(black)
	_art_rect = fit_rect(_art.get_size())
	if is_scroll_map(_art.get_size()):
		_art_rect = scroll_rect(_art.get_size())
		_scroll_max = maxf(0.0, _art_rect.size.y - 1080.0)
	_build_side_bands()
	if _scroll_max > 0.0:
		_map_layer = Control.new()
		_map_layer.name = "MapLayer"
		_map_layer.size = Vector2(1920.0, _art_rect.size.y)
		_map_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_map_layer)
	var picture: TextureRect = TextureRect.new()
	picture.name = "MapArt"
	picture.texture = _art
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	picture.position = _art_rect.position
	picture.size = _art_rect.size
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Graphics Tier 1, Part 4: the painted map takes its zone's grade (BattleGrade, half strength), like the battleboard.
	picture.material = BattleGrade.material_for(Session.zone_run.zone_id if Session.zone_run != null else "")
	_map_parent().add_child(picture)
	if _map_layer != null:
		_build_scroll_bar()


## Overnight Oct 17 (Phase 2 cycle 11): a map narrower than the screen left flat black bands either side (where the HUD sits). They now show a dark,
## soft, cover-fitted copy of the same painting, with a shadow where they meet the map, so the cave reads as one place.
func _build_side_bands() -> void:
	if _art_rect.size.x >= 1919.0 and _art_rect.size.y >= 1079.0:
		return
	var backdrop: TextureRect = TextureRect.new()
	backdrop.name = "MapBackdrop"
	backdrop.texture = _art
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	UIKit.full_rect(backdrop)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load("res://assets/shaders/map_backdrop.gdshader") as Shader
	backdrop.material = material
	add_child(backdrop)
	var edge: float = 56.0
	for side: int in range(2):
		var shadow: TextureRect = TextureRect.new()
		shadow.name = "MapEdgeShadow%d" % side
		# the shadow falls on the band just outside the painting: dark at the map edge, fading outward
		var gradient: Gradient = Gradient.new()
		gradient.set_color(0, Color(0.0, 0.0, 0.0, 0.0) if side == 0 else Color(0.0, 0.0, 0.0, 0.6))
		gradient.set_color(1, Color(0.0, 0.0, 0.0, 0.6) if side == 0 else Color(0.0, 0.0, 0.0, 0.0))
		var texture: GradientTexture2D = GradientTexture2D.new()
		texture.gradient = gradient
		texture.width = 64
		texture.height = 4
		shadow.texture = texture
		shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shadow.stretch_mode = TextureRect.STRETCH_SCALE
		shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shadow.size = Vector2(edge, minf(_art_rect.size.y, 1080.0))
		shadow.position = Vector2(_art_rect.position.x - edge if side == 0 else _art_rect.end.x, _art_rect.position.y)
		add_child(shadow)


## HUD for a painted map: nothing covers the art. The title sits in a small plate on top, HP / gold / buttons in the side bands, and the node info
## floats next to the hovered node. Zone effects, dungeon rules and boons live behind the Rules button.
func _build_art_hud() -> void:
	var plate: PanelContainer = UIKit.panel(&"DarkPanel")
	plate.name = "TitlePlate"
	plate.set_anchors_preset(Control.PRESET_CENTER_TOP)
	plate.grow_horizontal = Control.GROW_DIRECTION_BOTH
	plate.position.y = 6.0
	plate.modulate.a = 0.88
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(plate)
	plate.add_child(UIKit.label(map.dungeon_name, &"HeadingLabel", 34, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	var band: VBoxContainer = UIKit.vbox(8)
	band.position = Vector2(8.0, 8.0)
	band.custom_minimum_size = Vector2(134.0, 0.0)
	add_child(band)
	var hp_panel: PanelContainer = UIKit.panel(&"DarkPanel")
	band.add_child(hp_panel)
	var hp_column: VBoxContainer = UIKit.vbox(4)
	hp_panel.add_child(hp_column)
	var top: HBoxContainer = UIKit.hbox(6)
	var heart: BattleHud.HeartIcon = BattleHud.HeartIcon.new()
	heart.custom_minimum_size = Vector2(26, 26)
	top.add_child(heart)
	_hp_label = UIKit.label("", &"", 22, UIStyle.PARCHMENT)
	_hp_label.add_theme_font_override("font", UIStyle.font_title())
	top.add_child(_hp_label)
	hp_column.add_child(top)
	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(0, 12)
	_hp_bar.show_percentage = false
	UiSkin.skin_bar(_hp_bar, "hp", 36.0, UIStyle.GOOD)
	hp_column.add_child(_hp_bar)
	var gold_panel: PanelContainer = UIKit.panel(&"DarkPanel")
	band.add_child(gold_panel)
	var gold_row: HBoxContainer = UIKit.hbox(6)
	gold_panel.add_child(gold_row)
	gold_row.add_child(IconArt.glyph_or("ICON-GOLD", CardIcons.ui("coins"), UIStyle.GOLD, 26.0))
	var gold: Label = UIKit.label(str(Session.gold), &"", 24, UIStyle.GOLD)
	gold.add_theme_font_override("font", UIStyle.font_title())
	gold_row.add_child(gold)
	var key: PanelContainer = _build_map_key(134.0)  # Dec 31 (Part F): what the medallions mean, in the side band
	if key != null:
		band.add_child(key)
	var buttons: VBoxContainer = UIKit.vbox(8)
	buttons.position = Vector2(8.0, 1080.0 - 2.0 * 60.0 - 8.0)
	add_child(buttons)
	var rules_button: FancyButton = FancyButton.make("", &"", Vector2(134, 52))
	PromptText.bind(rules_button, "Rules ({dungeon_rules})")
	rules_button.name = "RulesButton"
	rules_button.pressed.connect(_toggle_rules)
	buttons.add_child(rules_button)
	var retreat: FancyButton = FancyButton.make("Retreat", &"DangerButton", Vector2(134, 52))
	retreat.pressed.connect(_ask_retreat)
	buttons.add_child(retreat)
	_info_panel = UIKit.panel()
	_info_panel.name = "NodeInfo"
	_info_panel.custom_minimum_size = Vector2(540, 0)
	_info_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info_panel.visible = false
	_info_panel.z_index = 20
	add_child(_info_panel)
	var info_column: VBoxContainer = UIKit.vbox(4)
	_info_panel.add_child(info_column)
	_info_title = UIKit.label("", &"HeadingLabel", 28)
	info_column.add_child(_info_title)
	_info_body = UIKit.rich("", 21)
	_info_body.custom_minimum_size = Vector2(500, 0)
	info_column.add_child(_info_body)


## Puts the node info next to the hovered node, in the half of the map the node is not in, so it never covers the node itself.
func _place_info(node: DungeonMap.MapNode) -> void:
	_info_panel.visible = true
	_info_panel.reset_size()
	var anchor: Vector2 = _node_position(node)
	var x: float = clampf(anchor.x - _info_panel.size.x * 0.5, _art_rect.position.x + 8.0, _art_rect.end.x - _info_panel.size.x - 8.0)
	var low: bool = (anchor.y - _scroll > 540.0) if scrolls() else node.position.y > 0.5
	var y: float = 70.0 if low else 1080.0 - _info_panel.size.y - 12.0
	_info_panel.position = Vector2(x, y)


## The rules of this dungeon, shown on demand: the zone effects, the buffs and debuffs of the dungeon itself and the boons earned in this run.
func _build_art_extras() -> void:
	_rules_panel = UIKit.panel(&"DarkPanel")
	_rules_panel.name = "RulesPanel"
	# Fresh eyes Oct 30, second look: under the map tip's box (at y 140, ~150 tall) so the first dungeon's rules are never half covered by it.
	_rules_panel.position = Vector2(160.0, 300.0)
	_rules_panel.custom_minimum_size = Vector2(620, 0)
	_rules_panel.z_index = 30
	_rules_panel.visible = false
	add_child(_rules_panel)
	var column: VBoxContainer = UIKit.vbox(6)
	_rules_panel.add_child(column)
	column.add_child(UIKit.label("Rules of %s" % map.dungeon_name, &"HeadingLabel", 26))
	var zone_id: String = Session.zone_run.zone_id if Session.zone_run != null else ""
	var effect: ZoneEffects.Effect = ZoneEffects.for_zone(zone_id) if not zone_id.is_empty() else null
	if effect != null:
		column.add_child(_rule_label("[+] %s" % effect.buff_line(), Color("9cf5a0")))
		column.add_child(_rule_label("[-] %s" % effect.debuff_line(), Color("ff9c8f")))
	for rule: Dictionary in DungeonRules.rules(Session.dungeon_key if (Session.main_dungeon_active or Session.mini_active) else ""):
		var active: bool = bool(rule["active"])
		# Fix pass Nov 7 (Part 5, C5 F9): a bullet and the rule, not a raw "[*]"
		column.add_child(_rule_label("%s %s: %s%s" % ["•" if active else "-", rule["name"], rule["text"], "" if active else "  (not enforced yet)"], UIStyle.PARCHMENT if active else Color(UIStyle.PARCHMENT, 0.6)))
	var boons: Array[ModifierSource] = []
	for source: ModifierSource in run.dungeon_sources:
		if source.source_kind == ModifierSource.SourceKind.BOON:
			boons.append(source)
	if not boons.is_empty():
		column.add_child(UIKit.label("Boons and curses", &"HeadingLabel", 22))
		for boon: ModifierSource in boons:
			# Fixes Oct 27: each with what it does (a curse in red)
			var curse: bool = BoonText.is_curse(boon)
			column.add_child(_rule_label("%s %s: %s" % ["[-]" if curse else "[+]", boon.source_name, BoonText.describe(boon)], Color("ff9c8f") if curse else Color("9cf5a0")))
	# Fresh eyes Oct 30: a dungeon without rules (the Forgotten Cave) says so instead of showing a bare title.
	if column.get_child_count() == 1:
		column.add_child(_rule_label("No special rules here: the ordinary duel rules apply.", UIStyle.PARCHMENT))


func _rule_label(text: String, color: Color) -> Label:
	var label: Label = UIKit.label(text, &"", 19, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(580, 0)
	return label


func _toggle_rules() -> void:
	if _rules_panel != null:
		_rules_panel.visible = not _rules_panel.visible
		Audio.sfx(&"ui_tick", -6.0)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"dungeon_rules") and _rules_panel != null and _modal == null:
		_toggle_rules()
		get_viewport().set_input_as_handled()


# ---- A map taller than the screen scrolls (Fable Nov 25: Primm's Castle, MAP-PC, a portrait cutaway of 22 rooms) ------------------
# The picture, the path lines, the rooms and the party marker sit in one layer (`MapLayer`) that moves up and down; the HUD, the
# node info and every pop-up stay on the screen. Mouse wheel, a drag on the map, the arrow keys / W S / Page Up / Page Down /
# Home / End and the controller's right stick all scroll it; moving the focus to a room with the pad brings that room into view.
# The map opens on the party's room and follows the marker when it walks on.

## The width a portrait map is shown at (its height then runs past the screen): wide enough that rooms and lines are easy to read.
const SCROLL_MAP_WIDTH: float = 1240.0
const SCROLL_WHEEL_STEP: float = 140.0
const SCROLL_SPEED: float = 1100.0
const SCROLL_DRAG_START: float = 8.0
## How near the top or bottom edge a focused room may sit before the map scrolls to it.
const SCROLL_EDGE: float = 170.0
var _map_layer: Control
var _scroll: float = 0.0
var _scroll_max: float = 0.0
var _scroll_tween: Tween
var _scroll_thumb: Panel
var _scroll_track: Panel
var _drag_from: Vector2 = Vector2.INF
var _drag_scroll: float = 0.0
var _dragging: bool = false


## A picture clearly taller than it is wide scrolls; every other map is shown whole (`fit_rect`).
static func is_scroll_map(size: Vector2) -> bool:
	return size.y > size.x * 1.15


## Where a scrolling map's picture lies in its layer: centred, SCROLL_MAP_WIDTH wide, from the top.
static func scroll_rect(size: Vector2) -> Rect2:
	return Rect2((1920.0 - SCROLL_MAP_WIDTH) * 0.5, 0.0, SCROLL_MAP_WIDTH, SCROLL_MAP_WIDTH * size.y / size.x)


func scrolls() -> bool:
	return _map_layer != null and _scroll_max > 0.0


func scroll_offset() -> float:
	return _scroll


func scroll_range() -> float:
	return _scroll_max


func _map_parent() -> Control:
	return _map_layer if _map_layer != null else self


## A crowded map draws its rooms smaller; a scrolling map has the room for full-size ones.
func _dense() -> bool:
	return map.nodes.size() > DENSE_NODE_COUNT and not scrolls()


func set_scroll(value: float) -> void:
	_scroll = clampf(value, 0.0, _scroll_max)
	if _map_layer != null:
		_map_layer.position.y = -_scroll
	_update_scroll_bar()
	if _hovered_id >= 0 and _info_panel != null and _info_panel.visible and map.node(_hovered_id) != null:
		_place_info(map.node(_hovered_id))


## The scroll that puts room `id` in the middle of the screen (as near as the picture's ends allow).
func scroll_for_node(id: int) -> float:
	var button: MapNodeButton = _buttons.get(id) as MapNodeButton
	if button == null:
		return _scroll
	return clampf(button.center_point().y - 540.0, 0.0, _scroll_max)


func scroll_to_node(id: int, seconds: float = 0.0, delay: float = 0.0) -> void:
	if not scrolls():
		return
	_stop_scroll_tween()
	var target: float = scroll_for_node(id)
	if seconds <= 0.0:
		set_scroll(target)
		return
	_scroll_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if delay > 0.0:
		_scroll_tween.tween_interval(delay)
	_scroll_tween.tween_method(set_scroll, _scroll, target, seconds)


func _stop_scroll_tween() -> void:
	if _scroll_tween != null and _scroll_tween.is_valid():
		_scroll_tween.kill()
	_scroll_tween = null


## The player scrolls by hand: the follow-the-marker glide stops at once.
func scroll_by(amount: float) -> void:
	if not scrolls():
		return
	_stop_scroll_tween()
	set_scroll(_scroll + amount)


## The pad's focus landed on a room: bring it into view if it is at an edge or off the screen.
func _keep_in_view(id: int) -> void:
	if not scrolls() or not InputDevice.using_pad():
		return
	var button: MapNodeButton = _buttons.get(id) as MapNodeButton
	if button == null:
		return
	var on_screen: float = button.center_point().y - _scroll
	if on_screen < SCROLL_EDGE or on_screen > 1080.0 - SCROLL_EDGE:
		scroll_to_node(id, 0.25)


func _scroll_blocked() -> bool:
	return not scrolls() or _modal != null or (_dialogue != null and _dialogue.visible) or (_rules_panel != null and _rules_panel.visible)


## Page Up / Page Down / Home / End (the arrow keys, W / S and the right stick are read every frame in `_process`).
func _scroll_key(event: InputEvent) -> bool:
	if _scroll_blocked() or not (event is InputEventKey) or not (event as InputEventKey).pressed:
		return false
	match (event as InputEventKey).keycode:
		KEY_PAGEUP:
			scroll_by(-540.0)
		KEY_PAGEDOWN:
			scroll_by(540.0)
		KEY_HOME:
			scroll_by(-_scroll_max)
		KEY_END:
			scroll_by(_scroll_max)
		_:
			return false
	return true


func _input(event: InputEvent) -> void:
	if _scroll_blocked():
		_drag_from = Vector2.INF
		_dragging = false
		return
	if event is InputEventMouseButton:
		var click: InputEventMouseButton = event as InputEventMouseButton
		if click.pressed and click.button_index == MOUSE_BUTTON_WHEEL_UP:
			scroll_by(-SCROLL_WHEEL_STEP)
			get_viewport().set_input_as_handled()
		elif click.pressed and click.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			scroll_by(SCROLL_WHEEL_STEP)
			get_viewport().set_input_as_handled()
		elif click.button_index == MOUSE_BUTTON_LEFT or click.button_index == MOUSE_BUTTON_MIDDLE:
			if click.pressed:
				# a drag starts on the map itself, never on a room or a button (a click there is a click)
				var over: Control = get_viewport().gui_get_hovered_control()
				var on_button: bool = over is BaseButton or over is MapNodeButton or (over != null and over.get_parent() is BaseButton)
				_drag_from = Vector2.INF if on_button else click.position
				_drag_scroll = _scroll
				_dragging = false
			else:
				_drag_from = Vector2.INF
				_dragging = false
	elif event is InputEventMouseMotion and _drag_from != Vector2.INF:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		if motion.button_mask & (MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_MIDDLE) == 0:
			_drag_from = Vector2.INF
			_dragging = false
			return
		if not _dragging and absf(motion.position.y - _drag_from.y) > SCROLL_DRAG_START:
			_dragging = true
		if _dragging:
			_stop_scroll_tween()
			set_scroll(_drag_scroll - (motion.position.y - _drag_from.y))
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_keep_focus_off_the_map_while_telling()
	if _scroll_blocked():
		return
	var push: float = scroll_push()
	if push != 0.0:
		scroll_by(push * SCROLL_SPEED * delta)


## How hard the keys and the right stick push the map this frame (-1 up .. 1 down). The arrow keys scroll only while nothing has
## the focus (with the pad's focus on a room they move the focus, and the map follows it).
func scroll_push() -> float:
	var push: float = 0.0
	var stick: float = Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	if absf(stick) > 0.3:
		push += stick
	if get_viewport().gui_get_focus_owner() == null:
		if Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W):
			push -= 1.0
		if Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S):
			push += 1.0
	return clampf(push, -1.0, 1.0)


## A slim scroll bar beside the picture and one line that says how to scroll.
func _build_scroll_bar() -> void:
	_scroll_track = Panel.new()
	_scroll_track.name = "MapScrollTrack"
	_scroll_track.position = Vector2(_art_rect.end.x + 18.0, 110.0)
	_scroll_track.size = Vector2(10.0, 860.0)
	_scroll_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_track.add_theme_stylebox_override("panel", UIStyle.box(Color(0.03, 0.02, 0.07, 0.7), Color(UIStyle.GOLD_DIM, 0.7), 1, 5))
	add_child(_scroll_track)
	_scroll_thumb = Panel.new()
	_scroll_thumb.name = "MapScrollThumb"
	_scroll_thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_thumb.add_theme_stylebox_override("panel", UIStyle.box(UIStyle.GOLD, UIStyle.GOLD.darkened(0.5), 1, 5))
	_scroll_track.add_child(_scroll_thumb)
	var hint: Label = UIKit.label("", &"", 18, UIStyle.PARCHMENT)
	hint.name = "MapScrollHint"
	hint.text = "Right stick: scroll the map" if InputDevice.using_pad() else "Mouse wheel, drag or arrow keys: scroll the map"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(240.0, 0.0)
	hint.position = Vector2(_art_rect.end.x + 40.0, 950.0)
	hint.modulate.a = 0.85
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)
	_update_scroll_bar()


func _update_scroll_bar() -> void:
	if _scroll_thumb == null or _scroll_track == null or _scroll_max <= 0.0:
		return
	var share: float = 1080.0 / (1080.0 + _scroll_max)
	var height: float = _scroll_track.size.y * share
	_scroll_thumb.size = Vector2(_scroll_track.size.x, height)
	_scroll_thumb.position = Vector2(0.0, (_scroll_track.size.y - height) * (_scroll / _scroll_max))

