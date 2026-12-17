class_name ProgressionContent
extends RefCounted
## Equipment (New brief, Part B - 10 real pieces, 2 per slot, replacing the original 5
## placeholders) and items. Written to .tres by tools/generate_content.gd.

const K := Modifier.Kind
const KW := CardEnums.Keyword


## New brief, Part B: 10 pieces, 2 per slot - a "basic" (tier 1) piece stocked at the equipment
## vendor from the start, and an "advanced" (tier 2) piece locked behind a level-up reward (see
## docs/design/progression.md). Every effect goes through the Modifier pipeline; new Modifier.Kind
## values added for this brief are documented in core/data/modifier.gd.
static func equipment() -> Dictionary:
	var result: Dictionary = {}
	# Overnight Oct 29 (docs/design/equipment.md, power budget): the two tier-1 Uncommons buff Colorless units only (the early decks' hired
	# rabble), so a board-wide +1 is not on sale at level 5; the any-colour +1 attack moved to the Blade of Earned Reputation (Epic, L13 rack).
	_add(result, _piece("wicked_dagger", "Wicked Dagger", EquipmentData.Slot.WEAPON, "A blade with a reputation it didn't earn honestly. Your Pathless units get +1 attack.", [_mod(K.STAT_CHANGE, 1, int(Affinity.Type.NEUTRAL), 0)]))
	_add(result, _piece("earned_blade", "Blade of Earned Reputation", EquipmentData.Slot.WEAPON, "It finally did something to deserve the stories. Your units get +1 attack.", [_mod(K.STAT_CHANGE, 1, Modifier.ANY_COLOR, 0)], true))
	_add(result, _piece("flamethrower", "Flamethrower", EquipmentData.Slot.WEAPON, "Alchemist's fire in a backpack tank. At the start of your turn, deal 1 damage to each opposing unit.", [_mod_effect(K.START_OF_TURN_EFFECT, _effect(CardEnums.EffectOp.DEAL_DAMAGE, 1, CardEnums.TargetKind.ALL_ENEMY_UNITS))], true))
	_add(result, _piece("extra_pocket", "Extra Pocket", EquipmentData.Slot.RELIC, "Sewn in where no one thinks to look. You can use each equipped item twice per duel. The first use spends one copy, and the second is free, even if it was your last copy.", [_mod(K.ITEM_USES_PER_BATTLE, 1)]))
	_add(result, _piece("cheaters_dice", "Cheater's Dice", EquipmentData.Slot.RELIC, "They only ever land the way you need them to. You always go first.", [_mod(K.ALWAYS_FIRST, 1)], true))
	_add(result, _piece("travelers_boots", "Traveler's Boots", EquipmentData.Slot.BOOTS, "Worn thin by roads longer than this one. Draw an extra card at the start of your first turn.", [_mod(K.FIRST_TURN_EXTRA_DRAW, 1)]))
	_add(result, _piece("hover_boots", "Hover Boots", EquipmentData.Slot.BOOTS, "A finger's width of clearance, always. Your units have Flying, and can block only units with Flying.", [_mod(K.GRANT_KEYWORD_TO_UNITS, int(KW.FLYING), Modifier.ANY_COLOR, 0), _mod(K.CANNOT_BLOCK, 1)], true))
	_add(result, _piece("solid_plate", "Solid Plate", EquipmentData.Slot.ARMOR, "Unglamorous, unyielding. Your Pathless units get +1 defense.", [_mod(K.STAT_CHANGE, 0, int(Affinity.Type.NEUTRAL), 1)]))
	_add(result, _piece("thorned_loincloth", "Thorned Loincloth", EquipmentData.Slot.ARMOR, "Nobody enjoys being the one who has to remove this from a corpse. Max HP -2. Whenever an enemy unit attacks you, it takes 1 damage.", [_mod(K.MAX_HP, -2), _mod_effect(K.RETALIATE_ON_ATTACK, _effect(CardEnums.EffectOp.DEAL_DAMAGE, 1, CardEnums.TargetKind.ALL_ATTACKERS))], true))
	_add(result, _piece("xray_goggles", "X-Ray Goggles", EquipmentData.Slot.HELM, "Everything looks the same underneath. The opponent's hand is revealed to you (its face-down traps stay hidden).", [_mod(K.REVEAL_OPPONENT_HAND, 1)]))
	_add(result, _piece("big_brain_beret", "Big Brain Beret", EquipmentData.Slot.HELM, "It itches, but it's undeniably working. Draw an extra card each turn, but you can play only one non-infrastructure card per turn. Max HP -2.", [_mod(K.EXTRA_DRAWS, 1), _mod(K.MAX_NON_INFRASTRUCTURE_PLAYS_PER_TURN, 1), _mod(K.MAX_HP, -2)], true))
	GearText.split_all(result)  # Fable big pass Nov 23: no flavour inside the rules text (one display order on every screen)
	return result


