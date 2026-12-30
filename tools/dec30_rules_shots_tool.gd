extends RefCounted
## Dec 30 (Part D shots): "Rules of this fight" in Compostella's, Primm's, a Warden's trial's and Mortimer's fight. For each: the
## list at rest, the zone's line hovered, "+N more" open and scrolled to its last line, and the banner of a rule that fires (the
## tool ends turns until one shows). Prints what the list shows, folds and hides, and checks the fold rules as it goes.
## JPGs in docs/critic/after/. Saving is off and the launcher runs under the save guard. Loaded by tools/dec30_rules_shots.gd.

const OUT: String = "res://docs/critic/after/"
const ZONES: Array[String] = ["beefcake", "gourmand", "necrocrat", "refusemancer"]

var root: Window
var tree: SceneTree
var tag: String = ""
var failures: int = 0


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.toasts.visible = false
	var size: String = OS.get_environment("RULES_SIZE")
	tag = "" if size.is_empty() or size == "1920x1080" else "_%s" % size.get_slice("x", 1)
	if not OS.get_environment("RULES_TEXT").is_empty():
		Settings.text_tooltips = int(OS.get_environment("RULES_TEXT"))
		tag += "_text%d" % Settings.text_tooltips
	var wanted: PackedStringArray = OS.get_environment("RULES_FIGHTS").split(",", false)
	for fight: String in ["compostella", "primm", "trial", "mortimer"]:
		if wanted.is_empty() or wanted.has(fight):
			await _fight(fight)
	print("dec30_rules: done, %d failure(s)" % failures)


func _fresh(last: String) -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.set_flag(&"trial_cleared")
	Session.profile.intro_dungeon_cleared = true
	for zone_id: String in ZONES:
		if zone_id != last:
			Session.flags[str(ZoneCompletion.flag_name(zone_id))] = true
	Session.profile.level = 20
	Session.toasts.visible = false


func _settle(frames: int) -> void:
	for i: int in frames:
		await tree.process_frame


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	var asked: PackedStringArray = OS.get_environment("RULES_SIZE").split("x", false)
	if asked.size() == 2 and int(asked[0]) < image.get_width():
		image.resize(int(asked[0]), int(asked[1]), Image.INTERPOLATE_LANCZOS)  # what a player at this window size sees
	image.save_jpg("%sd_rules_%s%s.jpg" % [OUT, name, tag], 0.9)
	print("dec30_rules: d_rules_%s%s.jpg (%dx%d)" % [name, tag, image.get_width(), image.get_height()])


func _check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		print("dec30_rules: FAIL %s" % what)


func _context(fight: String) -> BattleContext:
	match fight:
		"compostella", "mortimer":
			var key: String = "refusemancer" if fight == "compostella" else "necrocrat"
			_fresh(key)
			Session.zone_run = ZoneRun.enter(key, Session.profile, Session.deck)
			Session.dungeon_key = key
			Session.dungeon_map = MainDungeons.build_map(key)
			Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
			Session.main_dungeon_active = true
			if fight == "mortimer":
				# a busy run: what a player carries into a boss room (boons, a curse)
				for index: int in range(3):
					Session.run.add_dungeon_source(DungeonBuilder.boon_from("Boon %d|max_hp=1" % index))
				Session.run.add_dungeon_source(DungeonBuilder.boon_from("Curse 0|max_hp=-1"))
			return Session.make_dungeon_battle(Session.dungeon_map.boss())
		"primm":
			_fresh("")
			for zone_id: String in CastleAllies.ZONES:
				Session.complete_zone(zone_id)
			Session.begin_zone_visit(CapitalZone.ID)
			Session.dungeon_key = CapitalZone.ID
			Session.dungeon_map = MainDungeons.build_map(CapitalZone.ID)
			Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
			Session.main_dungeon_active = true
			Session.boss_phase = 0
			for number: int in [2, 8, 11, 14]:
				CastleAllies.win_room(Session.run, Session.flags, "final", number)
			for index: int in range(6):
				Session.run.add_dungeon_source(DungeonBuilder.boon_from("Boon %d|max_hp=1" % index))
			for index: int in range(3):
				Session.run.add_dungeon_source(DungeonBuilder.boon_from("Curse %d|max_hp=-1" % index))
			return Session.make_dungeon_battle(Session.dungeon_map.boss())
		_:
			_fresh("")
			return Session.make_vault_battle(int(Affinity.Type.BEEFCAKE))


