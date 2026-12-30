class_name SleevePicker
extends Control
## The picker a deck's Sleeve button opens, at the Deck Station and on the draft deck screen (Dec 3; grown Dec 4, Part A5). A grid
## of every card sleeve of the game (`Sleeves`), eight to a row: the six that are open from the start with Prismatic and Path-ology,
## then the character sleeves in pairs, each medallion sleeve with its Full Art beside it (the Full Art wears a small "Full Art"
## chip). There is no "Your Path's back" tile any more. A locked sleeve is greyed out under a padlock and cannot be chosen; its
## tile and the line under the grid say how to unlock it. That line names the sleeve under the pointer or the focus, so a controller
## reads the same as a mouse. Click, Enter or A chooses; Escape, B or Back closes without a change.

signal picked(id: String)
signal closed

const TILE: Vector2 = Vector2(140, 226)
const BACK_SIZE: Vector2 = Vector2(112, 168)
const COLUMNS: int = Sleeves.PICKER_COLUMNS
const LOCKED_TINT: Color = Color(0.42, 0.42, 0.5, 1.0)

var current: String = Sleeves.DEFAULT
var flags: Dictionary = {}
## Tiles by sleeve id ("" = the Path's own back).
var tiles: Dictionary = {}
var info: Label
var _deck_name: String = ""


## Opens the picker over `host` for a deck called `deck_name` that wears `current_sleeve` now.
static func open(host: Control, deck_name: String, current_sleeve: String, game_flags: Dictionary) -> SleevePicker:
	var picker: SleevePicker = SleevePicker.new()
	picker.current = Sleeves.effective(current_sleeve, game_flags)  # callers pass `Session.shown_sleeve`: there is always one
	picker.flags = game_flags
	picker._deck_name = deck_name
	host.add_child(picker)
	return picker


## The picture of a sleeve: its own art, or the back of the hero's Path for a picture that is missing.
static func texture_of(id: String) -> Texture2D:
	var art: String = Sleeves.art_id(id)
	if art.is_empty() or not UiArt.has(art):
		art = CardView.player_back_id()
	return UiArt.texture(art)


## A small picture of a sleeve for a button or a deck tile.
static func thumb(id: String, height: float) -> TextureRect:
	var picture: TextureRect = TextureRect.new()
	picture.name = "SleeveThumb"
	picture.texture = texture_of(id)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	picture.custom_minimum_size = Vector2(height * 2.0 / 3.0, height)
	picture.size = picture.custom_minimum_size
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	SleeveShimmer.apply(picture, id)  # Dec 4 (Part A4): the Path-ology sleeve shimmers wherever its picture is shown
	return picture


## Puts a small picture of sleeve `id` at the right end of `button` (the words stay on the left) and returns it.
static func add_thumb(button: Button, id: String, height: float) -> TextureRect:
	var picture: TextureRect = thumb(id, height)
	picture.anchor_left = 1.0
	picture.anchor_right = 1.0
	picture.anchor_top = 0.5
	picture.anchor_bottom = 0.5
	picture.offset_left = -picture.size.x - 8.0
	picture.offset_right = -8.0
	picture.offset_top = -height * 0.5
	picture.offset_bottom = height * 0.5
	button.add_child(picture)
	return picture


## Dec 5 night (Part D4): the first-time hint about sleeves (once, Settings > Tutorial tips).
const SLEEVE_TIP_FLAG: StringName = &"tip_sleeves"
const SLEEVE_TIP_TEXT: String = "A [b]sleeve[/b] is the back of your own cards in a duel: your draw pile, your face-down traps, the cards flying to and from your deck. Each saved deck wears its own. Locked sleeves say how to earn them; it changes nothing in the rules."


func _show_sleeve_tip() -> void:
	TipPanel.show_once(self, SLEEVE_TIP_FLAG, "Card sleeves", SLEEVE_TIP_TEXT, Vector2(20, 300), find_child("Grid", true, false) as Control, [find_child("Panel", true, false) as Control], 350.0)


