class_name Sleeves
extends RefCounted
## Card sleeves (Dec 3; reworked Dec 4, Part A). A sleeve is the card back the PLAYER'S cards show in a duel (the draw pile, face-down
## traps and hidden cards, cards flying to and from the deck) and on the deck's tile at the Deck Station. Every saved deck has its own
## (`DeckBox.SavedDeck.sleeve`), a draft deck too (`DraftState.sleeve`). The opponent's cards keep their own back.
##
## Dec 4: there is no "Your Path's back" any more. A new game's first deck starts in the sleeve of the Path the player chose; another
## new deck starts in the sleeve of its main Path (the most cards), or the sleeve picked last when it has no clear main Path; a deck of
## an old save that wore "Your Path's back" gets the matching Path sleeve, so it looks the same (`GameSession` does all three).
## "" (DEFAULT) is only "not set yet": no deck keeps it, and the picker does not offer it.
##
## 22 sleeves. Six are open from the start (the painted Path backs, Pathless, Dex's Deck). The others unlock, and every character
## sleeve comes as a pair that unlocks together: the medallion sleeve and its Full Art (the character edge to edge, a thin border).
##   - the four zone leaders, each when their zone is freed;
##   - Announcer Grand Bellows, the walrus who runs the Grand Clashatorium, when the arena is cleared (every bout of its last tier);
##   - Octavia Eightfold, who runs the Shuffle House, when the Shuffled Halls are cleared (she is beaten at the Big Wheel);
##   - Primm (pair) and Prismatic, when Primm is defeated;
##   - Path-ology, when the Path-ology Lab is cleared: the one sleeve that shimmers (`SleeveShimmer`).
## Unlocks are read from the save's flags, so a save that already meets a condition has the sleeve as soon as it loads.
## Pure rules and data: no scene tree.

const DEFAULT: String = ""
## Kinds of unlock.
const START: String = "start"
const ZONE: String = "zone"
const ARENA: String = "arena"
const HALLS: String = "halls"
const PRIMM: String = "primm"
const LAB: String = "lab"
const FLAG_PRIMM: String = "primm_defeated"
const FLAG_LAB: String = "lab_cleared"
## The end of a Full Art sleeve's id ("flex" -> "flex_full").
const FULL: String = "_full"
## The file that lists the sleeves whose art is still a temporary one (empty since Batch 23 was imported on Dec 5 2026).
const TEMP_LIST: String = "res://data/sleeves/temp_sleeves.txt"
## The picker's columns: the rows below are written so that a medallion sleeve and its Full Art sit side by side.
const PICKER_COLUMNS: int = 8

