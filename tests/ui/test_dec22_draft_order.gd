extends GutTest
## Dec 22, Part D: on the Draft Table the cards the player chooses among are laid out by rarity, highest first: Legendary, Epic,
## Uncommon, Common. Within a rarity a card that cannot be kept yet ("Not unlocked yet") goes last, then by cost, then by name.
## That holds for the pick of three, the prize after a fight (the champion's prize, the Trade Counter) and the keep-one screen
## at the end. An option keeps its own number, so a pick still takes the card it shows; the focus order follows the new order.

const P := Affinity.Type
const R := CardEnums.Rarity
const LOCKED: String = "B-32"  # The Big Unit: reward-locked until the House of Gains is first cleared


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game()
	Session.draft = null
	Session.pending_draft_result = {}
	Session.gold = 1000
	DraftRules.reload()
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))
	Session.flags[str(ZoneCompletion.flag_name("beefcake"))] = true


func after_each() -> void:
	if Session.draft_dungeon_active:
		Session.resolve_draft_dungeon(false)
	Session.draft = null
	Session.pending_draft_result = {}


func _card(card_name: String, rarity: CardEnums.Rarity, cost: int) -> CardData:
	var card: CardData = GameFactory.vanilla(1, 1, cost).duplicate() as CardData
	card.id = card_name
	card.display_name = card_name
	card.rarity = rarity
	return card


## A collectible card of `rarity` that can be kept (general: packs give it), one or two Paths, not in `skip`.
func _general(rarity: CardEnums.Rarity, skip: Array[String] = []) -> String:
	for card: CardData in Session.content.all_collectible():
		if card.rarity == rarity and not skip.has(card.id) and card.paths().size() <= 2 and CardAvailability.kind_of(card) == CardAvailability.Kind.GENERAL \
				and not card.is_token and not card.is_unlimited() and Session.draft_can_keep(card.id):
			return card.id
	return ""


func _names(cards: Array[CardData], order: Array[int]) -> Array[String]:
	var names: Array[String] = []
	for index: int in order:
		names.append(cards[index].display_name)
	return names


## Checks a list of shown card ids against the rule; `what` names the screen.
func _assert_in_order(ids: Array[String], what: String) -> void:
	var last: Array = []
	for id: String in ids:
		var card: CardData = Session.card_by_id(id)
		var key: Array = [DraftOrder.rank(card), 0 if Session.draft_can_keep(id) else 1, DraftOrder.cost(card), card.display_name.to_lower()]
		if not last.is_empty():
			assert_true(last <= key, "%s: %s comes after its neighbour by the rule (%s then %s)" % [what, card.display_name, str(last), str(key)])
		last = key


# ---- The rule itself ----------------------------------------------------------------------------------------------------------------


func test_rarity_goes_legendary_epic_uncommon_common() -> void:
	assert_eq(DraftOrder.RARITY_ORDER, [R.LEGENDARY, R.EPIC, R.UNCOMMON, R.COMMON] as Array[CardEnums.Rarity])
	var cards: Array[CardData] = [_card("common", R.COMMON, 1), _card("legend", R.LEGENDARY, 6), _card("uncommon", R.UNCOMMON, 2), _card("epic", R.EPIC, 4)]
	assert_eq(_names(cards, DraftOrder.positions(cards)), ["legend", "epic", "uncommon", "common"] as Array[String])
	assert_eq(DraftOrder.rank(null), 4, "a missing card goes after everything")
	for rarity: int in R.values():
		assert_true(DraftOrder.RARITY_ORDER.has(rarity), "every rarity has its place")


func test_within_a_rarity_cost_then_name_and_ties_keep_their_order() -> void:
	var cards: Array[CardData] = [_card("zeta", R.EPIC, 2), _card("beta", R.EPIC, 5), _card("alpha", R.EPIC, 5), _card("gamma", R.EPIC, 1),
		_card("twin", R.COMMON, 3), _card("twin", R.COMMON, 3)]
	var order: Array[int] = DraftOrder.positions(cards)
	assert_eq(_names(cards, order), ["gamma", "zeta", "alpha", "beta", "twin", "twin"] as Array[String])
	assert_eq(order.slice(4), [4, 5] as Array[int], "two of the same card keep the order they came in")
	assert_eq(DraftOrder.positions(cards), order, "the same order every time")


