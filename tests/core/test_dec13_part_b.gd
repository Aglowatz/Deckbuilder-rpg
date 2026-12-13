extends GutTest
## Dec 13, Part B: the Warden of the Four Seals is four Path trials. The play restriction (single-Path, multi-Path and no-Path cards,
## Infrastructure included), the no-stall rule, the opening hand, trial order and saving, the reward paid once, old saves, the
## renamed seal rule and what happened to the other Warden rules.

const B: Affinity.Type = Affinity.Type.BEEFCAKE
const G: Affinity.Type = Affinity.Type.GOURMAND
const R: Affinity.Type = Affinity.Type.REFUSEMANCER
const N: Affinity.Type = Affinity.Type.NECROCRAT

var _content: ContentSet


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(B)
	_content = Session.content
	VaultTrials.tuning_override.clear()


func after_each() -> void:
	VaultTrials.tuning_override.clear()
	Session.pending_vault_result = {}
	Session.pending_popups.clear()


func _deck_of(ids: Array) -> Deck:
	var made: Deck = Deck.new()
	for id: Variant in ids:
		made.cards.append(_content.card(str(id)))
	return made


## A duel with the trial's rule on seat 0, the hand set to `hand_ids`, in seat 0's main phase with five Beefcake and five Gourmand
## Infrastructure in play (so energy is never the reason a card can't be played).
func _trial_game(path: Affinity.Type, hand_ids: Array) -> GameState:
	var options: GameOptions = GameOptions.new()
	options.first_player = 0
	options.rng_seed = 77
	options.free_mulligan = false
	var game: GameState = GameState.new(options)
	var filler: Array = []
	for i: int in range(20):
		filler.append("BAS-B")
	game.add_player(PlayerSetup.create(_deck_of(filler), null, [VaultTrials.path_source(path)] as Array[ModifierSource], "You"))
	game.add_player(PlayerSetup.create(_deck_of(filler), null, [] as Array[ModifierSource], "Foe"))
	game.start()
	while game.stage == GameState.Stage.MULLIGAN:
		game.keep_hand(game.awaiting_player())
	var player: PlayerState = game.players[0]
	player.hand.clear()
	for id: Variant in hand_ids:
		player.hand.append(game.create_instance(_content.card(str(id)), 0))
	for id: String in ["BAS-B", "BAS-B", "BAS-B", "BAS-G", "BAS-G", "BAS-G", "BAS-R", "BAS-R", "BAS-N", "BAS-N"]:
		var land: CardInstance = game.create_instance(_content.card(id), 0)
		land.exhausted = false
		player.infrastructure.append(land)
	var guard: int = 0
	while not game.in_main_phase() and guard < 10:
		game.advance_phase()
		guard += 1
	return game


func _uid(game: GameState, id: String) -> int:
	for card: CardInstance in game.players[0].hand:
		if card.data.id == id:
			return card.uid
	return -1


func _first_card(filter: Callable) -> CardData:
	for pool: Dictionary in [_content.cards, _content.multipath_cards]:
		var ids: Array = pool.keys()
		ids.sort()
		for id: Variant in ids:
			var card: CardData = pool[id] as CardData
			if card != null and not card.is_token and filter.call(card):
				return card
	return null


# ---- The play restriction --------------------------------------------------------------------------------------------------------


func test_only_cards_of_the_trials_path_can_be_played() -> void:
	var game: GameState = _trial_game(B, ["B-01", "G-01", "BAS-B", "BAS-G"])
	assert_true(game.in_main_phase(), "the hero's main phase")
	assert_true(game.can_play_card(0, _uid(game, "B-01")), "a Beefcake unit in the Beefcake trial")
	assert_false(game.can_play_card(0, _uid(game, "G-01")), "a Gourmand unit can't be played there")
	assert_eq(game.why_not_playable(0, _uid(game, "G-01")), "Only Beefcake cards may be played in this trial.")
	assert_true(game.can_play_infrastructure(0, _uid(game, "BAS-B")), "Beefcake Infrastructure")
	assert_false(game.can_play_infrastructure(0, _uid(game, "BAS-G")), "Infrastructure is held to the Path too")
	assert_eq(game.why_not_playable(0, _uid(game, "BAS-G")), "Only Beefcake cards may be played in this trial.")
	assert_false(game.play_card(0, _uid(game, "G-01")), "and the engine refuses the play itself")
	assert_eq(game.players[0].hand.size(), 4, "the card stays in hand")
	assert_true(game.play_card(0, _uid(game, "B-01")))


