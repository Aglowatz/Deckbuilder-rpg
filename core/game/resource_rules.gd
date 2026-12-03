class_name ResourceRules
extends RefCounted
## The Resource system (Brief 14, Part B): creating, using, destroying and spending resources (and the Contract token), and the three built-in
## "pay 1 energy, use one" abilities (Iron, Red Tape, Contract) plus the Eat Garbage cost. Operates on a GameState.
## Rebalance (Oct 18): Iron = +1/+1 until end of turn, Red Tape = -2/-0 until the start of the USER's next turn (Oct 19: it used to end at
## the start of the target controller's turn, so it never blunted an attack), Eat Garbage costs no HP.
## Resources are token permanents in `PlayerState.resources`; every one is a CardInstance of a resource token CardData.

static var _data_cache: Dictionary = {}


## The (cached, code-built) token card for a resource kind.
static func data_for(kind: ResourceKind.Kind) -> CardData:
	if _data_cache.has(int(kind)):
		return _data_cache[int(kind)] as CardData
	var card: CardData = CardData.new()
	card.id = ResourceKind.card_id(kind)
	card.display_name = ResourceKind.display_name(kind)
	card.type = CardEnums.CardType.RESOURCE if ResourceKind.is_resource(kind) else CardEnums.CardType.TOKEN
	card.is_token = true
	card.resource_kind = int(kind)
	card.color = ResourceKind.path_of(kind)
	card.rules_text = str(ResourceKind.DESCRIPTIONS[kind])
	card.rarity = CardEnums.Rarity.COMMON
	card.defense = 0
	card.not_in_packs = true
	_data_cache[int(kind)] = card
	return card


# ---- Creating, using, removing ------------------------------------------------------------


## Creates `count` resources of `kind` for `player_index` (after "double the resources" effects). Returns them.
static func create(state: GameState, player_index: int, kind: ResourceKind.Kind, count: int = 1, source_uid: int = 0) -> Array[CardInstance]:
	var created: Array[CardInstance] = []
	if count <= 0 or state.is_over():
		return created
	var total: int = count * StaticEffects.resource_multiplier(state, player_index, kind)
	var player: PlayerState = state.players[player_index]
	for modifier: Modifier in player.modifiers.modifiers:
		if modifier.kind == Modifier.Kind.RESOURCE_BONUS and modifier.value2 == int(kind):
			total += maxi(modifier.value, 0)
	for i: int in range(total):
		var card: CardInstance = state.create_instance(data_for(kind), player_index)
		card.entered_turn = state.turn
		player.zone_for_kind(kind).append(card)
		created.append(card)
		state.emit_event(GameEvent.Type.RESOURCE_CREATED, player_index, card.uid, source_uid, 1, int(kind))
	for card: CardInstance in created:
		if state.is_over():
			break
		if ResourceKind.is_resource(kind):
			state.fire_game_event("resource_created", {"card": card, "player": player_index, "kind": int(kind), "source": source_uid})
		else:
			# Dec 3 (the owner's rule): a resource is not a token, so "when your opponent creates a token" (Littering Citation)
			# hears a Contract and a unit token and no longer an Iron, a Red Tape, an Ingredient or a Garbage
			state.fire_game_event("creates_token", {"card": card, "player": player_index, "source": source_uid})
	return created


## Whether a dungeon rule (Iron-less Prison) forbids using resources of `kind` right now.
static func blocked(state: GameState, kind: ResourceKind.Kind) -> bool:
	for player: PlayerState in state.players:
		for modifier: Modifier in player.modifiers.modifiers:
			if modifier.kind == Modifier.Kind.BLOCK_RESOURCE_USE and modifier.value == int(kind):
				return true
	return false


