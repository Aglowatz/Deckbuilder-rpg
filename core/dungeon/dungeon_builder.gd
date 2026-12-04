class_name DungeonBuilder
extends RefCounted
## Builds the playable dungeon from the designer's list: a `DungeonCatalog.Blueprint` (IDs, node list, types, links, positions) plus the hand-written content block
## (`data/dungeons/dungeon_content.json`: foes, events, challenges, loot, text) become a `MainDungeonDef` (foes, events, challenges, rewards) and a `DungeonMap`.
## The five main dungeons and the six side dungeons all come through here; the dungeon classes (`HouseOfGainsDungeon`...) only add what is special to them.

const K := DungeonMap.Kind
const BOSS_MARKER: String = "PRIMM_BOSS"
## Nov 25 night (Part G): the card types a curse may ban ("ban_spell=1"), as CardEnums.CardType ordinals.
const BANNABLE_TYPES: Dictionary = {"spell": CardEnums.CardType.SPELL, "tool": CardEnums.CardType.TOOL, "trap": CardEnums.CardType.TRAP, "wonder": CardEnums.CardType.WONDER}
const DEFAULT_REWARD_GOLD: int = Economy.MAIN_FIRST_CLEAR_GOLD
const DEFAULT_REWARD_XP: int = 150
const SIDE_REWARD_GOLD: int = Economy.SIDE_FIRST_CLEAR_GOLD  # Overnight Oct 29: 100 (was 30, noise next to the nodes)
const SIDE_REPEAT_GOLD: int = Economy.SIDE_REPEAT_GOLD
const MAIN_REPEAT_GOLD: int = Economy.MAIN_REPEAT_GOLD
const AFFINITY_BY_NAME: Dictionary = {
	"beefcake": Affinity.Type.BEEFCAKE, "gourmand": Affinity.Type.GOURMAND, "necrocrat": Affinity.Type.NECROCRAT, "refusemancer": Affinity.Type.REFUSEMANCER,
}


## The map node kind of a CSV node type.
static func kind_of(type: String) -> DungeonMap.Kind:
	match type:
		"start":
			return K.START
		"elite":
			return K.ELITE
		"boss":
			return K.BOSS
		"treasure":
			return K.TREASURE
		"event":
			return K.EVENT
		"challenge":
			return K.CHALLENGE
		"heal":
			return K.SHRINE
		"rescue":
			return K.RESCUE
	return K.BATTLE


static func event_id_of(blueprint: DungeonCatalog.Blueprint, number: int) -> String:
	return "dg_%s_%d" % [blueprint.id.to_lower().replace("-", "_"), number]


# ---- The definition: foes, events, challenges, rewards -----------------------------------------


static func build_def(blueprint: DungeonCatalog.Blueprint) -> MainDungeonDef:
	var content: Dictionary = DungeonCatalog.content_for(blueprint.id)
	var def: MainDungeonDef = MainDungeonDef.new()
	def.dungeon_id = blueprint.id
	def.zone_id = blueprint.zone_id
	def.dungeon_name = blueprint.dungeon_name
	def.reward_card_id = blueprint.reward_card_id()
	def.reward_gold = SIDE_REWARD_GOLD if blueprint.is_side() else DEFAULT_REWARD_GOLD
	# Fable pass Nov 1 (Part 3): a first clear pays XP scaled with the dungeon's tier (a side dungeon paid none before).
	def.reward_xp = DungeonClearBonus.side_xp(blueprint.id) if blueprint.is_side() else DungeonClearBonus.main_xp(blueprint.id)
	var defaults: Dictionary = content.get("defaults", {}) as Dictionary
	var foes: Dictionary = content.get("foes", {}) as Dictionary
	var battle_index: int = 0
	for node: DungeonCatalog.BlueprintNode in blueprint.nodes:
		var kind: DungeonMap.Kind = node_kind(node, content)
		if DungeonMap.is_battle_kind(kind):
			_add_foe(def, blueprint, node, kind, foes.get(str(node.number)), defaults, content, battle_index)
			battle_index += 1
		elif kind == K.EVENT or kind == K.RESCUE:
			_add_event(def, blueprint, node, content)
		elif kind == K.CHALLENGE:
			_add_challenge(def, blueprint, node, content)
	return def