func test_spells_traps_and_other_types_are_held_to_the_path_too() -> void:
	for type: CardEnums.CardType in [CardEnums.CardType.SPELL, CardEnums.CardType.TRAP, CardEnums.CardType.TOOL, CardEnums.CardType.WONDER]:
		var off: CardData = _first_card(func(card: CardData) -> bool: return card.type == type and card.paths().size() == 1 and card.is_on_path(G))
		if off == null:
			continue
		var game: GameState = _trial_game(B, [off.id])
		assert_false(game.can_play_card(0, _uid(game, off.id)), "%s (%s) in the Beefcake trial" % [off.display_name, CardEnums.CardType.keys()[type]])
		assert_eq(game.why_not_playable(0, _uid(game, off.id)), "Only Beefcake cards may be played in this trial.")


func test_a_multi_path_card_that_includes_the_path_can_be_played_and_one_that_does_not_cannot() -> void:
	var with_b: CardData = _first_card(func(card: CardData) -> bool: return card.is_unit() and card.is_multipath() and card.paths().size() == 2 and card.is_on_path(B) and card.is_on_path(G))
	var without_b: CardData = _first_card(func(card: CardData) -> bool: return card.is_multipath() and not card.is_on_path(B))
	assert_not_null(with_b, "a Beefcake + Gourmand unit exists")
	assert_not_null(without_b, "a multi-Path card with no Beefcake in it exists")
	var game: GameState = _trial_game(B, [with_b.id, without_b.id])
	assert_false(game.path_barred(0, with_b), "%s is on the trial's Path" % with_b.display_name)
	assert_eq(game.why_not_playable(0, _uid(game, with_b.id)), "", "%s can be played (it has the energy of both its Paths)" % with_b.display_name)
	assert_true(game.path_barred(0, without_b), "%s is not" % without_b.display_name)
	assert_eq(game.why_not_playable(0, _uid(game, without_b.id)), "Only Beefcake cards may be played in this trial.")


func test_a_card_with_no_path_cannot_be_played() -> void:
	var pathless: CardData = _first_card(func(card: CardData) -> bool: return card.is_unit() and card.paths().is_empty() and not card.is_infrastructure())
	assert_not_null(pathless, "a Pathless unit exists")
	var game: GameState = _trial_game(R, [pathless.id])
	assert_false(game.can_play_card(0, _uid(game, pathless.id)), "%s has no Path: the strict reading" % pathless.display_name)
	assert_eq(game.why_not_playable(0, _uid(game, pathless.id)), "Only Refusemancer cards may be played in this trial.")


func test_the_reason_is_given_at_any_time_and_the_other_seat_is_free() -> void:
	var game: GameState = _trial_game(N, ["B-01"])
	game.advance_phase()
	assert_eq(game.why_not_playable(0, _uid(game, "B-01")), "Only Necrocrat cards may be played in this trial.", "outside the main phase too")
	assert_eq(game.only_path(1), Affinity.Type.NEUTRAL, "a seat without the rule plays anything")
	assert_false(game.path_barred(1, _content.card("B-01")))


func test_without_the_rule_nothing_is_barred() -> void:
	var context: BattleContext = Session.make_ninja_battle()
	assert_eq(context.game.only_path(0), Affinity.Type.NEUTRAL)
	assert_eq(context.game.only_path(1), Affinity.Type.NEUTRAL)


# ---- No stall, the opening hand, the discard ------------------------------------------------------------------------------------------


