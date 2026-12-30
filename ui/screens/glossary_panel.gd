class_name GlossaryPanel
extends PanelContainer
## Overnight Oct 23, Part 5: the Glossary page of the pause menu - every keyword, resource, status, card type and rule icon in plain
## words, one tab each. The texts come from the same places the battle's tooltips use (KeywordInfo, ResourceKind.DESCRIPTIONS), plus
## the statuses and rule colours explained here.

signal closed

const TABS: Array[String] = ["Keywords", "Resources", "Statuses", "Card types", "Rule icons", "Zones", "Terms", "Tips"]

const STATUSES: Array[Array] = [
	["Exhausted", "Spent for this turn: it attacked, used an ability or entered exhausted. It can't attack or block until it refreshes at the start of its controller's turn. Some effects make it skip one refresh."],
	["Just Arrived", "Can't attack the turn it enters play. It can still block, and units with Hustle ignore it."],
	["Red Tape (-2/-0)", "A Necrocrat Resource used on a unit: -2 attack until the start of its user's next turn, so it stays shrunk through the other side's turn. Hover the unit to see how long is left."],
	["Until the end of your turn", "A pump that fades when the turn it was made in ends: yours for Iron's +1/+1, the enemy's for a trap that fired on theirs. One turn is both players' turns; 'your turn' is your half of it."],
	["Buff", "+1/+1 for good, for as long as the unit stays on the field. Several buffs stack."],
	["The fight's rules", "Some fights give one side's units extra stats (\"its units get +1/+1\"). Hover a unit to see what it gets from the rules, rule by rule, and what it gets from equipment."],
	["Token", "Everything on the table that is not a card and not a Resource: a unit made by an effect (a Rat, a Golem, a token copy) and a Contract. A card that says \"token\" means any of these, and never a Resource. When a token leaves the table it is gone for good."],
	["Equipped", "A Tool attached to a unit gives its bonus for as long as it stays attached."],
	["Top card of your deck", "The card you draw next. Nobody sees it, unless a piece of equipment says you can (the Dealer's Visor): then it lies face up on your draw pile for the whole duel, and changes whenever you draw, shuffle or put a card back on top. Your opponent never sees it."],
	["Shield", "Some bosses absorb the next few points of damage dealt to them. Hover their portrait to see it."],
	["Can't block", "The unit can't be declared as a blocker (for good, or this turn only)."],
]

const CARD_TYPES: Array[Array] = [
	["Infrastructure", "One per turn. Gives energy every turn; a basic Infrastructure also makes its Path's Resource when it enters. Basic Infrastructure is unlimited; special Infrastructure is collected from packs, rewards and shops: own up to 3 copies like any card, deck limits by rarity."],
	["Unit", "Stays on the field. Attacks, blocks, and is destroyed when its damage reaches its defense."],
	["Spell", "Resolves once, then goes to the Refuse Pile."],
	["Trap", "Set face-down on your turn. It springs by itself whenever its condition is met, on either player's turn (a trap that watches your own units can spring on your own turn). You see the enemy's traps only as card backs."],
	["Tool", "Stays on the table. Its ability attaches it to one of your units, which then gets its bonus."],
	["Wonder", "A permanent with an ongoing effect. It stays until something destroys it."],
	["Resource", "Iron, Red Tape, Ingredients and Garbage, in their own tray. A Resource waits until a card or its own ability spends it. Resources are not tokens and not cards. (A Contract sits in the same tray but is a token.)"],
]

const RULE_ICONS: Array[Array] = [
	["Red icons", "A rule that helps the enemy or binds you: \"its units get +1/+1\", \"you take 1 damage each turn\". It applies to the enemy only unless it says otherwise."],
	["Green icons", "A rule on your side: a boon from a dungeon, an ally's help."],
	["Gold icons", "A rule for both sides: the zone's buff and debuff, a dungeon's rules (Overgrowth, Rot...)."],
	["Amber icons", "A boss's or elite's scripted events: what CAN happen during the fight (\"at half health...\", \"on its 5th turn...\"). Each happens once. A timed one is announced the turn before. Once it has happened the icon dims."],
	["Where they are", "Under the enemy's portrait in battle, on the dungeon map's node info and in the brief before a fight. Hover an icon for its text; click one for the full list."],
	["What is never shown", "The enemy's next move. Rules and scripted events are announced; what the AI plans is not."],
]

var _tab_bar: HBoxContainer
var _list: VBoxContainer
var _current: int = 0


