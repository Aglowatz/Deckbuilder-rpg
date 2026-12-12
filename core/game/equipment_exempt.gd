class_name EquipmentExempt
extends RefCounted
## Dec 12 (Part A): units the player's equipment never touches. Grandmaster Flex (the token T-15: the House of Gains ally and the
## castle ally, the same token re-dressed) is his own man: he fights beside you, he does not wear your gear. The owner saw him far
## above 3/5: the Gainlands' Pump It Up (+1 attack), the House of Gains' Home Gym (+1 attack) and every "your units get..." piece of
## equipment stacked on him.
## What passes him by: equipment and item sources' STAT_CHANGE, GRANT_KEYWORD_TO_UNITS and CANNOT_BLOCK (`ModifierSet.gear`).
## What still reaches him: the zone's effects, the fight's rules, boons, cards and resources (Iron), allies' help.
## Kept as a rule in code, not a field on the card, so a re-import of the token sheet cannot drop it.

const IDS: Dictionary = {"T-15": true}
## The line on his card and in his battle tooltip.
const LINE: String = "Not affected by equipment."
const TOOLTIP_TITLE: String = "Not affected by equipment"
const TOOLTIP_TEXT: String = "Your equipment's bonuses for your units pass him by. The zone's effects, the fight's rules and cards still reach him."


static func is_exempt(card: CardData) -> bool:
	return card != null and IDS.has(card.id)
