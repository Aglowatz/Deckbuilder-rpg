class_name ZoneOrderEase
extends RefCounted
## Caught Unprepared (Dec 8, Part A; the numbers are those of Overnight Nov 4-5 and Nov 7-8, kept by the owner's rule). The story has no
## intended order of zones: every player starts with the zone of their choice. Until the player frees their FIRST zone, Primm's people are
## not ready to be attacked (they are caught off guard), so every zone's gatekeeper fight and main-dungeon fights are eased: less HP for the foe and, in three zones, less
## attack on its units. The ease differs by zone (the Gainlands least, the Verdant Dump most) because the zones' foes differ in strength;
## that is what makes the first zone a natural difficulty curve whichever one it is. Once any zone is freed Primm is on alert and nothing
## is eased again. Foes keep their decks and rules. Pure rules.
## Dec 9 night (Part A1, the owner's decision): a zone's ROAMING enemies are eased the same way again, until the first zone is freed (the
## Dump's and the Buffet's beat a level-6 deck a third of the time at full strength). Side dungeons are never eased.
## Dec 9 night (Part A3): the Test Kitchen (the Buffet's main dungeon) keeps -1 attack on its units until TWO zones are freed, under its
## own badge (KITCHEN_*): as a second zone it read 38% cleared in one go at full strength, 72% with the -1.

## Zone -> its ease step (0-3): how much its foes are eased while the player is Caught-Unprepared-eligible (the index into the tables below).
const EASE_STEP: Dictionary = {"beefcake": 0, "necrocrat": 1, "gourmand": 2, "refusemancer": 3}
## HP factor by ease step (0, 1, 2, 3).
## Overnight Nov 7-8, Part 4 (approved): the Gourmand's Buffet (step 2) eased to about 0.8 with the first-zone factor (was 0.72), and a floor
## (HP_FLOOR) so no boss evaporates (the Dump was 0.36); the attack ease carries more of the load instead (ATTACK_EASE_BY_STEP).
const EARLY_HP_FACTOR: Array[float] = [1.0, 0.95, 0.94, 0.76]
const HP_FLOOR: float = 0.65
## The factor every zone gets while no zone is freed yet.
const FIRST_ZONE_FACTOR: float = 0.85


## True while the ease applies to the zone's gatekeeper and main dungeon: a Path zone, and no zone freed yet.
static func applies(zone_id: String, zones_freed: int) -> bool:
	return EASE_STEP.has(zone_id) and zones_freed <= 0


## The zone's ease step (0 for anything that is not a Path zone).
static func ease_step(zone_id: String) -> int:
	return int(EASE_STEP.get(zone_id, 0))


## The HP factor for the zone's gatekeeper and main-dungeon foes right now (1.0 = full strength: any zone freed, or not a Path zone).
static func hp_factor(zone_id: String, zones_freed: int, zone_freed: bool = false) -> float:
	if zone_freed or not applies(zone_id, zones_freed):
		return 1.0
	var factor: float = EARLY_HP_FACTOR[clampi(ease_step(zone_id), 0, EARLY_HP_FACTOR.size() - 1)] * FIRST_ZONE_FACTOR
	return maxf(HP_FLOOR, factor)


## Overnight Nov 7-8, Part 4 (approved): the attack ease by ease step - none in the Gainlands, -1 in the D.N.A. and the Buffet, -2 in the
## Dump (HP alone left their bosses winning half the time against a starter deck).
const ATTACK_EASE_BY_STEP: Array[int] = [0, -1, -1, -2]


## The attack ease for the zone right now (0 = none).
static func attack_ease(zone_id: String, zones_freed: int, zone_freed: bool = false) -> int:
	if zone_freed or not applies(zone_id, zones_freed):
		return 0
	return ATTACK_EASE_BY_STEP[clampi(ease_step(zone_id), 0, ATTACK_EASE_BY_STEP.size() - 1)]


const LABEL: String = "Zone order ease"


## Eases an enemy seat (a gatekeeper, a roaming enemy or a main-dungeon foe; the callers never pass a side-dungeon foe): HP times hp_factor
## and the zone's attack ease on its units. Nothing once a zone is freed.
static func ease_seat(setup: PlayerSetup, zone_id: String, zones_freed: int, zone_freed: bool = false) -> void:
	apply(setup, hp_factor(zone_id, zones_freed, zone_freed))
	var attack: int = attack_ease(zone_id, zones_freed, zone_freed)
	if setup != null and attack != 0:
		var ease: Modifier = CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, attack, Modifier.ANY_COLOR, 0)
		ease.label = LABEL  # A5: `GameState.create_stated_token` finds the ease by this label
		setup.modifiers.add_source(CardBuilder.modifier_source(LABEL, ModifierSource.SourceKind.ZONE, [ease] as Array[Modifier]))


## Eases an enemy seat in place: its starting and max HP times `factor` (at least 4).
static func apply(setup: PlayerSetup, factor: float) -> void:
	if setup == null or is_equal_approx(factor, 1.0):
		return
	setup.starting_hp = maxi(4, roundi(float(setup.starting_hp) * factor))
	if setup.profile != null:
		setup.profile.max_hp = maxi(setup.starting_hp, roundi(float(setup.profile.max_hp) * factor))


