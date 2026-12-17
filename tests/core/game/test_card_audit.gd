extends GutTest
## Nov 29 night, Part C: the card and mechanics audit, run as a test (`tools/card_audit/`, docs/design/card_audit.md).
## Every card and token is played on a known board in both seats and checked against the expectation written from its text;
## every keyword is checked against the glossary; the interaction scenarios and the items run too. The AI's turn with every card
## is left to `bash tools/card_audit/run.sh` (three minutes); here the AI plays a sample.
## Below: one test for each thing the audit found and fixed.

const KIND := ResourceKind.Kind


func before_all() -> void:
	CardAudit.reload()


func test_every_card_and_token_has_an_expectation_written_from_its_text() -> void:
	var expected: Dictionary = CardAudit.expected()
	var missing: Array[String] = []
	var ids: Dictionary = {}
	for data: CardData in CardAudit.all_data():
		ids[data.id] = true
		if not expected.has(data.id):
			missing.append(data.id)
	assert_eq(missing, [] as Array[String], "cards with no entry in tools/card_audit/expected/")
	assert_gte(ids.size(), 371, "342 cards and 29 tokens")
	for id: Variant in expected.keys():
		assert_true(ids.has(str(id)), "%s has an expectation and is not a card of the game" % str(id))


func test_every_card_does_what_its_text_says_in_both_seats() -> void:
	var expected: Dictionary = CardAudit.expected()
	var failed: Array[String] = []
	var cases: int = 0
	for data: CardData in CardAudit.all_data():
		if not expected.has(data.id):
			continue
		for result: Dictionary in CardAudit.run_card(data, expected[data.id] as Dictionary):
			cases += 1
			for line: Variant in result["fails"] as Array:
				failed.append("%s %s, %s, seat %d: %s" % [data.id, data.display_name, str(result["case"]), int(result["seat"]), str(line)])
	assert_gt(cases, 900, "cases run (each in the player's seat and the AI's)")
	assert_eq(failed, [] as Array[String], "cards that do not do what their text says")


func test_every_keyword_behaves_as_the_glossary_says() -> void:
	var expected: Dictionary = CardAudit.expected()
	var failed: Array[String] = []
	var units: int = 0
	for data: CardData in CardAudit.all_data():
		if not expected.has(data.id):
			continue
		units += 1 if data.is_unit() else 0
		for seat: int in [0, 1]:
			for line: String in CardAudit.keyword_checks(data, expected[data.id] as Dictionary, seat):
				failed.append("%s %s, seat %d: %s" % [data.id, data.display_name, seat, line])
	assert_gte(units, 140, "unit cards and tokens checked")
	assert_eq(failed, [] as Array[String], "keywords that do not behave as the glossary says")


func test_the_interactions_hold_and_none_loops() -> void:
	var failed: Array[String] = []
	var scenarios: Dictionary = CardAudit.interactions()
	for name: Variant in scenarios.keys():
		for seat: int in [0, 1]:
			for line: String in CardAudit.run_scenario(scenarios[name] as Dictionary, seat):
				failed.append("%s, seat %d: %s" % [str(name), seat, line])
	assert_gte(scenarios.size(), 70, "scenarios")
	assert_eq(failed, [] as Array[String], "interaction scenarios that fail")


func test_every_item_does_what_its_description_says() -> void:
	var listed: Dictionary = CardAudit.items()
	var failed: Array[String] = []
	for file: String in DirAccess.get_files_at("res://data/items/"):
		if file.ends_with(".tres"):
			assert_true(listed.has(file.get_basename()), "%s has an expectation" % file.get_basename())
	assert_true(listed.has("_rule_once_a_battle"), "and the once-a-battle rule (two uses with the Extra Pocket)")
	for id: Variant in listed.keys():
		for case: Variant in (listed[id] as Dictionary).get("cases", []) as Array:
			for seat: int in [0, 1]:
				for line: String in CardAudit.run_scenario(case as Dictionary, seat):
					failed.append("%s, seat %d: %s" % [str(id), seat, line])
	assert_eq(failed, [] as Array[String], "items that do not do what they say")


func test_the_ai_takes_a_turn_with_a_sample_of_cards() -> void:
	var expected: Dictionary = CardAudit.expected()
	var failed: Array[String] = []
	var played: int = 0
	var tried: int = 0
	var index: int = 0
	for data: CardData in CardAudit.all_data():
		index += 1
		if index % 9 != 0 or data.is_token or not expected.has(data.id):
			continue
		tried += 1
		var turn: Dictionary = CardAudit.ai_turn(data, expected[data.id] as Dictionary)
		played += 1 if bool(turn["played"]) else 0
		for line: Variant in turn["fails"] as Array:
			failed.append("%s %s: %s" % [data.id, data.display_name, str(line)])
	assert_gt(tried, 30)
	assert_gt(float(played) / float(tried), 0.8, "the AI plays most of what it is handed")
	assert_eq(failed, [] as Array[String], "the AI's turn broke something")


