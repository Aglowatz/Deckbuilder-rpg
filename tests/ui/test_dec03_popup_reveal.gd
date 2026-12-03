extends GutTest
## Dec 3, the soak: a pop-up whose body was emptied while its rows were still coming in one by one logged an engine error
## ("Cannot convert argument 1 from Object to Object" in `_reveal_item`): the freed row was refused by the typed argument before
## the validity check could run. The reveal now steps over a row that is gone.


func test_a_row_freed_during_the_reveal_is_stepped_over() -> void:
	var frame: PopupFrame = PopupFrame.make("QUEST COMPLETE", "star")
	add_child_autofree(frame)
	var first: Label = Label.new()
	first.text = "A row that goes away"
	frame.body.add_child(first)
	var second: Label = Label.new()
	second.text = "A row that stays"
	frame.body.add_child(second)
	frame.reveal_body(0.05)
	assert_true(frame.is_revealing(), "the rows come in one by one")
	first.free()
	await wait_seconds(0.9)
	assert_false(frame.is_revealing(), "the reveal ran to its end")
	assert_almost_eq(second.modulate.a, 1.0, 0.01, "the row that stayed is shown")


func test_the_reveal_takes_a_freed_row_directly() -> void:
	var frame: PopupFrame = PopupFrame.make("QUEST COMPLETE", "star")
	add_child_autofree(frame)
	var row: Label = Label.new()
	frame.body.add_child(row)
	var gone: Variant = row
	row.free()
	frame._reveal_item(gone)
	pass_test("no error: a freed row is ignored")
