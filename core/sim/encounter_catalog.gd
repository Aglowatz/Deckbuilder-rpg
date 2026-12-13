class_name EncounterCatalog
extends RefCounted
## Rebalance Part B: every fight in the game as `EncounterSpec`s, read from the game's own definitions (the tutorial map, the
## corrupted NPCs and town bosses, the zones' roamers and gate fights, every dungeon node including Primm's three phases, the
## arena battles). The balance simulation plays this list; nothing here is a copy of a number that lives elsewhere.

const ZONE_ROAMERS: Dictionary = {
	"beefcake": ["brute", "golem"],
	"necrocrat": ["manager", "intern"],
	"gourmand": ["loaf", "jelly", "casserole"],
	"refusemancer": ["golem", "scarecrow"],
	"final": ["officer", "inspector", "wretch", "spotless"],
}
const ZONE_ELITES: Array[String] = ["casserole", "spotless"]


static func all(content: ContentSet) -> Array[EncounterSpec]:
	var result: Array[EncounterSpec] = []
	result.append_array(tutorial())
	result.append_array(town(content))
	result.append_array(zones())
	result.append_array(freed_zones())
	result.append_array(dungeons())
	result.append_array(arena())
	return result


static func find(content: ContentSet, id: String) -> EncounterSpec:
	for spec: EncounterSpec in all(content):
		if spec.id == id:
			return spec
	return null


## The specs whose id or group contains `filter` (empty = all).
## Fix pass Nov 7 (Part 5, C8 tool note): `filter` may name several keys, comma-separated ("D-HOG:2,D-ROT:2,town:npc").
static func filtered(content: ContentSet, filter: String) -> Array[EncounterSpec]:
	var result: Array[EncounterSpec] = []
	var keys: PackedStringArray = filter.split(",", false)
	for spec: EncounterSpec in all(content):
		if filter.is_empty():
			result.append(spec)
			continue
		for key: String in keys:
			var k: String = key.strip_edges()
			if spec.id.contains(k) or spec.group.contains(k) or spec.sequence == k:
				result.append(spec)
				break
	return result


# ---- The tutorial ------------------------------------------------------------------------------------------------------------


static func tutorial() -> Array[EncounterSpec]:
	var result: Array[EncounterSpec] = []
	var map: DungeonMap = TrialOfTheHollow.build_map()
	for node: DungeonMap.MapNode in map.nodes:
		if not DungeonMap.is_battle_kind(node.kind):
			continue
		var spec: EncounterSpec = EncounterSpec.new()
		spec.id = "tutorial:%d" % node.number
		spec.title = "%s (%s)" % [node.title, node.enemy_name]
		spec.group = "tutorial"
		spec.kind = EncounterSpec.Kind.TUTORIAL
		spec.expected_level = ProgressionModel.level_for("tutorial")
		spec.enemy_name = node.enemy_name
		spec.enemy_hp = node.enemy_hp
		spec.enemy_ai_name = node.ai_name
		spec.enemy_recipe = TrialOfTheHollow.enemy_recipe(node.enemy_name)
		spec.first_player = 0 if node.tutorial else -1
		spec.scripted_hand = node.tutorial
		spec.sequence = "tutorial"
		_attach_rules(spec, node.enemy_name)
		result.append(spec)
	return result


# ---- Town: the corrupted NPCs and the three scripted bosses ----------------------------------------------------------------------


