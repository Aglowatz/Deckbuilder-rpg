class_name RewardPaths
extends RefCounted
## Nov 29 night (the owner's decision 4): card offers follow WHERE THE PLAYER IS, never the Path they chose at the start. The
## starting Path decides the starting deck and nothing else, so that players collect cards for other decks and try other Paths.
##
## Every card choice after a fight outside a draft draws each of its cards in two steps:
##   1. a group, by these shares:
##        SOURCE_SHARE   70 %  a card of the fight's Paths (`source`: the enemy deck's Paths; in a Path zone, that zone's Path too)
##        PATHLESS_SHARE 20 %  a Pathless card
##        ANY_SHARE      10 %  a card of any other Path
##      A group with no card left to give drops out and the others keep their proportions (a Pathless enemy outside a zone
##      therefore offers two Pathless cards for every one of a Path).
##   2. a card of that group, by the offer's own rarity weights (`RewardGenerator`, `RewardPicks`).
## A card of two or more Paths belongs to the fight's group only when ALL its Paths are the fight's; otherwise it is not offered.
##
## In drafts no offer uses these shares: every draft offer comes only from the Paths of the draft deck plus Pathless
## (`DraftEngine.card_pool`, `DraftEngine.deck_paths`).

const SOURCE_SHARE: float = 0.70
const PATHLESS_SHARE: float = 0.20
const ANY_SHARE: float = 0.10

enum Group { SOURCE, PATHLESS, OTHER, NONE }


static func share(group: int) -> float:
	match group:
		Group.SOURCE:
			return SOURCE_SHARE
		Group.PATHLESS:
			return PATHLESS_SHARE
		Group.OTHER:
			return ANY_SHARE
	return 0.0


## The Paths an offer leans to. `enemy`: the Paths of the enemy deck just beaten. `zone_path`: the Path of the Path zone the fight
## was in (NEUTRAL in Crosspath, the Capital, the postgame dungeons and anywhere else without one).
##   - in a Path zone, against an enemy of one Path or none: the zone's Path, and the enemy's own when it differs;
##   - against a mixed-Path enemy (two Paths or more), in the Capital and in the postgame: the enemy deck's Paths.
static func source(enemy: Array[Affinity.Type], zone_path: Affinity.Type = Affinity.Type.NEUTRAL) -> Array[Affinity.Type]:
	var result: Array[Affinity.Type] = []
	if zone_path != Affinity.Type.NEUTRAL and enemy.size() < 2:
		result.append(zone_path)
	for path: Affinity.Type in enemy:
		if path != Affinity.Type.NEUTRAL and not result.has(path):
			result.append(path)
	return result


## Which group `card` falls in for an offer that leans to `source_paths` (NONE: a multi-Path card that is not wholly the fight's).
static func group_of(card: CardData, source_paths: Array[Affinity.Type]) -> int:
	var paths: Array[Affinity.Type] = card.paths()
	if paths.is_empty():
		return Group.PATHLESS
	var inside: int = 0
	for path: Affinity.Type in paths:
		if source_paths.has(path):
			inside += 1
	if inside == paths.size():
		return Group.SOURCE
	return Group.OTHER if paths.size() == 1 else Group.NONE


## `count` different cards from `pool`: each one a group by the shares, then a card of that group by `weights` (one weight per
## pool card; a weight of 0 or less is never drawn). Neither array is changed.
static func pick(pool: Array[CardData], weights: Array[float], source_paths: Array[Affinity.Type], rng: RandomNumberGenerator, count: int) -> Array[CardData]:
	var chosen: Array[CardData] = []
	var left: Array[int] = []
	var groups: Array[int] = []
	for index: int in range(pool.size()):
		var group: int = group_of(pool[index], source_paths)
		groups.append(group)
		if group != Group.NONE and index < weights.size() and weights[index] > 0.0:
			left.append(index)
	while chosen.size() < count and not left.is_empty():
		var totals: Array[float] = [0.0, 0.0, 0.0]
		for index: int in left:
			totals[groups[index]] += weights[index]
		var open_share: float = 0.0
		for group: int in range(3):
			if totals[group] > 0.0:
				open_share += share(group)
		var roll: float = rng.randf() * open_share
		var picked_group: int = -1
		for group: int in range(3):
			if totals[group] <= 0.0:
				continue
			picked_group = group
			roll -= share(group)
			if roll <= 0.0:
				break
		var card_roll: float = rng.randf() * totals[picked_group]
		var taken: int = -1
		for index: int in left:
			if groups[index] != picked_group:
				continue
			taken = index
			card_roll -= weights[index]
			if card_roll <= 0.0:
				break
		chosen.append(pool[taken])
		left.erase(taken)
	return chosen
