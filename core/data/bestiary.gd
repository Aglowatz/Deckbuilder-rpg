class_name Bestiary
extends RefCounted
## Overnight Oct 17, Part 10: every enemy and boss (data/bestiary/bestiary.json): unknown until met, then its picture, a fun line,
## where it lives and how often it was beaten. Met / defeated counts live in the save's counters ("bestiary_met:<name>",
## "bestiary_won:<name>"), recorded when a battle starts and is won (`Session.start_battle` / `complete_battle`) or when a roamer
## that never fights touches the hero. Completion milestones (25/50/75/100 %) pay small rewards. Pure data: no scene tree.

const PATH: String = "res://data/bestiary/bestiary.json"
const MET_PREFIX: String = "bestiary_met:"
const WON_PREFIX: String = "bestiary_won:"
const FALLBACK_ICON: String = "lorc/magic-swirl"
## Overnight Oct 28 (the roster review, docs/design/enemy_roster_oct28.md): roamers renamed, old battle name -> new. Old saves' met / won
## counters and an old BST-* picture on disk keep working through `canonical`, `met_count` / `won_count` and `art`.
const RENAMED: Dictionary = {
	"Stray Gym Hound": "Pantry Hound", "Flexing Brute": "Quota Spotter", "Zombie Intern": "Unpaid Intern",
	"Possessed Scarecrow Druid": "Hungry Scarecrow", "Compliance Officer": "Correction Officer",
	# Fable Nov 14 (1.1): the Old Service Tunnels' boss is one of Spotless's officers now; old saves keep their met / won counts.
	"Enforcer Captain Spotless": "Enforcer Sergeant Scuff",
}
## A boss / lieutenant / gatekeeper entrance cut-out is a Portrait Image ID "CUT-<NPC key>" (CUT-CLENCH for NPC-CLENCH), imported by
## "import portraits" beside the dialogue portraits (`Portraits.known_portraits`). Until it exists the intro shows the transparent
## dialogue portrait itself, and the Bestiary square when there is no portrait either (`cutout`).
const CUTOUT_PREFIX: String = "CUT-"
## A roaming enemy's painted sprite set is the world-sprite character "FOE-<slug of its name>" (FOE-QUOTA-SPOTTER: files
## SPR-FOE-QUOTA-SPOTTER-FRONT_IDLE.png..., imported by "import npc sprites"); `ZoneEnemy` draws it instead of the 3D model once it exists.
const SPRITE_PREFIX: String = "FOE-"
## Discovery milestones: percent met -> reward ({gold} or {pack: "path"/id}). Paid once each (flag "bestiary_<percent>").
const MILESTONES: Array[Dictionary] = [
	{"percent": 25, "gold": 100},
	{"percent": 50, "pack": "general_2"},  # Nov 29 (the owner): Path-neutral (it was the player's own Path Pack)
	{"percent": 75, "gold": 250},
	{"percent": 100, "pack": "gilded_general"},
]


class Entry:
	extends RefCounted
	var name: String = ""
	var kind: String = "foe"
	var where: String = ""
	var icon: String = FALLBACK_ICON
	var blurb: String = ""

	func is_boss() -> bool:
		return kind == "boss"


static var _entries: Array[Entry] = []
## Overnight Oct 17 (Phase 2 cycle 15): an enemy's picture, when one has been made - assets/art/bestiary/<art_id>.webp (or .png), the ids and
## prompts in docs/art/bestiary_image_requests.md (`node tools/bestiary_requests.js`). Without one the Collection Book and the battle plate keep the icon.
const ART_DIR: String = "res://assets/art/bestiary"
static var _art_cache: Dictionary = {}


## Forgets the remembered pictures (after `BestiaryArt.import_from_source`, and in tests) so a newly imported BST-* file shows.
static func reset_art() -> void:
	_art_cache = {}
	ArtCache.forget_group(ART_CACHE_GROUP)


## "Cave Scavenger" -> "BST-CAVE-SCAVENGER" (letters and digits, everything else a single dash).
static func art_id(entry_name: String) -> String:
	if ART_IDS.has(canonical(entry_name)):
		return str(ART_IDS[canonical(entry_name)])
	return "BST-" + slug(canonical(entry_name))