## Fable Nov 21 (Part 4.1): a heal room ("heal" in the dungeon list, a full heal) whose dungeon content holds an event under its node
## number is a CHOICE room instead: the four main-zone dungeons' heal rooms offer "heal 5 HP for a cost" or "do nothing". A heal room
## with no such event stays a full heal (the Forgotten Cave, Primm's Castle, the Path-ology Lab).
static func node_kind(node: DungeonCatalog.BlueprintNode, content: Dictionary) -> DungeonMap.Kind:
	var kind: DungeonMap.Kind = kind_of(node.type)
	if kind == K.SHRINE and (content.get("events", {}) as Dictionary).has(str(node.number)):
		return K.EVENT
	return kind


## The dungeons whose heal room is still a full heal, for the report: [dungeon id, room name].
static func full_heal_rooms() -> Array[Array]:
	var result: Array[Array] = []
	for blueprint: DungeonCatalog.Blueprint in DungeonCatalog.all():
		var content: Dictionary = DungeonCatalog.content_for(blueprint.id)
		for node: DungeonCatalog.BlueprintNode in blueprint.nodes:
			if node_kind(node, content) == K.SHRINE:
				result.append([blueprint.id, node.node_name])
	return result


## The name of the foe fought at `node` (the blueprint's name for it).
static func foe_name_of(blueprint: DungeonCatalog.Blueprint, node: DungeonCatalog.BlueprintNode) -> String:
	var spec: Variant = (DungeonCatalog.content_for(blueprint.id).get("foes", {}) as Dictionary).get(str(node.number))
	var name: String = ""
	if spec is Dictionary:
		name = str((spec as Dictionary).get("name", ""))
	elif spec != null:
		name = str(spec)
	if name == BOSS_MARKER:
		return PrimmBoss.BOSS_FOE
	return name if not name.is_empty() else "%s Guard" % node.node_name


static func _add_foe(def: MainDungeonDef, blueprint: DungeonCatalog.Blueprint, node: DungeonCatalog.BlueprintNode, kind: DungeonMap.Kind, spec: Variant, defaults: Dictionary, content: Dictionary, index: int) -> void:
	var name: String = foe_name_of(blueprint, node)
	if def.foes.has(name):
		return
	var archetypes: Array = defaults.get("archetypes", ["colorless_regime"]) as Array
	var icons: Array = defaults.get("icons", ["lorc/imp"]) as Array
	var ais: Array = defaults.get("ais", ["Balanced"]) as Array
	var data: Dictionary = spec as Dictionary if spec is Dictionary else {}
	var deck_key: String = str(data.get("deck", archetypes[index % archetypes.size()]))
	var icon: String = str(data.get("icon", icons[index % icons.size()]))
	var ai: String = str(data.get("ai", ais[index % ais.size()]))
	var hp: int = int(data.get("hp", 14 + (index % 3)))
	var recipe: Dictionary = {}
	if kind == K.BOSS:
		var boss: Dictionary = content.get("boss", {}) as Dictionary
		if name == PrimmBoss.BOSS_FOE:
			def.add_foe(name, PrimmBoss.phase(0).hp, "Balanced", PrimmBoss.phase(0).recipe, "cathelineau/old-king")
			return
		deck_key = str(boss.get("deck", deck_key))
		hp = int(boss.get("hp", 28))
		icon = str(boss.get("icon", icon))
		recipe = EnemyDecks.with_cards(EnemyDecks.recipe(deck_key, int(boss.get("infra", 17))), (boss.get("extra", {}) as Dictionary).duplicate())
		if boss.get("cards") is Dictionary:
			recipe = _exact_recipe(boss["cards"] as Dictionary)  # Fable Nov 24: a hand-made deck, card by card
		def.add_foe(name, hp, str(boss.get("ai", data.get("ai", "Balanced"))), recipe, icon)
		_foe_extras(def.foe(name), boss)
		# Fable pass Nov 1 (boss tempo): every boss opens with a setup window (`setup_turns` in its block; the default otherwise).
		EncounterModifiers.ensure_setup_rule(name, BossTempo.turns_of(boss))
		return
	var size: int = int(data.get("size", (31 if kind == K.ELITE else 27 + index % 3)))
	# Rebalance Part E: "infra" sets how many basic Infrastructure the foe runs (default 16); every basic that enters makes a resource, so
	# a Beefcake foe with 16 basics in 26 cards is an Iron fountain.
	var infra: int = int(data.get("infra", defaults.get("infra", 16)))
	if kind == K.ELITE and not data.has("hp"):
		hp = 19
	if data.has("mixed"):
		var paths: Array[Affinity.Type] = []
		for path_name: Variant in data["mixed"] as Array:
			paths.append(AFFINITY_BY_NAME[str(path_name)] as Affinity.Type)
		recipe = EnemyDecks.mixed(deck_key, size, paths, infra)
	else:
		recipe = EnemyDecks.trimmed(deck_key, size, infra)
	if data.has("extra"):
		recipe = EnemyDecks.with_cards(recipe, (data["extra"] as Dictionary).duplicate())
	if data.get("cards") is Dictionary:
		recipe = _exact_recipe(data["cards"] as Dictionary)  # Fable Nov 24: a hand-made deck, card by card (no archetype)
	def.add_foe(name, hp, ai, recipe, icon)
	_foe_extras(def.foe(name), data)


