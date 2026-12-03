extends GutTest
## Dec 3 sleeves, Part 0: the owner's answers to the Dec 3 decisions. The Dealer's Visor shows the top card of your deck, the
## Fair-Play Badge draws an extra card on your third turn, and the pieces that said "Start every duel with N extra HP" (which gave
## nothing inside a dungeon, where HP is carried from fight to fight) raise max HP instead, one of them with a small restore at the
## start of each duel. The three draw-call budgets are raised.

const TEXTS: Dictionary = {
	"dealers_visor": "You can see the top card of your deck.",
	"fair_play_badge": "Draw an extra card on your third turn.",
	"lucky_sock": "Max HP +2.",
	"lucky_pack_wrapper": "Max HP +1. Gain 10% more XP from everything.",
	"lucky_dice": "Max HP +1, and draw an extra card on your first turn.",
	"steady_sandals": "Max HP +2. Restore 1 HP at the start of each duel.",
}


func _gear(id: String) -> Array[ModifierSource]:
	return [GearAudit.piece(id)] as Array[ModifierSource]


func _profile(ids: Array[String]) -> PlayerProfile:
	var profile: PlayerProfile = PlayerProfile.new()
	profile.max_hp = 30
	for id: String in ids:
		profile.equipment.append(GearAudit.piece(id))
	return profile


func _foe() -> PlayerSetup:
	return PlayerSetup.create(GearAudit.plain_deck(), PlayerProfile.new(), [] as Array[ModifierSource], "Foe")


func _keep(game: GameState) -> void:
	while game.stage == GameState.Stage.MULLIGAN:
		game.keep_hand(game.awaiting_player())


# ---- the texts -----------------------------------------------------------------------------------------------------------------


func test_the_six_pieces_say_what_they_do_now() -> void:
	for id: String in TEXTS.keys():
		assert_eq(GearAudit.piece(id).description, str(TEXTS[id]), id)


func test_no_piece_gives_extra_hp_for_a_duel_any_more() -> void:
	# "Start every duel with N extra HP" did nothing inside a dungeon: no piece of equipment carries the rule now
	for piece: EquipmentData in GearAudit.pieces().values():
		assert_false(piece.description.contains("Start every duel with") and piece.description.contains("extra HP"), "%s: %s" % [piece.id, piece.description])
		for modifier: Modifier in piece.modifiers:
			assert_ne(int(modifier.kind), int(Modifier.Kind.STARTING_HP), "%s still carries starting HP" % piece.id)


func test_the_audit_expectations_hold_in_both_seats() -> void:
	for id: String in TEXTS.keys():
		for seat: int in range(2):
			assert_eq(GearAudit.run_entry(id, GearAudit.expected()[id] as Dictionary, seat), [] as Array[String], "%s, seat %d" % [id, seat])


# ---- the Fair-Play Badge -------------------------------------------------------------------------------------------------------


func test_the_badge_draws_one_extra_card_on_the_third_turn_only() -> void:
	for seat: int in range(2):
		assert_eq(GearAudit.start_check(_gear("fair_play_badge"), "drawn3 +1", seat), "", "seat %d" % seat)
		for other: String in ["drawn1 +0", "drawn2 +0", "drawn4 +0"]:
			assert_eq(GearAudit.start_check(_gear("fair_play_badge"), other, seat), "", "%s, seat %d" % [other, seat])
	assert_ne(GearAudit.start_check(_gear("fair_play_badge"), "drawn3 +0", 0), "", "the check fails when the claim is wrong")


func test_the_badge_in_words() -> void:
	var badge: EquipmentData = GearAudit.piece("fair_play_badge")
	assert_eq(BoonText.modifier_text(badge.modifiers[0]), "draw 1 extra card on your turn 3")
	assert_eq(BoonText.modifier_text(badge.modifiers[0], true), "the enemy draws 1 extra card on turn 3")


# ---- the Dealer's Visor --------------------------------------------------------------------------------------------------------


