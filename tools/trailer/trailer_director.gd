class_name TrailerDirector
extends PlayScript
## Dec 17 night (the trailer generator, Part A): the game films its own trailer shots. Started by `TrailerBoot` when the game is run with
##   -- --no-save --trailer-shot=<id> --trailer-list=<shots.json> [--trailer-out=<folder>] [--trailer-preview=<n>] [--trailer-frames=a,b,c]
## (never in an exported build). It plays ONE shot of the shot list: loads the shot's fixture, goes to its scene, runs the `setup`
## lines (not filmed), waits out the warm-up, then runs the `script` lines while the shot is filmed, and quits.
##
## The script lines are the play-script driver's own commands (`tools/play_script.gd`: wait, key, hold, click, button, node, clickcard,
## pilot, dev ...), so a shot reuses what the bots already do, plus a few of its own:
##   walk <x> <z> [radius] [seconds]   walk to a world point with the real movement keys
##   path <x,z> <x,z> ... [speed=0.98] walk a smooth curve through world points at a steady speed (the left stick's input: any direction,
##                                     turning a little every frame, so nothing snaps the way eight key directions do)
##   approach <spot id> [distance] [left|right|auto]   walk up to a person and stop at talk distance beside them (never on them), then
##                                     both turn to face each other; `place <spot id> ...` does the same at once, for a set-up
##   prewalk <x,z> ...                 (setup) start a `path` before the camera rolls and leave it running into the shot
##   mouse <x> <y> [seconds]           move the pointer (canvas pixels, 1920x1080); eased when the shot's cursor is "smooth"
##   overbutton <text> / overnode <Name>   rest the pointer on a button / a control without clicking
##   overcard <card> [seconds]         rest the pointer on a card in the hand or on the board (the hover zoom shows)
##   dragcard <card> [<x> <y>]         drag a hand card onto the board (default: the middle of your row)
##   put <seat> <card id>              a real card onto the field of the player (0) or the foe (1), ready to act   (setup)
##   give <card id>                    a real card into your hand, without adding energy                           (setup)
##   hp <seat> <n>                     a duellist's HP                                                              (setup)
##   infra <seat> <card id> [n]        n ready Infrastructure of that card (BAS-G, INF-08 ...): a set amount of energy, where
##                                     `dev energy` always lays eleven; no enter ability runs, so no resource appears      (setup)
##   emptyhand                         your opening hand back into the deck, so the hand holds only what `give` puts there    (setup)
##   clickres <kind>                   click one of your resource coins (iron, red_tape, contract, ingredient, garbage)
##   await_battle / await_turn / await_idle [seconds]   wait for the battle screen / your main phase / the board to stop moving
##   await_scene [seconds]             wait for a scene change to finish
##   clear [quiet seconds]             click away arrival talk and pop-ups until the screen stays clear               (setup)
##   still <story still id>            the game's own full-screen storybook picture, with its captions
##   cutscene <id> / storyscene <id>   one of the game's own cutscenes / story scenes (picture and dialogue box)
##   call <method>                     a method of the current scene, as its E prompt calls it (`call _open_alchemist`)
##   freed / pathchoice / memory <n>   the zone-freed announcement / the Path choice screen / a memory picture, each the game's own
##   type <text>                       click the first search box on screen and type into it, a letter at a time
##   pick <name> | <id> <id> <id>      the game's own "choose a card" box of a beaten boss or elite (in the town: the scene shows it)
##   collect                           one copy of every collectible card the save lacks                             (setup)
##   res <kind> <n>                    resources (iron, red_tape, contract, ingredient, garbage) for the player       (setup)
##   speed <0..3>                      the battle speed setting (0 = 1x)
##   mark <name>                       note this moment (seconds into the shot) in the shot's marks file, for the edit
##   end                               stop filming here (before `duration` runs out)
##
## Filming is Godot's movie writer (`--write-movie x.avi --fixed-fps 60`): every frame is a fixed 1/60 s, so a slow frame never shows.
## The movie holds the whole run; this node writes `<id>.marks.json` with the first and last frame of the shot, and
## `trailer/scripts/capture.mjs` cuts the film there. Without the movie writer (`--trailer-preview=<n>`) it saves every nth frame of
## the shot as a small JPG instead: a cheap look at a shot while writing it.
##
## SaveGuard: a capture run has its own user-data folder (APPDATA points into `trailer/_capture/userdata`). This node refuses to do
## anything when the user-data folder is not inside a `_capture` folder, so it can never read or write the owner's saves.

const FPS: int = 60
const V4_COMMANDS: GDScript = preload("res://tools/trailer/v4/v4_commands.gd")
const V5_COMMANDS: GDScript = preload("res://tools/trailer/v5/v5_commands.gd")
const CURSOR_LAYER: int = 127
const DEFAULTS: Dictionary = {"warmup": 2.0, "duration": 6.0, "speed": 0, "cursor": "hidden", "seed": 1701, "align": 600}

var shot: Dictionary = {}
var mouse: TrailerMouse
var _out: String = ""
var _preview_every: int = 0
var _check_frames: Array[int] = []
var _recording: bool = false
var _rec_start: int = -1
var _rec_end: int = -1
var _rec_frames: int = 0
var _marks: Dictionary = {}
var _warnings: PackedStringArray = []
var _held: Dictionary = {}
var _cursor_layer: CanvasLayer
var _cursor: TextureRect
var _cursor_target: bool = false
var _stop: bool = false
## Dec 18 (trailer v2): the frame-by-frame trace (`--trailer-trace`): where the camera, the hero, the pointer and the fastest card were
## on every filmed frame, and how long the frame took on the wall clock. `trailer/scripts/trace_report.py` reads it.
var _trace: FileAccess
var _trace_cards: Dictionary = {}
var _trace_wall: int = 0
var _path_running: bool = false
var _path_token: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	run_shot.call_deferred()


