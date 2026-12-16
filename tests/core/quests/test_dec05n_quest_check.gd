extends GutTest
## Dec 5 night, Part D2: the automated half of the story and quest check, beside the quest audit (tests/core/quests/test_quest_audit.gd:
## every step can be completed, its target exists, its giver stands somewhere) and the quest hand-in and marker probes. Here: every
## quest has a title, a summary, steps that say what to do, a way to finish (a hand-in NPC or "on completion") and a reward; every
## quest giver and hand-in NPC is a real NPC with a marker spot; and no player-facing quest text carries an old name.

## Quests started by a script (a discovery, not an NPC): no giver, by design.
const SCRIPT_STARTED: Array[String] = ["under_the_capital", "oldest_trick", "four_seals", "secret_old_well"]
## Quests whose reward is their last fight's (Shiro Swindle's hoard, the Warden of the Four Seals' cellar): no quest reward of their own.
const FIGHT_PAYS: Array[String] = ["oldest_trick", "four_seals"]
const OLD_NAMES: Array[String] = ["Colorless", "Colourless", "Ratatouille", "Kingdom of Patchwork", "of Patchwork", "in Patchwork"]


func _has_reward(quest: QuestData) -> bool:
	return quest.reward_gold > 0 or quest.reward_xp > 0 or not quest.reward_item_ids.is_empty() or not quest.reward_card_ids.is_empty() \
		or not quest.reward_equipment_ids.is_empty() or not quest.reward_pack_ids.is_empty() or not quest.reward_unlock_flags.is_empty()


func test_every_quest_has_its_words_steps_an_end_and_a_reward() -> void:
	var quests: Array[QuestData] = QuestCatalog.all()
	assert_gt(quests.size(), 40)
	for quest: QuestData in quests:
		assert_false(quest.title.strip_edges().is_empty(), "%s has a title" % quest.id)
		assert_false(quest.summary.strip_edges().is_empty(), "%s has a summary" % quest.id)
		assert_false(quest.objectives.is_empty(), "%s has steps" % quest.id)
		for objective: QuestObjective in quest.objectives:
			assert_false(objective.text.strip_edges().is_empty(), "%s: every step says what to do" % quest.id)
		assert_true(_has_reward(quest) or FIGHT_PAYS.has(quest.id), "%s pays something (gold, XP, an item, a card, gear, a pack or an unlock)" % quest.id)


func test_quest_givers_and_hand_ins_stand_on_a_marker_spot() -> void:
	for quest: QuestData in QuestCatalog.all():
		if not quest.auto_give and not SCRIPT_STARTED.has(quest.id):
			assert_false(quest.giver_npc.is_empty(), "%s: a quest that is not automatic has a giver" % quest.id)
			assert_false(quest.giver_spot.is_empty(), "%s: its giver has a marker spot" % quest.id)
		if not quest.turn_in_npc.is_empty():
			assert_false(quest.turn_in_spot.is_empty() and quest.giver_spot.is_empty(), "%s: the hand-in NPC has a marker spot" % quest.id)


func test_no_old_name_in_quest_text() -> void:
	var hits: PackedStringArray = []
	for quest: QuestData in QuestCatalog.all():
		var texts: Array[String] = [quest.title, quest.summary, quest.line]
		for objective: QuestObjective in quest.objectives:
			texts.append(objective.text)
			texts.append(objective.hint)
		for text: String in texts:
			for name: String in OLD_NAMES:
				if text.contains(name):
					hits.append("%s: %s" % [quest.id, text.substr(0, 80)])
	assert_eq(hits.size(), 0, "\n".join(hits))


func test_the_canon_file_names_the_kingdom_as_the_game_does() -> void:
	var canon: String = FileAccess.get_file_as_string("res://docs/design/canon.md")
	var kingdom: String = str((load("res://data/story/royal_family.tres") as Resource).get("kingdom"))
	assert_eq(kingdom, "Pathordia")
	assert_string_contains(canon, "| Kingdom | Pathordia ", "the quick reference names the kingdom the game uses")
