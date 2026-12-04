class_name QuantityAsk
extends RefCounted
## Dec 4 (Part D4): "how many?" at a shop. The same pop-up as a card that uses any number of a resource (`AmountPicker`: - and +,
## the slider, the arrow keys, the D-pad; Confirm and Cancel), asked before a purchase: from 1 to the most the player can pay for
## (or the shop's stock limit, or `MOST_AT_ONCE`), with the total price and the gold left under the number as it changes.
## Tilly Tonic's item shop and the pack shops use it.

## No shop sells more than this in one go (a slider from 1 to 400 is no use to anyone).
const MOST_AT_ONCE: int = 20


## The most of something at `price` each that `gold` pays for, never more than `limit` (a stock limit; <= 0 = none) or MOST_AT_ONCE.
static func most(gold: int, price: int, limit: int = 0) -> int:
	var affordable: int = MOST_AT_ONCE if price <= 0 else gold / price
	var cap: int = MOST_AT_ONCE if limit <= 0 else mini(limit, MOST_AT_ONCE)
	return clampi(affordable, 0, cap)


## The line under the number: what `count` costs and what is left.
static func total_text(count: int, price: int, gold: int) -> String:
	return "%d gold in all. You will have %d gold left." % [count * price, gold - count * price]


## Opens the pop-up over `host` for `thing` at `price` each. The caller connects `confirmed(amount)` and `cancelled`; the pop-up
## frees itself on either.
static func open(host: Control, thing: String, price: int, gold: int, limit: int = 0, note: String = "") -> AmountPicker:
	var top: int = maxi(1, most(gold, price, limit))
	var question: String = "How many? %d gold each; you have %d gold.%s" % [price, gold, (" " + note) if not note.is_empty() else ""]
	var picker: AmountPicker = AmountPicker.make("Buy %s" % thing, question, 1, top, 1, func(count: int) -> String: return total_text(count, price, gold), true)
	picker.z_index = 300
	host.add_child(picker)
	picker.confirmed.connect(func(_count: int) -> void: picker.queue_free())
	picker.cancelled.connect(picker.queue_free)
	return picker
