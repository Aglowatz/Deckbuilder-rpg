class_name HousePick
extends RefCounted
## Nov 29 (Part B.3, Octavia's puzzle table 5, "All In"): "on his turn, Hal destroys a random non-Infrastructure card you control".
## A puzzle must play the same way every time, so the pick only LOOKS random: it is dealt from a fixed shuffle.
##
## The rule (the "Before the fight" panel says it in words):
##   - the cards that can be picked are every card the player has in play that is not Infrastructure - units (tokens too), Tools,
##     Wonders and set traps - counted in the order they came into play (traps after the rest); Infrastructure, Resources and the
##     hand are never touched;
##   - on Hal's Nth turn the shuffle names one place in that count: `index(seed, N, how many)`. The same turn with the same number
##     of cards in play always loses the card in the same place, in every bout, whatever the game's own dice do;
##   - the card is destroyed as any effect would destroy it (a unit dies and its death triggers fire; an Unbreakable unit shrugs it
##     off; a Tool, Wonder or trap goes to the Refuse Pile). An empty table loses nothing.
## Carried by `Modifier.Kind.HOUSE_PICK_DESTROY` on Hal's seat (value = how many cards a turn, value2 = the shuffle's seed), fired by
## `GameState` with the owner's other start-of-turn effects, before his Pit Boss arrives.


## The cards `player` controls that the house may pick, in counting order.
static func pool(player: PlayerState) -> Array[CardInstance]:
	var cards: Array[CardInstance] = []
	for card: CardInstance in player.field:
		if not card.data.is_infrastructure():
			cards.append(card)
	for card: CardInstance in player.traps:
		cards.append(card)
	return cards


## The place the fixed shuffle names on the owner's `turn` (1 = his first) among `count` cards: 0 .. count - 1 (-1 for none).
## Whole-number mixing only, so it is the same on every machine and in every bout.
static func index(shuffle_seed: int, turn: int, count: int) -> int:
	if count <= 0:
		return -1
	var x: int = (shuffle_seed * 2654435761 + turn * 40503 + 12345) & 0x7fffffff
	x = (((x >> 13) ^ x) * 1274126177) & 0x7fffffff
	x = ((x >> 16) ^ x) & 0x7fffffff
	return x % count


## The card the house picks from `victim`'s side on the owner's `turn` (null when there is none).
static func pick(state: GameState, victim: int, shuffle_seed: int, turn: int) -> CardInstance:
	var cards: Array[CardInstance] = pool(state.players[victim])
	var at: int = index(shuffle_seed, turn, cards.size())
	return cards[at] if at >= 0 else null


## The start of the owner's turn: `modifier.value` picks (each from what is left), announced in the battle's event line.
static func resolve(state: GameState, owner: int, modifier: Modifier) -> void:
	var victim: int = 1 - owner
	for step: int in range(maxi(1, modifier.value)):
		if state.is_over():
			return
		var card: CardInstance = pick(state, victim, modifier.value2 + step * 7919, state.players[owner].turns_taken)
		if card == null:
			return
		var label: String = modifier.label if not modifier.label.is_empty() else "The house"
		var gone: bool = state.destroy_controlled(card)
		state.emit_event(GameEvent.Type.SCRIPT_WARNING, owner, card.uid, 0, 0, 0, ("%s: %s is off the table." if gone else "%s: %s is called, and will not go.") % [label, card.data.display_name])