static func town(content: ContentSet) -> Array[EncounterSpec]:
	var result: Array[EncounterSpec] = []
	# Playtest v0.4.0 Part D: the three Crosspath outskirts roamers, fought by a level-1 starter straight out of the cave.
	for roamer_id: String in TownEnemies.IDS:
		var roamer: ZoneEnemyInfo = TownEnemies.info(roamer_id)
		var roamer_spec: EncounterSpec = EncounterSpec.new()
		roamer_spec.id = "town:roamer:%s" % roamer_id
		roamer_spec.title = roamer.display_name
		roamer_spec.group = "town:roamer"
		roamer_spec.kind = EncounterSpec.Kind.NORMAL
		roamer_spec.expected_level = ProgressionModel.level_for("town:roamer")
		roamer_spec.enemy_name = roamer.display_name
		roamer_spec.enemy_hp = roamer.hp
		roamer_spec.enemy_ai_name = roamer.ai_name
		roamer_spec.enemy_recipe = roamer.recipe
		roamer_spec.notes = "outskirts roamer: a level-1 starter should win 85%+"
		_attach_rules(roamer_spec, EncounterModifiers.zone_key(TownEnemies.ZONE_KEY, roamer_id))
		result.append(roamer_spec)
	# Oct 20, Part 4: Maren's ghost errand, the store room beside Tilly Tonic's shop (aim: ~90% for every Path in 5-8 turns).
	var ghosts: EncounterSpec = EncounterSpec.new()
	ghosts.id = "town:storeroom"
	ghosts.title = StoreroomGhosts.ENEMY_NAME
	ghosts.group = "town:storeroom"
	ghosts.kind = EncounterSpec.Kind.NORMAL
	ghosts.expected_level = ProgressionModel.level_for("town:storeroom")
	ghosts.enemy_name = StoreroomGhosts.ENEMY_NAME
	ghosts.enemy_hp = StoreroomGhosts.HP
	ghosts.enemy_ai_name = StoreroomGhosts.AI_NAME
	ghosts.enemy_recipe = StoreroomGhosts.recipe()
	ghosts.notes = "the first scripted fight: every Path ~90%, 5-8 turns"
	_attach_rules(ghosts, StoreroomGhosts.RULES_KEY)
	result.append(ghosts)
	for npc_id: String in CorruptedNpcs.IDS:
		var spec: EncounterSpec = EncounterSpec.new()
		spec.id = "town:npc:%s" % npc_id
		spec.title = CorruptedNpcs.display_name(npc_id)
		spec.group = "town"
		spec.kind = EncounterSpec.Kind.ELITE
		spec.expected_level = ProgressionModel.level_for("town:npc")
		spec.enemy_name = CorruptedNpcs.display_name(npc_id)
		spec.enemy_hp = int(CorruptedNpcs.HP_BY_ID.get(npc_id, CorruptedNpcs.STARTING_HP))  # Overnight Oct 18: was STARTING_HP for all four (the game uses HP_BY_ID)
		spec.enemy_ai_name = str(CorruptedNpcs.AI_NAMES.get(npc_id, "Balanced"))
		spec.enemy_recipe = CorruptedNpcs.recipe(npc_id)
		_attach_rules(spec, spec.id)
		result.append(spec)
	var graveyard: EncounterSpec = EncounterSpec.new()
	graveyard.id = "town:graveyard"
	graveyard.title = GraveyardBoss.DISPLAY_NAME
	graveyard.group = "town"
	graveyard.kind = EncounterSpec.Kind.BOSS
	graveyard.expected_level = ProgressionModel.level_for("town:graveyard")
	graveyard.enemy_name = GraveyardBoss.DISPLAY_NAME
	graveyard.enemy_hp = GraveyardBoss.STARTING_HP
	graveyard.enemy_ai_name = GraveyardBoss.AI_NAME
	graveyard.enemy_builder = GraveyardBoss.enemy_setup
	graveyard.notes = "scripted escalating summons"
	result.append(graveyard)
	var ninja: EncounterSpec = EncounterSpec.new()
	ninja.id = "town:ninja"
	ninja.title = NinjaBoss.DISPLAY_NAME
	ninja.group = "town"
	ninja.kind = EncounterSpec.Kind.BOSS
	ninja.expected_level = ProgressionModel.level_for("town:ninja")
	ninja.enemy_name = NinjaBoss.DISPLAY_NAME
	ninja.enemy_hp = NinjaBoss.STARTING_HP
	ninja.enemy_ai_name = NinjaBoss.AI_NAME
	ninja.enemy_builder = NinjaBoss.enemy_setup
	_attach_rules(ninja, NinjaBoss.RULES_KEY)  # Daytime Oct 19: Shiro's rules were never read (his stat rules "did not move" him)
	result.append(ninja)
	result.append(vault_trial(VaultTrials.PATHS[0]))  # Dec 13: the Warden is four Path trials; the town group keeps one (`vault_trials()` has all four)
	# Overnight Oct 19-20, Part 6: the Old Well secret quest's duel (its own group, so the town group keeps its seven fights).
	var echo: EncounterSpec = EncounterSpec.new()
	echo.id = OldWellQuest.SIM_ID
	echo.title = OldWellQuest.DISPLAY_NAME
	echo.group = OldWellQuest.SIM_GROUP
	echo.kind = EncounterSpec.Kind.BOSS
	echo.expected_level = ProgressionModel.level_for(OldWellQuest.SIM_ID, OldWellQuest.EXPECTED_LEVEL)
	echo.enemy_name = OldWellQuest.DISPLAY_NAME
	echo.enemy_hp = OldWellQuest.STARTING_HP
	echo.enemy_ai_name = OldWellQuest.AI_NAME
	echo.enemy_builder = OldWellQuest.enemy_setup
	_attach_rules(echo, OldWellQuest.RULES_KEY)
	echo.notes = "secret quest boss: heals 2 a turn, starts with one of each Path's resource"
	result.append(echo)
	# Oct 21: Vivienne Quota's rematch in the Capital's Transit Yards (the other lieutenant fights are dungeon nodes, found by dungeons()).
	var quota: EncounterSpec = EncounterSpec.new()
	quota.id = Lieutenants.YARDS_RULES_KEY
	quota.title = Lieutenants.foe_name(Lieutenants.QUOTA)
	quota.group = Lieutenants.YARDS_SIM_GROUP
	quota.kind = EncounterSpec.Kind.ELITE
	quota.expected_level = ProgressionModel.level_for(Lieutenants.YARDS_RULES_KEY, Lieutenants.YARDS_EXPECTED_LEVEL)
	quota.enemy_name = quota.title
	quota.enemy_hp = Lieutenants.YARDS_HP
	quota.enemy_ai_name = Lieutenants.YARDS_AI
	quota.enemy_builder = Lieutenants.yards_setup
	_attach_rules(quota, Lieutenants.YARDS_RULES_KEY)
	quota.notes = "lieutenant rematch in the Capital (no broken-service debuffs: the Gainlands are free by then)"
	result.append(quota)
	return result


