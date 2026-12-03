class_name RulesAudit
extends RefCounted
## Dec 3 (Part B.2): the encounter rules audit. Every rule of every "Before the fight" panel (`data/encounters/modifiers.json`:
## the zone dungeon fights, the postgame fights, the town and arena fights, the Puzzle Tables) is built by the game's own
## `EncounterModifiers.build_rule`, worn by one seat of the card audit's board or of a real duel, and checked against what its
## own numbers promise (a +1/+1 rule gives exactly +1/+1 to its side's units and nothing to the other side; "2 Rats every 2nd
## turn" brings 2 on turns 2 and 4 and none on turn 1...). The rule's OWNER is "me" in every probe, whichever side it is on in
## its fight. The words of each panel are checked against the same numbers by `tools/card_audit/rules_text_pass.py`, and that
## every rule in effect has its icon on screen by `RuleAudit` (tests/test_rule_audit.gd, tools/rule_audit_sweep.gd).
## Kinds with no probe here are listed with the test that covers them (`COVERED_ELSEWHERE`).

const DATA: String = "res://data/encounters/modifiers.json"
const PATH_LETTERS: Dictionary = {Affinity.Type.BEEFCAKE: "B", Affinity.Type.NECROCRAT: "N", Affinity.Type.GOURMAND: "G", Affinity.Type.REFUSEMANCER: "R"}
## kind -> where its behaviour is tested.
const COVERED_ELSEWHERE: Dictionary = {
	"note": "shown only: it has no effect by design",
	"always_block": "tests/test_nov26n_deck_puzzles.gd (the wall always blocks)",
	"ban_type": "tests/test_nov25n_encounter_library.gd, tests/test_nov26_zone_fight_rules.gd (a banned card type cannot be played)",
	"mirror_first_unit": "tests/core/dungeon/test_castle_nov21.gd",
	"start_of_turn_destroy_pick": "tests/test_nov29_shuffle_house.gd (Table 5, HousePick)",
	"escalating_summon": "tests/core/game/test_scripted_encounters.gd, tests/core/dungeon/test_graveyard_boss.gd",
	"setup_turns": "tests/core/game/test_boss_tempo.gd",
	"mirrors": "tests/core/dungeon/test_castle_nov21.gd, tests/core/dungeon/test_dungeon_rules.gd",
	"copy_first_trap": "tests/test_nov25n_encounter_library.gd",
	"max_traps": "tests/core/game/test_traps.gd",
}


## Every rule of the data file: [{"key", "index", "spec"}].
static func all_specs() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not (parsed is Dictionary):
		return result
	for key: Variant in (parsed as Dictionary).keys():
		if str(key).begins_with("_"):
			continue
		var entries: Array = (parsed as Dictionary)[key] as Array
		for index: int in range(entries.size()):
			result.append({"key": str(key), "index": index, "spec": entries[index]})
	return result


static func _path_word(spec: Dictionary) -> String:
	var path: int = EncounterModifiers._path_of(spec)
	return str(PATH_LETTERS.get(path, ""))