## Brief 5: equipment that only the D.N.A. zone hands out (kept out of `equipment`, which the town
## equipment vendor and its tests treat as the 10 vendor pieces).
static func zone_equipment() -> Dictionary:
	var result: Dictionary = {}
	_add(result, _piece("courier_lanyard", "Soul Courier's Lanyard", EquipmentData.Slot.RELIC, "Everything is routed exactly where you need it. Draw an extra card on your first turn. Max HP +2.", [_mod(K.FIRST_TURN_EXTRA_DRAW, 1), _mod(K.MAX_HP, 2)], true))
	_add(result, _piece("swole_belt", "Gainsmith's Lifting Belt", EquipmentData.Slot.ARMOR, "Brace the core, brace the deck. Max HP +3 and your Beefcake units get +1 defense.", [_mod(K.MAX_HP, 3), _mod(K.STAT_CHANGE, 0, int(Affinity.Type.BEEFCAKE), 1)], true))  # Oct 29: Beefcake-only (a board-wide +1 at level 5 is over the budget)
	_add(result, _piece("head_chef_ladle", "Head Chef's Ladle", EquipmentData.Slot.WEAPON, "Heavy, battered and trusted by a hundred golems. At the start of your turn, gain 1 HP.", [_mod_effect(K.START_OF_TURN_EFFECT, _effect(CardEnums.EffectOp.GAIN_HP, 1, CardEnums.TargetKind.CONTROLLER))], true))
	_add(result, _piece("seed_satchel", "Refusemancer Seed Satchel", EquipmentData.Slot.RELIC, "Every pocket holds something that wants to grow. At the start of your turn, your units get +0/+1 permanently.", [_mod_effect(K.START_OF_TURN_EFFECT, _effect_ab(CardEnums.EffectOp.BUFF, 0, 1, CardEnums.TargetKind.ALL_ALLY_UNITS))], true))
	_add_zone_pieces(result)
	_add_resource_gear(result)
	_add_vault_gear(result)
	_add_lab_gear(result)
	ArenaContent.add_equipment(result)
	ExpansionGear.add_all(result)
	DraftGear.add_all(result)  # Draft mode, Phase 1: the eight pieces of the draft quest line (two of them on Bertram's stall)
	OldWellQuest.add_equipment(result)  # Overnight Oct 19-20, Part 6: the Old Well secret quest's relic
	# Overnight Nov 7-8, Part 6.3 / Fixes Nov 8: the Cardsharp's Circuit prize, Dex's Matching Pair (boots, the slot with the fewest pieces).
	var pair: EquipmentData = _piece(CardMatchCircuit.PRIZE_ID, "Dex's Matching Pair", EquipmentData.Slot.BOOTS, "Once each turn, when you play your first non-Infrastructure card, if it costs %d or less, draw a copy of that card from your deck (if there is one)." % MATCHING_PAIR_MAX_COST, [_mod(K.DRAW_COPY_FIRST_PLAY, 1, Modifier.ANY_COLOR, MATCHING_PAIR_MAX_COST)], true)
	pair.tier = 3
	pair.source = "The Cardsharp's Circuit (Dex Shufflewick's final table)"
	pair.flavor_text = "Every card has a twin somewhere. Dex just knows where to look."
	_add(result, pair)
	Lieutenants.add_equipment(result)  # Oct 21: the four lieutenants' relics
	result[EquipmentRarity.STARTER_BLADE] = EquipmentRarity.starter_blade()  # Overnight Oct 17: the armory quest's reward
	GearText.split_all(result)  # Fable big pass Nov 23: no flavour inside the rules text (one display order on every screen)
	return result


const G := CardEnums.TargetKind
const D := CardEnums.Duration
const K2 := CardEnums.Keyword


