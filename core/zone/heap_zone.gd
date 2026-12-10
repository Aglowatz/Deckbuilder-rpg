class_name HeapZone
extends RefCounted
## Constants and the `ZoneDef` of the Verdant Dump: the overgrown junkyard-farm zone that the town's Path of the
## Refusemancer leads to. The Refusemancers are druids responsible for waste removal and agriculture: they summon
## animals that eat the kingdom's garbage and turn it into fertilizer, and use magic to help crops grow. All text
## lives in `data/story/refusemancer_story.tres`. Pure data: nothing here touches `Session` (see `HeapInteractables`).

const ID: String = "refusemancer"
const DISPLAY_NAME: String = "The Verdant Dump"
const FULL_NAME: String = "The Verdant Dump (Refusemancer Country)"
const HUB_NAME: String = "The Compost Grange"

const NPC_MARIGOLD: String = "Brother Bramble"
const NPC_HOB: String = "Granny Gristle"
const NPC_WREN: String = "Billie Muckfoot"  # Overnight Oct 22: renamed (a name clash with Wren of the Crease); the spot id stays "wren"

const QUEST_HERD: String = "heap_herd"
const QUEST_FERT: String = "heap_fert"
const QUEST_DAM: String = "heap_dam"

## Counters / flags the zone sets (quest objectives and growth requirements read these as Conditions).
const COUNTER_CHESTS: String = "heap_chests_opened"
const COUNTER_ENEMIES: String = "heap_enemies_defeated"
const COUNTER_HERDED: String = "heap_herded"
const COUNTER_FERTILIZER: String = "heap_fertilizer_gathered"
const COUNTER_COMPOSTED: String = "heap_composted"
const COUNTER_HARVESTS: String = "heap_harvests"
const COUNTER_FEEDINGS: String = "heap_feedings"
const COUNTER_GROWN: String = "heap_things_grown"
const COUNTER_RIDES: String = "heap_rides"
const COUNTER_CHARGES: String = "heap_charges"
const COUNTER_SLIDES: String = "heap_slides"
const FLAG_QUIZ_DONE: StringName = &"heap_quiz_done"
const FLAG_QUIZ_PASSED: StringName = &"heap_quiz_passed"
const FLAG_PUZZLE_SOLVED: StringName = &"heap_puzzle_solved"
const FLAG_MINI_CLEARED: StringName = &"heap_mini_dungeon_cleared"
const FLAG_SORT_FIRST: StringName = &"heap_sort_first_clear"

## Falling into the compost pit or the recycling stream: respawn at the last safe spot and lose this much HP.
const HAZARD_DAMAGE: int = 1

## Stock items scattered around the zone (id -> display name). Picking one up adds one to the stock
## (`stock_key`); each can be picked up once per visit. Beans grow bridges and beanstalks, fertilizer feeds the crop
## plots, junk goes in the compost bin and the animal trough.
const PICKUPS: Dictionary = {
	"bean_1": "Magic Bean",
	"bean_2": "Magic Bean",
	"bean_3": "Magic Bean",
	# Dec 9 night (Part B8): one bean for each of the four sprout mounds, and a spare (there were three beans for four mounds)
	"bean_4": "Magic Bean",
	"bean_5": "Magic Bean",
	"fert_1": "Sack of Fertilizer",
	"fert_2": "Sack of Fertilizer",
	"fert_3": "Sack of Fertilizer",
	"junk_1": "Pile of Good Junk",
	"junk_2": "Pile of Good Junk",
	"junk_3": "Pile of Good Junk",
}

