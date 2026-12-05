class_name GainlandsZone
extends RefCounted
## Constants and the `ZoneDef` of the Gainlands: the big, bright Beefcake zone that the town's
## road out of town leads to. The Beefcakes are huge, muscular people responsible for energy (pushing
## mills, running giant hamster wheels) and transportation (throwing people across distances,
## physically ripping open portals). All text lives in `data/story/gainlands_story.tres`.

const ID: String = "beefcake"
const DISPLAY_NAME: String = "The Gainlands"
const FULL_NAME: String = "The Gainlands (Beefcake Country)"
const HUB_NAME: String = "The Swole Station"

const NPC_BRENDA: String = "Old Man Mountain"
const NPC_GUS: String = "Foreman Gus"
const NPC_TONY: String = "Coach Brutus Benchley"

const QUEST_POWER: String = "gain_power"
const QUEST_SPOT_ME: String = "gain_spot_me"
const QUEST_LANES: String = "gain_lanes"

## Counters / flags the zone sets (quest objectives and travel locks read these as Conditions).
const COUNTER_CHESTS: String = "gain_chests_opened"
const COUNTER_ENEMIES: String = "gain_enemies_defeated"
const COUNTER_SHAKES: String = "gain_shakes_bought"
const COUNTER_FLEXES: String = "gain_flexes"
const FLAG_QUIZ_DONE: StringName = &"gain_quiz_done"
const FLAG_QUIZ_PASSED: StringName = &"gain_quiz_passed"
const FLAG_PUZZLE_SOLVED: StringName = &"gain_puzzle_solved"
const FLAG_MINI_CLEARED: StringName = &"gain_mini_dungeon_cleared"
## The locked trailhead gate to Mount Swolympus (the end-game climb S-BEEF, GC-11 / SR-4 / Gainlands v2): the spot id and anchor name, and what the HUD prompt
## says at it (a padlock board on the gate, no "coming soon"; the unlock condition is an open question, GL2-F2).
const SWOLYMPUS_GATE: String = "swolympus_gate"
const SWOLYMPUS_GATE_PROMPT: String = "Mount Swolympus (sealed)"
## Fix pass Nov 4 (B), Part 1.2: Mount Swolympus opens after Primm falls and Old Man Mountain's "Only the Worthy..." is handed in (S-BEEF unlocked).
## The trail spot at the ridge's far end enters S-BEEF; FLAG_SWOLYMPUS_SEEN is set once the hero has watched the gate open.
const SWOLYMPUS_DUNGEON: String = "S-BEEF"
const SWOLYMPUS_TRAIL: String = "swolympus_trail"
const FLAG_SWOLYMPUS_SEEN: StringName = &"swolympus_gate_opened"
const FLAG_REPS_FIRST: StringName = &"gain_reps_first_clear"
const FLAG_WHEEL_POWERED: StringName = &"gain_wheel_powered"
const FLAG_SPOTTED: StringName = &"gain_spotted_gary"

## Falling off an island: respawn at the last safe spot and lose this much zone HP.
const FALL_DAMAGE: int = 1

## Rewards of the hidden chests: id -> {gold, item, card, equipment}. Documented in
## docs/design/secrets.md - keep both in sync.
const CHEST_REWARDS: Dictionary = {
	"chest_ground_0": {"gold": 40, "item": "", "card": "", "cosmetic": "cloak_tattered"},
	"chest_ground_1": {"gold": 20, "item": "healing_salve", "card": ""},
	"chest_ground_2": {"gold": 0, "item": "", "card": "B-04"},
	"chest_pec": {"gold": 60, "item": "scroll_of_insight", "card": ""},
	"chest_delt": {"gold": 0, "item": "", "card": "B-24"},
	"chest_glute": {"gold": 90, "item": "energy_draught", "card": ""},
	"chest_calf": {"gold": 50, "item": "vitality_charm", "card": "B-21"},
	# Polish round: the harder the chest is to reach, the better it pays (docs/design/secrets.md).
	"chest_pec_2": {"gold": 80, "item": "reckless_tonic"},
	"chest_delt_2": {"gold": 40, "card": "B-28"},
	"chest_glute_2": {"gold": 60, "pack": "gilded_beefcake"},
	"chest_calf_2": {"gold": 100, "equipment": "hover_boots"},
	"chest_ground_3": {"gold": 50, "item": "energy_draught"},
	"chest_ground_4": {"gold": 30, "pack": "path_beefcake"},
}