## Spends `count` resources of `kind` ("use"): removes them from the zone. False (and nothing happens) when there are too few.
static func use(state: GameState, player_index: int, kind: ResourceKind.Kind, count: int = 1) -> bool:
	var player: PlayerState = state.players[player_index]
	if count <= 0:
		return true
	if blocked(state, kind):
		return false
	if player.count_resource(kind) < count:
		return false
	var removed: int = 0
	for card: CardInstance in player.zone_for_kind(kind).duplicate():
		if card.data.resource_kind != int(kind):
			continue
		player.zone_for_kind(kind).erase(card)
		state.emit_event(GameEvent.Type.RESOURCE_USED, player_index, card.uid, 0, 1, int(kind))
		removed += 1
		if removed >= count:
			break
	if ResourceKind.is_resource(kind):
		for i: int in range(removed):
			state.fire_game_event("resource_used", {"player": player_index, "kind": int(kind)})
	return true


## Uses `count` resources of any kinds in `kinds` (cheapest first). False when there are not enough in total.
static func use_any_of(state: GameState, player_index: int, kinds: Array[ResourceKind.Kind], count: int) -> bool:
	var player: PlayerState = state.players[player_index]
	var have: int = 0
	for kind: ResourceKind.Kind in kinds:
		if blocked(state, kind):
			continue
		have += player.count_resource(kind)
	if have < count:
		return false
	var left: int = count
	for kind: ResourceKind.Kind in kinds:
		if blocked(state, kind):
			continue
		var take: int = mini(left, player.count_resource(kind))
		if take > 0 and use(state, player_index, kind, take):
			left -= take
	return true


## Removes one specific resource or Contract token without "using" it (destroyed or Shredded by a card).
static func remove(state: GameState, card: CardInstance, shredded: bool = false) -> bool:
	var player: PlayerState = state.players[card.owner]
	var zone: Array[CardInstance] = player.zone_for_kind(card.data.resource_kind as ResourceKind.Kind)
	if not zone.has(card):
		return false
	zone.erase(card)
	state.emit_event(GameEvent.Type.RESOURCE_REMOVED, card.owner, card.uid, 0, 1 if shredded else 0, card.data.resource_kind)
	return true


## All of a player's resources (never Contract tokens), optionally only of the given kinds (empty = every resource kind).
static func of_player(state: GameState, player_index: int, kinds: Array[ResourceKind.Kind] = [] as Array[ResourceKind.Kind]) -> Array[CardInstance]:
	var result: Array[CardInstance] = []
	for card: CardInstance in state.players[player_index].resources:
		if kinds.is_empty() or kinds.has(card.data.resource_kind as ResourceKind.Kind):
			result.append(card)
	return result


# ---- The built-in abilities (Iron, Red Tape, Contract) ---------------------------------------


## Rebalance (Oct 18): +1/+1 until end of turn per Iron use (+2/+2 with Chancellor Clench).
static func iron_amount(state: GameState, player_index: int) -> int:
	return 2 if StaticEffects.player_flag(state, player_index, "iron_plus_2") else 1


## Rebalance (Oct 18): -2 attack until the start of the user's next turn per Red Tape use (-4 with Chancellor Clench).
static func red_tape_amount(state: GameState, player_index: int) -> int:
	return 4 if StaticEffects.player_flag(state, player_index, "red_tape_minus_2") else 2


## Units a player may target with `kind`'s use ability.
static func use_targets(state: GameState, player_index: int, kind: ResourceKind.Kind) -> Array[int]:
	var result: Array[int] = []
	if not ResourceKind.has_use_ability(kind):
		return result
	for player: PlayerState in state.players:
		for unit: CardInstance in player.units():
			if state.can_be_targeted_by(unit, player_index):
				result.append(unit.uid)
	return result


static func can_use_ability(state: GameState, player_index: int, kind: ResourceKind.Kind, target_uid: int) -> bool:
	if not ResourceKind.has_use_ability(kind):
		return false
	if blocked(state, kind):
		return false
	if not state.in_main_phase() or player_index != state.active:
		return false
	var player: PlayerState = state.players[player_index]
	if player.count_resource(kind) < 1:
		return false
	if not state.can_pay_energy(player_index, 1, [] as Array[Affinity.Type]):
		return false
	var target: CardInstance = state.find_permanent(target_uid)
	return target != null and target.data.is_unit() and state.can_be_targeted_by(target, player_index)