## Fable Nov 24: "cards" in a foe's block is its whole deck, card id -> copies (the basics included).
static func _exact_recipe(cards: Dictionary) -> Dictionary:
	var recipe: Dictionary = {}
	for id: Variant in cards.keys():
		if int(cards[id]) > 0:
			recipe[str(id)] = int(cards[id])
	return recipe


## Fable Nov 24: the optional "equipment", "skill", "hp_vs_player" and "paths" of a foe's block (`MainDungeonDef.Foe`).
static func _foe_extras(fighter: MainDungeonDef.Foe, data: Dictionary) -> void:
	if fighter == null:
		return
	for id: Variant in data.get("equipment", []) as Array:
		fighter.equipment.append(str(id))
	fighter.skill = str(data.get("skill", ""))
	fighter.has_hp_vs_player = data.has("hp_vs_player")
	fighter.hp_vs_player = int(data.get("hp_vs_player", 0))
	fighter.paths_text = str(data.get("paths", ""))


static func _add_event(def: MainDungeonDef, blueprint: DungeonCatalog.Blueprint, node: DungeonCatalog.BlueprintNode, content: Dictionary) -> void:
	var spec: Variant = (content.get("events", {}) as Dictionary).get(str(node.number))
	var data: Dictionary = spec as Dictionary if spec is Dictionary else {}
	if data.has("ref"):
		return
	var id: String = event_id_of(blueprint, node.number)
	var event: DungeonEvent = DungeonEvent.make(id)
	if data.is_empty():
		data = _default_event(node)
	DungeonCatalog.set_text(event.title_key(), [str(data.get("title", node.node_name))])
	DungeonCatalog.set_text(event.body_key(), [str(data.get("body", ""))])
	var choices: Array = data.get("choices", []) as Array
	for index: int in range(choices.size()):
		var choice: Array = choices[index] as Array
		DungeonCatalog.set_text(event.choice_key(index), [str(choice[0])])
		DungeonCatalog.set_text(event.result_key(index), [str(choice[1])])
		var outcomes: Array[DungeonEvent.Outcome] = []
		for token_index: int in range(2, choice.size()):
			var outcome: DungeonEvent.Outcome = event_outcome(str(choice[token_index]), def)
			if outcome != null:
				outcomes.append(outcome)
		if outcomes.is_empty():
			outcomes.append(DungeonEvent.nothing())
		event.choice(outcomes)
	def.add_event(event)


