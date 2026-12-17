class_name OwnedLabel
extends RefCounted
## Dec 17 (Part D): the line under an enlarged prize card that says how many copies the player already owns: "You own 1/3".
## The number after the slash is the DECK limit of that card at the player's level (`CopyCaps.for_card`: Common 3, rarer cards
## start at 2 or 1 and rise with the level), as the owner asked: a Legendary reads "You own 1/1" early on.
## At the limit the line turns amber and says what one more copy would do:
## - fewer than 3 owned (`CopyCaps.own_cap`): the copy is kept, for when a level raises the limit;
## - 3 owned: the copy is not kept, it becomes essence (or gold for a Pathless card: `Essence`).
## Pure text: the screens ask `text` / `is_max` and draw it (`OwnedCaption`).

const PREFIX: String = "You own"
const KEPT: String = "An extra copy is kept for when your level raises the deck limit."


## "" for a card that has no count (basic Infrastructure, tokens, nothing).
static func text(card: CardData, owned: int, level: int) -> String:
	if card == null or card.is_token or card.is_unlimited():
		return ""
	var have: int = clampi(owned, 0, CopyCaps.own_cap(card))
	var words: String = "%s %d/%d" % [PREFIX, have, CopyCaps.for_card(card, level)]
	if not is_max(card, owned, level):
		return words
	return "%s: max. %s" % [words, extra_copy_text(card) if have >= CopyCaps.own_cap(card) else KEPT]


## True when one more copy could not go in a deck now (the amber line).
static func is_max(card: CardData, owned: int, level: int) -> bool:
	return card != null and not card.is_token and not card.is_unlimited() and owned >= mini(CopyCaps.for_card(card, level), CopyCaps.own_cap(card))


## What an extra copy becomes: "An extra copy becomes 4 Beefcake essence." / "... 25 gold."
static func extra_copy_text(card: CardData) -> String:
	var conversion: Dictionary = Essence.conversion(card)
	var gold: int = int(conversion.get("gold", 0))
	if gold > 0:
		return "An extra copy becomes %d gold." % gold
	var parts: PackedStringArray = []
	var essence: Dictionary = conversion.get("essence", {}) as Dictionary
	for path: Variant in essence.keys():
		parts.append("%d %s" % [int(essence[path]), Affinity.display_name(int(path) as Affinity.Type)])
	return "An extra copy becomes %s essence." % " and ".join(parts)