func test_a_hand_of_unplayable_cards_never_stalls_the_fight() -> void:
	var game: GameState = _trial_game(N, ["B-01", "B-01", "G-01", "BAS-B", "BAS-G"])
	var plays: int = 0
	var passes: int = 0
	for action: GameAction in game.legal_actions():
		if action.type == GameAction.Type.PLAY or action.type == GameAction.Type.PLAY_INFRASTRUCTURE:
			plays += 1
		if action.type == GameAction.Type.PASS:
			passes += 1
	assert_eq(plays, 0, "nothing in the hand can be played")
	assert_eq(passes, 1, "and the turn can still be ended")
	var ai: AIPlayer = AIPlayer.for_foe(ZoneDecks.personality(_content, "Balanced"), AIPlayer.Skill.ELITE)
	ai.deterministic = true
	var turn: int = game.turn
	var steps: int = 0
	while game.turn == turn and game.active == 0 and not game.is_over() and steps < 40:
		steps += 1
		var action: GameAction = ai.choose_action(game)
		assert_true(game.apply_action(action), "the AI's choice is legal (step %d)" % steps)
	assert_lt(steps, 40, "the AI ends a turn in which it can play nothing")


func test_a_whole_trial_plays_out_between_two_ais_with_a_deck_that_has_nothing_to_play() -> void:
	# a Beefcake deck in the Necrocrat trial: not one card can be played, and the duel still ends (the Warden wins it)
	var spec: EncounterSpec = EncounterCatalog.vault_trial(N)
	var hero: PlayerSpec = PlayerSpec.make(ProgressionModel.reference_deck(_content, B, 24), 24, "Beefcake")
	var result: BalanceSim.Result = BalanceSim.Result.new()
	var game: GameState = BalanceSim.play_game(_content, hero, spec, 4242, 0, 0, {}, result)
	assert_true(game.is_over(), "the duel ends")
	assert_eq(result.illegal_actions, 0, "no AI tried a barred card")
	assert_eq(result.wins, 0, "and nobody wins a trial without a card of its Path")
	assert_true(game.players[0].field.is_empty() and game.players[0].infrastructure.is_empty(), "the hero never put a card down")


func test_the_opening_hand_of_a_trial_holds_cards_that_can_be_played() -> void:
	# 8 Refusemancer cards (4 Infrastructure) in a deck of 30: without the floor most opening hands hold none
	var ids: Array = []
	for i: int in range(11):
		ids.append("BAS-B")
	for i: int in range(11):
		ids.append("B-01")
	ids.append_array(["BAS-R", "BAS-R", "BAS-R", "BAS-R", "R-06", "R-06", "R-08", "R-08"])
	for seed_value: int in [1, 2, 3, 4, 5, 6]:
		var options: GameOptions = GameOptions.new()
		options.rng_seed = seed_value
		var game: GameState = GameState.new(options)
		game.add_player(PlayerSetup.create(_deck_of(ids), null, [VaultTrials.path_source(R)] as Array[ModifierSource], "You"))
		game.add_player(PlayerSetup.create(_deck_of(ids), null, [] as Array[ModifierSource], "Foe"))
		game.start()
		var infrastructure: int = 0
		var plays: int = 0
		for card: CardInstance in game.players[0].hand:
			if card.data.is_on_path(R):
				if card.data.is_infrastructure():
					infrastructure += 1
				else:
					plays += 1
		assert_gte(infrastructure, GameState.trial_hand_infrastructure, "seed %d: three Refusemancer Infrastructure" % seed_value)
		assert_gte(plays, mini(GameState.trial_hand_plays, game.players[0].hand.size() - GameState.trial_hand_infrastructure), "seed %d: and Refusemancer cards to play in the room left" % seed_value)
		assert_eq(game.players[0].hand.size() + game.players[0].deck.size(), 30, "no card is lost or made")
		if game.options.free_mulligan and game.mulligan(0):
			var again: int = 0
			for card: CardInstance in game.players[0].hand:
				if card.data.is_on_path(R) and card.data.is_infrastructure():
					again += 1
			assert_gte(again, GameState.trial_hand_infrastructure, "seed %d: the mulligan's hand too" % seed_value)