## `tokens` is the same dict `ContentDefinitions.build_tokens()` produces - Summoning Charm summons the sheet's Militia token.
static func items(tokens: Dictionary = {}) -> Dictionary:
	var result: Dictionary = {}
	# Nov 2 pass, Part 4 (docs/design/items_nov2.md): every description states the effect in plain words - numbers, target, duration; a flavour
	# line after the rules where it fits. Nov 3-4, Part B1: every item is single-use - one bought = one charge, one use spends it for good (the
	# old "Three uses" texts went; the UI says "Single-use" and the charges owned). Each equipped item still works once per battle.
	# Nov 3-4, Part B4: the Healing Draught is the Energy Draught (same bottle): +1 energy of a Path in your deck, this turn only.
	_add_item(result, "energy_draught", "Energy Draught", "Choose a Path in your deck: gain 1 energy of that Path this turn. A fizzy kick in a familiar bottle.", 1, CardEnums.EffectOp.ADD_ENERGY, 1)
	_add_item(result, "vitality_charm", "Vitality Charm", "You heal 2 HP. A small, steady comfort.", 1, CardEnums.EffectOp.GAIN_HP, 2)
	_add_item(result, "reckless_tonic", "Reckless Tonic", "You heal 5 HP in one big gulp - but 1 in 4 times it backfires and deals 1 damage to you instead.", 1, CardEnums.EffectOp.GAIN_HP, 5)  # Oct 29: 6 -> 5; Nov 2: priced weak (45 -> 30); Nov 3: it may backfire
	# Overnight Nov 2-3, Part 2: reckless - 1 in 4 uses deal 1 damage instead (docs/design/sim/items_nov3_tonic.md: every odds from 1 in 6 to 1 in 3
	# sits with the Vitality Charm within the sim's noise; expected 3.5 HP against the charm's 4 over two uses)
	(result["reckless_tonic"] as ItemData).backfire_chance = TONIC_BACKFIRE_CHANCE
	(result["reckless_tonic"] as ItemData).backfire_damage = 1
	# New brief, Part F: 10 basic consumables, usable in battle (item bar, targeting where the
	# effect needs it) as well as between fights - the same effect either way.
	_add_item(result, "healing_salve", "Healing Salve", "You heal 4 HP.", 1, CardEnums.EffectOp.GAIN_HP, 4, 0, D.PERMANENT, G.CONTROLLER)
	# Nov 2: mending a unit did nothing (unit damage clears each turn; the sim never used it). Now a lasting +0/+2: the sturdy-unit job the
	# Sharpening Stone's one-turn +2/+2 does not do (sim: +5.2 points at level 6, the +0/+3-this-turn version was +11.5 and too strong at 30 gold).
	_add_item(result, "power_wraps", "Power Wraps", "One of your units gets +0/+2 for the rest of the battle.", 1, CardEnums.EffectOp.BUFF, 0, 2, D.PERMANENT, G.CHOSEN_UNIT_ALLY)
	# Nov 2: Draw 2 was the strongest item on the shelf at 45 gold (sim +12.5 points); Draw 1 (+9.4) sits with the Firebrand and the Stone.
	_add_item(result, "scroll_of_insight", "Scroll of Insight", "You draw 1 card.", 1, CardEnums.EffectOp.DRAW, 1, 0, D.PERMANENT, G.CONTROLLER)
	_add_item(result, "firebrand_charm", "Firebrand Charm", "Deal 2 damage to one enemy unit.", 1, CardEnums.EffectOp.DEAL_DAMAGE, 2, 0, D.PERMANENT, G.CHOSEN_UNIT_ENEMY)
	_add_item(result, "sharpening_stone", "Sharpening Stone", "One of your units gets +2/+2 until the end of this turn.", 1, CardEnums.EffectOp.BUFF, 2, 2, D.END_OF_TURN, G.CHOSEN_UNIT_ALLY)
	# Nov 2: the high shelf opens at level 17 now (was 6); its five items are worth the wait: more uses or bigger numbers, priced for late gold.
	_add_item(result, "binding_chains", "Binding Chains", "Return one enemy unit to its owner's hand.", 1, CardEnums.EffectOp.SEND_BACK, 0, 0, D.PERMANENT, G.CHOSEN_UNIT_ENEMY)
	_add_item(result, "silence_powder", "Silence Powder", "The opponent tosses 1 random card from their hand.", 1, CardEnums.EffectOp.TOSS, 1, 0, D.PERMANENT, G.OPPONENT)
	_add_item(result, "grave_dust", "Grave Dust", "The opponent buries the top 6 cards of their deck.", 1, CardEnums.EffectOp.BURY, 6, 0, D.PERMANENT, G.OPPONENT)
	_add_resource_item(result, "iron_ration", "Iron Ration", "You create 2 Iron.", ResourceKind.Kind.IRON, 2)
	_add_resource_item(result, "spice_pouch", "Spice Pouch", "You create 2 Ingredients.", ResourceKind.Kind.INGREDIENT, 2)
	_add_resource_item(result, "bag_of_rubbish", "Bag of Rubbish", "You create 2 Garbage.", ResourceKind.Kind.GARBAGE, 2)  # Dec 16: 2, like the other three (was 3)
	_add_resource_item(result, "blank_form", "Blank Form", "You create 2 Red Tape.", ResourceKind.Kind.RED_TAPE, 2)
	var militia: CardData = tokens.get("T-16") as CardData
	if militia == null:
		militia = CardBuilder.token("T-16", "Militia", 1, 1)
	_add_item(result, "summoning_charm", "Summoning Charm", "Summon two 1/1 Militia tokens on your side.", 1, CardEnums.EffectOp.SUMMON_TOKEN, 2, 0, D.PERMANENT, G.CONTROLLER, null, militia)
	_add_item(result, "ward_sigil", "Ward Sigil", "One of your units gains Untouchable until the end of this turn.", 1, CardEnums.EffectOp.GRANT_KEYWORD, 0, 0, D.END_OF_TURN, G.CHOSEN_UNIT_ALLY, K2.UNTOUCHABLE)
	_add_item(result, "hearty_pie", "Hearty Pot Pie", "You heal 6 HP. Baked at the Grand Pantry oven.", 1, CardEnums.EffectOp.GAIN_HP, 6, 0, D.PERMANENT, G.CONTROLLER)
	return result