## id, name, art (a UI art id), how it unlocks, the zone (for ZONE), where it comes from in words. In the picker's order.
const ROWS: Array[Dictionary] = [
	# row 1: the six open from the start, and the two that are no character
	{"id": "beefcake", "name": "Beefcake", "art": "UI-CARDBACK-B", "unlock": START, "source": "The Beefcake Path's card back."},
	{"id": "gourmand", "name": "Gourmand", "art": "UI-CARDBACK-G", "unlock": START, "source": "The Gourmand Path's card back."},
	{"id": "necrocrat", "name": "Necrocrat", "art": "UI-CARDBACK-N", "unlock": START, "source": "The Necrocrat Path's card back."},
	{"id": "refusemancer", "name": "Refusemancer", "art": "UI-CARDBACK-R", "unlock": START, "source": "The Refusemancer Path's card back."},
	{"id": "pathless", "name": "Pathless", "art": "UI-CARDBACK-C", "unlock": START, "source": "The back of a deck that walks every Path, or none."},
	{"id": "dex", "name": "Dex's Deck", "art": "UI-CARDBACK-DEX", "unlock": START, "source": "The back of the cards on Dex's matching table."},
	{"id": "prismatic", "name": "Prismatic", "art": "UI-SLEEVE-PRISMATIC", "unlock": PRIMM, "source": "Defeat Primm."},
	{"id": "pathology", "name": "Path-ology", "art": "UI-SLEEVE-PATHOLOGY", "unlock": LAB, "shimmer": true, "source": "Clear the Path-ology Lab."},
	# row 2: the four zone leaders
	{"id": "flex", "name": "Grandmaster Flex", "art": "UI-SLEEVE-FLEX", "unlock": ZONE, "zone": "beefcake", "source": "Free the Gainlands."},
	{"id": "flex_full", "name": "Grandmaster Flex (Full Art)", "art": "UI-SLEEVE-FLEX-FULL", "unlock": ZONE, "zone": "beefcake", "source": "Free the Gainlands."},
	{"id": "escoffina", "name": "The Grand Chef", "art": "UI-SLEEVE-ESCOFFINA", "unlock": ZONE, "zone": "gourmand", "source": "Free the Endless Buffet."},
	{"id": "escoffina_full", "name": "The Grand Chef (Full Art)", "art": "UI-SLEEVE-ESCOFFINA-FULL", "unlock": ZONE, "zone": "gourmand", "source": "Free the Endless Buffet."},
	{"id": "agnes", "name": "Agnes Overdue", "art": "UI-SLEEVE-AGNES", "unlock": ZONE, "zone": "necrocrat", "source": "Free the D.N.A."},
	{"id": "agnes_full", "name": "Agnes Overdue (Full Art)", "art": "UI-SLEEVE-AGNES-FULL", "unlock": ZONE, "zone": "necrocrat", "source": "Free the D.N.A."},
	{"id": "compostella", "name": "Archdruid Compostella", "art": "UI-SLEEVE-COMPOSTELLA", "unlock": ZONE, "zone": "refusemancer", "source": "Free the Verdant Dump."},
	{"id": "compostella_full", "name": "Archdruid Compostella (Full Art)", "art": "UI-SLEEVE-COMPOSTELLA-FULL", "unlock": ZONE, "zone": "refusemancer", "source": "Free the Verdant Dump."},
	# row 3: the two hosts and Primm
	{"id": "clashatorium", "name": "Announcer Grand Bellows", "art": "UI-SLEEVE-CLASHATORIUM", "unlock": ARENA, "source": "Clear the Grand Clashatorium: win every bout of the Diamond Sand."},
	{"id": "clashatorium_full", "name": "Announcer Grand Bellows (Full Art)", "art": "UI-SLEEVE-CLASHATORIUM-FULL", "unlock": ARENA, "source": "Clear the Grand Clashatorium: win every bout of the Diamond Sand."},
	{"id": "shuffle_house", "name": "Octavia Eightfold", "art": "UI-SLEEVE-SHUFFLEHOUSE", "unlock": HALLS, "source": "Clear the Shuffled Halls: beat Octavia Eightfold at the Big Wheel."},
	{"id": "shuffle_house_full", "name": "Octavia Eightfold (Full Art)", "art": "UI-SLEEVE-SHUFFLEHOUSE-FULL", "unlock": HALLS, "source": "Clear the Shuffled Halls: beat Octavia Eightfold at the Big Wheel."},
	{"id": "primm", "name": "Primm", "art": "UI-SLEEVE-PRIMM", "unlock": PRIMM, "source": "Defeat Primm."},
	{"id": "primm_full", "name": "Primm (Full Art)", "art": "UI-SLEEVE-PRIMM-FULL", "unlock": PRIMM, "source": "Defeat Primm."},
]

## The four Path sleeves, by Path.
const PATH_SLEEVES: Dictionary = {
	Affinity.Type.BEEFCAKE: "beefcake", Affinity.Type.GOURMAND: "gourmand",
	Affinity.Type.NECROCRAT: "necrocrat", Affinity.Type.REFUSEMANCER: "refusemancer",
}
const PATHLESS_SLEEVE: String = "pathless"

static var _temp: Dictionary = {}
static var _temp_read: bool = false


## Every sleeve id, in the picker's order.
static func ids() -> Array[String]:
	var result: Array[String] = []
	for row: Dictionary in ROWS:
		result.append(str(row["id"]))
	return result