## The claims a rule's own numbers make, as an entry for `GearAudit.run_entry` ({"start": [...], "cases": [...]}); {} when the
## kind has no probe here.
static func claims(spec: Dictionary) -> Dictionary:
	var kind: String = str(spec.get("kind", ""))
	var path: String = _path_word(spec)
	var unit: String = "unit 2/2 c1 %s" % path if path != "" else "unit 2/2 c1"
	match kind:
		"stat":
			var atk: int = int(spec.get("atk", 0))
			var def: int = int(spec.get("def", 0))
			if 2 + def <= 0:
				return {}
			var steps: Array = ["myplay %s as U" % unit, "= stat U %d/%d" % [2 + atk, 2 + def], "= stat E1 2/2"]
			if path == "":
				steps.append("= stat M1 %d/%d" % [2 + atk, 2 + def])
			else:
				steps.append("= stat M1 2/2")
			return {"cases": [{"do": steps}]}
		"starting_resources":
			return {"start": ["res %s %d" % [_res_word(spec), int(spec.get("count", 1))]]}
		"starting_tokens":
			return {"start": ["tok %d" % int(spec.get("count", 1))]}
		"timed_summon":
			return {"start": ["summon %d %d" % [maxi(1, int(spec.get("every", 2))), maxi(1, int(spec.get("count", 1)))]]}
		"keyword":
			var keyword: String = str(spec.get("keyword", "")).to_lower().replace(" ", "_").replace("-", "_")
			var steps: Array = ["myplay %s as U" % unit, "= kw U +%s" % keyword, "endturn", "oppplay unit 2/2 c1 %s as V" % path, "= kw V -%s" % keyword]
			return {"cases": [{"do": steps}]}
		"keyword_stat":
			var keyword: String = str(spec.get("keyword", "")).to_lower().replace(" ", "_").replace("-", "_")
			var atk: int = int(spec.get("atk", 1))
			return {"cases": [{"do": ["myplay unit 2/2 c1 %s as U" % keyword, "= stat U %d/2" % (2 + atk), "myplay unit 2/2 c1 as V", "= stat V 2/2"]}]}
		"extra_draws":
			return {"start": ["drawn2 %+d" % int(spec.get("count", 1))]}
		"first_turn_draw":
			return {"start": ["drawn1 %+d" % int(spec.get("count", 1)), "drawn2 +0"]}
		"opening_hand":
			return {"start": ["opening %+d" % int(spec.get("count", 1))]}
		"cost_change":
			var amount: int = int(spec.get("amount", 1))
			return {"cases": [{"do": ["= costcut me %d unit 2/2 c3 %s" % [-amount, path], "= costcut opp 0 unit 2/2 c3 %s" % path]}]}
		"first_card_cost":
			var change: int = int(spec.get("amount", 1))
			return {"cases": [{"do": ["= costcut me %d unit 2/2 c3" % -change, "myplay unit 1/1 c1 as A", "= costcut me 0 unit 2/2 c3", "nextturn", "= costcut me %d spell c3" % -change]}]}
		"enter_exhausted":
			return {"cases": [{"do": ["myplay %s hustle as U" % unit, "= exh U"]}]}
		"token_stats":
			return {"cases": [{"do": ["myplay card C-22 as CAP", "= tokstat me T-16 %d/%d" % [1 + int(spec.get("atk", 1)), 1 + int(spec.get("def", 1))]]}]}
		"start_of_turn_damage":
			return {"cases": [{"do": ["endturn", "= hp opp +0", "endturn", "= hp opp -%d" % int(spec.get("amount", 1)), "= hp me +0"]}]}
		"start_of_turn_heal":
			return {"cases": [{"do": ["endturn", "= hp me +0", "endturn", "= hp me +%d" % int(spec.get("amount", 1)), "= hp opp +0"]}]}
		"retaliate":
			return {"cases": [{"do": ["endturn", "oppattack E3", "= dmg E3 %d" % int(spec.get("amount", 1)), "= dmg E2 0"]}]}
		"max_hp":
			return {"start": ["maxhp %+d" % int(spec.get("amount", 0))]}
		"resource_bonus":
			return {"cases": [{"do": ["myplay card N-17 RU1", "= res me contract +1"]}]} if _res_word(spec) == "contract" else {"cases": [{"do": ["myplay infra %s" % _infra_letter(spec), "= res me %s +%d" % [_res_word(spec), 1 + int(spec.get("count", 1))]]}]}
		"always_first":
			return {"start": ["first"]}
		"max_plays":
			return {"start": ["playcap %d" % int(spec.get("count", 2))]}
		"block_resource":
			var blocked: String = _res_word(spec)
			if blocked == "iron" or blocked == "redtape" or blocked == "contract":
				return {"cases": [{"do": ["nouse %s E1" % blocked]}]}
			# Ingredients and Garbage have no "use" of their own: a card that spends one cannot (Meatloaf Mold; the Compost Bin's eat)
			return {"cases": [{"setup": ["field me card G-12 as MOLD"], "do": ["noact @MOLD 0"]}]} if blocked == "ingredient" else {"cases": [{"setup": ["field me card R-10 as BIN"], "do": ["noact @BIN 0"]}]}
		"hp_gain_bonus":
			return {"cases": [{"do": ["item healing_salve", "= hp me +%d" % (4 + int(spec.get("amount", 1)))]}]}
		"start_of_turn_resources":
			return {"cases": [{"do": ["endturn", "= res me %s +0" % _res_word(spec), "endturn", "= res me %s +%d" % [_res_word(spec), int(spec.get("count", 1))]]}]}
		"starting_infrastructure":
			return {"start": ["infra %d" % maxi(1, int(spec.get("count", 1)))]}
		"start_of_turn_buff":
			return {"cases": [{"do": ["nextturn", "= stat M1 %d/%d" % [2 + int(spec.get("atk", 1)), 2 + int(spec.get("def", 1))], "= stat E1 2/2"]}]}
		"start_of_turn_damage_units":
			var hits: int = int(spec.get("amount", 1))
			var steps: Array = ["nextturn", "= dmg E3 %d" % hits]
			steps.append("= dmg M3 %d" % (hits if str(spec.get("whose", "all")) == "all" else 0))
			return {"cases": [{"do": steps}]}
		"cannot_block":
			return {"cases": [{"do": ["myplay unit 2/2 c1 as U", "= cantblock U E1", "= canblock E1 M1"]}]}
		"ally_death_drain":
			return {"cases": [{"do": ["kill M1", "= hp opp -%d" % int(spec.get("amount", 1)), "kill E1", "= hp opp -%d" % int(spec.get("amount", 1)), "= hp me +0"]}]}
	return {}


