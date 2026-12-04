extends GutTest
## The Path-ology Lab's Night Shift Break Room. Nov 20 made it "heal 5 for a cost". Dec 4 (Part C4, the owner): it no longer heals; it
## gives a card effect for the run instead - a copy of your costliest card, your cheapest card left in a locker, or an extra card in
## the next fight's opening hand - or nothing. Primm's Castle keeps its full heal.

const ROOM: int = 9


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	CardSet.load_all()


func _event() -> DungeonEvent:
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.find("D-LAB")
	return DungeonBuilder.build_def(plan).event(DungeonBuilder.event_id_of(plan, ROOM))


func test_the_break_room_is_a_choice_room_not_a_shrine() -> void:
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.find("D-LAB")
	var content: Dictionary = DungeonCatalog.content_for("D-LAB")
	for node: DungeonCatalog.BlueprintNode in plan.nodes:
		if node.number == ROOM:
			assert_eq(node.node_name, "Night Shift Break Room")
			assert_eq(node.type, "event", "the dungeon list calls it an event now, not a heal")
			assert_eq(DungeonBuilder.node_kind(node, content), DungeonMap.Kind.EVENT, "a choice room")
		assert_ne(DungeonBuilder.node_kind(node, content), DungeonMap.Kind.SHRINE, "the Lab has no full heal (%s)" % node.node_name)


func test_no_choice_of_the_break_room_heals_or_costs_gold() -> void:
	var event: DungeonEvent = _event()
	assert_not_null(event)
	assert_eq(event.choices.size(), 4, "copy, trim, coffee, nothing")
	var kinds: Array[int] = []
	for choice: DungeonEvent.Choice in event.choices:
		assert_eq(choice.gold_cost(), 0)
		for outcome: DungeonEvent.Outcome in choice.outcomes:
			kinds.append(int(outcome.kind))
			assert_ne(outcome.kind, DungeonEvent.OutcomeKind.HEAL, "the Break Room no longer heals")
	assert_has(kinds, int(DungeonEvent.OutcomeKind.COPY_CARD))
	assert_has(kinds, int(DungeonEvent.OutcomeKind.TRIM_CARD))
	assert_has(kinds, int(DungeonEvent.OutcomeKind.BOON))
	for index: int in range(3):
		assert_false(event.choices[index].hint().is_empty(), "choice %d says what it does" % index)


func test_the_photocopier_copies_the_costliest_card_for_this_run_only() -> void:
	var run: DungeonRun = DungeonRun.enter(Session.profile, Session.deck)
	run.hp = 4
	var size_before: int = run.current_deck().size()
	var real_before: int = Session.deck.size()
	var best: CardData = EventResolver.pick_by_cost(run, true)
	assert_not_null(best)
	for card: CardData in run.current_deck().cards:
		if not card.is_basic:
			assert_true(card.energy_value() <= best.energy_value(), "%s is not costlier than the pick" % card.display_name)
	var result: EventResolver.Result = EventResolver.resolve(_event(), 0, run, Session.content, 0, false)
	assert_true(result.ok)
	assert_eq(result.copied_cards.size(), 1)
	assert_eq(result.copied_cards[0], best)
	assert_eq(run.current_deck().size(), size_before + 1, "one more card in the run's deck")
	assert_eq(Session.deck.size(), real_before, "the real deck is untouched")
	assert_eq(result.cards.size(), 0, "nothing is added to the collection")
	assert_eq(run.hp, 4, "no heal")
	var chips: Array[Array] = EventScreen.summary_chips(result)
	assert_true(str(chips[0][1]).contains(best.display_name), "the result names the card")
	# the same deck always gives the same card
	assert_eq(EventResolver.pick_by_cost(DungeonRun.enter(Session.profile, Session.deck), true), best)


func test_the_locker_takes_the_cheapest_non_basic_card_for_this_run() -> void:
	var run: DungeonRun = DungeonRun.enter(Session.profile, Session.deck)
	var weakest: CardData = EventResolver.pick_by_cost(run, false)
	assert_not_null(weakest)
	assert_false(weakest.is_basic)
	var size_before: int = run.current_deck().size()
	var result: EventResolver.Result = EventResolver.resolve(_event(), 1, run, Session.content, 0, false)
	assert_true(result.ok)
	if size_before > run.min_deck_size():
		assert_eq(result.lost_cards.size(), 1)
		assert_eq(result.lost_cards[0], weakest)
		assert_eq(run.current_deck().size(), size_before - 1)
	else:
		assert_eq(result.lost_cards.size(), 0, "a deck at the smallest legal size loses nothing")
		assert_eq(result.notes.size(), 1)
	assert_eq(Session.deck.size(), size_before, "the real deck is untouched")


func test_the_locker_never_takes_a_deck_below_the_smallest_legal_size() -> void:
	var run: DungeonRun = DungeonRun.enter(Session.profile, Session.deck)
	while run.current_deck().size() > run.min_deck_size():
		var victim: CardData = EventResolver.pick_by_cost(run, false)
		if victim == null or not run.lose_card(victim):
			break
	var size_now: int = run.current_deck().size()
	var result: EventResolver.Result = EventResolver.resolve(_event(), 1, run, Session.content, 0, false)
	assert_eq(run.current_deck().size(), size_now)
	assert_eq(result.lost_cards.size(), 0)
	assert_false(result.notes.is_empty(), "and it says why")


func test_the_coffee_gives_one_more_opening_card_in_the_next_fight_only() -> void:
	var run: DungeonRun = DungeonRun.enter(Session.profile, Session.deck)
	run.hp = 4  # the coffee takes 2 of them
	var result: EventResolver.Result = EventResolver.resolve(_event(), 2, run, Session.content, 0, false)
	assert_true(result.ok)
	assert_eq(run.hp, 2, "no heal: the coffee costs 2 HP (no choice in a dungeon is purely good)")
	assert_eq(result.boons.size(), 1)
	var boon: ModifierSource = result.boons[0]
	assert_eq(boon.source_name, "Night-Shift Coffee")
	assert_false(BoonText.is_curse(boon), "a boon; its price is the 2 HP")
	assert_eq(boon.fights_left, 1, "for the next fight only")
	assert_eq(boon.modifiers.size(), 1)
	assert_eq(boon.modifiers[0].kind, Modifier.Kind.OPENING_HAND_SIZE)
	assert_eq(boon.modifiers[0].value, 1)


func test_walking_on_changes_nothing() -> void:
	var run: DungeonRun = DungeonRun.enter(Session.profile, Session.deck)
	run.hp = 4
	var size_before: int = run.current_deck().size()
	var none: EventResolver.Result = EventResolver.resolve(_event(), 3, run, Session.content, 500, false)
	assert_true(none.ok)
	assert_eq([none.hp_delta, none.gold_delta, none.boons.size(), none.copied_cards.size(), none.lost_cards.size()], [0, 0, 0, 0, 0])
	assert_eq(run.hp, 4)
	assert_eq(run.current_deck().size(), size_before)


func test_primms_castle_keeps_its_full_heal() -> void:
	var left: Array[String] = []
	for room: Array in DungeonBuilder.full_heal_rooms():
		left.append("%s %s" % [str(room[0]), str(room[1])])
	assert_has(left, "D-PC Resistance Safe Room")
