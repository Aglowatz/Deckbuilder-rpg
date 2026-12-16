class_name ModifierSet
extends RefCounted
## Aggregated modifiers affecting one player. The single query surface for the rules engine.

var modifiers: Array[Modifier] = []
## Oct 21: modifiers switched off for a while (Elowen jamming one of Siphon's Protocols): out of `modifiers`, so no query sees them, until
## `unpark_all` puts them back.
var parked: Array[Modifier] = []
## Fable Nov 15 (Part 4): where the modifiers came from, one entry per `add_source` ({"name", "kind": ModifierSource.SourceKind,
## "modifiers": Array[Modifier]}). Nothing in the rules reads it: `RuleAudit` compares it with the rules a fight shows the player.
## Fixed once a duel starts, so copies of the set share the list.
var origins: Array[Dictionary] = []
## Dec 12 (Part A): the modifiers that came from the owner's equipment or items (instance id -> true), so a unit that is exempt
## from equipment (`EquipmentExempt`: Grandmaster Flex) can be passed by. Fixed once a duel starts, so copies share it.
var gear: Dictionary = {}


## Takes every modifier labelled `label` out of play; returns how many.
func park(label: String) -> int:
	var kept: Array[Modifier] = []
	var count: int = 0
	for modifier: Modifier in modifiers:
		if modifier.label == label:
			parked.append(modifier)
			count += 1
		else:
			kept.append(modifier)
	modifiers = kept
	return count


func unpark_all() -> void:
	modifiers.append_array(parked)
	parked.clear()


func add(modifier: Modifier) -> void:
	modifiers.append(modifier)


func add_source(source: ModifierSource) -> void:
	var from_gear: bool = source.source_kind == ModifierSource.SourceKind.EQUIPMENT or source.source_kind == ModifierSource.SourceKind.ITEM
	for modifier: Modifier in source.modifiers:
		modifiers.append(modifier)
		if from_gear and modifier != null:
			gear[modifier.get_instance_id()] = true
	origins.append({"name": source.source_name, "kind": int(source.source_kind), "modifiers": source.modifiers.duplicate()})


func add_sources(sources: Array[ModifierSource]) -> void:
	for source: ModifierSource in sources:
		add_source(source)


## Sum of `value` over all modifiers of `kind`.
func sum(kind: Modifier.Kind) -> int:
	var total: int = 0
	for modifier: Modifier in modifiers:
		if modifier.kind == kind:
			total += modifier.value
	return total


## Sum of `value` over modifiers of `kind` that match `card_color`.
func sum_for_color(kind: Modifier.Kind, card_color: Affinity.Type) -> int:
	var total: int = 0
	for modifier: Modifier in modifiers:
		if modifier.kind == kind and modifier.matches_color(card_color):
			total += modifier.value
	return total


## Sum of `value` over modifiers of `kind` that apply to `card` (multi-Path aware).
func sum_for_card(kind: Modifier.Kind, card: CardData) -> int:
	var total: int = 0
	for modifier: Modifier in modifiers:
		if modifier.kind == kind and modifier.matches_card(card):
			total += modifier.value
	return total


## Combined (attack, defense) bonus for `card` (multi-Path aware).
func stat_bonus_for(card: CardData) -> Vector2i:
	var bonus: Vector2i = Vector2i.ZERO
	var exempt: bool = EquipmentExempt.is_exempt(card)
	for modifier: Modifier in modifiers:
		if exempt and is_gear(modifier):
			continue
		if modifier.kind == Modifier.Kind.STAT_CHANGE and modifier.matches_card(card) and not (modifier.skip_tokens and card.is_token) and not (modifier.skip_id != "" and modifier.skip_id == card.id):
			bonus += Vector2i(modifier.value, modifier.value2)
	return bonus


## Dec 16 (Part B4, the owner read "+4/+1" on his units in Primm's fight and expected the +2/+1 of two boons: the other +2/+0 was his
## own equipment, summed into one unnamed number): `stat_bonus_for`, source by source. One entry per source that changes `card`'s
## stats, in the order they were added: {"name", "bonus": Vector2i, "gear": bool}. The name is the rule's own label when it has
## one (a leader's help inside a merged source), else the source's. The entries always add up to `stat_bonus_for(card)`.
func stat_breakdown_for(card: CardData) -> Array[Dictionary]:
	var names: Dictionary = {}
	for origin: Dictionary in origins:
		for entry: Variant in origin["modifiers"] as Array:
			if entry is Modifier:
				names[(entry as Modifier).get_instance_id()] = str(origin["name"])
	var result: Array[Dictionary] = []
	var exempt: bool = EquipmentExempt.is_exempt(card)
	for modifier: Modifier in modifiers:
		if exempt and is_gear(modifier):
			continue
		if not (modifier.kind == Modifier.Kind.STAT_CHANGE and modifier.matches_card(card) and not (modifier.skip_tokens and card.is_token) and not (modifier.skip_id != "" and modifier.skip_id == card.id)):
			continue
		var bonus: Vector2i = Vector2i(modifier.value, modifier.value2)
		if bonus == Vector2i.ZERO:
			continue
		var title: String = modifier.label if not modifier.label.is_empty() else str(names.get(modifier.get_instance_id(), "Another rule"))
		var from_gear: bool = is_gear(modifier)
		var merged: bool = false
		for line: Dictionary in result:
			if str(line["name"]) == title and bool(line["gear"]) == from_gear:
				line["bonus"] = (line["bonus"] as Vector2i) + bonus
				merged = true
		if not merged:
			result.append({"name": title, "bonus": bonus, "gear": from_gear})
	return result


