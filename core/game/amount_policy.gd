class_name AmountPolicy
extends RefCounted
## Dec 3 (Part A2): "use any number of Ingredients / Garbage" and "use X ...". The player chooses the amount with the battle
## screen's picker; this is everything the rules side needs for that:
##   - `choose`: the amount a seat that answers by itself takes (the AI, auto-play, the sim player): usually all of them, but
##     no more than the effect can use (damage past what kills its target), and it keeps back what a card it could still use
##     this turn needs;
##   - `spec`: which ability of a card asks for an amount, of which resource, and the least it accepts;
##   - `preview`: what an amount would do, in plain words ("Deal 6 damage"), for the picker and the battle log.

## The context variable a played card carries its chosen amount in (GameAction.amount -> the enter ability).
const CHOSEN: String = "amount_chosen"


## The first "use any number" (enter ability) or "use X" (activated ability) of `data`:
## {"ability": index, "kind": ResourceKind.Kind, "min": 0 or 1, "x": true for an X cost}, or {} when it has none.
static func spec(data: CardData) -> Dictionary:
	var abilities: Array[CardAbility] = data.abilities()
	for index: int in range(abilities.size()):
		var found: Dictionary = spec_of(abilities[index])
		if not found.is_empty():
			found["ability"] = index
			return found
	return {}


static func spec_of(ability: CardAbility) -> Dictionary:
	for cost: CardAbility.Cost in ability.costs:
		if cost.x_count and not cost.resource_kinds.is_empty():
			return {"kind": int(cost.resource_kinds[0]), "min": 1, "x": true}
	for effect: CardAbility.Fx in ability.effects:
		if effect.name == "use_any" and not effect.args.is_empty():
			var kind: int = ResourceKind.from_word(str(effect.args[0]))
			if kind != ResourceKind.NONE:
				return {"kind": kind, "min": 0, "x": false}
	return {}


## The most of `kind` that `player_index` could use right now (0 when a rule forbids using that resource).
static func available(state: GameState, player_index: int, kind: ResourceKind.Kind) -> int:
	if ResourceRules.blocked(state, kind):
		return 0
	return state.players[player_index].count_resource(kind)


## What `amount` would do, from the ability's own effects: "Deal 6 damage", "Put 3 buffs on it (+3/+3)", "Create a 4/4 Golem token".
static func preview(ability: CardAbility, kind: ResourceKind.Kind, amount: int) -> String:
	var parts: Array[String] = []
	for effect: CardAbility.Fx in ability.effects:
		var text: String = effect.text.replace(" ", "")
		match effect.name:
			"damage":
				var per: int = per_unit(text)
				if per > 0:
					parts.append("Deal %d damage" % (per * amount))
			"buff":
				if text.contains("$used") or text.contains(",X"):
					parts.append("No buff" if amount == 0 else "Put %d buff%s on it (+%d/+%d)" % [amount, "" if amount == 1 else "s", amount, amount])
			"create_x":
				parts.append("Create %s %d/%d Golem token" % ["an" if amount == 8 or amount == 11 else "a", amount, amount])
			"gain":
				var heal: int = per_unit(text)
				if heal > 0:
					parts.append("Gain %d HP" % (heal * amount))
			"draw":
				var cards: int = per_unit(text)
				if cards > 0:
					parts.append("Draw %d card%s" % [cards * amount, "" if cards * amount == 1 else "s"])
	if parts.is_empty():
		return "Use %d %s" % [amount, ResourceKind.display_name(kind) if amount == 1 else str(ResourceKind.PLURALS[kind])]
	return ". ".join(parts)


## How much one unit of the amount is worth to an effect written with `$used` or `X` ("damage(t,mul($used,2))" -> 2; "damage(t,$used)" -> 1;
## 0 when the effect does not read the amount).
static func per_unit(effect_text: String) -> int:
	var text: String = effect_text.replace(" ", "")
	for word: String in ["$used", "X"]:
		var at: int = text.find("mul(%s," % word)
		if at >= 0:
			var rest: String = text.substr(at + 5 + word.length())
			return maxi(1, int(rest.get_slice(")", 0)))
		if text.contains(",%s)" % word) or text.contains(",%s," % word):
			return 1
	return 0


