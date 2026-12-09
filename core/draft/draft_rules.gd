class_name DraftRules
extends RefCounted
## Draft mode, Phase 1 (docs/design/draft_mode.md): every number of the mode, read from data/draft/draft_rules.json so the owner can
## tune them without touching code (the picks, the rarity slots, where the equipment and item picks fall, the reroll, the deck, the
## run's end, the fee, the ban lists, the rewards).

const PATH: String = "res://data/draft/draft_rules.json"
const CARD_RARITY_KEYS: Array[String] = ["common", "uncommon", "epic", "legendary"]

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		var file: FileAccess = FileAccess.open(PATH, FileAccess.READ)
		if file != null:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				_data = parsed as Dictionary
	return _data


## Tests only: drop the cache (after a test changed a value).
static func reload() -> void:
	_data = {}


static func number(key: String, fallback: int) -> int:
	return int(data().get(key, fallback))


static func card_picks() -> int:
	return number("card_picks", 25)


static func options() -> int:
	return number("options_per_pick", 3)


static func high_rarity_every() -> int:
	return number("high_rarity_every", 5)


static func rerolls() -> int:
	return number("rerolls", 1)


static func deck_cards() -> int:
	return number("deck_drafted_cards", 20)


static func deck_basics() -> int:
	return number("deck_basic_infrastructure", 15)


static func wins_to_finish() -> int:
	return number("wins_to_finish", 3)


static func losses_to_finish() -> int:
	return number("losses_to_finish", 2)


static func entry_fee() -> int:
	return number("entry_fee", 100)


static func first_attempt_free() -> bool:
	return bool(data().get("first_attempt_free", true))


static func item_slots() -> int:
	return number("item_slots", 2)


static func fit_weight() -> float:
	return float(data().get("fit_weight", 2.0))


static func int_list(key: String) -> Array[int]:
	var result: Array[int] = []
	for value: Variant in data().get(key, []) as Array:
		result.append(int(value))
	return result


static func banned(key: String) -> Dictionary:
	var result: Dictionary = {}
	for value: Variant in data().get(key, []) as Array:
		result[str(value)] = true
	return result


## The weight of a card rarity on an ordinary pick, or on a high-rarity pick.
static func card_weight(rarity: CardEnums.Rarity, high: bool) -> float:
	var table: Dictionary = data().get("high_rarity_weights" if high else "rarity_weights", {}) as Dictionary
	return float(table.get(CARD_RARITY_KEYS[clampi(int(rarity), 0, 3)], 0.0))


static func equipment_weight(rarity: EquipmentData.Rarity) -> float:
	var table: Dictionary = data().get("equipment_rarity_weights", {}) as Dictionary
	return float(table.get(CARD_RARITY_KEYS[clampi(int(rarity), 0, 3)], 1.0))


## Gold and XP of a finished run by its wins: {"gold": n, "xp": n}. Fable Nov 24: a kind of challenge may have a table of its
## own ("replay_by_kind": High Rollers pays more than Classic).
static func replay_reward(wins: int, kind: String = "") -> Dictionary:
	var table: Dictionary = (data().get("rewards", {}) as Dictionary).get("replay", {}) as Dictionary
	var by_kind: Variant = (data().get("rewards", {}) as Dictionary).get("replay_by_kind", {})
	if not kind.is_empty() and by_kind is Dictionary and (by_kind as Dictionary).get(kind) is Dictionary:
		table = (by_kind as Dictionary)[kind] as Dictionary
	var gold: Array = table.get("gold", [0, 0, 0, 0]) as Array
	var xp: Array = table.get("xp", [0, 0, 0, 0]) as Array
	var index: int = clampi(wins, 0, gold.size() - 1)
	return {"gold": int(gold[index]), "xp": int(xp[clampi(wins, 0, xp.size() - 1)])}


static func first_win_bonus() -> Dictionary:
	var table: Dictionary = (data().get("rewards", {}) as Dictionary).get("first_win_bonus", {}) as Dictionary
	return {"gold": int(table.get("gold", 0)), "xp": int(table.get("xp", 0))}