## Fable Nov 15 (Part 4): the ease is a rule of the fight like any other, so it is shown (it was applied silently: foes with red attack
## numbers and nothing to say why). Null when the fight is not eased. A rule on the enemy's side that helps the player (green).
## Dec 8 (Part A): the owner's text, one thing per line; a line that does not apply is left out (no attack part in the Gainlands).
## Dec 9 (Part A): the first line is "The enemies are caught off guard." (they were not expecting anything at all; the earlier first line implied an order of zones).
const BADGE_NAME: String = "Caught Unprepared"
const BADGE_ICON: String = "delapouite/temporary-shield"
const BADGE_INTRO: String = "The enemies are caught off guard."
const BADGE_ENDS: String = "Lasts until you free your first zone; then Primm is on alert."


static func badge(zone_id: String, zones_freed: int, zone_freed: bool = false) -> RuleBadges.Badge:
	var factor: float = hp_factor(zone_id, zones_freed, zone_freed)
	var attack: int = attack_ease(zone_id, zones_freed, zone_freed)
	if is_equal_approx(factor, 1.0) and attack == 0:
		return null
	var covered: Array[Modifier] = []
	if attack != 0:
		covered.append(CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, attack, Modifier.ANY_COLOR, 0))
	return RuleBadges.special(BADGE_NAME, badge_text(factor, attack), BADGE_ICON, covered, true)


## "The enemies are caught off guard. / Enemy HP: about 20% lower. Enemy units: -1 attack. / Lasts until ..."
static func badge_text(factor: float, attack: int) -> String:
	var numbers: PackedStringArray = []
	if factor < 1.0:
		numbers.append("Enemy HP: about %d%% lower." % roundi((1.0 - factor) * 100.0))
	if attack != 0:
		numbers.append("Enemy units: %d attack." % attack)
	var lines: PackedStringArray = [BADGE_INTRO]
	if not numbers.is_empty():
		lines.append(" ".join(numbers))
	lines.append(BADGE_ENDS)
	return "\n".join(lines)



# ---- Dec 9 night (Part A3): the Test Kitchen until two zones are freed --------------------------------------------------------------

const KITCHEN_ZONE: String = "gourmand"
const KITCHEN_ATTACK: int = -1
## The ease ends when this many zones are free.
const KITCHEN_UNTIL_FREED: int = 2
const KITCHEN_BADGE_NAME: String = "Half-Built Arsenal"
const KITCHEN_BADGE_ICON: String = "delapouite/temporary-shield"
const KITCHEN_BADGE_INTRO: String = "The Test Kitchen's war machines are not finished yet."
const KITCHEN_BADGE_ENDS: String = "Lasts until you free two zones."


## The Test Kitchen's own attack ease right now: -1 with exactly one zone free (with none free Caught Unprepared already takes the 1),
## 0 otherwise and once the Buffet itself is free.
static func kitchen_attack_ease(zone_id: String, zones_freed: int, zone_freed: bool = false) -> int:
	if zone_id != KITCHEN_ZONE or zone_freed or zones_freed <= 0 or zones_freed >= KITCHEN_UNTIL_FREED:
		return 0
	return KITCHEN_ATTACK


## Eases a Test Kitchen foe's seat (main dungeon only; the caller says so). Uses the same modifier label as Caught Unprepared, so a
## token whose numbers a rule states still enters with those numbers (`GameState.create_stated_token`).
static func ease_kitchen_seat(setup: PlayerSetup, zone_id: String, zones_freed: int, zone_freed: bool = false) -> void:
	var attack: int = kitchen_attack_ease(zone_id, zones_freed, zone_freed)
	if setup == null or attack == 0:
		return
	var ease: Modifier = CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, attack, Modifier.ANY_COLOR, 0)
	ease.label = LABEL
	setup.modifiers.add_source(CardBuilder.modifier_source(KITCHEN_BADGE_NAME, ModifierSource.SourceKind.ZONE, [ease] as Array[Modifier]))


static func kitchen_badge(zone_id: String, zones_freed: int, zone_freed: bool = false) -> RuleBadges.Badge:
	var attack: int = kitchen_attack_ease(zone_id, zones_freed, zone_freed)
	if attack == 0:
		return null
	var covered: Array[Modifier] = [CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, attack, Modifier.ANY_COLOR, 0)]
	return RuleBadges.special(KITCHEN_BADGE_NAME, kitchen_badge_text(attack), KITCHEN_BADGE_ICON, covered, true)


static func kitchen_badge_text(attack: int) -> String:
	return "%s\nEnemy units: %d attack.\n%s" % [KITCHEN_BADGE_INTRO, attack, KITCHEN_BADGE_ENDS]


## True for the standing rules by zones freed (Caught Unprepared, the Test Kitchen's, and Dec 12's High Alert): they are not rules of
## one fight, and their cards show every line.
static func is_ease_badge(badge_name: String) -> bool:
	return badge_name == BADGE_NAME or badge_name == KITCHEN_BADGE_NAME or badge_name == HighAlert.BADGE_NAME
