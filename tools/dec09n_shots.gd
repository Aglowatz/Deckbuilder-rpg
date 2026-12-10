extends SceneTree
## Dec 9 night: screens a walk does not reach quickly, straight from their classes (no class names used here: a `-s` script is
## compiled before the autoloads exist). Windowed. Never saves a game (run it with WAYWARD_TEST_SAVES=1).
##   Godot --path . --resolution 1920x1080 -s res://tools/dec09n_shots.gd -- --out=res://docs/overnight_shots/dec09n --set=rewards
## Sets: rewards (a card game's result, Dex's pop-up, the Arena and its Victory pop-up), fenwick (the pack shop).

var _out: String = "res://docs/overnight_shots/dec09n"
var _set: String = "rewards"
var _tag: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
		if arg.begins_with("--set="):
			_set = arg.trim_prefix("--set=")
		if arg.begins_with("--tag="):
			_tag = arg.trim_prefix("--tag=")
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _shot(name: String) -> void:
	await process_frame
	await process_frame
	var image: Image = root.get_viewport().get_texture().get_image()
	image.save_jpg("%s/%s%s.jpg" % [_out, name, _tag], 0.9)
	print("dec09n_shots: %s%s" % [name, _tag])


func _new(path: String) -> Node:
	return (load(path) as GDScript).new() as Node


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out))
	var session: Node = root.get_node("Session")
	session.set("save_enabled", false)
	session.call("new_game")
	session.call("ensure_game", 1)
	session.set("gold", 900)
	await _wait(0.5)
	match _set:
		"rewards":
			await _rewards(session)
		"fenwick":
			await _fenwick(session)
		"feel":
			await _feel()
	quit(0)


func _rewards(session: Node) -> void:
	# a card game's win (Reps, the Gainlands)
	var reps: Node = _new("res://ui/zone/card_games/reps_card_screen.gd")
	reps.set("zone_id", "beefcake")
	reps.set("seed_value", 41)
	reps.set("skip_how", true)
	root.add_child(reps)
	await _wait(1.0)
	reps.call("finish", true, 3, "Perfect set!", "Every rep counted.")
	await _wait(1.2)
	await _shot("b5_minigame_result")
	reps.queue_free()
	await _wait(0.3)
	# File in Order: the one-time piece of gear
	var file_game: Node = _new("res://ui/zone/card_games/file_card_screen.gd")
	file_game.set("zone_id", "necrocrat")
	file_game.set("seed_value", 41)
	file_game.set("skip_how", true)
	root.add_child(file_game)
	await _wait(1.0)
	file_game.call("finish", true, 3, "APPROVED", "Filed in order.")
	await _wait(1.2)
	await _shot("b5_minigame_result_gear")
	file_game.queue_free()
	await _wait(0.3)
	# Dex's final table
	var flags: Dictionary = session.get("flags") as Dictionary
	for zone_id: String in ["beefcake", "gourmand", "necrocrat", "refusemancer"]:
		flags[(load("res://core/zone/card_match_circuit.gd") as GDScript).call("flag_name", zone_id)] = true
	var dex: Node = _new("res://ui/zone/card_match_screen.gd")
	dex.set("table", "final_table")
	root.add_child(dex)
	await _wait(1.0)
	var game: Object = dex.get("game") as Object
	var matched: Array = game.get("matched") as Array
	for index: int in range(matched.size()):
		matched[index] = true
	game.set("pairs_found", 8)
	game.set("moves", 1)
	dex.call("_refresh")
	dex.call("_finish")
	await _wait(1.5)
	await _shot("b6_dex_result")
	dex.queue_free()
	await _wait(0.3)
	var dex_lost: Node = _new("res://ui/zone/card_match_screen.gd")
	root.add_child(dex_lost)
	await _wait(1.0)
	(dex_lost.get("game") as Object).set("moves", 99)
	dex_lost.call("_finish")
	await _wait(1.5)
	await _shot("b6_dex_result_lost")
	dex_lost.queue_free()
	await _wait(0.3)
	# the Arena: the list, then a Victory pop-up
	session.call("set_flag", &"arena_unlocked")
	var arena: Node = _new("res://ui/town/arena_screen.gd")
	root.add_child(arena)
	await _wait(1.5)
	await _shot("b7_arena_rows")
	var popup: Node = (load("res://ui/screens/announcement_screen.gd") as GDScript).call("make", "Victory!", "You won on the sand. Here is what you take home:", [] as Array[String]) as Node
	popup.set("reward", {"gold": 90, "xp": 40, "equipment": "first_pick_fedora", "essence": {1: 5}})
	arena.add_child(popup)
	await _wait(1.5)
	await _shot("b7_arena_victory")
	arena.queue_free()
	await _wait(0.3)


