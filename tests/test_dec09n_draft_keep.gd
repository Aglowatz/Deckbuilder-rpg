extends GutTest
## Dec 9 night (Part B3) and Dec 10 (Part D2): after a full win one drafted card is kept. Only a REWARD-LOCKED card (earned from a
## quest, a dungeon or a boss: zone bosses, signature cards, Trey, the Wanderer, Bellows, the four-Path legendary...) is "Not unlocked
## yet" until the player has earned its first copy. A card that packs or Auntie Alembic can give may be kept even with no copy
## owned. A card of three or four Paths is sealed until Primm is defeated, and a foe's own card is never kept. On the keep screen
## a card that cannot be kept is darker, says why on hover (and when pressed, for a controller) and cannot be chosen.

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


const LOCKED: String = "B-32"  # The Big Unit: the House of Gains' first clear
const FOE_ONLY: String = "NB-16"  # Chancellor Clench, Iron Regent


## Leaves the player with no copy of any drafted card.
func _own_none(draft: DraftState) -> void:
	var kept: Array[CardData] = []
	for card: CardData in Session.profile.owned_cards:
		if not draft.cards.has(card.id):
			kept.append(card)
	Session.profile.owned_cards = kept
	Session.earned_cards = {}


func _distinct(draft: DraftState) -> Array[String]:
	var ids: Array[String] = []
	for id: String in draft.cards:
		if not ids.has(id):
			ids.append(id)
	return ids


## A card of exactly `count` Paths that packs can give (GENERAL).
func _general_of(count: int) -> String:
	for card: CardData in Session.content.all_collectible():
		if card.paths().size() == count and CardAvailability.kind_of(card) == CardAvailability.Kind.GENERAL and not card.is_token and not card.is_unlimited():
			return card.id
	return ""


func test_a_card_from_packs_or_alchemy_can_be_kept_without_owning_one() -> void:
	var draft: DraftState = _won_draft(DraftArena.CLASSIC_ID)
	_own_none(draft)
	var general: String = ""
	for id: String in _distinct(draft):
		var card: CardData = Session.card_by_id(id)
		if CardAvailability.kind_of(card) == CardAvailability.Kind.GENERAL and card.paths().size() < 3:
			general = id
			break
	assert_ne(general, "", "the draft holds a general card")
	assert_eq(Session.owned_count(general), 0, "the player owns no copy")
	assert_eq(Session.draft_keep_block(general), "")
	assert_true(Session.draft_can_keep(general))
	assert_true(Session.draft_keep(general), "and it is kept: the collection grows")
	assert_eq(Session.owned_count(general), 1)
	# a two-Path card (Auntie Alembic's kind) is a general card too
	var dual: String = _general_of(2)
	assert_ne(dual, "")
	assert_true(Session.draft_can_keep(dual), "a two-Path card can be kept")


func test_only_reward_locked_cards_wait_for_their_first_copy() -> void:
	var draft: DraftState = _won_draft(DraftArena.CLASSIC_ID)
	_own_none(draft)
	draft.cards.append(LOCKED)
	draft.cards.append(FOE_ONLY)
	assert_true(CardAvailability.is_reward_locked(Session.card_by_id(LOCKED)))
	assert_eq(Session.draft_keep_block(LOCKED), "Not unlocked yet: earn your first copy to keep it.")
	assert_eq(Session.draft_keep_tag(LOCKED), "Not unlocked yet")
	assert_false(Session.draft_keep(LOCKED), "refused")
	assert_eq(draft.kept_card, "")
	assert_eq(Session.owned_count(LOCKED), 0, "and not added")
	assert_eq(Session.draft_keep_block(FOE_ONLY), "A foe's own card: it can't be kept.")
	assert_false(Session.draft_keep(FOE_ONLY))
	# every reward-locked card of the game is locked for a player who earned none, and no general card is
	var locked_count: int = 0
	for card: CardData in Session.content.all_collectible():
		if card.is_token or card.is_unlimited():
			continue
		if CardAvailability.is_reward_locked(card):
			locked_count += 1
			assert_false(Session.draft_can_keep(card.id), "%s is reward-locked" % card.display_name)
		elif CardAvailability.kind_of(card) == CardAvailability.Kind.GENERAL and card.paths().size() < 3:
			assert_true(Session.draft_can_keep(card.id), "%s is a general card" % card.display_name)
	assert_eq(locked_count, 26, "the reward-locked list (docs/design/draft_keep_rule_dec10.md)")
	# once the first copy is earned, it can be kept
	Session.add_cards([Session.card_by_id(LOCKED)] as Array[CardData])
	assert_true(Session.draft_can_keep(LOCKED))
	assert_true(Session.draft_keep(LOCKED))
	assert_eq(Session.owned_count(LOCKED), 2)


func test_three_and_four_path_cards_stay_sealed_until_primm_is_defeated() -> void:
	var draft: DraftState = _won_draft(DraftArena.CLASSIC_ID)
	var tri: String = _general_of(3)
	assert_ne(tri, "")
	draft.cards.append(tri)
	Session.flags.erase(str(MultiPathLock.FLAG_UNLOCKED))
	assert_eq(Session.draft_keep_block(tri), Villain.fill("Sealed: cards of three or four Paths are sealed until {villain} is defeated."))
	assert_eq(Session.draft_keep_tag(tri), "Sealed")
	assert_false(Session.draft_keep(tri))
	Session.set_flag(MultiPathLock.FLAG_UNLOCKED)
	assert_true(Session.draft_can_keep(tri), "open once Primm is defeated")


