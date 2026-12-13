class_name HandSmoother
extends RefCounted
## Opening-hand selection. Draws `hand_size` cards from a shuffled deck. With the smoother on,
## a second candidate hand is drawn only when the first one's infrastructure count is more than `tolerance`
## away from `infrastructure_ratio * hand_size`; the candidate closer to that target is kept (ties keep the
## first). A tolerance of 0 always compares two hands; the default game setting is deliberately
## gentle so the smoother rescues floods and screws without making every hand ideal.


## Removes `hand_size` cards from `deck` (top = end) and returns them as the hand.
## The deck is left shuffled.
static func draw_opening_hand(
	deck: Array[CardInstance],
	hand_size: int,
	infrastructure_ratio: float,
	smoother: bool,
	rng: RandomNumberGenerator,
	tolerance: float = 0.0,
) -> Array[CardInstance]:
	var count: int = mini(hand_size, deck.size())
	var target: float = infrastructure_ratio * float(count)
	RngUtil.shuffle(deck, rng)
	var hand: Array[CardInstance] = _top(deck, count)
	if smoother and absf(float(count_infrastructure(hand)) - target) > tolerance:
		var first: Array[CardInstance] = hand
		RngUtil.shuffle(deck, rng)
		var second: Array[CardInstance] = _top(deck, count)
		hand = pick_closest(first, second, target)
	for card: CardInstance in hand:
		deck.erase(card)
	RngUtil.shuffle(deck, rng)
	return hand


## Fix pass Nov 7 (D6): the hidden soft mulligan. While `hand` holds fewer than `floor` infrastructure cards and `deck` still has
## one, a random non-infrastructure card in the hand goes back into the deck in exchange for a random infrastructure card from it.
## The deck is reshuffled afterwards when anything was swapped. Returns the number of swaps.
static func ensure_infrastructure(
	hand: Array[CardInstance], deck: Array[CardInstance], floor: int, rng: RandomNumberGenerator
) -> int:
	var swaps: int = 0
	while count_infrastructure(hand) < mini(floor, hand.size()):
		var deck_infra: Array[int] = []
		for i: int in range(deck.size()):
			if deck[i].data != null and deck[i].data.is_infrastructure():
				deck_infra.append(i)
		var hand_other: Array[int] = []
		for i: int in range(hand.size()):
			if hand[i].data == null or not hand[i].data.is_infrastructure():
				hand_other.append(i)
		if deck_infra.is_empty() or hand_other.is_empty():
			break
		var di: int = deck_infra[rng.randi_range(0, deck_infra.size() - 1)]
		var hi: int = hand_other[rng.randi_range(0, hand_other.size() - 1)]
		var incoming: CardInstance = deck[di]
		deck[di] = hand[hi]
		hand[hi] = incoming
		swaps += 1
	if swaps > 0:
		RngUtil.shuffle(deck, rng)
	return swaps


## Nov 25 night (Part C.2): the other side of the floor - while the hand holds fewer than `floor` cards that are NOT infrastructure, a random
## infrastructure card in the hand goes back into the deck for a random non-infrastructure card from it (a flooded hand can act). The
## deck is reshuffled when anything was swapped. Returns the number of swaps.
static func ensure_plays(
	hand: Array[CardInstance], deck: Array[CardInstance], floor: int, rng: RandomNumberGenerator
) -> int:
	var swaps: int = 0
	while hand.size() - count_infrastructure(hand) < mini(floor, hand.size()):
		var deck_plays: Array[int] = []
		for i: int in range(deck.size()):
			if deck[i].data != null and not deck[i].data.is_infrastructure():
				deck_plays.append(i)
		var hand_infra: Array[int] = []
		for i: int in range(hand.size()):
			if hand[i].data != null and hand[i].data.is_infrastructure():
				hand_infra.append(i)
		if deck_plays.is_empty() or hand_infra.is_empty():
			break
		var di: int = deck_plays[rng.randi_range(0, deck_plays.size() - 1)]
		var hi: int = hand_infra[rng.randi_range(0, hand_infra.size() - 1)]
		var incoming: CardInstance = deck[di]
		deck[di] = hand[hi]
		hand[hi] = incoming
		swaps += 1
	if swaps > 0:
		RngUtil.shuffle(deck, rng)
	return swaps


## Dec 13 (Part B, the Warden's Path trials): the opening hand of a seat that may play only cards on `path`. While the hand holds
## fewer than `infrastructure_floor` Infrastructure cards on that Path (then fewer than `play_floor` other cards on it) and the deck
## still has one, a random card of the hand that can't be played in the trial goes back for it. The deck is reshuffled when anything
## was swapped. Returns the number of swaps.
static func ensure_path_hand(
	hand: Array[CardInstance], deck: Array[CardInstance], path: Affinity.Type, infrastructure_floor: int, play_floor: int, rng: RandomNumberGenerator
) -> int:
	var swaps: int = 0
	for want_infrastructure: bool in [true, false]:
		var floor: int = infrastructure_floor if want_infrastructure else play_floor
		while _count_on_path(hand, path, want_infrastructure) < mini(floor, hand.size()):
			var from_deck: Array[int] = []
			for i: int in range(deck.size()):
				if deck[i].data != null and deck[i].data.is_on_path(path) and deck[i].data.is_infrastructure() == want_infrastructure:
					from_deck.append(i)
			var from_hand: Array[int] = []
			for i: int in range(hand.size()):
				if hand[i].data == null or not hand[i].data.is_on_path(path):
					from_hand.append(i)
			if from_deck.is_empty() or from_hand.is_empty():
				break
			var di: int = from_deck[rng.randi_range(0, from_deck.size() - 1)]
			var hi: int = from_hand[rng.randi_range(0, from_hand.size() - 1)]
			var incoming: CardInstance = deck[di]
			deck[di] = hand[hi]
			hand[hi] = incoming
			swaps += 1
	if swaps > 0:
		RngUtil.shuffle(deck, rng)
	return swaps


static func _count_on_path(cards: Array[CardInstance], path: Affinity.Type, infrastructure: bool) -> int:
	var count: int = 0
	for card: CardInstance in cards:
		if card.data != null and card.data.is_on_path(path) and card.data.is_infrastructure() == infrastructure:
			count += 1
	return count


## Returns whichever hand's infrastructure count is closer to `target_infrastructure` (ties -> `first`).
static func pick_closest(
	first: Array[CardInstance],
	second: Array[CardInstance],
	target_infrastructure: float,
) -> Array[CardInstance]:
	var first_gap: float = absf(float(count_infrastructure(first)) - target_infrastructure)
	var second_gap: float = absf(float(count_infrastructure(second)) - target_infrastructure)
	return second if second_gap < first_gap else first


static func count_infrastructure(cards: Array[CardInstance]) -> int:
	var infrastructure: int = 0
	for card: CardInstance in cards:
		if card.data.is_infrastructure():
			infrastructure += 1
	return infrastructure


static func _top(deck: Array[CardInstance], count: int) -> Array[CardInstance]:
	var result: Array[CardInstance] = []
	for i: int in range(deck.size() - count, deck.size()):
		result.append(deck[i])
	return result
