class_name ArmoryStock
extends RefCounted
## Dec 8 (Part D3, the owner): Bertram Beetsworth does not put his whole rack out at once. A new player sees two or three pieces per slot;
## the rest come as the game goes on, on one even schedule:
##   - from the start (once the armory quest opens the shop): 12 pieces - 2 helms, 3 weapons, 2 armors, 2 boots, 3 relics, the plain ones
##     (extra HP, an extra card, a first-unit bonus);
##   - after the FIRST zone is freed: one more per slot (5);
##   - after the SECOND zone is freed: the last three basics (a helm, a weapon, a relic);
##   - at level 13: the advanced rack (6), as before this pass (`ProgressionTable.EQUIPMENT_VENDOR_UNLOCK_LEVEL`).
## A piece that is not for sale yet shows as "Coming soon" with what unlocks it; a piece the player already owns is never hidden (old
## saves keep and can see what they bought). Prices are unchanged. The pieces the balance model's reference player wears keep their
## timing (`ProgressionModel.equipment_for`: the Saucepan Helmet, the Cardboard Cuirass and the Wicked Dagger from the start, the
## Traveler's Boots and the Extra Pocket after the first zone), so no fight is measured against gear a player could not buy. Pure rules.

## Piece id -> zones that must be free before Bertram sells it (0 = from the start). The advanced rack is not listed: it keeps its level.
const ZONES_NEEDED: Dictionary = {
	# helms
	"thinking_cap": 0, "saucepan_helmet": 0, "dealers_visor": 1, "xray_goggles": 2,
	# weapons
	"practice_foil": 0, "card_sleeve_gauntlets": 0, "wicked_dagger": 0, "tinkers_wrench": 1, "rolled_rulebook": 2,
	# armor
	"cardboard_cuirass": 0, "pathwork_waistcoat": 0, "solid_plate": 1,
	# boots
	"shuffle_slippers": 0, "steady_sandals": 0, "travelers_boots": 1,
	# relics
	"fair_play_badge": 0, "lucky_pack_wrapper": 0, "lucky_dice": 0, "extra_pocket": 1, "pocket_hourglass": 2,
}
## Dec 12 (the owner's answer): "Not in stock yet", the one wording every shop uses (it was "Coming soon" here since Dec 8).
const COMING_SOON: String = "Not in stock yet"


static func zones_needed(equipment_id: String) -> int:
	return int(ZONES_NEEDED.get(equipment_id, 0))


## The condition under which Bertram sells a basic piece: null from the start, else "N zones free".
static func unlock_for(equipment_id: String) -> Condition:
	var zones: int = zones_needed(equipment_id)
	return Condition.zones_completed(zones) if zones > 0 else null


## What a locked tile says under "Coming soon": "After you free your first zone", "After you free 2 zones", "At level 13".
static func when_text(unlock: Condition) -> String:
	if unlock == null:
		return ""
	match unlock.kind:
		Condition.Kind.ZONES_COMPLETED:
			return "After you free your first zone" if unlock.amount <= 1 else "After you free %d zones" % unlock.amount
		Condition.Kind.PLAYER_LEVEL:
			return "At level %d" % unlock.amount
	return Condition.teaser(unlock)