static func build_def() -> ZoneDef:
	var def: ZoneDef = ZoneDef.new()
	def.id = ID
	def.display_name = DISPLAY_NAME
	def.full_name = FULL_NAME
	def.music = &"gainlands"
	def.scene_path = "res://scenes/gainlands_zone.tscn"
	def.story_path = "res://data/story/gainlands_story.tres"
	def.fee = 20
	def.fee_label = "Protein tab"
	def.wake_speaker = "Old Man Mountain"
	def.flag_quiz_done = FLAG_QUIZ_DONE
	def.flag_quiz_passed = FLAG_QUIZ_PASSED
	def.flag_puzzle_solved = FLAG_PUZZLE_SOLVED
	def.flag_mini_cleared = FLAG_MINI_CLEARED
	def.flag_minigame_first = FLAG_REPS_FIRST
	def.flag_met_prefix = "gain"
	def.counter_chests = COUNTER_CHESTS
	def.counter_enemies = COUNTER_ENEMIES
	def.secret_prefix = "gain_"
	def.chest_rewards = CHEST_REWARDS
	def.vendor_ids = ZoneCards.GAINLANDS_VENDOR_IDS
	def.vendor_name = "Benchley's"
	def.vendor_title = "Benchley's Protein & Pasteboard - Beefcake Issue"
	def.vendor_screen_id = "VS-BENCHLEY"
	def.puzzle_kind = "chest"
	def.puzzle_equipment_id = "swole_belt"
	def.minigame_kind = "reps"
	def.quest_npc_names = [NPC_BRENDA, NPC_GUS, NPC_TONY]
	def.ruler_name = "Chancellor Clench"
	def.ruler_tint = Color("8a1f1f")
	def.gloom_tint = Color(0.5, 0.52, 0.58)
	# Gainlands v2: the ruler's statue and banners stand in the plaza's free south-west corner beside the gateway (the square's middle is open, its edges taken)
	def.statue_offset = Vector3(-6.5, 0.0, 6.0)
	def.banner_offsets = [Vector3(-10.5, 0.0, 7.5), Vector3(9.5, 0.0, 8.5)] as Array[Vector3]
	def.freed_npcs = [
		{"id": "heartlift", "npc_id": "NPC-FLEX", "sprite": "FLEX_FREED", "model": "Barbarian", "offset": Vector3(0.0, 0.0, 7.0), "yaw": 180.0, "tint": Color(1.0, 0.85, 0.7), "scale": 2.1, "name": "Grandmaster Flex", "speaker": "Grandmaster Flex"},
	]
	def.mini = _mini_def()
	def.npcs = [
		{"id": "brenda", "npc_id": "NPC-MOUNTAIN", "model": "Barbarian", "anchor": "brenda", "yaw": 0.0, "tint": Color(1.0, 0.75, 0.85), "scale": 1.5, "blocker": 0.6},  # a yeti: drawn 1.5x the hero (NpcSprites.HEIGHT_OVERRIDES)
		{"id": "gus", "sprite": "GUS", "model": "Rogue_Hooded", "anchor": "gus", "yaw": 220.0, "tint": Color(1.0, 0.9, 0.6), "scale": 1.15},
		{"id": "tony", "npc_id": "V-BENCHLEY", "model": "Barbarian", "anchor": "tony", "yaw": 200.0, "tint": Color(0.8, 0.9, 1.0), "scale": 1.9},
		{"id": "quiz", "npc_id": "NPC-PUMP", "model": "Mage", "anchor": "quiz", "yaw": 90.0, "tint": Color(0.85, 0.95, 1.0), "scale": 1.1},
		{"id": "minigame", "npc_id": "NPC-THUNDERABS", "model": "Rogue", "anchor": "minigame", "yaw": 180.0, "tint": Color(1.0, 0.45, 0.85), "scale": 1.1},
		# Fixes Oct 25, Part 2: a Beefcake gym attendant at the hall's entrance with passing lines (story key `ambient.gym_attendant`, `.freed` once free)
		{"id": "gym_attendant", "sprite": "GYM_ATTENDANT", "model": "Barbarian", "anchor": "gym_attendant", "yaw": 330.0, "tint": Color(1.0, 0.82, 0.72), "scale": 1.45, "anim": "Cheer", "lines": "ambient.gym_attendant"},
		{"id": "gary", "sprite": "GARY", "model": "Barbarian", "anchor": "spot_me", "yaw": 200.0, "tint": Color(0.9, 1.0, 0.8), "scale": 1.4, "anim": "Lie_Idle", "still": true},  # Dec 5: stuck under his barbell, on his bench: he never turns
	]
	def.spots = [
		_spot("brenda", "Old Man Mountain, Hermit of the Swole Station", "brenda", Vector3(0, 0, 1.5), 2.0, "Talk", "quest_npc", {"npc": "brenda", "npc_id": "NPC-MOUNTAIN", "npc_name": NPC_BRENDA, "speaker": "Old Man Mountain"}),
		_spot("gus", "Foreman Gus, Wheel Wrangler", "gus", Vector3(0.9, 0, 0), 1.6, "Talk", "quest_npc", {"npc": "gus", "npc_name": NPC_GUS, "speaker": "Foreman Gus"}),
		_spot("tony", "Benchley's Protein & Pasteboard", "tony", Vector3(-0.8, 0, 0.5), 1.8, "Talk", "vendor_npc", {"npc": "tony", "npc_id": "V-BENCHLEY", "npc_name": NPC_TONY, "speaker": "Coach Brutus Benchley"}),
		_spot("heal", "Cooldown Hot Tub", "heal", Vector3(0, 0, 1.6), 1.9, "Soak in the tub (full heal)", "heal"),
		_spot("exit", "Back to Town", "exit", Vector3(0, 0, -0.8), 1.8, "Walk back down to town", "exit"),
		_spot("mini_dungeon", "The Iron Cave", "mini_dungeon", Vector3(0, 0, 0.8), 1.7, "Enter the Iron Cave: leg day", "mini_dungeon", {"no_plate": true}),  # S-IRON, open from the start (Gainlands v2, Part F); its icon board, not lettering
		_spot("main_dungeon", "The House of Gains", "main_dungeon", Vector3(0, 0, 0.6), 2.0, "Enter the House of Gains", "main_dungeon", {"no_plate": true}),  # the fortress gate carries an icon board, not lettering (GC-10)
		_spot(SWOLYMPUS_TRAIL, "The Ascent of Mount Swolympus", "swolympus_foot", Vector3(0, 0, 0), 2.0, "Climb Mount Swolympus", "zone", {"no_plate": true}),  # Fix pass Nov 4 (B): S-BEEF, reached along the ridge once the gate is open
		_spot(SWOLYMPUS_GATE, "Mount Swolympus", SWOLYMPUS_GATE, Vector3(-1.8, 0, 1.8), 2.2, SWOLYMPUS_GATE_PROMPT, "zone", {"no_plate": true}),  # the locked trailhead gate (sealed): a closed arch with its own banners, no lettering, nothing walkable behind it (SR-4)
		_spot("puzzle", "The Grid Crew's Strongbox", "puzzle", Vector3(0, 0, 1.0), 1.8, "Open the strongbox", "reward_chest"),  # Fable Nov 16c: the hamster-wheel puzzle is gone; its reward is in a chest here
		_spot("quiz", "Professor Pump, Beefcake Scholar", "quiz", Vector3(0.9, 0, 0), 1.7, "Talk", "quiz", {"npc": "quiz", "npc_id": "NPC-PUMP", "speaker": "Professor Pump"}),
		_spot("minigame", "Chet Thunderabs, 3 AM Fitness Host", "minigame", Vector3(0, 0, 1.0), 1.8, "Talk", "minigame", {"npc": "minigame", "npc_id": "NPC-THUNDERABS", "speaker": "Chet Thunderabs"}),
		_spot("protein_stand", "Protein Shake Stand", "protein_stand", Vector3(0, 0, 1.2), 1.7, "Buy a mystery shake (10 gold)", "zone"),
		# Overnight Nov 10-11 (Part 2.2, the wayfinding critic): reach 1.5 -> 2.4 m - it stood 2.1-2.5 m from the mirror three times with no prompt
		_spot("flex_mirror", "Flex Mirror", "flex_mirror", Vector3(0.9, 0, 0), 2.4, "Flex at the mirror", "zone"),
		_spot("flex_mirror_pec", "Flex Mirror (Pec Perch)", "flex_mirror_pec", Vector3(0.9, 0, 0), 2.4, "Flex at the mirror", "zone"),
		_spot("spot_me", "Gary, Currently Under a Barbell", "spot_me", Vector3(0.9, 0, 0), 1.7, "Talk", "zone", {"npc": "gary"}),
		_spot("run_wheel", "Colossal Hamster Wheel", "run_wheel", Vector3.ZERO, 1.8, "Run the wheel", "zone"),
		_spot("shrine", "Pump Shrine", "shrine", Vector3.ZERO, 1.6, "Make an offering at the Pump Shrine", "shrine"),  # kept from the Proving Grounds (SR-7): one card from the zone table, once
	]
	def.poi_kinds = {
		"brenda": MapPoi.Kind.QUEST_GIVER, "gus": MapPoi.Kind.QUEST_GIVER, "tony": MapPoi.Kind.VENDOR,
		"heal": MapPoi.Kind.HEAL, "exit": MapPoi.Kind.EXIT, "mini_dungeon": MapPoi.Kind.MINI_DUNGEON,  # the Iron Cave (S-IRON) is open from the start
		"main_dungeon": MapPoi.Kind.DUNGEON, "puzzle": MapPoi.Kind.INTERACTABLE, "quiz": MapPoi.Kind.QUIZ,
		"minigame": MapPoi.Kind.MINIGAME, "protein_stand": MapPoi.Kind.INTERACTABLE,
		"flex_mirror": MapPoi.Kind.INTERACTABLE, "flex_mirror_pec": MapPoi.Kind.INTERACTABLE,
		"spot_me": MapPoi.Kind.INTERACTABLE, "run_wheel": MapPoi.Kind.INTERACTABLE, "shrine": MapPoi.Kind.INTERACTABLE,
	}
	# The thrower / portal-ripper Beefcakes: one NPC and one spot each (handled by GainlandsScene).
	for point: GainlandsTravel.Point in GainlandsTravel.points():
		# Big Hurl's painted set for every thrower, Rip Tearson's for every portal ripper (`sprite` keys of the SpriteLibrary; the Barbarian model is the fallback).
		def.npcs.append({"id": point.id, "model": "Barbarian", "anchor": point.anchor, "yaw": 180.0, "tint": point.tint, "scale": 1.7, "sprite": "HURL" if point.kind == "throw" else "RIP"})
		var verb: String = "Get thrown" if point.kind == "throw" else "Step through"
		def.spots.append(_spot("travel_" + point.id, point.title, point.anchor, Vector3(0, 0, 1.1), 1.9, verb, "zone", {"npc": point.id, "travel": point.id}))
	return def


static func _spot(id: String, title: String, anchor: String, offset: Vector3, radius: float, prompt: String, kind: String, extra: Dictionary = {}) -> Dictionary:
	var entry: Dictionary = {"id": id, "title": title, "anchor": anchor, "offset": offset, "radius": radius, "prompt": prompt, "kind": kind}
	entry.merge(extra)
	return entry


## The zone's side dungeon (S-BEEF, S-NECRO...): everything comes from the dungeon list through `MiniDungeon.def_for`.
static func _mini_def() -> ZoneDef.MiniDef:
	return MiniDungeon.def_for(ID)