static func _default_event(node: DungeonCatalog.BlueprintNode) -> Dictionary:
	return {
		"title": node.node_name,
		"body": "%s. Something here is worth a closer look." % node.node_name,
		"choices": [
			["Look around", "You find a little something and take it.", "gold:30"],
			["Rest a moment", "You catch your breath.", "heal:3"],
		],
	}


## One effect token of an event choice ("heal:3", "boon:Name|max_hp=2,atk=1", "sever"...) as an outcome (null for an unknown token).
static func event_outcome(token: String, def: MainDungeonDef) -> DungeonEvent.Outcome:
	var parts: PackedStringArray = token.split(":", true, 1)
	var arg: String = parts[1] if parts.size() > 1 else ""
	match parts[0]:
		"heal":
			return DungeonEvent.heal(int(arg))
		"damage":
			return DungeonEvent.damage(int(arg))
		"gold":
			return DungeonEvent.gold(int(arg))
		"pay":
			return DungeonEvent.pay_gold(int(arg))
		"card":
			return DungeonEvent.card(arg)
		"lose":
			# Fable Nov 21 (Part 4): "lose:1" - a random non-basic card leaves the deck for the rest of this run. The token was written in
			# two choices (the Corrupted Pantry's ladle, the Weeping Compost Pool) but not read here, so both were free.
			return DungeonEvent.lose_card()
		"boon", "curse":
			# A curse is a boon with negative numbers: it lasts for the rest of the dungeon.
			return DungeonEvent.boon(boon_from(arg))
		"rescue":
			return DungeonEvent.boon(def.boon)
		"sever":
			return DungeonEvent.boon(RotheartDungeon.severed_boon())
		"nothing":
			return DungeonEvent.nothing()
		"hint":
			# Fable Nov 20: "hint:<words>" is the choice's own bracket text (it replaces the list made from the outcomes)
			return DungeonEvent.hint_text(arg)
		# Nov 25 night (Part G): "check_units:gourmand,5,5|Head Chef's Nod|atk=1" (path, units needed, HP lost on a fail | the boon),
		# "reveal_unit:4|Passed the Trial|atk=1" (attack needed | the boon), "shred_type:wonder"
		"check_units":
			var check: PackedStringArray = arg.split("|", true, 1)
			var numbers: PackedStringArray = check[0].split(",")
			if numbers.size() < 3 or check.size() < 2:
				return null
			return DungeonEvent.check_units(numbers[0].strip_edges(), int(numbers[1]), int(numbers[2]), boon_from(check[1]))
		"reveal_unit":
			var reveal: PackedStringArray = arg.split("|", true, 1)
			if reveal.size() < 2:
				return null
			return DungeonEvent.reveal_unit(int(reveal[0]), boon_from(reveal[1]))
		"shred_type":
			return DungeonEvent.shred_type(arg.strip_edges().to_lower())
		# Dec 4 (Part C4, the Lab's Night Shift Break Room): "copy_card" - a copy of the costliest non-basic card of the run's deck joins it
		# for this run; "trim_card" - the cheapest non-basic card leaves it for this run. Neither is random: the result names the card.
		"copy_card":
			return DungeonEvent.copy_card()
		"trim_card":
			return DungeonEvent.trim_card()
	return null


