class_name StatusInfo
extends RefCounted
## Overnight Oct 23, Part 5: what is happening to one card on the table right now, in plain words, for the battle's tooltip box -
## exhausted (and "skips its next refresh"), Red Tape and other changes that last until a turn (with turns left), until-end-of-turn
## pumps (Iron), permanent buffs, the fight's rules on its stats, granted keywords, attached Tools, tokens, protection. Reads core
## state only; each entry is [title, text] like KeywordInfo's.


static func entries(game: GameState, card: CardInstance) -> Array[Array]:
	var result: Array[Array] = []
	if game == null or card == null:
		return result
	var on_field: bool = game.players[card.owner].field.has(card)
	if card.is_token() and card.data.is_unit():
		result.append(["Token", "A unit made by an effect, not drawn from a deck. It plays like any unit; when it leaves the field it is gone for good (no Refuse Pile)."])
	if card.data.is_unit() and EquipmentExempt.is_exempt(card.data):  # Dec 12 (Part A): Grandmaster Flex
		result.append([EquipmentExempt.TOOLTIP_TITLE, EquipmentExempt.TOOLTIP_TEXT])
	if not on_field:
		return result
	if card.exhausted and card.data.is_unit():
		var text: String = "Spent this turn (it attacked, used an ability or entered exhausted). An exhausted unit can't attack or block; it refreshes at the start of its controller's turn."
		if card.skip_refresh > 0:
			text += " It will skip its next refresh."
		result.append(["Exhausted", text])
	for change: Dictionary in card.lingering:
		var atk: int = int(change.get("atk", 0))
		var def: int = int(change.get("def", 0))
		var until: int = int(change.get("player", 0))
		var whose: String = "your" if until == 0 else "the enemy's"
		var left: int = _turn_starts_until(game, until)
		var name: String = "Red Tape" if atk < 0 and def == 0 else "Lingering change"
		result.append([name, "%s until the start of %s next turn (%d turn%s left)." % [_stats(atk, def), whose, left, "" if left == 1 else "s"]])
	if card.temp_attack != 0 or card.temp_defense != 0:
		result.append(["Until end of turn", "%s until the end of this turn (Iron and other pumps)." % _stats(card.temp_attack, card.temp_defense)])
	if card.attack_bonus != 0 or card.defense_bonus != 0:
		var buffed: String = " (%d buff%s)" % [card.buffs, "" if card.buffs == 1 else "s"] if card.buffs > 0 else ""
		result.append(["Changed for good", "%s for as long as it stays on the field%s." % [_stats(card.attack_bonus, card.defense_bonus), buffed]])
	if card.data.is_unit():
		result.append_array(stat_sources(game, card))
	# Nov 18 day (Part 1.2): every keyword the unit has that is not printed - granted, this turn only, or from a Tool / aura - with its source.
	if card.data.is_unit():
		for entry: Dictionary in game.granted_keywords_of(card):
			var keyword: CardEnums.Keyword = entry["keyword"] as CardEnums.Keyword
			if not KeywordInfo.KEYWORD_TEXT.has(keyword):
				continue
			result.append([CardView.granted_title(entry), KeywordInfo.keyword_description(keyword)])
	var tools: Array[CardInstance] = game.attached_tools(card)
	if not tools.is_empty():
		var names: PackedStringArray = []
		for tool_card: CardInstance in tools:
			names.append(tool_card.data.display_name)
		result.append(["Equipped", "%s attached. A Tool's bonus lasts while it stays attached." % ", ".join(names)])
	if card.protected_until_turn > game.turn:
		result.append(["Protected", "Can't be damaged or targeted for now."])
	if card.cannot_block or card.temp_cannot_block:
		result.append(["Can't block", "This unit can't block%s." % (" this turn" if card.temp_cannot_block and not card.cannot_block else "")])
	return result


const RULES_TITLE: String = "The fight's rules"
const GEAR_TITLE: String = "Your equipment"
const FOE_GEAR_TITLE: String = "The enemy's equipment"


## Dec 16 (Part B4): what the fight's rules and the owner's equipment do to this unit's stats, each total with its sources by name
## ("+2/+1 from the rules of this fight: Compostella's Handful of Earth +1/+1, Stolen Seasoning +1/+0."). Until today both were one
## number called "the rules of this fight", so two +1 attack pieces of gear read as a boon counted twice.
static func stat_sources(game: GameState, card: CardInstance) -> Array[Array]:
	var result: Array[Array] = []
	var rules: Vector2i = Vector2i.ZERO
	var gear: Vector2i = Vector2i.ZERO
	var rule_names: PackedStringArray = []
	var gear_names: PackedStringArray = []
	for line: Dictionary in game.players[card.owner].modifiers.stat_breakdown_for(card.data):
		var bonus: Vector2i = line["bonus"] as Vector2i
		var words: String = "%s %s" % [str(line["name"]), _stats(bonus.x, bonus.y)]
		if bool(line["gear"]):
			gear += bonus
			gear_names.append(words)
		else:
			rules += bonus
			rule_names.append(words)
	# a rule that resets every unit's printed stats (Primm's Standardization: 3/3) comes first: the bonuses below stack on that
	for player: PlayerState in game.players:
		for modifier: Modifier in player.modifiers.modifiers:
			if modifier.kind == Modifier.Kind.STANDARDIZE_UNITS and result.is_empty():
				result.append([modifier.label if not modifier.label.is_empty() else "Standardization", "Every unit counts as %d/%d in this fight, whatever is printed on it. Bonuses are added to that." % [modifier.value, modifier.value2]])
	if not rule_names.is_empty():
		result.append([RULES_TITLE, "%s from the rules of this fight (the icons under the portraits): %s." % [_stats(rules.x, rules.y), ", ".join(rule_names)]])
	if not gear_names.is_empty():
		result.append([GEAR_TITLE if card.owner == 0 else FOE_GEAR_TITLE, "%s from equipment: %s." % [_stats(gear.x, gear.y), ", ".join(gear_names)]])
	return result


## "-2/-0", "+1/+1", "+0/+2": a zero takes the other number's sign, as the cards write it.
static func _stats(atk: int, def: int) -> String:
	var atk_minus: bool = atk < 0 or (atk == 0 and def < 0)
	var def_minus: bool = def < 0 or (def == 0 and atk < 0)
	return "%s%d/%s%d" % ["-" if atk_minus else "+", absi(atk), "-" if def_minus else "+", absi(def)]


## How many turn starts until `player`'s next turn begins: 1 when that is the very next turn.
static func _turn_starts_until(game: GameState, player: int) -> int:
	return 1 if game.active != player else 2
