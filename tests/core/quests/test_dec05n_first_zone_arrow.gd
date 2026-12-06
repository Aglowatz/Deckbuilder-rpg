extends GutTest
## Dec 5 night, Part D3 (the first-hour runs): "Free the Four Zones" points at the hero's own Path zone first - the zone Elder Maren
## sends them to and the HUD's "Your Path" line names. The Gourmand, Necrocrat and Refusemancer runs found its arrow on the Gainlands.

var _content: ContentSet


func before_all() -> void:
	_content = ContentLibrary.load_all()


func _quest() -> QuestData:
	return QuestCatalog.find(QuestDefinitions.FREE_ZONES)


func _start(path: Affinity.Type) -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.profile = CampaignStart.new_profile(_content, path)
	Session.deck = CampaignStart.starter_deck(_content, path)


func test_each_path_is_pointed_at_its_own_zone_first() -> void:
	for path: Affinity.Type in [Affinity.Type.BEEFCAKE, Affinity.Type.GOURMAND, Affinity.Type.NECROCRAT, Affinity.Type.REFUSEMANCER]:
		_start(path)
		var state: UnlockState = Session.unlock_state()
		assert_eq(state.first_zone, PathDirection.zone_of(path))
		var objective: QuestObjective = Session.quest_log.current_objective(_quest(), state)
		assert_eq(objective.target_area, PathDirection.zone_of(path), "%s: the arrow points at its own zone" % Affinity.display_name(path))


func test_once_the_own_zone_is_free_the_usual_order_follows() -> void:
	_start(Affinity.Type.NECROCRAT)
	Session.flags[str(ZoneCompletion.flag_name("necrocrat"))] = true
	var objective: QuestObjective = Session.quest_log.current_objective(_quest(), Session.unlock_state())
	assert_eq(objective.target_area, "beefcake", "then the first zone not yet free, in the list's order")
	for zone_id: String in Gatekeepers.IDS:
		Session.flags[str(ZoneCompletion.flag_name(zone_id))] = true
	objective = Session.quest_log.current_objective(_quest(), Session.unlock_state())
	assert_ne(objective.target_kind, QuestObjective.TargetKind.ZONE_FLAG, "with every zone free it moves on to the Crease")


func test_no_hero_keeps_the_plain_order() -> void:
	var state: UnlockState = UnlockState.new()
	assert_eq(state.first_zone, "")
	assert_eq(Session.quest_log.current_index(_quest(), state), 0)
