extends RefCounted
## Dec 16 (shots): Primm's fight as the owner fought it (Compostella won over, the Stolen Seasoning, the Crown of Mild Hubris and the
## Curve-Topper Boots on) with a unit hovered, so its text names every source of its bonus; Elowen's silent beat at the castle gate;
## Agnes Overdue speaking as a ghost. JPGs in docs/overnight_shots/dec16/. Saving is off and the launcher runs under the save guard.

const OUT: String = "res://docs/overnight_shots/dec16/"

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.toasts.visible = false
	var parts: PackedStringArray = OS.get_environment("DEC16_SHOTS").split(",", false) if not OS.get_environment("DEC16_SHOTS").is_empty() else PackedStringArray(["primm", "elowen", "agnes"])
	if parts.has("elowen"):
		await _elowen()
	if parts.has("agnes"):
		await _agnes()
	if parts.has("primm"):
		await _primm()
	print("dec16_shots: done")


func _settle(frames: int) -> void:
	for i: int in frames:
		await tree.process_frame


func _backdrop() -> ColorRect:
	var back: ColorRect = ColorRect.new()
	back.color = Color(0.09, 0.08, 0.12)
	back.size = Vector2(root.size)
	root.add_child(back)
	return back


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec16_shots: %s.jpg (%dx%d)" % [name, image.get_width(), image.get_height()])


func _fresh() -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.REFUSEMANCER)
	Session.profile.intro_dungeon_cleared = true
	Session.toasts.visible = false


## The castle gate: the scene over its painted still, at Elowen's head shake, the owner's narration and Tessar's closing thought.
func _elowen() -> void:
	_fresh()
	var back: ColorRect = _backdrop()
	var dialogue: DialogueBox = DialogueBox.new()
	back.add_child(dialogue)
	await _settle(10)
	var done: Array[bool] = [false]
	StoryScenePlayer.play(dialogue, "pc_capture", func() -> void: done[0] = true)
	var names: Dictionary = {"Elowen catches your eye": "c_elowen_shakes_her_head", "You duck behind a statue": "c_elowen_taken_inside", "She shook her head": "c_tessar_closing_thought"}
	for _step: int in range(40):
		if done[0]:
			break
		await _settle(30)
		dialogue.press()  # the whole line
		await _settle(20)
		var line: String = str(dialogue._text.text)
		for key: String in names.keys():
			if line.contains(key):
				_save(str(names[key]))
		dialogue.press()
	print("dec16_shots: the capture scene %s" % ("ended" if done[0] else "did NOT end"))
	back.queue_free()
	await _settle(6)


func _agnes() -> void:
	_fresh()
	var back: ColorRect = _backdrop()
	back.color = Color(0.2, 0.19, 0.24)
	var dialogue: DialogueBox = DialogueBox.new()
	back.add_child(dialogue)
	await _settle(10)
	var lines: Array[String] = ZoneStoryText.for_zone("necrocrat").get_lines("freed_npc.agnes")
	dialogue.start("Agnes Overdue", [str(lines[0])] as Array[String], "NPC-AGNES")
	await _settle(50)
	dialogue.press()
	await _settle(40)
	print("dec16_shots: Agnes's portrait is a ghost = %s, alpha %.2f" % [str(dialogue._portrait.ghost), dialogue._portrait._image.self_modulate.a])
	_save("d_agnes_overdue_ghost_portrait")
	dialogue.close_now()
	await _settle(20)
	# beside her: a living speaker, for comparison
	dialogue.start("Old Hob", ["Checked my book. You're not in it, not for a good long while. Heh."] as Array[String], "NPC-HOB")
	await _settle(50)
	dialogue.press()
	await _settle(40)
	_save("d_old_hob_living_portrait_for_comparison")
	back.queue_free()
	await _settle(6)


## Primm's first phase with Compostella at the hero's side, the Stolen Seasoning, and the owner's two attack pieces of equipment.
func _primm() -> void:
	_fresh()
	Settings.battle_speed = 2
	for flag_name: StringName in [&"armory_reported", &"armory_collected", &"armory_gear_equipped"]:
		Session.set_flag(flag_name)
	Session._open_the_armory(false)
	for id: String in ["hubris_crown", "curve_topper_boots"]:
		var piece: EquipmentData = Session.content.equipment_piece(id)
		Session.grant_equipment(piece)
		Session.equip_item(piece)
	for zone_id: String in CastleAllies.ZONES:
		Session.complete_zone(zone_id)
	Session.begin_zone_visit(CapitalZone.ID)
	Session.dungeon_key = CapitalZone.ID
	Session.dungeon_map = MainDungeons.build_map(CapitalZone.ID)
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.main_dungeon_active = true
	Session.boss_phase = 0
	Session.boss_phase_pending = false
	Session.boss_boons_given = false
	CastleAllies.win_room(Session.run, Session.flags, "final", 14)
	var spoils: DungeonEvent = MainDungeons.def(PrimmsCastleDungeon.ZONE_ID).event(CastleAllies.SPOILS_EVENT)
	Session.resolve_dungeon_event(spoils, 1)
	var context: BattleContext = Session.make_dungeon_battle(Session.dungeon_map.boss())
	Session.pending_battle = context
	var screen: BattleScreen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	root.add_child(screen)
	await _settle(30)
	if screen.boss_intro != null and is_instance_valid(screen.boss_intro) and not screen.boss_intro.is_done():
		screen.boss_intro.call("_finish")
	await _settle(200)
	for _i: int in range(40):
		if screen.mode == BattleScreen.Mode.MAIN:
			break
		if screen.mode == BattleScreen.Mode.MULLIGAN and screen._mulligan_panel != null:
			screen._mulligan_choice(true)
		await _settle(45)
	# a plain 2/2 of the hero's on the field
	var data: CardData = Session.content.card("R-01")
	var unit: CardInstance = screen.game.create_instance(data, 0)
	screen.game.players[0].field.append(unit)
	screen.board.sync_state(false)
	await _settle(60)
	_save("b_primm_fight_with_the_owners_equipment")
	var sources: PackedStringArray = []
	for pair: Array in StatusInfo.stat_sources(screen.game, unit):
		sources.append(str(pair[1]))
	print("dec16_shots: %s attacks for %d (printed %d); %s" % [data.display_name, screen.game.get_attack(unit), data.attack, " | ".join(sources)])
	if screen.board.views.has(unit.uid):
		var view: CardView = screen.board.views[unit.uid] as CardView
		root.warp_mouse(view.get_global_rect().get_center())
		screen._on_card_hovered(view)
		await _settle(60)
		_save("b_primm_buff_breakdown_on_hover")
		screen._on_card_unhovered(view)
	else:
		print("dec16_shots: the unit has no view on the board")
	screen.queue_free()
	await _settle(4)