## A boon from "Name|max_hp=2,atk=1,def=1,start_hp=1". Overnight Nov 19 (Part 5): also "next=1" (only the next fight), "draw=1" (+1 card in
## the opening hand), "exhausted=1" (your units enter exhausted), "slow=1" (your first unit enters exhausted), "iron=1" (start the fight with
## Iron), and "foe_atk" / "foe_def" / "foe_hp" / "foe_unit" (the ENEMY gets stronger or starts with a unit: the whole source goes to the
## enemy's side). Fable Nov 21 (Part 4.3), new drawbacks: "first_unit_atk=-2" / "first_unit_def" (the first unit you play gets it, for
## good), "first_draw=-1" (you skip your first card draw), "first_cost=1" (the first card you play each turn costs 1 more), "first_infra=1"
## (your first Infrastructure enters exhausted); on the ENEMY's side "foe_draw=1" (one more card in its opening hand) and
## "foe_first_unit=1" (its first unit gets +1/+1).
static func boon_from(spec: String) -> ModifierSource:
	var halves: PackedStringArray = spec.split("|", true, 1)
	var modifiers: Array[Modifier] = []
	var stats: Dictionary = {}
	if halves.size() > 1:
		for pair: String in halves[1].split(","):
			var kv: PackedStringArray = pair.split("=")
			if kv.size() == 2:
				stats[kv[0].strip_edges()] = int(kv[1])
	if stats.has("max_hp"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.MAX_HP, int(stats["max_hp"])))
	if stats.has("start_hp"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.STARTING_HP, int(stats["start_hp"])))
	if stats.has("atk") or stats.has("def"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, int(stats.get("atk", 0)), Modifier.ANY_COLOR, int(stats.get("def", 0))))
	if stats.has("draw"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.OPENING_HAND_SIZE, int(stats["draw"])))
	if stats.has("exhausted"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.ENTER_EXHAUSTED, int(stats["exhausted"])))
	if stats.has("slow"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.FIRST_UNIT_ENTER_EXHAUSTED, int(stats["slow"])))
	# Fable Nov 20 (Part 2.3): "first=1" - you take the first turn (no coin flip)
	if stats.has("first"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.ALWAYS_FIRST, 1))
	if stats.has("iron"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.STARTING_RESOURCES, int(stats["iron"]), Modifier.ANY_COLOR, int(ResourceKind.Kind.IRON)))
	if stats.has("first_unit_atk") or stats.has("first_unit_def"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.FIRST_UNIT_STAT_CHANGE, int(stats.get("first_unit_atk", 0)), Modifier.ANY_COLOR, int(stats.get("first_unit_def", 0))))
	if stats.has("first_draw"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.FIRST_DRAW_PENALTY, absi(int(stats["first_draw"]))))
	if stats.has("first_cost"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.FIRST_CARD_COST_CHANGE, int(stats["first_cost"])))
	if stats.has("first_infra"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.FIRST_INFRASTRUCTURE_ENTER_EXHAUSTED, 1))
	# Nov 25 night (Part D, the Silver Reserve's boons; Part G, the encounter library): "draws=1" (one more card each turn), "each_res=1"
	# (start each fight with one of each resource: Iron, Red Tape, an Ingredient, Garbage), "infra=1" (start each fight with an
	# Infrastructure from the deck in play), "ban=spell|tool|trap|wonder" as "ban_spell=1"... (you may not play that type), "one_card=1"
	# (one non-Infrastructure card a turn), "trap_copy=1" (the first Trap you set each turn is set twice).
	if stats.has("draws"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.EXTRA_DRAWS, int(stats["draws"])))
	if stats.has("each_res"):
		for kind: ResourceKind.Kind in [ResourceKind.Kind.IRON, ResourceKind.Kind.RED_TAPE, ResourceKind.Kind.INGREDIENT, ResourceKind.Kind.GARBAGE]:
			modifiers.append(CardBuilder.modifier(Modifier.Kind.STARTING_RESOURCES, int(stats["each_res"]), Modifier.ANY_COLOR, int(kind)))
	if stats.has("infra"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.STARTING_INFRASTRUCTURE, int(stats["infra"])))
	for banned: String in BANNABLE_TYPES:
		if stats.has("ban_" + banned):
			modifiers.append(CardBuilder.modifier(Modifier.Kind.BANNED_CARD_TYPE, int(BANNABLE_TYPES[banned])))
	if stats.has("one_card"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.MAX_NON_INFRASTRUCTURE_PLAYS_PER_TURN, maxi(int(stats["one_card"]), 1)))
	if stats.has("trap_copy"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.COPY_FIRST_TRAP, 1))
	var foe: bool = stats.has("foe_atk") or stats.has("foe_def") or stats.has("foe_hp") or stats.has("foe_unit") or stats.has("foe_draw") or stats.has("foe_first_unit")
	if stats.has("foe_draw"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.OPENING_HAND_SIZE, int(stats["foe_draw"])))
	if stats.has("foe_first_unit"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.FIRST_UNIT_STAT_CHANGE, int(stats["foe_first_unit"]), Modifier.ANY_COLOR, int(stats["foe_first_unit"])))
	# Fable Nov 19 (Part 5.2): "foe_unit=16" - the ENEMY starts the fight with token T-16 on the field ("foe_units=2" for two of it)
	if stats.has("foe_unit"):
		var token: CardData = TokenRegistry.data("T-%02d" % int(stats["foe_unit"]))
		if token != null:
			var starting: Modifier = CardBuilder.modifier(Modifier.Kind.STARTING_UNITS, maxi(int(stats.get("foe_units", 1)), 1))
			starting.tokens = [token] as Array[CardData]
			modifiers.append(starting)
	if stats.has("foe_atk") or stats.has("foe_def"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, int(stats.get("foe_atk", 0)), Modifier.ANY_COLOR, int(stats.get("foe_def", 0))))
	if stats.has("foe_hp"):
		modifiers.append(CardBuilder.modifier(Modifier.Kind.MAX_HP, int(stats["foe_hp"])))
	if modifiers.is_empty():
		modifiers.append(CardBuilder.modifier(Modifier.Kind.MAX_HP, 0))
	var source: ModifierSource = MainDungeonDef.boon_source(halves[0].strip_edges(), modifiers)
	source.fights_left = int(stats.get("next", 0))
	source.for_enemy = foe
	return source