## Fable big pass Nov 23 (Batch 20): pictures filed under a shorter id than the enemy's full name.
const ART_IDS: Dictionary = {"Trey Pickett": "BST-TREY", "Octavia Eightfold": "BST-OCTAVIA",
	# Fable Nov 24: the Shuffled Halls' hand-made dealers, under the ids of their Batch 21 rows (docs/art/batch21.csv)
	"Maurice, Head of Security": "BST-MAURICE", "Tilda Tinsel, Confetti Cannoneer": "BST-TILDA", "Madame Darjeeling": "BST-DARJEELING",
	"\"Honest\" Hal Lowball": "BST-HAL", "Dizzy Lizzie, Carousel Queen": "BST-LIZZIE", "Professor Fineprint": "BST-FINEPRINT",
	"Penny Sleeves": "BST-PENNY"}


## The world-sprite character key of an enemy: "FOE-" + the same slug as its Bestiary picture ("Quota Spotter" -> "FOE-QUOTA-SPOTTER").
static func sprite_key(entry_name: String) -> String:
	return SPRITE_PREFIX + slug(canonical(entry_name))


## The Bestiary picture ids an old name of a renamed enemy used (so a picture made under the old name still shows).
static func legacy_art_ids(entry_name: String) -> Array[String]:
	var key: String = canonical(entry_name)
	var ids: Array[String] = []
	for old: String in RENAMED:
		if str(RENAMED[old]) == key:
			ids.append("BST-" + slug(old))
	return ids


## Upper-case letters and digits of `text`, everything else a single dash.
static func slug(text: String) -> String:
	var slug: String = ""
	for character: String in text.to_upper():
		var code: int = character.unicode_at(0)
		var keep: bool = (code >= 65 and code <= 90) or (code >= 48 and code <= 57)
		if keep:
			slug += character
		elif not slug.ends_with("-") and not slug.is_empty():
			slug += "-"
	return slug.trim_suffix("-")


## The picture of an entry (by name), or null when none has been made yet. Remembered per name.
## Overnight Oct 18, Phase 2 cycle 13: without a bestiary picture, an enemy who is also a speaking character (a boss, a corrupted NPC, Shiro...)
## shows the head and shoulders of their dialogue portrait.
static func art(entry_name: String) -> Texture2D:
	var id: String = art_id(entry_name)
	# Size pass Nov 3 (Part 5): the bounded ArtCache holds the pictures (group "bestiary"; AreaCaches forgets the group on an area change)
	return ArtCache.fetch(ART_CACHE_GROUP, id, func() -> Texture2D: return _load_art(id, entry_name))


const ART_CACHE_GROUP: StringName = &"bestiary"


## Entrance cut-outs not painted yet.
## Batch 16 (Nov 16): CUT-SCUFF is in. Baron Quadzilla has a dialogue portrait now (NPC-QUADZILLA), which makes him a speaking boss with
## no cut-out of his own: his intro slides the portrait in (the seated figure, transparent) until a CUT-QUADZILLA is painted.
const CUTOUTS_AWAITING_ART: Array[String] = []  # Batch 17 (Nov 18): CUT-QUADZILLA is in


## Fable Nov 14 (1.1): entries that borrow another entry's picture until their own is painted (Batch 16: BST-ENFORCER-SERGEANT-SCUFF).
## Fable Nov 21 castle (Part 4): the Pantry Mimic borrowed the Echo of the Doppelganger until Batch 19 painted it (BST-THE-PANTRY-MIMIC, Nov 22).
const ART_STAND_INS: Dictionary = {}


## Fable big pass Nov 23 (Part 5.3, "the store-room ghosts' art"): a foe with no Bestiary square and no portrait of its own that
## is a crowd of one token wears that token's card picture (the battle plate, the intro). The Store Room Ghosts are Hungry
## Ghosts (T-19): their plate showed only the small ghost glyph.
const CARD_ART_STAND_INS: Dictionary = {"Store Room Ghosts": "res://assets/art/cards/T-19.webp"}


