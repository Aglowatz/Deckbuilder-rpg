class_name SaveSlotsScreen
extends Control
## Brief 16, Group E: the save slot list (Save or Load). Six rows - the autosave and five manual slots - each with a screenshot thumbnail, the save's name and date,
## playtime, player level, location and gold. Saving over a slot and deleting one ask for confirmation. Used by the pause menu (Save and Load) and the title screen (Load).
## Dec 5 night (Part D5): when loading, a slot with backups offers "Restore from backup": its up to three rolling backups with their dates, each restored after a
## confirmation; a slot whose own file is damaged says so and loads its newest good backup.

signal closed
## A slot was loaded (the campaign state is already replaced); the owner changes scene via `Session.resume_loaded_game()`.
signal loaded

enum Mode { SAVE, LOAD }

var mode: Mode = Mode.LOAD
## The screenshot shown/stored for a save (taken before the pause menu covered the game).
var snapshot: Image
var _list: VBoxContainer
var _status: Label
var _name_edits: Dictionary = {}
var _backups_panel: Control


static func make(screen_mode: Mode, thumbnail: Image = null) -> SaveSlotsScreen:
	var screen: SaveSlotsScreen = SaveSlotsScreen.new()
	screen.mode = screen_mode
	screen.snapshot = thumbnail
	return screen


