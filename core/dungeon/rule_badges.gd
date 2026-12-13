class_name RuleBadges
extends RefCounted
## Playtest v0.4.0, Part F: every rule that bends a fight, as one list of badges with an icon and a tooltip - the zone's buff and debuff
## (`ZoneEffects`), the dungeon's own buffs and debuffs (`DungeonRules`), the boons earned in a run, the Capital's broken services
## (`CapitalDebuffs`) and a fight's one-sided encounter rules (`EncounterModifiers`). The node map, the dungeon entrance brief, the pre-fight
## brief and the battle HUD all draw the same badges (`RuleIconRow`). The enemy's intent is never part of this: only rules.

const SIDE_BOTH: String = "both"
const SIDE_PLAYER: String = "player"
const SIDE_ENEMY: String = "enemy"

## Icons by dungeon rule name (game-icons keys, see `CardIcons`), with a scroll as the fallback.
const DUNGEON_ICONS: Dictionary = {
	"Home Gym": "lorc/muscle-up", "Silvered": "delapouite/shinto-shrine-mirror", "Reflected Order": "delapouite/stamper", "Perfect Form": "delapouite/shinto-shrine-mirror", "Iron-less Prison": "lorc/manacles", "Experimental": "lorc/bubbling-flask", "Corrupted Food": "lorc/acid-blob",
	"Processing Time": "lorc/hourglass", "Red Tape Everywhere": "delapouite/crime-scene-tape", "Overgrowth": "lorc/sprout", "Wild Growth": "lorc/leaf-swirl", "Rot": "lorc/skull-crack",
	"Perfect Order": "delapouite/checklist", "Mirrors": "delapouite/shinto-shrine-mirror", "Thin Air": "lorc/feathered-wing",
	"Never Skip Leg Day": "delapouite/weight-lifting-up", "Fresh Fish": "delapouite/fish-monster", "Please Wait": "delapouite/alarm-clock",
	"Midnight Snack": "delapouite/trash-can", "Forgotten Harmony": "lorc/rainbow-star", "Old Kingdom": "delapouite/castle-ruins",
	"Bland Diet": "lorc/acid-blob", "Specimen Conditions": "lorc/bubbling-flask", "Enhanced Specimens": "lorc/bubbling-flask", "Real Food": "delapouite/fork-knife-spoon",
}
const ZONE_BUFF_ICON: String = "lorc/rainbow-star"
const ZONE_DEBUFF_ICON: String = "lorc/cursed-star"
const BOON_ICON: String = "lorc/gem-pendant"
const CURSE_ICON: String = "lorc/cursed-star"
const CAPITAL_ICON: String = "delapouite/broken-wall"
const DEFAULT_ICON: String = "lorc/scroll-unfurled"
## Overnight Oct 23: a boss's or elite's scripted mid-fight event (EncounterScripts) - amber, "what can happen".
const SCRIPTED_COLOR: Color = Color("ff9f43")


class Badge:
	extends RefCounted
	## "zone_buff", "zone_debuff", "dungeon", "boon", "curse", "capital", "encounter" or "ally" (a leader's help against Primm).
	var kind: String = "dungeon"
	var name: String = ""
	var text: String = ""
	var icon: String = "lorc/scroll-unfurled"
	var side: String = "both"
	## True for a rule that helps the player (green), false for one that hurts or binds (red); shared rules are gold.
	var good: bool = false
	## Overnight Nov 3-4, Part B7: the scripted triggers this badge stands for ("key|id"); a "Hidden trait ?" chip can stand for several.
	var refs: Array[String] = []
	var hidden: bool = false
	## Fable Nov 15 (Part 4): the modifiers this badge stands for, as `RuleAudit.signature` strings. `RuleAudit` checks that every
	## modifier a fight puts on a seat (beyond the player's own gear) is covered by a shown badge.
	var covers: Array[String] = []
	## Dec 13 (Part B): a colour of the badge's own (a Path trial wears its Path's colour); alpha 0 = the colour of its kind.
	var tint: Color = Color(0, 0, 0, 0)

	func is_good() -> bool:
		return good

	func color() -> Color:
		if tint.a > 0.0:
			return tint
		# Nov 25 night: a harmful rule on the player's side ("the first card you play each turn costs 1 more") is a bad rule: red, not green
		if kind == "zone_buff" or kind == "boon" or kind == "ally" or (kind == "encounter" and good):
			return Color("6fbf73")
		if kind == "zone_debuff" or kind == "capital" or kind == "curse" or kind == "encounter":
			return Color("e8625a")
		if kind == "scripted":
			return SCRIPTED_COLOR
		return Color("ffd166")

	func side_text() -> String:
		if kind == "scripted":
			return "Scripted event: it happens once, when its moment comes."
		match side:
			SIDE_PLAYER:
				return "Applies to you only."
			SIDE_ENEMY:
				return "Applies to the enemy only."
		return "Applies to you and to the enemy."

	func tooltip() -> String:
		if hidden:
			return text
		return "%s\n\n%s" % [text, side_text()]

	func line() -> String:
		return "%s: %s" % [name, text]