static func _add_challenge(def: MainDungeonDef, blueprint: DungeonCatalog.Blueprint, node: DungeonCatalog.BlueprintNode, content: Dictionary) -> void:
	var spec: Variant = (content.get("challenges", {}) as Dictionary).get(str(node.number))
	var data: Dictionary = spec as Dictionary if spec is Dictionary else {}
	if data.has("ref"):
		return
	var id: String = event_id_of(blueprint, node.number)
	if data.is_empty():
		data = {"title": node.node_name, "text": "Your deck is put to the test.", "kind": "infra", "reveal": 5, "threshold": 2, "success": ["heal:3"], "failure": ["lose:2"]}
	var kind: ChallengeData.Kind = ChallengeData.Kind.TOP_N_INFRASTRUCTURE_COUNT
	match str(data.get("kind", "infra")):
		"first_unit_attack":
			kind = ChallengeData.Kind.FIRST_UNIT_ATTACK
		"type_units":
			kind = ChallengeData.Kind.TOP_N_TYPE_COUNT
		"total_cost":
			kind = ChallengeData.Kind.TOP_N_TOTAL_COST
		"unit_defense":
			kind = ChallengeData.Kind.RANDOM_UNIT_DEFENSE
	var challenge: ChallengeData = MainDungeonDef.make_challenge(id, "", "", kind, int(data.get("reveal", 5)), int(data.get("threshold", 2)))
	if str(data.get("card_type", "")) == "unit":
		challenge.card_type = CardEnums.CardType.UNIT
	DungeonCatalog.set_text("challenge.%s.title" % id, [str(data.get("title", node.node_name))])
	DungeonCatalog.set_text("challenge.%s.text" % id, [str(data.get("text", ""))])
	challenge.on_success = _challenge_outcomes(data.get("success", []) as Array)
	challenge.on_failure = _challenge_outcomes(data.get("failure", []) as Array)
	def.add_challenge(challenge)