## Nov 29 (the owner): the kinds of table whose every full win pays like the first one (Classic and the Draft of the Day).
static func full_rewards_every_win(kind: String) -> bool:
	var kinds: Variant = (data().get("rewards", {}) as Dictionary).get("full_rewards_every_win", [])
	return kinds is Array and (kinds as Array).has(kind)


## Nov 29: the Draft of the Day's prize against a Classic Draft's: its gold and XP in percent, and the extra pack of a full win.
static func daily_percent() -> int:
	return maxi(0, int(((data().get("rewards", {}) as Dictionary).get("daily", {}) as Dictionary).get("gold_xp_percent", 100)))


static func daily_extra_pack() -> String:
	return str(((data().get("rewards", {}) as Dictionary).get("daily", {}) as Dictionary).get("extra_pack", ""))


static func rivals() -> Dictionary:
	return data().get("rivals", {}) as Dictionary


## Fable Nov 24: the entry fee of a kind of challenge ("entry_fees": High Rollers has one), else the general `entry_fee`.
static func entry_fee_for(kind: String) -> int:
	var table: Dictionary = section("entry_fees")
	if table.has(kind):
		return maxi(0, int(table[kind]))
	return maxi(0, entry_fee())


## True when a kind's fee is its own (charged on every attempt: the general "first attempt free" rule is not for it).
static func has_own_fee(kind: String) -> bool:
	return section("entry_fees").has(kind)


# ---- Fable big pass Nov 23 ----------------------------------------------------------------------------------------------------------


## The least cards a player's draft deck may hold (Infrastructure included), and the most basic Infrastructure.
static func deck_min() -> int:
	return number("deck_min_cards", 35)


static func deck_max_basics() -> int:
	return number("deck_max_basics", 25)


static func section(key: String) -> Dictionary:
	var found: Variant = data().get(key, {})
	return found as Dictionary if found is Dictionary else {}


static func rewards() -> Dictionary:
	return section("rewards")


static func dungeon() -> Dictionary:
	return section("dungeon")


static func dungeon_rewards() -> Dictionary:
	var found: Variant = rewards().get("dungeon", {})
	return found as Dictionary if found is Dictionary else {}


## Dec 8 (Part E2): the pieces NOBODY may draft in a challenge of `kind` (id -> true) - not the player, not an opponent: those the
## rules allow only at other kinds ("equipment_only_at": the Bloodsand Boots only at the High Rollers table).
static func equipment_excluded(kind: String) -> Dictionary:
	var result: Dictionary = {}
	var table: Variant = data().get("equipment_only_at", {})
	if table is Dictionary:
		for id: Variant in (table as Dictionary).keys():
			var kinds: Variant = (table as Dictionary)[id]
			if kinds is Array and not (kinds as Array).has(kind):
				result[str(id)] = true
	return result


## The pieces an opponent may NOT draft in a challenge of `kind` (id -> true): those the rules allow opponents only at other
## kinds ("rival_equipment_only_at"; Nov 25: Hover Boots only at the High Rollers table), and those nobody may (`equipment_excluded`).
static func rival_equipment_excluded(kind: String) -> Dictionary:
	var result: Dictionary = equipment_excluded(kind)
	var table: Variant = data().get("rival_equipment_only_at", {})
	if table is Dictionary:
		for id: Variant in (table as Dictionary).keys():
			var kinds: Variant = (table as Dictionary)[id]
			if kinds is Array and not (kinds as Array).has(kind):
				result[str(id)] = true
	return result


## The rarest piece of equipment a rival may draft in a challenge of `kind` (DraftArena.KIND_*).
static func rival_equipment_cap(kind: String) -> int:
	var table: Dictionary = section("rival_equipment_cap")
	var word: String = str(table.get(kind, table.get("default", "legendary")))
	var index: int = CARD_RARITY_KEYS.find(word)
	return index if index >= 0 else int(EquipmentData.Rarity.LEGENDARY)


## Every foe's HP in a dungeon played as a draft, in percent.
static func foe_hp_percent(dungeon_key: String) -> int:
	var table: Variant = dungeon().get("foe_hp_percent", {})
	if table is Dictionary:
		return int((table as Dictionary).get(dungeon_key, (table as Dictionary).get("default", 100)))
	return 100