func _ready() -> void:
	PadFocus.register(self)  # controller support (Oct 26): the pad focuses this screen's buttons
	name = "SaveSlotsScreen"
	UIKit.full_rect(self)
	UiScale.fit(self)
	z_index = 150
	mouse_filter = Control.MOUSE_FILTER_STOP
	GlassTheme.apply(self)  # Fable Nov 20 day (Part 2)
	var dim: Control = UiSkin.menu_backdrop(Color(0.02, 0.01, 0.05, 0.85))
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	UIKit.full_rect(center)
	add_child(center)
	var panel: PanelContainer = UIKit.panel()
	panel.custom_minimum_size = Vector2(1500, 0)
	center.add_child(panel)
	var column: VBoxContainer = UIKit.vbox(10)
	panel.add_child(column)
	if GlassTheme.available():
		column.add_child(GlassTheme.strip())
		column.add_child(GlassTheme.title("Save Game" if mode == Mode.SAVE else "Load Game", 36))
	else:
		column.add_child(UIKit.label("Save Game" if mode == Mode.SAVE else "Load Game", &"HeadingLabel", 38, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	_list = UIKit.vbox(8)
	column.add_child(_list)
	_status = UIKit.label("", &"MutedLabel", 21, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(_status)
	var back: FancyButton = FancyButton.make("Back", &"", Vector2(220, 52))
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void: closed.emit())
	column.add_child(back)
	_rebuild()
	Audio.sfx(&"ui_open", -4.0)


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key != null and UiInput.is_back(event) and get_node_or_null("ConfirmDialog") == null:
		get_viewport().set_input_as_handled()
		if _backups_panel != null:
			_close_backups()  # Back leaves the backup list first
			return
		closed.emit()


func _rebuild() -> void:
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_name_edits.clear()
	var order: Array[int] = [SaveSlots.AUTOSAVE]
	for slot: int in range(1, SaveSlots.SLOT_COUNT + 1):
		order.append(slot)
	for slot: int in order:
		_list.add_child(_row(slot))


## Fable Nov 20 day (Part 2): one amber button per screen - the slot you most likely want (the newest save to load; the first free
## slot, else the first slot, to save into). The other rows' buttons are slate glass.
func _main_button(slot: int) -> StringName:
	if not GlassTheme.available():
		return &"PrimaryButton"
	return &"PrimaryButton" if slot == _likely_slot() else &""


func _likely_slot() -> int:
	var best: int = -1
	if mode == Mode.LOAD:
		var newest: int = -1
		for slot: int in range(0, SaveSlots.SLOT_COUNT + 1):
			var info: Dictionary = SaveSlots.info(slot)
			if not info.is_empty() and bool(info.get("compatible", true)) and int(info.get("saved_at", 0)) > newest:
				newest = int(info.get("saved_at", 0))
				best = slot
		return best
	for slot: int in range(1, SaveSlots.SLOT_COUNT + 1):
		if SaveSlots.info(slot).is_empty():
			return slot
	return 1


func _row(slot: int) -> Control:
	var info: Dictionary = SaveSlots.info(slot)
	var row_panel: PanelContainer = UIKit.panel(&"GlassRow" if GlassTheme.available() else &"DarkPanel")
	row_panel.name = "Slot%d" % slot
	var row: HBoxContainer = UIKit.hbox(16)
	row_panel.add_child(row)
	var thumb: TextureRect = TextureRect.new()
	thumb.custom_minimum_size = Vector2(192, 108)
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var texture: Texture2D = SaveSlots.thumbnail(slot) if not info.is_empty() else null
	if texture == null and mode == Mode.SAVE and slot > 0 and snapshot != null:
		texture = ImageTexture.create_from_image(snapshot)
	thumb.texture = texture
	thumb.modulate = Color(1, 1, 1, 1) if not info.is_empty() else Color(1, 1, 1, 0.4)
	row.add_child(thumb)
	var text: VBoxContainer = UIKit.vbox(4)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	if info.is_empty():
		text.add_child(UIKit.label("%s - empty" % SaveSlots.slot_label(slot), &"MutedLabel", 28))
		if mode == Mode.SAVE and slot > 0:
			text.add_child(_name_edit(slot, "Save %d" % slot))
	else:
		if mode == Mode.SAVE and slot > 0:
			text.add_child(_name_edit(slot, str(info["name"])))
		else:
			var heading: String = "%s - %s" % [SaveSlots.slot_label(slot), str(info["name"])] if slot > 0 else "Autosave"
			var title: Label = UIKit.label(heading, &"", 28, UIStyle.GOLD)
			title.add_theme_font_override("font", UIStyle.font_bold())
			text.add_child(title)
		var detail: String = "%s  |  Playtime %s  |  Level %d  |  %s  |  %d gold" % [SaveSlots.format_date(int(info["saved_at"])), SaveSlots.format_playtime(float(info["playtime"])), int(info["level"]), str(info["location"]), int(info["gold"])]
		text.add_child(UIKit.label(detail, &"", 21, UIStyle.PARCHMENT))
		if not bool(info["compatible"]):
			text.add_child(UIKit.label("From an older version of the game - it can no longer be loaded.", &"MutedLabel", 19, Color("ffcf7a")))
		if bool(info.get("damaged", false)):
			var damaged: Label = UIKit.label("This save file was damaged. What you see here, and what Load opens, is its newest good backup.", &"MutedLabel", 19, Color("ffcf7a"))
			damaged.name = "DamagedNote"
			text.add_child(damaged)
	var buttons: VBoxContainer = UIKit.vbox(6)
	row.add_child(buttons)
	if mode == Mode.SAVE:
		if slot > 0:
			var save: FancyButton = FancyButton.make("Save here", _main_button(slot), Vector2(190, 46))
			save.name = "SaveButton"
			save.disabled = not Session.can_save_now()
			save.pressed.connect(func() -> void: _on_save(slot, not info.is_empty()))
			buttons.add_child(save)
	else:
		var load_button: FancyButton = FancyButton.make("Load", _main_button(slot), Vector2(190, 46))
		load_button.name = "LoadButton"
		load_button.disabled = info.is_empty() or not bool(info["compatible"])
		load_button.pressed.connect(func() -> void: _on_load(slot))
		buttons.add_child(load_button)
		# Dec 5 night (Part D5): the slot's rolling backups
		if not SaveSlots.backups(slot).is_empty():
			var restore: FancyButton = FancyButton.make("Restore from backup", &"", Vector2(250, 40))
			restore.name = "RestoreButton"
			restore.pressed.connect(func() -> void: _show_backups(slot))
			buttons.add_child(restore)
	if not info.is_empty() and slot > 0:
		var delete: FancyButton = FancyButton.make("Delete", &"DangerButton", Vector2(190, 40))
		delete.name = "DeleteButton"
		delete.pressed.connect(func() -> void: _on_delete(slot))
		buttons.add_child(delete)
	return row_panel


## Dec 5 night (Part D5): the list of a slot's backups, newest first, with clear dates; each "Restore" asks first.
func _show_backups(slot: int) -> void:
	_close_backups()
	var cover: Control = Control.new()
	cover.name = "BackupsPanel"
	UIKit.full_rect(cover)
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(cover)
	_backups_panel = cover
	cover.add_child(UiSkin.menu_backdrop(Color(0.02, 0.01, 0.05, 0.8)))
	var center: CenterContainer = CenterContainer.new()
	UIKit.full_rect(center)
	cover.add_child(center)
	var panel: PanelContainer = UIKit.panel()
	panel.custom_minimum_size = Vector2(1240, 0)
	center.add_child(panel)
	var column: VBoxContainer = UIKit.vbox(10)
	panel.add_child(column)
	column.add_child(UIKit.label("Restore %s from a backup" % SaveSlots.slot_label(slot), &"HeadingLabel", 34, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	var about: Label = UIKit.label("The game keeps the last three versions of this save. Restoring one puts it back as the save; the save you have now is kept as the newest backup, so nothing is lost.", &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.custom_minimum_size = Vector2(1160, 0)
	column.add_child(about)
	var rows: Array[Dictionary] = SaveSlots.backups(slot)
	for index: int in rows.size():
		var entry: Dictionary = rows[index]
		var row_panel: PanelContainer = UIKit.panel(&"GlassRow" if GlassTheme.available() else &"DarkPanel")
		row_panel.name = "Backup%d" % int(entry["backup"])
		var row: HBoxContainer = UIKit.hbox(16)
		row_panel.add_child(row)
		var text: VBoxContainer = UIKit.vbox(2)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		var heading: Label = UIKit.label("Backup %d of %d%s" % [index + 1, rows.size(), "  (the newest)" if index == 0 else ("  (the oldest)" if index == rows.size() - 1 else "")], &"", 24, UIStyle.GOLD)
		heading.add_theme_font_override("font", UIStyle.font_bold())
		text.add_child(heading)
		var line: Label = UIKit.label(SaveSlots.backup_line(entry), &"", 21, UIStyle.PARCHMENT)
		line.name = "BackupLine"
		text.add_child(line)
		if not bool(entry["compatible"]):
			text.add_child(UIKit.label("From an older version of the game - it cannot be restored.", &"MutedLabel", 19, Color("ffcf7a")))
		var restore: FancyButton = FancyButton.make("Restore", &"", Vector2(190, 46))
		restore.name = "RestoreBackupButton"
		restore.disabled = not bool(entry["compatible"])
		restore.pressed.connect(func() -> void: _on_restore(slot, entry))
		row.add_child(restore)
		column.add_child(row_panel)
	var back: FancyButton = FancyButton.make("Back", &"", Vector2(220, 52))
	back.name = "BackupsBack"
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(_close_backups)
	column.add_child(back)
	UiInput.make_focusable(column)
	PadFocus.focus_soon(cover)


func _close_backups() -> void:
	if _backups_panel != null:
		_backups_panel.queue_free()
		_backups_panel = null


func _on_restore(slot: int, entry: Dictionary) -> void:
	var when: String = SaveSlots.format_date(int(entry["saved_at"]))
	var dialog: ConfirmDialog = ConfirmDialog.ask(self, "Restore this backup?", "%s goes back to how it was on %s (level %d, %s). The save it holds now is kept as its newest backup." % [SaveSlots.slot_label(slot), when, int(entry["level"]), str(entry["location"])], "Restore", "Cancel", true)
	dialog.name = "ConfirmDialog"
	dialog.confirmed.connect(func() -> void: _do_restore(slot, int(entry["backup"]), when))


## Public for the tests: restores backup `number` of `slot` and says what happened.
func _do_restore(slot: int, number: int, when: String) -> void:
	if SaveSlots.restore(slot, number):
		Audio.sfx(&"game_save")
		_status.text = "%s is restored to its backup of %s. Press Load to play it." % [SaveSlots.slot_label(slot), when]
	else:
		_status.text = "That backup could not be restored."
		Audio.sfx(&"ui_error")
	_close_backups()
	_rebuild()


func _name_edit(slot: int, default_text: String) -> LineEdit:
	var edit: LineEdit = LineEdit.new()
	edit.name = "NameEdit%d" % slot
	edit.text = default_text
	edit.max_length = 28
	edit.placeholder_text = "Name this save"
	edit.custom_minimum_size = Vector2(420, 40)
	edit.add_theme_font_size_override("font_size", 24)
	_name_edits[slot] = edit
	return edit


func _on_save(slot: int, occupied: bool) -> void:
	if not Session.can_save_now():
		_status.text = "You cannot save during a battle or a dungeon."
		Audio.sfx(&"ui_error")
		return
	if occupied:
		var dialog: ConfirmDialog = ConfirmDialog.ask(self, "Overwrite this save?", "%s will be replaced by your current game." % SaveSlots.slot_label(slot), "Overwrite", "Cancel", true)
		dialog.name = "ConfirmDialog"
		dialog.confirmed.connect(func() -> void: _do_save(slot))
	else:
		_do_save(slot)


func _do_save(slot: int) -> void:
	var edit: LineEdit = _name_edits.get(slot) as LineEdit
	var save_name: String = edit.text.strip_edges() if edit != null else ""
	if save_name.is_empty():
		save_name = "Save %d" % slot
	if Session.save_to_slot(slot, save_name, snapshot):
		Audio.sfx(&"game_save")
		_status.text = "Saved to %s." % SaveSlots.slot_label(slot)
	else:
		_status.text = "Save failed: %s." % (SaveSystem.last_error if not SaveSystem.last_error.is_empty() else "the file could not be written")
		Audio.sfx(&"ui_error")
	_rebuild()


func _on_load(slot: int) -> void:
	if Session.profile != null:
		var dialog: ConfirmDialog = ConfirmDialog.ask(self, "Load this save?", "Progress since your last save will be lost.", "Load", "Cancel")
		dialog.name = "ConfirmDialog"
		dialog.confirmed.connect(func() -> void: _do_load(slot))
	else:
		_do_load(slot)


func _do_load(slot: int) -> void:
	if Session.load_from_slot(slot):
		Audio.sfx(&"game_load")
		loaded.emit()
	elif not SaveSlots.backups(slot).is_empty():
		# the save and its newest backup both failed to open: the older backups are still offered
		_status.text = "That save could not be loaded. Its backups are listed under \"Restore from backup\"."
		Audio.sfx(&"ui_error")
		_rebuild()
	else:
		_status.text = "That save could not be loaded."
		Audio.sfx(&"ui_error")


func _on_delete(slot: int) -> void:
	var dialog: ConfirmDialog = ConfirmDialog.ask(self, "Delete this save?", "%s will be deleted for good." % SaveSlots.slot_label(slot), "Delete", "Cancel", true)
	dialog.name = "ConfirmDialog"
	dialog.confirmed.connect(func() -> void:
		SaveSlots.delete(slot)
		_status.text = "%s deleted." % SaveSlots.slot_label(slot)
		_rebuild())