func test_at_the_hand_limit_the_ai_lets_the_barred_cards_go_first() -> void:
	var game: GameState = _trial_game(B, ["B-01", "G-22", "B-12", "G-29", "BAS-B"])
	game.pending_toss = 2
	var ai: AIPlayer = AIPlayer.for_foe(ZoneDecks.personality(_content, "Balanced"), AIPlayer.Skill.ELITE)
	var action: GameAction = ai._choose_discard(game, 0)
	var tossed: Array[String] = []
	for uid: int in action.uids:
		tossed.append(game.players[0].find_hand(uid).data.id)
	tossed.sort()
	assert_eq(tossed, ["G-22", "G-29"] as Array[String], "the two costly Gourmand cards go, though they are worth the most anywhere else")


# ---- Each trial's fight ------------------------------------------------------------------------------------------------------------


func test_each_trial_is_a_duel_with_the_rule_on_both_seats_and_a_warden_of_that_path() -> void:
	for path: Affinity.Type in VaultTrials.PATHS:
		var context: BattleContext = Session.make_vault_battle(int(path))
		var label: String = VaultTrials.trial_name(path)
		assert_true(context.is_vault_boss, label)
		assert_eq(context.vault_trial, int(path), label)
		assert_eq(context.enemy_name, VaultGuardian.DISPLAY_NAME)
		assert_eq(context.game.only_path(0), path, "%s: the hero's seat" % label)
		assert_eq(context.game.only_path(1), path, "%s: the Warden's seat" % label)
		assert_eq(context.game.players[1].hp, VaultTrials.hp(path), "%s: the Warden's HP" % label)
		for card: CardData in VaultTrials.deck(_content, path).cards:
			assert_true(card.is_on_path(path), "%s: the Warden's %s is of the trial's Path" % [label, card.display_name])
		var stages: Array[CardData] = VaultTrials.guardians_modifier(path).tokens
		assert_eq(stages.size(), VaultTrials.stage_ids(path).size(), "%s: every guardian exists" % label)
		for guardian: CardData in stages:
			assert_true(guardian.is_unit() and guardian.is_on_path(path), "%s: the guardian %s belongs to the trial's Path" % [label, guardian.display_name])
		for index: int in range(1, stages.size()):
			assert_gte(stages[index].attack + stages[index].defense, stages[index - 1].attack + stages[index - 1].defense, "%s: the guardians never get smaller" % label)


func test_the_trial_badge_wears_its_paths_colour_and_icon() -> void:
	for path: Affinity.Type in VaultTrials.PATHS:
		var context: BattleContext = Session.make_vault_battle(int(path))
		var badge: RuleBadges.Badge = context.rule_badges[0]
		assert_eq(badge.name, "%s Trial" % Affinity.display_name(path))
		assert_eq(badge.text, "Only %s cards may be played." % Affinity.display_name(path))
		assert_eq(badge.line(), "%s Trial: Only %s cards may be played." % [Affinity.display_name(path), Affinity.display_name(path)])
		assert_eq(badge.icon, PathIcons.icon(path), "the Path's icon")
		assert_eq(badge.color(), PathPalette.main(path), "the Path's colour")
		assert_eq(badge.side, RuleBadges.SIDE_BOTH, "it binds both players")
	assert_ne(Session.make_vault_battle(int(B)).rule_badges[0].color(), Session.make_vault_battle(int(N)).rule_badges[0].color())


func test_the_seal_rule_has_its_new_name_and_text_in_every_trial() -> void:
	for path: Affinity.Type in VaultTrials.PATHS:
		var context: BattleContext = Session.make_vault_battle(int(path))
		var names: Array[String] = []
		for badge: RuleBadges.Badge in context.rule_badges:
			names.append(badge.name)
		assert_eq(context.rule_badges[1].name, "Guardians Protect the Seals")
		assert_eq(context.rule_badges[1].text, "Each turn, the seal sends a guardian.")
		assert_false(names.has("The Seals Send Guardians"), "the old name is gone")
		assert_false(names.has("Four Seals"), "the flat +1/+1 of the four seals at once is dropped")
		assert_true(names.has("Setting Up"), "the boss's setup window is kept")
		assert_false(names.has("The Seal of Iron Breaks") or names.has("The Last Seal"), "the two seal events have one-seal names")
		var events: Array[String] = []
		for trigger: EncounterScripts.Trigger in EncounterScripts.triggers(VaultTrials.rules_key(path)):
			events.append(trigger.name)
		assert_eq(events, ["The Seal Cracks", "The Seal Gives Way"] as Array[String], "one seal per trial: it cracks at half health and gives way near the end")
	assert_false(EncounterModifiers.has_rules("town:vault"), "the old single fight's rules are gone")
	assert_eq(EncounterScripts.triggers_for_entry(VaultGuardian.DISPLAY_NAME).size(), 2, "the Collection Book lists the two events once, not once per trial")


