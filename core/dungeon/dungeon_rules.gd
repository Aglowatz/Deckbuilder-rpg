class_name DungeonRules
extends RefCounted
## The dungeon list's "Dungeon Buffs/Debuffs" column (in addition to the zone effects) as game rules, through the normal modifier pipeline. Every rule is ACTIVE: each
## is a Modifier kind the engine reads (see `Modifier.Kind`, "Dungeon rule" entries). `shared_source` applies to both duelists, `player_source` to the player only.

## Dungeon ID -> [{name, text, active, scope ("both" | "player"), modifiers}] built in `rules`.


## The rules of a dungeon (by `MainDungeons` key): [{name, text, active, scope}].
static func rules(key: String) -> Array[Dictionary]:
	var plan: DungeonCatalog.Blueprint = MainDungeons.blueprint(key)
	var result: Array[Dictionary] = []
	if plan == null:
		return result
	for entry: Dictionary in _entries(plan.id):
		result.append({"name": entry["name"], "text": entry["text"], "active": entry["modifiers"] != null, "modifiers": entry["modifiers"], "scope": entry["scope"], "nodes": entry.get("nodes", []), "harmful": entry.get("harmful", false)})
	return result


## The CSV text of the dungeon's buffs/debuffs.
static func csv_text(key: String) -> String:
	var plan: DungeonCatalog.Blueprint = MainDungeons.blueprint(key)
	return plan.buffs if plan != null else ""


## The modifiers that apply to both duelists in this dungeon (null when none).
static func shared_source(key: String, node_number: int = 0) -> ModifierSource:
	return _source(key, "both", node_number)


## The modifiers that apply to the player only (null when none).
static func player_source(key: String, node_number: int = 0) -> ModifierSource:
	return _source(key, "player", node_number)


## Oct 21: the modifiers that apply to the enemy only (the Lab's "enemy units enter with +1/+1"; null when none).
static func enemy_source(key: String, node_number: int = 0) -> ModifierSource:
	return _source(key, "enemy", node_number)


## `zone` (the zone effects, may be null) plus the shared dungeon rules as one source.
static func with_shared(zone: ModifierSource, key: String, node_number: int = 0) -> ModifierSource:
	var shared: ModifierSource = shared_source(key, node_number)
	if shared == null:
		return zone
	if zone == null:
		return shared
	var merged: ModifierSource = ModifierSource.new()
	merged.source_name = "%s + %s" % [zone.source_name, shared.source_name]
	merged.source_kind = zone.source_kind
	merged.modifiers = zone.modifiers.duplicate()
	merged.modifiers.append_array(shared.modifiers)
	return merged


static func _source(key: String, scope: String, node_number: int = 0) -> ModifierSource:
	var plan: DungeonCatalog.Blueprint = MainDungeons.blueprint(key)
	if plan == null:
		return null
	var modifiers: Array[Modifier] = []
	for entry: Dictionary in _entries(plan.id):
		if str(entry["scope"]) == scope and entry["modifiers"] != null and _applies_at(entry, node_number):
			for modifier: Modifier in entry["modifiers"] as Array[Modifier]:
				modifiers.append(_delay_growth(modifier, node_number))
	if modifiers.is_empty():
		return null
	var source: ModifierSource = ModifierSource.new()
	source.source_name = "%s rules" % plan.dungeon_name
	source.source_kind = ModifierSource.SourceKind.DUNGEON
	source.modifiers = modifiers
	return source


## Fix pass Nov 7 (item 4): on a main dungeon's first fights (node numbers up to FIRST_NODES_MAX) the "growth" rules (Wild Growth) start
## at round GROWTH_DELAY_ROUND, so a fresh deck gets its infrastructure down before the foe's units start growing.
const FIRST_NODES_MAX: int = 3
const GROWTH_DELAY_ROUND: int = 3


static func _delay_growth(modifier: Modifier, node_number: int) -> Modifier:
	if modifier.kind != Modifier.Kind.OVERGROWTH or node_number <= 0 or node_number > FIRST_NODES_MAX:
		return modifier
	var delayed: Modifier = modifier.duplicate() as Modifier
	delayed.value2 = maxi(modifier.value2, GROWTH_DELAY_ROUND)
	return delayed


