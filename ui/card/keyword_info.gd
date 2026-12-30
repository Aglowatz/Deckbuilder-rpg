class_name KeywordInfo
extends RefCounted
## Player-facing names and explanations of keywords and card types (tooltips, bold text).

const KEYWORD_TEXT: Dictionary = {
	CardEnums.Keyword.FLYING: ["Flying", "Can only be blocked by units with Flying or Swat."],
	CardEnums.Keyword.SWAT: ["Swat", "Can block units with Flying."],
	CardEnums.Keyword.HUSTLE: ["Hustle", "Can attack and activate the turn it enters."],
	CardEnums.Keyword.WALLFLOWER: ["Wallflower", "Can't attack."],
	CardEnums.Keyword.BULLDOZE: ["Bulldoze", "Excess combat damage beyond the blocker's defense hits the opponent."],
	CardEnums.Keyword.SUCKER_PUNCH: ["Sucker Punch", "Deals combat damage before units without it."],
	CardEnums.Keyword.ONE_TWO_PUNCH: ["One-Two Punch", "Deals both Sucker Punch and regular combat damage."],
	CardEnums.Keyword.TOXIC: ["Toxic", "Any damage this deals to a unit destroys it."],
	CardEnums.Keyword.NOURISH: ["Nourish", "Damage this deals also heals you that much."],
	CardEnums.Keyword.OVERTIME: ["Overtime", "Attacking doesn't activate (exhaust) this unit."],
	CardEnums.Keyword.ELUSIVE: ["Elusive", "Can't be blocked."],
	CardEnums.Keyword.UNTOUCHABLE: ["Untouchable", "Can't be targeted by your opponent's cards."],
	CardEnums.Keyword.UNBREAKABLE: ["Unbreakable", "Can't be destroyed by damage or destroy effects. It can still be Shredded, sent back, or reduced to 0 defense."],
}

## Most explanations a card tooltip lists, so a text-heavy card does not bury the card itself.
const MAX_ENTRIES: int = 5

## Fix pass Nov 4 (Part 1.2): the reminder line for a unit that just entered play (the rule the glossary calls Just Arrived).
const JUST_ARRIVED_REMINDER: String = "Just Arrived: can't attack the turn it enters play."

const GLOSSARY: Dictionary = {
	"Turn": "One turn is both players' turns: the first player goes, then the second, and that is Turn 1 (the battle HUD counts these). 'Your turn' and 'the enemy's turn' are the two halves; a pump 'until the end of your turn' fades when your half ends.",
	"Energy": "What cards cost. Each ready Infrastructure gives 1 energy of its Path, every turn. Energy empties at the end of each turn: it never carries over. Path Resources (Iron, Ingredients, Garbage, Red Tape) are different: they stay on your tray until you use them.",
	"Trap": "Played face-down on your turn, and it stays face-down: the other side sees only its back. It springs by itself whenever its condition is met, on either player's turn; it is shown face-up as it springs, then goes to its owner's Refuse Pile.",
	"Sacrifice": "Some cards ask you to destroy a unit, a Tool or a token of your own. Written as a cost (\"As an additional cost...\", or before a colon), it is paid first: you choose what to give up, and cancelling takes the card back. When an effect asks instead, often the enemy's, you choose which of yours is lost and it can't be cancelled.",
	"Just Arrived": "Can't attack the turn it enters play. It can still block, and units with Hustle ignore it.",
	"Exhaust": "An exhausted card is spent until it refreshes at the start of its controller's turn.",
	"Activate": "Using an ability. Activated abilities can only be used on your own turn.",
	"Shred": "Removed from the game for good.",
	"Reinstate": "A unit card from a Refuse Pile enters the field as a fresh copy: no damage, no buffs or other changes, no Tools. It is ready but Just Arrived, and its \"enters\" abilities happen. Tokens cannot be Reinstated: they never reach a Refuse Pile.",
	"Send back": "Returns a card to its owner's hand. Tokens vanish.",
	"Brawl": "Two units deal damage equal to their attack to each other.",
	"Plate": "The unit becomes a 1/1 Snack token with no abilities. A card that Plates \"target unit\" takes any unit, however big; a card that names a limit (attack 3 or less) takes only the small ones.",
	"Look at a hand": "The cards of that hand are shown to you as cards, enlarged in the middle of the screen, until you click. Nothing moves: they stay in the hand.",
	"Peek": "Look at the top cards of your deck and put any of them on the bottom.",
	"Bury": "The top cards of a deck go to its owner's Refuse Pile.",
	"Processing": "A delayed effect: it resolves at the start of your turn after the listed number of your turns.",
	"Any number": "You choose how many, from none to all you have: a pop-up asks when the card is played, and shows what each amount does. \"Use X\" works the same and needs at least one. A card that says \"use all your...\" takes every one, with no choice.",
	"Buff": "+1/+1 permanently.",
	"Overexert": "Exhaust, and this unit does not refresh next turn.",
	"Eat Garbage": "A cost: pay 1 energy and use a Garbage. Some cards also say \"lose N HP\" - that is a separate, written cost.",
}


