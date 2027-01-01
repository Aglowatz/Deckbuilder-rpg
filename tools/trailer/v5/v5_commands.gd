extends RefCounted
## Trailer V5 (Jan 1): the director's extra commands for "Welcome to Pathordia" (docs/trailer/v5_brief.md). Filming only; none of
## this is in an exported build.
##   scroll <pixels> <seconds>   the list under the pointer (or the largest one on screen) scrolls that far, smoothly, as a wheel does
##   nearlevel [xp short]        (setup) the save's XP is set just short of its next level (default 5 short), so the XP of the next
##                               real reward (a fight won, a quest handed in) shows the game's own level-up. Said in the shot's `staged`.
##   resname                     prints the player's resources to the log (for writing a take's notes)

const COMMANDS: PackedStringArray = ["scroll", "nearlevel", "resname"]


static func handles(command: String) -> bool:
	return COMMANDS.has(command)


static func _scroller(tree: SceneTree) -> ScrollContainer:
	var pointer: Vector2 = tree.root.get_mouse_position()
	var best: ScrollContainer = null
	var best_area: float = 0.0
	var under: ScrollContainer = null
	var under_area: float = INF
	for node: Node in tree.root.find_children("*", "ScrollContainer", true, false):
		var box: ScrollContainer = node as ScrollContainer
		if not box.is_visible_in_tree() or box.get_v_scroll_bar().max_value <= box.size.y + 1.0:
			continue
		var rect: Rect2 = box.get_global_rect()
		var area: float = rect.get_area()
		if rect.has_point(pointer) and area < under_area:
			under = box
			under_area = area
		if area > best_area:
			best = box
			best_area = area
	return under if under != null else best


static func run(director: Node, command: String, parts: PackedStringArray, _rest: String) -> void:
	var tree: SceneTree = director.get_tree()
	match command:
		"scroll":
			var box: ScrollContainer = _scroller(tree)
			if box == null:
				director.call("_warn", "scroll: no list to scroll on screen")
				return
			var pixels: float = float(parts[1]) if parts.size() > 1 else 600.0
			var frames: int = maxi(1, int((float(parts[2]) if parts.size() > 2 else 1.5) * 60.0))
			var from: float = float(box.scroll_vertical)
			for index: int in range(1, frames + 1):
				var t: float = float(index) / float(frames)
				var eased: float = t * t * (3.0 - 2.0 * t)
				box.scroll_vertical = int(round(from + pixels * eased))
				await tree.process_frame
		"nearlevel":
			Session.ensure_game()
			var profile: PlayerProfile = Session.profile
			var short: int = int(parts[1]) if parts.size() > 1 else 5
			if profile.level >= ProgressionTable.MAX_LEVEL:
				director.call("_warn", "nearlevel: already at the last level")
				return
			profile.xp = ProgressionTable.xp_to_reach(profile.level + 1) - short
			director.call("_say", "  nearlevel: level %d, XP %d (%d short of level %d)" % [profile.level, profile.xp, short, profile.level + 1])
		"resname":
			director.call("_say", "  level %d xp %d gold %d" % [Session.profile.level, Session.profile.xp, Session.profile.gold])