## A rule limited to some nodes (`nodes`: their numbers) only applies on those; `node_number` 0 = not asked, so every rule counts.
static func _applies_at(entry: Dictionary, node_number: int) -> bool:
	var nodes: Array = entry.get("nodes", []) as Array
	return nodes.is_empty() or node_number == 0 or nodes.has(node_number)

## Every rule named in the CSV for a dungeon: modifiers == null means the engine cannot express it yet.
static func _entries(dungeon_id: String) -> Array[Dictionary]:
	match dungeon_id:
		"D-HOG":
			return [
				_rule("Home Gym", "Your Beefcake units enter with +1 attack (yours only, not the enemy's).", "player", [CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, 1, Affinity.Type.BEEFCAKE, 0)] as Array[Modifier]),
				_rule("Iron-less Prison", "In the prison (nodes 8-9) Iron can't be used.", "both", [CardBuilder.modifier(Modifier.Kind.BLOCK_RESOURCE_USE, ResourceKind.Kind.IRON)] as Array[Modifier], [8, 9]),
			]
		"D-TTK":
			return [
				_rule("Experimental", "At the start of each battle, a random unit on each side gains a random keyword.", "both", [CardBuilder.modifier(Modifier.Kind.EXPERIMENTAL_KEYWORD, 1)] as Array[Modifier]),
				_rule("Corrupted Food", "Healing effects heal 1 less.", "both", [CardBuilder.modifier(Modifier.Kind.HP_GAIN_BONUS, -1)] as Array[Modifier]),
			]
		"D-HFA":
			return [
				# Overnight Nov 19 (Part 5.4): three fights only - the Intake Clerk (early), the Executive Elevator Operator and Mortimer.
				_rule("Processing Time", "Each player's first spell each turn costs 1 more (units and other cards are not affected).", "both", [CardBuilder.modifier(Modifier.Kind.FIRST_SPELL_COST_CHANGE, 1)] as Array[Modifier], PROCESSING_TIME_NODES),
				_rule("Red Tape Everywhere", "Start each battle with one Red Tape.", "both", [CardBuilder.modifier(Modifier.Kind.STARTING_RESOURCES, 1, Modifier.ANY_COLOR, ResourceKind.Kind.RED_TAPE)] as Array[Modifier]),
			]
		"D-ROT":
			return [
				_rule("Wild Growth", "At the start of each player's own turn, one random unit that player controls gets +1/+1. In the first rooms it starts in round 3.", "both", [CardBuilder.modifier(Modifier.Kind.OVERGROWTH, 1)] as Array[Modifier]),
				_rule("Rot", "At end of turn, units with 1 defense are destroyed.", "both", [CardBuilder.modifier(Modifier.Kind.ROT, 1)] as Array[Modifier]),
			]
		"D-PC":
			return [
				# Fable Nov 21 castle (Part 5.2): Perfect Order is "one card of each type per turn" for both players (it was a cap of 2
				# keywords on a unit). Part 5.3: Mirrors only in the Gilded Pantry and the Hall of Mirrors (it was every fight); the copy can
				# be paid with energy of any Path (`CardInstance.any_path_cost`).
				_rule("Perfect Order", PERFECT_ORDER_TEXT, "both", [CardBuilder.modifier(Modifier.Kind.ONE_CARD_PER_TYPE_PER_TURN, 1)] as Array[Modifier]),
				_rule("Mirrors", "The first card each player plays each game is copied for the opponent. The copy can be paid with energy of any Path.", "both", [CardBuilder.modifier(Modifier.Kind.MIRRORS, 1)] as Array[Modifier], MIRRORS_NODES),
			]
		ShatteredGallery.DUNGEON_ID:
			# Overnight Nov 4-5, Part 5: the mirror rules stack wing by wing (Iron 2-4, Order 5-8, Appetite 9-12, the mirror room 13).
			return [
				_rule("Silvered", "Enemy units get +1/+0.", "enemy", [CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, 1, Modifier.ANY_COLOR, 0)] as Array[Modifier], ShatteredGallery.WING_IRON_ON, true),
				_rule("Reflected Order", "The first card you play each turn costs 1 more.", "player", [CardBuilder.modifier(Modifier.Kind.FIRST_CARD_COST_CHANGE, 1)] as Array[Modifier], ShatteredGallery.WING_ORDER_ON, true),
				_rule("Perfect Form", "The first unit you play each turn is copied for the enemy.", "player", [CardBuilder.modifier(Modifier.Kind.MIRROR_FIRST_UNIT, 1)] as Array[Modifier], ShatteredGallery.WING_APPETITE_ON, true),
			]
		"S-BEEF":
			return [_rule("Thin Air", "Units with Hustle get +1/+0.", "both", [CardBuilder.modifier(Modifier.Kind.KEYWORD_STAT_CHANGE, 1, Modifier.ANY_COLOR, CardEnums.Keyword.HUSTLE)] as Array[Modifier])]
		"S-IRON":
			return [_rule("Never Skip Leg Day", "Beefcake units on both sides get +0/+1.", "both", [CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, 0, Affinity.Type.BEEFCAKE, 1)] as Array[Modifier])]
		"S-GOUR":
			return [_rule("Fresh Fish", "Tokens enter with +1/+1.", "both", [CardBuilder.modifier(Modifier.Kind.TOKEN_STAT_CHANGE, 1, Modifier.ANY_COLOR, 1)] as Array[Modifier])]
		"S-NECRO":
			return [_rule("Please Wait", "Units enter exhausted (both players).", "both", [CardBuilder.modifier(Modifier.Kind.ENTER_EXHAUSTED, 1)] as Array[Modifier])]
		"S-REF":
			return [_rule("Midnight Snack", "Whenever a player eats garbage, they gain 1 HP.", "both", [CardBuilder.modifier(Modifier.Kind.EAT_HP_GAIN, 1)] as Array[Modifier])]
		"S-CAP":
			return [_rule("Forgotten Harmony", "Multi-path cards cost 1 less.", "both", [CardBuilder.modifier(Modifier.Kind.MULTIPATH_COST_CHANGE, -1)] as Array[Modifier])]
		"S-PASTE":
			return [
				_rule("Bland Diet", "Healing effects do nothing.", "both", [CardBuilder.modifier(Modifier.Kind.HP_GAIN_BONUS, -99)] as Array[Modifier]),
				_rule("Real Food", "Your Gourmand cards cost 1 less (the recipes fight back).", "player", [CardBuilder.modifier(Modifier.Kind.COST_CHANGE, -1, Affinity.Type.GOURMAND, 0)] as Array[Modifier]),
			]
		"D-LAB":
			# Oct 21 (the sheet's D-LAB row): Specimen Conditions. Siphon's four Protocols are his own encounter rules (ProtocolJam).
			return [
				_rule("Specimen Conditions", "Your max life is 5 lower in the Lab.", "player", [CardBuilder.modifier(Modifier.Kind.MAX_HP, -5)] as Array[Modifier], [], true),
				_rule("Enhanced Specimens", "Enemy units enter with +1/+1.", "enemy", [_enhanced_specimens()] as Array[Modifier]),
			]
		"S-TOWN":
			return [_rule("Old Kingdom", "Pathless units get +1/+1.", "both", [CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, 1, Affinity.Type.NEUTRAL, 1)] as Array[Modifier])]
	return []