static func keyword_name(keyword: CardEnums.Keyword) -> String:
	return str((KEYWORD_TEXT[keyword] as Array)[0])


## Dec 22 (Part C): the words that float over a unit when it is granted a keyword. A KEYWORD_GRANTED event carries the keyword in
## `value` (it used to sit in `amount` only, so the board read 0 and every grant said "Flying"). "" for any other event or a value
## that is no keyword.
static func grant_readout(event: GameEvent) -> String:
	if event == null or event.type != GameEvent.Type.KEYWORD_GRANTED or not KEYWORD_TEXT.has(event.value):
		return ""
	return keyword_name(event.value as CardEnums.Keyword)


## Fable big pass Nov 23 (release plan item 17, the owner's answer of Nov 23): the Path a keyword belongs to, for its colour in
## the Glossary. A keyword belongs to a Path when every one-Path card that carries it is of that Path and no Pathless card
## carries it; a keyword on cards of several Paths (Flying, Swat, Overtime...) belongs to none and keeps the neutral colour.
## Worked out from the card set, so a new card moves it by itself.
static var _keyword_paths: Dictionary = {}


static func keyword_path(keyword: CardEnums.Keyword, content: ContentSet = null) -> Affinity.Type:
	if _keyword_paths.is_empty():
		var source: ContentSet = content if content != null else Session.content
		if source == null:
			return Affinity.Type.NEUTRAL
		_keyword_paths = keyword_paths(source)
	return int(_keyword_paths.get(int(keyword), int(Affinity.Type.NEUTRAL))) as Affinity.Type


## Keyword -> its one Path (NEUTRAL: shared, Pathless or on no one-Path card).
static func keyword_paths(content: ContentSet) -> Dictionary:
	var seen: Dictionary = {}
	for card: CardData in content.all_collectible():
		var own: Array[Affinity.Type] = card.paths()
		if own.size() > 1:
			continue  # a two-Path card says nothing about which of its Paths the keyword is
		var path: int = int(own[0]) if own.size() == 1 else int(Affinity.Type.NEUTRAL)
		for keyword: CardEnums.Keyword in card.keywords:
			if not seen.has(int(keyword)):
				seen[int(keyword)] = {}
			(seen[int(keyword)] as Dictionary)[path] = true
	var result: Dictionary = {}
	for keyword: Variant in KEYWORD_TEXT.keys():
		var paths: Dictionary = seen.get(int(keyword), {}) as Dictionary
		var only: int = int(Affinity.Type.NEUTRAL)
		if paths.size() == 1 and not paths.has(int(Affinity.Type.NEUTRAL)):
			only = int(paths.keys()[0])
		result[int(keyword)] = only
	return result


## The Glossary colour of a keyword's name: its Path's colour, or the neutral gold for a shared one.
static func keyword_color(keyword: CardEnums.Keyword, content: ContentSet = null) -> Color:
	var path: Affinity.Type = keyword_path(keyword, content)
	return UIStyle.GOLD if path == Affinity.Type.NEUTRAL else UIStyle.affinity_text_color(path)


static func keyword_description(keyword: CardEnums.Keyword) -> String:
	return str((KEYWORD_TEXT[keyword] as Array)[1])


