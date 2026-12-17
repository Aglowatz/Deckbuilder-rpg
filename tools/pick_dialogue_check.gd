extends RefCounted
## Dec 17 (Part B): the bot that walks into every after-fight scene of a dungeon played as a draft, the way the owner did when
## Vivienne Quota's box stayed over "A champion's prize: take one of three".
## For each dungeon on the Dungeon Draft's list (and the Shuffled Halls), each fight room with a scene or lines after it, seen
## for the first time and seen before, with the mouse, E, Space, Esc and the pad's A: the room is won, the draft's offer is on
## the table, the real map scene opens, and the bot reads or skips the scene with that one input. Every frame it asks
## `PickGuard.violation` (a pick screen open while a dialogue box is up). It fails when that ever happens, when the scene
## cannot be finished with the input (the click never reaches the box), or when the prize does not open afterwards.
##   Godot --headless --path . -s res://tools/pick_dialogue_smoke.gd [-- --keys=beefcake,capital] [--quick]
##   (bash tools/run_pick_dialogue_smoke.sh); the draft smoke runs it too, and tests/ui/test_dec17_pick_dialogue.gd one case of it.

const INPUTS: Array[String] = ["mouse", "e", "space", "esc", "pad"]
const MAP_SCENE: String = "res://scenes/dungeon_map.tscn"
const MAX_FRAMES: int = 900

var failures: Array[String] = []
var cases: int = 0
var frames: int = 0
var scenes_read: int = 0
## Cases where the room's own reward screen came up after the scene, before the draft's prize.
var own_reward_first: int = 0
var lines: PackedStringArray = []
## Rooms checked, by dungeon key.
var rooms: Dictionary = {}


func fail(what: String) -> void:
	if not failures.has(what):
		failures.append(what)
		print("pick_dialogue: FAILED - %s" % what)


## The whole sweep. `only_keys` empty: every dungeon of the list and the Halls. `quick`: one input per room (rotating) instead of all five.
func run_all(tree: SceneTree, only_keys: Array[String] = [], quick: bool = false) -> bool:
	Session.save_enabled = false
	var plans: Array[Dictionary] = []
	_unlock_everything()
	for key: String in Session.draft_dungeon_keys():
		plans.append({"key": key, "id": DraftArena.dungeon_id(key)})
	plans.append({"key": DraftArena.HALLS_DUNGEON, "id": DraftArena.HALLS_ID})
	var turn: int = 0
	for plan: Dictionary in plans:
		var key: String = str(plan["key"])
		if not only_keys.is_empty() and not only_keys.has(key):
			continue
		if not _enter(str(plan["id"])):
			fail("%s: the dungeon draft starts" % key)
			continue
		var targets: Array[DungeonMap.MapNode] = story_rooms(Session.dungeon_map)
		rooms[key] = targets.size()
		lines.append("%s: %d fight room(s) with a scene after them" % [key, targets.size()])
		for node: DungeonMap.MapNode in targets:
			for seen: bool in [false, true]:
				var inputs: Array[String] = INPUTS.duplicate()
				if quick and node.kind != DungeonMap.Kind.ELITE:
					inputs = [INPUTS[turn % INPUTS.size()]]
					turn += 1
				for input: String in inputs:
					if not _enter(str(plan["id"])):
						fail("%s: the dungeon draft starts again" % key)
						break
					var again: DungeonMap.MapNode = Session.dungeon_map.node(node.id)
					await run_case(tree, again, input, seen)
		_leave()
	_leave()
	return failures.is_empty()


## The fight rooms of a draft dungeon's map that tell something once they are won (the boss ends the run: no pick follows it).
static func story_rooms(map: DungeonMap) -> Array[DungeonMap.MapNode]:
	var result: Array[DungeonMap.MapNode] = []
	if map == null:
		return result
	for node: DungeonMap.MapNode in map.nodes:
		if not DungeonMap.is_battle_kind(node.kind) or node.kind == DungeonMap.Kind.BOSS:
			continue
		if not node.talk_after.is_empty() or not node.story_after.is_empty() or not CastleAllies.scene_after(Session.flags, Session.dungeon_key, node.number).is_empty():
			result.append(node)
	return result