func test_a_wrong_expectation_is_caught() -> void:
	# the harness is not a rubber stamp: Dropped Weights "deals 3" must fail
	var data: CardData = load("res://data/cards/B-03.tres") as CardData
	var fails: Array[String] = CardAudit.run_case(data, {}, {"do": ["= targets 0 U EU", "play E2", "= dmg E2 3", "= hp me +1"]}, 0)
	assert_eq(fails.size(), 3, "a wrong target list, a wrong number and a wrong side effect: %s" % str(fails))
	assert_gt(CardAudit.run_case(data, {"cost": 3}, {"do": ["play E2"]}, 0).size(), 0, "and a wrong cost")


func test_the_alarm_clocks_coin_has_two_sides_and_each_does_what_the_text_says() -> void:
	# The Beefcake Alarm Clock (B-22; Dec 17: it was the Alarm-ish Clock, +2/+0 and Sucker Punch): "flip a coin. Heads: attached
	# unit gets +3/+0, Hustle and Bulldoze until the end of your turn. Tails: attached unit becomes exhausted." Over several
	# seeds both sides come up, and each is one of the two.
	var data: CardData = load("res://data/cards/B-22.tres") as CardData
	var heads: int = 0
	var tails: int = 0
	for seed_value: int in range(1, 17):
		var run: CardAudit.Run = CardAudit.board(0)
		run.data = data
		run.card = GameFactory.add_to_hand(run.game, 0, data)
		run.base = run.snapshot()
		for line: String in ["play", "attach M2", "nextturn"]:
			CardAudit.step(run, line)
		run.game.rng.seed = seed_value
		run.game.advance_phase()  # into combat: the coin is flipped
		var unit: CardInstance = run.inst("M2")
		if unit.exhausted:
			tails += 1
			assert_eq(run.game.get_attack(unit), 3, "tails: no bonus")
		else:
			heads += 1
			assert_eq(run.game.get_attack(unit), 6, "heads: +3/+0")
			assert_true(run.game.unit_has_keyword(unit, CardEnums.Keyword.HUSTLE), "heads: Hustle")
			assert_true(run.game.unit_has_keyword(unit, CardEnums.Keyword.BULLDOZE), "heads: Bulldoze")
			assert_false(run.game.unit_has_keyword(unit, CardEnums.Keyword.SUCKER_PUNCH), "no Sucker Punch any more")
		assert_eq(run.fails, [] as Array[String])
	assert_gt(heads, 2, "heads comes up")
	assert_gt(tails, 2, "and so does tails")


# ---- what the audit found, one test each ---------------------------------------------------------------------------------------------


func _run(data_id: String, steps: Array, setup: Array = []) -> Array[String]:
	var data: CardData = load("res://data/cards/%s.tres" % data_id) as CardData
	return CardAudit.run_case(data, {"from_hand": true}, {"setup": setup, "do": steps, "auto": false, "soak": false}, 0)


func test_recipe_for_wonder_puts_a_wonder_from_the_deck_onto_the_field() -> void:
	# it paid 1(G), three Ingredients and itself, and did nothing: the engine's card lookup never searched a deck
	assert_eq(_run("G-31", ["play", "act 0", "= res me ingredient -3", "= onfield DKW me", "= deck me -1", "= self refuse me"]), [] as Array[String])


func test_final_meal_request_paid_with_a_contract_uses_the_contract_up() -> void:
	# a Contract was accepted as "a token you control" and left on the table: the spell was free
	assert_eq(_run("GN-10", ["play", "= res me contract -1", "= deck me -2"]), [] as Array[String])
	assert_eq(_run("GN-10", ["noplay"], ["res me contract 0"]), [] as Array[String], "with no token at all it cannot be played")
	assert_eq(_run("GN-10", ["play picks=RT", "= dead RT", "= res me contract +0"], ["field me tok T-02 as RT"]), [] as Array[String], "a unit token chosen as the payment is the one destroyed")