static func _challenge_outcomes(tokens: Array) -> Array[ChallengeOutcome]:
	var result: Array[ChallengeOutcome] = []
	for token: Variant in tokens:
		var parts: PackedStringArray = str(token).split(":", true, 1)
		var arg: String = parts[1] if parts.size() > 1 else ""
		match parts[0]:
			"heal":
				result.append(MainDungeonDef.outcome(ChallengeOutcome.Kind.HEAL, int(arg), "Heal %d HP." % int(arg)))
			"lose":
				result.append(MainDungeonDef.outcome(ChallengeOutcome.Kind.LOSE_HP, int(arg), "Lose %d HP." % int(arg)))
			# Dec 4 (Part C2): amount 0 = "as much as the revealed unit's defence" (ChallengeData.Kind.RANDOM_UNIT_DEFENSE)
			"heal_def":
				result.append(MainDungeonDef.outcome(ChallengeOutcome.Kind.HEAL, 0, "Heal HP equal to its defence."))
			"lose_def":
				result.append(MainDungeonDef.outcome(ChallengeOutcome.Kind.LOSE_HP, 0, "Lose HP equal to its defence."))
			"boon":
				var boon: ModifierSource = boon_from(arg)
				var outcome: ChallengeOutcome = MainDungeonDef.outcome(ChallengeOutcome.Kind.GAIN_BOON, 0, "Gain the boon %s." % boon.source_name)
				outcome.boon = boon
				result.append(outcome)
	return result


# ---- The map -------------------------------------------------------------------------------------


