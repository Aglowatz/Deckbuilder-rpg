class_name CapitalZone
extends RefCounted
## Constants and the `ZoneDef` of the Capital (Primm's Perfection): the final area the town's last entrance leads to, home of
## the Showcase Quarter (the facade district), the four broken districts, the resistance hideout (the Crease) and the doors of
## Primm's Castle. Zone id `final` (the same id as `ZonePortals.FINAL_ID`). All text lives in `data/story/capital_story.tres`.
## Pure data: nothing here touches `Session` (see `CapitalInteractables`).

const ID: String = "final"
const DISPLAY_NAME: String = "The Capital"
const FULL_NAME: String = "The Capital: Primm's Perfection"
const HUB_NAME: String = "The Crease"

const NPC_WREN: String = "Wren"
## Fix pass Nov 7 (owner decision D7): the Showcase citizens' names (citizen_1..9). Citizen 2 has forgotten hers ("I think it started with a
## B"); the label keeps the name the registry still has.
const CITIZEN_NAMES: Array[String] = ["Gideon Plumb", "Bea Ashgrove", "Tobin Ware", "Sunny Halloway", "Edda Crisp", "Wilf Ormsby", "Prudie Lark",
	"Corwin Bale", "Nell Hargreave"]
const LAST_SHOP_NAME: String = "Dorrit's Last Stall Before the Castle"


static func citizen_name(index: int) -> String:
	return CITIZEN_NAMES[clampi(index - 1, 0, CITIZEN_NAMES.size() - 1)]


## Fix pass Nov 7 (item 14): where each Crease service shaft comes up (its door's label and prompt).
const SHAFT_PLACES: Dictionary = {
	"plaza": "the Gate Plaza", "reek": "the Reek", "grave": "Grave Row", "hungry": "the Hungry Quarter", "transit": "the Transit Yards",
	"approach": "the Palace Approach (the castle)",
}
const NPC_FIG: String = "Fig Sly"
const NPC_KESTREL: String = "Kestrel"
const NPC_HESPER: String = "Nurse Hesper Dray"
const NPC_FERN: String = "Old Fern"
const NPC_PELL: String = "Widow Pell"
const NPC_ROLLO: String = "Rollo Spokes"
const NPC_MARLO: String = "Chef Marlo"

const QUEST_BURIAL: String = "cap_burial"
const QUEST_WHEELS: String = "cap_wheels"
const QUEST_RECIPES: String = "cap_recipes"
const QUEST_UNTIDY: String = "cap_untidy"

## Counters / flags (quest objectives read these as Conditions).
const COUNTER_CHESTS: String = "cap_chests_opened"
const COUNTER_ENEMIES: String = "cap_enemies_defeated"
const COUNTER_DEFACED: String = "cap_defaced"
const COUNTER_RIFTS_SEALED: String = "cap_rifts_sealed"
const COUNTER_COMPLAINTS: String = "cap_complaints"
const COUNTER_WHEELS: String = "cap_wheels_freed"
const COUNTER_RECIPES: String = "cap_recipes_found"
const COUNTER_COMPOST: String = "cap_compost_rescued"
const FLAG_GATE_OPEN: StringName = &"cap_gate_open"
const FLAG_INSIDE: StringName = &"cap_inside"
const FLAG_TUNNEL_FOUND: StringName = &"cap_tunnel_found"
## Dec 16 (Part A2): Kestrel has told the player of the old service tunnel (her three patrols are beaten): from then on its mouth is pointed out.
const FLAG_TUNNEL_TOLD: StringName = &"cap_tunnel_told"
const TUNNEL_SPOT: String = "old_tunnels"
const QUEST_PATROLS: String = "cap_patrol_thinning"
const FLAG_HUB_KNOWN: StringName = &"cap_hub_known"
const FLAG_STAMP: StringName = &"cap_stamp_found"
const FLAG_LAID_TO_REST: StringName = &"cap_laid_to_rest"
const FLAG_CABLE_CUT: StringName = &"cap_cable_cut"
const FLAG_PASTE_SPOILED: StringName = &"cap_paste_spoiled"
const FLAG_SEED_FOUND: StringName = &"cap_seed_found"
const FLAG_SEED_PLANTED: StringName = &"cap_seed_planted"
const FLAG_CASTLE_ENTERED: StringName = &"cap_castle_entered"
## Set when Primm is defeated: the facade is down, the rifts are sealed, the citizens are free.
const FLAG_FREED: StringName = &"zone_final_completed"
## Fable big pass Nov 23: where Primm's cell stands in the Crease after his defeat, from the hideout's arrival point (22, 150): the
## east side of the hall, clear of the Rift Express (28, 146), the tunnel's mouth (39, 148) and Fig Sly's stall (31, 138).
const PRIMM_CELL_OFFSET: Vector3 = Vector3(14.0, 0.0, -5.0)
## The Rift Express's spot stays clear of the freed cast by this much.
const RIFT_CLEARANCE: float = 3.5
const SECRET_TUNNEL: String = "capital_old_joint_works"