# ---- The zones' roamers and gate fights ---------------------------------------------------------------------------------------


static func zones() -> Array[EncounterSpec]:
	var result: Array[EncounterSpec] = []
	for zone_id: String in ProgressionModel.ZONE_ORDER:
		for enemy_id: String in ZONE_ROAMERS.get(zone_id, []) as Array:
			var info: ZoneEnemyInfo = ZoneEnemies.info(zone_id, enemy_id)
			if info.kind != ZoneEnemyInfo.Kind.BATTLE:
				continue
			var spec: EncounterSpec = EncounterSpec.new()
			spec.id = "zone:%s:%s" % [zone_id, enemy_id]
			spec.title = info.display_name
			spec.group = "zone:%s" % zone_id
			spec.kind = EncounterSpec.Kind.ELITE if ZONE_ELITES.has(enemy_id) else EncounterSpec.Kind.NORMAL
			spec.expected_level = ProgressionModel.level_for("zone:%s" % zone_id)
			spec.zone_id = zone_id
			spec.enemy_name = info.display_name
			spec.enemy_hp = info.hp
			spec.enemy_ai_name = info.ai_name
			spec.enemy_recipe = info.recipe
			if not ZONE_ELITES.has(enemy_id):
				spec.sequence = "zone:%s" % zone_id
			_attach_rules(spec, EncounterModifiers.zone_key(zone_id, enemy_id))
			result.append(spec)
	return result


## Overnight Oct 23, Part 2: the freed zones' roamers as two-Path sparring partners (ZoneEnemies.freed_recipe), met after the zone's
## dungeon - measured two levels above it.
const FREED_LEVEL_FROM: Dictionary = {"beefcake": "D-HOG", "necrocrat": "D-HFA", "gourmand": "D-TTK", "refusemancer": "D-ROT"}


