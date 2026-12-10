class_name RewardChips
extends RefCounted
## Dec 9 night (Parts B5-B7): a reward as a row of chips, each a small square icon with the reward's name beside it. One builder for
## every result that named its rewards in words only: the zone card games and the card quiz, Dex's matching table, the Arena's
## victory, tier and banner lines. The reward is the dictionary those screens already pay from:
##   gold, xp, replay_gold (int) / pack (pack id) / item (item id) / equipment (piece id) / card (card id) /
##   essence ({Path: amount}) / text (a plain line, shown without an icon).
## `names` (in order) says what each chip is, for tests: "gold", "xp", "pack:<id>", "item:<id>", "equipment:<id>", "card:<id>",
## "essence:<path>", "text".

const ROW_NAME: String = "RewardChips"


## The chips of `reward`, centred, wrapping. Empty (no children) when the reward holds nothing.
static func row(reward: Dictionary, icon_px: float = 40.0, font_size: int = 26, color: Color = UIStyle.GOLD) -> HFlowContainer:
	var flow: HFlowContainer = HFlowContainer.new()
	flow.name = ROW_NAME
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 26)
	flow.add_theme_constant_override("v_separation", 8)
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var names: Array[String] = []
	var content: ContentSet = Session.content
	var piece: EquipmentData = content.equipment_piece(str(reward.get("equipment", ""))) if content != null and not str(reward.get("equipment", "")).is_empty() else null
	if piece != null:
		var gear_icon: TextureRect = CardIcons.glyph(IconArt.equipment_texture(piece, icon_px), UIStyle.PARCHMENT, Vector2(icon_px, icon_px))
		if IconArt.has_equipment_icon(piece):
			gear_icon.material = null
		flow.add_child(_chip(gear_icon, "%s (%s)" % [piece.source_name, EquipmentData.slot_name(piece.slot)], font_size, color))
		names.append("equipment:%s" % piece.id)
	var item: ItemData = content.item(str(reward.get("item", ""))) if content != null and not str(reward.get("item", "")).is_empty() else null
	if item != null:
		var item_icon: TextureRect = CardIcons.glyph(IconArt.item_texture(item, icon_px), UIStyle.PARCHMENT, Vector2(icon_px, icon_px))
		if IconArt.has_item_icon(item):
			item_icon.material = null
		flow.add_child(_chip(item_icon, item.display_name, font_size, color))
		names.append("item:%s" % item.id)
	var card: CardData = Session.card_by_id(str(reward.get("card", ""))) if not str(reward.get("card", "")).is_empty() else null
	if card != null:
		flow.add_child(_chip(_card_icon(card, icon_px), card.display_name, font_size, color))
		names.append("card:%s" % card.id)
	var pack: PackData = PackCatalog.find(str(reward.get("pack", ""))) if not str(reward.get("pack", "")).is_empty() else null
	if pack != null:
		flow.add_child(_chip(_pack_icon(pack, icon_px), pack.display_name, font_size, color))
		names.append("pack:%s" % pack.id)
	var gold: int = int(reward.get("gold", 0)) + int(reward.get("replay_gold", 0))
	if gold > 0:
		flow.add_child(_chip(IconArt.glyph_or("ICON-GOLD", CardIcons.ui("coins"), UIStyle.GOLD, icon_px), "+%d gold" % gold, font_size, color))
		names.append("gold")
	if int(reward.get("xp", 0)) > 0:
		flow.add_child(_chip(IconArt.glyph_or("ICON-XP", CardIcons.ui("level_badge"), UIStyle.GOOD, icon_px), "+%d XP" % int(reward["xp"]), font_size, color))
		names.append("xp")
	if reward.get("essence", null) is Dictionary:
		# Paths that pay the same amount share one chip ("1 essence of each Path" with the four icons): four chips made a tall row
		var essence: Dictionary = reward["essence"] as Dictionary
		var by_amount: Dictionary = {}
		for path: Variant in essence.keys():
			if int(essence[path]) > 0:
				by_amount[int(essence[path])] = by_amount.get(int(essence[path]), []) as Array
				(by_amount[int(essence[path])] as Array).append(int(path))
		for amount: Variant in by_amount.keys():
			var paths: Array = by_amount[amount] as Array
			var icons: HBoxContainer = UIKit.hbox(2)
			var words: PackedStringArray = []
			var icon_side: float = icon_px if paths.size() == 1 else icon_px * 0.72
			for path: Variant in paths:
				var kind: Affinity.Type = int(path) as Affinity.Type
				icons.add_child(IconArt.glyph_or(IconArt.essence_id(kind), CardIcons.ui("level_badge"), UIStyle.affinity_color(kind), icon_side))
				words.append(Affinity.display_name(kind))
				names.append("essence:%d" % int(path))
			var what: String = "%d essence of each Path" % int(amount) if paths.size() >= 4 else "%d %s essence" % [int(amount), "/".join(words)]
			flow.add_child(_chip(icons, what, font_size, color))
	if not str(reward.get("text", "")).is_empty():
		flow.add_child(_chip(null, str(reward["text"]), font_size, color))
		names.append("text")
	flow.set_meta("names", names)
	return flow


## What the chips of a row are, in order (see the header).
static func names_of(flow: Control) -> Array[String]:
	var names: Array[String] = []
	if flow != null and flow.has_meta("names"):
		names.assign(flow.get_meta("names") as Array)
	return names


## True when every chip of the row that should have a picture has one with a texture.
static func all_pictured(flow: Control) -> bool:
	if flow == null:
		return false
	for chip: Node in flow.get_children():
		if bool(chip.get_meta("plain", false)):
			continue
		var icon: Node = chip.get_node_or_null(^"Icon")
		if icon == null:
			return false
		if icon is TextureRect and (icon as TextureRect).texture == null:
			return false
	return true


static func _chip(icon: Control, text: String, font_size: int, color: Color) -> HBoxContainer:
	var chip: HBoxContainer = UIKit.hbox(8)
	chip.name = "Chip"
	chip.alignment = BoxContainer.ALIGNMENT_CENTER
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if icon != null:
		icon.name = "Icon"
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(icon)
	else:
		chip.set_meta("plain", true)
	var label: Label = UIKit.label(text, &"", font_size, color)
	label.name = "Name"
	chip.add_child(label)
	return chip


## A pack's art, fitted into a square of `px`.
static func _pack_icon(pack: PackData, px: float) -> Control:
	var holder: Control = Control.new()
	holder.custom_minimum_size = Vector2(px, px)
	var art: PackArt = PackArt.create(pack)
	var scale: float = px / maxf(PackArt.SIZE.x, PackArt.SIZE.y)
	art.scale = Vector2.ONE * scale
	art.position = Vector2(px, px) * 0.5 - PackArt.SIZE * 0.5  # PackArt scales about its own centre
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(art)
	return holder


## A card as a small picture: the whole card, fitted into the height of `px` (a little taller than the other icons so it reads).
static func _card_icon(card: CardData, px: float) -> Control:
	var scale: float = (px * 1.5) / CardView.SIZE.y
	var view: Control = CardView.wrapped(card, scale)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return view