## Rewards of the hidden chests: id -> {gold, item, card, equipment}. Documented in docs/design/secrets.md - keep
## both in sync.
const CHEST_REWARDS: Dictionary = {
	"chest_fridge": {"gold": 40, "item": "", "card": "", "cosmetic": "hat_leaf_crown"},
	"chest_compost": {"gold": 25, "item": "healing_salve", "card": ""},
	"chest_peak_a": {"gold": 0, "item": "", "card": "R-26"},
	"chest_hay": {"gold": 30, "item": "scroll_of_insight", "card": ""},
	"chest_log": {"gold": 60, "item": "energy_draught", "card": ""},
	"chest_peak_b": {"gold": 20, "item": "", "card": "R-09"},
	"chest_car": {"gold": 90, "item": "firebrand_charm", "card": ""},
	"chest_barn": {"gold": 50, "item": "vitality_charm", "card": ""},
	# Polish round: the harder the chest is to reach, the better it pays (docs/design/secrets.md).
	"chest_peak_c": {"gold": 70, "pack": "gilded_refusemancer"},
	"chest_peak_d": {"gold": 60, "card": "R-28"},
	"chest_scree_ne": {"gold": 50, "equipment": "big_brain_beret"},
	"chest_corner_nw": {"gold": 90, "item": "hearty_pie"},
	"chest_back_edge": {"gold": 0, "pack": "path_refusemancer"},
	"chest_thicket_s": {"gold": 40, "item": "healing_salve"},
	# Fable Nov 14 (Part 3.4): the treasure field across the scree (mount only). Worth the trip: about four ordinary chests' gold each, plus
	# a high-shelf item, a Gilded Pack or a piece of gear ("or_item": what the chest holds instead when the hero already owns the piece).
	"chest_field_a": {"gold": 250, "item": "summoning_charm", "title": "Treasure chest"},
	"chest_field_b": {"gold": 200, "pack": "gilded_refusemancer", "title": "Treasure chest"},
	"chest_field_c": {"gold": 300, "equipment": "sucker_punch_mitts", "or_item": "binding_chains", "title": "Treasure chest"},
	"chest_field_d": {"gold": 350, "item": "ward_sigil", "title": "Treasure chest"},
}


static func stock_key(kind: String) -> String:
	return "heap_stock_" + kind


## "bean_2" -> "bean": pickups of one kind share a stock.
static func pickup_kind(pickup_id: String) -> String:
	return pickup_id.split("_")[0]