static func _add_resource_item(result: Dictionary, id: String, title: String, description: String, kind: ResourceKind.Kind, count: int) -> void:
	_add_item(result, id, title, description, 1, CardEnums.EffectOp.CREATE_RESOURCE, int(kind), count, D.PERMANENT, G.CONTROLLER)


static func _piece(id: String, title: String, slot: EquipmentData.Slot, description: String, modifiers: Array[Modifier], advanced: bool = false) -> EquipmentData:
	var piece: EquipmentData = EquipmentData.new()
	piece.id = id
	piece.source_name = title
	piece.source_kind = ModifierSource.SourceKind.EQUIPMENT
	piece.slot = slot
	piece.description = description
	piece.modifiers = modifiers
	piece.advanced = advanced
	return piece


## Fable Nov 22 night: Dex's Matching Pair copies only a first card that costs this much or less (the modifier's `value2`; 0 = any cost).
const MATCHING_PAIR_MAX_COST: int = 3


static func _mod(kind: Modifier.Kind, value: int, color: int = Modifier.ANY_COLOR, value2: int = 0) -> Modifier:
	var modifier: Modifier = Modifier.new()
	modifier.kind = kind
	modifier.value = value
	modifier.value2 = value2
	modifier.color = color
	return modifier


## A modifier whose payload is a full EffectData (START_OF_TURN_EFFECT, RETALIATE_ON_ATTACK, ...).
static func _mod_effect(kind: Modifier.Kind, effect_data: EffectData) -> Modifier:
	var modifier: Modifier = Modifier.new()
	modifier.kind = kind
	modifier.effect = effect_data
	return modifier


static func _effect(op: CardEnums.EffectOp, amount: int, target: CardEnums.TargetKind) -> EffectData:
	var effect: EffectData = EffectData.new()
	effect.op = op
	effect.amount = amount
	effect.target = target
	return effect


static func _effect_ab(op: CardEnums.EffectOp, amount: int, amount2: int, target: CardEnums.TargetKind) -> EffectData:
	var effect: EffectData = _effect(op, amount, target)
	effect.amount2 = amount2
	return effect


static func _add(result: Dictionary, piece: EquipmentData) -> void:
	result[piece.id] = piece