func _fenwick(session: Node) -> void:
	# the stall as a new player sees it (everything locked), then with two zones freed (two Path Packs stocked) and a few packs owned
	var shop_script: GDScript = load("res://ui/town/pack_shop_screen.gd") as GDScript
	await _wait(7.0)  # the new game's own notices fade first
	var shop: Node = shop_script.call("make", "pack_vendor", "town.pack_vendor") as Node
	root.add_child(shop)
	await _wait(2.5)
	await _shot("b9_fenwick_shop_new_player")
	shop.queue_free()
	await _wait(0.3)
	var flags: Dictionary = session.get("flags") as Dictionary
	var completion: GDScript = load("res://core/zone/zone_completion.gd") as GDScript
	for zone_id: String in ["beefcake", "gourmand"]:
		flags[str(completion.call("flag_name", zone_id))] = true
		session.call("set_flag", StringName("dungeon_cleared_%s" % zone_id))
	await _wait(9.0)
	shop = shop_script.call("make", "pack_vendor", "town.pack_vendor") as Node
	root.add_child(shop)
	await _wait(2.5)
	await _shot("b9_fenwick_shop_two_zones")
	# a controller's focus on the first button
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_DPAD_RIGHT
	event.pressed = true
	Input.parse_input_event(event)
	await _wait(0.5)
	await _shot("b9_fenwick_shop_pad")
	shop.queue_free()
	await _wait(0.3)
	var packs: Node = _new("res://ui/town/packs_screen.gd")
	root.add_child(packs)
	await _wait(2.0)
	await _shot("b9_packs_screen")
	packs.queue_free()
	await _wait(0.3)


## Part C (game feel): a duel's opening, then the same three moments without and with tonight's effects: a card that cannot be played
## (before: only the toast; after: the card shakes and turns red), a hit on the hero (before: the bar just shrinks; after: the lost part
## stays pale and drains), a resource counter that changes (before: the number changes; after: it pops in its colour).
func _feel() -> void:
	var battle: Node = (load("res://scenes/battle.tscn") as PackedScene).instantiate()
	battle.call("screenshot_prepare", {"no_tutorial": "true", "no_intro": "true", "fast": "true"})
	root.add_child(battle)
	await _wait(9.0)
	var board: Node = battle.get("board")
	var hud: Node = battle.get("hud")
	var game: Object = battle.get("game")
	var hand: Array = (game.get("players") as Array)[0].get("hand")
	var uid: int = int(hand[0].get("uid"))
	for card: Variant in hand:
		if not bool(card.get("data").call("is_infrastructure")):
			uid = int(card.get("uid"))
			break
	var plate: Node = (hud.get("_portraits") as Array)[0]
	var hp: int = int(plate.get("hp"))
	var label: Label = (board.call("_tray", 0) as Node).get_node("Count0") as Label
	# before: what the same three moments looked like (the toast, a bar that only shrinks, a number that only changes)
	battle.call("_reject", "You need 2 more energy")
	plate.call("set_hp", hp - 4, false)
	label.text = "x2"
	await _wait(0.2)
	await _shot("feel_before")
	plate.call("set_hp", hp, false)
	await _wait(2.6)
	# after
	battle.call("_try_play", uid)
	plate.call("set_hp", hp - 4, true)
	label.text = "x1"
	board.call("_pop_count", label, Color("d9a441"))
	label.text = "x2"
	await _wait(0.07)
	await _shot("feel_after_1_hit")
	await _wait(0.45)
	await _shot("feel_after_2_draining")
	await _wait(1.0)
	await _shot("feel_after_3_settled")