func test_the_seal_sends_a_guardian_of_the_trials_path_each_turn_and_it_is_a_token() -> void:
	var context: BattleContext = Session.make_vault_battle(int(B))
	var game: GameState = context.game
	while game.stage == GameState.Stage.MULLIGAN:
		game.keep_hand(game.awaiting_player())
	var guard: int = 0
	while game.players[1].scripted_summon_count < 2 and not game.is_over() and guard < 400:
		guard += 1
		game.apply_action(GameAction.pass_phase(game.awaiting_player()))
	assert_eq(game.players[1].scripted_summon_count, 2, "two of the Warden's turns, two guardians")
	var guardians: int = 0
	for card: CardInstance in game.players[1].field:
		if card.data.id == VaultTrials.stage_ids(B)[0]:
			guardians += 1
			assert_true(card.is_token(), "a guardian made from a real card leaves no card behind")
	assert_gte(guardians, 1)


# ---- Order, saving, the reward ------------------------------------------------------------------------------------------------------


func _finish(path: Affinity.Type, won: bool) -> Dictionary:
	var context: BattleContext = Session.make_vault_battle(int(path))
	context.won = won
	Session._complete_vault_challenge(context)
	var result: Dictionary = Session.pending_vault_result
	Session.pending_vault_result = {}
	return result


func test_trials_are_won_in_any_order_saved_one_by_one_and_the_reward_is_paid_once() -> void:
	for zone_id: String in VaultGuardian.ZONE_IDS:
		Session.pull_vault_lever(zone_id)
	assert_eq(Session.vault_trials_won(), 0)
	var essence_before: int = Session.profile.essence_of(G)
	var first: Dictionary = _finish(N, true)
	assert_true(Session.vault_trial_won(N), "any trial can be the first")
	assert_eq(int(first["left"]), 3)
	assert_false(bool(first["first_win"]), "no reward yet")
	assert_false(Session.vault_defeated())
	assert_eq(Session.profile.essence_of(G), essence_before, "nothing is paid for one trial")
	var lost: Dictionary = _finish(B, false)
	assert_false(Session.vault_trial_won(B), "a lost trial is not passed")
	assert_true(Session.vault_trial_won(N), "and losing it loses nothing else")
	assert_eq(int(lost["left"]), 3)
	_finish(G, true)
	var third: Dictionary = _finish(B, true)
	assert_eq(int(third["left"]), 1)
	assert_false(Session.vault_defeated(), "three of four: the vault stays shut")
	assert_false(Session.quest_log.is_completed(VaultGuardian.QUEST_ID))
	var last: Dictionary = _finish(R, true)
	assert_eq(int(last["left"]), 0)
	assert_true(bool(last["first_win"]), "the fourth trial opens the vault")
	assert_true(Session.vault_defeated())
	assert_eq(Session.profile.essence_of(G), essence_before + VaultGuardian.REWARD_ESSENCE_PER_PATH, "20 essence of each Path")
	assert_true(Session.profile.owned_equipment.has(_content.equipment_piece(VaultGuardian.REWARD_EQUIPMENT_ID)), "the Four-Seal Signet")
	assert_true(Session.cosmetics.owns(VaultGuardian.REWARD_COSMETIC_ID), "the cloak")
	assert_true(Session.quest_log.is_completed(VaultGuardian.QUEST_ID))
	var again: Dictionary = _finish(R, true)
	assert_false(bool(again["first_win"]), "the reward is never paid twice")
	assert_eq(Session.profile.essence_of(G), essence_before + VaultGuardian.REWARD_ESSENCE_PER_PATH)


