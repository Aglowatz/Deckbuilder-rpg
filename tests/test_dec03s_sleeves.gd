extends GutTest
## Dec 3 sleeves, Part A: card sleeves. Every saved deck has a sleeve of its own (the back its cards show in a duel), the draft deck
## too; six painted backs are open from the start and six more unlock (a zone leader's when their zone is freed, the Grand
## Clashatorium's when the arena is cleared, the Shuffle House's when the Shuffled Halls are cleared); a locked sleeve cannot be
## chosen; a save from before sleeves has every sleeve it already earned. Part B: Escape closes "Choose a campaign".

const OLD_SAVES: String = "res://tests/fixtures/old_saves/"

var _toasts_before: ToastLayer


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.set_flag(&"tip_deck")
	Session.draft = null
	InputDevice.set_kind(InputDevice.Kind.KEYBOARD)
	_toasts_before = Session.toasts


func after_each() -> void:
	Session.toasts = _toasts_before
	Session.draft = null
	InputDevice.set_kind(InputDevice.Kind.KEYBOARD)


func after_all() -> void:
	Session.save_enabled = false
	Session.new_game()


func _free_zone(zone_id: String) -> void:
	Session.set_flag(ZoneCompletion.flag_name(zone_id))


func _clear_arena() -> void:
	for encounter: ArenaEncounter in ArenaDefs.all():
		Session.flags[str(ArenaDefs.flag_name(encounter.id))] = true
	Session.check_feats()


## Dec 4: a medallion sleeve and its Full Art unlock together and share one notice.
func _pair_notice(id: String) -> String:
	return Sleeves.unlock_notices([id, Sleeves.full_of(id)] as Array[String])[0]


func _listen() -> ToastLayer:
	var layer: ToastLayer = ToastLayer.new()
	add_child_autofree(layer)
	Session.toasts = layer
	return layer


func _second_deck() -> int:
	return Session.deck_box.create("Second", DeckBox.ids_of(Session.deck), DeckSlots.SLOT_COUNT)


func _station() -> DeckbuilderScreen:
	var screen: DeckbuilderScreen = DeckbuilderScreen.new()
	add_child_autofree(screen)
	await wait_process_frames(4)
	for _frame: int in range(200):
		if not screen.is_building():
			break
		await wait_process_frames(1)
	await wait_process_frames(3)
	return screen


# ---- the catalogue ----------------------------------------------------------------------------------------------------------------


func test_twenty_two_sleeves_six_open_from_the_start() -> void:
	assert_eq(Sleeves.ids().size(), 22)
	var start: Array[String] = Sleeves.unlocked({})
	assert_eq(start, ["beefcake", "gourmand", "necrocrat", "refusemancer", "pathless", "dex"] as Array[String], "every painted back already in the game")
	assert_eq(Sleeves.character_sleeves(), ["flex", "escoffina", "agnes", "compostella", "clashatorium", "shuffle_house", "primm"] as Array[String])
	assert_eq(Sleeves.unlockable().size(), 16, "seven pairs, Prismatic and Path-ology")
	for id: String in Sleeves.ids():
		assert_true(UiArt.has(Sleeves.art_id(id)), "%s has a picture (%s)" % [id, Sleeves.art_id(id)])
		assert_false(Sleeves.display_name(id).is_empty())
		assert_false(Sleeves.source(id).is_empty(), "%s says where it comes from" % id)
	# every painted card back in the art folder is a sleeve
	for file: String in DirAccess.get_files_at("res://assets/art/ui/"):
		if file.begins_with("UI-CARDBACK-") and file.ends_with(".webp"):
			var found: bool = false
			for id: String in Sleeves.ids():
				found = found or Sleeves.art_id(id) == file.get_basename()
			assert_true(found, "%s is offered as a sleeve" % file)


func test_each_leader_belongs_to_their_own_zone() -> void:
	var leaders: Dictionary = {"flex": [GainlandsZone.ID, "Grandmaster Flex"], "escoffina": [BuffetZone.ID, "The Grand Chef"], "agnes": [DnaZone.ID, "Agnes Overdue"], "compostella": [HeapZone.ID, "Archdruid Compostella"]}
	for id: String in leaders.keys():
		assert_eq(str(Sleeves.row(id)["zone"]), str(leaders[id][0]), id)
		assert_eq(Sleeves.display_name(id), str(leaders[id][1]), "the leader's name as the game says it")
		# the leader stands in that zone under that name
		var found: bool = false
		var zone: ZoneDef = ZoneDefs.get_def(str(leaders[id][0]))
		for npc: Dictionary in zone.npcs + zone.freed_npcs:
			found = found or str(npc.get("name", "")) == str(leaders[id][1])
		assert_true(found, "%s is an NPC of %s" % [leaders[id][1], leaders[id][0]])