## True when `user_dir` is a capture run's own folder (inside a `_capture` folder): the only place a shot may run.
static func is_capture_dir(user_dir: String) -> bool:
	return user_dir.replace("\\", "/").contains("/_capture/")


## The shot `id` of a parsed shot list with the list's defaults filled in; empty when there is none.
static func resolve(list: Dictionary, id: String) -> Dictionary:
	for entry: Variant in list.get("shots", []) as Array:
		if str((entry as Dictionary).get("id", "")) == id:
			var merged: Dictionary = DEFAULTS.duplicate()
			merged.merge(list.get("defaults", {}) as Dictionary, true)
			merged.merge(entry as Dictionary, true)
			return merged
	return {}


## The play-script line that takes the game to a shot's `scene`.
static func scene_line(scene: String) -> String:
	var kind: String = scene.get_slice(":", 0)
	var rest: String = scene.substr(kind.length() + 1) if scene.contains(":") else ""
	match kind:
		"", "none", "resume", "title":
			return ""
		"town", "forest", "capital", "arena":
			return "dev travel %s" % kind
		"zone":
			return "dev travel zone %s" % rest.replace("@", " ")
		"dungeon":
			return "dev travel dungeon %s" % rest.replace("@", " ")
		"encounter":
			return "dev encounter %s" % rest
		"puzzle":
			return "dev puzzle %s" % rest
	return ""


func run_shot() -> void:
	_started_msec = Time.get_ticks_msec()
	var args: Dictionary = _parse_args()
	var id: String = str(args.get("trailer-shot", ""))
	var list_path: String = str(args.get("trailer-list", ""))
	_out = str(args.get("trailer-out", "res://trailer/_capture/preview"))
	_out_dir = _out
	_preview_every = int(args.get("trailer-preview", "0"))
	_trace_wanted = args.has("trailer-trace")
	for part: String in str(args.get("trailer-frames", "")).split(",", false):
		_check_frames.append(int(part))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out))
	if not is_capture_dir(OS.get_user_data_dir()):
		_fail("the user-data folder is %s, not a capture folder: start a shot through trailer/make_trailer.ps1 (it gives the run its own folder, so the real saves are never touched)" % OS.get_user_data_dir())
		return
	if not SaveGuard.test_mode():
		_fail("the save guard is off: a shot must be started with --no-save")
		return
	var errors: PackedStringArray = TrailerSchema.check_shot_list(list_path)
	if not errors.is_empty():
		for line: String in errors:
			_say("trailer: shot list: " + line)
		_fail("the shot list has %d problem(s)" % errors.size())
		return
	shot = resolve(JSON.parse_string(FileAccess.get_file_as_string(list_path)) as Dictionary, id)
	if shot.is_empty():
		_fail("no shot \"%s\" in %s" % [id, list_path])
		return
	if args.has("trailer-align"):
		shot["align"] = int(args["trailer-align"])  # a preview does not need the round start frame
	_say("trailer: shot %s - %s" % [id, str(shot.get("description", ""))])
	seed(int(shot["seed"]))
	Session.rng.seed = int(shot["seed"])
	mouse = TrailerMouse.new(get_tree())
	mouse.smooth = str(shot["cursor"]) == "smooth"
	mouse.rng.seed = int(shot["seed"]) + 7
	driver = mouse
	Session.save_enabled = false
	_normal_settings()
	await driver.frames(5)
	SceneManager.go_to_title()
	await driver.seconds(1.0)
	await _await_scene(60.0)
	if not await _load_fixture(str(shot.get("fixture", ""))):
		return
	var travel: String = scene_line(str(shot.get("scene", "")))
	if not travel.is_empty():
		_say("> " + travel)
		await _run_line(travel)
		await _await_scene(120.0)
	_apply_camera(shot.get("camera", {}) as Dictionary)
	for raw: Variant in shot.get("setup", []) as Array:
		if not await _line(str(raw)):
			break
	_hide_debug()
	_build_cursor()
	await driver.seconds(float(shot["warmup"]))
	# The film is cut by frame numbers. Starting on a round frame number keeps everything that runs on the clock since start-up (water,
	# foliage, the sky) at the same point in every run, however long the loading took.
	var align: int = int(shot["align"])
	if align > 1:
		while Engine.get_frames_drawn() % align != 0:
			await get_tree().process_frame
	_rec_start = Engine.get_frames_drawn()
	_rec_frames = 0
	if _trace_wanted:
		_trace = FileAccess.open("%s/%s.trace.csv" % [_out, str(shot["id"])], FileAccess.WRITE)
		if _trace != null:
			_trace.store_line("frame,delta,wall_ms,cam_x,cam_y,cam_z,hero_x,hero_z,mouse_x,mouse_y,card_x,card_y")
		_trace_wall = Time.get_ticks_usec()
	_recording = true
	_say("trailer: REC start at frame %d" % _rec_start)
	var total: int = int(round(float(shot["duration"]) * float(FPS)))
	_play_script.call_deferred()
	while _rec_frames < total and not _stop:
		await get_tree().process_frame
	if not _script_done and not _stop:
		_warn("the script was still running when the %s s ran out (raise `duration` or shorten the script)" % str(shot["duration"]))
	_recording = false
	_rec_end = Engine.get_frames_drawn()
	_say("trailer: REC end at frame %d (%d frames, %.2f s)" % [_rec_end, _rec_end - _rec_start, float(_rec_end - _rec_start) / float(FPS)])
	for key: Variant in _held.keys():
		if bool(_held[key]):
			await driver.key(key as Key, false)
	_push_stick(Vector2.ZERO, 0.0)
	if _trace != null:
		_trace.close()
	_write_marks(true, "")
	_finish()


var _script_done: bool = false
var _trace_wanted: bool = false


func _play_script() -> void:
	for raw: Variant in shot.get("script", []) as Array:
		if _stop or not _recording:
			break
		if not await _line(str(raw)):
			break
	_script_done = true


