extends RefCounted
## Dec 31 (Part C): the battle-layout check. In three real fights (Mortimer Grimsby, whose board floods; Primm; a Refusemancer
## against Archdruid Compostella) it fills every row of both sides to its maximum (`BattleLayoutProbe.FULL`), at rest and with the
## enemy attacking, and FAILS when a card lies under the fixed interface (the turn and phase panel, To Combat, End Turn, the
## resource counters, the decks, the Refuse Piles, the plates, the rules list, the items, the battle log button) or off the screen,
## or when a card's tooltip covers To Combat, End Turn, the turn and phase panel or the player's hand. It also sweeps every row
## size from 1 to the maximum. Pictures and a report go to `_screenshots/battle_layout/<size>/`.
##   BL_FIGHTS=mortimer,primm,refuse picks fights.   BL_TAG=<name> names the output folder (default: the window's size).
##   BL_COPY=<prefix> also copies the main pictures to docs/critic/after/<prefix>_<fight>_<state>.jpg

const OUT_ROOT: String = "res://_screenshots/battle_layout/"
const ZONES: Array[String] = ["beefcake", "gourmand", "necrocrat", "refusemancer"]
const CRITIC: Dictionary = {"field": 6, "field_foe": 9, "infra": 6, "traps": 1, "hand": 5, "foe_hand": 4}

var tree: SceneTree
var root: Window
var out: String = ""
var failures: PackedStringArray = []
var lines: PackedStringArray = []


func run(scene_tree: SceneTree) -> bool:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.toasts.visible = false
	SceneManager.show_loading_screens = false
	Settings.tutorial_tips = false
	Settings.battle_speed = 2
	var tag: String = OS.get_environment("BL_TAG")
	if tag.is_empty():
		tag = "%dx%d" % [root.size.x, root.size.y]
	out = OUT_ROOT + tag + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var wanted: PackedStringArray = OS.get_environment("BL_FIGHTS").split(",", false)
	for fight: String in ["mortimer", "primm", "refuse"]:
		if wanted.is_empty() or wanted.has(fight):
			await _fight(fight)
	var report: FileAccess = FileAccess.open(out + "report.txt", FileAccess.WRITE)
	for line: String in lines:
		report.store_line(line)
	report.close()
	print("battle_layout: %d failure(s)" % failures.size())
	for index: int in range(mini(failures.size(), 40)):
		print("battle_layout: FAILED - %s" % failures[index])
	print("battle_layout: %s" % ("PASSED" if failures.is_empty() else "FAILED"))
	return failures.is_empty()


func _fail(what: String) -> void:
	failures.append(what)
	lines.append("FAILED: " + what)


func _frames(count: int) -> void:
	for i: int in count:
		Session.toasts.visible = false
		for layer: Node in root.find_children("*", "QuestNoticeLayer", true, false):
			(layer as CanvasLayer).visible = false
		await tree.process_frame