static func freed_zones() -> Array[EncounterSpec]:
	var result: Array[EncounterSpec] = []
	for zone_id: String in ProgressionModel.ZONE_ORDER:
		for enemy_id: String in ZONE_ROAMERS.get(zone_id, []) as Array:
			var recipe: Dictionary = ZoneEnemies.freed_recipe(zone_id, enemy_id)
			if recipe.is_empty():
				continue
			var info: ZoneEnemyInfo = ZoneEnemies.info(zone_id, enemy_id)
			var spec: EncounterSpec = EncounterSpec.new()
			spec.id = "freed:%s:%s" % [zone_id, enemy_id]
			spec.title = "%s (freed zone, two Paths)" % info.display_name
			spec.group = "freed:%s" % zone_id
			spec.kind = EncounterSpec.Kind.NORMAL
			spec.expected_level = ProgressionModel.level_for(str(FREED_LEVEL_FROM.get(zone_id, "")), 10) + 2
			spec.enemy_name = info.display_name
			spec.enemy_hp = info.hp + ZoneEnemies.FREED_HP_BONUS
			spec.enemy_ai_name = info.ai_name
			spec.enemy_recipe = recipe
			_attach_rules(spec, EncounterModifiers.zone_key(zone_id, enemy_id))
			result.append(spec)
	return result


# ---- Every dungeon node (main, side, postgame), Primm as three phases ---------------------------------------------------------


static func dungeons() -> Array[EncounterSpec]:
	var result: Array[EncounterSpec] = []
	for blueprint: DungeonCatalog.Blueprint in DungeonCatalog.all():
		if blueprint.id == DungeonCatalog.TUTORIAL_ID:
			continue
		var key: String = blueprint.id if (blueprint.is_side() or blueprint.is_postgame()) else blueprint.zone_id
		if not MainDungeons.has_def(key):
			continue
		var def: MainDungeonDef = MainDungeons.def(key)
		var map: DungeonMap = MainDungeons.build_map(key)
		if def == null or map == null:
			continue
		var base_level: int = ProgressionModel.level_for(blueprint.id, ProgressionModel.level_for("zone:%s" % blueprint.zone_id, 10) + 2)
		var group: String = ("postgame:%s" if blueprint.is_postgame() else ("side:%s" if blueprint.is_side() else "dungeon:%s")) % blueprint.id
		for node: DungeonMap.MapNode in map.nodes:
			if not DungeonMap.is_battle_kind(node.kind):
				continue
			if node.enemy_name == PrimmBoss.BOSS_FOE:
				result.append_array(_primm(blueprint, key, node, base_level))
				continue
			var fighter: MainDungeonDef.Foe = def.foe(node.enemy_name)
			if fighter == null:
				continue
			var spec: EncounterSpec = EncounterSpec.new()
			spec.id = "%s:%d" % [blueprint.id, node.number]
			spec.title = "%s - %s" % [node.title, node.enemy_name]
			spec.group = group
			spec.kind = _kind_of(node.kind)
			spec.expected_level = base_level + (ProgressionModel.BOSS_STEP if spec.kind == EncounterSpec.Kind.BOSS else (ProgressionModel.ELITE_STEP if spec.kind == EncounterSpec.Kind.ELITE else 0))
			spec.zone_id = blueprint.zone_id if ZoneEffects.has_effect(blueprint.zone_id) else ""
			spec.dungeon_key = key
			spec.node_number = node.number
			var foe_rules: ModifierSource = DungeonRules.enemy_source(key, node.number)
			if foe_rules != null:
				spec.enemy_sources.append(foe_rules)
			spec.enemy_name = node.enemy_name
			spec.enemy_hp = fighter.hp
			spec.enemy_ai_name = fighter.ai_name
			spec.enemy_recipe = fighter.recipe
			if blueprint.is_side():
				spec.sequence = "side:%s" % blueprint.id
			# Overnight Nov 4-5, Part 5: The Shattered Gallery is one long HP pool; its boss plays the player's own deck with more HP
			if blueprint.id == ShatteredGallery.DUNGEON_ID:
				spec.sequence = "postgame:%s" % blueprint.id
				if node.enemy_name == ShatteredGallery.BOSS_NAME:
					spec.mirror_player_deck = true
					spec.enemy_hp = ProgressionTable.row(spec.expected_level).max_hp + ShatteredGallery.PERFECT_COPY_HP_BONUS
			_attach_rules(spec, node.enemy_name)
			result.append(spec)
			# Oct 21: Siphon is also measured with Elowen (T-24) on your field, as after the optional Cell 4 rescue.
			if blueprint.id == PathologyLab.DUNGEON_ID and spec.kind == EncounterSpec.Kind.BOSS:
				result.append(_with_ally(spec, ProtocolJam.ALLY_TOKEN_ID, "elowen"))
	return result