## Pays 1 energy, uses one resource of `kind` and applies its effect to the target unit.
static func use_ability(state: GameState, player_index: int, kind: ResourceKind.Kind, target_uid: int) -> bool:
	if not can_use_ability(state, player_index, kind, target_uid):
		return false
	var target: CardInstance = state.find_permanent(target_uid)
	if not state.pay_energy(player_index, 1, [] as Array[Affinity.Type], [] as Array[int], 0):
		return false
	if not use(state, player_index, kind, 1):
		return false
	state.emit_event(GameEvent.Type.ABILITY_ACTIVATED, player_index, target_uid, 0, -1 - int(kind))
	match kind:
		ResourceKind.Kind.IRON:
			var pump: int = iron_amount(state, player_index)
			state.change_stats(target, pump, pump, true)
		ResourceKind.Kind.RED_TAPE:
			# Oct 19: the shrink lasts until the start of the USER's next turn (through the opponent's whole turn), whoever controls the target.
			state.change_stats_until_turn_of(target, -red_tape_amount(state, player_index), 0, player_index)
		ResourceKind.Kind.CONTRACT:
			state.exhaust_unit(target, true)
	state.check_state()
	return true


# ---- Eating garbage -------------------------------------------------------------------------


## Eat garbage is a cost: pay 1 energy, use a Garbage (the Raccoon removes the energy part). Rebalance (Oct 18): no HP cost any
## more; the cards that should hurt carry a written "lose N HP" cost instead (script cost `lose(N)`).
## Nov 28 (Part D.3, the Raccoon bug): "free" means no energy and no extra cost - a real Garbage is still used for every eat. An eat is never
## possible while a rule blocks Garbage (the Rot Tunnel Horror's "Bad Air"): the old check let it through, `eat` then failed at the Garbage
## step after skipping the energy (the Raccoon), the failure was ignored, and the Possum Prowler pumped for nothing, without end.
static func can_eat(state: GameState, player_index: int, times: int = 1) -> bool:
	var player: PlayerState = state.players[player_index]
	if times <= 0:
		return true
	if blocked(state, ResourceKind.Kind.GARBAGE) or player.count_resource(ResourceKind.Kind.GARBAGE) < times:
		return false
	if eats_free(state, player_index):
		return true
	return state.can_pay_energy(player_index, times, [] as Array[Affinity.Type])


## The energy one eat costs this player now: 0 with a Raccoon out (`free_eat`), else 1.
static func eat_energy(state: GameState, player_index: int) -> int:
	return 0 if eats_free(state, player_index) else 1


static func eats_free(state: GameState, player_index: int) -> bool:
	return StaticEffects.player_flag(state, player_index, "free_eat")


## Eats `times` Garbage: checks everything first, then pays the energy (none with a Raccoon) and uses the Garbage. False, with nothing
## paid or used, when it cannot.
static func eat(state: GameState, player_index: int, times: int = 1) -> bool:
	if not can_eat(state, player_index, times):
		return false
	if not eats_free(state, player_index):
		if not state.pay_energy(player_index, times, [] as Array[Affinity.Type], [] as Array[int], 0):
			return false
	if not use(state, player_index, ResourceKind.Kind.GARBAGE, times):
		push_error("ResourceRules.eat: the Garbage could not be used after the checks passed")
		return false
	for i: int in range(times):
		state.emit_event(GameEvent.Type.GARBAGE_EATEN, player_index)
		state.fire_game_event("eat", {"player": player_index})
		var snack: int = state.players[player_index].modifiers.sum(Modifier.Kind.EAT_HP_GAIN)
		if snack > 0:
			state.gain_hp(player_index, snack)
	return true


## All of a player's Contract tokens (the non-resource, non-unit table tokens).
static func tokens_of_player(state: GameState, player_index: int) -> Array[CardInstance]:
	var result: Array[CardInstance] = []
	result.append_array(state.players[player_index].tokens)
	return result