static func make() -> GlossaryPanel:
	var panel: GlossaryPanel = GlossaryPanel.new()
	panel.name = "GlossaryPanel"
	panel.theme_type_variation = &"DarkPanel"
	panel.custom_minimum_size = Vector2(980, 760)
	panel._build()
	return panel


func _build() -> void:
	GlassTheme.apply(self)  # Fable Nov 20 day (Part 2)
	var column: VBoxContainer = UIKit.vbox(10)
	add_child(column)
	if GlassTheme.available():
		column.add_child(GlassTheme.strip())
	var head: HBoxContainer = UIKit.hbox(10)
	column.add_child(head)
	var title_icon: TextureRect = IconArt.rect("ICON-UI-GLOSSARY", FeatsPanel.HEADING_ICON_PX)  # art import Oct 31
	if title_icon != null:
		title_icon.name = "GlossaryIcon"
		head.add_child(title_icon)
	head.add_child(UIKit.label("Glossary", &"HeadingLabel", 36))
	head.add_child(UIKit.filler())
	var back: FancyButton = FancyButton.make("Back", &"GhostButton", Vector2(140, 44))
	back.name = "GlossaryBack"
	back.pressed.connect(func() -> void: closed.emit())
	head.add_child(back)
	_tab_bar = UIKit.hbox(8)
	column.add_child(_tab_bar)
	for index: int in range(TABS.size()):
		var tab: FancyButton = FancyButton.make(TABS[index], &"GhostButton", Vector2(0, 40))
		tab.name = "Tab_%s" % TABS[index].replace(" ", "_")
		tab.add_theme_font_size_override("font_size", 19)
		tab.toggle_mode = true  # the chosen tab is the lit pane (it used to be the only one not faded)
		var which: int = index
		tab.pressed.connect(func() -> void: show_tab(which))
		_tab_bar.add_child(tab)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(940, 620)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	GlassTheme.style_scroll(scroll)
	column.add_child(scroll)
	_list = UIKit.vbox(10)
	_list.custom_minimum_size = Vector2(910, 0)
	scroll.add_child(_list)
	show_tab(0)


func show_tab(index: int) -> void:
	_current = clampi(index, 0, TABS.size() - 1)
	for i: int in range(_tab_bar.get_child_count()):
		var tab: FancyButton = _tab_bar.get_child(i) as FancyButton
		tab.button_pressed = i == _current
		if not GlassTheme.available():
			tab.modulate = Color(1, 1, 1, 1) if i == _current else Color(1, 1, 1, 0.6)
	for child: Node in _list.get_children():
		child.queue_free()
	for entry: Array in entries(_current):
		var row: HBoxContainer = _row(str(entry[0]), str(entry[1]), str(entry[2]) if entry.size() > 2 else "")
		# Fable big pass Nov 23 (plan item 17): a keyword that belongs to one Path is written in that Path's colour
		if TABS[clampi(_current, 0, TABS.size() - 1)] == "Keywords":
			_colour_keyword(row, str(entry[0]))
		_list.add_child(row)


func current_tab() -> int:
	return _current


## The [title, text, icon id] rows of one tab.
static func entries(index: int) -> Array[Array]:
	var result: Array[Array] = []
	match TABS[clampi(index, 0, TABS.size() - 1)]:
		"Keywords":
			for keyword: Variant in KeywordInfo.KEYWORD_TEXT.keys():
				var pair: Array = KeywordInfo.KEYWORD_TEXT[keyword] as Array
				result.append([str(pair[0]), str(pair[1]), IconArt.keyword_id(keyword as CardEnums.Keyword)])
		"Resources":
			for kind: Variant in ResourceKind.DESCRIPTIONS.keys():
				result.append([ResourceKind.display_name(kind as ResourceKind.Kind), str(ResourceKind.DESCRIPTIONS[kind]), ""])
		"Statuses":
			for entry: Array in STATUSES:
				result.append([entry[0], entry[1], ""])
		"Card types":
			for entry: Array in CARD_TYPES:
				result.append([entry[0], entry[1], ""])
		"Rule icons":
			for entry: Array in RULE_ICONS:
				result.append([entry[0], entry[1], ""])
		"Zones":  # Fixes Oct 25, Part 8: rival Paths and each zone's buff and debuff, with the real numbers (PathDirection)
			for entry: Array in PathDirection.glossary_entries():
				result.append([entry[0], entry[1], ""])
			for entry: Array in CapitalDebuffs.glossary_entries():  # Overnight Nov 7-8, Part 1.6
				result.append([entry[0], entry[1], ""])
		"Terms":
			for term: Variant in KeywordInfo.GLOSSARY.keys():
				result.append([str(term), str(KeywordInfo.GLOSSARY[term]), ""])
			# Fable Nov 12c (A3): the deck's copy rule, with the caps at the player's level
			result.append(["Copies of a card", CopyCaps.rule_text(Session.profile.level if Session.profile != null else 1), ""])
			# Fable Nov 21: the two words the owner renamed or added
			result.append(["Pathless", "A card that walks no Path (it used to be called Colorless). Any deck may hold it, and its cost can be paid with energy of any Path.", ""])
			var open: bool = Session.flag(MultiPathLock.FLAG_UNLOCKED)
			result.append([MultiPathLock.RULE_TITLE, MultiPathLock.unlocked_text() if open else MultiPathLock.rule_text(), ""])
			# Fable Nov 21 review (Part 4.3): the two rules added since Nov 17 that the glossary did not name
			result.append(["Essence", essence_text(), ""])
			result.append(["Resting places", resting_text(), ""])
			# Nov 28 (Part A.2): what the marks over people in the towns and zones mean
			result.append(["Marks over people", MARKS_TEXT, ""])
		"Tips":  # Dec 30 (Part B): the tips catalogue - every first-time tip of the game, to read again at any time
			for entry: Array in TipCatalogue.entries():
				result.append([entry[0], entry[1], ""])
	return result