func test_the_visor_lets_its_wearer_see_the_card_drawn_next() -> void:
	var game: GameState = GearAudit.duel(_gear("dealers_visor"), 0, 0)
	assert_true(game.sees_top_card(0))
	assert_false(game.sees_top_card(1), "the other player sees nothing")
	assert_null(game.top_card_seen(1))
	var top: CardInstance = game.top_card_seen(0)
	assert_not_null(top)
	game.draw_cards(0, 1)
	assert_true(game.players[0].hand.has(top), "the card seen is the card drawn")
	assert_ne(game.top_card_seen(0), top, "and the next one shows")
	var bare: GameState = GearAudit.duel([] as Array[ModifierSource], 0, 0)
	assert_false(bare.sees_top_card(0))
	assert_null(bare.top_card_seen(0), "nothing without the piece")


func test_the_pile_shows_the_top_card_face_up_and_follows_it() -> void:
	var game: GameState = GearAudit.duel(_gear("dealers_visor"), 0, 0)
	var pile: DeckPile = DeckPile.new()
	add_child_autofree(pile)
	pile.setup(0)
	pile.watch(game)
	pile.refresh_top()
	var shown: CardView = pile.top_view()
	assert_not_null(shown, "a card lies face up on the pile")
	assert_eq(shown.data, game.players[0].deck.back().data, "it is the top card")
	assert_ne(shown.mode, CardView.Mode.BACK, "face up")
	await wait_frames(2)
	var holder: Rect2 = (pile.get_node("TopCard") as Control).get_global_rect()
	var drawn: Rect2 = Rect2(shown.get_global_transform() * Vector2.ZERO, CardView.SIZE * shown.scale)
	assert_almost_eq(drawn.position.x, holder.position.x, 1.5, "the card is drawn on the pile, not beside it")
	assert_almost_eq(drawn.position.y, holder.position.y, 1.5)
	assert_almost_eq(drawn.size.x, DeckPile.TOP_SIZE.x, 1.0)
	assert_false(pile.refresh_top(), "nothing is redrawn while the top card stays")
	game.draw_cards(0, 1)
	assert_true(pile.refresh_top(), "a draw changes it")
	await wait_frames(2)
	assert_eq(pile.top_view().data, game.players[0].deck.back().data, "the new top card")
	game.players[0].deck.clear()
	pile.refresh_top()
	await wait_frames(2)
	assert_null(pile.top_view(), "an empty deck shows no card")


func test_the_pile_shows_nothing_without_the_visor_or_for_the_opponent() -> void:
	var bare: GameState = GearAudit.duel([] as Array[ModifierSource], 0, 0)
	var pile: DeckPile = DeckPile.new()
	add_child_autofree(pile)
	pile.setup(0)
	pile.watch(bare)
	pile.refresh_top()
	assert_null(pile.top_view(), "no Visor, no card")
	# the opponent wears it: the human's pile still shows nothing, and the opponent's pile is never watched by the HUD
	var theirs: GameState = GearAudit.duel(_gear("dealers_visor"), 1, 0)
	pile.watch(theirs)
	pile.refresh_top()
	assert_null(pile.top_view(), "the opponent's Visor shows the human nothing")
	assert_true(FileAccess.get_file_as_string("res://ui/battle/battle_hud.gd").contains("_deck_piles[0].watch(game)"), "only the human's pile is watched")


func test_the_hover_wiring_and_the_glossary() -> void:
	var game: GameState = GearAudit.duel(_gear("dealers_visor"), 0, 0)
	var pile: DeckPile = DeckPile.new()
	add_child_autofree(pile)
	pile.setup(0)
	pile.watch(game)
	pile.refresh_top()
	watch_signals(pile)
	pile.get_node("TopCard").mouse_entered.emit()
	assert_signal_emitted(pile, "top_hovered", "hovering the card shows it large")
	pile.get_node("TopCard").mouse_exited.emit()
	assert_signal_emitted(pile, "top_unhovered")
	var found: bool = false
	for tab: int in range(GlossaryPanel.TABS.size()):
		for row: Array in GlossaryPanel.entries(tab):
			if str(row[0]) == "Top card of your deck":
				found = str(row[1]).contains("Dealer's Visor")
	assert_true(found, "the Glossary explains it")