const PERFECT_ORDER_TEXT: String = "Each player may play only one card of each type per turn: one unit, one spell, one trap, one wonder and one tool (and one Infrastructure, as always)."
## The castle's fights under Mirrors (room numbers of the dungeon list): 2 the Gilded Pantry's Mimic, 9 the Hall of Mirrors' Knight.
const MIRRORS_NODES: Array = [2, 9]


## `harmful`: a player-side rule that hurts the player (the Lab's lower max life), shown as a bad badge.
## Overnight Nov 19 (Part 5.4): the Hall of Final Approvals' fights under Processing Time (3 Intake Clerk, 13 Executive Elevator Operator, 14 Mortimer).
const PROCESSING_TIME_NODES: Array = [3, 13, 14]


## Dec 4 (Part C6): the Lab's +1/+1 is for specimens; the Antechamber's Blast Doors are doors and stay 0/4 as their rule says.
const BLAST_DOOR_ID: String = "TOK-BLASTDOOR"


static func _enhanced_specimens() -> Modifier:
	var modifier: Modifier = CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, 1, Modifier.ANY_COLOR, 1)
	modifier.skip_ids = PackedStringArray([BLAST_DOOR_ID])
	return modifier


static func _rule(rule_name: String, text: String, scope: String, modifiers: Variant, nodes: Array = [], harmful: bool = false) -> Dictionary:
	return {"name": rule_name, "text": text, "scope": scope, "modifiers": modifiers, "nodes": nodes, "harmful": harmful}