static func _res_word(spec: Dictionary) -> String:
	var kind: int = EncounterModifiers._resource_of(spec)
	for word: Variant in CardAudit.RES_WORDS.keys():
		if int(CardAudit.RES_WORDS[word]) == kind:
			return str(word)
	return "iron"


## The Path letter of the basic Infrastructure that makes the rule's resource.
static func _infra_letter(spec: Dictionary) -> String:
	return str({"iron": "B", "redtape": "N", "ingredient": "G", "garbage": "R"}.get(_res_word(spec), "B"))


## One rule in `seat`: {"probed": bool, "covered": String, "fails": [...]}.
static func run_rule(key: String, spec: Dictionary, seat: int) -> Dictionary:
	var kind: String = str(spec.get("kind", ""))
	var rule: EncounterModifiers.Rule = EncounterModifiers.build_rule(spec, key)
	var fails: Array[String] = []
	if rule == null:
		fails.append("the rule could not be built (kind '%s')" % kind)
		return {"probed": false, "covered": "", "fails": fails}
	if rule.note:
		return {"probed": false, "covered": str(COVERED_ELSEWHERE["note"]), "fails": fails}
	if rule.modifiers.is_empty():
		fails.append("the rule has a text and no effect at all")
		return {"probed": false, "covered": "", "fails": fails}
	var entry: Dictionary = claims(spec)
	if entry.is_empty():
		return {"probed": false, "covered": str(COVERED_ELSEWHERE.get(kind, "")), "fails": fails if COVERED_ELSEWHERE.has(kind) else (["no probe and no named test for kind '%s'" % kind] as Array[String])}
	var mods: Array[Modifier] = []
	mods.append_array(rule.modifiers)
	GearAudit.extra["@rule"] = CardBuilder.modifier_source(rule.name, ModifierSource.SourceKind.ZONE, mods)
	entry["gear"] = ["@rule"]
	for line: String in GearAudit.run_entry("@rule", entry, seat):
		fails.append(line)
	GearAudit.extra.erase("@rule")
	return {"probed": true, "covered": "", "fails": fails}
