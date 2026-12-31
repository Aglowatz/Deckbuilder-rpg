extends GutTest
## Dec 30 (soak): `dev draft open` on a town that is still being built (no overlay layer yet) used to raise three script errors.


class FakeTown extends Node:
	var _overlay_layer: Control = null
	var opened: int = 0

	func _open_draft(_result: Dictionary) -> void:
		opened += 1


func test_the_draft_table_is_not_opened_on_a_scene_that_is_still_loading() -> void:
	var town: FakeTown = FakeTown.new()
	add_child_autofree(town)
	var said: String = DevActions.draft("open", "", town)
	assert_eq(town.opened, 0, "nothing is opened without an overlay layer")
	assert_string_contains(said, "still loading")


func test_the_draft_table_opens_once_the_scene_has_its_overlay_layer() -> void:
	var town: FakeTown = FakeTown.new()
	add_child_autofree(town)
	town._overlay_layer = Control.new()
	town.add_child(town._overlay_layer)
	var said: String = DevActions.draft("open", "", town)
	assert_eq(town.opened, 1, "the table opens")
	assert_string_contains(said, "table opened")