func _save(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_jpg(out + name + ".jpg", 0.88)
	var copy: String = OS.get_environment("BL_COPY")
	if not copy.is_empty() and not name.contains("tip_all"):
		image.save_jpg("res://docs/critic/after/%s_%s.jpg" % [copy, name], 0.88)
	lines.append("shot: %s.jpg (%dx%d)" % [name, image.get_width(), image.get_height()])


func _fresh(path: Affinity.Type, last: String) -> void:
	Session.new_game()
	Session.ensure_game(path)
	Session.set_flag(&"trial_cleared")
	Session.profile.intro_dungeon_cleared = true
	for zone_id: String in ZONES:
		if zone_id != last:
			Session.flags[str(ZoneCompletion.flag_name(zone_id))] = true
	Session.profile.level = 20
	Session.toasts.visible = false


func _context(fight: String) -> BattleContext:
	match fight:
		"mortimer", "refuse":
			var key: String = "refusemancer" if fight == "refuse" else "necrocrat"
			_fresh(Affinity.Type.REFUSEMANCER if fight == "refuse" else Affinity.Type.BEEFCAKE, key)
			Session.zone_run = ZoneRun.enter(key, Session.profile, Session.deck)
			Session.dungeon_key = key
			Session.dungeon_map = MainDungeons.build_map(key)
			Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
			Session.main_dungeon_active = true
			return Session.make_dungeon_battle(Session.dungeon_map.boss())
		_:
			_fresh(Affinity.Type.BEEFCAKE, "")
			for zone_id: String in CastleAllies.ZONES:
				Session.complete_zone(zone_id)
			Session.begin_zone_visit(CapitalZone.ID)
			Session.dungeon_key = CapitalZone.ID
			Session.dungeon_map = MainDungeons.build_map(CapitalZone.ID)
			Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
			Session.main_dungeon_active = true
			Session.boss_phase = 0
			return Session.make_dungeon_battle(Session.dungeon_map.boss())


func _fight(fight: String) -> void:
	var context: BattleContext = _context(fight)
	if context == null:
		_fail("%s: no battle" % fight)
		return
	Session.pending_battle = context
	var screen: BattleScreen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	root.add_child(screen)
	await _frames(30)
	if screen.boss_intro != null and is_instance_valid(screen.boss_intro) and not screen.boss_intro.is_done():
		screen.boss_intro.call("_finish")
	for _i: int in range(60):
		if screen.mode == BattleScreen.Mode.MAIN:
			break
		if screen.mode == BattleScreen.Mode.MULLIGAN and not screen.busy and screen._mulligan_panel != null:
			screen._mulligan_choice(true)
		await _frames(30)
	await _frames(60)
	lines.append("%s: vs %s, turn %d, mode %d" % [fight, context.enemy_name, screen.game.turn, screen.mode])
	# 1. The critic's table (nine enemy units), the full table at rest, the full table with the enemy attacking.
	var states: Array = [["critic", CRITIC], ["full", BattleLayoutProbe.FULL], ["full_attack", BattleLayoutProbe.FULL.merged({"attack": true, "exhaust": true})]]
	for state: Array in states:
		BattleLayoutProbe.stage(screen, state[1] as Dictionary)
		await _frames(12)
		var problems: PackedStringArray = BattleLayoutProbe.card_problems(screen)
		lines.append("%s %s: %d card(s), %d problem(s); unit scale %.2f, narrowest strip %.0f %% / %.0f %%" % [fight, state[0], BattleLayoutProbe.cards(screen).size(), problems.size(),
			BattleLayoutProbe.smallest_scale(screen, BattleBoard.Zone.FIELD), BattleLayoutProbe.narrowest_strip(screen, 0) * 100.0, BattleLayoutProbe.narrowest_strip(screen, 1) * 100.0])
		for problem: String in problems:
			_fail("%s %s: %s" % [fight, state[0], problem])
		await _save("%s_%s" % [fight, state[0]])
	# 2. Every row size from 1 to the maximum.
	for count: int in range(1, int(BattleLayoutProbe.FULL["infra"]) + 1):
		BattleLayoutProbe.stage(screen, {"field": mini(count, int(BattleLayoutProbe.FULL["field"])), "infra": count, "traps": mini(count, 4), "hand": mini(count, 12), "foe_hand": mini(count, 12), "tokens": mini(count, 4), "attack": count % 2 == 0})
		await _frames(3)
		for problem: String in BattleLayoutProbe.card_problems(screen):
			_fail("%s with %d a row: %s" % [fight, count, problem])
	# 3. Tooltips: every card of the critic's table and of the full table, hovered in turn.
	for state: Array in [["critic", CRITIC], ["full", BattleLayoutProbe.FULL]]:
		BattleLayoutProbe.stage(screen, state[1] as Dictionary)
		await _frames(12)
		var checked: int = 0
		var pictured: Dictionary = {}
		for entry: Dictionary in BattleLayoutProbe.cards(screen):
			if int(entry["zone"]) == BattleBoard.Zone.HAND:
				continue
			var view: CardView = screen.board.view_for(int(entry["uid"]))
			if view == null:
				continue
			root.warp_mouse((entry["rect"] as Rect2).get_center() * (Vector2(root.size) / Vector2(1920, 1080)))
			view.mouse_entered.emit()
			await _frames(14 if screen.board.row_is_crowded(int(entry["owner"])) and int(entry["zone"]) == BattleBoard.Zone.FIELD else 4)
			checked += 1
			var problems: PackedStringArray = BattleLayoutProbe.tip_problems(screen, int(entry["uid"]))
			for problem: String in problems:
				_fail("%s %s: %s" % [fight, state[0], problem])
			# pictures: the right-most unit of each side (the critic's case) and the first tooltip that fails
			var rect: Rect2 = entry["rect"] as Rect2
			var key: String = "%d_%d" % [int(entry["zone"]), int(entry["owner"])]
			var rightmost: bool = int(entry["zone"]) == BattleBoard.Zone.FIELD and _is_rightmost(screen, entry)
			if (rightmost and not pictured.has(key)) or (not problems.is_empty() and not pictured.has("fail")):
				pictured[key if rightmost else "fail"] = true
				await _save("%s_%s_tip_%s%s" % [fight, state[0], "enemy" if int(entry["owner"]) == 1 else "own", "" if rightmost else "_failing"])
			view.mouse_exited.emit()
			await _frames(2)
		lines.append("%s %s: %d tooltips checked" % [fight, state[0], checked])
	screen.queue_free()
	await _frames(10)


func _is_rightmost(screen: BattleScreen, entry: Dictionary) -> bool:
	for other: Dictionary in BattleLayoutProbe.cards(screen):
		if int(other["zone"]) == int(entry["zone"]) and int(other["owner"]) == int(entry["owner"]) and (other["rect"] as Rect2).position.x > (entry["rect"] as Rect2).position.x:
			return false
	return true
