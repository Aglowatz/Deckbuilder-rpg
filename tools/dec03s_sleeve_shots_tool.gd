extends RefCounted
## Dec 3 sleeves (Part A, shots): the Deck Station with its Sleeve button and two decks in different sleeves, the picker, a locked
## sleeve, the unlock notice and the draft deck's Sleeve button. Saves JPGs to docs/overnight_shots/dec03s/. Nothing is saved to
## disk (saving is off) and the launcher runs under the save guard. Loaded by tools/dec03s_sleeve_shots.gd.

const OUT: String = "res://docs/overnight_shots/dec03s/"

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	var tag: String = "%dx%d" % [root.size.x, root.size.y]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.set_flag(&"tip_deck")
	# two zones freed: two leader sleeves are open, four sleeves are still locked
	Session.flags[str(ZoneCompletion.flag_name(GainlandsZone.ID))] = true
	Session.flags[str(ZoneCompletion.flag_name(BuffetZone.ID))] = true
	Session.sync_sleeves(false)
	var second: int = Session.deck_box.create("Kitchen Sink", DeckBox.ids_of(Session.deck), DeckSlots.SLOT_COUNT)
	Session.set_deck_sleeve(0, "flex")
	Session.set_deck_sleeve(second, "dex")
	var screen: DeckbuilderScreen = DeckbuilderScreen.new()
	root.add_child(screen)
	for _frame: int in range(240):
		await tree.process_frame
		if _frame > 20 and not screen.is_building():
			break
	await _settle(20)
	_hide_tips(screen)
	Session.toasts.visible = false  # the new game's feat notices would lie across the racks
	await _settle(6)
	_save("a_station_sleeve_button_%s" % tag)
	var picker: SleevePicker = screen.open_sleeve_picker()
	await _settle(12)
	(picker.tiles["flex"] as Control).grab_focus()
	await _settle(6)
	_save("a_picker_%s" % tag)
	(picker.tiles["agnes"] as Control).grab_focus()
	picker._describe("agnes")
	await _settle(6)
	_save("a_picker_locked_sleeve_%s" % tag)
	picker.close()
	await _settle(6)
	# the unlock notice: the third zone is freed while the station is open
	for old: Node in Session.toasts.get_node("ToastColumn").get_children():
		if old is CanvasItem:
			(old as CanvasItem).modulate.a = 0.0  # the new game's feat notices: hidden, never freed (the layer still counts them)
	await _settle(4)
	Session.toasts.visible = true
	Session.flags[str(ZoneCompletion.flag_name(DnaZone.ID))] = true
	Session.sync_sleeves(true)
	await tree.create_timer(1.0).timeout  # the notice fades in over a quarter of a second (frames are not time here)
	_save("a_unlock_notice_%s" % tag)
	screen.queue_free()
	Session.toasts.visible = false
	await _settle(10)
	# the draft deck's Sleeve button
	Session.gold = 1000
	Session.flags[DraftChallenges.ARENA_FLAG] = true
	if Session.start_draft(DraftArena.CLASSIC_ID, [int(Affinity.Type.BEEFCAKE)] as Array[int]):
		var pool: Array[CardData] = Session.deck.cards
		for index: int in range(mini(20, pool.size())):
			if not pool[index].is_infrastructure():
				Session.draft.cards.append(pool[index].id)
		Session.draft.phase = DraftState.PHASE_DECK
		DraftEngine.auto_deck(Session.content, Session.draft)
		var draft_screen: DraftScreen = DraftScreen.new()
		root.add_child(draft_screen)
		await _settle(40)
		_save("a_draft_deck_sleeve_button_%s" % tag)
		var draft_picker: SleevePicker = draft_screen.open_sleeve_picker()
		await _settle(12)
		_save("a_draft_picker_%s" % tag)
		draft_picker.close()
		draft_screen.queue_free()
	Session.draft = null
	print("dec03s_sleeve_shots: done (%s)" % tag)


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
	print("dec03s_sleeve_shots: %s.jpg" % name)