static func _badge(kind: String, name: String, text: String, icon: String, side: String, good: bool) -> Badge:
	var badge: Badge = Badge.new()
	badge.kind = kind
	badge.name = name
	badge.text = text
	badge.icon = icon
	badge.side = side
	badge.good = good
	return badge


## Fable Nov 15 (Part 4): notes the modifiers a badge stands for (null and empty lists are fine).
static func _cover(badge: Badge, modifiers: Variant) -> Badge:
	if modifiers is Array:
		for modifier: Variant in modifiers as Array:
			if modifier is Modifier:
				badge.covers.append(RuleAudit.signature(modifier as Modifier))
	return badge


## Fable Nov 15 (Part 4): a rule a fight applies in code rather than from the rule tables (a rift's empowering, the early-zone ease):
## an enemy-side badge, red when it hurts the player and green when it helps (`helps_player`).
static func special(name: String, text: String, icon: String, modifiers: Array[Modifier], helps_player: bool = false) -> Badge:
	return _cover(_badge("encounter", name, text, icon, SIDE_ENEMY, helps_player), modifiers)


## The zone's buff and debuff (both sides).
static func for_zone(zone_id: String) -> Array[Badge]:
	var result: Array[Badge] = []
	if zone_id.is_empty():
		return result
	var effect: ZoneEffects.Effect = ZoneEffects.for_zone(zone_id)
	if effect == null:
		return result
	var source: ModifierSource = effect.source()
	result.append(_cover(_badge("zone_buff", effect.buff_name(), "%s\n%s" % [effect.buff_mechanic(), effect.buff_flavor()], ZONE_BUFF_ICON, SIDE_BOTH, true), source.modifiers if source != null else null))
	result.append(_badge("zone_debuff", effect.debuff_name(), "%s\n%s" % [effect.debuff_mechanic(), effect.debuff_flavor()], ZONE_DEBUFF_ICON, SIDE_BOTH, false))
	return result


## The dungeon list's buffs and debuffs that apply at `node_number` (0 = all of them).
static func for_dungeon(key: String, node_number: int = 0) -> Array[Badge]:
	var result: Array[Badge] = []
	if key.is_empty():
		return result
	for rule: Dictionary in DungeonRules.rules(key):
		var nodes: Array = rule.get("nodes", []) as Array
		if node_number > 0 and not nodes.is_empty() and not nodes.has(node_number):
			continue
		var name: String = str(rule["name"])
		var scope: String = str(rule["scope"])
		var side: String = SIDE_PLAYER if scope == "player" else (SIDE_ENEMY if scope == "enemy" else SIDE_BOTH)
		var good: bool = side == SIDE_PLAYER and not bool(rule.get("harmful", false))
		var badge: Badge = _badge("dungeon", name, str(rule["text"]), str(DUNGEON_ICONS.get(name, DEFAULT_ICON)), side, good)
		if rule.get("modifiers") is Array:
			for modifier: Variant in rule["modifiers"] as Array:
				if modifier is Modifier:
					badge.covers.append(RuleAudit.signature(DungeonRules._delay_growth(modifier as Modifier, node_number)))
		result.append(badge)
	return result


## The boons and curses earned in a run (on the player only).
static func for_boons(sources: Array[ModifierSource]) -> Array[Badge]:
	var result: Array[Badge] = []
	for source: ModifierSource in sources:
		if source.source_kind != ModifierSource.SourceKind.BOON:
			continue
		# Fixes Oct 27, Part 4: the real effect from the boon's numbers (BoonText); a curse is a red badge
		var curse: bool = BoonText.is_curse(source)
		# Fable Nov 21 castle: a leader won over in the castle counts as an ally (the run-effects line says "2 allies")
		var kind: String = "ally" if CastleAllies.is_marker(source) else ("curse" if curse else "boon")
		result.append(_cover(_badge(kind, source.source_name, BoonText.describe(source), CURSE_ICON if curse else BOON_ICON, SIDE_PLAYER, not curse), source.modifiers))
	return result