static func build_def() -> ZoneDef:
	var def: ZoneDef = ZoneDef.new()
	def.id = ID
	def.display_name = DISPLAY_NAME
	def.full_name = FULL_NAME
	def.music = &"heap"
	def.scene_path = "res://scenes/heap_zone.tscn"
	def.story_path = "res://data/story/refusemancer_story.tres"
	def.fee = 20
	def.fee_label = "Mucking-out fee"
	def.wake_speaker = "Granny Gristle"
	def.flag_quiz_done = FLAG_QUIZ_DONE
	def.flag_quiz_passed = FLAG_QUIZ_PASSED
	def.flag_puzzle_solved = FLAG_PUZZLE_SOLVED
	def.flag_mini_cleared = FLAG_MINI_CLEARED
	def.flag_minigame_first = FLAG_SORT_FIRST
	def.flag_met_prefix = "heap"
	def.counter_chests = COUNTER_CHESTS
	def.counter_enemies = COUNTER_ENEMIES
	def.secret_prefix = "heap_"
	def.chest_rewards = CHEST_REWARDS
	def.vendor_ids = ZoneCards.HEAP_VENDOR_IDS
	def.vendor_name = "Gristle's Grange"
	def.vendor_title = "Granny Gristle's Compost Grange - Refusemancer Issue"
	def.vendor_screen_id = "VS-GRISTLE"
	def.puzzle_kind = "chest"
	def.puzzle_equipment_id = "seed_satchel"
	def.minigame_kind = "sort"
	def.quest_npc_names = [NPC_MARIGOLD, NPC_HOB, NPC_WREN]
	def.ruler_name = "The Rot"
	def.ruler_tint = Color("5a2f6e")
	# Fable Nov 15b (Part 3): the default offset (-9, 0, 3) put the statue at (41, 129), inside the Rift Station at (42, 130): the pillar
	# of light shone through the stone figure. It stands on open grass north-west of the plaza's middle now, at (44.5, 126.5), clear of the greenhouse front.
	def.statue_offset = Vector3(-5.5, 0.0, 0.5)
	def.gloom_tint = Color(0.52, 0.4, 0.62)
	def.freed_npcs = [
		{"id": "compostella", "npc_id": "NPC-COMPOSTELLA", "model": "Mage", "offset": Vector3(0.0, 0.0, 7.0), "yaw": 180.0, "tint": Color(0.7, 1.0, 0.7), "scale": 1.2, "name": "Archdruid Compostella", "speaker": "Archdruid Compostella"},
	]
	def.mini = _mini_def()
	def.npcs = [
		{"id": "marigold", "npc_id": "NPC-BRAMBLE", "model": "Mage", "anchor": "marigold", "yaw": 0.0, "tint": Color(0.75, 1.2, 0.75), "scale": 1.7, "hat": "wreath"},
		{"id": "hob", "npc_id": "V-GRISTLE", "model": "Barbarian", "anchor": "hob", "yaw": 200.0, "tint": Color(1.15, 0.95, 0.7), "scale": 1.55, "hat": "straw"},
		{"id": "wren", "sprite": "MUCKFOOT", "model": "Rogue", "anchor": "wren", "yaw": 90.0, "tint": Color(0.85, 1.05, 0.8), "scale": 1.45, "hat": "cap"},
		{"id": "quiz", "npc_id": "NPC-THISTLEWICK", "model": "Mage", "anchor": "quiz", "yaw": 180.0, "tint": Color(1.1, 1.2, 0.8), "scale": 1.5, "hat": "wreath"},
		{"id": "minigame", "npc_id": "NPC-RHONDA", "model": "Knight", "anchor": "minigame", "yaw": 180.0, "tint": Color(0.7, 0.85, 1.3), "scale": 1.6, "hat": "ribbon"},
		{"id": "sorrel", "sprite": "SORREL", "model": "Mage", "anchor": "sorrel", "yaw": 180.0, "tint": Color(0.7, 1.1, 0.85), "scale": 1.55, "hat": "wreath"},
	]
	def.spots = [
		_spot("marigold", "Brother Bramble, Warden of the Stream", "marigold", Vector3(0, 0, 1.0), 1.8, "Talk", "quest_npc", {"npc": "marigold", "npc_id": "NPC-BRAMBLE", "npc_name": NPC_MARIGOLD, "speaker": "Brother Bramble"}),
		_spot("hob", "Granny Gristle's Compost Grange", "hob", Vector3(-1.6, 0, 0.2), 1.9, "Talk", "vendor_npc", {"npc": "hob", "npc_id": "V-GRISTLE", "npc_name": NPC_HOB, "speaker": "Granny Gristle"}),
		_spot("wren", "Billie Muckfoot, Animal Handler", "wren", Vector3(0.9, 0, 0), 1.7, "Talk", "quest_npc", {"npc": "wren", "npc_name": NPC_WREN, "speaker": "Billie Muckfoot"}),
		_spot("heal", "The Harvest Meal", "heal", Vector3(0, 0, 1.6), 1.9, "Sit down to a fresh harvest meal (full heal)", "heal"),
		_spot("exit", "Back to Town", "exit", Vector3(0, 0, -0.8), 1.8, "Walk back down to town", "exit"),
		_spot("mini_dungeon", "The Landfill Depths", "mini_dungeon", Vector3(0, 0, 1.6), 1.8, "Climb into the landfill", "mini_dungeon", {"no_plate": true}),
		_spot("main_dungeon", "The Rotheart", "main_dungeon", Vector3(0, 0, 1.4), 2.0, "Descend into the Rotheart", "main_dungeon", {"no_plate": true}),
		_spot("puzzle", "The Gardeners' Chest", "puzzle", Vector3(0, 0, 1.4), 1.9, "Open the chest", "reward_chest"),  # Fable Nov 16c: the Seed Shrine garden is gone; its reward is in a chest here
		_spot("quiz", "Druid Thistlewick, Keeper of the Dump", "quiz", Vector3(0.9, 0, 0), 1.8, "Talk", "quiz", {"npc": "quiz", "npc_id": "NPC-THISTLEWICK", "speaker": "Druid Thistlewick"}),
		_spot("minigame", "Recycle Rhonda, Fair Judge", "minigame", Vector3(0, 0, 1.2), 1.9, "Talk", "minigame", {"npc": "minigame", "npc_id": "NPC-RHONDA", "speaker": "Recycle Rhonda"}),
		_spot("compost_bin", "The Compost Bin", "compost_bin", Vector3(0, 0, 1.6), 1.8, "Compost some junk", "zone"),
		_spot("shrine", "The Druid Shrine", "shrine", Vector3(0, 0, 1.8), 1.9, "Kneel at the shrine", "zone"),
		_spot("trough", "The Feeding Trough", "trough", Vector3(0, 0, 1.4), 1.8, "Feed the animals", "zone"),
		_spot("stable_1", "Boris the Giant Boar (Stable)", "stable_1", Vector3(0, 0, 1.8), 1.9, "Mount the boar", "zone", {"stable": "boar"}),
		_spot("stable_2", "Gideon the Giant Goat (Stable)", "stable_2", Vector3(0, 0, 1.8), 1.9, "Mount the goat", "zone", {"stable": "goat"}),
	]
	def.poi_kinds = {
		"marigold": MapPoi.Kind.QUEST_GIVER, "hob": MapPoi.Kind.VENDOR, "wren": MapPoi.Kind.QUEST_GIVER,
		"heal": MapPoi.Kind.HEAL, "exit": MapPoi.Kind.EXIT, "mini_dungeon": MapPoi.Kind.MINI_DUNGEON,
		"main_dungeon": MapPoi.Kind.DUNGEON, "puzzle": MapPoi.Kind.INTERACTABLE, "quiz": MapPoi.Kind.QUIZ,
		"minigame": MapPoi.Kind.MINIGAME, "compost_bin": MapPoi.Kind.INTERACTABLE,
		"shrine": MapPoi.Kind.INTERACTABLE, "trough": MapPoi.Kind.INTERACTABLE,
		"stable_1": MapPoi.Kind.STABLE, "stable_2": MapPoi.Kind.STABLE,
	}
	# Things that grow (vine bridges, beanstalk ladders), crop plots, escaped animals, pickups.
	for growth: HeapGrowth.Growth in HeapGrowth.all():
		def.spots.append(_spot("grow_" + growth.id, growth.title, growth.anchor, Vector3(0, 0, 1.4), 1.9, "Grow it", "zone", {"grow": growth.id}))
		def.poi_kinds["grow_" + growth.id] = MapPoi.Kind.GROWTH
		if growth.kind == "ladder":
			def.spots.append(_spot("down_" + growth.id, "Beanstalk (climb down)", growth.id + "_top", Vector3(0, 0, 0.0), 1.5, "Climb down the beanstalk", "zone", {"climb_down": growth.id}))
	for plot: int in range(1, HeapGrowth.CROP_PLOTS + 1):
		def.spots.append(_spot("crop_%d" % plot, "Crop Plot %d" % plot, "crop_%d" % plot, Vector3(0, 0, 1.2), 1.5, "Plant a crop", "zone", {"crop": plot}))
	for animal: int in range(1, HeapGrowth.ESCAPED_ANIMALS + 1):
		def.spots.append(_spot("animal_%d" % animal, "An Escaped Animal", "animal_%d" % animal, Vector3(0, 0, 1.3), 1.6, "Shoo it back to the pen", "zone", {"animal": animal}))
	for pickup_id: String in PICKUPS.keys():
		def.spots.append(_spot("pickup_" + pickup_id, str(PICKUPS[pickup_id]), "pickup_" + pickup_id, Vector3.ZERO, 1.4, "Pick up the %s" % str(PICKUPS[pickup_id]), "zone", {"pickup": pickup_id}))
	return def


static func _spot(id: String, title: String, anchor: String, offset: Vector3, radius: float, prompt: String, kind: String, extra: Dictionary = {}) -> Dictionary:
	var entry: Dictionary = {"id": id, "title": title, "anchor": anchor, "offset": offset, "radius": radius, "prompt": prompt, "kind": kind}
	entry.merge(extra)
	return entry


## The zone's side dungeon (S-BEEF, S-NECRO...): everything comes from the dungeon list through `MiniDungeon.def_for`.
static func _mini_def() -> ZoneDef.MiniDef:
	return MiniDungeon.def_for(ID)