func _ready() -> void:
	name = "SleevePicker"
	UIKit.full_rect(self)
	z_index = 220
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_meta(&"deck_layer", true)  # the Deck Station's Esc closes the topmost of these first
	_show_sleeve_tip.call_deferred()  # Dec 5 night (Part D4): once ever
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.02, 0.01, 0.05, 0.8)
	UIKit.full_rect(shade)
	add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	UIKit.full_rect(center)
	add_child(center)
	var panel: PanelContainer = UIKit.panel()
	panel.name = "Panel"
	center.add_child(panel)
	var column: VBoxContainer = UIKit.vbox(10)
	panel.add_child(column)
	column.add_child(UIKit.label("Card Sleeve", &"HeadingLabel", 34, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	var open_count: int = Sleeves.unlocked(flags).size()
	var sub: Label = UIKit.label("The back of your cards in a duel%s. %d of %d sleeves unlocked." % [
			"" if _deck_name.is_empty() else ", for \"%s\"" % _deck_name, open_count, Sleeves.ids().size()], &"MutedLabel", 19, UIStyle.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	sub.name = "Subtitle"
	column.add_child(sub)
	var grid: GridContainer = GridContainer.new()
	grid.name = "Grid"
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for id: String in Sleeves.ids():
		var tile: FancyButton = _tile(id)
		tiles[id] = tile
		grid.add_child(tile)
		tile.focus_mode = Control.FOCUS_ALL  # after it is in the tree: a FancyButton takes no focus by itself
	info = UIKit.label("", &"", 20, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	info.name = "Info"
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(float(COLUMNS) * (TILE.x + 8.0), 54)
	column.add_child(info)
	var back: FancyButton = FancyButton.make("Back", &"", Vector2(170, 50))
	back.name = "Back"
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(close)
	column.add_child(back)
	back.focus_mode = Control.FOCUS_ALL
	_describe(current)
	PadFocus.register(self)
	var first: FancyButton = tiles.get(current, tiles[Sleeves.ids()[0]]) as FancyButton
	_focus_first.call_deferred(first)


func _focus_first(tile: Control) -> void:
	if is_instance_valid(tile) and tile.is_inside_tree() and tile.focus_mode != Control.FOCUS_NONE and tile.is_visible_in_tree():
		tile.grab_focus()


func is_locked(id: String) -> bool:
	return not Sleeves.is_unlocked(id, flags)


func _tile(id: String) -> FancyButton:
	var locked: bool = is_locked(id)
	var tile: FancyButton = FancyButton.make("", &"GhostButton", TILE)
	tile.name = "Sleeve_%s" % id
	tile.focus_mode = Control.FOCUS_ALL
	tile.set_meta(&"locked", locked)
	var chosen: bool = id == current
	tile.add_theme_stylebox_override("normal", UIStyle.box(Color(0.06, 0.04, 0.1, 0.6), UIStyle.GOLD if chosen else Color(1, 1, 1, 0.12), 3 if chosen else 1, 8))
	tile.add_theme_stylebox_override("hover", UIStyle.box(Color(0.12, 0.08, 0.18, 0.9), UIStyle.GOLD, 2, 8))
	tile.add_theme_stylebox_override("focus", UIStyle.box(Color(0, 0, 0, 0), Color("ffe08a"), 3, 8))
	var picture: TextureRect = thumb(id, BACK_SIZE.y)
	picture.name = "Back"
	picture.position = Vector2((TILE.x - BACK_SIZE.x) * 0.5, 8)
	tile.add_child(picture)
	# a Full Art tile is named by its "Full Art" chip; its caption is the character's name, like the medallion sleeve beside it
	var caption: Label = UIKit.label(Sleeves.display_name(Sleeves.medallion_of(id)), &"", 14, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	caption.name = "Name"
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.position = Vector2(4, BACK_SIZE.y + 12)
	caption.size = Vector2(TILE.x - 8, TILE.y - BACK_SIZE.y - 14)
	caption.custom_minimum_size = Vector2(TILE.x - 8, 0)
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(caption)
	if Sleeves.is_full_art(id):
		var full: Label = UIKit.label("Full Art", &"", 12, Color("1b1020"), HORIZONTAL_ALIGNMENT_CENTER)
		full.name = "FullArt"
		full.add_theme_stylebox_override("normal", UIStyle.box(Color("d9c7f2"), Color("d9c7f2"), 0, 6, 2))
		full.position = Vector2((TILE.x - 70.0) * 0.5, picture.position.y + BACK_SIZE.y - 24.0)
		full.size = Vector2(70, 18)
		full.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(full)
	if locked:
		SleeveShimmer.apply(picture, Sleeves.DEFAULT)  # a locked sleeve keeps still
		picture.modulate = LOCKED_TINT
		caption.add_theme_color_override("font_color", UIStyle.MUTED)
		var lock: TextureRect = IconArt.rect("ICON-PADLOCK", 56.0)
		if lock != null:
			lock.name = "Padlock"
			lock.position = picture.position + (BACK_SIZE - Vector2(56, 56)) * 0.5
			lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tile.add_child(lock)
		tile.tooltip_text = "%s (locked)\n%s" % [Sleeves.display_name(id), Sleeves.source(id)]
	else:
		if chosen:
			var chip: Label = UIKit.label("On this deck", &"", 13, Color("1b1020"), HORIZONTAL_ALIGNMENT_CENTER)
			chip.name = "InUse"
			chip.add_theme_stylebox_override("normal", UIStyle.box(UIStyle.GOLD, UIStyle.GOLD, 0, 6, 2))
			chip.position = Vector2((TILE.x - 96.0) * 0.5, 14)
			chip.size = Vector2(96, 20)
			chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tile.add_child(chip)
		tile.tooltip_text = "%s\n%s" % [Sleeves.display_name(id), Sleeves.source(id)]
	tile.mouse_entered.connect(_describe.bind(id))
	tile.focus_entered.connect(_describe.bind(id))
	tile.pressed.connect(choose.bind(id))
	return tile


## The line under the grid: the sleeve's name and where it comes from (how to unlock it while it is locked).
func _describe(id: String) -> void:
	if info == null:
		return
	if is_locked(id):
		info.text = "%s  -  Locked. %s" % [Sleeves.display_name(id), Sleeves.source(id)]
		info.add_theme_color_override("font_color", Color("ffcf70"))
	else:
		var note: String = "  (temporary picture: the painted one is on its way)" if Sleeves.is_temporary_art(id) else ""
		info.text = "%s  -  %s%s" % [Sleeves.display_name(id), Sleeves.source(id), note]
		info.add_theme_color_override("font_color", UIStyle.PARCHMENT)


## Chooses `id` when it is unlocked (the picker closes); a locked sleeve says how to unlock it and stays shut. True when chosen.
func choose(id: String) -> bool:
	if is_locked(id):
		Audio.sfx(&"ui_error", -4.0)
		_describe(id)
		return false
	Audio.sfx(&"ui_confirm")
	picked.emit(id)
	close()
	return true


func close() -> void:
	if is_queued_for_deletion():
		return
	closed.emit()
	queue_free()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and not is_queued_for_deletion():
		get_viewport().set_input_as_handled()
		close()