## One script line, echoed to the log; false when the run should stop.
func _line(raw: String) -> bool:
	var line: String = raw.strip_edges()
	if line.is_empty() or line.begins_with("#"):
		return true
	_say("> " + line)
	await _run_line(line)
	return not _stop


func _process(_delta: float) -> void:
	if _cursor != null:
		var targeting: bool = UiSkin._targeting
		if targeting != _cursor_target:
			_cursor_target = targeting
			_set_cursor_art()
		_cursor.position = mouse.mouse - (_cursor.size * 0.5 if _cursor_target else Vector2(2, 2))
	if not _recording:
		return
	var frame: int = _rec_frames
	_rec_frames += 1
	if _trace != null:
		_trace_frame(frame, _delta)
	var wants_check: bool = _check_frames.has(frame)
	if wants_check or (_preview_every > 0 and frame % _preview_every == 0):
		var image: Image = get_tree().root.get_texture().get_image()
		if wants_check:
			image.save_png(ProjectSettings.globalize_path("%s/%s_f%05d.png" % [_out, str(shot["id"]), frame]))
		if _preview_every > 0 and frame % _preview_every == 0:
			image.resize(960, 540, Image.INTERPOLATE_BILINEAR)
			image.save_jpg(ProjectSettings.globalize_path("%s/%s_p%05d.jpg" % [_out, str(shot["id"]), frame]), 0.82)