func test_the_pictures_are_painted_and_card_shaped() -> void:
	# Dec 5 night: Batch 23 is imported, no sleeve wears a stand-in any more
	for id: String in Sleeves.unlockable():
		assert_false(Sleeves.is_temporary_art(id), "%s wears its painted picture (Batch 23)" % id)
		var picture: Texture2D = UiArt.texture(Sleeves.art_id(id))
		assert_almost_eq(float(picture.get_width()) / float(picture.get_height()), 683.0 / 1024.0, 0.01, "%s has a card back's shape" % id)
	assert_false(Sleeves.is_temporary_art("dex"))


# ---- each unlock ------------------------------------------------------------------------------------------------------------------


func test_a_leaders_sleeve_unlocks_when_their_zone_is_freed() -> void:
	var pairs: Dictionary = {"flex": GainlandsZone.ID, "escoffina": BuffetZone.ID, "agnes": DnaZone.ID, "compostella": HeapZone.ID}
	var toasts: ToastLayer = _listen()
	for id: String in pairs.keys():
		assert_false(Session.sleeve_unlocked(id), "%s starts locked" % id)
		_free_zone(str(pairs[id]))
		assert_true(Session.sleeve_unlocked(id), "%s unlocks with %s" % [id, pairs[id]])
		assert_true(Session.sleeves_known.has(id))
		assert_true(Session.sleeve_unlocked(Sleeves.full_of(id)), "and so does its Full Art")
		assert_true(toasts.history.has(_pair_notice(id)), "the notice: %s" % _pair_notice(id))
	assert_false(Session.sleeve_unlocked("clashatorium"), "the arena's is another matter")
	assert_false(Session.sleeve_unlocked("shuffle_house"))


func test_the_notice_is_shown_once() -> void:
	var toasts: ToastLayer = _listen()
	_free_zone(GainlandsZone.ID)
	Session.check_feats()
	Session.set_flag(&"some_other_flag")
	assert_eq(toasts.history.count(_pair_notice("flex")), 1)
	assert_true(_pair_notice("flex").begins_with("New card sleeves unlocked: Grandmaster Flex, with its Full Art."), _pair_notice("flex"))
	assert_true(Sleeves.unlock_notice("pathology").begins_with("New card sleeve unlocked: Path-ology"))


func test_the_notice_waits_for_the_battle_to_end() -> void:
	# a zone is freed by winning its boss fight: the notice must not lie across the battle
	var toasts: ToastLayer = _listen()
	Session.pending_battle = BattleContext.new()
	_free_zone(HeapZone.ID)
	assert_true(Session.sleeve_unlocked("compostella"), "the sleeve is unlocked at once")
	assert_false(toasts.history.has(_pair_notice("compostella")), "no notice over the battle")
	Session.pending_battle = null
	Session.flush_feat_toasts()
	assert_true(toasts.history.has(_pair_notice("compostella")), "shown once the battle is over")


func test_the_arena_sleeve_unlocks_when_every_bout_of_the_last_tier_is_won() -> void:
	var toasts: ToastLayer = _listen()
	var last: Array[ArenaEncounter] = ArenaDefs.in_tier(ArenaDefs.TIER_COUNT)
	assert_gt(last.size(), 0)
	for index: int in range(last.size() - 1):
		Session.set_flag(ArenaDefs.flag_name(last[index].id))
	assert_false(Session.sleeve_unlocked("clashatorium"), "one bout of the Diamond Sand is left")
	Session.set_flag(ArenaDefs.flag_name(last[last.size() - 1].id))
	assert_true(Session.sleeve_unlocked("clashatorium"), "the Diamond Sand is complete")
	assert_true(Session.sleeve_unlocked("clashatorium_full"))
	assert_true(toasts.history.has(_pair_notice("clashatorium")))


