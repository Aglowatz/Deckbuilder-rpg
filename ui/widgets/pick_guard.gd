class_name PickGuard
extends RefCounted
## Dec 17 (Part B, Vivienne Quota's box over the Draft Table's "take one of three"): a screen where the player picks or
## collects a reward never takes input under a live conversation. The dungeon map now waits for its story before it opens the
## prize (the cause); this is the net under every such screen, and the question the smokes, bots and tests ask:
## - `register(screen)`: the screen joins `GROUP` (it is watched). With `hold`, a screen that opens while a conversation that is
##   not its own is still up is kept hidden (so it takes no clicks, keys or focus) until the last box has closed, and the slip is logged;
## - `violation(tree)`: "" when all is well, else which pick screen is open under which conversation.
## A conversation is "live" while its box is active (a line is up or still being typed), whoever speaks it.

const GROUP: StringName = &"pick_screens"
## How many screens were held back this session (tests and smokes read it; 0 when every caller waits by itself).
static var held_count: int = 0
static var last_held: String = ""
## The bot and its test only: true brings the fault back as the owner met it (the dungeon map opens its prize without waiting
## and nothing holds it), to show that the check catches it. Never set in the game.
static var old_fault: bool = false


## `hold`: also keep the screen hidden while a conversation that is not its own is up (the dungeon map's prize). Left off for the
## pop-ups a conversation itself hands out (a gift in the middle of a talk waits for nobody); those are only watched.
static func register(screen: Control, hold: bool = false) -> void:
	if screen == null:
		return
	screen.add_to_group(GROUP)
	if not hold:
		return
	if screen.is_inside_tree():
		_hold_if_under_dialogue.call_deferred(screen)
	else:
		screen.tree_entered.connect(func() -> void: _hold_if_under_dialogue.call_deferred(screen), CONNECT_ONE_SHOT)


## The live conversation that does not belong to `screen` (null when none): its box is active and on screen.
static func live_dialogue(tree: SceneTree, screen: Control = null) -> DialogueBox:
	if tree == null:
		return null
	for node: Node in tree.get_nodes_in_group(DialogueBox.GROUP):
		var box: DialogueBox = node as DialogueBox
		if box == null or not box.active or not box.is_visible_in_tree():
			continue
		if screen != null and (screen == box or screen.is_ancestor_of(box)):
			continue
		return box
	return null


## The pick screens that are open now (visible and in the tree).
static func open_picks(tree: SceneTree) -> Array[Control]:
	var result: Array[Control] = []
	if tree == null:
		return result
	for node: Node in tree.get_nodes_in_group(GROUP):
		var screen: Control = node as Control
		if screen != null and screen.is_visible_in_tree() and not screen.is_queued_for_deletion():
			result.append(screen)
	return result


## "" when no pick screen is open under a live conversation; else what is wrong, for a log or a failed check.
static func violation(tree: SceneTree) -> String:
	for screen: Control in open_picks(tree):
		var box: DialogueBox = live_dialogue(tree, screen)
		if box != null:
			return "%s is open while a dialogue box is up (%s)" % [screen.name, box.npc_id if not box.npc_id.is_empty() else "narration"]
	return ""


static func _hold_if_under_dialogue(screen: Control) -> void:
	if not is_instance_valid(screen) or not screen.is_inside_tree():
		return
	var tree: SceneTree = screen.get_tree()
	if live_dialogue(tree, screen) == null:
		return
	held_count += 1
	last_held = str(screen.name)
	GameLog.info("ui", "pick screen %s opened under a live dialogue: held until the dialogue closes" % screen.name)
	var was_visible: bool = screen.visible
	screen.visible = false
	while is_instance_valid(screen) and screen.is_inside_tree() and live_dialogue(tree, screen) != null:
		await tree.process_frame
	if is_instance_valid(screen) and screen.is_inside_tree():
		screen.visible = was_visible
