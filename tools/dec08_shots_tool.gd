extends RefCounted
## Dec 8 (shots): the Caught Unprepared badge on the "Before the fight" card (the Dump's and the Gainlands' gatekeepers), the
## Primm-on-alert notice, Bertram's shelf at the start and after the first freed zone (with its tip in the centre, then at its spot),
## and Crosspath with the quest arrows before and during a conversation. JPGs in docs/overnight_shots/dec08/. Saving is off and the
## launcher runs under the save guard. Loaded by tools/dec08_shots.gd; DEC08_SHOTS picks parts (a, c, d, town).

const OUT: String = "res://docs/overnight_shots/dec08/"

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
	var parts: PackedStringArray = OS.get_environment("DEC08_SHOTS").split(",", false) if not OS.get_environment("DEC08_SHOTS").is_empty() else PackedStringArray(["a", "c", "d", "town"])
	if parts.has("a"):
		await _badges()
		await _alert()
	if parts.has("c") or parts.has("d"):
		await _bertram()
	if parts.has("town"):
		await _town()
	print("dec08_shots: done")


func _backdrop() -> ColorRect:
	var back: ColorRect = ColorRect.new()
	back.color = Color(0.09, 0.08, 0.12)
	back.size = Vector2(root.size)
	root.add_child(back)
	return back


func _badges() -> void:
	for zone_id: String in ["refusemancer", "beefcake"]:
		var back: ColorRect = _backdrop()
		var context: BattleContext = Session.make_npc_challenge_battle(zone_id)
		var brief: RulesBrief = RulesBrief.open(back, context.rule_badges, "Before the fight: %s" % context.enemy_name, Callable(), false)
		await _settle(30)
		_save("a_caught_unprepared_%s" % zone_id)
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


func _bertram() -> void:
	Session.flags.erase("tip_equipment_vendor")
	Settings.tips_centre_first = true
	var screen: EquipmentVendorScreen = EquipmentVendorScreen.new()
	root.add_child(screen)
	await _settle(40)
	_save("c_tip_in_the_centre")
	for node: Node in screen.find_children("*", "PanelContainer", true, false):
		if node is TipPanel:
			(node as TipPanel).settle()
	await _settle(50)
	_save("c_tip_at_its_usual_spot")
	for node: Node in screen.find_children("*", "PanelContainer", true, false):
		if node is TipPanel:
			(node as TipPanel).dismiss()
	await _settle(20)
	_save("d_bertram_at_the_start")
	screen.queue_free()
	await _settle(4)
	Session.flags[str(ZoneCompletion.flag_name("refusemancer"))] = true
	screen = EquipmentVendorScreen.new()
	root.add_child(screen)
	await _settle(40)
	_save("d_bertram_after_the_first_zone")
	screen.queue_free()
	Session.flags.erase(str(ZoneCompletion.flag_name("refusemancer")))
	await _settle(4)


func _town() -> void:
	Session.offer_auto_quests()
	var town: TownScene = (load("res://scenes/town.tscn") as PackedScene).instantiate() as TownScene
	root.add_child(town)
	tree.current_scene = town
	await _settle(240)
	Session.toasts.visible = false
	_save("c_arrows_before_a_conversation")
	town.dialogue.start("Elder Maren", DungeonCatalog.text_lines("quest.side_s_town.offer"))
	await _settle(40)
	_save("c_arrows_hidden_during_a_conversation")
	print("dec08_shots: hushed during dialogue = %s" % str(town.quest_markers.hushed))
	town.dialogue.visible = false
	town.dialogue.active = false
	await _settle(20)
	print("dec08_shots: hushed after dialogue = %s" % str(town.quest_markers.hushed))
	_save("c_arrows_back_after_it")
	town.queue_free()
	await _settle(4)


func _settle(frames: int) -> void:
	for _frame: int in range(frames):
		await tree.process_frame


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec08_shots: %s.jpg" % name)