func test_the_shuffle_house_sleeve_unlocks_when_the_halls_are_cleared() -> void:
	var toasts: ToastLayer = _listen()
	Session.set_flag(StringName(DraftChallenges.won_flag(DraftArena.CLASSIC_ID)))
	assert_false(Session.sleeve_unlocked("shuffle_house"), "a won table is not the Halls")
	Session.set_flag(StringName(DraftChallenges.won_flag(DraftArena.HALLS_ID)))
	assert_true(Session.sleeve_unlocked("shuffle_house"))
	assert_true(Session.sleeve_unlocked("shuffle_house_full"))
	assert_true(toasts.history.has(_pair_notice("shuffle_house")))
	# the same flag finishes the side quest "Lost in the Halls"
	assert_true(FileAccess.get_file_as_string("res://core/draft/draft_arena_quests.gd").contains("Condition.flag(DraftChallenges.won_flag(DraftArena.HALLS_ID))"))


# ---- per-deck storage -------------------------------------------------------------------------------------------------------------


func test_each_deck_keeps_its_own_sleeve_through_a_save() -> void:
	_free_zone(GainlandsZone.ID)
	var second: int = _second_deck()
	assert_true(Session.set_deck_sleeve(0, "dex"))
	assert_true(Session.set_deck_sleeve(second, "flex"))
	assert_eq(Session.last_sleeve, "flex", "the last pick is remembered")
	var data: Dictionary = JSON.parse_string(JSON.stringify(Session.to_dict())) as Dictionary
	Session.new_game()
	assert_true(Session.from_dict(data))
	assert_eq(Session.deck_box.decks[0].sleeve, "dex")
	assert_eq(Session.deck_box.decks[second].sleeve, "flex")
	assert_eq(Session.last_sleeve, "flex")
	assert_true(Session.sleeves_known.has("flex"))


func test_a_new_games_deck_wears_its_paths_sleeve_and_the_duel_looks_as_before() -> void:
	# Dec 4 (Part A1): no deck wears "no sleeve" any more; the first deck starts in the sleeve of the Path the player chose
	assert_eq(Session.deck_box.decks[0].sleeve, "beefcake", "a new game's deck")
	assert_eq(DeckBox.SavedDeck.from_dict({"name": "Old", "cards": [], "slot": 0, "cover": ""}).sleeve, Sleeves.DEFAULT, "a deck saved before sleeves is read as not set")
	assert_eq(Session.player_sleeve(), "beefcake")
	assert_eq(CardView.player_sleeve_back_id(), CardView.player_back_id(), "so the duel shows what it showed before: the Path's back")
	assert_eq(CardView.player_back_id(), "UI-CARDBACK-B")


func test_a_copied_deck_keeps_the_sleeve() -> void:
	Session.set_deck_sleeve(0, "pathless")
	var copy: int = Session.deck_box.duplicate_deck(0, DeckSlots.SLOT_COUNT)
	assert_eq(Session.deck_box.decks[copy].sleeve, "pathless")


# ---- locked sleeves ---------------------------------------------------------------------------------------------------------------


func test_a_locked_sleeve_cannot_be_put_on_a_deck() -> void:
	for id: String in Sleeves.unlockable():
		assert_false(Session.set_deck_sleeve(0, id), "%s is locked" % id)
	assert_eq(Session.deck_box.decks[0].sleeve, "beefcake")
	assert_false(Session.set_deck_sleeve(0, "no_such_sleeve"))
	assert_false(Session.set_deck_sleeve(0, Sleeves.DEFAULT), "and no deck can be set to no sleeve")
	# a save edited (or from a later build) to wear a locked sleeve shows the Path's back
	Session.deck_box.decks[0].sleeve = "agnes"
	assert_eq(Session.player_sleeve(), "beefcake")
	assert_eq(CardView.player_sleeve_back_id(), "UI-CARDBACK-B")
	_free_zone(DnaZone.ID)
	assert_eq(Session.player_sleeve(), "agnes", "and wears it once it is earned")


# ---- in battle --------------------------------------------------------------------------------------------------------------------


func _back_view(sleeved: bool, opponent: bool) -> CardView:
	var view: CardView = CardView.create(Session.deck.cards[0], CardView.Mode.BACK)
	view.set_meta("player_sleeve", sleeved)
	view.set_meta("opponent_back", opponent)
	autofree(view)
	return view