func test_locked_cards_go_last_within_their_rarity_only() -> void:
	var cards: Array[CardData] = [_card("cheap locked epic", R.EPIC, 1), _card("dear open epic", R.EPIC, 7), _card("open common", R.COMMON, 1), _card("locked legend", R.LEGENDARY, 9)]
	var locked: Array[bool] = [true, false, false, true]
	assert_eq(_names(cards, DraftOrder.positions(cards, locked)), ["locked legend", "dear open epic", "cheap locked epic", "open common"] as Array[String],
		"a locked Legendary still stands before every Epic; a locked Epic after the open Epics and before the Commons")


func test_every_card_of_the_set_has_a_rarity_the_order_knows() -> void:
	for card: CardData in Session.content.all_collectible():
		assert_lt(DraftOrder.rank(card), 4, card.id)


# ---- The pick of three --------------------------------------------------------------------------------------------------------------


func test_the_pick_of_three_is_laid_out_by_rarity_and_a_click_takes_the_card_shown() -> void:
	assert_true(Session.start_draft("zone:beefcake", [int(P.BEEFCAKE)] as Array[int]), "the draft starts")
	var common: String = _general(R.COMMON)
	var epic: String = _general(R.EPIC)
	var legend: String = _general(R.LEGENDARY)
	assert_ne(common, "")
	assert_ne(epic, "")
	assert_ne(legend, "")
	Session.draft.offer["kind"] = DraftEngine.KIND_CARD
	Session.draft.offer["options"] = [common, legend, epic]
	var screen: DraftScreen = DraftScreen.new()
	add_child_autofree(screen)
	await wait_frames(2)
	var options: Control = screen.find_child("Options", true, false) as Control
	assert_eq(options.get_child_count(), 3)
	var shown: Array[String] = []
	for column: Node in options.get_children():
		shown.append(str(column.name))
	assert_eq(shown, ["Option1", "Option2", "Option0"] as Array[String], "Legendary, Epic, Common from left to right; each keeps its number")
	var x: float = -1.0
	for column: Node in options.get_children():
		assert_gt((column as Control).get_global_rect().position.x, x, "left to right on the screen")
		x = (column as Control).get_global_rect().position.x
	# the focus starts on the first card of the new order
	var first_tile: Button = options.get_child(0).find_child("Card1", true, false) as Button
	assert_not_null(first_tile)
	assert_eq(UiInput.focus_first(options), first_tile, "a controller starts on the highest rarity")
	# and a click takes the card it shows
	var had: int = Session.draft.cards.size()
	first_tile.pressed.emit()
	await get_tree().process_frame
	assert_eq(Session.draft.cards.size(), had + 1)
	assert_eq(Session.draft.cards[had], legend, "the Legendary on the left was taken")


func test_equipment_and_item_offers_keep_their_order() -> void:
	assert_eq(DraftScreen.option_order(["a", "b", "c"], false), [0, 1, 2] as Array[int])


func test_a_locked_card_in_a_pick_stands_last_in_its_rarity() -> void:
	var locked: CardData = Session.card_by_id(LOCKED)
	assert_false(Session.draft_can_keep(LOCKED), "the Big Unit is not unlocked yet")
	var same: String = ""
	for card: CardData in Session.content.all_collectible():
		if card.rarity == locked.rarity and card.id != LOCKED and Session.draft_can_keep(card.id) and card.paths().size() <= 2:
			same = card.id
			break
	assert_ne(same, "", "a card of the same rarity that can be kept")
	var lower: String = _general(R.COMMON)
	var ids: Array = [LOCKED, lower, same]
	var order: Array[int] = DraftScreen.option_order(ids, true)
	if int(locked.rarity) == int(R.COMMON):
		assert_eq(order[order.size() - 1], 0, "last of the Commons")
	else:
		assert_eq(order, [2, 0, 1] as Array[int], "the open card of its rarity, then the locked one, then the lower rarity")