func test_the_keep_screen_darkens_locked_cards_and_says_why() -> void:
	var draft: DraftState = _won_draft(DraftArena.CLASSIC_ID)
	_own_none(draft)
	var tri: String = _general_of(3)
	draft.cards.append(LOCKED)
	draft.cards.append(tri)
	Session.flags.erase(str(MultiPathLock.FLAG_UNLOCKED))
	var ids: Array[String] = _distinct(draft)
	var screen: OverlayScreen = DraftHubScreen.for_state("", {})
	assert_true(screen is DraftScreen)
	add_child_autofree(screen)
	await wait_frames(3)
	var open_tiles: Array[Node] = screen.find_children("Keep_*", "Button", true, false)
	var locked_tiles: Array[Node] = screen.find_children("Locked_*", "Button", true, false)
	var expected_locked: int = 0
	for id: String in ids:
		if not Session.draft_can_keep(id):
			expected_locked += 1
	assert_eq(locked_tiles.size(), expected_locked)
	assert_eq(open_tiles.size(), ids.size() - expected_locked, "every general card can be kept, owned or not")
	assert_gt(open_tiles.size(), locked_tiles.size(), "most of the deck can be kept (Dec 9 night: almost none could)")
	var grid: Node = screen.find_child("KeepGrid", true, false)
	# Dec 22 (Part D): the list goes by rarity; inside a rarity the cards that can be kept come first
	var locked_seen: Dictionary = {}
	for tile: Node in grid.get_children():
		var shown: CardData = Session.card_by_id(str(tile.name).trim_prefix("Keep_").trim_prefix("Locked_"))
		if str(tile.name).begins_with("Locked_"):
			locked_seen[int(shown.rarity)] = true
		else:
			assert_false(locked_seen.has(int(shown.rarity)), "%s can be kept: it comes before the locked cards of its rarity" % shown.display_name)
	var locked_tile: Button = screen.find_child("Locked_%s" % LOCKED, true, false) as Button
	assert_not_null(locked_tile)
	assert_string_contains(locked_tile.tooltip_text, "Not unlocked yet: earn your first copy to keep it.")
	assert_string_contains(locked_tile.tooltip_text, "The House of Gains, first clear", "and where it is earned")
	assert_eq((locked_tile.find_child("LockedTag", true, false) as Label).text, "Not unlocked yet")
	assert_lt((locked_tile.get_child(0) as CanvasItem).modulate.r, 0.6, "shown darker")
	var sealed_tile: Button = screen.find_child("Locked_%s" % tri, true, false) as Button
	assert_not_null(sealed_tile)
	assert_string_contains(sealed_tile.tooltip_text, "Sealed: cards of three or four Paths are sealed until")
	assert_eq((sealed_tile.find_child("LockedTag", true, false) as Label).text, "Sealed")
	for node: Node in open_tiles:
		assert_eq((node as Button).tooltip_text, "")
		assert_eq(((node as Button).get_child(0) as CanvasItem).modulate, Color.WHITE)
	# pressing a locked card keeps nothing and says why (a controller has no hover)
	locked_tile.pressed.emit()
	assert_eq(draft.kept_card, "")
	assert_not_null(screen.find_child("KeepLockedNote", true, false))
	(open_tiles[0] as Button).pressed.emit()
	assert_eq(draft.kept_card, str(open_tiles[0].name).trim_prefix("Keep_"))


func test_with_nothing_to_keep_the_result_comes_straight_away() -> void:
	var draft: DraftState = _won_draft(DraftArena.CLASSIC_ID)
	draft.cards.assign([LOCKED, FOE_ONLY] as Array[String])
	_own_none(draft)
	assert_false(Session.draft_has_keepable())
	assert_false(DraftHubScreen.needs_keep(draft), "straight to the result")
	assert_true(DraftHubScreen.shows(draft))
	for id: String in _distinct(draft):
		assert_false(Session.draft_keep(id))
	assert_eq(Session.KEEP_NONE_LINE, "None of these cards can be kept yet, so there is no card to keep this time.")


func test_every_draft_mode_goes_through_the_same_rule() -> void:
	# one keep screen and one session function serve every mode (zone tables, Classic, High Rollers, the dungeon drafts, the daily)
	var source: String = FileAccess.get_file_as_string("res://app/game_session.gd")
	assert_string_contains(source, "if draft == null or not draft_can_keep(card_id) or not DraftRun.keep(draft, card_id):")
	var count: int = 0
	for path: String in ["res://ui/draft/draft_screen.gd", "res://ui/draft/draft_hub_screen.gd", "res://app/game_session.gd", "res://core/draft/draft_run.gd"]:
		count += FileAccess.get_file_as_string(path).count("state.kept_card = card_id") + FileAccess.get_file_as_string(path).count("draft.kept_card = ")
	assert_eq(count, 1, "the kept card is set in one place only")
	var draft: DraftState = _won_draft("zone:beefcake")
	_own_none(draft)
	draft.cards.append(LOCKED)
	assert_false(Session.draft_keep(LOCKED), "a zone table: a reward-locked card is refused")
	var general: String = ""
	for id: String in _distinct(draft):
		if CardAvailability.kind_of(Session.card_by_id(id)) == CardAvailability.Kind.GENERAL:
			general = id
			break
	assert_true(Session.draft_keep(general), "and a general one is kept with no copy owned")