func _run_line(line: String) -> void:
	var parts: PackedStringArray = line.split(" ", false)
	var command: String = parts[0].to_lower()
	var rest: String = line.substr(parts[0].length()).strip_edges()
	match command:
		"walk":
			await _walk(float(parts[1]), float(parts[2]), float(parts[3]) if parts.size() > 3 else 0.8, float(parts[4]) if parts.size() > 4 else 12.0)
		"path", "prewalk":
			var points: PackedVector2Array = []
			var pace: float = 0.98
			for part: String in rest.split(" ", false):
				if part.begins_with("speed="):
					pace = clampf(float(part.trim_prefix("speed=")), 0.4, 0.98)
				elif part.begins_with("r") and part.contains(","):
					# `r3,-6`: metres from where the hero stands now (x to the right of the screen, z toward the camera)
					var hero_now: Node3D = _hero()
					var base: Vector2 = Vector2(hero_now.position.x, hero_now.position.z) if hero_now != null else Vector2.ZERO
					points.append(base + Vector2(float(part.trim_prefix("r").get_slice(",", 0)), float(part.get_slice(",", 1))))
				elif part.contains(","):
					points.append(Vector2(float(part.get_slice(",", 0)), float(part.get_slice(",", 1))))
			if command == "prewalk":
				_walk_path(points, pace)  # not awaited: it runs on into the shot
				await driver.frames(2)
			else:
				await _walk_path(points, pace)
		"bump":
			# `bump <spot id> [seconds]`: pushes the stick straight at a person for a while, as a player walking into them would (the check
			# that the game itself keeps the hero off them)
			var bump_player: Node3D = _hero()
			var bump_scene: Node = get_tree().current_scene
			var bump_at: Vector3 = Vector3.INF
			if bump_scene != null and "spots" in bump_scene:
				for spot: Variant in bump_scene.get("spots") as Array:
					if str(spot.get("id")) == (parts[1] if parts.size() > 1 else ""):
						var bump_figure: Node3D = spot.get("figure") as Node3D
						bump_at = bump_figure.global_position if bump_figure != null and is_instance_valid(bump_figure) else spot.get("position") as Vector3
			if bump_player == null or bump_at == Vector3.INF:
				_warn("bump %s: no such spot here" % rest)
			else:
				var bump_yaw: float = float(bump_player.get("move_yaw")) if "move_yaw" in bump_player else 0.0
				for frame: int in range(int((float(parts[2]) if parts.size() > 2 else 2.0) * float(FPS))):
					var push: Vector3 = (bump_at - bump_player.position).rotated(Vector3.UP, -bump_yaw)
					_push_stick(Vector2(push.x, push.z), 0.98)
					await get_tree().process_frame
				_push_stick(Vector2.ZERO, 0.0)
				_say("  bump %s: the hero stopped %.2f m from them" % [parts[1], Vector2(bump_player.position.x - bump_at.x, bump_player.position.z - bump_at.z).length()])
		"approach", "place":
			await _approach(parts[1] if parts.size() > 1 else "", float(parts[2]) if parts.size() > 2 else TALK_DISTANCE, parts[3] if parts.size() > 3 else "auto", command == "place")
		"mouse":
			await mouse.glide(Vector2(float(parts[1]), float(parts[2])), float(parts[3]) if parts.size() > 3 else -1.0)
		"overbutton":
			var button: Button = driver.find_button(rest)
			if button == null:
				_warn("overbutton %s: no such button" % rest)
			else:
				await mouse.glide(driver.button_center(button))
		"overnode":
			var control: Control = _control_named(rest)
			if control == null:
				_warn("overnode %s: no such control" % rest)
			else:
				await mouse.glide(control.get_global_rect().get_center())
		"overcard":
			var over_uid: int = _card_uid(parts[1] if parts.size() > 1 else "")
			if over_uid == 0:
				_warn("overcard %s: not in the hand or on the board" % rest)
			else:
				await mouse.glide(_card_center(over_uid))
				await driver.seconds(float(parts[2]) if parts.size() > 2 else 0.8)
		"dragcard":
			var drag_uid: int = _card_uid(parts[1] if parts.size() > 1 else "")
			if drag_uid == 0:
				_warn("dragcard %s: not in the hand" % rest)
			else:
				var to: Vector2 = Vector2(float(parts[2]), float(parts[3])) if parts.size() > 3 else Vector2(985, 480)
				await driver.drag(_card_center(drag_uid), to)
				await driver.frames(4)
		"clickcard":
			# the driver's own command, but a card in a fanned hand is clicked on the part its neighbour does not cover
			var click_uid: int = _card_uid(rest)
			if click_uid == 0:
				_warn("clickcard %s: not in the hand or on the board" % rest)
			else:
				await driver.click(_card_center(click_uid))
				await driver.frames(4)
		"put":
			_put(int(parts[1]) if parts.size() > 1 else 0, parts[2] if parts.size() > 2 else "")
		"give":
			_give(parts[1] if parts.size() > 1 else "")
		"infra":
			var infra_battle: BattleScreen = _find_battle()
			var infra_data: CardData = load("res://data/cards/%s.tres" % (parts[2] if parts.size() > 2 else "")) as CardData
			if infra_battle == null or infra_data == null:
				_warn("infra %s: no battle, or no such card" % rest)
			else:
				for count: int in range(int(parts[3]) if parts.size() > 3 else 1):
					var laid: CardInstance = infra_battle.game.create_instance(infra_data, int(parts[1]))
					laid.exhausted = false
					infra_battle.game.players[int(parts[1])].infrastructure.append(laid)
				infra_battle.board.register_all()
				infra_battle.board.sync_state(false)
				infra_battle.board.layout(false)
				infra_battle.dev_refresh()
		"emptyhand":
			var hand_battle: BattleScreen = _find_battle()
			if hand_battle != null:
				var mine: PlayerState = hand_battle.game.players[0]
				mine.deck.append_array(mine.hand)
				mine.hand.clear()
				hand_battle.board.register_all()
				hand_battle.board.sync_state(false)
				hand_battle.board.layout(false)
				hand_battle.dev_refresh()
		"clickres":
			var res_battle: BattleScreen = _find_battle()
			var res_kind: int = ResourceKind.Kind.keys().find(rest.to_upper())
			var res_uid: int = 0
			if res_battle != null and res_kind >= 0:
				for coin: CardInstance in res_battle.game.players[0].resources + res_battle.game.players[0].tokens:
					if coin.data.resource_kind == res_kind:
						res_uid = coin.uid
			if res_uid == 0:
				_warn("clickres %s: you have none" % rest)
			else:
				await driver.click(res_battle.board.center_of(res_uid))
				await driver.frames(4)
		"hp":
			var hp_battle: BattleScreen = _find_battle()
			if hp_battle != null and parts.size() > 2:
				hp_battle.game.players[int(parts[1])].hp = int(parts[2])
				hp_battle.dev_refresh()
		"await_battle":
			await _await(func() -> bool:
				var battle: BattleScreen = _find_battle()
				return battle != null and not battle.busy and battle.mode in [BattleScreen.Mode.MULLIGAN, BattleScreen.Mode.MAIN], float(rest) if not rest.is_empty() else 40.0, "await_battle")
		"await_turn":
			await _await(func() -> bool:
				var battle: BattleScreen = _find_battle()
				return battle != null and not battle.busy and battle.mode == BattleScreen.Mode.MAIN, float(rest) if not rest.is_empty() else 40.0, "await_turn")
		"await_idle":
			await driver.frames(3)
			await _await(func() -> bool:
				var battle: BattleScreen = _find_battle()
				return battle == null or (not battle.busy and battle.mode != BattleScreen.Mode.WAITING), float(rest) if not rest.is_empty() else 30.0, "await_idle")
		"clear":
			await _clear(float(rest) if not rest.is_empty() else 1.2)
		"await_scene":
			await _await_scene(float(rest) if not rest.is_empty() else 90.0)
		"still":
			await _still(rest)
		"call":
			# a method of the scene the hero stands in, as its own E prompt would call it (`call _open_alchemist`)
			var call_scene: Node = get_tree().current_scene
			if call_scene == null or not call_scene.has_method(rest):
				_warn("call %s: this scene has no such method" % rest)
			else:
				call_scene.call(rest)
				await driver.frames(4)
		"type":
			var boxes: Array[Node] = get_tree().root.find_children("*", "LineEdit", true, false)
			var box: LineEdit = null
			for candidate: Node in boxes:
				if box == null and (candidate as LineEdit).is_visible_in_tree() and (candidate as LineEdit).editable:
					box = candidate as LineEdit
			if box == null:
				_warn("type %s: no text box on screen" % rest)
			else:
				await driver.click(box.get_global_rect().get_center())
				await driver.frames(6)
				for letter: int in range(rest.length()):
					box.text = rest.substr(0, letter + 1)
					box.caret_column = box.text.length()
					box.text_changed.emit(box.text)
					await driver.frames(5)
		"pick":
			# `pick Chancellor Clench | B-32 B-37 B-30`: the box a beaten boss leaves (GameSession.queue_world_pick builds the same summary);
			# the world scene shows it as it shows any queued reward
			var pick_summary: RewardSummary = RewardSummary.new()
			pick_summary.title = rest.get_slice("|", 0).strip_edges()
			pick_summary.subtitle = "Beaten. Choose a card for your collection."
			for pick_id: String in rest.get_slice("|", 1).split(" ", false):
				var pick_card: CardData = Session.content.card(pick_id)
				if pick_card == null:
					pick_card = load("res://data/cards/%s.tres" % pick_id) as CardData
				if pick_card != null:
					pick_summary.card_choices.append(pick_card)
			if pick_summary.card_choices.is_empty():
				_warn("pick %s: no cards" % rest)
			else:
				Session.pending_popups.append(pick_summary)
		"collect":
			# one copy of every card a player can collect and the save does not own yet: a full Collection Book (setup; the
			# `rich_collection` fixture was made with it)
			var missing: Array[CardData] = []
			for card: CardData in Session.content.cards.values():
				if not card.is_token and Session.card_available(card) and Session.profile.owned_copies(card.id) == 0:
					missing.append(card)
			Session.add_cards(missing)
			_say("  collect: +%d cards" % missing.size())
		"res":
			# `res <iron|red_tape|contract|ingredient|garbage> <n>`: resources for the player in the running battle (setup)
			var kind: int = ResourceKind.Kind.keys().find((parts[1] if parts.size() > 1 else "").to_upper())
			if kind < 0 or _find_battle() == null:
				_warn("res %s: no battle, or no such resource" % rest)
			else:
				DevActions.add_resource(_find_battle(), kind as ResourceKind.Kind, int(parts[2]) if parts.size() > 2 else 1)
		"freed":
			# the zone's own "this land is free" announcement, as it plays after the zone's last boss
			var freed_scene: Node = get_tree().current_scene
			if freed_scene is ZoneScene:
				(freed_scene as ZoneScene)._show_zone_freed({})
			else:
				_warn("freed: not in a zone")
		"pathchoice":
			# the game's own Path choice screen (the prologue's "which Path resonates within you?")
			var choice_layer: CanvasLayer = CanvasLayer.new()
			choice_layer.layer = 80
			choice_layer.name = "TrailerPathChoice"
			get_tree().root.add_child(choice_layer)
			choice_layer.add_child(ElementChoiceScreen.new())
			await driver.frames(4)
		"memory":
			# one of the game's memory pictures with its own title and lines (`memory 1`)
			var story: StoryText = StoryText.shared()
			var memory_layer: CanvasLayer = CanvasLayer.new()
			memory_layer.layer = 80
			memory_layer.name = "TrailerMemory"
			get_tree().root.add_child(memory_layer)
			var memory_screen: MemoryScreen = MemoryScreen.make(int(rest), story.text(MemoryDefs.key(int(rest), "title")), story.get_lines(MemoryDefs.key(int(rest), "fragment")))
			memory_layer.add_child(memory_screen)
			memory_screen.tree_exited.connect(memory_layer.queue_free)
			await driver.frames(4)
		"cutscene":
			await _cutscene(rest)
		"storyscene":
			await _story_scene(rest)
		"speed":
			Settings.battle_speed = clampi(int(rest), 0, Settings.BATTLE_SPEEDS.size() - 1)
		"mark":
			_marks[rest if not rest.is_empty() else "mark"] = snappedf(float(_rec_frames) / float(FPS), 0.001)
		"end":
			_stop = true
		"shot":
			# a still for the contact sheet, in the shot's own folder
			await _shot("%s_%s" % [str(shot.get("id", "shot")), rest if not rest.is_empty() else "still"])
		_:
			# Trailer V4 (Dec 31): the commands for filming a legal fight live in tools/trailer/v4/v4_commands.gd
			if V4_COMMANDS.call("handles", command):
				await V4_COMMANDS.call("run", self, command, parts, rest)
			elif V5_COMMANDS.call("handles", command):
				# Trailer V5 (Jan 1): scroll, nearlevel (tools/trailer/v5/v5_commands.gd)
				await V5_COMMANDS.call("run", self, command, parts, rest)
			else:
				await super._run_line(line)


