extends GutTest
## Dec 3, Part B: the equipment audit and the encounter rules audit, run as tests (`tools/card_audit/gear_audit.gd`,
## `tools/card_audit/rules_audit.gd`, docs/design/card_audit.md). Every piece of equipment is worn in a short scripted fight and
## checked against the expectation written from its text (tools/card_audit/gear.json), alone and in eleven stacks, in both seats;
## every rule of every "Before the fight" panel is built by the game and checked against its own numbers.
## Below: one test for each thing the audit found.


func before_all() -> void:
	GearAudit.reload()


func test_every_piece_of_equipment_has_an_expectation_written_from_its_text() -> void:
	var expected: Dictionary = GearAudit.expected()
	var missing: Array[String] = []
	for id: Variant in GearAudit.pieces().keys():
		if not expected.has(str(id)):
			missing.append(str(id))
	assert_eq(missing, [] as Array[String], "pieces with no entry in tools/card_audit/gear.json")
	assert_gte(GearAudit.pieces().size(), 81, "the main game's pieces and the draft pool's")
	for id: Variant in expected.keys():
		if not str(id).begins_with("_stack"):
			assert_true(GearAudit.pieces().has(str(id)), "%s has an expectation and is not a piece of the game" % str(id))


func test_every_piece_does_what_its_text_says_in_both_seats() -> void:
	var expected: Dictionary = GearAudit.expected()
	var failed: Array[String] = []
	var checked: int = 0
	for id: Variant in expected.keys():
		checked += 1
		for seat: int in [0, 1]:
			for line: String in GearAudit.run_entry(str(id), expected[id] as Dictionary, seat):
				failed.append("%s, seat %d: %s" % [str(id), seat, line])
	assert_gte(checked, 92, "81 pieces and 11 stacks")
	assert_eq(failed, [] as Array[String], "equipment that does not do what its text says")


func test_the_audit_notices_a_piece_that_does_not_do_what_is_claimed() -> void:
	# a control: the Earned Blade gives +1 attack; claiming +2, or +1 defense, or a starting Iron must fail
	assert_ne(GearAudit.run_entry("earned_blade", {"cases": [{"do": ["= stat M1 4/2"]}]}, 0), [] as Array[String], "+2 attack is not what it gives")
	assert_ne(GearAudit.run_entry("earned_blade", {"cases": [{"do": ["= stat E1 3/2"]}]}, 0), [] as Array[String], "the opponent's units get nothing")
	assert_ne(GearAudit.run_entry("earned_blade", {"start": ["res iron 1"]}, 0), [] as Array[String], "it gives no Iron")
	assert_ne(GearAudit.run_entry("cheaters_dice", {"start": ["maxhp +1"]}, 1), [] as Array[String], "the Dice give no HP")
	assert_ne(GearAudit.run_entry("lucky_sock", {"start": ["first"]}, 0), [] as Array[String], "the Sock does not go first")
	assert_eq(GearAudit.run_entry("earned_blade", {"cases": [{"do": ["= stat M1 3/2", "= stat E1 2/2"]}]}, 0), [] as Array[String], "and the true claim passes")


func test_a_draft_wears_the_very_same_pieces_as_the_main_game() -> void:
	var content: ContentSet = ContentLibrary.load_all()
	var pool: Array[EquipmentData] = DraftEngine.equipment_pool(content)
	assert_gt(pool.size(), 60, "the draft pool")
	for drafted: EquipmentData in pool:
		assert_same(content.equipment_piece(drafted.id), drafted, "%s in a draft is the catalogue's own piece (same rules, same text)" % drafted.id)
	for banned: String in ["flamethrower", "clipwells_shears", "gladiators_net", "thorned_loincloth", "gotta_go_galoshes", "hall_pass_slippers", "participation_trophy"]:
		for drafted: EquipmentData in pool:
			assert_ne(drafted.id, banned, "%s is kept out of drafts" % banned)


# ---- what the audit found ---------------------------------------------------------------------------------------------------------


func test_no_piece_promises_a_bigger_hand_than_the_ten_card_limit() -> void:
	# the Dealer's Visor said "Max hand size +2" and the Fair-Play Badge "+1": every hand is already at the 10-card limit
	for piece: EquipmentData in GearAudit.pieces().values():
		assert_false(piece.description.to_lower().contains("max hand size"), "%s: %s" % [piece.id, piece.description])
		for modifier: Modifier in piece.modifiers:
			assert_ne(int(modifier.kind), int(Modifier.Kind.MAX_HAND_SIZE), "%s carries a hand-size rule that can do nothing" % piece.id)
	assert_eq(GearAudit.piece("dealers_visor").description, "You can see the top card of your deck.", "Dec 3 sleeves: the owner's new effect")
	assert_eq(GearAudit.piece("fair_play_badge").description, "Draw an extra card on your third turn.")
	assert_eq(PlayerProfile.DEFAULT_MAX_HAND_SIZE, GameState.MAX_HAND_CAP, "the reason: a hand starts at the limit")