# ---- The prize after a fight (the champion's prize, the Trade Counter) --------------------------------------------------------------


func test_the_champions_prize_is_laid_out_by_rarity_and_takes_the_card_chosen() -> void:
	assert_true(Session.start_draft("zone:beefcake", [int(P.BEEFCAKE)] as Array[int]))
	var guard: int = 0
	while Session.draft.phase == DraftState.PHASE_PICK and guard < 100:
		Session.draft_pick(guard % 3)
		guard += 1
	var uncommon: String = _general(R.UNCOMMON)
	var epic: String = _general(R.EPIC)
	var legend: String = _general(R.LEGENDARY)
	Session.draft.offer = {"kind": DraftEngine.KIND_DUNGEON_PICK, "options": [uncommon, epic, legend], "high": true}
	var screen: DraftScreen = DraftScreen.new()
	screen.dungeon_mode = true
	add_child_autofree(screen)
	await wait_frames(2)
	var title: Label = screen.find_child("DungeonPickTitle", true, false) as Label
	assert_not_null(title)
	assert_string_contains(title.text, "champion's prize")
	var options: Control = screen.find_child("Options", true, false) as Control
	var shown: Array[String] = []
	for tile: Node in options.get_children():
		shown.append(str(tile.name))
	assert_eq(shown, ["Card2", "Card1", "Card0"] as Array[String], "Legendary, Epic, Uncommon")
	# choosing the first shown chooses the Legendary (option 2)
	(options.get_child(0) as Button).pressed.emit()
	await wait_frames(2)
	assert_eq(screen._chosen, 2)
	var take: Button = screen.find_child("TakePick", true, false) as Button
	assert_string_contains(take.text, Session.card_by_id(legend).display_name)
	options = screen.find_child("Options", true, false) as Control
	assert_eq(str(options.get_child(0).name), "Card2", "the order holds after the choice")
	assert_true((options.get_child(0) as Button).button_pressed)


func test_the_trade_counter_is_laid_out_by_rarity() -> void:
	assert_true(Session.start_draft("zone:beefcake", [int(P.BEEFCAKE)] as Array[int]))
	var guard: int = 0
	while Session.draft.phase == DraftState.PHASE_PICK and guard < 100:
		Session.draft_pick(guard % 3)
		guard += 1
	var ids: Array = [_general(R.COMMON), _general(R.LEGENDARY), _general(R.UNCOMMON)]
	Session.draft.offer = {"kind": DraftEngine.KIND_DUNGEON_TRADE, "options": ids}
	var screen: DraftScreen = DraftScreen.new()
	screen.dungeon_mode = true
	add_child_autofree(screen)
	await wait_frames(2)
	var options: Control = screen.find_child("Options", true, false) as Control
	var shown: Array[String] = []
	for tile: Node in options.get_children():
		shown.append(str(tile.name))
	assert_eq(shown, ["Card1", "Card2", "Card0"] as Array[String])


# ---- The keep-one screen ------------------------------------------------------------------------------------------------------------


func _finish_fight(won: bool) -> Dictionary:
	var real: PlayerProfile = Session.profile
	var context: BattleContext = Session.make_draft_battle()
	Session._draft_real_profile = real
	Session.profile = context.draft_profile
	context.game.winner = 0 if won else 1
	return Session.resolve_draft_battle(context)


func _won_draft(challenge_id: String) -> DraftState:
	assert_true(Session.start_draft(challenge_id, [int(P.BEEFCAKE), int(P.GOURMAND)] as Array[int]), "%s starts" % challenge_id)
	var guard: int = 0
	while Session.draft != null and Session.draft.phase == DraftState.PHASE_PICK and guard < 100:
		Session.draft_pick(guard % 3)
		guard += 1
	assert_true(Session.draft_begin_run())
	guard = 0
	while not Session.draft.is_finished() and guard < 8:
		_finish_fight(true)
		guard += 1
	assert_true(Session.draft.full_win())
	return Session.draft