# ---- Set-up --------------------------------------------------------------------------------------------------------------------------


## The settings a new player has (this run's user-data folder is new, so they are the defaults already; said again here so a shot
## never depends on what an earlier capture run left behind). Nothing is written to disk: saving is off.
func _normal_settings() -> void:
	Settings.ui_scale = 1.0
	Settings.battle_speed = clampi(int(shot.get("speed", 0)), 0, Settings.BATTLE_SPEEDS.size() - 1)
	Settings.confirm_end_turn = false
	# the once-ever tutorial tips belong to a new player's first fights; a shot from a later save would never show them
	Settings.tutorial_tips = bool(shot.get("tips", false))
	Settings.reduce_motion = false
	Settings.reduce_shake = false
	Engine.max_fps = 0


func _apply_camera(camera: Dictionary) -> void:
	if camera.has("angle"):
		Settings.set_camera_angle(int(camera["angle"]))
	if camera.has("tilt"):
		Settings.set_camera_tilt(int(camera["tilt"]))


## The shot's fixture: a save prepared in `trailer/fixtures/`, copied into this run's own user-data folder and loaded as a snapshot.
func _load_fixture(fixture: String) -> bool:
	if fixture.is_empty():
		Session.new_game()
		Session.ensure_game(Affinity.Type.BEEFCAKE)
		return true
	var source: String = "res://trailer/fixtures/%s.json" % fixture
	var text: String = FileAccess.get_file_as_string(source)
	if text.is_empty():
		_fail("no fixture %s" % source)
		return false
	DirAccess.make_dir_recursive_absolute(DevActions.SNAPSHOT_DIR)
	var copy: FileAccess = FileAccess.open(DevActions.snapshot_path("trailer_" + fixture), FileAccess.WRITE)
	copy.store_string(text)
	copy.close()
	var data: Dictionary = SaveSystem.read(DevActions.snapshot_path("trailer_" + fixture))
	if data.is_empty() or not Session.from_dict(data):
		_fail("the fixture %s did not load (rebuild it: bash trailer/rebuild_fixtures.sh)" % fixture)
		return false
	Session.save_enabled = false
	_say("trailer: fixture %s loaded (level %d)" % [fixture, Session.profile.level if Session.profile != null else 0])
	# `resume`: where the fixture was saved; any other scene travels there itself
	if str(shot.get("scene", "")) == "resume":
		var meta: Dictionary = data.get("meta", {}) as Dictionary
		Session.pending_resume_scene = str(meta.get("scene", "town"))
		Session.resume_loaded_game()
		await _await_scene(120.0)
	return true


## Nothing a player would not see: the Dev Menu, a debug label, a tooltip left open by the set-up.
func _hide_debug() -> void:
	if SceneManager.dev_menu != null:
		SceneManager.dev_menu.visible = false
	for node: Node in get_tree().root.find_children("*", "Label", true, false):
		var label: Label = node as Label
		if label.name.to_lower().contains("fps") or label.name.to_lower().contains("debug"):
			label.visible = false
	if not mouse.smooth:
		# a hidden pointer rests outside the picture, so nothing shows a hover it was never given
		mouse.mouse = Vector2(-200, -200)


