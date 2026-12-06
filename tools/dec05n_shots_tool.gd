extends RefCounted
## Dec 5 night (Part B, shots): Batch 23 in the game - the sleeve picker with every sleeve unlocked, the Deck Station with a deck in
## the Path-ology sleeve, the three painted tokens as cards, the Gainlands' loading screen with its tip band, and the two boots'
## icons (a sheet at every size, and the Character page with both owned). JPGs in docs/overnight_shots/dec05n/. Nothing is saved
## (saving is off) and the launcher runs under the save guard. Loaded by tools/dec05n_shots.gd.

const OUT: String = "res://docs/overnight_shots/dec05n/"
const TOKEN_FIGHTS: Array[String] = ["Antechamber Sentry", "Squat Rack Sentinel"]
const TOKEN_IDS: Array[String] = ["TOK-BLASTDOOR", "TOK-SAFETYBAR", "TOK-GYMGOLEM"]
const BOOTS: Array[String] = ["tripwire_treads", "snapback_sneakers"]

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	var tag: String = "%dx%d" % [root.size.x, root.size.y]
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.REFUSEMANCER)
	Session.set_flag(&"tip_deck")
	Session.toasts.visible = false
	# DEC05N_SHOTS picks the parts (a comma list: b, d1, d4, d5); all of Part B by default
	var parts: PackedStringArray = OS.get_environment("DEC05N_SHOTS").split(",", false) if not OS.get_environment("DEC05N_SHOTS").is_empty() else PackedStringArray(["b"])
	if parts.has("b"):
		await _picker(tag)
		await _tokens(tag)
		await _loading(tag)
		await _icons(tag)
	if parts.has("d1"):
		await _bug_report(tag)
	if parts.has("d5"):
		await _backups(tag)
	print("dec05n_shots: done (%s)" % tag)


func _picker(tag: String) -> void:
	var screen: DeckbuilderScreen = DeckbuilderScreen.new()
	root.add_child(screen)
	for _frame: int in range(240):
		await tree.process_frame
		if _frame > 20 and not screen.is_building():
			break
	await _settle(20)
	_hide_tips(screen)
	var picker: SleevePicker = screen.open_sleeve_picker()
	await _settle(12)
	_save("b_picker_new_game_%s" % tag)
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
	_save("b_station_pathology_sleeve_%s" % tag)
	picker = screen.open_sleeve_picker()
	await _settle(12)
	(picker.tiles["pathology"] as Control).grab_focus()
	await _settle(6)
	_save("b_picker_all_unlocked_%s" % tag)
	(picker.tiles["shuffle_house_full"] as Control).grab_focus()
	picker._describe("shuffle_house_full")
	await _settle(6)
	_save("b_picker_full_art_chosen_%s" % tag)
	picker.close()
	screen.queue_free()
	await _settle(4)


## The three tokens as the cards a fight rule makes (name, stats and text from the rule, the painted picture).
func _tokens(tag: String) -> void:
	var page: ColorRect = _page(Color(0.07, 0.06, 0.1))
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 60)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.add_child(row)
	var seen: Dictionary = {}
	for fight: String in TOKEN_FIGHTS:
		for rule: EncounterModifiers.Rule in EncounterModifiers.rules(fight):
			for modifier: Modifier in rule.modifiers:
				var cards: Array[CardData] = []
				cards.append_array(modifier.tokens)
				if modifier.effect != null and modifier.effect.token != null:
					cards.append(modifier.effect.token)
				for token: CardData in cards:
					if token == null or seen.has(token.id) or not TOKEN_IDS.has(token.id):
						continue
					seen[token.id] = true
					var holder: Control = CardView.wrapped(token, 1.5)
					holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					row.add_child(holder)
	await _settle(30)
	_save("b_tokens_%s" % tag)
	print("dec05n_shots: tokens shown: %s" % ", ".join(seen.keys()))
	page.queue_free()
	await _settle(4)


func _loading(tag: String) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	var screen: LoadingScreen = LoadingScreen.make(Areas.GAINLANDS, "", rng)
	root.add_child(screen)
	await _settle(8)
	screen.set_progress(0.6)
	await tree.create_timer(0.6).timeout
	_save("b_loading_gainlands_%s" % tag)
	screen.queue_free()
	await _settle(4)