static func row(id: String) -> Dictionary:
	for entry: Dictionary in ROWS:
		if str(entry["id"]) == id:
			return entry
	return {}


static func exists(id: String) -> bool:
	return not row(id).is_empty()


static func display_name(id: String) -> String:
	return "No sleeve" if id == DEFAULT else str(row(id).get("name", id))


## Where a sleeve comes from, in words: how to unlock it, or what it is.
static func source(id: String) -> String:
	return str(row(id).get("source", ""))


## The UI art id of a sleeve ("" for DEFAULT and for an unknown id: the caller shows a Path back).
static func art_id(id: String) -> String:
	return str(row(id).get("art", ""))


## True for a Full Art sleeve (the character edge to edge).
static func is_full_art(id: String) -> bool:
	return id.ends_with(FULL) and exists(id)


## The Full Art sleeve of a medallion sleeve ("" when it has none), and the medallion sleeve of a Full Art one.
static func full_of(id: String) -> String:
	return id + FULL if not id.ends_with(FULL) and exists(id + FULL) else ""


static func medallion_of(id: String) -> String:
	return id.trim_suffix(FULL) if is_full_art(id) else id


## The character sleeves that come as a pair: the medallion ids.
static func character_sleeves() -> Array[String]:
	var result: Array[String] = []
	for id: String in ids():
		if not full_of(id).is_empty():
			result.append(id)
	return result


## True for the sleeve that shimmers in the picker and on the draw pile (Path-ology).
static func has_shimmer(id: String) -> bool:
	return bool(row(id).get("shimmer", false))


## The sleeve of a Path (the Pathless one for no Path).
static func path_sleeve(path: Affinity.Type) -> String:
	return str(PATH_SLEEVES.get(path, PATHLESS_SLEEVE))


## The sleeve of a deck's main Path: the Path most of its cards are on (a card on two Paths counts for both). "" when the deck has no
## clear main Path: no card on any Path, or two Paths level at the top.
static func main_path_sleeve(cards: Array[CardData]) -> String:
	var path: int = main_path(cards)
	return "" if path < 0 else str(PATH_SLEEVES[path])


## The main Path of a pile of cards as an `Affinity.Type` (-1 when there is no clear one). See `main_path_sleeve`.
static func main_path(cards: Array[CardData]) -> int:
	var counts: Dictionary = {}
	for card: CardData in cards:
		if card == null:
			continue
		for path: Affinity.Type in card.paths():
			if PATH_SLEEVES.has(path):
				counts[path] = int(counts.get(path, 0)) + 1
	var best: int = 0
	var second: int = 0
	var best_path: int = -1
	for path: Variant in counts.keys():
		var count: int = int(counts[path])
		if count > best:
			second = best
			best = count
			best_path = int(path)
		elif count > second:
			second = count
	if best_path < 0 or best == second:
		return -1
	return best_path


## True when the player may put `id` on a deck. An unknown id never; DEFAULT ("not set") is not a sleeve.
static func is_unlocked(id: String, flags: Dictionary) -> bool:
	var entry: Dictionary = row(id)
	if entry.is_empty():
		return false
	match str(entry["unlock"]):
		START:
			return true
		ZONE:
			return ZoneCompletion.is_completed(flags, str(entry["zone"]))
		ARENA:
			return arena_cleared(flags)
		HALLS:
			return halls_cleared(flags)
		PRIMM:
			return bool(flags.get(FLAG_PRIMM, false))
		LAB:
			return bool(flags.get(FLAG_LAB, false))
	return false


## "Cleared" for the arena: every bout of its last tier (the Diamond Sand) is won. A tier only opens when the one before it is
## complete, so this is every bout of the Grand Clashatorium.
static func arena_cleared(flags: Dictionary) -> bool:
	return ArenaDefs.tier_complete(ArenaDefs.TIER_COUNT, flags)


## "Cleared" for the Shuffle House: the Shuffled Halls are won (Octavia Eightfold beaten at the Big Wheel).
static func halls_cleared(flags: Dictionary) -> bool:
	return bool(flags.get(str(DraftChallenges.won_flag(DraftArena.HALLS_ID)), false))


