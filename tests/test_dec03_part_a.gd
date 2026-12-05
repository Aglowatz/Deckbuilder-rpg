extends GutTest
## Dec 3, Part A: the owner's answers to "Nov 29 night".
##  1. traps spring whenever their condition is met, on either player's turn: the behaviour is kept and the texts say so;
##  2. Emergency Rations and Back From the Heap keep saving the player from a lethal hit;
##  3. a token is everything on the table that is not a resource or a card (unit tokens and Contracts);
##  4. the necro_control deck holds Pink Slip for its Processing Delays, and the AI plays Processing cards and the Clause;
##  6. the Buffet's silver and white props take no tree tint; the Heap of Rubbish says what it does.

const KIND := ResourceKind.Kind


func before_all() -> void:
	CardAudit.reload()


func _card(id: String) -> CardData:
	var folder: String = "res://data/tokens/" if id.begins_with("T-") or id.begins_with("JUNK") else "res://data/cards/"
	return load(folder + id + ".tres") as CardData


func _run(id: String, case: Dictionary, seat: int = 0) -> Array[String]:
	return CardAudit.run_case(_card(id), {"kw": []}, case, seat)


# ---- 1. traps ---------------------------------------------------------------------------------------------------------------------


func test_the_trap_texts_say_when_its_condition_is_met_on_either_turn() -> void:
	var tooltip: String = str(KeywordInfo.GLOSSARY["Trap"])
	assert_false(tooltip.contains("on your opponent's turn"), "the card tooltip no longer says the opponent's turn")
	assert_true(tooltip.contains("either player's turn"), tooltip)
	var found: bool = false
	for row: Array in GlossaryPanel.CARD_TYPES:
		if str(row[0]) == "Trap":
			found = true
			assert_false(str(row[1]).contains("on your opponent's turn"), "the Glossary page no longer says the opponent's turn")
			assert_true(str(row[1]).contains("either player's turn"), str(row[1]))
	assert_true(found, "the Glossary has a Trap entry")


func test_no_trap_card_says_on_your_opponents_turn() -> void:
	var saying: Array[String] = []
	for data: CardData in CardAudit.all_data():
		if data.type == CardEnums.CardType.TRAP and data.rules_text.to_lower().contains("opponent's turn"):
			saying.append(data.id)
	assert_eq(saying, [] as Array[String], "trap cards whose text names the opponent's turn")


func test_a_trap_that_watches_my_own_units_still_springs_on_my_own_turn() -> void:
	assert_eq(_run("N-25", {"do": ["play", "kill M1", "= onfield M1 me", "= self refuse me"]}), [] as Array[String], "Permission to Die - Denied, my own turn")
	assert_eq(_run("N-25", {"do": ["play", "endturn", "kill M1", "= onfield M1 me", "= self refuse me"]}), [] as Array[String], "and the opponent's turn")


# ---- 2. the two "HP drops" traps --------------------------------------------------------------------------------------------------


func test_emergency_rations_and_back_from_the_heap_still_save_from_a_lethal_hit() -> void:
	assert_eq(_run("C-18", {"setup": ["hp me 3"], "do": ["play", "endturn", "hit me 5", "= notover", "= hp me 3"]}), [] as Array[String], "Emergency Rations at 3 HP against 5 damage (it gains 5 since Dec 5)")
	assert_eq(_run("R-32", {"setup": ["hp me 3"], "do": ["play", "endturn", "hit me 5", "= notover", "= hp me 3"]}), [] as Array[String], "Back From the Heap at 3 HP against 5 damage")


# ---- 3. what a token is -----------------------------------------------------------------------------------------------------------


func test_the_glossary_says_what_a_token_is() -> void:
	var token: String = ""
	var resource: String = ""
	for row: Array in GlossaryPanel.STATUSES:
		if str(row[0]) == "Token":
			token = str(row[1])
	for row: Array in GlossaryPanel.CARD_TYPES:
		if str(row[0]) == "Resource":
			resource = str(row[1])
	assert_true(token.contains("not a card and not a Resource"), token)
	assert_true(token.contains("Contract"), "a Contract is named as a token")
	assert_true(resource.contains("not tokens"), resource)
	assert_false(resource.contains("Iron, Red Tape, Contract"), "the Contract is no longer listed among the resources")