## A copy of a boss spec with an ally token on the player's field from the start (id and title get the suffix).
static func _with_ally(base: EncounterSpec, token_id: String, suffix: String) -> EncounterSpec:
	var spec: EncounterSpec = EncounterSpec.new()
	spec.id = "%s:%s" % [base.id, suffix]
	spec.title = "%s (with %s)" % [base.title, suffix.capitalize()]
	spec.group = base.group
	spec.kind = base.kind
	spec.expected_level = base.expected_level
	spec.zone_id = base.zone_id
	spec.dungeon_key = base.dungeon_key
	spec.node_number = base.node_number
	spec.enemy_name = base.enemy_name
	spec.enemy_hp = base.enemy_hp
	spec.enemy_ai_name = base.enemy_ai_name
	spec.enemy_recipe = base.enemy_recipe
	spec.enemy_sources = base.enemy_sources.duplicate()
	spec.player_sources = base.player_sources.duplicate()
	spec.sequence = base.sequence
	spec.ally_token_ids.append(token_id)
	return spec


static func _primm(blueprint: DungeonCatalog.Blueprint, key: String, node: DungeonMap.MapNode, base_level: int) -> Array[EncounterSpec]:
	var result: Array[EncounterSpec] = []
	for index: int in range(PrimmBoss.PHASES):
		var phase: PrimmBoss.Phase = PrimmBoss.phase(index)
		var spec: EncounterSpec = EncounterSpec.new()
		spec.id = "%s:%d:phase%d" % [blueprint.id, node.number, index + 1]
		spec.title = "Primm - phase %d (%s)" % [index + 1, phase.key]
		spec.group = "dungeon:%s" % blueprint.id
		spec.kind = EncounterSpec.Kind.BOSS
		spec.expected_level = base_level + ProgressionModel.PRIMM_STEP
		spec.dungeon_key = key
		spec.node_number = node.number
		spec.enemy_name = "Primm (%s)" % phase.key
		spec.enemy_hp = PrimmBoss.hp_for(index, primm_allies.size())
		spec.enemy_ai_name = phase.ai_name
		spec.enemy_recipe = phase.recipe
		spec.mirror_player_deck = phase.mirror
		if not phase.enemy_modifiers.is_empty():
			spec.enemy_sources.append(CardBuilder.modifier_source("Primm: %s" % phase.key, ModifierSource.SourceKind.ZONE, phase.enemy_modifiers))
		var rules: ModifierSource = PrimmBoss.player_rules(index)
		if rules != null:
			spec.player_sources.append(rules)
		_attach_rules(spec, PrimmBoss.rules_key(index))
		# Fable Nov 21 castle: the leaders won over in the castle's ally rooms help in every phase (`CastleAllies`). `primm_allies` says
		# which of them this catalogue assumes (all four by default; the castle sims set it to measure 0 to 4).
		var plan: ModifierSource = PrimmBoss.plan_source(primm_allies)
		if plan != null:
			spec.enemy_sources.append(plan)
		var help: ModifierSource = CastleAllies.help_source(primm_allies)
		if help != null:
			spec.player_sources.append(help)
		spec.sequence = "boss:primm"
		result.append(spec)
	return result


static func _kind_of(kind: DungeonMap.Kind) -> EncounterSpec.Kind:
	match kind:
		DungeonMap.Kind.ELITE:
			return EncounterSpec.Kind.ELITE
		DungeonMap.Kind.BOSS:
			return EncounterSpec.Kind.BOSS
	return EncounterSpec.Kind.NORMAL