## The correction fee charged when you wake at the hub.
const FEE: int = 20
## Rift damage per touch (small rifts, big rifts) and the seconds between touches.
const RIFT_DAMAGE: int = 1
const BIG_RIFT_DAMAGE: int = 2
const RIFT_COOLDOWN: float = 1.4

## Hidden chest rewards: id -> {gold, item, card, equipment}. Documented in docs/design/secrets.md - keep both in sync.
const CHEST_REWARDS: Dictionary = {
	"chest_wreck": {"gold": 60, "item": "power_wraps", "card": ""},
	"chest_rock": {"gold": 80, "item": "", "card": "G-26"},
	"chest_reek": {"gold": 40, "item": "healing_salve", "card": ""},
	"chest_crypt": {"gold": 90, "item": "", "card": "N-31"},
	"chest_cellar": {"gold": 70, "item": "hearty_pie", "card": ""},
	"chest_wheel": {"gold": 100, "item": "", "card": "B-31"},
	"chest_lane": {"gold": 120, "item": "vitality_charm", "card": ""},
	"chest_corner": {"gold": 50, "item": "ward_sigil", "card": ""},
	"chest_ward": {"gold": 150, "item": "", "card": "R-26"},
	# Polish round: the harder the chest is to reach, the better it pays (docs/design/secrets.md).
	"chest_facade_back": {"gold": 100, "card": "C-30"},
	"chest_facade_west": {"gold": 80, "item": "ward_sigil"},
	"chest_crease_e": {"gold": 60, "pack": "general_2"},
	"chest_crease_w": {"gold": 70, "item": "hearty_pie"},
	"chest_ward_n": {"gold": 120, "equipment": "cheaters_dice"},
	"chest_yard_corner": {"gold": 150, "cosmetic": "hat_bowler"},
}

## Propaganda that can be defaced (spot ids) and the small reward for each.
const DEFACE_REWARD: int = 12
const DEFACE_SPOTS: Array[String] = ["portrait_f1", "portrait_f2", "portrait_f3", "portrait_a1", "portrait_a2", "portrait_a3", "poster_f1", "poster_f2", "poster_a1"]

## The black market's items (id -> price).
const BLACK_MARKET_ITEMS: Dictionary = {
	"energy_draught": 90, "power_wraps": 25, "scroll_of_insight": 60, "firebrand_charm": 90,
	"vitality_charm": 120, "ward_sigil": 80, "binding_chains": 70, "summoning_charm": 110,
	"iron_ration": 60, "spice_pouch": 60, "bag_of_rubbish": 40, "blank_form": 60,
}

## Fable Nov 14 (Part 2): the black market's items as a shop stock (Fig Sly's "Items" shelf, and Dorrit's last stall before the castle).
static func black_market_items(vendor_name: String) -> ItemVendorData:
	var data: ItemVendorData = ItemVendorData.new()
	data.vendor_name = vendor_name
	for item_id: String in BLACK_MARKET_ITEMS.keys():
		data.add(item_id, int(BLACK_MARKET_ITEMS[item_id]))
	return data