## Overnight Nov 2-3, Part 2: the Reckless Tonic's backfire odds (its description says "1 in 4": keep the two together).
const TONIC_BACKFIRE_CHANCE: float = 0.25


static func _add_item(
	result: Dictionary, id: String, title: String, description: String, uses: int,
	op: CardEnums.EffectOp, amount: int, amount2: int = 0,
	duration: CardEnums.Duration = CardEnums.Duration.PERMANENT,
	target: CardEnums.TargetKind = CardEnums.TargetKind.CONTROLLER,
	keyword: Variant = null, token: CardData = null,
) -> void:
	var data: ItemData = ItemData.new()
	data.id = id
	data.display_name = title
	data.description = description
	data.uses = uses
	var effect: EffectData = EffectData.new()
	effect.op = op
	effect.amount = amount
	effect.amount2 = amount2
	effect.duration = duration
	effect.target = target
	if keyword != null:
		effect.keyword = keyword as CardEnums.Keyword
	if token != null:
		effect.token = token
	data.effect = effect
	result[id] = data


## Brief 8, Part C: one extra piece per zone beyond the puzzle rewards, each with its own new modifier hook (slots varied:
## relic, weapon, helm, boots). Obtained as zone quest rewards (see `ZoneQuestDefinitions`):
##  - Compliance Clipboard (D.N.A., relic)       <- *Compliance Audit* (END_OF_TURN_EFFECT)
##  - Spotter's Barbell (Gainlands, weapon)      <- *Clear the Lanes* (ON_CREATURE_ENTER_EFFECT)
##  - Head Chef's Toque (Endless Buffet, helm)   <- *Bake Me a Pie* (LIFE_GAIN_BONUS)
##  - Compost Boots (Verdant Dump, boots)        <- *Unblock the Stream* (ON_ALLY_DEATH_EFFECT)
## Brief 14: one piece per Path that works on Resources (quest rewards of the Capital's Path quests).
static func _add_resource_gear(result: Dictionary) -> void:
	var knuckles: EquipmentData = _piece("iron_knuckles", "Iron Knuckles", EquipmentData.Slot.WEAPON, "Start every duel with 2 Iron.", [_mod(K.STARTING_RESOURCES, 2, Modifier.ANY_COLOR, int(ResourceKind.Kind.IRON))], true)
	knuckles.flavor_text = "Heavy enough to count as a gym membership."
	_add(result, knuckles)
	var apron: EquipmentData = _piece("pantry_apron", "Pantry Apron", EquipmentData.Slot.ARMOR, "Start every duel with 2 Ingredients, and whenever you create Ingredients, create 1 extra (so you start with 3).", [_mod(K.STARTING_RESOURCES, 2, Modifier.ANY_COLOR, int(ResourceKind.Kind.INGREDIENT)), _mod(K.RESOURCE_BONUS, 1, Modifier.ANY_COLOR, int(ResourceKind.Kind.INGREDIENT))], true)
	apron.flavor_text = "Stained in every colour of dinner."
	_add(result, apron)
	var lid: EquipmentData = _piece("bin_lid", "Bin Lid Helm", EquipmentData.Slot.HELM, "Whenever you create Garbage, create 1 extra.", [_mod(K.RESOURCE_BONUS, 1, Modifier.ANY_COLOR, int(ResourceKind.Kind.GARBAGE))], true)
	lid.flavor_text = "Smells like victory, mostly."
	_add(result, lid)
	var stamp: EquipmentData = _piece("clerks_stamp", "Clerk's Stamp", EquipmentData.Slot.RELIC, "Start every duel with 1 Red Tape and 1 Contract.", [_mod(K.STARTING_RESOURCES, 1, Modifier.ANY_COLOR, int(ResourceKind.Kind.RED_TAPE)), _mod(K.STARTING_RESOURCES, 1, Modifier.ANY_COLOR, int(ResourceKind.Kind.CONTRACT))], true)
	stamp.flavor_text = "Approved. Denied. Approved again, in triplicate."
	_add(result, stamp)


