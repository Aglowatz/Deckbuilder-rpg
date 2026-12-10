class_name ExitCleanup
extends RefCounted
## Dec 9 night (Part A9): a clean way out of the game from anywhere.
##
## The cause of the abnormal exit (exit code 139 or 127 when quitting from inside an area, found on Dec 6): STRAY NODES. Three places
## built a node, then dropped it for another one without freeing it, so it belonged to no scene and lived until the process ended,
## still holding renderer objects when the engine tore the renderer down ("Leaked instance dependency", "Pages in use exist at exit"):
##   - Crosspath's stone lever, built and then replaced by the painted lever (a mesh and four materials);
##   - the item and equipment stalls' locked tiles, whose glyph was built and then replaced by the padlock;
##   - the ambience emitters of three particle kinds the builder does not draw ("flies", "spores", "rift": the Dump, the Capital).
## Each is fixed where it was made. The title screen builds none of them, which is why quitting there was always clean.
##
## On top of that the game now leaves in order: the current scene and the scene parked for a battle are freed, the renderer gets two
## frames to let go of what they held, and only then the tree quits. `bash tools/run_quit_check.sh` checks every area.

## Frames the renderer is given between freeing the scenes and the quit.
const SETTLE_FRAMES: int = 2

static var running: bool = false


## Frees the scenes, waits `SETTLE_FRAMES` and quits with `exit_code`. A second call does nothing.
static func run(tree: SceneTree, exit_code: int = 0) -> void:
	if running or tree == null:
		return
	running = true
	free_scenes(tree, autoload_names())
	for i: int in SETTLE_FRAMES + 1:
		await tree.process_frame
	tree.quit(exit_code)


## The names of the project's autoloads (they stay to the end: the log, the settings, the session).
static func autoload_names() -> Dictionary:
	var names: Dictionary = {}
	for setting: Dictionary in ProjectSettings.get_property_list():
		var key: String = str(setting.get("name", ""))
		if key.begins_with("autoload/"):
			names[key.trim_prefix("autoload/")] = true
	return names


## Frees the scene parked for a battle and every window-level node whose name is not in `keep`. Returns how many went.
static func free_scenes(tree: SceneTree, keep: Dictionary) -> int:
	var freed: int = 0
	var manager: Node = tree.root.get_node_or_null(^"SceneManager")
	if manager != null and manager.has_method(&"discard_parked_for_exit"):
		manager.call(&"discard_parked_for_exit")
	for child: Node in tree.root.get_children():
		if keep.has(str(child.name)) or child.is_queued_for_deletion():
			continue
		child.queue_free()
		freed += 1
	return freed