## Pickups (id -> counter or flag they feed): each can be taken once, and the progress is saved.
const PICKUPS: Dictionary = {
	"recipe_1": "recipe", "recipe_2": "recipe", "recipe_3": "recipe",
	"heap_1": "compost", "heap_2": "compost", "heap_3": "compost",
	"stamp": "stamp", "seed": "seed",
}


static func secret_id(kind: String, id: String) -> String:
	return "cap_%s_%s" % [kind, id]


static func build_def() -> ZoneDef:
	var def: ZoneDef = ZoneDef.new()
	def.id = ID
	def.display_name = DISPLAY_NAME
	def.full_name = FULL_NAME
	def.music = &"capital"
	def.scene_path = "res://scenes/capital_zone.tscn"
	def.story_path = "res://data/story/capital_story.tres"
	def.fee = FEE
	def.fee_label = "Correction fee"
	def.wake_speaker = NPC_HESPER
	def.flag_quiz_done = &"cap_quiz_done"
	def.flag_quiz_passed = &"cap_quiz_passed"
	def.flag_puzzle_solved = &"cap_puzzle_solved"
	def.flag_mini_cleared = &"cap_mini_cleared"
	def.flag_minigame_first = &"cap_minigame_first"
	def.flag_met_prefix = "cap"
	def.counter_chests = COUNTER_CHESTS
	def.counter_enemies = COUNTER_ENEMIES
	def.secret_prefix = "cap_"
	def.chest_rewards = CHEST_REWARDS
	def.vendor_ids = CapitalContent.BLACK_MARKET_CARD_IDS
	def.vendor_name = "Fig Sly's Contraband & Curiosities"
	def.vendor_title = "Fig Sly's Contraband & Curiosities - the Black Market"
	def.vendor_screen_id = "VS-FIGSLY"
	def.quest_npc_names = [NPC_FERN, NPC_PELL, NPC_ROLLO, NPC_MARLO, NPC_KESTREL]
	def.mini = MiniDungeon.def_for(ID)
	def.ruler_name = Villain.display_name()
	def.ruler_tint = Color("c9a227")
	def.gloom_tint = Color(0.5, 0.46, 0.58)
	def.hub_anchor = "crease_spawn"
	# The freed leaders stand in the Crease once Primm has fallen (their dialogue is the story keys `freed_npc.<id>`).
	# Fable big pass Nov 23 (the owner: declutter the base after Primm, keep the rift clear, Primm behind bars): the six stood in one
	# row across the middle of the hall, Archdruid Compostella on the Rift Express's spot and Primm two steps from it. The four
	# leaders stand west of the map table now, the rift's side of the hall is empty, and Primm is in the cell in the east
	# (`PRIMM_CELL_OFFSET`, CAP-PROP-PRIMM-CELL; `CapitalScene._build_primm_cell`) with his guard beside the door.
	def.freed_npcs = [
		{"id": "heartlift", "npc_id": "NPC-FLEX", "sprite": "FLEX_FREED", "model": "Barbarian", "offset": Vector3(-10.0, 0.0, -3.5), "yaw": 180.0, "tint": Color(1.2, 0.9, 0.7), "scale": 1.9, "name": "Grandmaster Flex", "speaker": "Grandmaster Flex"},
		{"id": "grandchef", "npc_id": "NPC-ESCOFFINA", "model": "Rogue", "offset": Vector3(-6.5, 0.0, -2.7), "yaw": 180.0, "tint": Color(1.2, 1.1, 0.8), "scale": 1.5, "name": "The Grand Chef", "speaker": "The Grand Chef"},
		{"id": "agnes", "npc_id": "NPC-AGNES", "model": "Mage", "offset": Vector3(-3.2, 0.0, -3.4), "yaw": 180.0, "tint": Color(0.85, 0.75, 1.2), "scale": 1.5, "name": "Agnes Overdue", "speaker": "Agnes Overdue"},
		{"id": "compostella", "npc_id": "NPC-COMPOSTELLA", "model": "Mage", "offset": Vector3(1.0, 0.0, -3.8), "yaw": 180.0, "tint": Color(0.7, 1.1, 0.7), "scale": 1.6, "name": "Archdruid Compostella", "speaker": "Archdruid Compostella"},
		{"id": "primm", "npc_id": "NPC-PRIMM", "model": "Knight", "offset": PRIMM_CELL_OFFSET + Vector3(0.35, 0.0, 0.0), "yaw": 180.0, "tint": Color(0.72, 0.72, 0.8), "scale": 1.45, "name": "Primm, in his cell", "speaker": "Primm"},
		{"id": "primm_guard", "sprite": "CAPITAL_GUARD", "model": "Knight", "offset": PRIMM_CELL_OFFSET + Vector3(-3.5, 0.0, 1.2), "yaw": 150.0, "tint": Color(0.85, 0.85, 0.95), "scale": 1.5, "name": "Primm's Guard", "speaker": "Guard"},
	] as Array[Dictionary]
	def.npcs = [
		{"id": "wren", "npc_id": "NPC-WREN", "model": "Mage", "anchor": "wren", "yaw": 0.0, "tint": Color(0.85, 0.85, 1.1), "scale": 1.5},
		{"id": "fig", "npc_id": "V-FIGSLY", "model": "Rogue_Hooded", "anchor": "fig", "yaw": 0.0, "tint": Color(1.1, 0.9, 0.8), "scale": 1.5},
		{"id": "kestrel", "npc_id": "NPC-KESTREL", "model": "Rogue_Hooded", "anchor": "kestrel", "yaw": 90.0, "tint": Color(0.9, 1.0, 0.85), "scale": 1.4},
		{"id": "hesper", "sprite": "HESPER", "model": "Mage", "anchor": "heal", "yaw": 180.0, "tint": Color(1.1, 1.0, 0.95), "scale": 1.45},
		{"id": "fern", "npc_id": "NPC-FERN", "model": "Barbarian", "anchor": "fern", "yaw": 0.0, "tint": Color(0.8, 1.0, 0.7), "scale": 1.6},
		{"id": "pell", "npc_id": "NPC-PELL", "model": "Mage", "anchor": "pell", "yaw": 180.0, "tint": Color(0.75, 0.7, 0.95), "scale": 1.45},
		{"id": "rollo", "npc_id": "NPC-ROLLO", "model": "Barbarian", "anchor": "rollo", "yaw": 180.0, "tint": Color(1.2, 0.85, 0.7), "scale": 1.85},
		{"id": "marlo", "npc_id": "NPC-MARLO", "model": "Rogue", "anchor": "marlo", "yaw": 180.0, "tint": Color(1.1, 0.95, 0.7), "scale": 1.5},
		# Overnight Oct 31 - Nov 1 (answer 8): until the gate opens he paces a few steps either side of his post on his walk set (visual
		# only; his talk spot follows him), then comes back and faces the road.
		{"id": "spotless", "npc_id": "NPC-SPOTLESS", "model": "Knight", "anchor": "spotless", "yaw": 0.0, "tint": Color(0.9, 0.9, 1.0), "scale": 1.7,
			"pace": [Vector3(-1.8, 0.0, 0.5), Vector3.ZERO, Vector3(1.8, 0.0, 0.5), Vector3.ZERO], "pace_until_flag": str(FLAG_GATE_OPEN),
			"pace_sprite": "FOE_CAPTAIN_SPOTLESS"},
		{"id": "guard_height", "sprite": "CAPITAL_GUARD", "model": "Knight", "anchor": "guard_height", "yaw": 0.0, "tint": Color(0.85, 0.85, 0.95), "scale": 1.5},
		{"id": "guard_queue", "sprite": "CAPITAL_GUARD", "model": "Knight", "anchor": "guard_queue", "yaw": 0.0, "tint": Color(0.85, 0.85, 0.95), "scale": 1.5},
		{"id": "guard_in_1", "sprite": "CAPITAL_GUARD", "model": "Knight", "anchor": "guard_in_1", "yaw": 180.0, "tint": Color(0.85, 0.85, 0.95), "scale": 1.5},
		{"id": "guard_in_2", "sprite": "CAPITAL_GUARD", "model": "Knight", "anchor": "guard_in_2", "yaw": 180.0, "tint": Color(0.85, 0.85, 0.95), "scale": 1.5},
		# Fixes Oct 26: the clerk stands beside the booth's front, facing the plaza (he was inside the closed booth, out of sight)
		{"id": "exit_clerk", "sprite": "EXIT_CLERK", "model": "Rogue_Hooded", "anchor": "exit_booth", "offset": Vector3(-1.5, 0.0, 0.8), "yaw": 0.0, "tint": Color(0.9, 0.9, 0.9), "scale": 1.4},
		{"id": "patient", "sprite": "CITIZEN", "sprite_tint": Color(0.9, 0.9, 0.95), "model": "Rogue", "anchor": "ward_patient", "yaw": 180.0, "tint": Color(0.75, 0.75, 0.8), "scale": 1.4},
	]
	for index: int in range(1, 10):
		def.npcs.append({"id": "citizen_%d" % index, "npc_id": "NPC-CITIZEN", "model": "Rogue", "anchor": "citizen_%d" % index, "yaw": 180.0 if index % 2 == 0 else 0.0, "tint": Color(1.25, 1.1, 1.05), "scale": 1.4, "facade": true, "wander": true})
	(def.npcs[def.npcs.size() - 2] as Dictionary)["stroll_radius"] = 2.0  # Fable Nov 12d: citizen_8 (Corwin Bale) keeps out from behind the house east of him
	def.spots = _spots()
	def.poi_kinds = _poi_kinds()
	return def