static func build_map(blueprint: DungeonCatalog.Blueprint, def: MainDungeonDef) -> DungeonMap:
	var content: Dictionary = DungeonCatalog.content_for(blueprint.id)
	var map: DungeonMap = DungeonMap.new()
	map.dungeon_name = blueprint.dungeon_name
	var ids: Dictionary = {}
	var has_start: bool = false
	for node: DungeonCatalog.BlueprintNode in blueprint.nodes:
		if node.type == "start":
			has_start = true
	var story: ZoneStoryText = ZoneStoryText.for_zone(blueprint.zone_id)
	# The side dungeons start on their first battle: an invisible entrance node holds the party marker until the first fight is chosen.
	var entrance: DungeonMap.MapNode = null
	if not has_start:
		entrance = DungeonMap.MapNode.new()
		entrance.kind = K.START
		entrance.title = "Entrance"
		entrance.blurb = "The way in."
		entrance.hidden = true
		var first: DungeonCatalog.BlueprintNode = blueprint.nodes[0]
		entrance.position = Vector2(clampf(first.position.x - 0.1, 0.02, 0.98), clampf(first.position.y + 0.08, 0.02, 0.98))
		map.add_node(entrance)
	var battle_index: int = 0
	for node: DungeonCatalog.BlueprintNode in blueprint.nodes:
		var kind: DungeonMap.Kind = node_kind(node, content)
		var added: DungeonMap.MapNode = DungeonMap.MapNode.new()
		added.kind = kind
		added.number = node.number
		added.title = node.node_name
		added.position = node.position
		added.blurb = _blurb(blueprint, node, content)
		added.hidden = node.type == "start" and node.note == "hidden"  # Fable big pass Nov 23: a way in that is not drawn (the Shuffled Halls' two gates are the first choice)
		match kind:
			K.BATTLE, K.ELITE, K.BOSS:
				var foe_name: String = foe_name_of(blueprint, node)
				var fighter: MainDungeonDef.Foe = def.foe(foe_name)
				added.enemy_name = foe_name
				added.enemy_hp = fighter.hp
				added.ai_name = fighter.ai_name
				match kind:
					K.ELITE:
						added.difficulty = DungeonMap.Difficulty.ELITE
						added.card_choices = 3
					K.BOSS:
						added.difficulty = DungeonMap.Difficulty.BOSS
						added.card_choices = 3  # Overnight Oct 23, Part 4: side-dungeon bosses offer a pick too (their prize stays)
					_:
						added.difficulty = DungeonMap.Difficulty.NORMAL
				added.gold_reward = EncounterRewards.dungeon_fight_gold(added.difficulty)
				if added.card_choices == 0 and ProgressionModel.level_for(blueprint.id, 1) >= Economy.LATE_LEVEL:
					added.card_choices = 3  # Overnight Nov 7-8, Part 4: late fights (the castle, the Lab, the postgame) pay a card pick as well as more gold
				battle_index += 1
			K.EVENT, K.RESCUE:
				var event_data: Variant = (content.get("events", {}) as Dictionary).get(str(node.number))
				if event_data is Dictionary and (event_data as Dictionary).has("ref"):
					added.event_id = str((event_data as Dictionary)["ref"])
				else:
					added.event_id = event_id_of(blueprint, node.number)
				if kind == K.RESCUE:
					added.rescue_flag = "rescued"
			K.CHALLENGE:
				var challenge_data: Variant = (content.get("challenges", {}) as Dictionary).get(str(node.number))
				if challenge_data is Dictionary and (challenge_data as Dictionary).has("ref"):
					added.challenge_id = str((challenge_data as Dictionary)["ref"])
				else:
					added.challenge_id = event_id_of(blueprint, node.number)
			K.SHRINE:
				added.heal_amount = 999
			K.TREASURE:
				var loot: Variant = (content.get("loot", {}) as Dictionary).get(str(node.number))
				added.treasure = (loot as Dictionary).duplicate() if loot is Dictionary else {"gold": 60, "xp": 30}
		var key: String = str((content.get("story_keys", {}) as Dictionary).get(str(node.number), ""))
		if not key.is_empty():
			if story.lines.has("dungeon.%s.before" % key) or DungeonCatalog.has_text("dungeon.%s.before" % key):
				added.story_before = "dungeon.%s.before" % key
			if story.lines.has("dungeon.%s.after" % key) or DungeonCatalog.has_text("dungeon.%s.after" % key):
				added.story_after = "dungeon.%s.after" % key
		var scenes: Dictionary = (content.get("scenes", {}) as Dictionary).get(str(node.number), {}) as Dictionary
		added.section = str((content.get("sections", {}) as Dictionary).get(str(node.number), ""))
		added.scene = str(scenes.get("before", ""))
		added.after_scene = str(scenes.get("after", ""))
		var talks: Dictionary = (content.get("talks", {}) as Dictionary).get(str(node.number), {}) as Dictionary
		added.talk_before = str(talks.get("before", ""))
		added.talk_after = str(talks.get("after", ""))
		added = map.add_node(added)
		ids[node.number] = added.id
	if entrance != null:
		map.connect_nodes(entrance.id, int(ids[blueprint.nodes[0].number]))
	for node: DungeonCatalog.BlueprintNode in blueprint.nodes:
		var from_id: int = int(ids[node.number])
		for target: int in node.next:
			if ids.has(target):
				map.connect_nodes(from_id, int(ids[target]))
		if node.side and node.next.is_empty() and node.return_to > 0 and ids.has(node.return_to):
			map.node(from_id).return_to = int(ids[node.return_to])
	return map


static func _blurb(blueprint: DungeonCatalog.Blueprint, node: DungeonCatalog.BlueprintNode, content: Dictionary) -> String:
	var authored: String = str((content.get("blurbs", {}) as Dictionary).get(str(node.number), ""))
	if not authored.is_empty():
		return authored
	var foe: String = foe_name_of(blueprint, node)
	match node.type:
		"start":
			return "%s begins here." % blueprint.dungeon_name
		"battle":
			return "%s stands in the way." % foe
		"elite":
			return "A tougher fight: %s holds this place." % foe
		"boss":
			return "Boss: %s." % SpoilerFree.name(blueprint.boss)
		"treasure":
			return "A stash worth a look."
		"event":
			return "Something here is worth a closer look."
		"challenge":
			return "Your deck is put to the test."
		"heal":
			return "A quiet place to recover your strength."
		"rescue":
			return "Someone is being held here. %s." % node.note
	return ""