func _unlock_everything() -> void:
	Session.new_game()
	Session.ensure_game()
	DevActions.set_level(20, true)
	Session.gold = 5000
	for zone_id: String in ZoneDefs.ids():
		Session.complete_zone(zone_id)
	Session.complete_zone(CapitalZone.ID)
	for plan: DungeonCatalog.Blueprint in DungeonCatalog.all():
		if plan.is_side() or plan.is_postgame():
			Session.set_flag(Session.side_cleared_flag(plan))
	Session.open_shuffle_house_if_due()


func _leave() -> void:
	if Session.draft != null and Session.draft_dungeon_active:
		Session.resolve_draft_dungeon(false)


func _enter(challenge: String) -> bool:
	_leave()
	_unlock_everything()
	var paths: Array[int] = [int(Affinity.Type.BEEFCAKE), int(Affinity.Type.GOURMAND)]
	if not Session.draft_start_problem(challenge, paths).is_empty() or not Session.start_draft(challenge, paths):
		return false
	var guard: int = 0
	while Session.draft != null and Session.draft.phase == DraftState.PHASE_PICK and guard < 120:
		guard += 1
		Session.draft_pick(guard % 3)
	return Session.draft_begin_run() and Session.prepare_draft_dungeon()


## One room, one input: the room is won with the offer on the table, the map opens, the bot reads the scene. Returns "" or what failed.
func run_case(tree: SceneTree, node: DungeonMap.MapNode, input: String, seen: bool) -> String:
	cases += 1
	var label: String = "%s room %d '%s' (%s, %s, %s)" % [Session.dungeon_key, node.number, node.enemy_name, input, "seen before" if seen else "first time",
		node.talk_after if not node.talk_after.is_empty() else node.story_after]
	var map: DungeonMap = Session.dungeon_map
	# the fight is won: the room is cleared and the draft's offer waits, exactly as `resolve_draft_dungeon_battle` leaves it
	map.current = node.id
	if not map.cleared.has(node.id):
		map.cleared.append(node.id)
	map.last_cleared = node.id
	Session.dungeon_story_seen.erase(node.id)
	if not node.talk_after.is_empty():
		Session.flags.erase(str(StoryScenePlayer.seen_flag(node.talk_after)))
		Session.flags.erase(StoryScenePlayer.seen_flag(node.talk_after))
		if seen:
			Session.set_flag(StoryScenePlayer.seen_flag(node.talk_after))
	DraftEngine.make_dungeon_offer(Session.content, Session.draft, node.number, node.kind == DungeonMap.Kind.ELITE)
	if Session.draft.offer.is_empty():
		return _case_failed(label, "no offer was made")
	var screen: Control = (load(MAP_SCENE) as PackedScene).instantiate() as Control
	tree.root.add_child(screen)
	var problem: String = await _watch(tree, screen, input)
	if is_instance_valid(screen):
		screen.queue_free()
	await tree.process_frame
	await tree.process_frame
	if not problem.is_empty():
		return _case_failed(label, problem)
	return ""


func _case_failed(label: String, problem: String) -> String:
	fail("%s: %s" % [label, problem])
	return problem