func test_the_keep_one_screen_goes_by_rarity_with_locked_cards_last_in_their_rarity() -> void:
	var draft: DraftState = _won_draft(DraftArena.CLASSIC_ID)
	# make sure every rarity is there, with a locked card and a second copy of one card
	for rarity: CardEnums.Rarity in [R.LEGENDARY, R.EPIC, R.UNCOMMON, R.COMMON]:
		draft.cards.append(_general(rarity))
	draft.cards.append(LOCKED)
	draft.cards.append(draft.cards[0])
	assert_false(Session.draft_can_keep(LOCKED))
	var screen: OverlayScreen = DraftHubScreen.for_state("", {})
	assert_true(screen is DraftScreen)
	add_child_autofree(screen)
	await wait_frames(3)
	var grid: Control = screen.find_child("KeepGrid", true, false) as Control
	assert_not_null(grid)
	var shown: Array[String] = []
	for tile: Node in grid.get_children():
		shown.append(str(tile.name).trim_prefix("Keep_").trim_prefix("Locked_"))
	# each card once
	var distinct: Dictionary = {}
	for id: String in draft.cards:
		distinct[id] = true
	assert_eq(shown.size(), distinct.size(), "each drafted card is shown once, however many copies")
	assert_eq(shown, DraftScreen.keep_order(draft.cards), "the screen shows the order the rule gives")
	_assert_in_order(shown, "keep one")
	# the four rarities appear in the right sequence
	var ranks: Array[int] = []
	for id: String in shown:
		var rank: int = DraftOrder.rank(Session.card_by_id(id))
		if ranks.is_empty() or ranks[ranks.size() - 1] != rank:
			ranks.append(rank)
	assert_eq(ranks, [0, 1, 2, 3] as Array[int], "Legendary, Epic, Uncommon, Common")
	assert_eq(Session.card_by_id(shown[0]).rarity, R.LEGENDARY)
	# the locked card: darker, tagged, and after every card of its rarity that can be kept
	var locked_tile: Button = screen.find_child("Locked_%s" % LOCKED, true, false) as Button
	assert_not_null(locked_tile)
	var locked_rank: int = DraftOrder.rank(Session.card_by_id(LOCKED))
	var at: int = shown.find(LOCKED)
	for index: int in range(shown.size()):
		var other: CardData = Session.card_by_id(shown[index])
		if DraftOrder.rank(other) == locked_rank and Session.draft_can_keep(shown[index]):
			assert_lt(index, at, "%s can be kept: it comes before the locked card of its rarity" % other.display_name)
		if DraftOrder.rank(other) > locked_rank:
			assert_gt(index, at, "%s is of a lower rarity: it comes after" % other.display_name)
	# on the screen the order reads left to right, top to bottom
	var last: Vector2 = Vector2(-1.0, -1.0)
	for tile: Node in grid.get_children():
		var at_px: Vector2 = (tile as Control).get_global_rect().position
		assert_true(at_px.y > last.y + 1.0 or (absf(at_px.y - last.y) <= 1.0 and at_px.x > last.x), "%s follows on the page" % tile.name)
		last = at_px
	# the copy count under a card belongs to the card it is under (Dec 17, the owned line)
	for tile: Node in grid.get_children():
		var id: String = str(tile.name).trim_prefix("Keep_").trim_prefix("Locked_")
		assert_true(OwnedCaption.has_caption(tile as Control), "%s has its owned line" % id)
		assert_eq((tile.get_meta(OwnedCaption.META) as CardData).id, id, "the owned line of %s is its own" % id)
	# the focus starts on the first card of the order, and keeping takes the card pressed
	assert_eq(UiInput.focus_first(grid), grid.get_child(0), "a controller starts on the first card of the list")
	var first_open: Button = null
	for tile: Node in grid.get_children():
		if str(tile.name).begins_with("Keep_"):
			first_open = tile as Button
			break
	assert_not_null(first_open)
	first_open.pressed.emit()
	assert_eq(draft.kept_card, str(first_open.name).trim_prefix("Keep_"))
