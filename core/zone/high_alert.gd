class_name HighAlert
extends RefCounted
## Dec 12 (Part C): High Alert, the mirror image of Caught Unprepared (`ZoneOrderEase`). Once three zones are freed, the one zone
## left braces itself: its gatekeeper (if not yet beaten) and every fight in its main dungeon get enemy units +1/+1. Roaming enemies
## and side dungeons are untouched (the same scope as Caught Unprepared before Dec 9 night; the owner's rule). It ends when that zone
## is freed. Primm's Castle, the Capital, drafts and the postgame are never on High Alert. Nothing is stored: the rule is read from
## the zones freed right now, so a save that already has three zones free is on High Alert the next time it fights there. Pure rules.

## Zones that must be free before the last one is on High Alert.
const ZONES_FREED: int = 3
const ATTACK: int = 1
const DEFENSE: int = 1
## The modifier's label and the source's name (`RuleAudit` matches the badge by signature, not by this).
const LABEL: String = "High Alert"

const BADGE_NAME: String = "High Alert"
const BADGE_ICON: String = "delapouite/guards"
const BADGE_INTRO: String = "Your exploits have the last zone on high alert."
## The save flag of the one-time notice (`GameSession.take_high_alert`).
const NOTICE_FLAG: StringName = &"high_alert_shown"


## True while `zone_id` is on High Alert: a Path zone, not free itself, with three zones free.
static func applies(zone_id: String, zones_freed: int, zone_freed: bool = false) -> bool:
	return ZoneOrderEase.EASE_STEP.has(zone_id) and not zone_freed and zones_freed >= ZONES_FREED


## The (attack, defense) every enemy unit gets in that zone's gatekeeper and main-dungeon fights right now.
static func unit_bonus(zone_id: String, zones_freed: int, zone_freed: bool = false) -> Vector2i:
	return Vector2i(ATTACK, DEFENSE) if applies(zone_id, zones_freed, zone_freed) else Vector2i.ZERO


## The rule as a source for the enemy's seat (also what the sims put on a foe).
static func source() -> ModifierSource:
	var alert: Modifier = CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, ATTACK, Modifier.ANY_COLOR, DEFENSE)
	alert.label = LABEL
	return CardBuilder.modifier_source(LABEL, ModifierSource.SourceKind.ZONE, [alert] as Array[Modifier])


## Puts High Alert on an enemy seat (a gatekeeper or a main-dungeon foe; the callers never pass a roamer or a side-dungeon foe).
static func alert_seat(setup: PlayerSetup, zone_id: String, zones_freed: int, zone_freed: bool = false) -> void:
	if setup == null or not applies(zone_id, zones_freed, zone_freed):
		return
	setup.modifiers.add_source(source())


## The badge of the fight (null when the fight is not on High Alert): a rule on the enemy's side that hurts the player (red).
static func badge(zone_id: String, zones_freed: int, zone_freed: bool = false) -> RuleBadges.Badge:
	if not applies(zone_id, zones_freed, zone_freed):
		return null
	var covered: Array[Modifier] = [CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, ATTACK, Modifier.ANY_COLOR, DEFENSE)]
	return RuleBadges.special(BADGE_NAME, badge_text(), BADGE_ICON, covered, false)


## "Your exploits have the last zone on high alert. / Enemy units: +1/+1." (the badge's name is the first line on every card).
static func badge_text() -> String:
	return "%s\nEnemy units: +%d/+%d." % [BADGE_INTRO, ATTACK, DEFENSE]


## The zone that is on High Alert right now ("" when none): the one zone not free while three are.
static func zone_on_alert(flags: Dictionary) -> String:
	var left: Array[String] = []
	for zone_id: Variant in ZoneOrderEase.EASE_STEP.keys():
		if not ZoneCompletion.is_completed(flags, str(zone_id)):
			left.append(str(zone_id))
	return left[0] if left.size() == 1 else ""