func test_each_decks_sleeve_shows_in_its_duel() -> void:
	_free_zone(BuffetZone.ID)
	var second: int = _second_deck()
	Session.set_deck_sleeve(0, "dex")
	Session.set_deck_sleeve(second, "escoffina")
	# the deck in use
	assert_eq(Session.player_sleeve(), "dex")
	assert_eq(_back_view(true, false).back_id(), "UI-CARDBACK-DEX", "my face-down cards on the board")
	var pile: DeckPile = DeckPile.new()
	add_child_autofree(pile)
	pile.setup(0)
	assert_eq((pile._stack.get_child(0) as TextureRect).texture, UiArt.texture("UI-CARDBACK-DEX"), "my draw pile")
	# the opponent keeps their own back, and so does every other face-down card of the game
	assert_eq(_back_view(false, true).back_id(), "UI-CARDBACK-C", "the opponent's cards")
	var theirs: DeckPile = DeckPile.new()
	add_child_autofree(theirs)
	theirs.setup(1)
	assert_eq((theirs._stack.get_child(0) as TextureRect).texture, UiArt.texture("UI-CARDBACK-C"), "the opponent's pile")
	assert_eq(_back_view(false, false).back_id(), CardView.player_sleeve_back_id(), "Dec 4: an unseen card in the Collection Book wears the sleeve of the deck in use, not the starting Path's back")
	# the other deck
	assert_true(Session.use_deck(second))
	assert_eq(Session.player_sleeve(), "escoffina")
	assert_eq(_back_view(true, false).back_id(), "UI-SLEEVE-ESCOFFINA")
	var other: DeckPile = DeckPile.new()
	add_child_autofree(other)
	other.setup(0)
	assert_eq((other._stack.get_child(0) as TextureRect).texture, UiArt.texture("UI-SLEEVE-ESCOFFINA"))


func test_the_board_marks_the_humans_cards() -> void:
	var board: String = FileAccess.get_file_as_string("res://ui/battle/battle_board.gd")
	assert_eq(board.count("view.set_meta(\"player_sleeve\", owner_index == human)"), 2, "a new view and a view that changes sides")


# ---- the Deck Station -------------------------------------------------------------------------------------------------------------


func test_the_station_has_a_sleeve_button_that_opens_the_picker() -> void:
	_free_zone(GainlandsZone.ID)
	var screen: DeckbuilderScreen = await _station()
	var button: FancyButton = screen.find_child("SleeveButton", true, false) as FancyButton
	assert_not_null(button, "the deck has a Sleeve button")
	assert_eq(button.text, "Sleeve: Beefcake")
	assert_not_null(button.find_child("SleeveThumb", true, false), "with a picture of the sleeve")
	button.pressed.emit()
	await wait_process_frames(2)
	var picker: SleevePicker = screen.find_child("SleevePicker", true, false) as SleevePicker
	assert_not_null(picker, "it opens the picker")
	assert_eq(picker.tiles.size(), 22, "the twenty-two sleeves, and no tile for the Path's own back")
	assert_false(picker.tiles.has(Sleeves.DEFAULT))
	assert_null(picker.find_child("Sleeve_default", true, false))
	# a locked one is greyed out under a padlock, says how to unlock it, and cannot be chosen
	var locked: FancyButton = picker.tiles["agnes"] as FancyButton
	assert_true(bool(locked.get_meta(&"locked")))
	assert_not_null(locked.find_child("Padlock", true, false))
	assert_eq((locked.find_child("Back", true, false) as TextureRect).modulate, SleevePicker.LOCKED_TINT)
	assert_true(locked.tooltip_text.contains("Free the D.N.A."), locked.tooltip_text)
	locked.pressed.emit()
	await wait_process_frames(1)
	assert_false(picker.is_queued_for_deletion(), "the picker stays open")
	assert_eq(Session.deck_box.decks[0].sleeve, "beefcake", "nothing was chosen")
	assert_true(picker.info.text.contains("Locked. Free the D.N.A."), picker.info.text)
	# hover and focus name the sleeve and its source
	(picker.tiles["dex"] as FancyButton).mouse_entered.emit()
	assert_true(picker.info.text.begins_with("Dex's Deck"), picker.info.text)
	(picker.tiles["flex"] as FancyButton).focus_entered.emit()
	assert_true(picker.info.text.begins_with("Grandmaster Flex") and picker.info.text.contains("Free the Gainlands."), picker.info.text)
	# an unlocked one is chosen, stored on the deck and shown on the button and the deck's tile
	(picker.tiles["flex"] as FancyButton).pressed.emit()
	await wait_process_frames(3)
	assert_eq(Session.deck_box.decks[0].sleeve, "flex")
	assert_null(screen.find_child("SleevePicker", true, false), "the picker closed")
	assert_eq(button.text, "Sleeve: Grandmaster Flex")
	assert_eq((button.find_child("SleeveThumb", true, false) as TextureRect).texture, UiArt.texture("UI-SLEEVE-FLEX"))
	var tile: FancyButton = screen.rack_tile(Session.deck_box.decks[0].slot)
	assert_eq((tile.find_child("Sleeve", true, false) as TextureRect).texture, UiArt.texture("UI-SLEEVE-FLEX"), "the deck's tile shows its sleeve")


