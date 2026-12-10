extends GutTest
## Dec 9 night (Part B3): a draft still offers cards the player does not own, but the card kept after a full win must be one they
## have unlocked (they own a copy). On the keep screen a locked card is darker, says "Not unlocked yet: earn your first copy to keep
## it." on hover (and when pressed, for a controller) and cannot be kept. With nothing unlocked in the deck there is no card to keep.

const P := Affinity.Type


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


func _own_only(draft: DraftState, keep_ids: Array[String]) -> void:
	var kept: Array[CardData] = []
	for card: CardData in Session.profile.owned_cards:
		if not draft.cards.has(card.id):
			kept.append(card)
	Session.profile.owned_cards = kept
	for id: String in keep_ids:
		Session.add_cards([Session.card_by_id(id)] as Array[CardData])


func _distinct(draft: DraftState) -> Array[String]:
	var ids: Array[String] = []
	for id: String in draft.cards:
		if not ids.has(id):
			ids.append(id)
	return ids


func test_only_an_unlocked_card_can_be_kept() -> void:
	var draft: DraftState = _won_draft(DraftArena.CLASSIC_ID)
	var ids: Array[String] = _distinct(draft)
	_own_only(draft, [ids[1]] as Array[String])
	assert_false(Session.draft_can_keep(ids[0]))
	assert_true(Session.draft_can_keep(ids[1]))
	assert_true(Session.draft_has_keepable())
	assert_true(DraftHubScreen.needs_keep(draft))
	assert_false(Session.draft_keep(ids[0]), "a card that is not unlocked is refused")
	assert_eq(draft.kept_card, "")
	assert_eq(Session.owned_count(ids[0]), 0, "and it is not added")
	assert_true(Session.draft_keep(ids[1]))
	assert_eq(Session.owned_count(ids[1]), 2, "the unlocked one is kept: a second copy")


func test_the_keep_screen_darkens_locked_cards_and_says_why() -> void:
	var draft: DraftState = _won_draft(DraftArena.CLASSIC_ID)
	var ids: Array[String] = _distinct(draft)
	_own_only(draft, [ids[2], ids[4]] as Array[String])
	var screen: OverlayScreen = DraftHubScreen.for_state("", {})
	assert_true(screen is DraftScreen)
	add_child_autofree(screen)
	await wait_frames(3)
	var open_tiles: Array[Node] = screen.find_children("Keep_*", "Button", true, false)
	var locked_tiles: Array[Node] = screen.find_children("Locked_*", "Button", true, false)
	assert_eq(open_tiles.size(), 2, "two cards can be kept")
	assert_eq(locked_tiles.size(), ids.size() - 2, "every other card is locked, and still shown")
	var grid: Node = screen.find_child("KeepGrid", true, false)
	assert_true(str(grid.get_child(0).name).begins_with("Keep_"), "the cards that can be kept come first")
	for node: Node in locked_tiles:
		var tile: Button = node as Button
		assert_eq(tile.tooltip_text, "Not unlocked yet: earn your first copy to keep it.")
		assert_lt((tile.get_child(0) as CanvasItem).modulate.r, 0.6, "shown darker")
		assert_not_null(tile.find_child("LockedTag", true, false))
	for node: Node in open_tiles:
		assert_eq((node as Button).tooltip_text, "")
		assert_eq(((node as Button).get_child(0) as CanvasItem).modulate, Color.WHITE)
	# pressing a locked card keeps nothing and says why (a controller has no hover)
	(locked_tiles[0] as Button).pressed.emit()
	assert_eq(draft.kept_card, "")
	assert_not_null(screen.find_child("KeepLockedNote", true, false))
	(open_tiles[0] as Button).pressed.emit()
	assert_eq(draft.kept_card, str(open_tiles[0].name).trim_prefix("Keep_"))


func test_with_nothing_unlocked_there_is_no_card_to_keep() -> void:
	var draft: DraftState = _won_draft(DraftArena.CLASSIC_ID)
	_own_only(draft, [] as Array[String])
	assert_false(Session.draft_has_keepable())
	assert_false(DraftHubScreen.needs_keep(draft), "straight to the result")
	assert_true(DraftHubScreen.shows(draft))
	for id: String in _distinct(draft):
		assert_false(Session.draft_keep(id))
	assert_eq(Session.KEEP_NONE_LINE, "None of these cards is unlocked yet, so there is no card to keep this time.")


func test_every_draft_mode_goes_through_the_same_rule() -> void:
	# one keep screen and one session function serve every mode (zone tables, Classic, High Rollers, the dungeon drafts, the daily)
	var source: String = FileAccess.get_file_as_string("res://app/game_session.gd")
	assert_string_contains(source, "if draft == null or not draft_can_keep(card_id) or not DraftRun.keep(draft, card_id):")
	var count: int = 0
	for path: String in ["res://ui/draft/draft_screen.gd", "res://ui/draft/draft_hub_screen.gd", "res://app/game_session.gd", "res://core/draft/draft_run.gd"]:
		count += FileAccess.get_file_as_string(path).count("state.kept_card = card_id") + FileAccess.get_file_as_string(path).count("draft.kept_card = ")
	assert_eq(count, 1, "the kept card is set in one place only")
	var draft: DraftState = _won_draft("zone:beefcake")
	var ids: Array[String] = _distinct(draft)
	_own_only(draft, [ids[0]] as Array[String])
	assert_false(Session.draft_keep(ids[1]), "a zone table: locked card refused")
	assert_true(Session.draft_keep(ids[0]))
