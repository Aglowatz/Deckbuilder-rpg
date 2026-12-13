class_name VaultGuardian
extends RefCounted
## Brief 16, Group G: the Four-Seal Vault in the main town and the Warden who keeps it. Four hidden levers, one in each Path zone, break the vault's four seals
## (any order); once all four are pulled the vault can be opened and the Warden of the Four Seals must be beaten: since Dec 13 in four Path
## trials, one battle per Path (`VaultTrials`: each trial's Warden, rules and lines). Single source of truth for ids, the lever texts and the rewards. The world side is `world/vault/` (levers, seals) and `TownScene` (the vault door).

const NPC_ID: String = "NPC-VAULTWARDEN"
const DISPLAY_NAME: String = "The Warden of the Four Seals"
const QUEST_ID: String = "four_seals"
const FLAG_DEFEATED: StringName = &"vault_warden_defeated"
const COUNTER_LEVERS: String = "vault_levers_pulled"
const FLAG_PREFIX: String = "vault_lever_"
## The four zones (ZoneDefs ids) that each hide one lever, in the order of the seals on the door: Gainlands, Endless Buffet, Verdant Dump, D.N.A.
const ZONE_IDS: Array[String] = ["beefcake", "gourmand", "refusemancer", "necrocrat"]
const AI_NAME: String = "Aggressive"

# ---- Rewards (what was chosen, and why, is in docs/design/secrets.md) ----------------------------------------------
const REWARD_PACKS_PER_PATH: int = 1
const REWARD_ESSENCE_PER_PATH: int = 20  # Dec 12 (the owner's answer): 20 (was 18 since Nov 4; the jar holds 35 since Dec 10)
const REWARD_XP: int = 600
const REWARD_EQUIPMENT_ID: String = "four_seal_signet"
const REWARD_COSMETIC_ID: String = "cloak_red_cape"

const LEVER_LINES: Dictionary = {
	"beefcake": "A rusted barbell stand with a lever bolted to its side, behind the farthest weight racks.",
	"gourmand": "A dumbwaiter handle hidden behind the furthest corner of the table.",
	"refusemancer": "A pump handle sunk in the heap, half buried in compost.",
	"necrocrat": "A fire-alarm lever labelled DO NOT PULL, at the very end of the office.",
}

## Dec 13 (Part B): the Warden's own lines are in `VaultTrials` (he is four Path trials now and never names the Paths).
const SEALED_LINES: Array[String] = [
	"A cellar door of old planks bound in iron, set into the bank. Four round iron seals sit on it, each stamped with a padlock.",
	"The iron is cold. The seals do not move. Something, somewhere far away, must turn them.",
]
const EMPTY_LINES: Array[String] = ["The cellar stands open. Its Warden is gone, and so is everything it kept."]


static func flag_for(zone_id: String) -> StringName:
	return StringName(FLAG_PREFIX + zone_id)


static func is_lever_zone(zone_id: String) -> bool:
	return ZONE_IDS.has(zone_id)


## How many of the four levers are pulled, given the flags.
static func levers_pulled(flags: Dictionary) -> int:
	var count: int = 0
	for zone_id: String in ZONE_IDS:
		if flags.get(String(flag_for(zone_id)), false) == true:
			count += 1
	return count


static func all_pulled(flags: Dictionary) -> bool:
	return levers_pulled(flags) == ZONE_IDS.size()


## The text of the cutaway when a lever is pulled: something happened far away.
static func pulled_message(count: int) -> String:
	if count >= ZONE_IDS.size():
		return "Far away, the last seal turns. An old cellar door comes unstuck... (4/4)"
	return "Far away, a great lock grinds open... (%d/%d)" % [count, ZONE_IDS.size()]


## Dec 13 (Part B): the Warden is four Path trials (`VaultTrials`). These keep the old one-fight names for the sims and tools: with no
## Path they give the first trial of the door's order.
static func deck(content: ContentSet, path: Affinity.Type = Affinity.Type.BEEFCAKE) -> Deck:
	return VaultTrials.deck(content, path)


static func personality(content: ContentSet) -> AIPersonality:
	return ZoneDecks.personality(content, AI_NAME)


static func enemy_setup(content: ContentSet, path: Affinity.Type = Affinity.Type.BEEFCAKE) -> PlayerSetup:
	return VaultTrials.enemy_setup(content, path)


static func reward_equipment(content: ContentSet) -> EquipmentData:
	return content.equipment_piece(REWARD_EQUIPMENT_ID)