static func _load_art(id: String, entry_name: String) -> Texture2D:
	var texture: Texture2D = null
	var candidates: Array[String] = [id]
	candidates.append_array(legacy_art_ids(entry_name))
	if ART_STAND_INS.has(canonical(entry_name)):
		candidates.append(str(ART_STAND_INS[canonical(entry_name)]))
	for candidate: String in candidates:
		for extension: String in ["webp", "png"]:
			var path: String = "%s/%s.%s" % [ART_DIR, candidate, extension]
			if ResourceLoader.exists(path):
				texture = load(path) as Texture2D
				break
		if texture != null:
			break
	if texture == null:
		texture = portrait_art(entry_name)
	if texture == null and CARD_ART_STAND_INS.has(canonical(entry_name)) and ResourceLoader.exists(str(CARD_ART_STAND_INS[canonical(entry_name)])):
		texture = load(str(CARD_ART_STAND_INS[canonical(entry_name)])) as Texture2D
	return texture


## Bestiary names that differ from the speaking character's name in the NPC list.
const PORTRAIT_ALIASES: Dictionary = {
	"Hollow Warden": "NPC-WARDEN", "Primm, His Perfection": "NPC-PRIMM", "Enforcer Sergeant Scuff": "NPC-SCUFF",
	"The Old Kingdom Automaton": "NPC-AUTOMATON", "Dr. Ambrose Siphon, Chief Path-ologist": "NPC-SIPHON", "The Warden of the Four Seals": "NPC-VAULTWARDEN",
}


## The NPC list id of the speaking character an enemy name belongs to ("" for a nameless foe): an alias, else the registry's speaker lookup.
static func portrait_npc_id(entry_name: String) -> String:
	var npc_id: String = str(PORTRAIT_ALIASES.get(canonical(entry_name), ""))
	if npc_id.is_empty():
		npc_id = NpcRegistry.resolve_speaker(canonical(entry_name))
	if npc_id.is_empty():
		npc_id = NpcRegistry.resolve_speaker(entry_name)
	return npc_id


## Overnight Oct 28: the Portrait Image ID of an enemy's entrance cut-out ("CUT-CLENCH"), "" when the enemy is no speaking character.
static func cutout_id(entry_name: String) -> String:
	var npc_id: String = portrait_npc_id(entry_name)
	var npc: NpcRegistry.Entry = NpcRegistry.find(npc_id) if not npc_id.is_empty() else null
	if npc == null or npc.portrait_id.is_empty():
		return ""
	return CUTOUT_PREFIX + npc.portrait_id.substr(npc.portrait_id.find("-") + 1)


## The transparent figure the boss intro slides in: the imported CUT-* cut-out, else the dialogue portrait itself (already transparent),
## else null (the intro then shows the Bestiary square, `art`).
static func cutout(entry_name: String, phase: int = -1) -> Texture2D:
	var id: String = cutout_id(entry_name)
	if id.is_empty():
		return null
	var expression: String = phase_cutout_expression(entry_name, phase)
	if not expression.is_empty() and Portraits.has_expression(id, expression):
		return Portraits.texture_for(id, expression)
	if Portraits.has_portrait(id):
		return Portraits.texture_for(id)
	var npc: NpcRegistry.Entry = NpcRegistry.find(portrait_npc_id(entry_name))
	if npc == null or not Portraits.has_portrait(npc.portrait_id):
		return null
	return Portraits.texture_for(npc.portrait_id)


## Overnight Oct 28-29: the final boss's later phases wear their own cut-outs (CUT-PRIMM_CRACKED, CUT-PRIMM_UNRAVELLED); the phase is the
## battle's 0-based boss phase (-1 for every other battle).
const PHASE_CUTOUTS: Dictionary = {"Primm, His Perfection": ["", "CRACKED", "UNRAVELLED"]}


## The expression suffix of the cut-out for the given phase of this boss ("" for the base picture).
static func phase_cutout_expression(entry_name: String, phase: int) -> String:
	var list: Array = PHASE_CUTOUTS.get(canonical(entry_name), []) as Array
	if phase < 0 or phase >= list.size():
		return ""
	return str(list[phase])