func test_the_picker_works_from_the_keyboard_and_the_controller() -> void:
	var screen: DeckbuilderScreen = await _station()
	var picker: SleevePicker = screen.open_sleeve_picker()
	await wait_process_frames(3)
	for tile: Variant in picker.tiles.values():
		assert_eq((tile as FancyButton).focus_mode, Control.FOCUS_ALL, "every tile can take the focus")
	assert_true(picker.is_in_group(PadFocus.GROUP), "the controller's focus goes into the picker")
	# Escape (B on a controller) closes it without a change
	var cancel: InputEventAction = InputEventAction.new()
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	picker._input(cancel)
	await wait_process_frames(2)
	assert_null(screen.find_child("SleevePicker", true, false), "Escape closes the picker")
	assert_true(is_instance_valid(screen) and not screen.is_queued_for_deletion(), "and not the station")
	assert_eq(Session.deck_box.decks[0].sleeve, "beefcake")
	# Enter / A on a focused tile chooses it (a button's own press)
	picker = screen.open_sleeve_picker()
	await wait_process_frames(3)
	assert_true(picker.choose("pathless"))
	assert_eq(Session.deck_box.decks[0].sleeve, "pathless")
	# there is no way back to "no sleeve": a Path sleeve is a sleeve like any other
	await wait_process_frames(2)
	picker = screen.open_sleeve_picker()
	await wait_process_frames(2)
	assert_false(picker.choose(Sleeves.DEFAULT))
	assert_true(picker.choose("beefcake"))
	assert_eq(Session.deck_box.decks[0].sleeve, "beefcake")


# ---- the draft deck ---------------------------------------------------------------------------------------------------------------


func test_a_draft_deck_starts_in_the_last_pick_and_has_its_own_choice() -> void:
	Session.gold = 1000
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))
	Session.set_deck_sleeve(0, "necrocrat")
	assert_true(Session.start_draft(DraftArena.CLASSIC_ID, [int(Affinity.Type.BEEFCAKE)] as Array[int]))
	assert_eq(Session.draft.sleeve, "necrocrat", "the player's last pick")
	assert_false(Session.set_draft_sleeve("agnes"), "a locked sleeve is refused")
	assert_true(Session.set_draft_sleeve("dex"))
	assert_eq(Session.deck_box.decks[0].sleeve, "necrocrat", "the saved deck keeps its own")
	# it survives a save
	var again: DraftState = DraftState.from_dict(JSON.parse_string(JSON.stringify(Session.draft.to_dict())) as Dictionary)
	assert_eq(again.sleeve, "dex")
	# outside a draft fight the battle deck's sleeve is worn; inside one, the draft deck's
	assert_eq(Session.player_sleeve(), "necrocrat")
	Session._draft_real_profile = Session.profile
	assert_eq(Session.player_sleeve(), "dex", "a draft fight wears the draft deck's sleeve")
	assert_eq(CardView.player_sleeve_back_id(), "UI-CARDBACK-DEX")
	Session._draft_real_profile = null
	Session.draft_dungeon_active = true
	assert_eq(Session.player_sleeve(), "dex", "and so does a draft dungeon")
	Session.draft_dungeon_active = false


