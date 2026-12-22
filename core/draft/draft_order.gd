class_name DraftOrder
extends RefCounted
## Dec 22 (Part D): the order cards are laid out in when the player chooses among them on the Draft Table (a pick of three, the
## prize after a fight, the Trade Counter, the keep-one screen): by rarity, highest first (Legendary, Epic, Uncommon, Common).
## Within a rarity, a card that cannot be kept yet ("Not unlocked yet") goes last, then by cost (generic energy plus pips), then
## by name; ties keep the order they came in, so the result is stable.

## Highest first.
const RARITY_ORDER: Array[CardEnums.Rarity] = [CardEnums.Rarity.LEGENDARY, CardEnums.Rarity.EPIC, CardEnums.Rarity.UNCOMMON, CardEnums.Rarity.COMMON]


## 0 for Legendary ... 3 for Common; a card that is missing goes after everything.
static func rank(card: CardData) -> int:
	if card == null:
		return RARITY_ORDER.size()
	var at: int = RARITY_ORDER.find(card.rarity)
	return at if at >= 0 else RARITY_ORDER.size()


static func cost(card: CardData) -> int:
	return card.generic_cost + card.colored_pips.size() if card != null else 0


## The positions of `cards` in the order they are shown. `locked[i]` is true for a card that cannot be kept yet (an empty or
## short array means none is).
static func positions(cards: Array[CardData], locked: Array[bool] = [] as Array[bool]) -> Array[int]:
	var rows: Array[Dictionary] = []
	for index: int in range(cards.size()):
		var card: CardData = cards[index]
		rows.append({"index": index, "rank": rank(card), "locked": 1 if index < locked.size() and locked[index] else 0, "cost": cost(card),
			"name": card.display_name.to_lower() if card != null else ""})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		for key: String in ["rank", "locked", "cost"]:
			if int(a[key]) != int(b[key]):
				return int(a[key]) < int(b[key])
		if str(a["name"]) != str(b["name"]):
			return str(a["name"]) < str(b["name"])
		return int(a["index"]) < int(b["index"]))
	var order: Array[int] = []
	for row: Dictionary in rows:
		order.append(int(row["index"]))
	return order