func _build_cursor() -> void:
	if not mouse.smooth:
		return
	_cursor_layer = CanvasLayer.new()
	_cursor_layer.layer = CURSOR_LAYER
	_cursor_layer.name = "TrailerCursor"
	get_tree().root.add_child(_cursor_layer)
	_cursor = TextureRect.new()
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cursor.stretch_mode = TextureRect.STRETCH_SCALE
	_cursor_layer.add_child(_cursor)
	_set_cursor_art()
	_cursor.position = mouse.mouse


## The game's own pointer picture (`UiSkin` sets the same one as the system cursor, which a film of the window does not show).
func _set_cursor_art() -> void:
	var texture: Texture2D = UiArt.texture("UI-CURSOR-TARGET" if _cursor_target else "UI-CURSOR")
	if texture == null or _cursor == null:
		return
	_cursor.texture = texture
	var height: float = UiSkin.CURSOR_HEIGHT
	_cursor.size = Vector2(round(float(texture.get_width()) * height / float(texture.get_height())), height)


# ---- Script helpers -------------------------------------------------------------------------------------------------------------------


func _await(done: Callable, seconds: float, what: String) -> void:
	var left: int = int(seconds * float(FPS))
	while left > 0 and not bool(done.call()):
		await get_tree().process_frame
		left -= 1
	if left <= 0:
		_warn("%s: still waiting after %.0f s" % [what, seconds])


func _await_scene(seconds: float) -> void:
	await driver.frames(3)
	await _await(func() -> bool: return not SceneManager.busy, seconds, "await_scene")
	await driver.frames(20)


## Clicks away everything that waits for the player (arrival talk, pop-ups, reward boxes) until the screen has stayed clear for
## `quiet` seconds: a shot starts on a clean picture.
func _clear(quiet: float) -> void:
	var rounds: int = 0
	while rounds < 12:
		rounds += 1
		await _skip_dialogue(12)
		if _announcement_up():
			# "Now open", "Someone is waiting": a pop-up with its own Continue button
			await driver.click_button("Continue")
			await driver.seconds(0.5)
		await driver.seconds(quiet)
		if not _something_waits():
			break
	if _something_waits():
		_warn("clear: something still waits for a click")


func _announcement_up() -> bool:
	for node: Node in get_tree().root.find_children("*", "", true, false):
		if node is CanvasItem and (node as CanvasItem).is_visible_in_tree() and node.get_script() != null and str((node.get_script() as Script).get_global_name()) == "AnnouncementScreen":
			return true
	return false


func _something_waits() -> bool:
	for node: Node in get_tree().root.find_children("*", "", true, false):
		if not (node is CanvasItem) or not (node as CanvasItem).is_visible_in_tree():
			continue
		var script_name: String = str((node.get_script() as Script).get_global_name()) if node.get_script() != null else ""
		if script_name in ["StoryStillScreen", "PopupFrame", "RewardPopup", "CutsceneScreen", "EndingScreen", "AnnouncementScreen"]:
			return true
		if node is DialogueBox and (node as DialogueBox).active:
			return true
	return false


func _walk(x: float, z: float, radius: float, limit: float) -> void:
	var scene: Node = get_tree().current_scene
	if scene == null or not ("player" in scene):
		_warn("walk: no hero in this scene")
		return
	var player: Node3D = scene.get("player") as Node3D
	var left: int = int(limit * float(FPS))
	while left > 0 and is_instance_valid(player) and not _stop:
		var offset: Vector3 = Vector3(x, 0.0, z) - player.position
		offset.y = 0.0
		if offset.length() < radius:
			break
		await _hold_key(KEY_W, offset.z < -0.35)
		await _hold_key(KEY_S, offset.z > 0.35)
		await _hold_key(KEY_A, offset.x < -0.35)
		await _hold_key(KEY_D, offset.x > 0.35)
		await get_tree().process_frame
		left -= 1
	for key: Key in [KEY_W, KEY_A, KEY_S, KEY_D]:
		await _hold_key(key, false)
	if left <= 0:
		_warn("walk: did not reach (%.0f, %.0f) in %.0f s" % [x, z, limit])


## The distance (metres, centre to centre) at which the hero stops to talk in a shot: about an arm and a half, so the two figures stand
## clear of each other from the game's camera.
const TALK_DISTANCE: float = 1.6
const PATH_LOOKAHEAD: float = 1.3


func _hero() -> Node3D:
	var scene: Node = get_tree().current_scene
	return scene.get("player") as Node3D if scene != null and "player" in scene else null


## A dense polyline (every 0.15 m) of the Catmull-Rom curve from where the hero stands through `points`.
static func smooth_path(from: Vector2, points: PackedVector2Array) -> PackedVector2Array:
	var knots: PackedVector2Array = [from]
	knots.append_array(points)
	var out: PackedVector2Array = [from]
	for index: int in range(knots.size() - 1):
		var p0: Vector2 = knots[maxi(index - 1, 0)]
		var p1: Vector2 = knots[index]
		var p2: Vector2 = knots[index + 1]
		var p3: Vector2 = knots[mini(index + 2, knots.size() - 1)]
		var steps: int = maxi(2, int(ceil(p1.distance_to(p2) / 0.15)))
		for step: int in range(1, steps + 1):
			var t: float = float(step) / float(steps)
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t * t * t))
	return out