func test_the_draft_deck_screen_has_the_sleeve_button() -> void:
	Session.gold = 1000
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))
	assert_true(Session.start_draft(DraftArena.CLASSIC_ID, [int(Affinity.Type.BEEFCAKE)] as Array[int]))
	Session.draft.phase = DraftState.PHASE_DECK
	var screen: DraftScreen = DraftScreen.new()
	add_child_autofree(screen)
	await wait_process_frames(3)
	var button: FancyButton = screen.find_child("SleeveButton", true, false) as FancyButton
	assert_not_null(button, "the draft deck has a Sleeve button")
	assert_eq(button.text, "Sleeve: Beefcake")
	button.pressed.emit()
	await wait_process_frames(2)
	var picker: SleevePicker = screen.find_child("SleevePicker", true, false) as SleevePicker
	assert_not_null(picker)
	assert_false(picker.choose("flex"), "locked here too")
	assert_true(picker.choose("gourmand"))
	await wait_process_frames(3)
	assert_eq(Session.draft.sleeve, "gourmand")
	assert_eq((screen.find_child("SleeveButton", true, false) as FancyButton).text, "Sleeve: Gourmand")


# ---- old saves --------------------------------------------------------------------------------------------------------------------


func test_old_saves_have_every_sleeve_they_already_earned() -> void:
	var toasts: ToastLayer = _listen()
	var with_a_zone: int = 0
	for file: String in DirAccess.get_files_at(OLD_SAVES):
		if not file.ends_with(".json"):
			continue
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVES + file)) as Dictionary
		assert_false(data.has("sleeves"), "%s is from before sleeves" % file)
		Session.new_game()
		assert_true(Session.from_dict(data), "%s loads" % file)
		var flags: Dictionary = data.get("flags", {}) as Dictionary
		for id: String in Sleeves.unlockable():
			var earned: bool = Sleeves.is_unlocked(id, flags)
			assert_eq(Session.sleeve_unlocked(id), earned, "%s: %s" % [file, id])
			assert_eq(Session.sleeves_known.has(id), earned, "%s: %s is on record" % [file, id])
			assert_eq(Session.set_deck_sleeve(Session.deck_box.active, id), earned, "%s: %s can%s be worn" % [file, id, "" if earned else "not"])
		with_a_zone += 1 if not Sleeves.newly_unlocked(flags, []).is_empty() else 0
		for deck: DeckBox.SavedDeck in Session.deck_box.decks:
			assert_true(deck.sleeve == Sleeves.DEFAULT or Sleeves.is_unlocked(deck.sleeve, flags))
	assert_gte(with_a_zone, 4, "several of the old saves had earned a sleeve")
	for line: String in toasts.history:
		assert_false(line.begins_with("New card sleeve unlocked"), "a loading save takes its sleeves quietly: %s" % line)


# ---- Part B: Escape closes "Choose a campaign" ----------------------------------------------------------------------------------


func _cancel() -> InputEventAction:
	var cancel: InputEventAction = InputEventAction.new()
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	return cancel


func test_escape_closes_the_campaign_chooser_like_its_back_button() -> void:
	for mode: CampaignSlotsScreen.Mode in [CampaignSlotsScreen.Mode.PLAY, CampaignSlotsScreen.Mode.NEW]:
		var screen: CampaignSlotsScreen = CampaignSlotsScreen.make(mode)
		add_child_autofree(screen)
		await wait_process_frames(2)
		watch_signals(screen)
		assert_true(screen.can_cancel())
		screen._unhandled_input(_cancel())
		assert_signal_emit_count(screen, "closed", 1, "Escape closes it (mode %d)" % int(mode))
		# another key does nothing
		var other: InputEventAction = InputEventAction.new()
		other.action = &"ui_accept"
		other.pressed = true
		screen._unhandled_input(other)
		assert_signal_emit_count(screen, "closed", 1)


func test_escape_leaves_the_chooser_alone_under_a_question() -> void:
	var screen: CampaignSlotsScreen = CampaignSlotsScreen.make(CampaignSlotsScreen.Mode.PLAY)
	add_child_autofree(screen)
	await wait_process_frames(2)
	watch_signals(screen)
	var dialog: ConfirmDialog = ConfirmDialog.ask(screen, "Delete slot 1?", "It is deleted for good.", "Delete", "Cancel")
	await wait_process_frames(1)
	assert_false(screen.can_cancel(), "the question takes the press")
	screen._unhandled_input(_cancel())
	assert_signal_not_emitted(screen, "closed")
	dialog.free()
	assert_true(screen.can_cancel())


func test_the_title_screen_closes_the_chooser_on_its_closed_signal() -> void:
	var title: String = FileAccess.get_file_as_string("res://ui/screens/title_screen.gd")
	assert_eq(title.count("screen.closed.connect(screen.queue_free)"), 2, "Load Game and New Game both free the chooser when it closes")
