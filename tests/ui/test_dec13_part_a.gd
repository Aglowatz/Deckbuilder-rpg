extends GutTest
## Dec 13, Part A: Auntie Alembic's locked Path slots show the padlock only. "After Primm" stood under it; the label is gone, the
## lock is as it was (two Paths until Primm is beaten, then four).

const A: Affinity.Type = Affinity.Type.BEEFCAKE
const D: Affinity.Type = Affinity.Type.NECROCRAT


func _screen() -> AlchemistScreen:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(A)
	Session.gold = 1000
	Session.profile.set_essence(A, 20)
	Session.profile.set_essence(D, 20)
	var screen: AlchemistScreen = AlchemistScreen.new()
	add_child_autofree(screen)
	await wait_frames(3)
	return screen


func _all_text(node: Node) -> String:
	var words: String = ""
	if node is Label:
		words += (node as Label).text + "\n" if (node as Label).is_visible_in_tree() else ""
	elif node is RichTextLabel:
		words += (node as RichTextLabel).text + "\n"
	elif node is Button:
		words += (node as Button).text + "\n"
	for child: Node in node.get_children():
		words += _all_text(child)
	return words


func test_a_locked_path_slot_shows_the_padlock_and_no_label() -> void:
	var screen: AlchemistScreen = await _screen()
	assert_eq(screen.slot_count(), 2, "two Paths before Primm is beaten")
	var steps: Control = screen.find_child("BrewSteps", true, false) as Control
	for index: int in [2, 3]:
		var slot: Control = steps.get_node("Slot%d" % index) as Control
		assert_true(bool(slot.get_meta("locked", false)), "slot %d is locked" % index)
		var text: Label = slot.find_child("Text", true, false) as Label
		assert_eq(text.text, "", "no words under the padlock")
		assert_false(text.visible, "and the empty label takes no room")
		var icon: TextureRect = slot.find_child("Icon", true, false) as TextureRect
		assert_not_null(icon.texture, "the padlock is there")
	assert_false(_all_text(screen).contains("After Primm"), "the brewing screen says 'After Primm' nowhere")


func test_the_lock_itself_is_unchanged() -> void:
	var screen: AlchemistScreen = await _screen()
	for path: Affinity.Type in [A, D, Affinity.Type.GOURMAND]:
		(screen.find_child("EssenceRow%d" % int(path), true, false) as Button).pressed.emit()
	assert_eq(screen._selected.size(), 2, "a third Path cannot join the brew before Primm is beaten")
	assert_false(_all_text(screen).contains("After Primm"), "with two Paths chosen (the multi-Path brew) it is not shown either")


func test_once_primm_is_beaten_the_slots_open_and_say_optional() -> void:
	var screen: AlchemistScreen = await _screen()
	Session.profile.postgame_unlocked = true
	assert_eq(screen.slot_count(), 4, "four Paths once Primm is beaten")
	screen._refresh_steps()
	var steps: Control = screen.find_child("BrewSteps", true, false) as Control
	for index: int in [2, 3]:
		var text: Label = (steps.get_node("Slot%d" % index) as Control).find_child("Text", true, false) as Label
		assert_true(text.visible, "an open slot has its label back")
		assert_eq(text.text, "optional")