func test_the_pantry_apron_says_it_starts_with_three() -> void:
	var apron: EquipmentData = GearAudit.piece("pantry_apron")
	assert_true(apron.description.contains("(so you start with 3)"), apron.description)
	assert_eq(GearAudit.run_entry("pantry_apron", {"start": ["res ingredient 3"]}, 0), [] as Array[String], "two, and its own extra one")


# ---- the encounter rules ----------------------------------------------------------------------------------------------------------


func test_every_encounter_rule_does_what_its_numbers_say() -> void:
	var failed: Array[String] = []
	var probed: int = 0
	var rules: int = 0
	var uncovered: Array[String] = []
	for found: Dictionary in RulesAudit.all_specs():
		rules += 1
		var spec: Dictionary = found["spec"] as Dictionary
		for seat: int in [0, 1]:
			var outcome: Dictionary = RulesAudit.run_rule(str(found["key"]), spec, seat)
			if seat == 0:
				probed += 1 if bool(outcome["probed"]) else 0
				if not bool(outcome["probed"]) and str(outcome["covered"]) == "":
					uncovered.append("%s: %s" % [str(found["key"]), str(spec.get("kind", ""))])
			for line: Variant in outcome["fails"] as Array:
				failed.append("%s #%d %s (%s), seat %d: %s" % [str(found["key"]), int(found["index"]) + 1, str(spec.get("name", "")), str(spec.get("kind", "")), seat, str(line)])
	assert_gte(rules, 181, "rules in data/encounters/modifiers.json")  # Dec 13: the Warden's "Four Seals" (+1/+1) was dropped with the four trials
	assert_gte(probed, 169, "rules with a behaviour probe")
	assert_eq(uncovered, [] as Array[String], "rule kinds with neither a probe nor a named test")
	assert_eq(failed, [] as Array[String], "encounter rules that do not do what their own numbers say")


func test_the_rules_audit_notices_a_rule_that_does_something_else() -> void:
	# a control: a rule built as +2/+0 against the claim of +1/+0, and a summon every 2nd turn against "every turn"
	var real: Dictionary = {"name": "Control", "text": "Its units get +2 attack.", "kind": "stat", "atk": 2, "def": 0}
	var rule: EncounterModifiers.Rule = EncounterModifiers.build_rule(real, "control")
	var mods: Array[Modifier] = []
	mods.append_array(rule.modifiers)
	GearAudit.extra["@control"] = CardBuilder.modifier_source("Control", ModifierSource.SourceKind.ZONE, mods)
	var wrong: Dictionary = RulesAudit.claims({"kind": "stat", "atk": 1, "def": 0})
	wrong["gear"] = ["@control"]
	assert_ne(GearAudit.run_entry("@control", wrong, 0), [] as Array[String], "+1 claimed, +2 given")
	var right: Dictionary = RulesAudit.claims(real)
	right["gear"] = ["@control"]
	assert_eq(GearAudit.run_entry("@control", right, 0), [] as Array[String], "+2 claimed, +2 given")
	GearAudit.extra.erase("@control")
	var summon: Dictionary = {"name": "Control", "text": "A Rat every second turn.", "kind": "timed_summon", "token": "T-02", "every": 2, "count": 1}
	assert_eq(RulesAudit.run_rule("control", summon, 0)["fails"] as Array, [], "one Rat every 2nd turn")
	var summon_rule: EncounterModifiers.Rule = EncounterModifiers.build_rule(summon, "control")
	var summon_mods: Array[Modifier] = []
	summon_mods.append_array(summon_rule.modifiers)
	GearAudit.extra["@control"] = CardBuilder.modifier_source("Control", ModifierSource.SourceKind.ZONE, summon_mods)
	assert_ne(GearAudit.run_entry("@control", {"gear": ["@control"], "start": ["summon 1 1"]}, 0), [] as Array[String], "'every turn' is not what it does")
	GearAudit.extra.erase("@control")


func test_the_rule_data_has_no_problems_and_every_rule_has_a_name_a_text_and_an_icon() -> void:
	EncounterModifiers.reset()
	assert_gt(EncounterModifiers.keys().size(), 85, "rule sets")
	assert_eq(EncounterModifiers.problems(), [] as Array[String], "unknown kinds, keywords or tokens")
	for found: Dictionary in RulesAudit.all_specs():
		var spec: Dictionary = found["spec"] as Dictionary
		assert_ne(str(spec.get("name", "")), "", "%s #%d has a name" % [str(found["key"]), int(found["index"]) + 1])
		assert_ne(str(spec.get("text", "")), "", "%s #%d has a text" % [str(found["key"]), int(found["index"]) + 1])
		assert_ne(str(spec.get("icon", "")), "", "%s #%d has an icon of its own" % [str(found["key"]), int(found["index"]) + 1])