static func _add_zone_pieces(result: Dictionary) -> void:
	var clipboard: EquipmentData = _piece("compliance_clipboard", "Compliance Clipboard", EquipmentData.Slot.RELIC, "At the end of your turn, the opponent loses 1 HP.", [_mod_effect(K.END_OF_TURN_EFFECT, _effect(CardEnums.EffectOp.LOSE_HP, 1, CardEnums.TargetKind.OPPONENT))], true)
	clipboard.flavor_text = "Every box ticked is a little paper cut. Nobody has ever read what it says."
	_add(result, clipboard)
	var barbell_mod: Modifier = _mod_effect(K.ON_UNIT_ENTER_EFFECT, _effect(CardEnums.EffectOp.DEAL_DAMAGE, 1, CardEnums.TargetKind.OPPONENT))
	barbell_mod.color = int(Affinity.Type.BEEFCAKE)  # Oct 29: Beefcake units only (+17 points at level 5 for every unit)
	var barbell: EquipmentData = _piece("spotters_barbell", "Spotter's Barbell", EquipmentData.Slot.WEAPON, "Whenever a Beefcake unit enters the field under your control, deal 1 damage to the opponent.", [barbell_mod], true)
	barbell.flavor_text = "Every new face gets a free rep. Somebody is always counting out loud."
	_add(result, barbell)
	var toque: EquipmentData = _piece("head_chef_toque", "Head Chef's Toque", EquipmentData.Slot.HELM, "Whenever you gain HP, gain 1 extra HP.", [_mod(K.HP_GAIN_BONUS, 1)], true)
	toque.flavor_text = "Tall, white and slightly stained. Seconds are always an option while it is on."
	_add(result, toque)
	var boots: EquipmentData = _piece("compost_boots", "Compost Boots", EquipmentData.Slot.BOOTS, "Whenever a unit of yours dies, your units get +0/+1 permanently.", [_mod_effect(K.ON_ALLY_DEATH_EFFECT, _effect_ab(CardEnums.EffectOp.BUFF, 0, 1, CardEnums.TargetKind.ALL_ALLY_UNITS))], true)
	boots.flavor_text = "Squelch, squelch, grow. What falls feeds what stands."
	_add(result, boots)


## Brief 16, Group G: the exclusive reward of the Four-Seal Vault (never sold): a relic that holds one of each Path's Resources and a little extra life.
## Story v2 Part H: the Path-ology Lab's first-clear equipment (placeholder numbers).
static func _add_lab_gear(result: Dictionary) -> void:
	var lens: EquipmentData = _piece("siphons_lens", "Siphon's Lens", EquipmentData.Slot.RELIC, "A glass lens from the draining chamber, ground to see all four Paths at once. You draw an extra card each turn and gain 1 energy of any Path each turn. Max HP -2.", [
		_mod(K.MAX_HP, -2),  # Fable Nov 22 night: was +2 (an extra card a turn had no price)
		_mod(K.EXTRA_DRAWS, 1),
		# Dec 17 day (Part C): and 1 energy of any Path at the start of each of the wearer's turns
		_mod_effect(K.START_OF_TURN_EFFECT, _effect(CardEnums.EffectOp.ADD_ENERGY, 1, CardEnums.TargetKind.CONTROLLER)),
	], true)  # Oct 29: an Epic's worth (it drew one card on the first turn only)
	lens.flavor_text = "It was built to measure a boy. It works much better on someone who is allowed to look back."
	_add(result, lens)


static func _add_vault_gear(result: Dictionary) -> void:
	var signet: EquipmentData = _piece("four_seal_signet", "Four-Seal Signet", EquipmentData.Slot.RELIC, "Max HP +5. Start every duel with 1 Iron, 1 Ingredient, 1 Garbage and 1 Red Tape, and draw an extra card on your first turn.", [
		_mod(K.MAX_HP, 5),
		_mod(K.FIRST_TURN_EXTRA_DRAW, 1),
		_mod(K.STARTING_RESOURCES, 1, Modifier.ANY_COLOR, int(ResourceKind.Kind.IRON)),
		_mod(K.STARTING_RESOURCES, 1, Modifier.ANY_COLOR, int(ResourceKind.Kind.INGREDIENT)),
		_mod(K.STARTING_RESOURCES, 1, Modifier.ANY_COLOR, int(ResourceKind.Kind.GARBAGE)),
		_mod(K.STARTING_RESOURCES, 1, Modifier.ANY_COLOR, int(ResourceKind.Kind.RED_TAPE)),
	], true)
	signet.flavor_text = "Four rings fused into one. Each remembers a Path, and none of them agree on much."
	_add(result, signet)