## Keywords granted to `card` (multi-Path aware).
func keyword_grants_for(kind: Modifier.Kind, card: CardData) -> Array[CardEnums.Keyword]:
	var result: Array[CardEnums.Keyword] = []
	var exempt: bool = EquipmentExempt.is_exempt(card)
	for modifier: Modifier in modifiers:
		if exempt and is_gear(modifier):
			continue
		if modifier.kind == kind and modifier.matches_card(card):
			result.append(modifier.value as CardEnums.Keyword)
	return result


## Combined (attack, defense) bonus for a unit of the given color.
func stat_bonus(card_color: Affinity.Type) -> Vector2i:
	var bonus: Vector2i = Vector2i.ZERO
	for modifier: Modifier in modifiers:
		if modifier.kind == Modifier.Kind.STAT_CHANGE and modifier.matches_color(card_color):
			bonus += Vector2i(modifier.value, modifier.value2)
	return bonus


## Whether any modifier of `kind` is present at all (for presence-only flags like ALWAYS_FIRST,
## CANNOT_BLOCK, REVEAL_OPPONENT_HAND - the value, if any, doesn't matter).
func has(kind: Modifier.Kind) -> bool:
	for modifier: Modifier in modifiers:
		if modifier.kind == kind:
			return true
	return false


## Dec 12 (Part A): true when `modifier` came from the owner's equipment or items.
func is_gear(modifier: Modifier) -> bool:
	return modifier != null and gear.has(modifier.get_instance_id())


## Dec 12 (Part A): `has`, for one card: a modifier from equipment does not count for a unit that is exempt from equipment.
func has_for(kind: Modifier.Kind, card: CardData) -> bool:
	var exempt: bool = EquipmentExempt.is_exempt(card)
	for modifier: Modifier in modifiers:
		if modifier.kind == kind and not (exempt and is_gear(modifier)):
			return true
	return false


## Smallest `value` among modifiers of `kind`, or -1 (meaning "unlimited"/absent) if none exist.
## Used for caps multiple sources could tighten (e.g. Big Brain Beret's one-non-infrastructure-card cap).
func cap(kind: Modifier.Kind) -> int:
	var result: int = -1
	for modifier: Modifier in modifiers:
		if modifier.kind == kind:
			result = modifier.value if result < 0 else mini(result, modifier.value)
	return result


## Keywords granted to every matching unit the owner controls (GRANT_KEYWORD_TO_CREATURES).
func keyword_grants(kind: Modifier.Kind, card_color: Affinity.Type) -> Array[CardEnums.Keyword]:
	var result: Array[CardEnums.Keyword] = []
	for modifier: Modifier in modifiers:
		if modifier.kind == kind and modifier.matches_color(card_color):
			result.append(modifier.value as CardEnums.Keyword)
	return result


func effects_of(kind: Modifier.Kind) -> Array[EffectData]:
	var result: Array[EffectData] = []
	for modifier: Modifier in modifiers:
		if modifier.kind == kind and modifier.effect != null:
			result.append(modifier.effect)
	return result


## Oct 29: the effects of `kind` that apply to `card` (a modifier with a colour only fires for cards of that Path; ANY_COLOR for all).
func effects_of_for(kind: Modifier.Kind, card: CardData) -> Array[EffectData]:
	var result: Array[EffectData] = []
	for modifier: Modifier in modifiers:
		if modifier.kind == kind and modifier.effect != null and (card == null or modifier.color == Modifier.ANY_COLOR or modifier.matches_card(card)):
			result.append(modifier.effect)
	return result


func is_empty() -> bool:
	return modifiers.is_empty()


func clone() -> ModifierSet:
	var copy: ModifierSet = ModifierSet.new()
	copy.modifiers = modifiers.duplicate()
	copy.parked = parked.duplicate()
	copy.origins = origins
	copy.gear = gear
	return copy
