class_name GameEvent
extends RefCounted
## One typed entry in the game's event log. The future UI animates purely from these.
## `card` is a card uid, `other` is a card uid or a Targets ref, `amount` is a delta or
## count, `value` is a resulting total (e.g. new HP).

enum Type {
	GAME_STARTED,
	HAND_SMOOTHED,
	MULLIGAN_TAKEN,
	HAND_KEPT,
	TURN_STARTED,
	PHASE_CHANGED,
	CARD_DRAWN,
	CARD_TOSSED,
	CARD_BURIED,
	INFRASTRUCTURE_PLAYED,
	ENERGY_SPENT,
	CARD_PLAYED,
	PERMANENT_ENTERED,
	TRAP_SET,
	TRAP_TRIGGERED,
	ABILITY_ACTIVATED,
	EFFECT_TRIGGERED,
	ATTACKERS_DECLARED,
	BLOCKER_ASSIGNED,
	DAMAGE_DEALT,
	HP_CHANGED,
	UNIT_DIED,
	CARD_SENT_BACK,
	TOKEN_CREATED,
	STATS_CHANGED,
	KEYWORD_GRANTED,
	DAMAGE_HEALED,
	DAMAGE_CLEARED,
	PLAYER_LOST,
	GAME_OVER,
	## Brief 14. `card` = the resource card uid, `amount` = how many were created, `value` = the ResourceKind.
	RESOURCE_CREATED,
	RESOURCE_USED,
	RESOURCE_REMOVED,
	ENERGY_ADDED,
	GARBAGE_EATEN,
	UNIT_ATTACHED,
	CARD_SHREDDED,
	CONTROL_CHANGED,
	UNIT_PLATED,
	PROCESSING_STARTED,
	PROCESSING_RESOLVED,
	COIN_FLIPPED,
	CARD_BURIED_FROM_DECK,
	UNIT_REINSTATED,
	BRAWL,
	PEEKED,
	UNIT_EXHAUSTED,
	UNIT_COPIED,
	CARD_TO_HAND,
	INFRASTRUCTURE_ENTERED,
	## Overnight Oct 23 (EncounterScripts): a scripted boss/elite event fired (player = its owner, value = trigger index, detail = "key|id").
	SCRIPT_TRIGGERED,
	## A timed scripted event (or a timed summon) happens on the owner's next turn (detail = the warning line).
	SCRIPT_WARNING,
	## Overnight Nov 19: the engine waits for a player choice (player = who chooses, card = source, amount = options) / it was made (other = answer).
	CHOICE_REQUESTED,
	CHOICE_MADE,
	## Fable big pass Nov 23 (Signal Reader): `player` looked at the hand of seat `other` (amount = cards, detail = names joined by "|").
	HAND_REVEALED,
	## Dec 3 (Part A2): an amount was chosen for "use any number of ..." or "use X ..." (card = the source, amount = how many,
	## value = the ResourceKind, detail = what it does: "Deal 6 damage").
	AMOUNT_CHOSEN,
	## Dec 9 night (Part B2): all combat damage is prevented for the rest of this turn (player = whose card did it, card = the source).
	COMBAT_FOGGED,
	## Dec 30 (Part D): a rule of the fight did something just now (a start-of-turn, start-of-combat or end-of-turn effect, a
	## timed or escalating summon, the answer to an attack, a house pick): player = the side the rule belongs to, detail =
	## RuleAudit.signature of its modifier (how the battle screen finds the rule's badge for its banner). Never sent for gear.
	RULE_FIRED,
}

var sequence: int = 0
var type: Type = Type.GAME_STARTED
var player: int = -1
var card: int = 0
var other: int = 0
var amount: int = 0
var value: int = 0
var detail: String = ""


func describe() -> String:
	return "#%d %s p=%d card=%d other=%d amount=%d value=%d %s" % [
		sequence, Type.keys()[type], player, card, other, amount, value, detail,
	]