## All (name, description, icon id) triples worth explaining for a card: keywords first, then Trap, the mechanics and the resources or tokens its rules text names.
## The icon id is "" when there is none.
static func entries_for(card: CardData) -> Array[Array]:
	var result: Array[Array] = []
	for keyword: CardEnums.Keyword in card.keywords:
		result.append([keyword_name(keyword), keyword_description(keyword), IconArt.keyword_id(keyword)])
	if card.type == CardEnums.CardType.TRAP:
		result.append(["Trap", str(GLOSSARY["Trap"]), IconArt.type_id(CardEnums.CardType.TRAP)])
	var text: String = card.rules_text
	# Dec 17 (Part A, the Beefcake Alarm Clock): a keyword the text hands out ("gets +3/+0, Hustle and Bulldoze") is explained
	# too, as the card's own keywords are. Matched as the cards write it, with its capital letter.
	for keyword: Variant in KEYWORD_TEXT.keys():
		if result.size() >= MAX_ENTRIES:
			break
		var named: String = keyword_name(keyword as CardEnums.Keyword)
		if not card.keywords.has(keyword) and not named.is_empty() and _prefix_word(text, named, "#") != text:
			result.append([named, keyword_description(keyword as CardEnums.Keyword), IconArt.keyword_id(keyword as CardEnums.Keyword)])
	for word: String in IconArt.WORD_IDS.keys():
		if result.size() >= MAX_ENTRIES:
			break
		if GLOSSARY.has(word) and mentions(text, word):
			result.append([word, str(GLOSSARY[word]), str(IconArt.WORD_IDS[word])])
	# Dec 3 (Part A2): "use any number of ..." and "use X ..." explain the "how many?" choice
	if result.size() < MAX_ENTRIES and chooses_amount(text):
		result.append(["Any number", str(GLOSSARY["Any number"]), ""])
	for kind: int in [ResourceKind.Kind.IRON, ResourceKind.Kind.RED_TAPE, ResourceKind.Kind.CONTRACT, ResourceKind.Kind.INGREDIENT, ResourceKind.Kind.GARBAGE]:
		var kind_name: String = ResourceKind.display_name(kind)
		if result.size() < MAX_ENTRIES and _prefix_word(text, kind_name, "#") != text:
			result.append([kind_name, str(ResourceKind.DESCRIPTIONS[kind]), IconArt.resource_id(kind)])
	return result


## Dec 3 (Part A2): true when the text lets the player choose an amount ("use any number of Garbage", "use X Ingredients").
static func chooses_amount(text: String) -> bool:
	var low: String = text.to_lower()
	return low.contains("any number of") or low.contains("any amount of") or text.contains("use X ")


## Card audit (Nov 29 night): true when rules text uses a glossary word, in any of the forms the cards write it in. The match was
## the word as the glossary spells it or all in lower case, so four explanations never showed where they were needed: "Eat
## garbage: ..." at the start of a sentence, "brawls", "two buffs", and "send it back to its owner's hand" (the words apart).
static func mentions(text: String, word: String) -> bool:
	var forms: Array[String] = [word, word.to_lower(), word.substr(0, 1).to_upper() + word.substr(1).to_lower()]
	for form: String in forms.duplicate():
		forms.append(form + "s")
	for form: String in forms:
		if _prefix_word(text, form, "#") != text:
			return true
	if word == "Send back":
		var low: String = text.to_lower()
		return low.contains("back to its owner") or low.contains("back to their owner") or low.contains("sent back")
	return false


## A tooltip heading: the icon (when there is one) and the name in gold.
static func title_row(name: String, icon_id: String, font_size: int) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var icon: TextureRect = IconArt.rect(icon_id, float(font_size) + 6.0) if icon_id != "" else null
	if icon != null:
		row.add_child(icon)
	var title: Label = UIKit.label(name, &"", font_size, UIStyle.GOLD)
	title.add_theme_font_override("font", UIStyle.font_bold())
	row.add_child(title)
	return row


## Turns card rules text into BBCode with keywords in bold gold. With `icon_px` > 0 resource, token and energy words get their small icon in front (IconArt).
static func rules_bbcode(card: CardData, on_dark: bool = false, icon_px: int = 0) -> String:
	var text: String = card.rules_text
	if card.is_infrastructure() and text.is_empty():
		text = "Exhaust: add one %s energy." % UIStyle.affinity_name(card.color)
	var gold: String = (UIStyle.GOLD if on_dark else UIStyle.GOLD.darkened(0.45)).to_html(false)
	var words: Array[String] = ["Trap"]
	for keyword: CardEnums.Keyword in KEYWORD_TEXT.keys():
		words.append(keyword_name(keyword))
	for word: String in words:
		text = _bold_word(text, word, gold)
	if icon_px > 0:
		text = _with_icons(text, card, icon_px)
	return text


