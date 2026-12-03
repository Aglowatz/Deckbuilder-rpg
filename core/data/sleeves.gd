class_name Sleeves
extends RefCounted
## Dec 3 sleeves (Part A): card sleeves. A sleeve is the card back the PLAYER'S cards show in a duel (the draw pile, face-down traps and
## hidden cards, cards flying to and from the deck) and on the deck's tile at the Deck Station. Every saved deck has its own
## (`DeckBox.SavedDeck.sleeve`), a draft deck too (`DraftState.sleeve`). The opponent's cards keep their own back.
##
## "" (DEFAULT) is no choice at all: the deck shows what the game showed before sleeves, the back of the hero's own Path, so nothing
## changes until the player picks one. The six painted backs already in the game are open from the start; six more unlock:
## one per zone leader when their zone is freed, the Grand Clashatorium's when the arena is cleared (every bout of its last tier,
## the Diamond Sand, is won), and the Shuffle House's when the Shuffled Halls are cleared (Octavia Eightfold is beaten at the Big
## Wheel: the side quest "Lost in the Halls"). Unlocks are read from the save's flags, so a save that already meets a condition has
## the sleeve as soon as it loads. Pure rules and data: no scene tree.

const DEFAULT: String = ""
## Kinds of unlock.
const START: String = "start"
const ZONE: String = "zone"
const ARENA: String = "arena"
const HALLS: String = "halls"
## The file that lists the sleeves whose art is still the temporary one (tools/build_temp_sleeves.py).
const TEMP_LIST: String = "res://data/sleeves/temp_sleeves.txt"

## id, name, art (a UI art id), how it unlocks, the zone (for ZONE), where it comes from in words.
const ROWS: Array[Dictionary] = [
	{"id": "beefcake", "name": "Beefcake", "art": "UI-CARDBACK-B", "unlock": START, "source": "The Beefcake Path's card back."},
	{"id": "gourmand", "name": "Gourmand", "art": "UI-CARDBACK-G", "unlock": START, "source": "The Gourmand Path's card back."},
	{"id": "necrocrat", "name": "Necrocrat", "art": "UI-CARDBACK-N", "unlock": START, "source": "The Necrocrat Path's card back."},
	{"id": "refusemancer", "name": "Refusemancer", "art": "UI-CARDBACK-R", "unlock": START, "source": "The Refusemancer Path's card back."},
	{"id": "pathless", "name": "Pathless", "art": "UI-CARDBACK-C", "unlock": START, "source": "The back of a deck that walks every Path, or none."},
	{"id": "dex", "name": "Dex's Deck", "art": "UI-CARDBACK-DEX", "unlock": START, "source": "The back of the cards on Dex's matching table."},
	{"id": "flex", "name": "Grandmaster Flex", "art": "UI-SLEEVE-FLEX", "unlock": ZONE, "zone": "beefcake", "source": "Free the Gainlands."},
	{"id": "escoffina", "name": "The Grand Chef", "art": "UI-SLEEVE-ESCOFFINA", "unlock": ZONE, "zone": "gourmand", "source": "Free the Endless Buffet."},
	{"id": "agnes", "name": "Agnes Overdue", "art": "UI-SLEEVE-AGNES", "unlock": ZONE, "zone": "necrocrat", "source": "Free the D.N.A."},
	{"id": "compostella", "name": "Archdruid Compostella", "art": "UI-SLEEVE-COMPOSTELLA", "unlock": ZONE, "zone": "refusemancer", "source": "Free the Verdant Dump."},
	{"id": "clashatorium", "name": "The Grand Clashatorium", "art": "UI-SLEEVE-CLASHATORIUM", "unlock": ARENA, "source": "Clear the Grand Clashatorium: win every bout of the Diamond Sand."},
	{"id": "shuffle_house", "name": "The Shuffle House", "art": "UI-SLEEVE-SHUFFLEHOUSE", "unlock": HALLS, "source": "Clear the Shuffled Halls: beat Octavia Eightfold at the Big Wheel."},
]

static var _temp: Dictionary = {}
static var _temp_read: bool = false


## Every sleeve id, in the picker's order (the six open ones, then the six to unlock).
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
	return "Your Path's back" if id == DEFAULT else str(row(id).get("name", id))


## Where a sleeve comes from, in words: how to unlock it, or what it is.
static func source(id: String) -> String:
	if id == DEFAULT:
		return "The back of your own Path: what every deck shows until you choose a sleeve."
	return str(row(id).get("source", ""))


## The UI art id of a sleeve ("" for DEFAULT and for an unknown id: the caller shows the Path back).
static func art_id(id: String) -> String:
	return str(row(id).get("art", ""))


## True when the player may put `id` on a deck. DEFAULT always is; an unknown id never.
static func is_unlocked(id: String, flags: Dictionary) -> bool:
	if id == DEFAULT:
		return true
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
	return result


## The sleeves the player may choose now, in the picker's order.
static func unlocked(flags: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for id: String in ids():
		if is_unlocked(id, flags):
			result.append(id)
	return result


## The sleeves that need unlocking (the six that are not open from the start).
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
## from a later build with a sleeve this build does not know falls back quietly).
static func effective(chosen: String, flags: Dictionary) -> String:
	return chosen if chosen != DEFAULT and is_unlocked(chosen, flags) else DEFAULT


## The notice for a sleeve that has just unlocked.
static func unlock_notice(id: String) -> String:
	return "New card sleeve unlocked: %s. Put it on a deck at the Deck Station (the Sleeve button)." % display_name(id)


## True while a sleeve's picture is the temporary one built from other art (its painted version is asked for in Batch 23).
static func is_temporary_art(id: String) -> bool:
	if not _temp_read:
		_temp_read = true
		for line: String in FileAccess.get_file_as_string(TEMP_LIST).split("\n"):
			var word: String = line.strip_edges()
			if not word.is_empty() and not word.begins_with("#"):
				_temp[word] = true
	return _temp.has(art_id(id))