func test_the_boss_card_pick_comes_once_with_the_last_trial() -> void:
	var early: BattleContext = Session.make_vault_battle(int(B))
	early.won = true
	assert_eq(Session.world_pick_kind(early), "", "no boss pick for the first three trials")
	for path: Affinity.Type in [B, G, R]:
		Session.set_flag(VaultTrials.flag_for(path))
	var last: BattleContext = Session.make_vault_battle(int(N))
	last.won = true
	assert_eq(Session.world_pick_kind(last), "boss", "the last trial gives the Warden's boss pick")


func test_progress_survives_a_save_and_a_load() -> void:
	Session.set_flag(VaultTrials.flag_for(G))
	Session.set_flag(VaultTrials.flag_for(N))
	var data: Dictionary = Session.to_dict()
	Session.new_game()
	Session.ensure_game(B)
	assert_eq(Session.vault_trials_won(), 0)
	Session.from_dict(data)
	assert_true(Session.vault_trial_won(G) and Session.vault_trial_won(N), "won trials are in the save")
	assert_false(Session.vault_trial_won(B) or Session.vault_trial_won(R))
	assert_eq(VaultTrials.next_open(Session.flags), B, "the next trial in the door's order")


func test_an_old_save_that_beat_the_single_fight_counts_as_all_four() -> void:
	Session.set_flag(VaultGuardian.FLAG_DEFEATED)
	assert_eq(Session.vault_trials_won(), 4, "all four trials count as passed")
	assert_true(VaultTrials.all_won(Session.flags))
	var essence: int = Session.profile.essence_of(B)
	var result: Dictionary = _finish(B, true)
	assert_false(bool(result["first_win"]), "its reward was paid then and is not paid again")
	assert_eq(Session.profile.essence_of(B), essence)


func test_an_old_save_mid_progress_starts_at_zero_trials() -> void:
	for zone_id: String in VaultGuardian.ZONE_IDS:
		Session.pull_vault_lever(zone_id)
	assert_true(Session.vault_unlocked(), "the four levers still open the cellar")
	assert_eq(Session.vault_trials_won(), 0)
	assert_eq(VaultTrials.remaining(Session.flags), 4)


# ---- The Warden's lines ---------------------------------------------------------------------------------------------------------------


func test_the_warden_never_names_the_paths() -> void:
	var lines: Array[String] = []
	for list: Array[String] in [VaultTrials.MEET_LINES, VaultTrials.RETURN_LINES, VaultTrials.CHOSEN_LINES, VaultTrials.TRIAL_WON_LINES, VaultTrials.TRIAL_LOST_LINES, VaultTrials.ALL_WON_LINES]:
		lines.append_array(list)
	for path: Affinity.Type in VaultTrials.PATHS:
		for trigger: EncounterScripts.Trigger in EncounterScripts.triggers(VaultTrials.rules_key(path)):
			lines.append(trigger.line)
	lines.append(str(BossIntros.find(VaultGuardian.DISPLAY_NAME).get("line", "")))
	for line: String in lines:
		for path: Affinity.Type in VaultTrials.PATHS:
			assert_false(line.contains(Affinity.display_name(path)), "'%s' names no Path" % line)
		assert_false(line.to_lower().contains("four paths"), "'%s' does not count them out either" % line)
	assert_true(" ".join(VaultTrials.MEET_LINES).contains("Prove mastery of the Paths"))


func test_his_lines_say_how_many_trials_remain() -> void:
	assert_eq(VaultTrials.greeting({}), VaultTrials.MEET_LINES, "the first visit explains the trials")
	var flags: Dictionary = {String(VaultTrials.FLAG_MET): true, String(VaultTrials.flag_for(B)): true}
	assert_string_contains(VaultTrials.greeting(flags)[0], "Three trials remain.")
	assert_string_contains(VaultTrials.result_lines(true, 2)[0], "Two trials remain.")
	assert_string_contains(VaultTrials.result_lines(true, 1)[0], "One trial remains.")
	assert_eq(VaultTrials.result_lines(false, 3), VaultTrials.TRIAL_LOST_LINES)
	assert_eq(VaultTrials.result_lines(true, 0), VaultTrials.ALL_WON_LINES, "the last trial has its own lines")
	for line: String in VaultTrials.result_lines(true, 3) + VaultTrials.greeting(flags):
		assert_false(line.contains("{"), "no unfilled word in '%s'" % line)
