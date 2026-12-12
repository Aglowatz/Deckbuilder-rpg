extends RefCounted
## Dec 12 (shots): High Alert on the "Before the fight" card of the last zone's gatekeeper (each zone as the last one) and of a
## main-dungeon fight, as the rule badge in the battle with its tooltip, and Plume's second broadcast; Grandmaster Flex beside the
## hero in the House of Gains boss fight with gear on. JPGs in docs/overnight_shots/dec12/. Saving is off and the launcher runs under
## the save guard. Loaded by tools/dec12_shots.gd.

const OUT: String = "res://docs/overnight_shots/dec12/"
const ZONES: Array[String] = ["beefcake", "necrocrat", "gourmand", "refusemancer"]

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.toasts.visible = false
	var parts: PackedStringArray = OS.get_environment("DEC12_SHOTS").split(",", false) if not OS.get_environment("DEC12_SHOTS").is_empty() else PackedStringArray(["briefs", "notice", "battle", "flex"])
	if parts.has("briefs"):
		await _briefs()
	if parts.has("notice"):
		await _notice()
	if parts.has("battle"):
		await _battle()
	if parts.has("flex"):
		await _flex()
	print("dec12_shots: done")


func _fresh(last: String) -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.set_flag(&"trial_cleared")
	Session.profile.intro_dungeon_cleared = true
	for zone_id: String in ZONES:
		if zone_id != last:
			Session.flags[str(ZoneCompletion.flag_name(zone_id))] = true
	Session.toasts.visible = false


func _settle(frames: int) -> void:
	for i: int in frames:
		await tree.process_frame


func _backdrop() -> ColorRect:
	var back: ColorRect = ColorRect.new()
	back.color = Color(0.09, 0.08, 0.12)
	back.size = Vector2(root.size)
	root.add_child(back)
	return back


func _briefs() -> void:
	for zone_id: String in ZONES:
		_fresh(zone_id)
		var back: ColorRect = _backdrop()
		var context: BattleContext = Session.make_npc_challenge_battle(zone_id)
		var brief: RulesBrief = RulesBrief.open(back, context.rule_badges, "Before the fight: %s" % context.enemy_name, Callable(), false)
		await _settle(30)
		_save("c_before_the_fight_%s" % zone_id)
		if brief != null:
			brief.queue_free()
		back.queue_free()
		await _settle(4)
	# a main-dungeon fight: the Rotheart's boss as the last zone
	_fresh("refusemancer")
	Session.zone_run = ZoneRun.enter("refusemancer", Session.profile, Session.deck)
	Session.dungeon_key = "refusemancer"
	Session.dungeon_map = MainDungeons.build_map("refusemancer")
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.main_dungeon_active = true
	var boss: BattleContext = Session.make_dungeon_battle(Session.dungeon_map.boss())
	var back2: ColorRect = _backdrop()
	var brief2: RulesBrief = RulesBrief.open(back2, boss.rule_badges, "Before the fight: %s" % boss.enemy_name, Callable(), false)
	await _settle(30)
	_save("c_before_the_fight_main_dungeon_boss")
	if brief2 != null:
		brief2.queue_free()
	back2.queue_free()
	Session.main_dungeon_active = false
	Session.zone_run = null
	Session.run = null
	await _settle(4)


func _notice() -> void:
	_fresh("refusemancer")
	var back: ColorRect = _backdrop()
	var story: StoryText = StoryText.shared()
	var screen: AnnouncementScreen = AnnouncementScreen.make(story.text("zone.high_alert.title"), story.text("zone.high_alert.body"), [story.text("zone.high_alert.line")] as Array[String], Color("e06a5a"))
	screen.sting = "none"
	back.add_child(screen)
	await _settle(80)
	_save("c_high_alert_notice")
	back.queue_free()
	await _settle(4)


func _battle() -> void:
	_fresh("refusemancer")
	Settings.battle_speed = 2
	var context: BattleContext = Session.make_npc_challenge_battle("refusemancer")
	Session.pending_battle = context
	var screen: BattleScreen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	root.add_child(screen)
	await _settle(30)
	if screen.boss_intro != null and is_instance_valid(screen.boss_intro) and not screen.boss_intro.is_done():
		screen.boss_intro.call("_finish")
	await _settle(360)
	_save("c_badge_in_the_battle")
	var found: Array[Node] = screen.find_children("Badge_High_Alert", "", true, false)
	print("dec12_shots: badge buttons in the battle = %d" % found.size())
	if not found.is_empty():
		var button: Control = found[0] as Control
		root.warp_mouse(button.get_global_rect().get_center())
		button.mouse_entered.emit()
		await _settle(40)
		_save("c_badge_tooltip")
		button.mouse_exited.emit()
	screen.queue_free()
	await _settle(4)


## Grandmaster Flex in the House of Gains boss fight, the hero wearing the Blade of Earned Reputation, the Protein Shaker Bandolier
## and the Side-Hustle Headband: 3/5, no Hustle.
func _flex() -> void:
	_fresh("beefcake")
	Session.flags.erase(str(ZoneCompletion.flag_name("necrocrat")))  # two zones free: no High Alert in this shot
	for flag_name: StringName in [&"armory_reported", &"armory_collected", &"armory_gear_equipped"]:
		Session.set_flag(flag_name)
	Session._open_the_armory(false)
	for id: String in ["earned_blade", "protein_bandolier", "hustle_headband"]:
		var piece: EquipmentData = Session.content.equipment_piece(id)
		if piece != null:
			Session.grant_equipment(piece)
			Session.equip_item(piece)
	Session.zone_run = ZoneRun.enter("beefcake", Session.profile, Session.deck)
	Session.dungeon_key = "beefcake"
	Session.dungeon_map = MainDungeons.build_map("beefcake")
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.run.dungeon_sources.append(HouseOfGainsDungeon.heartlift_boon())
	Session.main_dungeon_active = true
	Settings.battle_speed = 2
	var context: BattleContext = Session.make_dungeon_battle(Session.dungeon_map.boss())
	Session.pending_battle = context
	var screen: BattleScreen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	root.add_child(screen)
	await _settle(30)
	if screen.boss_intro != null and is_instance_valid(screen.boss_intro) and not screen.boss_intro.is_done():
		screen.boss_intro.call("_finish")
	await _settle(420)
	var flex: CardInstance = null
	for unit: CardInstance in context.game.players[0].units():
		if unit.data.id == "T-15":
			flex = unit
	print("dec12_shots: Flex on the field = %s, %d/%d" % [str(flex != null), context.game.get_attack(flex) if flex != null else -1, context.game.get_defense(flex) if flex != null else -1])
	print("dec12_shots: the hero's gear gives a Beefcake unit %s" % str(Session.profile.gear_modifiers().stat_bonus(Affinity.Type.BEEFCAKE)))
	_save("a_flex_in_the_house_of_gains_with_gear")
	screen.queue_free()
	Session.main_dungeon_active = false
	await _settle(4)


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec12_shots: %s.jpg" % name)