func test_use_a_token_takes_a_unit_token_or_a_contract_and_never_a_resource() -> void:
	var run: CardAudit.Run = CardAudit.board(0)
	var ctx: AbilityContext = AbilityContext.new()
	ctx.state = run.game
	ctx.controller = 0
	var options: Array[CardInstance] = AbilityRunner.token_cost_options(ctx)
	assert_eq(options.size(), 1, "the board's one Contract, and none of its twelve resources")
	assert_true(options[0].data.is_table_token(), "the Contract")
	run.game.create_token(0, TokenRegistry.data("T-02"))
	assert_eq(AbilityRunner.token_cost_options(ctx).size(), 2, "a Rat token is a token")
	for card: CardInstance in AbilityRunner.token_cost_options(ctx):
		assert_false(card.data.is_resource(), "%s is not a resource" % card.data.display_name)


func test_waste_manager_is_paid_with_tokens_only() -> void:
	assert_eq(_run("NR-02", {"setup": ["res me contract 0"], "do": ["play", "nextturn", "noact 0 RU4", "= restotal me +0"]}), [] as Array[String],
		"twelve resources and no token: it cannot be used")
	assert_eq(_run("NR-02", {"do": ["play", "nextturn", "act 0 RU4", "= res me contract -1", "= restotal me +0", "= inhand RU4 me"]}), [] as Array[String],
		"a Contract pays, and no resource is touched")
	assert_eq(_run("NR-02", {"setup": ["res me contract 0", "field me tok T-02 as RT"], "do": ["play", "nextturn", "act 0 RU4", "= dead RT", "= restotal me +0", "= inhand RU4 me"]}),
		[] as Array[String], "a unit token pays")


func test_final_meal_request_takes_any_token_and_no_resource() -> void:
	assert_eq(_run("GN-10", {"do": ["play", "= res me contract -1", "= restotal me +0", "= deck me -2"]}), [] as Array[String], "a Contract")
	assert_eq(_run("GN-10", {"setup": ["res me contract 0"], "do": ["noplay"]}), [] as Array[String], "resources alone do not pay it")


func test_littering_citation_hears_tokens_and_not_resources() -> void:
	assert_eq(_run("NR-07", {"do": ["play", "endturn", "oppplay infra N", "= res opp redtape +1", "= hp opp +0", "= intrap SELF"]}), [] as Array[String],
		"an Infrastructure's Red Tape is not a token")
	assert_eq(_run("NR-07", {"do": ["play", "endturn", "oppplay card N-17 XU2", "= res opp contract +1", "= hp opp -3", "= res me garbage +2", "= self refuse me"]}),
		[] as Array[String], "a Contract is")
	assert_eq(_run("NR-07", {"do": ["play", "endturn", "oppplay card C-22 as OC", "= hp opp -3", "= self refuse me"]}), [] as Array[String], "a unit token is (3 HP and two Garbage since Dec 5)")


func test_something_out_of_nothing_copies_tokens_and_not_resources() -> void:
	assert_eq(_run("GRN-08", {"setup": ["field me tok T-02 as RT"], "do": ["play", "= tok me T-02 +1", "= res me contract +1", "= res me iron +0", "= res me redtape +0",
		"= res me ingredient +0", "= res me garbage +0"]}), [] as Array[String], "a Rat and the Contract are copied, the resources are not")


func test_token_auras_and_counts_take_a_contract_without_harm() -> void:
	# Staff Appreciation Dinner, The Eternal Kitchen and Madame Mortadella name "tokens you control": a Contract is one and has no stats
	for id: String in ["GN-08", "GN-15", "GN-16"]:
		for result: Dictionary in CardAudit.run_card(_card(id), CardAudit.expected()[id] as Dictionary):
			assert_eq(result["fails"] as Array, [], "%s with a Contract on the table" % id)


func test_the_event_words_for_a_token_never_mean_a_resource() -> void:
	var run: CardAudit.Run = CardAudit.board(0)
	var iron: CardInstance = run.game.players[0].resources[0]
	var contract: CardInstance = run.game.players[0].tokens[0]
	assert_false(EventFilter._is_type(iron, "token"), "an Iron is not a token")
	assert_true(EventFilter._is_type(iron, "resource"), "it is a resource")
	assert_true(EventFilter._is_type(contract, "token"), "a Contract is a token")
	assert_false(EventFilter._is_type(contract, "resource"), "and not a resource")