## The left stick pushed toward `direction` (the hero's own input frame: x right, y down the screen) at `pace` of a full tilt.
func _push_stick(direction: Vector2, pace: float) -> void:
	var push: Vector2 = direction.normalized() * pace if direction.length() > 0.001 else Vector2.ZERO
	for pair: Array in [[&"move_right", push.x], [&"move_left", -push.x], [&"move_down", push.y], [&"move_up", -push.y]]:
		if float(pair[1]) > 0.02:
			Input.action_press(pair[0] as StringName, float(pair[1]))
		elif Input.is_action_pressed(pair[0] as StringName):
			Input.action_release(pair[0] as StringName)


## Walks the curve through `points` (world x,z) with the stick: it steers at a point a little ahead on the curve, so the heading changes
## a little each frame and the speed never does.
func _walk_path(points: PackedVector2Array, pace: float) -> void:
	var player: Node3D = _hero()
	if player == null or points.is_empty():
		_warn("path: no hero in this scene, or no points")
		return
	var line: PackedVector2Array = smooth_path(Vector2(player.position.x, player.position.z), points)
	var yaw: float = float(player.get("move_yaw")) if "move_yaw" in player else 0.0
	var at: int = 0
	var left: int = 60 * FPS
	_path_running = true
	# a new path takes over from one still running (a `prewalk` going on into the shot)
	_path_token += 1
	var token: int = _path_token
	while left > 0 and is_instance_valid(player) and not _stop:
		left -= 1
		var here: Vector2 = Vector2(player.position.x, player.position.z)
		# the nearest point of the curve from where we were on it (never backwards), then the aim point ahead of that
		while at < line.size() - 1 and here.distance_squared_to(line[at + 1]) <= here.distance_squared_to(line[at]):
			at += 1
		var aim: int = at
		var ahead: float = 0.0
		while aim < line.size() - 1 and ahead < PATH_LOOKAHEAD:
			ahead += line[aim].distance_to(line[aim + 1])
			aim += 1
		if here.distance_to(line[line.size() - 1]) < 0.25:
			break
		var toward: Vector3 = Vector3(line[aim].x - here.x, 0.0, line[aim].y - here.y).rotated(Vector3.UP, -yaw)
		_push_stick(Vector2(toward.x, toward.z), pace)
		await get_tree().process_frame
		if token != _path_token:
			return
	_push_stick(Vector2.ZERO, 0.0)
	_path_running = false
	if left <= 0:
		_warn("path: did not reach the end in 60 s")


## Walks up to the person (or thing) at a spot and stops `distance` metres to one side of them, on walkable ground, never on top of
## them; then the hero faces them and they face the hero. `at_once` places the hero there without the walk (a set-up).
func _approach(spot_id: String, distance: float, side: String, at_once: bool) -> void:
	var scene: Node = get_tree().current_scene
	var player: Node3D = _hero()
	var target: Variant = null
	if scene != null and "spots" in scene:
		for spot: Variant in scene.get("spots") as Array:
			if str(spot.get("id")) == spot_id:
				target = spot
	if player == null or target == null:
		_warn("approach %s: no such spot here" % spot_id)
		return
	var figure: Node3D = target.get("figure") as Node3D if "figure" in target else null
	var there: Vector3 = figure.global_position if figure != null and is_instance_valid(figure) else target.get("position") as Vector3
	var map: Object = _walk_map()
	var yaw: float = float(player.get("move_yaw")) if "move_yaw" in player else 0.0
	# beside them as the camera sees it (screen left or right), a little toward the camera so both are fully in view
	var options: Array[Vector3] = []
	var from_left: bool = side == "left" or (side == "auto" and (player.position - there).rotated(Vector3.UP, -yaw).x < 0.0)
	for sign: float in ([-1.0, 1.0] if from_left else [1.0, -1.0]):
		for lean: float in [0.35, 0.0, 0.7, 1.0]:
			options.append(there + Vector3(sign, 0.0, lean).normalized().rotated(Vector3.UP, yaw) * distance)
	if side == "front":
		options = [there + Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, yaw) * distance]  # between them and the camera (the bump check)
	var stand: Vector3 = options[0]
	for option: Vector3 in options:
		if map == null or bool(map.call("is_walkable", option)):
			stand = option
			break
	if at_once:
		if map != null and map.has_method("height_at"):
			stand.y = float(map.call("height_at", stand))
		player.position = stand
		var camera: Camera3D = get_viewport().get_camera_3d()
		if camera != null and "camera_offset" in scene:
			camera.position = player.position + CameraRig.shape(scene.get("camera_offset") as Vector3)
	else:
		await _walk_path(PackedVector2Array([Vector2(stand.x, stand.z)]), 0.98)
	if player.has_method("face"):
		player.call("face", there)
	var actor: Variant = player.get("model") if "model" in player else null
	if actor is SpriteActor and (actor as SpriteActor).sprite != null:
		(actor as SpriteActor).sprite.snap_heading(there - player.position)
	if figure != null and is_instance_valid(figure):
		var toward_hero: Vector3 = player.position - figure.global_position
		if figure is SpriteActor:
			figure.rotation.y = atan2(toward_hero.x, toward_hero.z)  # a SpriteActor shows where its node points
		elif figure.has_method("look_toward"):
			figure.call("look_toward", toward_hero)
	_say("  approach %s: hero at (%.1f, %.1f), %.2f m from them" % [spot_id, player.position.x, player.position.z, Vector2(player.position.x - there.x, player.position.z - there.z).length()])
	await driver.frames(6)