func test_the_salvaged_exoskeleton_reinstates_the_unit_that_wore_it() -> void:
	# the Tool heard of the death before the unit was in the Refuse Pile: nothing was Reinstated and the Tool destroyed itself
	assert_eq(_run("NBR-05", ["play", "attach M2", "kill M2", "= onfield M2 me", "= self refuse me", "= stat M2 3/3", "= units me +0"]), [] as Array[String])
	# the other "when attached unit dies" Tools still hear it
	assert_eq(_run("C-26", ["play", "attach M2", "kill M2", "= deck me -1", "= attached SELF none"]), [] as Array[String], "Adventurer's Pack draws")
	assert_eq(_run("GBN-05", ["play", "attach M2", "kill M2", "= res me ingredient +3", "= res me redtape +1"]), [] as Array[String], "the Silver Serving Platter pays")


func test_black_tie_brawl_leaves_an_untouchable_unit_alone() -> void:
	# "a different TARGET unit you don't control"
	assert_eq(_run("GBN-04", ["play", "= hurt W1", "= unhurt WU"], ["clear units opp", "field opp unit 1/9 as W1", "field opp unit 1/9 untouchable as WU"]), [] as Array[String])


func test_the_seat_that_answers_by_itself_declines_barbell_for_an_exhausted_unit() -> void:
	# it said yes at every combat, so after the first time its unit never refreshed again
	var steps: Array = ["play", "attach M2", "nextturn", "attack M2", "= hp opp -9", "nextturn", "= exh M2", "nextturn", "= ready M2", "attack M2", "= hp opp -18"]
	assert_eq(_run("B-30", steps), [] as Array[String], "yes while it can attack, no while it is down: the unit comes back a turn later and swings again")


func test_the_three_wording_fixes() -> void:
	assert_eq((load("res://data/cards/N-18.tres") as CardData).rules_text.get_slice("\n", 2), "Draw two cards.")
	assert_eq((load("res://data/cards/NB-06.tres") as CardData).rules_text, "Destroy target Tool or Wonder.")
	var recipe: String = (load("res://data/cards/GB-09.tres") as CardData).rules_text
	assert_false(recipe.contains("as you choose"), "the game divides the damage: the text no longer promises a choice")
	assert_string_contains(recipe, "up to four target units")


func test_every_keyword_in_card_text_is_spelled_so_that_it_is_drawn_as_a_keyword() -> void:
	var names: Array[String] = []
	for keyword: CardEnums.Keyword in KeywordInfo.KEYWORD_TEXT.keys():
		names.append(KeywordInfo.keyword_name(keyword))
	var wrong: Array[String] = []
	for data: CardData in CardAudit.all_data():
		var shown: String = KeywordInfo.rules_bbcode(data, true)
		for keyword: CardEnums.Keyword in data.keywords:
			var name: String = KeywordInfo.keyword_name(keyword)
			if not shown.contains("]%s[/color]" % name):
				wrong.append("%s: %s is not drawn bold" % [data.id, name])
		var lower: String = data.rules_text
		for name: String in names:
			var at: int = lower.to_lower().find(name.to_lower())
			while at >= 0:
				if lower.substr(at, name.length()) != name:
					wrong.append("%s: '%s' is written '%s'" % [data.id, name, lower.substr(at, name.length())])
				at = lower.to_lower().find(name.to_lower(), at + 1)
	assert_eq(wrong, [] as Array[String])


func test_the_glossary_explains_a_mechanic_however_the_card_writes_it() -> void:
	# these four never showed: "Eat garbage: ..." at the start of a sentence, "brawls", "two buffs", "send it back to its owner's hand"
	var wants: Dictionary = {"R-08": "Eat Garbage", "R-19": "Brawl", "BR-08": "Buff", "G-17": "Send back", "R-03": "Eat Garbage", "G-29": "Send back", "N-16": "Processing", "B-04": "Overexert"}
	for id: Variant in wants.keys():
		var data: CardData = load("res://data/cards/%s.tres" % str(id)) as CardData
		var listed: Array[String] = []
		for entry: Array in KeywordInfo.entries_for(data):
			listed.append(str(entry[0]))
		assert_true(listed.has(str(wants[id])), "%s (%s) explains %s: %s" % [str(id), data.rules_text.replace("\n", " "), str(wants[id]), str(listed)])
	assert_true(KeywordInfo.mentions("Eat garbage: gain 1 HP.", "Eat Garbage"))
	assert_true(KeywordInfo.mentions("the unit you control with the highest attack brawls it.", "Brawl"))
	assert_false(KeywordInfo.mentions("Deal 2 damage to target unit.", "Brawl"))
	assert_false(KeywordInfo.mentions("Create a 1/1 Rat token.", "Plate"))