## Every cut-out id a boss / lieutenant / gatekeeper entrance can use (one per speaking character with an entrance), sorted: the ids
## "import portraits" accepts and the list of cut-outs still to make.
static func cutout_ids() -> Array[String]:
	var ids: Array[String] = []
	for key: String in BossIntros.keys():
		var id: String = cutout_id(key)
		if not id.is_empty() and not ids.has(id):
			ids.append(id)
	ids.sort()
	return ids


## The square head-and-shoulders crop of the enemy's dialogue portrait (top of the 2:3 image), or null when the enemy is no NPC with a portrait.
static func portrait_art(entry_name: String) -> Texture2D:
	var npc_id: String = portrait_npc_id(entry_name)
	var npc: NpcRegistry.Entry = NpcRegistry.find(npc_id) if not npc_id.is_empty() else null
	if npc == null or npc.portrait_id.is_empty() or not Portraits.has_portrait(npc.portrait_id):
		return null
	var full: Texture2D = Portraits.texture_for(npc.portrait_id)
	if full == null:
		return null
	# Nov 29 (Part B.2): the square round the face (`PortraitFace`), not the picture's top square (a tall hat or a pair of ears
	# took the square and left the face at its bottom edge)
	return PortraitFace.crop(full, npc.portrait_id)


static func all() -> Array[Entry]:
	if _entries.is_empty() and FileAccess.file_exists(PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary:
			for row: Variant in (parsed as Dictionary).get("entries", []) as Array:
				var data: Dictionary = row as Dictionary
				var entry: Entry = Entry.new()
				entry.name = str(data.get("name", ""))
				entry.kind = str(data.get("kind", "foe"))
				entry.where = str(data.get("where", ""))
				entry.icon = str(data.get("icon", FALLBACK_ICON))
				entry.blurb = str(data.get("blurb", ""))
				_entries.append(entry)
	return _entries


static func find(enemy_name: String) -> Entry:
	var key: String = canonical(enemy_name)
	for entry: Entry in all():
		if entry.name == key:
			return entry
	return null


## Battle names that differ from the entry: the final boss's node id and its phase names ("Primm - Standardization"), and the
## corrupted wanderers (all four are one entry).
static func canonical(enemy_name: String) -> String:
	if enemy_name == "PRIMM_BOSS" or enemy_name.begins_with("Primm"):
		return "Primm, His Perfection"
	if enemy_name in CorruptedNpcs.DISPLAY_NAMES.values():
		return "Corrupted Wanderers"
	if RENAMED.has(enemy_name):
		return str(RENAMED[enemy_name])
	return enemy_name


static func met_count(counters: Dictionary, enemy_name: String) -> int:
	return _count(counters, MET_PREFIX, enemy_name)


static func won_count(counters: Dictionary, enemy_name: String) -> int:
	return _count(counters, WON_PREFIX, enemy_name)


## A counter under the entry's name plus whatever an old save recorded under a name it was renamed from.
static func _count(counters: Dictionary, prefix: String, enemy_name: String) -> int:
	var key: String = canonical(enemy_name)
	var total: int = int(counters.get(prefix + key, 0))
	for old: String in RENAMED:
		if str(RENAMED[old]) == key:
			total += int(counters.get(prefix + old, 0))
	return total


static func is_known(counters: Dictionary, enemy_name: String) -> bool:
	return met_count(counters, enemy_name) > 0 or won_count(counters, enemy_name) > 0


## How many entries are known: (known, total).
static func progress(counters: Dictionary) -> Vector2i:
	var known: int = 0
	for entry: Entry in all():
		if is_known(counters, entry.name):
			known += 1
	return Vector2i(known, all().size())


static func percent(counters: Dictionary) -> int:
	var p: Vector2i = progress(counters)
	return 0 if p.y == 0 else int(floor(100.0 * float(p.x) / float(p.y)))


## Milestones reached but not yet paid (their flags are not set).
static func due_milestones(counters: Dictionary, flags: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var reached: int = percent(counters)
	for milestone: Dictionary in MILESTONES:
		var flag: String = "bestiary_%d" % int(milestone["percent"])
		if reached >= int(milestone["percent"]) and not bool(flags.get(flag, false)):
			result.append(milestone)
	return result
