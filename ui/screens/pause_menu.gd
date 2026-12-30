class_name PauseMenu
extends CanvasLayer
## Escape-key pause overlay: resume, settings, back to title, quit.

var _root: Control
var _menu: PanelContainer
var _settings: SettingsPanel
var _slots: SaveSlotsScreen
## The game as it looked when the menu opened (the save slot thumbnail).
var _snapshot: Image


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_root = UIKit.layer_host(self)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	UiScale.fit(_root)
	GlassTheme.apply(_root)  # Fable Nov 20 day (Part 2): the stained-glass look for the menu and every page it opens
	var dim: Control = UiSkin.menu_backdrop(Color(0.02, 0.01, 0.04, 0.72))
	_root.add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	UIKit.full_rect(center)
	_root.add_child(center)
	_menu = UIKit.panel()
	_menu.custom_minimum_size = Vector2(480, 0)
	center.add_child(_menu)
	_build_menu()
	# Controller support (Oct 26): the menu takes the pad's focus while it is open
	PadFocus.register(_root)


func _build_menu() -> void:
	for child: Node in _menu.get_children():
		child.queue_free()
	var column: VBoxContainer = UIKit.vbox(12)
	_menu.add_child(column)
	var glass: bool = GlassTheme.available()
	if glass:
		# the strip of Path panes along the top of the page, then the rose window of the four Paths
		column.add_child(GlassTheme.strip())
		var rose: TextureRect = GlassTheme.rose(150.0)
		rose.name = "Emblem"
		rose.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		column.add_child(rose)
	var emblem: Texture2D = KeyArt.texture("LOGO-EMBLEM") if not glass else null
	if emblem != null:
		# The small logo (the four Paths meeting at the crossroads stone) tops the pause menu.
		var badge: TextureRect = TextureRect.new()
		badge.name = "Emblem"
		badge.texture = emblem
		badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge.custom_minimum_size = Vector2(112, 112)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(badge)
	if glass:
		column.add_child(GlassTheme.title("Paused", 36))
		var where: String = Areas.banner_name(SceneManager.current_area) if not str(SceneManager.current_area).is_empty() else ""
		if not where.is_empty():
			# the first line says where you are (a lighter tint of the page, never grey)
			var place: Label = UIKit.label(where, &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
			place.name = "WhereLabel"
			place.add_theme_font_override("font", UIStyle.font_italic())
			column.add_child(place)
	else:
		column.add_child(UIKit.label("Paused", &"HeadingLabel", 38, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	column.add_child(UIKit.spacer(4))
	var resume: FancyButton = FancyButton.make("Resume", &"PrimaryButton", Vector2(0, 54))
	resume.pressed.connect(toggle)
	column.add_child(resume)
	# Dec 9 night (Part B1): in a duel the menu offers Concede (it asks first; it counts exactly like losing the fight)
	if _battle() != null and _battle().can_concede():
		var concede: FancyButton = FancyButton.make("Concede", &"DangerButton", Vector2(0, 54))
		concede.name = "ConcedeButton"
		concede.pressed.connect(_ask_concede)
		column.add_child(concede)
	if Session.has_profile():
		var save: FancyButton = FancyButton.make("Save Game", &"", Vector2(0, 54))
		save.name = "SaveButton"
		IconArt.button_icon(save, "ICON-UI-SAVE", 40.0)
		save.disabled = not Session.can_save_now()
		save.tooltip_text = "You can save anywhere except in a battle or a dungeon." if save.disabled else ""
		save.pressed.connect(func() -> void: _show_slots(SaveSlotsScreen.Mode.SAVE))
		column.add_child(save)
	var load_button: FancyButton = FancyButton.make("Load Game", &"", Vector2(0, 54))
	load_button.name = "LoadButton"
	IconArt.button_icon(load_button, "ICON-UI-LOAD", 40.0)
	load_button.pressed.connect(func() -> void: _show_slots(SaveSlotsScreen.Mode.LOAD))
	column.add_child(load_button)
	var settings: FancyButton = FancyButton.make("Settings", &"", Vector2(0, 54))
	IconArt.button_icon(settings, "ICON-UI-SETTINGS", 40.0)
	settings.pressed.connect(_show_settings)
	column.add_child(settings)
	# Overnight Oct 23, Part 5: keywords, resources, statuses, card types and rule icons in plain words.
	var glossary: FancyButton = FancyButton.make("Glossary", &"", Vector2(0, 54))
	glossary.name = "GlossaryButton"
	IconArt.button_icon(glossary, "ICON-UI-GLOSSARY", 40.0)  # art import Oct 31
	glossary.pressed.connect(_show_glossary)
	column.add_child(glossary)
	# Overnight Oct 28, Part 3: the feats (achievements) page.
	var feats_button: FancyButton = FancyButton.make("Feats", &"", Vector2(0, 54))
	feats_button.name = "FeatsButton"
	IconArt.button_icon(feats_button, "ICON-UI-FEATS", 40.0)  # art import Oct 31
	feats_button.pressed.connect(_show_feats)
	column.add_child(feats_button)
	# Overnight Nov 17 (critic 5 #9): the keyboard key only when no controller is plugged in
	var feedback: FancyButton = FancyButton.make("Report a Bug (F8)" if Input.get_connected_joypads().is_empty() else "Report a Bug", &"", Vector2(0, 54))
	feedback.name = "FeedbackButton"
	feedback.pressed.connect(SceneManager.open_feedback)
	column.add_child(feedback)
	var folder: FancyButton = FancyButton.make("Open bug report folder", &"", Vector2(0, 54))
	folder.name = "OpenFeedbackFolderButton"
	folder.pressed.connect(FeedbackReport.open_folder)
	column.add_child(folder)
	if glass:
		column.add_child(GlassTheme.divider())  # leaving the game stands apart from everything else
	var title: FancyButton = FancyButton.make("Quit to Title", &"", Vector2(0, 54))
	title.pressed.connect(_to_title)
	column.add_child(title)
	var quit: FancyButton = FancyButton.make("Quit Game", &"DangerButton", Vector2(0, 54))
	quit.name = "QuitGameButton"
	quit.pressed.connect(_ask_quit)
	column.add_child(quit)
	var version: Label = UIKit.label("The Wayward Path  v%s" % FeedbackReport.version(), &"MutedLabel", 18, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	version.name = "VersionLabel"
	column.add_child(version)
	UiInput.make_focusable(column)
	PadFocus.focus_soon(_root)


## The screen as it was just before the menu opened (null when it could not be read back). The bug report uses it.
func snapshot() -> Image:
	return _snapshot


func toggle() -> void:
	if not visible:
		_snapshot = Session.capture_thumbnail()
	visible = not visible
	get_tree().paused = visible
	if visible:
		GameLog.modal_opened("PauseMenu")
	else:
		GameLog.modal_closed("PauseMenu")
	if visible:
		Audio.sfx(&"ui_open")
		_build_menu()
		if _settings != null:
			_settings.queue_free()
			_settings = null
		_close_slots()
	else:
		Audio.sfx(&"ui_close")


## The save slot list over the pause menu (Save or Load).
func _show_slots(mode: SaveSlotsScreen.Mode) -> void:
	_close_slots()
	_slots = SaveSlotsScreen.make(mode, _snapshot)
	_slots.closed.connect(_close_slots)
	_slots.closed.connect(func() -> void: Audio.sfx(&"ui_back", -6.0), CONNECT_ONE_SHOT)  # Overnight Nov 9: it opens with its own sound
	_slots.loaded.connect(func() -> void:
		_close_slots()
		toggle()
		Session.resume_loaded_game())
	_root.add_child(_slots)


func _close_slots() -> void:
	if _slots != null:
		_slots.queue_free()
		_slots = null


func _show_settings() -> void:
	for child: Node in _menu.get_children():
		child.queue_free()
	_settings = SettingsPanel.new()
	_settings.theme_type_variation = &"DarkPanel"
	_menu.add_child(_settings)
	_settings.closed.connect(_build_menu)
	UiSounds.panel_sounds(_settings)


func _show_glossary() -> void:
	for child: Node in _menu.get_children():
		child.queue_free()
	var panel: GlossaryPanel = GlossaryPanel.make()
	UiSounds.panel_sounds(panel)
	_menu.add_child(panel)
	panel.closed.connect(_build_menu)


func _show_feats() -> void:
	for child: Node in _menu.get_children():
		child.queue_free()
	var panel: FeatsPanel = FeatsPanel.make()
	UiSounds.panel_sounds(panel)
	_menu.add_child(panel)
	panel.closed.connect(_build_menu)
	PadFocus.focus_soon(_root)


## Controller support (Oct 26): the pad's B steps back - out of the save slots, a settings or glossary page, then closes the menu (Esc keeps its
## old meaning: it is the pause key, so it closes the whole menu from anywhere).
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# Fix pass Nov 7 (item 13, C7 F6): Esc steps back to the opener like the pad's B - out of the save slots, Settings, the Glossary or the
	# Feats to the menu; only on the menu itself does Esc close it (the pause key, handled by SceneManager).
	var sub_page: bool = _slots != null or (is_instance_valid(_settings) and _settings.is_inside_tree() and not _settings.is_queued_for_deletion()) 		or _menu.find_child("GlossaryPanel", true, false) != null or _menu.find_child("FeatsPanel", true, false) != null
	if not event is InputEventJoypadButton and not sub_page:
		return
	if _root != null and _root.find_children("*", "ConfirmDialog", true, false).size() > 0:
		return  # the dialog answers Esc itself
	if not UiInput.is_back(event):
		return
	get_viewport().set_input_as_handled()
	if _slots != null:
		_close_slots()
		PadFocus.focus_soon(_root)
	elif is_instance_valid(_settings) and _settings.is_inside_tree() and not _settings.is_queued_for_deletion():
		_settings.call(&"_on_back")
	elif _menu.find_child("GlossaryPanel", true, false) != null or _menu.find_child("FeatsPanel", true, false) != null:
		_build_menu()
	else:
		toggle()


## Overnight Oct 31 - Nov 1 (second-look critic): Quit Game asks first and saves like Quit to Title (it closed at once, unsaved).
func _ask_quit() -> void:
	var dialog: ConfirmDialog = ConfirmDialog.ask(_root, "Quit the game?", "Your game is saved before it closes.", "Quit", "Keep playing", true)
	dialog.name = "QuitConfirm"
	dialog.confirmed.connect(func() -> void:
		Session.save_game()
		SceneManager.quit_game())


const CONCEDE_TITLE: String = "Concede this duel?"
const CONCEDE_TEXT: String = "It counts as a loss."
## Dec 30 (Part F): inside a dungeon a concede is a loss, and a loss there sends the hero out and starts the dungeon over. The
## question says so before the answer (the critic learned it from the defeat panel, after conceding).
const CONCEDE_DUNGEON_TITLE: String = "Concede?"
const CONCEDE_DUNGEON_TEXT: String = "You will retreat from the dungeon and start again from room 1."


## True when losing this duel starts a dungeon over from its first room (the same test as the defeat panel's note): a fight of
## a dungeon run - not a zone roamer, a practice duel, a townsperson's challenge, or Primm while a phase can be tried again.
static func concede_restarts_dungeon(context: BattleContext) -> bool:
	if context == null or Session.run == null or context.zone_battle or context.practice or not context.town_npc_id.is_empty():
		return false
	return not Session.can_retry_primm(context)


## [title, text] of the concede question for this duel.
static func concede_words(context: BattleContext) -> Array[String]:
	if concede_restarts_dungeon(context):
		return [CONCEDE_DUNGEON_TITLE, CONCEDE_DUNGEON_TEXT]
	return [CONCEDE_TITLE, CONCEDE_TEXT]


## The duel on screen, or null (the pause menu belongs to the whole game). `battle_for_test` stands in for it in a test.
var battle_for_test: BattleScreen = null


func _battle() -> BattleScreen:
	if battle_for_test != null and is_instance_valid(battle_for_test):
		return battle_for_test
	return get_tree().current_scene as BattleScreen if is_inside_tree() else null


func _ask_concede() -> void:
	var asked: BattleScreen = _battle()
	var words: Array[String] = concede_words(asked.context if asked != null else null)
	var dialog: ConfirmDialog = ConfirmDialog.ask(_root, words[0], words[1], "Concede", "Keep playing", true)
	dialog.name = "ConcedeConfirm"
	dialog.confirmed.connect(func() -> void:
		var battle: BattleScreen = _battle()
		if visible:
			toggle()
		if battle != null:
			battle.concede())


func _to_title() -> void:
	toggle()
	Session.save_game()
	SceneManager.go_to_title()