## The Capital's broken services that are active (each hurts the player in a duel).
static func for_capital(flags: Dictionary) -> Array[Badge]:
	var result: Array[Badge] = []
	for debuff: CapitalDebuffs.Debuff in CapitalDebuffs.active(flags):
		var badge: Badge = _cover(_badge("capital", debuff.name_text(), debuff.mechanic_text(), CAPITAL_ICON, SIDE_PLAYER, false), debuff.player_modifiers)
		result.append(_cover(badge, debuff.enemy_modifiers))
	return result


## A fight's one-sided encounter rules (red for the enemy's, green for the player's); rules split over several modifiers share a badge.
static func for_encounter(rules: Array[EncounterModifiers.Rule]) -> Array[Badge]:
	var result: Array[Badge] = []
	var seen: Dictionary = {}
	for rule: EncounterModifiers.Rule in rules:
		if seen.has(rule.name):
			# Nov 3-4, Part B7: one "Hidden trait ?" chip stands for every unseen trigger of the fight
			if rule.hidden:
				for badge: Badge in result:
					if badge.hidden and not rule.trigger_ref.is_empty():
						badge.refs.append(rule.trigger_ref)
			else:
				for badge: Badge in result:
					if badge.name == rule.name and not badge.hidden:
						_cover(badge, rule.modifiers)
			continue
		seen[rule.name] = true
		var side: String = SIDE_ENEMY if rule.is_enemy_side() else SIDE_PLAYER
		if rule.scripted:
			var badge: Badge = _badge("scripted", rule.name, rule.text, rule.icon, SIDE_ENEMY, false)
			badge.hidden = rule.hidden
			badge.covers.append(RuleAudit.SCRIPT_CARRIER)
			if not rule.trigger_ref.is_empty():
				badge.refs.append(rule.trigger_ref)
			result.append(badge)
			continue
		result.append(_cover(_badge("encounter", rule.name, rule.text, rule.icon, side, side == SIDE_PLAYER and not rule.harmful), rule.modifiers))
	return result


## Nov 3-4, Part B7: `badges` after the trigger `ref` fired for the first time: the hidden chip lets go of it (and goes when it stood for
## nothing else) and the trigger's own badge takes its place.
static func reveal(badges: Array[Badge], ref: String, trigger: EncounterScripts.Trigger) -> Array[Badge]:
	var result: Array[Badge] = []
	var placed: bool = false
	for badge: Badge in badges:
		if badge.hidden and badge.refs.has(ref):
			var real: Badge = _badge("scripted", trigger.name, trigger.text, trigger.icon, SIDE_ENEMY, false)
			real.refs.append(ref)
			result.append(real)
			placed = true
			badge.refs.erase(ref)
			if not badge.refs.is_empty():
				result.append(badge)
			continue
		result.append(badge)
	if not placed:
		return badges
	return result


## Fable Nov 15 (Part 4): the badges that belong to this one fight (its encounter rules, scripted events, a rift's empowering), as
## opposed to the standing rules of the zone, the run and the Capital, and Caught Unprepared (true of every gatekeeper and main-dungeon
## fight until the first zone is freed).
static func fight_specific(badges: Array[Badge]) -> Array[Badge]:
	var result: Array[Badge] = []
	for badge: Badge in badges:
		if (badge.kind == "encounter" or badge.kind == "scripted") and not ZoneOrderEase.is_ease_badge(badge.name):
			result.append(badge)
	return result


## Everything that applies in a dungeon run at `node_number`: zone, dungeon rules, boons (encounter rules are per fight, added by the caller).
static func for_run(zone_id: String, dungeon_key: String, sources: Array[ModifierSource], node_number: int = 0) -> Array[Badge]:
	var result: Array[Badge] = []
	result.append_array(for_zone(zone_id))
	result.append_array(for_dungeon(dungeon_key, node_number))
	result.append_array(for_boons(sources))
	return result


## One line per badge, for the dungeon brief and the log.
static func lines(badges: Array[Badge]) -> Array[String]:
	var result: Array[String] = []
	for badge: Badge in badges:
		result.append(badge.line())
	return result


static func names(badges: Array[Badge]) -> String:
	var parts: PackedStringArray = []
	for badge: Badge in badges:
		parts.append(badge.name)
	return ", ".join(parts)
