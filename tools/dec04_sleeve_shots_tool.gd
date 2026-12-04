extends RefCounted
## Dec 4 (Part A, shots): the grown sleeve picker (a fresh game with most sleeves locked, a locked Full Art sleeve, and every sleeve
## unlocked), and the Deck Station's Sleeve button on a deck that wears the Path-ology sleeve. JPGs in docs/overnight_shots/dec04/.
## Nothing is saved (saving is off) and the launcher runs under the save guard. Loaded by tools/dec04_sleeve_shots.gd.

const OUT: String = "res://docs/overnight_shots/dec04/"

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	var tag: String = "%dx%d" % [root.size.x, root.size.y]
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.NECROCRAT)
	Session.set_flag(&"tip_deck")
	Session.flags[str(ZoneCompletion.flag_name(GainlandsZone.ID))] = true
	Session.sync_sleeves(false)
	var screen: DeckbuilderScreen = DeckbuilderScreen.new()
	root.add_child(screen)
	for _frame: int in range(240):
		await tree.process_frame
		if _frame > 20 and not screen.is_building():
			break
	await _settle(20)
	_hide_tips(screen)
	Session.toasts.visible = false
	await _settle(6)
	var picker: SleevePicker = screen.open_sleeve_picker()
	await _settle(12)
	_save("a_picker_new_game_%s" % tag)
	(picker.tiles["primm_full"] as Control).grab_focus()
	picker._describe("primm_full")
	await _settle(6)
	_save("a_picker_locked_full_art_%s" % tag)
	picker.close()
	await _settle(6)
	for id: String in Sleeves.unlockable():
		for flag_name: String in Sleeves.unlock_flags(id):
			Session.flags[flag_name] = true
	Session.sync_sleeves(false)
	Session.set_deck_sleeve(0, "pathology")
	screen._refresh_deck_bar()
	screen._refresh_rack()
	await _settle(10)
	_save("a_station_pathology_sleeve_%s" % tag)
	picker = screen.open_sleeve_picker()
	await _settle(12)
	(picker.tiles["pathology"] as Control).grab_focus()
	await _settle(6)
	_save("a_picker_all_unlocked_%s" % tag)
	picker.close()
	print("dec04_sleeve_shots: done (%s)" % tag)


func _settle(frames: int) -> void:
	for _frame: int in range(frames):
		await tree.process_frame


func _hide_tips(screen: Node) -> void:
	for node: Node in screen.find_children("*", "Control", true, false):
		var script: Script = node.get_script() as Script
		if script != null and script.get_global_name() == &"TipPanel":
			(node as Control).visible = false


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec04_sleeve_shots: %s.jpg" % name)