func _fight(fight: String) -> void:
	Settings.battle_speed = 0
	var context: BattleContext = _context(fight)
	if context == null:
		_check(false, "%s: no battle" % fight)
		return
	Session.pending_battle = context
	var screen: BattleScreen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	root.add_child(screen)
	await _settle(30)
	if screen.boss_intro != null and is_instance_valid(screen.boss_intro) and not screen.boss_intro.is_done():
		screen.boss_intro.call("_finish")
	for _i: int in range(60):
		if screen.mode == BattleScreen.Mode.MAIN:
			break
		if screen.mode == BattleScreen.Mode.MULLIGAN and not screen.busy and screen._mulligan_panel != null:
			screen._mulligan_choice(true)
		await _settle(30)
	await _settle(90)
	var row: RuleIconRow = screen.hud.rule_row
	if row == null or not is_instance_valid(row):
		_check(false, "%s: no rules list" % fight)
		screen.queue_free()
		return
	print("dec30_rules: %s vs %s | shown %s | zone %s | more %s | run %d | font %d px | list ends at y %d" % [fight, context.enemy_name, str(RuleIconRow._names(row.shown_badges())), str(RuleIconRow._names(row.zone_badges())), str(RuleIconRow._names(row.more_badges())), row.run_badges().size(), row.line_font(), int(row.get_global_rect().end.y)])
	_check(row.shown_badges().size() <= RuleIconRow.MAX_LINES, "%s: more than three lines" % fight)
	_check(row.position.y + row.custom_minimum_size.y <= BattleHud.RULES_BOTTOM + 0.5, "%s: the list reaches under y %d" % [fight, int(BattleHud.RULES_BOTTOM)])
	_check(row.line_font() >= Settings.tooltip_font(20), "%s: words smaller than a tooltip's" % fight)
	_save("%s_list" % fight)
	var zone_line: Button = row.find_child("ZoneEffects", true, false) as Button
	if zone_line != null:
		root.warp_mouse(zone_line.get_global_rect().get_center())
		zone_line.mouse_entered.emit()
		await _settle(30)
		_check(row.zone_effects_open(), "%s: the zone line did not open" % fight)
		_save("%s_zone_line_hover" % fight)
		zone_line.mouse_exited.emit()
		await _settle(6)
	var more: Button = row.find_child("MoreRules", true, false) as Button
	if more != null:
		root.warp_mouse(more.get_global_rect().get_center())
		row.press_more()
		await _settle(20)
		row.scroll_full_list_to_end()
		await _settle(20)
		var rows: Control = row.find_child("RulesRows", true, false) as Control
		var scroll: ScrollContainer = row.find_child("RulesScroll", true, false) as ScrollContainer
		if rows != null and scroll != null and rows.get_child_count() > 0:
			var last: Rect2 = (rows.get_child(rows.get_child_count() - 1) as Control).get_global_rect()
			var view: Rect2 = scroll.get_global_rect()
			var screen_tall: float = float(root.get_visible_rect().size.y)
			_check(last.position.y >= view.position.y - 1.0 and last.end.y <= view.end.y + 1.0, "%s: the last line is not inside the list's view" % fight)
			_check(view.end.y <= screen_tall + 0.5, "%s: the full list ends below the screen (%d > %d)" % [fight, int(view.end.y), int(screen_tall)])
			print("dec30_rules: %s full list: %d rules, last line y %d..%d, view ends %d" % [fight, rows.get_child_count(), int(last.position.y), int(last.end.y), int(view.end.y)])
		else:
			_check(false, "%s: no full list" % fight)
		_save("%s_more_open_last_line" % fight)
		row.press_more()
		await _settle(6)
	# end turns until a rule fires, and take its banner
	var seen: bool = false
	for turn: int in range(7):
		if screen.game == null or screen.game.is_over():
			break
		for _wait: int in range(240):
			if screen.rule_banner != null and screen.rule_banner.is_showing() and not seen:
				await _settle(18)
				_check(screen.rule_banner.panel_rect().position.y < 0.25 * float(root.get_visible_rect().size.y), "%s: the banner is not near the top" % fight)
				_save("%s_rule_banner" % fight)
				print("dec30_rules: %s banner '%s' on turn %d" % [fight, screen.rule_banner.current_title(), screen.game.turn])
				seen = true
			if screen.script_banner != null and screen.script_banner.is_waiting():
				screen.script_banner.close()
			if screen.mode == BattleScreen.Mode.MAIN and not screen.busy and screen.game.awaiting_player() == 0:
				break
			await _settle(6)
		if seen:
			break
		screen._on_end_turn()
		await _settle(40)
	if screen.rule_banner != null:
		print("dec30_rules: %s banners shown: %s" % [fight, str(screen.rule_banner.shown)])
	screen.queue_free()
	Session.main_dungeon_active = false
	Session.run = null
	await _settle(8)
