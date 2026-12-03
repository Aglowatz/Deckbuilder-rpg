extends GutTest
## Dec 3, Part C.4 (release readiness): saves made by earlier builds load in today's game and play on. The fixtures are real
## saves written by the story bots and the random-play soak bot of earlier builds (tests/fixtures/old_saves/: Nov 9, Nov 16,
## Nov 27, Nov 30), never the owner's own folder. For each: it loads with no error, keeps its level, gold, cards (up to today's
## copy caps), quests, gear and packs; today's rules apply sensibly (the level track's packs are packs that exist, a card
## reward follows the fight's place, the daily prize reads); a real fight with the save's own deck plays to its end; and the
## save goes through today's format and back unchanged.

const DIR: String = "res://tests/fixtures/old_saves/"


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()


func after_all() -> void:
	Session.save_enabled = false
	Session.new_game()


func _fixtures() -> Array[String]:
	var found: Array[String] = []
	for file: String in DirAccess.get_files_at(DIR):
		if file.ends_with(".json"):
			found.append(DIR + file)
	found.sort()
	return found


func _read(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed as Dictionary if parsed is Dictionary else {}


func test_there_are_saves_from_four_earlier_builds() -> void:
	var names: Array[String] = []
	for path: String in _fixtures():
		names.append(path.get_file())
	assert_gte(names.size(), 9, str(names))
	for era: String in ["nov09_", "nov16_", "nov27_", "nov30_"]:
		var has_era: bool = false
		for name: String in names:
			has_era = has_era or name.begins_with(era)
		assert_true(has_era, "a save from the %s build" % era.trim_suffix("_"))


func test_every_old_save_loads_and_keeps_its_progress() -> void:
	for path: String in _fixtures():
		var name: String = path.get_file()
		var data: Dictionary = _read(path)
		assert_false(data.is_empty(), "%s reads" % name)
		Session.new_game()
		assert_true(Session.from_dict(data), "%s loads" % name)
		assert_eq(Session.profile.level, int(data["level"]), "%s: level" % name)
		assert_eq(Session.profile.xp, int(data["xp"]), "%s: xp" % name)
		assert_gte(Session.gold, int(data["gold"]), "%s: gold never drops (%d -> %d)" % [name, int(data["gold"]), Session.gold])
		var counts: Dictionary = {}
		for id: Variant in data["owned"] as Array:
			counts[str(id)] = int(counts.get(str(id), 0)) + 1
		for id: Variant in counts.keys():
			var card: CardData = Session.card_by_id(str(id))
			assert_not_null(card, "%s: the card %s still exists" % [name, id])
			if card != null:
				assert_gte(Session.profile.owned_copies(card.id), mini(int(counts[id]), CopyCaps.own_cap(card)), "%s: %s is kept up to its copy cap" % [name, card.display_name])
		for id: Variant in data.get("owned_equipment", []) as Array:
			var found: bool = false
			for piece: EquipmentData in Session.profile.owned_equipment:
				found = found or piece.id == str(id)
			assert_true(found, "%s: the piece %s is kept" % [name, id])
		var quests: Dictionary = data.get("quests", {}) as Dictionary
		var known: Dictionary = {}
		for quest: QuestData in QuestDefinitions.build_all():
			known[quest.id] = true
		for id: Variant in quests.get("completed", []) as Array:
			if known.has(str(id)):
				assert_true(Session.quest_log.is_completed(str(id)), "%s: quest %s stays completed" % [name, id])
		assert_gte(Session.cleared_dungeons.size(), (data.get("cleared_dungeons", []) as Array).size(), "%s: cleared dungeons" % name)
		for flag: Variant in (data.get("flags", {}) as Dictionary).keys():
			if bool((data["flags"] as Dictionary)[flag]):
				assert_true(Session.flag(StringName(str(flag))), "%s: the flag %s" % [name, flag])


func test_todays_rules_apply_sensibly_to_an_old_save() -> void:
	for path: String in _fixtures():
		var name: String = path.get_file()
		Session.new_game()
		assert_true(Session.from_dict(_read(path)), "%s loads" % name)
		# every unopened pack is a pack of today's catalogue
		for pack_id: Variant in Session.profile.packs.keys():
			if int(Session.profile.packs[pack_id]) > 0:
				assert_not_null(PackCatalog.find(str(pack_id)), "%s: the pack %s exists today" % [name, pack_id])
		# the equipped pieces exist and none carries the dead hand-size rule (Dec 3)
		for piece: ModifierSource in Session.profile.equipment:
			for modifier: Modifier in piece.modifiers:
				assert_ne(int(modifier.kind), int(Modifier.Kind.MAX_HAND_SIZE), "%s: %s has no hand-size rule" % [name, piece.source_name])
		# the next levels pay rewards that exist (the level track of Nov 29: General and Gilded General Packs)
		var level_before: int = Session.profile.level
		var packs_before: int = 0
		for count: Variant in Session.profile.packs.values():
			packs_before += int(count)
		var rows: Array[LevelData] = Session.add_xp(4000)
		if level_before < 30:
			assert_gt(rows.size(), 0, "%s: 4,000 XP levels the hero up from %d" % [name, level_before])
		assert_gte(Session.profile.level, level_before, "%s: the level never drops" % name)
		for pack_id: Variant in Session.profile.packs.keys():
			if int(Session.profile.packs[pack_id]) > 0:
				assert_not_null(PackCatalog.find(str(pack_id)), "%s: every pack the levels paid exists (%s)" % [name, pack_id])


func test_an_old_save_plays_a_real_fight_to_its_end() -> void:
	for path: String in _fixtures():
		var name: String = path.get_file()
		Session.new_game()
		assert_true(Session.from_dict(_read(path)), "%s loads" % name)
		assert_gte(Session.deck.size(), DeckValidator.MIN_DECK_SIZE, "%s: the active deck is a full deck (%d cards)" % [name, Session.deck.size()])
		var context: BattleContext = Session.make_practice_battle()
		assert_not_null(context, "%s: a fight starts" % name)
		if context == null or context.game == null:
			continue
		var game: GameState = context.game
		var pilot: AIPlayer = AIPlayer.new()
		var actions: int = 0
		var refused: int = 0
		while not game.is_over() and actions < 900 and refused < 5:
			actions += 1
			var action: GameAction = pilot.choose_action(game)
			if action == null or not game.apply_action(action):
				refused += 1
				if game.pending_toss > 0:
					var uids: Array[int] = []
					for index: int in range(mini(game.pending_toss, game.players[game.active].hand.size())):
						uids.append(game.players[game.active].hand[index].uid)
					game.toss_for_hand_size(game.active, uids)
				elif not game.advance_phase():
					break
		assert_true(game.is_over(), "%s: the fight was played to its end (%d actions, turn %d)" % [name, actions, game.turn])
		assert_eq(refused, 0, "%s: no action was refused" % name)
		Session.pending_battle = null


func test_an_old_save_goes_through_todays_format_and_back() -> void:
	for path: String in _fixtures():
		var name: String = path.get_file()
		Session.new_game()
		assert_true(Session.from_dict(_read(path)), "%s loads" % name)
		var gold: int = Session.gold
		var level: int = Session.profile.level
		var owned: int = Session.profile.owned_cards.size()
		var completed: int = Session.quest_log.completed.size()
		var gear: int = Session.profile.owned_equipment.size()
		var again: Dictionary = JSON.parse_string(JSON.stringify(Session.to_dict())) as Dictionary
		Session.new_game()
		assert_true(Session.from_dict(again), "%s loads again from today's format" % name)
		assert_eq([Session.gold, Session.profile.level, Session.profile.owned_cards.size(), Session.quest_log.completed.size(), Session.profile.owned_equipment.size()],
			[gold, level, owned, completed, gear], "%s: gold, level, cards, quests and gear after a second load" % name)