## `text` with a small icon before each resource or token word (and before "energy" on Infrastructure); a word whose icon is missing stays plain.
static func _with_icons(text: String, card: CardData, icon_px: int) -> String:
	for code: String in ENERGY_CODES.keys():
		var energy_tag: String = IconArt.bbcode(IconArt.energy_id(ENERGY_CODES[code] as Affinity.Type), icon_px)
		if energy_tag != "":
			text = text.replace(code, energy_tag)
	for word: String in RULES_ICON_WORDS_FIRST:
		var tag: String = IconArt.bbcode(str(IconArt.RULES_WORD_IDS[word]), icon_px)
		if tag != "":
			text = _prefix_word(text, word, tag)
	if card.is_infrastructure():
		var energy: String = IconArt.bbcode("ICON-ENERGY-GENERIC" if card.produces_any else IconArt.energy_id(card.color), icon_px)
		if energy != "":
			text = _prefix_word(text, "energy", energy)
	return text


## Energy written in rules text: "(B)" is a Beefcake energy symbol and so on.
const ENERGY_CODES: Dictionary = {"(B)": Affinity.Type.BEEFCAKE, "(N)": Affinity.Type.NECROCRAT, "(G)": Affinity.Type.GOURMAND, "(R)": Affinity.Type.REFUSEMANCER}


## Overnight Oct 31 - Nov 1 (mid-game critic #5): rules text for a plain label (no icons), with each energy code in words: "Exhaust: add (B)."
## -> "Exhaust: add one Beefcake energy."
static func plain_rules(text: String) -> String:
	const COUNT_WORDS: Array[String] = ["", "one", "two", "three", "four", "five"]
	for code: String in ENERGY_CODES.keys():
		var at: int = text.find(code)
		while at >= 0:
			var run: int = 1
			while text.substr(at + run * code.length(), code.length()) == code:
				run += 1
			var count: String = COUNT_WORDS[run] if run < COUNT_WORDS.size() else str(run)
			var words: String = "%s %s energy" % [count, UIStyle.affinity_name(ENERGY_CODES[code] as Affinity.Type)]
			text = text.substr(0, at) + words + text.substr(at + run * code.length())
			at = text.find(code, at + words.length())
	return text


## Longest words first so "Red Tape" is not split by a shorter match and plurals are not matched twice.
const RULES_ICON_WORDS_FIRST: Array[String] = ["Red Tape", "Ingredients", "Ingredient", "Contracts", "Contract", "Clauses", "Clause", "Irons", "Iron", "Garbage"]


## The rules text with room for the icons (an "M" per icon) so the font-fit measures the real width.
static func measure_text(card: CardData) -> String:
	var text: String = card.rules_text if card.rules_text != "" else (rules_bbcode(card) if card.is_infrastructure() else "")
	for word: String in RULES_ICON_WORDS_FIRST:
		if IconArt.has(str(IconArt.RULES_WORD_IDS[word])):
			text = _prefix_word(text, word, "M")
	for code: String in ENERGY_CODES.keys():
		if IconArt.has(IconArt.energy_id(ENERGY_CODES[code] as Affinity.Type)):
			text = text.replace(code, "M")
	return text


static func _prefix_word(text: String, word: String, prefix: String) -> String:
	var result: String = ""
	var index: int = 0
	while true:
		var found: int = text.find(word, index)
		if found < 0:
			result += text.substr(index)
			break
		var end: int = found + word.length()
		var before_ok: bool = found == 0 or not _is_word_char(text[found - 1])
		var after_ok: bool = end >= text.length() or not _is_word_char(text[end])
		result += text.substr(index, found - index)
		result += (prefix + word) if before_ok and after_ok else word
		index = end
	return result


static func _bold_word(text: String, word: String, color_hex: String) -> String:
	# Whole-word replace without RegEx (plain string scan).
	var result: String = ""
	var index: int = 0
	while true:
		var found: int = text.find(word, index)
		if found < 0:
			result += text.substr(index)
			break
		var end: int = found + word.length()
		var before_ok: bool = found == 0 or not _is_word_char(text[found - 1])
		var after_ok: bool = end >= text.length() or not _is_word_char(text[end])
		result += text.substr(index, found - index)
		if before_ok and after_ok:
			result += "[b][color=#%s]%s[/color][/b]" % [color_hex, word]
		else:
			result += word
		index = end
	return result


static func _is_word_char(character: String) -> bool:
	return character.to_lower() != character.to_upper() or character.is_valid_int() or character == "_"