## One line of the trace: this frame's camera, hero, pointer and the card that moved the most since the last frame.
func _trace_frame(frame: int, delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	var camera: Camera3D = get_viewport().get_camera_3d()
	var cam: Vector3 = camera.global_position if camera != null else Vector3.ZERO
	var player: Node3D = _hero()
	var hero: Vector3 = player.position if player != null and is_instance_valid(player) else Vector3.ZERO
	var card: Vector2 = Vector2.ZERO
	var battle: BattleScreen = _find_battle()
	if battle != null:
		var fastest: float = 0.0
		var seen: Dictionary = {}
		for seat: int in range(2):
			for instance: CardInstance in battle.game.players[seat].hand + battle.game.players[seat].field:
				var view: Control = battle.board.view_for(instance.uid)
				if view == null:
					continue
				var at: Vector2 = view.get_global_rect().get_center()
				seen[instance.uid] = at
				var moved: float = at.distance_to(_trace_cards.get(instance.uid, at) as Vector2)
				if moved > fastest:
					fastest = moved
					card = at
		_trace_cards = seen
	_trace.store_line("%d,%.5f,%.2f,%.4f,%.4f,%.4f,%.4f,%.4f,%.1f,%.1f,%.1f,%.1f" % [frame, delta, float(now - _trace_wall) / 1000.0, cam.x, cam.y, cam.z, hero.x, hero.z, mouse.mouse.x, mouse.mouse.y, card.x, card.y])
	_trace_wall = now


func _hold_key(key: Key, down: bool) -> void:
	if bool(_held.get(key, false)) != down:
		_held[key] = down
		await driver.key(key, down)


func _control_named(node_name: String) -> Control:
	for candidate: Node in get_tree().root.find_children(node_name, "Control", true, false):
		if (candidate as Control).is_visible_in_tree():
			return candidate as Control
	return null


## A card of the running battle by id, name or uid: the hand first, then either field.
func _card_uid(key: String) -> int:
	var battle: BattleScreen = _find_battle()
	if battle == null or key.is_empty():
		return 0
	for seat: int in range(2):
		for candidate: CardInstance in battle.game.players[seat].hand + battle.game.players[seat].field:
			if candidate.data.id == key or candidate.data.display_name == key or str(candidate.uid) == key:
				return candidate.uid
	return 0


## Where to point at a card: the middle of a card on the board; for a hand card the part its right-hand neighbour leaves uncovered.
func _card_center(uid: int) -> Vector2:
	var battle: BattleScreen = _find_battle()
	var view: Control = battle.board.view_for(uid) if battle != null else null
	if view == null:
		return battle.board.center_of(uid) if battle != null else Vector2(960, 540)
	var rect: Rect2 = view.get_global_rect()
	var hand: Array[CardInstance] = battle.game.players[0].hand
	for index: int in range(hand.size() - 1):
		if hand[index].uid == uid:
			var next: Control = battle.board.view_for(hand[index + 1].uid)
			if next != null and next.get_global_rect().position.x < rect.end.x - 4.0:
				var free: float = maxf(12.0, next.get_global_rect().position.x - rect.position.x)
				return Vector2(rect.position.x + free * 0.5, rect.position.y + rect.size.y * 0.38)
	return rect.get_center()


func _put(seat: int, card_id: String) -> void:
	var battle: BattleScreen = _find_battle()
	var data: CardData = Session.content.card(card_id) if Session.content != null else null
	if data == null:
		data = TokenRegistry.data(card_id)
	if battle == null or data == null:
		_warn("put: no battle, or no card %s" % card_id)
		return
	var unit: CardInstance = battle.game.create_instance(data, seat)
	battle.game.players[seat].field.append(unit)
	unit.just_arrived = false
	unit.exhausted = false
	battle.board.register_all()
	battle.board.sync_state(false)
	battle.board.layout(false)
	battle.dev_refresh()


func _give(card_id: String) -> void:
	var battle: BattleScreen = _find_battle()
	var data: CardData = Session.content.card(card_id) if Session.content != null else null
	if battle == null or data == null:
		_warn("give: no battle, or no card %s" % card_id)
		return
	battle.game.players[0].hand.append(battle.game.create_instance(data, 0))
	battle.board.register_all()
	battle.board.sync_state(false)
	battle.board.layout(false)
	battle.dev_refresh()


## One of the game's own full-screen storybook pictures, shown by the game's own screen (`StoryStillScreen`), captions and all.
func _still(still_id: String) -> void:
	var screen: StoryStillScreen = StoryStillScreen.play(get_tree().root, still_id)
	if screen == null:
		_warn("still %s: no such story picture" % still_id)
		return
	await driver.frames(4)


## One of the game's own cutscenes (a story picture with its dialogue), as the dungeon map opens it.
func _cutscene(scene_id: String) -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 80
	layer.name = "TrailerCutsceneLayer"
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(layer)
	var screen: CutsceneScreen = CutsceneScreen.make(scene_id)
	layer.add_child(screen)
	screen.tree_exited.connect(layer.queue_free)
	await driver.frames(4)


## One of the game's story scenes (several speakers) in the dialogue box of the scene the hero stands in.
func _story_scene(scene_id: String) -> void:
	var scene: Node = get_tree().current_scene
	var box: DialogueBox = scene.get("dialogue") as DialogueBox if scene != null and "dialogue" in scene else null
	if box == null:
		_warn("storyscene %s: this scene has no dialogue box" % scene_id)
		return
	StoryScenePlayer.play(box, scene_id)
	await driver.frames(4)


# ---- Log, marks, end ------------------------------------------------------------------------------------------------------------------


func _warn(text: String) -> void:
	_warnings.append(text)
	_say("trailer: WARNING " + text)


func _fail(text: String) -> void:
	_say("trailer: FAILED " + text)
	_write_marks(false, text)
	_finish()


func _write_marks(ok: bool, error: String) -> void:
	var data: Dictionary = {
		"id": str(shot.get("id", "")), "ok": ok, "error": error, "fps": FPS,
		"rec_start_frame": _rec_start, "rec_end_frame": _rec_end, "frames": maxi(0, _rec_end - _rec_start),
		"marks": _marks, "warnings": Array(_warnings), "script_finished": _script_done,
	}
	var file: FileAccess = FileAccess.open("%s/%s.marks.json" % [_out, str(shot.get("id", "shot"))], FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()


func _finish() -> void:
	_say("trailer: done")
	if _log_file != null:
		_log_file.close()
	# the plain quit: the movie writer closes its file on the way out
	get_tree().quit(0)