## Nov 28 (Part A.2): the marks over people's heads, in their order of priority (only one shows at a time).
const MARKS_TEXT: String = "A golden ? : a quest ready to hand in. A golden ! : a quest on offer. A small speech bubble (only when you are close): someone to chat with - bright and bobbing while they have something you have not heard yet, dimmed once you have heard it all. Shops and services keep their own signs."



## What becomes of a copy beyond the three you may own, and what Auntie Alembic does with it (the numbers are the rules' own).
static func essence_text() -> String:
	return "A copy of a card beyond the %d you can own is not kept: it becomes essence of its Path (a Pathless card becomes gold), and a notice says so. Each Path holds at most %d essence. Auntie Alembic in Crosspath brews one random two-Path card from %d essence of each of the two Paths and %d gold." % [
		CopyCaps.absolute_max(), Alchemy.ESSENCE_CAP_PER_PATH, Alchemy.MIN_ESSENCE_PER_PATH, Alchemy.GOLD_COST]


## The dungeons' heal rooms since Nov 21: a choice with a price, never a full heal (the cave and the castle keep theirs).
static func resting_text() -> String:
	return "Your HP is not restored between the fights of a dungeon. A dungeon's resting place offers a choice: heal 5 HP for a price (gold, a card out of your deck for this run, or a drawback in your next fight), or walk on. Only the Forgotten Cave and Primm's Castle still have a room that heals you in full."


## The heading of a keyword's row in its Path's colour (shared keywords keep the neutral gold) with the Path named beside it.
func _colour_keyword(row: HBoxContainer, title: String) -> void:
	for keyword: Variant in KeywordInfo.KEYWORD_TEXT.keys():
		if KeywordInfo.keyword_name(keyword as CardEnums.Keyword) != title:
			continue
		var path: Affinity.Type = KeywordInfo.keyword_path(keyword as CardEnums.Keyword)
		var head: Label = row.find_child("Head", true, false) as Label
		if head == null or path == Affinity.Type.NEUTRAL:
			return
		head.add_theme_color_override("font_color", KeywordInfo.keyword_color(keyword as CardEnums.Keyword))
		head.text = "%s   (%s)" % [title, Affinity.display_name(path)]
		head.set_meta(&"keyword_path", int(path))
		return


func _row(title: String, text: String, icon_id: String) -> HBoxContainer:
	var row: HBoxContainer = UIKit.hbox(12)
	if not icon_id.is_empty() and IconArt.has(icon_id):
		row.add_child(IconArt.rect(icon_id, 34.0))
	var box: VBoxContainer = UIKit.vbox(2)
	var head: Label = UIKit.label(title, &"", 22, UIStyle.GOLD)
	head.name = "Head"
	head.add_theme_font_override("font", UIStyle.font_bold())
	box.add_child(head)
	var body: Label = UIKit.label(text, &"", 19, UIStyle.PARCHMENT)  # long reading on dark glass: a size up, and room between lines
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_constant_override("line_spacing", 3)
	body.custom_minimum_size = Vector2(820, 0)
	box.add_child(body)
	row.add_child(box)
	return row
