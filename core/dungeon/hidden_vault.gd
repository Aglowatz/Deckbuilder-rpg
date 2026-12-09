class_name HiddenVault
extends RefCounted
## Dec 8 (Part D2, the owner): Crosspath's hidden vault (the Sealed Vault the old lever unlocks) pays ONE random Epic card of the player's
## STARTING Path. It is the one exception to the rule that rewards do not lean on the starting Path: a tutorial-stage reward the owner asked
## for. Paid once (the saved flag `vault_opened`, as before: a save that already opened the vault is not paid again). Pure rules.

const FLAG_OPENED: StringName = &"vault_opened"
## What the vault held before (Protein Farts): the fallback when a Path has no Epic to give.
const FALLBACK_CARD: String = "B-27"
const LEVER_TEXT: String = "The hidden vault unlocks."


## The Epics the vault may give for `path`: that Path's own single-Path Epic cards a player can normally get (no tokens, no enemy-only
## cards, no cards locked behind another reward), in id order.
static func epic_pool(content: ContentSet, path: Affinity.Type) -> Array[CardData]:
	var pool: Array[CardData] = []
	if content == null or path == Affinity.Type.NEUTRAL:
		return pool
	for card: CardData in content.cards.values():
		if card == null or card.is_token or card.rarity != CardEnums.Rarity.EPIC:
			continue
		if card.paths().size() != 1 or not card.is_on_path(path):
			continue
		if CardAvailability.kind_of(card) != CardAvailability.Kind.GENERAL:
			continue
		pool.append(card)
	pool.sort_custom(func(a: CardData, b: CardData) -> bool: return a.id < b.id)
	return pool


## One of the pool at random; a card the player does not own yet when there is one (`owned`: card id -> copies).
static func pick(content: ContentSet, path: Affinity.Type, rng: RandomNumberGenerator, owned: Dictionary = {}) -> CardData:
	var pool: Array[CardData] = epic_pool(content, path)
	if pool.is_empty():
		return content.card(FALLBACK_CARD) if content != null else null
	var fresh: Array[CardData] = []
	for card: CardData in pool:
		if int(owned.get(card.id, 0)) <= 0:
			fresh.append(card)
	var from: Array[CardData] = fresh if not fresh.is_empty() else pool
	return from[rng.randi() % from.size()] if rng != null else from[0]