## Fable Nov 21 castle: the leaders the simulated hero has won over before Primm (zone ids; see `CastleAllies.ZONES`).
static var primm_allies: Array[String] = ["beefcake", "gourmand", "necrocrat", "refusemancer"]


# ---- The arena's battles (puzzles are hand-made boards, not balance) ----------------------------------------------------------


const ARENA_SIM_FALLBACK_LEVEL: int = 25


static func arena() -> Array[EncounterSpec]:
	var result: Array[EncounterSpec] = []
	for encounter: ArenaEncounter in ArenaDefs.all():
		if encounter.is_puzzle():
			continue
		var spec: EncounterSpec = EncounterSpec.new()
		spec.id = "arena:%s" % encounter.id
		spec.title = "Arena tier %d - %s" % [encounter.tier, encounter.enemy_name]
		spec.group = "arena"
		spec.kind = EncounterSpec.Kind.BOSS if encounter.tier >= 3 else (EncounterSpec.Kind.ELITE if encounter.tier == 2 else EncounterSpec.Kind.NORMAL)
		# Fable Nov 21 review: Diamond Sand (tier 4, added Nov 19) has no level in ProgressionModel.LEVELS, so the sim played it at
		# level 1. The table also sets the game's prize multiplier (ArenaScenario.prize_factor), so the tier's level is assumed here,
		# for the sim only: the Lab's level, the postgame.
		spec.expected_level = ProgressionModel.level_for("arena:%d" % encounter.tier, ARENA_SIM_FALLBACK_LEVEL)
		spec.enemy_name = encounter.enemy_name
		spec.enemy_hp = encounter.enemy_hp
		spec.enemy_ai_name = encounter.enemy_ai
		spec.enemy_recipe = encounter.enemy_recipe
		spec.player_recipe = encounter.player_recipe
		spec.player_hp = encounter.player_hp
		spec.first_player = encounter.first_player if encounter.is_puzzle() else -1
		if not encounter.player_rules.is_empty():
			spec.player_sources.append(CardBuilder.modifier_source("Arena rules", ModifierSource.SourceKind.DUNGEON, encounter.player_rules.duplicate()))
		_attach_rules(spec, spec.id)
		result.append(spec)
	return result


## The one-sided encounter rules of `key` (data/encounters/modifiers.json) on the spec's seats - the same data the game applies.
static func _attach_rules(spec: EncounterSpec, key: String) -> void:
	var enemy_side: ModifierSource = EncounterModifiers.enemy_source(key)
	if enemy_side != null:
		spec.enemy_sources.append(enemy_side)
	var player_side: ModifierSource = EncounterModifiers.player_source(key)
	if player_side != null:
		spec.player_sources.append(player_side)

## Dec 13 (Part B): one of the Warden's four Path trials (only cards of the trial's Path may be played, by either seat). The first
## trial of the door's order keeps the old id "town:vault", so the town group and the older tools still find it.
static func vault_trial(path: Affinity.Type) -> EncounterSpec:
	var vault: EncounterSpec = EncounterSpec.new()
	vault.id = "town:vault" if path == VaultTrials.PATHS[0] else VaultTrials.rules_key(path)
	vault.title = "%s (%s)" % [VaultGuardian.DISPLAY_NAME, VaultTrials.trial_name(path)]
	vault.group = "town"
	vault.kind = EncounterSpec.Kind.BOSS
	vault.expected_level = ProgressionModel.level_for("town:vault")
	vault.enemy_name = VaultGuardian.DISPLAY_NAME
	vault.enemy_hp = VaultTrials.hp(path)
	vault.enemy_ai_name = VaultGuardian.AI_NAME
	vault.enemy_builder = VaultTrials.enemy_setup.bind(path)
	vault.player_sources = [VaultTrials.path_source(path)] as Array[ModifierSource]
	vault.notes = "a Path trial: only %s cards may be played; the seal sends a guardian each turn" % Affinity.display_name(path)
	return vault


static func vault_trials() -> Array[EncounterSpec]:
	var result: Array[EncounterSpec] = []
	for path: Affinity.Type in VaultTrials.PATHS:
		result.append(vault_trial(path))
	return result
