class_name TrailerBoot
extends RefCounted
## Dec 17 night (the trailer generator, Part A1): the one hook the game itself carries for the capture mode. The game films its own
## trailer shots when it is started with `--trailer-shot=<id> --trailer-list=<file>` (after `--`): the `TrailerDirector` in
## `tools/trailer/` then plays that shot's script (docs: trailer/README.md).
##
## Inert in an exported build, twice over: `tools/` is left out of every export preset, so the director's script is not in the pack,
## and an export template (or any release build) is refused here before the file is even looked for. `tests/test_trailer_boot.gd`
## holds both.

const DIRECTOR: String = "res://tools/trailer/trailer_director.gd"
const SHOT_FLAG: String = "--trailer-shot="
const LIST_FLAG: String = "--trailer-list="


## True when both flags are on the command line, each with a value.
static func asked(args: PackedStringArray) -> bool:
	return not value_of(args, SHOT_FLAG).is_empty() and not value_of(args, LIST_FLAG).is_empty()


static func value_of(args: PackedStringArray, flag: String) -> String:
	for arg: String in args:
		if arg.begins_with(flag):
			return arg.trim_prefix(flag).strip_edges()
	return ""


## The whole rule (also for the test): asked for, not an exported or release build, and the director's script exists.
static func allowed(args: PackedStringArray, exported: bool, director_present: bool) -> bool:
	return asked(args) and not exported and director_present


## An export template, or any build without the debug code (a release export): the capture mode never starts there.
static func is_exported() -> bool:
	return OS.has_feature("template") or not OS.is_debug_build()


## Called once when the game starts (`SceneManager._ready`). Returns true when the director was started.
static func start(tree: SceneTree) -> bool:
	var args: PackedStringArray = OS.get_cmdline_args() + OS.get_cmdline_user_args()
	if not asked(args) or is_exported():
		return false
	if not allowed(args, is_exported(), ResourceLoader.exists(DIRECTOR)):
		return false
	var script: GDScript = load(DIRECTOR) as GDScript
	if script == null or not script.can_instantiate():
		# asked to film and unable to: say so and stop, so the capture script does not wait for a shot that will never start
		push_error("TrailerBoot: %s did not load" % DIRECTOR)
		tree.quit.call_deferred(1)
		return false
	var director: Node = script.new() as Node
	if director == null:
		return false
	director.name = "TrailerDirector"
	tree.root.add_child.call_deferred(director)
	return true