# ---- 4. the AI and delayed effects ------------------------------------------------------------------------------------------------


func test_the_necro_control_deck_holds_pink_slip_for_its_processing_delays() -> void:
	var cards: Dictionary = (EnemyDecks.ARCHETYPES["necro_control"] as Dictionary)["cards"] as Dictionary
	assert_false(cards.has("N-16"), "no Processing Delay")
	assert_eq(int(cards.get("N-15", 0)), 5, "two more Pink Slips")


func test_the_ai_plays_processing_cards_and_the_clause() -> void:
	for id: String in ["N-16", "N-35", "N-19"]:
		var result: Dictionary = CardAudit.ai_turn(_card(id), CardAudit.expected()[id] as Dictionary)
		assert_eq(result["fails"] as Array, [], "%s: nothing broken" % id)
		assert_true(bool(result["played"]), "the AI plays %s (%s)" % [id, _card(id).display_name])


func test_what_is_on_its_way_counts_for_its_owner_and_against_the_other() -> void:
	var run: CardAudit.Run = CardAudit.board(0)
	var evaluator: AIEvaluator = AIEvaluator.new(AIPersonality.new())
	assert_eq(evaluator.pending_value(run.game, 0), 0.0, "nothing waiting")
	var held: CardInstance = GameFactory.add_to_hand(run.game, 0, _card("N-35"))
	assert_true(run.game.play_card(0, held.uid), "Pending Approval is played")
	assert_eq(run.game.delayed.size(), 1, "one effect waits")
	assert_gt(evaluator.pending_value(run.game, 0), 0.0, "worth something to its owner")
	assert_lt(evaluator.pending_value(run.game, 1), 0.0, "and against the other seat")


func test_processing_delay_is_aimed_at_the_biggest_enemy_unit() -> void:
	var run: CardAudit.Run = CardAudit.board(1)
	var evaluator: AIEvaluator = AIEvaluator.new(AIPersonality.new())
	var worth: Dictionary = {}
	for name: String in ["E1", "E3"]:  # in seat 1 the names are from its own side: E* are the other side's units
		var game: GameState = run.game.clone()
		var held: CardInstance = GameFactory.add_to_hand(game, 1, _card("N-16"))
		assert_true(game.play_card(1, held.uid, run.ref(name)), "Processing Delay on %s" % name)
		worth[name] = evaluator.pending_value(game, 1)
	assert_gt(float(worth["E3"]), float(worth["E1"]), "the 4/6 is worth more than the 2/2")


# ---- 6. the Buffet's props and the Heap of Rubbish --------------------------------------------------------------------------------


func test_the_buffets_silver_and_white_props_take_no_tree_tint() -> void:
	var style: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/zone_styles/buffet.json")) as Dictionary
	var plain: Array = style.get("plain_cards", []) as Array
	for id: String in ["BUFF-PROP-CUTLERY", "BUFF-PROP-CLOCHE", "BUFF-PROP-CAKESTAND", "BUFF-PROP-CAKESTAND-TALL", "BUFF-PROP-POT", "BUFF-PROP-FLOUR"]:
		assert_true(plain.has(id), "%s keeps its painted colours" % id)
	for id: String in ["BUFF-TREE-BROCCOLI", "BUFF-PLANT-HERB", "BUFF-PLANT-LEEK"]:
		assert_false(plain.has(id), "%s still takes the zone's green" % id)


func test_the_heap_of_rubbish_says_what_it_does() -> void:
	var junk: CardData = _card("JUNK-01")
	assert_true(junk.rules_text.begins_with("Pay 1 to throw it away."), junk.rules_text)
	assert_false(junk.rules_text.contains("lose 1 HP"), "it never took the HP")
	assert_eq(junk.generic_cost, 1, "it costs 1")
	for result: Dictionary in CardAudit.run_card(junk, CardAudit.expected()["JUNK-01"] as Dictionary):
		assert_eq(result["fails"] as Array, [], "1 energy, no HP, gone (seat %d)" % int(result["seat"]))