func _icons(tag: String) -> void:
	var page: ColorRect = _page(Color(0.13, 0.11, 0.16))
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 40)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.add_child(column)
	for id: String in BOOTS:
		var piece: EquipmentData = Session.content.equipment_piece(id)
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 36)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_child(row)
		for px: int in [256, 128, 96, 64, 48, 32, 24]:
			var picture: TextureRect = TextureRect.new()
			picture.texture = IconArt.equipment_texture(piece, float(px))
			picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			picture.custom_minimum_size = Vector2(px, px)
			picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(picture)
		var words: Label = UIKit.label("%s\n%s" % [piece.source_name if not piece.source_name.is_empty() else piece.id, piece.description], &"", 24, UIStyle.PARCHMENT)
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.custom_minimum_size = Vector2(520, 0)
		row.add_child(words)
	await _settle(20)
	_save("b_boot_icons_%s" % tag)
	page.queue_free()
	await _settle(4)
	# the Character page, both boots owned and the Treads worn
	Session.flags["armory_unlocked"] = true
	Session.profile.level = 12
	for id: String in BOOTS:
		Session.grant_equipment(Session.content.equipment_piece(id))
	Session.equip_item(Session.content.equipment_piece("tripwire_treads"))
	var screen: CharacterScreen = CharacterScreen.new()
	root.add_child(screen)
	await _settle(40)
	_hide_tips(screen)
	screen.open_equipment_page(EquipmentData.Slot.BOOTS)
	await tree.create_timer(1.2).timeout
	_save("b_character_boots_%s" % tag)
	screen.queue_free()
	await _settle(4)


## Part D1: the bug report form over the title screen, before and after "Save Report" (the report goes to a test folder).
func _bug_report(tag: String) -> void:
	FeedbackReport.base = "user://test_saves/shot_bug_reports"
	Session.new_game()
	var title: Node = (load("res://scenes/title.tscn") as PackedScene).instantiate()
	root.add_child(title)
	await tree.create_timer(2.0).timeout
	_save("d1_title_report_a_bug_%s" % tag)
	var form: FeedbackForm = FeedbackForm.open(title)
	await _settle(20)
	(form.find_child("Notes", true, false) as TextEdit).text = "The sign over Sable's shop is cut off at the top when the camera is low."
	await _settle(6)
	_save("d1_bug_report_form_%s" % tag)
	var zip: String = form.submit()
	await _settle(12)
	_save("d1_bug_report_saved_%s" % tag)
	print("dec05n_shots: the report: %s (%s)" % [zip.get_file(), ", ".join(FeedbackReport.entries(zip))])
	form.close()
	tree.paused = false
	title.queue_free()
	await _settle(4)
	FeedbackReport.base = ""


## Part D5: the load screen with "Restore from backup", the list of a slot's three backups, and the confirm box. The saves are
## written to a test folder.
func _backups(tag: String) -> void:
	var old_dir: String = SaveSlots.dir
	SaveSlots.dir = "user://test_saves/shot_backups/"
	Session.new_game()
	Session.ensure_game(Affinity.Type.GOURMAND)
	Session.set_flag(&"trial_cleared")
	var places: Array[String] = ["The Forgotten Cave", "Crosspath", "The Endless Buffet", "The Endless Buffet"]
	for step: int in range(4):
		Session.gold = 120 + step * 85
		Session.profile.level = 2 + step
		Session.playtime_seconds = 1500.0 + step * 1320.0
		Session.last_location = places[step]
		var data: Dictionary = Session.to_dict()
		data["meta"] = Session.slot_meta("Before the Buffet")
		(data["meta"] as Dictionary)["location"] = places[step]
		(data["meta"] as Dictionary)["saved_at"] = int(Time.get_unix_time_from_system()) - (3 - step) * 1500
		SaveSlots.write(2, data, null)
	var page: ColorRect = _page(Color(0.05, 0.04, 0.08))
	var screen: SaveSlotsScreen = SaveSlotsScreen.make(SaveSlotsScreen.Mode.LOAD, null)
	root.add_child(screen)
	await _settle(20)
	_save("d5_load_screen_restore_button_%s" % tag)
	screen._show_backups(2)
	await _settle(20)
	_save("d5_backups_list_%s" % tag)
	screen._on_restore(2, SaveSlots.backups(2)[1])
	await _settle(20)
	_save("d5_restore_confirm_%s" % tag)
	screen.queue_free()
	page.queue_free()
	for slot: int in range(0, SaveSlots.SLOT_COUNT + 1):
		SaveSlots.delete(slot)
	SaveSlots.dir = old_dir
	await _settle(4)


func _page(colour: Color) -> ColorRect:
	var page: ColorRect = ColorRect.new()
	page.color = colour
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(page)
	return page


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
	print("dec05n_shots: %s.jpg" % name)
