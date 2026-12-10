extends GutTest
## Dec 10 (Part E): "Lost in the Halls" says "Defeat Primm" with no bracketed aside; Old Meatloaf's built-in quest icon comes down once
## he is mended; the quest audit catches a mark left up when its quest is done.


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game()


func test_lost_in_the_halls_step_has_no_bracketed_aside() -> void:
	var quest: QuestData = QuestCatalog.find(DraftArenaQuests.HALLS_QUEST)
	assert_not_null(quest)
	assert_eq(quest.objectives[1].text, "Defeat Primm")
	for objective: QuestObjective in quest.objectives:
		assert_false(objective.text.contains("stays sealed until then"))


func test_old_meatloafs_quest_icon_is_a_named_sign() -> void:
	var golem: Node3D = BuffetProps.broken_golem(null)
	add_child_autofree(golem)
	var quest_sign: Node = golem.get_node_or_null("QuestSign")
	assert_not_null(quest_sign, "the icon can be found")
	assert_true(quest_sign.is_in_group(BuffetProps.QUEST_SIGN_GROUP))


func test_the_scene_hides_the_sign_once_he_is_mended() -> void:
	var source: String = FileAccess.get_file_as_string("res://world/buffet/buffet_scene.gd")
	assert_string_contains(source, "(node as Node3D).visible = not Session.flag(BuffetZone.FLAG_MENDED)")
	assert_string_contains(source, "BuffetInteractables.mend()\n\t\trefresh_quest_signs()".replace("\n", "\r\n") if source.contains("\r\n") else "BuffetInteractables.mend()\n\t\trefresh_quest_signs()", "taken down the moment he is mended")
	assert_string_contains(source, "func sync_world_flags() -> void:\r\n\trefresh_quest_signs()" if source.contains("\r\n") else "func sync_world_flags() -> void:\n\trefresh_quest_signs()", "and on every arrival")


func test_the_quest_audit_finds_no_leftover_marks() -> void:
	var audit: QuestAudit = QuestAudit.run()
	for error: String in audit.errors:
		assert_false(error.begins_with("leftover mark"), error)
	# and it would catch one: a model with a quest icon nothing hides
	audit.errors.clear()
	audit._sources["res://world/fake_props.gd"] = PackedStringArray(["\tIconSign.attach(root, \"ICON-MAP-QUEST\", Vector3.ZERO, 0.7)"])
	audit._check_leftover_marks()
	assert_eq(audit.errors.size(), 1)
	assert_string_contains(audit.errors[0], "res://world/fake_props.gd:1")


func test_no_mark_is_left_when_every_quest_is_done() -> void:
	var done: QuestLog = QuestLog.new()
	for quest: QuestData in QuestCatalog.all():
		done.completed.append(quest.id)
	var state: UnlockState = Session.unlock_state()
	for area: String in ["town", "forest", "beefcake", "gourmand", "necrocrat", "refusemancer", CapitalZone.ID]:
		assert_true(QuestMarkers.giver_marks(area, done, QuestCatalog.all(), state).is_empty(), area)
		assert_true(QuestMarkers.all_targets(area, done, state).is_empty(), area)
