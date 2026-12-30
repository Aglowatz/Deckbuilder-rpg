class_name ItemVendorScreen
extends OverlayScreen
## New brief, Part F: the item vendor - stock is data-driven (ItemVendorData/Condition, the item
## equivalent of the card vendor's VendorData/D37): each item has its own price and unlock
## condition, so the stall starts small and grows with progress. A locked item shows as a "???"
## teaser instead of its real icon/description.

const TILE_SIZE: Vector2 = Vector2(220, 230)
const COLUMNS: int = 5
const STAGED_COLUMNS: int = 4

var stock: ItemVendorData
var _grid: GridContainer
var _gold_label: Label
var _toast: Label
var _items: Dictionary = {}
var _locked: Dictionary = {}
var _price_labels: Dictionary = {}
var _owned_labels: Dictionary = {}
var _advanced_grid: GridContainer


func _init() -> void:
	screen_title = "Tilly Tonic's Supplies"
	vendor_screen_id = "VS-TONIC"
	close_text = "Leave (Esc)"


func _build() -> void:
	if stock == null:
		stock = ItemVendorScreen.default_stock()
	var coin: TextureRect = IconArt.glyph_or("ICON-GOLD", CardIcons.ui("coins"), UIStyle.GOLD, 38.0)
	header_extra.add_child(coin)
	_gold_label = UIKit.label("", &"", 34, UIStyle.GOLD)
	_gold_label.add_theme_font_override("font", UIStyle.font_title())
	header_extra.add_child(_gold_label)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var shelves: VBoxContainer = UIKit.vbox(12)
	shelves.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(shelves)
	_grid = _make_grid()
	var split_shelves: bool = vendor_screen_id == "VS-TONIC"
	if split_shelves:
		shelves.add_child(_shelf_heading("The shelf"))
	shelves.add_child(_grid)
	var advanced_holder: PanelContainer = null
	if split_shelves:
		# The sheet: items are bottles on shelves; the advanced shelf sits behind a frosted glass door until it unlocks.
		shelves.add_child(_shelf_heading("The high shelf"))
		advanced_holder = PanelContainer.new()
		advanced_holder.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		_advanced_grid = _make_grid()
		advanced_holder.add_child(_advanced_grid)
		shelves.add_child(advanced_holder)
	var state: UnlockState = Session.unlock_state()
	var entries: Array[ItemVendorEntry] = stock.entries.duplicate()
	entries.sort_custom(func(a: ItemVendorEntry, b: ItemVendorEntry) -> bool: return a.price < b.price)
	for entry: ItemVendorEntry in entries:
		var item: ItemData = Session.content.item(entry.item_id)
		if item == null:
			continue
		_items[item.id] = item
		_locked[item.id] = not Condition.met(entry.unlock, state)
		var target: GridContainer = _advanced_grid if _advanced_grid != null and entry.unlock != null else _grid
		target.add_child(_make_tile(item, Session.effective_price(entry.price), bool(_locked[item.id]), stock.teaser_for(item.id)))
	if advanced_holder != null and _all_locked(_advanced_grid):
		advanced_holder.add_child(VendorFx.frosted_pane("Behind frosted glass: opens at level %d" % ProgressionTable.ITEM_VENDOR_ADVANCED_UNLOCK_LEVEL))
	_toast = UIKit.label("", &"", 28, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	_toast.add_theme_font_override("font", UIStyle.font_bold())
	_toast.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_toast.add_theme_constant_override("outline_size", 8)
	_toast.position = Vector2(460, 1000)
	_toast.size = Vector2(1000, 40)
	_toast.modulate.a = 0.0
	_toast.z_index = 250
	add_child(_toast)
	_refresh()
	TipPanel.show_once(self, &"tip_item_vendor", "Buying items", TIP_TEXT, Vector2(560, 900), TipPanel.wares_of(self), [], 560.0)


const TIP_TEXT: String = "Click an item to buy it. Buying one you already own tops up its uses instead of cluttering your bag with a duplicate. Equip up to your item-slot limit from the Character screen to use them in battle."


func _make_grid() -> GridContainer:
	var grid: GridContainer = GridContainer.new()
	grid.columns = STAGED_COLUMNS if stage != null else COLUMNS
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	return grid


func _shelf_heading(text: String) -> Label:
	var heading: Label = UIKit.label(text, &"HeadingLabel", 28, UIStyle.GOLD)
	return heading


func _all_locked(grid: GridContainer) -> bool:
	for tile: Node in grid.get_children():
		if not bool(_locked.get(str(tile.get_meta("item_id", "")), false)):
			return false
	return grid.get_child_count() > 0


const LOCKED_TITLE: String = "Not in stock yet"
const LOCKED_TEXT: String = "A mysterious supply."


func _make_tile(item: ItemData, price: int, locked: bool, teaser: String) -> Control:
	var holder: PanelContainer = UIKit.panel(&"DarkPanel")
	holder.custom_minimum_size = TILE_SIZE
	holder.set_meta("item_id", item.id)
	# New brief, Part B: same hover tooltip (name, full effect, targeting requirement) as the
	# battle item bar and the character screen - a locked item keeps its spoiler-free teaser.
	holder.tooltip_text = teaser if locked else item.tooltip_text()
	var column: VBoxContainer = UIKit.vbox(6)
	holder.add_child(column)
	var icon_row: CenterContainer = CenterContainer.new()
	column.add_child(icon_row)
	# Dec 9 night (Part A9): one icon is built, not two (the item's glyph was built first and dropped for the padlock without being
	# freed: five stray TextureRects for the five locked items, alive until the game closed)
	var icon: TextureRect = IconArt.rect("ICON-PADLOCK", 64.0) if (locked and IconArt.has("ICON-PADLOCK")) else IconArt.item_glyph(item, Color(0.4, 0.4, 0.46) if locked else UIStyle.PARCHMENT, 64.0)
	icon_row.add_child(icon)
	# Dec 9 night (Part E, the style guide): a locked supply says "Not in stock yet" and when it arrives (its teaser, which only the
	# hover showed). It said "???", "A mysterious supply." and "???" again where the price goes.
	var title: Label = UIKit.label(LOCKED_TITLE if locked else item.display_name, &"", 20, UIStyle.PARCHMENT if not locked else UIStyle.PARCHMENT.darkened(0.12), HORIZONTAL_ALIGNMENT_CENTER)
	title.name = "ItemName"
	title.custom_minimum_size = Vector2(TILE_SIZE.x - 20, 0)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD
	column.add_child(title)
	var desc: Label = UIKit.label((teaser if not teaser.is_empty() else LOCKED_TEXT) if locked else item.description, &"MutedLabel", 15, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	desc.name = "ItemText"
	desc.custom_minimum_size = Vector2(TILE_SIZE.x - 20, 0)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	column.add_child(desc)
	var price_label: Label = UIKit.label("", &"", 22, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	price_label.add_theme_font_override("font", UIStyle.font_title())
	column.add_child(price_label)
	_price_labels[item.id] = price_label
	var owned: Label = UIKit.label("", &"", 16, UIStyle.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(owned)
	_owned_labels[item.id] = owned
	if locked:
		holder.set_meta("teaser", teaser)
	else:
		var button: Button = Button.new()
		button.flat = true
		UIKit.full_rect(button)
		button.mouse_filter = Control.MOUSE_FILTER_PASS
		button.pressed.connect(func() -> void: _ask_to_buy(item, price))
		holder.add_child(button)
	# Fable Nov 14 (Part 2): Fig Sly's tiles were covered by "hidden compartment" doors (VendorFx.add_compartment, a per-vendor effect
	# from the vendor-screen pass) that slid away on hover, so every item read as a "?" plank. Gone: every shop shows its goods.
	return holder


func _refresh() -> void:
	_gold_label.text = str(Session.gold)
	for id: Variant in _items.keys():
		var item: ItemData = _items[id] as ItemData
		var price_label: Label = _price_labels[id] as Label
		if bool(_locked.get(id, false)):
			price_label.visible = false
			continue
		var price: int = Session.effective_price(stock.price_for(item.id))
		IconArt.set_price(price_label, price)
		price_label.add_theme_color_override("font_color", UIStyle.GOLD if Session.gold >= price else Color("e06a5a"))
		var owned_count: int = Session.profile.item_uses_left(item) if Session.profile.owns_item(item) else 0
		(_owned_labels[id] as Label).text = ("Owned - %d uses left" % owned_count) if owned_count > 0 else "Not owned"


func _ask_to_buy(item: ItemData, price: int) -> void:
	if Session.gold < price:
		Audio.sfx(&"ui_error", -4.0)
		_say("Not enough gold: %s costs %d." % [item.display_name, price], Color("ff8a85"))
		vendor_react("poor")
		return
	# Dec 4 (Part D4, the owner): several of the same item at once - the "how many?" pop-up, from 1 to the most the purse pays for
	var owned: bool = Session.profile.owns_item(item)
	quantity_picker = QuantityAsk.open(self, item.display_name, price, Session.gold, 0, "You already own this: each one bought is one more use." if owned else "Each one is one use in a fight.")
	quantity_picker.confirmed.connect(func(count: int) -> void: _buy(item, price, count))
	quantity_picker.tree_exited.connect(func() -> void: quantity_picker = null)


## The open "how many?" pop-up (null when none).
var quantity_picker: AmountPicker = null


func _buy(item: ItemData, price: int, count: int = 1) -> void:
	if Session.buy_items(item, price, count) != count:
		Audio.sfx(&"ui_error", -4.0)
		return
	Audio.sting(&"STG-PURCHASE")
	_say("Bought %s." % item.display_name if count == 1 else "Bought %d x %s for %d gold." % [count, item.display_name, price * count], UIStyle.GOOD)
	vendor_react("buy")
	_refresh()


func _say(text: String, color: Color = UIStyle.PARCHMENT) -> void:
	_toast.text = text
	_toast.add_theme_color_override("font_color", color)
	_toast.modulate.a = 1.0
	var tween: Tween = create_tween()
	tween.tween_interval(1.8)
	tween.tween_property(_toast, "modulate:a", 0.0, 0.4)


## The one item vendor in the game (Tilly Tonic, in town). New brief, Part D: simplified from 3 level
## tiers down to 2 - basic (always for sale: the 3 original items plus 5 of the 10 Part F
## consumables) and advanced (the other 5 of the 10, locked behind the same level-up reward
## ProgressionTable.ITEM_VENDOR_ADVANCED_UNLOCK_LEVEL announces), mirroring the equipment
## vendor's own basic/advanced shape. Also folds `reckless_tonic` (one of the 3 originals) back
## into "always for sale", where the other 2 originals already were - it had oddly been gated
## behind the old level-6 tier even though it predates the whole tiered system.
static func default_stock() -> ItemVendorData:
	var data: ItemVendorData = ItemVendorData.new()
	var always: Condition = null
	var advanced: Condition = Condition.player_level(ProgressionTable.ITEM_VENDOR_ADVANCED_UNLOCK_LEVEL)
	# Nov 3-4, Part B3: one price per single-use charge (Economy.ITEM_PRICES): the regular shelf 50-100, the high shelf (level 17,
	# ProgressionTable.ITEM_VENDOR_ADVANCED_UNLOCK_LEVEL) 150 each.
	for id: String in ["energy_draught", "vitality_charm", "reckless_tonic", "healing_salve", "power_wraps", "scroll_of_insight", "firebrand_charm", "sharpening_stone"]:
		data.add(id, Economy.item_price(id), always)
	for id: String in ["binding_chains", "silence_powder", "grave_dust", "summoning_charm", "ward_sigil"]:
		data.add(id, Economy.item_price(id), advanced)
	return data