func _watch(tree: SceneTree, screen: Control, input: String) -> String:
	var box: DialogueBox = screen.get("_dialogue") as DialogueBox
	var saw_dialogue: bool = false
	var quiet: int = 0
	var violation: String = ""
	for frame: int in range(MAX_FRAMES):
		await tree.process_frame
		frames += 1
		if not is_instance_valid(screen):
			return "the map closed"
		var now: String = PickGuard.violation(tree)
		if now.is_empty():
			now = _named_pick_under_dialogue(screen, box)
		if not now.is_empty() and violation.is_empty():
			violation = now
		var telling: bool = box != null and box.active
		if screen.has_method("story_busy"):
			telling = telling or bool(screen.call("story_busy"))
		var pick: Control = screen.get_node_or_null("DraftPick") as Control
		if telling:
			saw_dialogue = true
			quiet = 0
			if frame % 4 == 1:
				_press(tree, screen, box, input)
			continue
		quiet += 1
		var modal: Control = screen.get("_modal") as Control
		if saw_dialogue and quiet >= 6 and modal != null and modal != pick and modal.is_visible_in_tree():
			# the room hands out something of its own after its scene (the castle's ally rooms: a boon to choose). It is up with no
			# box over it; the draft's prize follows when it closes (the map reopens and offers it: `_ready`).
			scenes_read += 1
			own_reward_first += 1
			return violation
		if pick != null and pick.is_visible_in_tree() and quiet >= 6:
			if saw_dialogue:
				scenes_read += 1
			if not violation.is_empty():
				return violation
			return "" if saw_dialogue else "no scene played after the room (the bot expected one)"
		if quiet > 240:
			return violation if not violation.is_empty() else "the prize never opened after the scene (%s)" % _state(screen)
	if not violation.is_empty():
		return violation + "; and the scene could not be finished with this input"
	return "the scene could not be finished with this input (%d frames; %s)" % [MAX_FRAMES, _state(screen)]


static func _state(screen: Control) -> String:
	var modal: Node = screen.get("_modal") as Node
	var box: DialogueBox = screen.get("_dialogue") as DialogueBox
	var focused: Control = screen.get_viewport().gui_get_focus_owner()
	return "modal %s, box active %s, story steps %s, offer %s, focus on %s" % [modal.name if modal != null else "none", box != null and box.active,
		str(screen.get("_story_steps")), str(Session.draft.offer.get("kind", "none")) if Session.draft != null else "no draft",
		"%s (%s)" % [focused.name, focused.get_class()] if focused != null else "nothing"]


## Before PickGuard knew the screen (and for anything that forgets to register): the map's own prize by its name.
static func _named_pick_under_dialogue(screen: Control, box: DialogueBox) -> String:
	var pick: Control = screen.get_node_or_null("DraftPick") as Control
	if pick != null and pick.is_visible_in_tree() and box != null and box.active and box.is_visible_in_tree():
		return "DraftPick is open while a dialogue box is up (%s)" % (box.npc_id if not box.npc_id.is_empty() else "narration")
	return ""


func _press(tree: SceneTree, screen: Control, box: DialogueBox, input: String) -> void:
	# a question in the way ("Skip this scene?") is answered first, as a player would
	for node: Node in screen.find_children("*", "ConfirmDialog", true, false):
		var dialog: ConfirmDialog = node as ConfirmDialog
		if dialog != null and not dialog.is_queued_for_deletion():
			dialog.confirmed.emit()
			dialog.queue_free()
			return
	match input:
		"mouse":
			# where the owner clicked: on the cards in the middle of the screen (the box itself is clicked every other time)
			var size: Vector2 = screen.get_viewport_rect().size
			var at: Vector2 = size * Vector2(0.5, 0.45) if (frames / 4) % 2 == 0 else size * Vector2(0.5, 0.86)
			_click(at)
		"e":
			_key(KEY_E)
		"space":
			_key(KEY_SPACE)
		"esc":
			_key(KEY_ESCAPE)
		"pad":
			_pad(JOY_BUTTON_A)


static func _click(at: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = at
		event.global_position = at
		Input.parse_input_event(event)


static func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)


static func _pad(button: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventJoypadButton = InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)


func summary() -> String:
	return "pick_dialogue: %d case(s), %d scene(s) read (%d with the room's own reward before the prize), %d frame(s) watched, %d failure(s)" % [cases,
		scenes_read, own_reward_first, frames, failures.size()]