## The flags that unlock `id` when they are all set (none for a sleeve that is open from the start). Screenshots and tests use it.
static func unlock_flags(id: String) -> Array[String]:
	var result: Array[String] = []
	var entry: Dictionary = row(id)
	match str(entry.get("unlock", START)):
		ZONE:
			result.append(str(ZoneCompletion.flag_name(str(entry["zone"]))))
		ARENA:
			for encounter: ArenaEncounter in ArenaDefs.in_tier(ArenaDefs.TIER_COUNT):
				result.append(str(ArenaDefs.flag_name(encounter.id)))
		HALLS:
			result.append(str(DraftChallenges.won_flag(DraftArena.HALLS_ID)))
		PRIMM:
			result.append(FLAG_PRIMM)
		LAB:
			result.append(FLAG_LAB)
	return result


## The sleeves the player may choose now, in the picker's order.
static func unlocked(flags: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for id: String in ids():
		if is_unlocked(id, flags):
			result.append(id)
	return result


## The sleeves that need unlocking (the ones that are not open from the start).
static func unlockable() -> Array[String]:
	var result: Array[String] = []
	for entry: Dictionary in ROWS:
		if str(entry["unlock"]) != START:
			result.append(str(entry["id"]))
	return result


## The unlockable sleeves that are open now and not in `known` yet: the ones a notice is owed for.
static func newly_unlocked(flags: Dictionary, known: Array) -> Array[String]:
	var result: Array[String] = []
	for id: String in unlockable():
		if is_unlocked(id, flags) and not known.has(id):
			result.append(id)
	return result


## What a deck really shows: `chosen` when it exists and is unlocked, else DEFAULT (a sleeve can never be worn locked, and a save
## from a later build with a sleeve this build does not know falls back quietly; the session then shows the hero's Path sleeve).
static func effective(chosen: String, flags: Dictionary) -> String:
	return chosen if chosen != DEFAULT and is_unlocked(chosen, flags) else DEFAULT


## The notice for a sleeve that has just unlocked.
static func unlock_notice(id: String) -> String:
	return "New card sleeve unlocked: %s. Put it on a deck at the Deck Station (the Sleeve button)." % display_name(id)


## Dec 4: the notices for sleeves that unlocked together, one per moment. A medallion sleeve and its Full Art are one notice
## ("Grandmaster Flex, with its Full Art"); sleeves that share an unlock (Primm, its Full Art and Prismatic) share one too.
static func unlock_notices(fresh: Array[String]) -> Array[String]:
	var groups: Dictionary = {}
	var order: Array[String] = []
	for id: String in fresh:
		var entry: Dictionary = row(id)
		if entry.is_empty():
			continue
		var key: String = "%s|%s" % [str(entry["unlock"]), str(entry.get("zone", ""))]
		if not groups.has(key):
			groups[key] = [] as Array[String]
			order.append(key)
		(groups[key] as Array[String]).append(id)
	var result: Array[String] = []
	for key: String in order:
		var names: Array[String] = []
		var group: Array[String] = groups[key]
		for id: String in group:
			if is_full_art(id) and group.has(medallion_of(id)):
				continue
			names.append("%s, with its Full Art" % display_name(id) if group.has(full_of(id)) else display_name(id))
		if group.size() == 1:
			result.append(unlock_notice(group[0]))
		else:
			var listed: String = names[0] if names.size() == 1 else "%s and %s" % ["; ".join(names.slice(0, names.size() - 1)), names[names.size() - 1]]
			result.append("New card sleeves unlocked: %s. Put one on a deck at the Deck Station (the Sleeve button)." % listed)
	return result


## True while a sleeve's picture is the temporary one built from other art (its painted version is asked for in Batch 23).
static func is_temporary_art(id: String) -> bool:
	if not _temp_read:
		_temp_read = true
		for line: String in FileAccess.get_file_as_string(TEMP_LIST).split("\n"):
			var word: String = line.strip_edges()
			if not word.is_empty() and not word.begins_with("#"):
				_temp[word] = true
	return _temp.has(art_id(id))