## The amount a seat that answers by itself takes for a "use any number" effect.
static func choose(state: GameState, ctx: AbilityContext, kind: ResourceKind.Kind, most: int) -> int:
	if most <= 0:
		return 0
	var want: int = most
	var per: int = 0
	if ctx.ability != null:
		for effect: CardAbility.Fx in ctx.ability.effects:
			if effect.name == "damage":
				per = maxi(per, per_unit(effect.text))
	if per > 0:
		var room: int = _damage_room(state, ctx)
		if room >= 0:
			var enough: int = int(ceil(float(room) / float(per)))
			if _aims_at_player(ctx):
				# the opponent: everything, unless fewer already finish the game
				if enough <= most:
					return enough
			else:
				want = mini(want, enough)
	var keep: int = reserve(state, ctx.controller, kind, ctx.source)
	return clampi(mini(want, most - keep), 0, most)


## How many of `kind` a card this player could still use this turn needs: the biggest fixed "use N" among the ready permanents'
## activated abilities and the affordable cards in hand (0 on the other player's turn).
static func reserve(state: GameState, player_index: int, kind: ResourceKind.Kind, source: CardInstance = null) -> int:
	if state.active != player_index:
		return 0
	var player: PlayerState = state.players[player_index]
	var most: int = 0
	var holders: Array[CardInstance] = []
	holders.append_array(player.field)
	holders.append_array(player.infrastructure)
	for card: CardInstance in holders:
		if card == source:
			continue
		var abilities: Array[CardAbility] = card.data.abilities()
		for index: int in range(abilities.size()):
			var ability: CardAbility = abilities[index]
			if not ability.is_activated() or (ability.once and card.used_abilities.has(index)):
				continue
			var needs: int = _uses(ability.costs, kind)
			if needs <= 0:
				continue
			var taps: bool = false
			for cost: CardAbility.Cost in ability.costs:
				taps = taps or cost.kind == "exhaust" or cost.kind == "overexert"
			if taps and (card.exhausted or (card.data.is_unit() and card.just_arrived and not state.unit_has_keyword(card, CardEnums.Keyword.HUSTLE))):
				continue
			most = maxi(most, needs)
	for card: CardInstance in player.hand:
		if card == source or card.data.is_infrastructure():
			continue
		var needs: int = _uses(state.play_costs_of(card.data), kind)
		if needs > 0 and state.can_pay_energy(player_index, state.generic_cost_for(player_index, card.data, card), state.pips_for(player_index, card.data, card)):
			most = maxi(most, needs)
	return most


static func _uses(costs: Array[CardAbility.Cost], kind: ResourceKind.Kind) -> int:
	var total: int = 0
	for cost: CardAbility.Cost in costs:
		if cost.x_count:
			continue
		if cost.kind == "use" and cost.resource_kinds.size() == 1 and int(cost.resource_kinds[0]) == int(kind):
			total += cost.count
		elif cost.kind == "eat" and kind == ResourceKind.Kind.GARBAGE:
			total += cost.count
	return total


static func _aims_at_player(ctx: AbilityContext) -> bool:
	for refs: Variant in ctx.targets.values():
		for ref: Variant in refs as Array:
			if Targets.is_player(int(ref)):
				return true
	return false


## The damage the ability's target can still take: a unit's defense left, a player's HP; -1 when it has no single target.
static func _damage_room(state: GameState, ctx: AbilityContext) -> int:
	for refs: Variant in ctx.targets.values():
		for ref: Variant in refs as Array:
			if Targets.is_player(int(ref)):
				return maxi(0, state.players[Targets.player_index(int(ref))].hp)
			var unit: CardInstance = state.find_permanent(int(ref))
			if unit != null and unit.data.is_unit():
				return maxi(0, state.get_defense(unit) - unit.damage)
	return -1