static func _spots() -> Array[Dictionary]:
	var spots: Array[Dictionary] = []
	# The hub (the Crease).
	spots.append(_spot("wren", "Wren, Resistance Leader", "wren", Vector3(0, 0, 1.0), 1.8, "Talk", "zone", {"npc": "wren", "npc_id": "NPC-WREN", "speaker": "Wren", "act": "wren"}))
	spots.append(_spot("fig", "Fig Sly's Contraband & Curiosities", "fig", Vector3(0, 0, 1.0), 2.6, "Browse the black market", "vendor_npc", {"npc": "fig", "npc_id": "V-FIGSLY", "npc_name": NPC_FIG, "speaker": "Fig Sly"}))
	# Fable pass Nov 1 (Part 1, the designer: no healing after battles in freed zones, a full heal at the Crease): the nurse is the Capital's
	# healer, named like one on her label and the map (the spot was already a full heal; the critics never found it). `npc` makes her body
	# count for the E reach and gives her a floating name (a hero at her side got no prompt: the spot sat in front of her).
	spots.append(_spot("heal", "Nurse Hesper Dray, the Tea of Dissent", "heal", Vector3(0, 0, 1.0), TownScene.VENDOR_REACH, "Take a cup of Nurse Hesper's Tea of Dissent (full heal)", "heal", {"npc": "hesper"}))
	spots.append(_spot("ladder_up", "The Ladder (to the Reek)", "ladder_up", Vector3(0, 0, 0.0), 1.6, "Climb the ladder up to the Capital", "zone", {"act": "ladder"}))
	spots.append(_spot("tunnel_out", "The Old Joint Works Tunnel", "tunnel_out", Vector3(0, 0, 0.0), 1.8, "Crawl out through the tunnel to the Outskirts", "zone", {"act": "tunnel_out"}))
	# Fix pass Nov 7 (item 14, C5 F4): each Crease door names where it leads ("Shaft to the Palace Approach (the castle, the Gallery)").
	for destination: String in CapitalLayout.NETWORK_DESTINATIONS:
		var place: String = str(SHAFT_PLACES.get(destination, "the city"))
		spots.append(_spot("shaft_" + destination, "Shaft to %s" % place, "shaft_" + destination, Vector3(0, 0, -0.9), 1.5, "Take the service shaft to %s" % place, "zone", {"act": "shaft", "dest": destination}))
	# The Outskirts.
	spots.append(_spot("exit", "The Road Back to Crosspath", "exit", Vector3(0, 0, 0.0), 1.9, "Walk back to town", "exit"))
	spots.append(_spot("kestrel", "Kestrel, Resistance Scout", "kestrel", Vector3(0, 0, 1.0), 1.8, "Talk", "quest_npc", {"npc": "kestrel", "npc_id": "NPC-KESTREL", "npc_name": NPC_KESTREL, "speaker": "Kestrel"}))
	spots.append(_spot("old_tunnels", "The Old Service Tunnels", "old_tunnels", Vector3(0, 0, 0.0), 1.8, "Enter the Old Service Tunnels", "mini_dungeon", {"no_plate": true}))  # the tunnel mouth is the sign
	spots.append(_spot("spotless", "Captain Spotless", "spotless", Vector3(0, 0, 1.0), 1.9, "Talk", "zone", {"npc": "spotless", "npc_id": "NPC-SPOTLESS", "speaker": "Captain Spotless", "act": "spotless"}))
	spots.append(_spot("guard_height", "Gate Guard (Height Inspection)", "guard_height", Vector3(0, 0, 1.0), 1.7, "Talk", "zone", {"npc": "guard_height", "speaker": "Gate Guard", "act": "guard"}))
	spots.append(_spot("guard_queue", "Gate Guard (Queue Management)", "guard_queue", Vector3(0, 0, 1.0), 1.7, "Talk", "zone", {"npc": "guard_queue", "speaker": "Gate Guard", "act": "guard"}))
	spots.append(_spot("tunnel_in", "Collapsed Service Shaft", "tunnel_in", Vector3(0, 0, 0.0), 1.5, "Squeeze through the gap", "zone", {"act": "tunnel_in", "hidden": true}))
	# Checkpoint Plaza (inside the gate).
	spots.append(_spot("guard_in_1", "Gate Guard (Exit Control)", "guard_in_1", Vector3(0, 0, -1.0), 1.7, "Talk", "zone", {"npc": "guard_in_1", "speaker": "Gate Guard", "act": "guard"}))
	spots.append(_spot("guard_in_2", "Gate Guard (Exit Control)", "guard_in_2", Vector3(0, 0, -1.0), 1.7, "Talk", "zone", {"npc": "guard_in_2", "speaker": "Gate Guard", "act": "guard"}))
	spots.append(_spot("exit_booth", "The Exit Interview Booth", "exit_booth", Vector3(0, 0, 1.2), 1.8, "Request an exit permit", "zone", {"npc": "exit_clerk", "speaker": "Exit Clerk", "act": "exit_booth"}))
	spots.append(_spot("complaint_1", "The Anonymous Complaint Box", "complaint_1", Vector3(0, 0, 1.0), 1.5, "Submit an anonymous complaint", "zone", {"act": "complaint", "box": "1"}))
	spots.append(_spot("complaint_2", "The Anonymous Complaint Box", "complaint_2", Vector3(0, 0, 1.0), 1.5, "Submit an anonymous complaint", "zone", {"act": "complaint", "box": "2"}))
	spots.append(_spot("manhole", "A Suspicious Manhole", "manhole", Vector3(0, 0, 0.0), 1.5, "Knock three times", "zone", {"act": "manhole"}))
	# The Showcase Quarter.
	# Fix pass Nov 7 (owner decision D7): every citizen has a name of their own (CITIZEN_NAMES) on the label and over the lines.
	for index: int in range(1, 10):
		var citizen: String = citizen_name(index)
		spots.append(_spot("citizen_%d" % index, "%s, Citizen of Perfection" % citizen, "citizen_%d" % index, Vector3(0, 0, 1.0), 1.6, "Talk", "zone", {"npc": "citizen_%d" % index, "npc_id": "NPC-CITIZEN", "speaker": "A Perfectly Happy Citizen", "act": "citizen", "n": index}))
	# Fix pass Nov 7 (D7): the last shop before the castle.
	spots.append(_spot("last_shop", LAST_SHOP_NAME, "last_shop", Vector3(0, 0, 1.0), 1.8, "Stock up before the castle", "zone", {"act": "last_shop"}))
	for index: int in range(1, 5):
		spots.append(_spot("door_%d" % index, "A Perfect Front Door", "door_%d" % index, Vector3(0, 0, 0.0), 1.4, "Try the door", "zone", {"act": "door", "n": index}))
	for index: int in range(1, 4):
		spots.append(_spot("speaker_%d" % index, "A Cheerful Loudspeaker", "speaker_%d" % index, Vector3(0, 0, 0.8), 1.4, "Listen", "zone", {"act": "speaker", "n": index}))
	for portrait: String in DEFACE_SPOTS:
		if portrait.begins_with("poster_"):
			spots.append(_spot(portrait, "A Lost-Property Poster", portrait, Vector3(0, 0, 0.9), 1.4, "Correct the poster", "zone", {"act": "deface"}))
		else:
			spots.append(_spot(portrait, "A Portrait of His Perfection", portrait, Vector3(0, 0, 0.9), 1.4, "Deface the portrait", "zone", {"act": "deface"}))
	# The four districts: quest givers, quest objects.
	spots.append(_spot("fern", "Old Fern, Banished Composter", "fern", Vector3(0, 0, 1.0), 1.8, "Talk", "quest_npc", {"npc": "fern", "npc_id": "NPC-FERN", "npc_name": NPC_FERN, "speaker": "Old Fern"}))
	spots.append(_spot("pell", "Widow Pell", "pell", Vector3(0, 0, 1.0), 1.8, "Talk", "quest_npc", {"npc": "pell", "npc_id": "NPC-PELL", "npc_name": NPC_PELL, "speaker": "Widow Pell"}))
	spots.append(_spot("rollo", "Rollo Spokes", "rollo", Vector3(0, 0, 1.0), 1.9, "Talk", "quest_npc", {"npc": "rollo", "npc_id": "NPC-ROLLO", "npc_name": NPC_ROLLO, "speaker": "Rollo Spokes"}))
	spots.append(_spot("marlo", "Chef Marlo", "marlo", Vector3(0, 0, 1.0), 1.8, "Talk", "quest_npc", {"npc": "marlo", "npc_id": "NPC-MARLO", "npc_name": NPC_MARLO, "speaker": "Chef Marlo"}))
	spots.append(_spot("permit_window", "The Permit Office Window", "permit_window", Vector3(0, 0, 0.0), 1.7, "Apply for a burial permit", "zone", {"act": "permit"}))
	spots.append(_spot("pell_plot", "The Pell Family Plot", "pell_plot", Vector3(0, 0, 0.0), 1.7, "Lay Mr. Pell to rest", "zone", {"act": "plot"}))
	spots.append(_spot("sick_patch", "The Sick Patch", "sick_patch", Vector3(0, 0, 0.0), 1.7, "Plant the old seed", "zone", {"act": "patch"}))
	spots.append(_spot("dispenser", "The Perfect Nutrient Paste Dispenser", "dispenser", Vector3(0, 0, 0.0), 1.8, "Spoil the paste", "zone", {"act": "dispenser"}))
	spots.append(_spot("cable", "The Main Power Cable", "cable", Vector3(0, 0, 0.0), 1.8, "Cut the cable", "zone", {"act": "cable"}))
	for wheel: int in range(1, 4):
		spots.append(_spot("wheel_%d" % wheel, "Energy Wheel %d" % wheel, "wheel_%d" % wheel, Vector3(0, 0, 0.0), 2.0, "Talk to the wheel crew", "zone", {"act": "wheel", "n": wheel}))
	for pickup: String in PICKUPS.keys():
		spots.append(_spot("pickup_" + pickup, _pickup_title(pickup), pickup, Vector3.ZERO, 1.4, _pickup_prompt(pickup), "zone", {"act": "pickup", "pickup": pickup}))
	# Rifts: the seal stones of the sealable ones.
	for seal: String in ["out_a", "reek", "grave", "hungry", "approach_e"]:
		spots.append(_spot("seal_" + seal, "A Rift-Stone", "seal_" + seal, Vector3(0, 0, 0.0), 1.7, "Seal the rift", "zone", {"act": "seal", "rift": seal}))
	# Ward, castle.
	spots.append(_spot("ward_window", "The Spontaneity Permit Window", "ward_window", Vector3(0, 0, 1.0), 1.6, "Request a spontaneity permit", "zone", {"act": "ward_window"}))
	spots.append(_spot("ward_patient", "A Corrected Citizen", "ward_patient", Vector3(0, 0, 1.0), 1.6, "Talk", "zone", {"npc": "patient", "speaker": "Citizen 4471", "act": "patient"}))
	spots.append(_spot("castle_door", "Primm's Castle", "castle_door", Vector3(0, 0, 0.0), 2.4, "Enter Primm's Castle", "main_dungeon", {"no_plate": true}))  # the castle itself is the sign (G-03)
	return spots


