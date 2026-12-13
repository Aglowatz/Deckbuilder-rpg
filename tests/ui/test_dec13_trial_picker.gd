extends GutTest
## Dec 13, Part B: the Warden's trial picker at the cellar door (four Path icons, lit when that trial is won), the choice it gives
## and that the Warden's lines fit the dialogue box.

const B: Affinity.Type = Affinity.Type.BEEFCAKE
const N: Affinity.Type = Affinity.Type.NECROCRAT


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(B)


func _picker() -> TrialPicker:
	var holder: Control = Control.new()
	add_child_autofree(holder)
	var picker: TrialPicker = TrialPicker.open(holder, Session.flags)
	await wait_frames(3)
	return picker


func test_four_tiles_one_per_path_and_none_lit_at_the_start() -> void:
	var picker: TrialPicker = await _picker()
	for path: Affinity.Type in VaultTrials.PATHS:
		var tile: Button = picker.tile_of(path)
		assert_not_null(tile, VaultTrials.trial_name(path))
		assert_false(picker.is_lit(path), "not passed yet")
		assert_false(tile.disabled, "it can be chosen")
		assert_eq((tile.find_child("TrialState", true, false) as Label).text, "Not yet passed")
		assert_not_null((tile.find_child("Icon", true, false) as TextureRect).texture, "the Path's icon")
	assert_eq((picker.find_child("PickerProgress", true, false) as Label).text.replace("\u00a0", " "), "Trials passed: 0 of 4")
	assert_eq(picker.pad_first_focus(), picker.tile_of(B), "the pad starts on the first open trial")


func test_a_won_trial_is_lit_and_cannot_be_chosen_again() -> void:
	Session.set_flag(VaultTrials.flag_for(B))
	Session.set_flag(VaultTrials.flag_for(N))
	var picker: TrialPicker = await _picker()
	assert_true(picker.is_lit(B) and picker.is_lit(N), "the two won trials are lit")
	assert_true(picker.tile_of(B).disabled)
	assert_eq((picker.tile_of(B).find_child("TrialState", true, false) as Label).text, "Passed")
	assert_eq((picker.tile_of(B).find_child("Icon", true, false) as TextureRect).modulate, Color.WHITE, "a lit icon is in full colour")
	assert_ne((picker.tile_of(Affinity.Type.GOURMAND).find_child("Icon", true, false) as TextureRect).modulate, Color.WHITE, "an open one is dim")
	assert_eq((picker.find_child("PickerProgress", true, false) as Label).text.replace("\u00a0", " "), "Trials passed: 2 of 4")
	assert_eq(picker.pad_first_focus(), picker.tile_of(Affinity.Type.GOURMAND))


func test_pressing_a_tile_chooses_that_trial_and_not_now_leaves() -> void:
	var picker: TrialPicker = await _picker()
	watch_signals(picker)
	picker.tile_of(N).pressed.emit()
	assert_signal_emitted_with_parameters(picker, "chosen", [int(N)])
	var second: TrialPicker = await _picker()
	watch_signals(second)
	(second.find_child("PickerLeave", true, false) as BaseButton).pressed.emit()
	assert_signal_emitted(second, "left")
	assert_signal_not_emitted(second, "chosen")


func test_the_picker_fits_a_1280x720_screen_and_names_the_rule() -> void:
	var picker: TrialPicker = await _picker()
	assert_string_contains((picker.find_child("PickerNote", true, false) as Label).text, "only that Path's cards may be played")
	var row: Control = picker.find_child("TrialTiles", true, false) as Control
	assert_lte(4.0 * TrialPicker.TILE_SIZE.x + 3.0 * 18.0, 980.0 - 60.0, "four tiles fit the card's width")
	assert_eq(row.get_child_count(), 4)


func test_the_wardens_lines_fit_the_dialogue_box() -> void:
	var box: DialogueBox = DialogueBox.new()
	add_child_autofree(box)
	var lines: Array[String] = []
	lines.append_array(VaultTrials.MEET_LINES)
	lines.append_array(VaultTrials.CHOSEN_LINES)
	lines.append_array(VaultTrials.TRIAL_LOST_LINES)
	lines.append_array(VaultTrials.ALL_WON_LINES)
	for left: int in [1, 2, 3]:
		lines.append_array(VaultTrials.result_lines(true, left))
		lines.append_array(VaultTrials._filled(VaultTrials.RETURN_LINES, left))
	for line: String in lines:
		assert_lte(box.wrapped_lines(line, 1.0), 4, "'%s' at the default size" % line)
		assert_lte(box.wrapped_lines(line, 1.4), 6, "'%s' at the largest size" % line)


func test_the_cellar_prompt_and_map_count_the_trials() -> void:
	for zone_id: String in VaultGuardian.ZONE_IDS:
		Session.pull_vault_lever(zone_id)
	Session.set_flag(VaultTrials.flag_for(B))
	assert_eq(Session.vault_trials_won(), 1)
	var quest: QuestData = QuestCatalog.find(VaultGuardian.QUEST_ID)
	assert_eq(quest.objectives[1].text, "Pass the Warden's four trials in the cellar of the Four Seals")
