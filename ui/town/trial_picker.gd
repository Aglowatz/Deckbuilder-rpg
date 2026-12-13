class_name TrialPicker
extends Control
## Dec 13 (Part B): the Warden's four Path trials at the cellar door, on a `NodeCard` like the "Before the fight" card. One tile per
## Path with its icon: lit, ringed in gold and marked "Passed" once that trial is won; dim and pressable while it is still to pass.
## Pressing an open tile picks that trial (`chosen`); "Not now" or Back leaves (`left`). Mouse, keyboard and controller.

signal chosen(path: int)
signal left

const TILE_SIZE: Vector2 = Vector2(196.0, 208.0)
const ICON_PX: float = 92.0
const DIM: Color = Color(0.45, 0.42, 0.5, 0.75)

var card: NodeCard
var _flags: Dictionary = {}
var _layer: CanvasLayer = null


## Shows the picker over `parent` (on its own canvas layer over a world scene's HUD). It frees itself on a choice or on leaving.
static func open(parent: Node, flags: Dictionary) -> TrialPicker:
	var picker: TrialPicker = TrialPicker.new()
	picker.name = "TrialPicker"
	picker._flags = flags
	UIKit.full_rect(picker)
	picker.z_index = 140
	picker.mouse_filter = Control.MOUSE_FILTER_STOP
	picker._layer = CanvasLayer.new()
	picker._layer.layer = 60
	picker._layer.name = "TrialPickerLayer"
	parent.add_child(picker._layer)
	picker._layer.add_child(picker)
	picker._build()
	return picker


func _build() -> void:
	PadFocus.register(self)
	card = NodeCard.make(NodeCard.Kind.CHALLENGE, VaultTrials.PICKER_TITLE, 980.0, VaultTrials.PICKER_KICKER, 190.0)
	add_child(card)
	var cutout: Texture2D = Bestiary.cutout(VaultGuardian.DISPLAY_NAME)
	if cutout != null:
		card.set_banner_portrait(cutout, true)
	else:
		var picture: Texture2D = Bestiary.art(VaultGuardian.DISPLAY_NAME)
		if picture != null:
			card.set_banner_portrait(picture, false)
	var note: Label = card.line(VaultTrials.PICKER_NOTE, NodeCard.INK_SOFT, 19)
	note.name = "PickerNote"
	var progress: Label = card.line(VaultTrials.PICKER_PROGRESS % [VaultTrials.won_count(_flags), VaultTrials.PATHS.size()], NodeCard.GOLD_INK, 22, true)
	progress.name = "PickerProgress"
	var row: HBoxContainer = UIKit.hbox(18)
	row.name = "TrialTiles"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	card.content.add_child(row)
	var first_open: Button = null
	for path: Affinity.Type in VaultTrials.PATHS:
		var tile: Button = _tile(path)
		row.add_child(tile)
		if first_open == null and not tile.disabled:
			first_open = tile
	var leave: FancyButton = card.button(VaultTrials.PICKER_LEAVE, false, "", 240.0)
	leave.name = "PickerLeave"
	leave.pressed.connect(_leave)
	card.back_button = leave
	(first_open if first_open != null else leave).call_deferred(&"grab_focus")
	Audio.sfx(&"ui_open")


## PadFocus: the first trial still to pass, else the leave button.
func pad_first_focus() -> Control:
	for path: Affinity.Type in VaultTrials.PATHS:
		var tile: Button = tile_of(path)
		if tile != null and not tile.disabled:
			return tile
	return card.back_button if card != null else null


func tile_of(path: Affinity.Type) -> Button:
	return find_child("Trial_%s" % VaultTrials.key_of(path), true, false) as Button


## True when the tile's icon is lit (the trial is passed).
func is_lit(path: Affinity.Type) -> bool:
	var tile: Button = tile_of(path)
	return tile != null and bool(tile.get_meta("lit", false))


func _tile(path: Affinity.Type) -> Button:
	var won: bool = VaultTrials.is_won(_flags, path)
	var colour: Color = PathPalette.main(path)
	var tile: Button = Button.new()
	tile.name = "Trial_%s" % VaultTrials.key_of(path)
	tile.custom_minimum_size = TILE_SIZE
	tile.focus_mode = Control.FOCUS_ALL
	tile.disabled = won
	tile.set_meta("lit", won)
	tile.set_meta("path", int(path))
	var back: Color = Color(0.14, 0.1, 0.18)
	tile.add_theme_stylebox_override("normal", UIStyle.box(back, UIStyle.GOLD if won else Color(colour, 0.55), 4 if won else 2, 16))
	tile.add_theme_stylebox_override("disabled", UIStyle.box(back.lightened(0.06), UIStyle.GOLD, 4, 16))
	tile.add_theme_stylebox_override("hover", UIStyle.box(back.lightened(0.1), colour, 4, 16))
	tile.add_theme_stylebox_override("pressed", UIStyle.box(back.lightened(0.16), colour, 5, 16))
	tile.add_theme_stylebox_override("focus", UIStyle.box(Color(0, 0, 0, 0), Color("ffe08a"), 4, 16))
	tile.tooltip_text = "%s: passed." % VaultTrials.trial_name(path) if won else "%s\n%s" % [VaultTrials.trial_name(path), VaultTrials.rule_text(path)]
	var column: VBoxContainer = UIKit.vbox(6)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(column)
	var icon: TextureRect = TextureRect.new()
	icon.name = "Icon"
	icon.texture = IconArt.texture(PathIcons.icon(path), ICON_PX) if IconArt.has(PathIcons.icon(path)) else CardIcons.ui("gems")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(ICON_PX, ICON_PX)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.modulate = Color.WHITE if won else DIM
	column.add_child(icon)
	var name_label: Label = UIKit.label(VaultTrials.trial_name(path), &"", NodeCard.text_px(21), Color.WHITE if won else PathPalette.text(path), HORIZONTAL_ALIGNMENT_CENTER)
	name_label.name = "TrialName"
	name_label.add_theme_font_override("font", UIStyle.font_bold())
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(name_label)
	var state: Label = UIKit.label(VaultTrials.PICKER_PASSED if won else VaultTrials.PICKER_OPEN, &"", NodeCard.text_px(18), Color("ffe08a") if won else Color(0.82, 0.78, 0.86), HORIZONTAL_ALIGNMENT_CENTER)
	state.name = "TrialState"
	state.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(state)
	if not won:
		tile.pressed.connect(_choose.bind(int(path)))
	return tile


func _choose(path: int) -> void:
	Audio.sfx(&"ui_confirm")
	_close()
	chosen.emit(path)


func _leave() -> void:
	Audio.sfx(&"ui_back")
	_close()
	left.emit()


func _close() -> void:
	if _layer != null and is_instance_valid(_layer):
		_layer.queue_free()
	else:
		queue_free()
