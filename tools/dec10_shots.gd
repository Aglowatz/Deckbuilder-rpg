extends SceneTree
## Dec 10: today's screens, straight from their classes (no class names used here: a `-s` script is compiled before the autoloads
## exist). Windowed. Never saves a game (run it with WAYWARD_TEST_SAVES=1).
##   Godot --path . --resolution 1920x1080 -s res://tools/dec10_shots.gd -- --out=res://docs/overnight_shots/dec10 --set=loadouts --tag=_1920
## Sets: loadouts (the Character page's Gear Loadouts box, and its rename box), deck (the Deck Station under 45 cards),
## draft (the Dungeon Draft's list with locked dungeons, the keep screen under the Dec 10 rule).

var _out: String = "res://docs/overnight_shots/dec10"
var _set: String = "loadouts"
var _tag: String = ""
## Dec 12: `--window=1280x720` makes the window really that size (windowed) before the shots: the saved setting may open it larger,
## and every earlier shot came out 1920x1080 whatever `--resolution` said.
var _window: Vector2i = Vector2i.ZERO


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
		if arg.begins_with("--set="):
			_set = arg.trim_prefix("--set=")
		if arg.begins_with("--tag="):
			_tag = arg.trim_prefix("--tag=")
		if arg.begins_with("--window="):
			var size: PackedStringArray = arg.trim_prefix("--window=").split("x")
			_window = Vector2i(int(size[0]), int(size[1]))
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _shot(name: String) -> void:
	await process_frame
	await process_frame
	var image: Image = root.get_viewport().get_texture().get_image()
	image.save_jpg("%s/%s%s.jpg" % [_out, name, _tag], 0.9)
	print("dec10_shots: %s%s (%dx%d image, window %s)" % [name, _tag, image.get_width(), image.get_height(), str(DisplayServer.window_get_size())])


func _new(path: String) -> Node:
	return (load(path) as GDScript).new() as Node


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out))
	var session: Node = root.get_node("Session")
	session.set("save_enabled", false)
	session.call("new_game")
	session.call("ensure_game", 1)
	session.set("gold", 900)
	await _wait(7.0)  # the new game's own notices fade first
	if _window != Vector2i.ZERO:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
		DisplayServer.window_set_size(_window)
		await _wait(1.0)
	match _set:
		"loadouts":
			await _loadouts(session)
		"deck":
			await _deck(session)
		"draft":
			await _draft(session)
	quit(0)


func _loadouts(session: Node) -> void:
	session.call("set_flag", &"armory_reported")
	session.call("set_flag", &"armory_collected")
	session.call("_open_the_armory", false)
	session.call("set_flag", &"armory_gear_equipped")
	var content: Object = session.get("content") as Object
	var first: Dictionary = {}
	var second: Dictionary = {}
	for piece: Variant in (content.get("equipment") as Dictionary).values():
		session.call("grant_equipment", piece)
		var slot: int = int((piece as Object).get("slot"))
		if not first.has(slot):
			first[slot] = piece
		elif not second.has(slot):
			second[slot] = piece
	for piece: Variant in first.values():
		session.call("equip_item", piece)
	session.call("save_gear_loadout", 0)
	session.call("rename_gear_loadout", 0, "Boss kit")
	for piece: Variant in second.values():
		session.call("equip_item", piece)
	session.call("save_gear_loadout", 1)
	session.call("rename_gear_loadout", 1, "Arena")
	var page: Node = _new("res://ui/town/character_screen.gd")
	root.add_child(page)
	await _wait(1.5)
	await _shot("f_gear_loadouts")
	page.call("equip_loadout", 0)
	await _wait(0.5)
	await _shot("f_gear_loadouts_equipped")
	page.call("_on_loadout_rename")
	await _wait(0.8)
	await _shot("f_gear_loadouts_rename")
	page.call("close_loadout_prompt")
	page.call("_on_loadout_save")
	await _wait(0.8)
	await _shot("f_gear_loadouts_replace")
	page.queue_free()
	await _wait(0.3)


func _deck(_session: Node) -> void:
	var station: Node = _new("res://ui/town/deckbuilder_screen.gd")
	root.add_child(station)
	await _wait(1.5)
	var cards: Array = ((station.get("editor") as Object).get("deck") as Object).get("cards") as Array
	while cards.size() > 38:
		cards.pop_back()
	station.set("_dirty", true)
	station.call("_refresh")
	await _wait(1.0)
	await _shot("a_deck_station_38_of_45")
	station.queue_free()
	await _wait(0.3)


func _draft(session: Node) -> void:
	var flags: Dictionary = session.get("flags") as Dictionary
	var completion: GDScript = load("res://core/zone/zone_completion.gd") as GDScript
	session.call("set_flag", StringName((load("res://core/draft/draft_challenges.gd") as GDScript).get("ARENA_FLAG")))
	for zone_id: String in ["beefcake", "gourmand"]:
		flags[str(completion.call("flag_name", zone_id))] = true
	var hub: Node = _new("res://ui/draft/draft_hub_screen.gd")
	root.add_child(hub)
	await _wait(1.0)
	hub.set("_mode", (load("res://core/draft/draft_arena.gd") as GDScript).get("MODE_DUNGEON"))
	hub.call("_refresh")
	await _wait(1.2)
	await _shot("d1_dungeon_draft_list")
	var locked: Node = hub.find_child("LockedDungeon_necrocrat", true, false)
	if locked != null:
		locked.emit_signal("pressed")
		await _wait(0.8)
		await _shot("d1_dungeon_draft_locked_pressed")
	hub.queue_free()
	await _wait(0.3)
	# the keep screen: a won Classic draft, no copy of any drafted card owned, one reward-locked card and one three-Path card in the deck
	session.call("start_draft", "open", [1, 2] as Array[int])
	var guard: int = 0
	while session.get("draft") != null and str((session.get("draft") as Object).get("phase")) == "pick" and guard < 100:
		session.call("draft_pick", guard % 3)
		guard += 1
	session.call("draft_begin_run")
	var draft: Object = session.get("draft") as Object
	guard = 0
	while not bool(draft.call("is_finished")) and guard < 8:
		var real: Object = session.get("profile") as Object
		var context: Object = session.call("make_draft_battle") as Object
		session.set("_draft_real_profile", real)
		session.set("profile", context.get("draft_profile"))
		(context.get("game") as Object).set("winner", 0)
		session.call("resolve_draft_battle", context)
		guard += 1
	var drafted: Array = draft.get("cards") as Array
	var profile: Object = session.get("profile") as Object
	var kept: Array = []
	for card: Variant in profile.get("owned_cards") as Array:
		if not drafted.has(str((card as Object).get("id"))):
			kept.append(card)
	(profile.get("owned_cards") as Array).assign(kept)
	session.set("earned_cards", {})
	drafted.append("B-32")
	for card: Variant in (session.get("content") as Object).call("all_collectible") as Array:
		if ((card as Object).call("paths") as Array).size() == 3 and int((card as Object).get("availability")) == 0:
			drafted.append(str((card as Object).get("id")))
			break
	var keep: Node = (load("res://ui/draft/draft_hub_screen.gd") as GDScript).call("for_state", "", {}) as Node
	root.add_child(keep)
	await _wait(2.0)
	await _shot("d2_keep_screen")
	var tile: Node = keep.find_child("Locked_B-32", true, false)
	if tile != null:
		tile.emit_signal("pressed")
		await _wait(0.6)
		await _shot("d2_keep_screen_locked_pressed")
	keep.queue_free()
	await _wait(0.3)