static func _pickup_title(pickup: String) -> String:
	match _pickup_kind(pickup):
		"recipe":
			return "A Hidden Recipe Card"
		"compost":
			return "A Banished Compost Heap"
		"stamp":
			return "The Stamp of Final Approval"
	return "A Jar of Old Seed"


static func _pickup_prompt(pickup: String) -> String:
	match _pickup_kind(pickup):
		"recipe":
			return "Take the recipe card"
		"compost":
			return "Rescue the compost heap"
		"stamp":
			return "Take the stamp"
	return "Take the seed"


static func _pickup_kind(pickup: String) -> String:
	return str(PICKUPS.get(pickup, ""))


static func _poi_kinds() -> Dictionary:
	var kinds: Dictionary = {
		"wren": MapPoi.Kind.QUEST_GIVER, "fig": MapPoi.Kind.VENDOR, "last_shop": MapPoi.Kind.VENDOR, "heal": MapPoi.Kind.HEAL,
		"ladder_up": MapPoi.Kind.INTERACTABLE, "tunnel_out": MapPoi.Kind.INTERACTABLE, "exit": MapPoi.Kind.EXIT, "spotless": MapPoi.Kind.GATE,
		"exit_booth": MapPoi.Kind.INTERACTABLE, "complaint_1": MapPoi.Kind.INTERACTABLE, "complaint_2": MapPoi.Kind.INTERACTABLE,
		"fern": MapPoi.Kind.QUEST_GIVER, "pell": MapPoi.Kind.QUEST_GIVER, "rollo": MapPoi.Kind.QUEST_GIVER, "marlo": MapPoi.Kind.QUEST_GIVER,
		"permit_window": MapPoi.Kind.INTERACTABLE, "dispenser": MapPoi.Kind.INTERACTABLE, "cable": MapPoi.Kind.INTERACTABLE,
		"castle_door": MapPoi.Kind.DUNGEON, "ward_window": MapPoi.Kind.INTERACTABLE,
		"kestrel": MapPoi.Kind.QUEST_GIVER, "old_tunnels": MapPoi.Kind.MINI_DUNGEON,
	}
	for destination: String in CapitalLayout.NETWORK_DESTINATIONS:
		kinds["shaft_" + destination] = MapPoi.Kind.TRAVEL_PORTAL
	return kinds


static func _spot(id: String, title: String, anchor: String, offset: Vector3, radius: float, prompt: String, kind: String, extra: Dictionary = {}) -> Dictionary:
	var entry: Dictionary = {"id": id, "title": title, "anchor": anchor, "offset": offset, "radius": radius, "prompt": prompt, "kind": kind}
	entry.merge(extra)
	return entry


## The flag a Path quest sets when it is handed in: the story insight into Primm that Path's people gave you.
static func insight_flag(path_zone: String) -> StringName:
	return StringName("capital_insight_%s" % path_zone)