func test_a_rival_never_drafts_the_visor() -> void:
	# the AI plays what it holds and does not plan around the top of its own deck: the piece would be a wasted pick for it
	for kind: String in [DraftArena.KIND_OPEN, DraftArena.KIND_HIGH]:
		assert_true(DraftRules.rival_equipment_excluded(kind).has("dealers_visor"), kind)
	assert_false(DraftRules.rival_equipment_excluded(DraftArena.KIND_OPEN).has("fair_play_badge"), "the Badge works for anyone")


# ---- the HP pieces, dungeons included ------------------------------------------------------------------------------------------


func test_max_hp_pieces_count_in_a_dungeon_run() -> void:
	for pair: Array in [["lucky_sock", 2], ["lucky_pack_wrapper", 1], ["lucky_dice", 1], ["steady_sandals", 2]]:
		var bare: DungeonRun = DungeonRun.enter(_profile([] as Array[String]), GearAudit.plain_deck())
		var run: DungeonRun = DungeonRun.enter(_profile([str(pair[0])] as Array[String]), GearAudit.plain_deck())
		assert_eq(run.max_hp() - bare.max_hp(), int(pair[1]), "%s: max HP in a run" % str(pair[0]))
		assert_eq(run.hp - bare.hp, int(pair[1]), "%s: the run starts that much higher" % str(pair[0]))
		# the second fight of the run: the HP is carried, so the piece still counts (the old text gave nothing here)
		run.lose_hp(6)
		bare.hp = bare.max_hp() - 6
		var fight: GameState = run.start_encounter(_foe())
		var plain_fight: GameState = bare.start_encounter(_foe())
		_keep(fight)
		_keep(plain_fight)
		assert_gte(fight.players[0].hp - plain_fight.players[0].hp, int(pair[1]), "%s: still ahead in a later fight" % str(pair[0]))
		assert_eq(fight.players[0].max_hp - plain_fight.players[0].max_hp, int(pair[1]), "%s: max HP inside the fight" % str(pair[0]))


func test_the_sandals_restore_one_hp_at_the_start_of_every_dungeon_fight() -> void:
	var run: DungeonRun = DungeonRun.enter(_profile(["steady_sandals"] as Array[String]), GearAudit.plain_deck())
	run.lose_hp(10)
	var carried: int = run.hp
	for fight_index: int in range(2):
		var fight: GameState = run.start_encounter(_foe())
		_keep(fight)
		assert_eq(fight.players[0].hp, carried + 1, "fight %d: 1 HP back as the duel starts" % (fight_index + 1))
		fight.winner = 0
		run.finish_encounter(fight)
		assert_eq(run.hp, carried + 1, "and the run keeps it")
		carried = run.hp


func test_the_sandals_never_heal_over_the_maximum() -> void:
	var run: DungeonRun = DungeonRun.enter(_profile(["steady_sandals"] as Array[String]), GearAudit.plain_deck())
	var fight: GameState = run.start_encounter(_foe())
	_keep(fight)
	assert_eq(fight.players[0].hp, run.max_hp(), "at full HP the restore does nothing")


func test_a_draft_wears_the_same_pieces() -> void:
	var pool: Dictionary = {}
	for piece: EquipmentData in DraftEngine.equipment_pool(ContentLibrary.load_all()):
		pool[piece.id] = piece
	for id: String in ["dealers_visor", "fair_play_badge", "steady_sandals", "lucky_dice", "lucky_sock"]:
		assert_true(pool.has(id), "%s can be drafted" % id)
		assert_eq((pool[id] as EquipmentData).description, str(TEXTS[id]), "%s reads the same in a draft" % id)


# ---- the budgets ---------------------------------------------------------------------------------------------------------------


func test_the_three_draw_call_budgets_are_raised() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://docs/perf/budgets.json")) as Dictionary
	if data == null or data.is_empty():
		pending("docs/ is not part of an exported build")
		return
	var frame: Dictionary = data["frame"] as Dictionary
	assert_eq(int(frame["crosspath"]["Medium"]["draw_calls"]), 970, "964 measured on Dec 3")
	assert_eq(int(frame["capital_out"]["Medium"]["draw_calls"]), 720, "716 measured")
	assert_eq(int(frame["capital_in"]["Medium"]["draw_calls"]), 870, "864 measured")
