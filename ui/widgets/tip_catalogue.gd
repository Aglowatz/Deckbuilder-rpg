class_name TipCatalogue
extends RefCounted
## Dec 30 (Parts A and B): the tips catalogue. Every first-time tip of the game in one list: the battle's coach bubbles
## (`TutorialLayer.STEPS`) and the first-visit tips of the screens (`TipPanel.show_once`). The Glossary's Tips page shows it, the
## tip check (`tools/tip_check_tool.gd`) walks it, and a test makes sure a new tip is added here.

## The first-visit tips of the screens: the save flag that marks each as seen, and its title.
const SCREEN_TIPS: Array[Array] = [
	[&"tip_map", "The dungeon map"],
	[&"tip_deck", "Building a deck"],
	[&"tip_vendor", "Buying cards"],
	[&"tip_equipment_vendor", "Buying equipment"],
	[&"tip_item_vendor", "Buying items"],
	[&"tip_packs", "Opening packs"],
	[&"tip_sleeves", "Card sleeves"],
	[&"tip_capital_debuffs", "The Capital's broken services"],
]


## Every tip as [title, text in plain words].
static func entries() -> Array[Array]:
	var result: Array[Array] = TutorialLayer.catalogue()
	for tip: Array in SCREEN_TIPS:
		result.append([str(tip[1]), TutorialLayer.plain(screen_text(tip[0] as StringName))])
	return result


## The words of a screen's first-visit tip.
static func screen_text(flag: StringName) -> String:
	match flag:
		&"tip_map":
			return DungeonMapScreen.map_tip_text()
		&"tip_deck":
			var paths: int = DeckValidator.max_colors(Session.profile) if Session.profile != null else 1
			return DeckbuilderScreen.tip_text(DeckValidator.min_deck_size(), paths)
		&"tip_vendor":
			return VendorScreen.TIP_TEXT
		&"tip_equipment_vendor":
			return EquipmentVendorScreen.TIP_TEXT
		&"tip_item_vendor":
			return ItemVendorScreen.TIP_TEXT
		&"tip_packs":
			return PacksScreen.TIP_TEXT
		&"tip_sleeves":
			return SleevePicker.SLEEVE_TIP_TEXT
		&"tip_capital_debuffs":
			return CapitalDebuffs.tutorial_text(Session.flags)
	return ""
