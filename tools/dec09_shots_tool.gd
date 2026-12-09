extends RefCounted
## Dec 9 (shots): Caught Unprepared with its new first line ("The enemies are caught off guard.") on the "Before the fight" card of
## each zone's gatekeeper, as the rule badge in the battle, with the badge's tooltip, and the Primm-on-alert notice beside it.
## JPGs in docs/overnight_shots/dec09/. Saving is off and the launcher runs under the save guard. Loaded by tools/dec09_shots.gd.

const OUT: String = "res://docs/overnight_shots/dec09/"

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.REFUSEMANCER)
	Session.set_flag(&"trial_cleared")
	Session.toasts.visible = false
	await _briefs()
	await _alert()
	await _battle()
	print("dec09_shots: done")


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
	for zone_id: String in ["refusemancer", "gourmand", "necrocrat", "beefcake"]:
		var back: ColorRect = _backdrop()
		var context: BattleContext = Session.make_npc_challenge_battle(zone_id)
		var brief: RulesBrief = RulesBrief.open(back, context.rule_badges, "Before the fight: %s" % context.enemy_name, Callable(), false)
		await _settle(30)
		_save("a_before_the_fight_%s" % zone_id)
		if brief != null:
			brief.queue_free()
		back.queue_free()
		await _settle(4)


func _alert() -> void:
	var back: ColorRect = _backdrop()
	var story: StoryText = StoryText.shared()
	var screen: AnnouncementScreen = AnnouncementScreen.make(story.text("zone.primm_alert.title"), story.text("zone.primm_alert.body"), [story.text("zone.primm_alert.line")] as Array[String], Color("e06a5a"))
	screen.sting = "none"
	back.add_child(screen)
	await _settle(80)
	_save("a_primm_on_alert")
	back.queue_free()
	await _settle(4)


func _battle() -> void:
	Settings.battle_speed = 2
	var context: BattleContext = Session.make_npc_challenge_battle("refusemancer")
	Session.pending_battle = context
	var screen: BattleScreen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	root.add_child(screen)
	await _settle(30)
	if screen.boss_intro != null and is_instance_valid(screen.boss_intro) and not screen.boss_intro.is_done():
		screen.boss_intro.call("_finish")
	await _settle(360)
	_save("a_badge_in_the_battle")
	var found: Array[Node] = screen.find_children("Badge_Caught_Unprepared", "", true, false)
	print("dec09_shots: badge buttons in the battle = %d" % found.size())
	if not found.is_empty():
		var button: Control = found[0] as Control
		root.warp_mouse(button.get_global_rect().get_center())
		button.mouse_entered.emit()
		await _settle(40)
		_save("a_badge_tooltip")
		button.mouse_exited.emit()
	screen.queue_free()
	await _settle(4)


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec09_shots: %s.jpg" % name)
