extends GutTest
## Dec 12 (Part B): the owner's answers to "Dec 10" and "Dec 9 night".


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game()


# ---- B1: Old Meatloaf looks mended once he is mended -------------------------------------------------------------------------------


func test_old_meatloaf_has_a_broken_and_a_mended_look() -> void:
	var golem: Node3D = BuffetProps.broken_golem(null)
	add_child_autofree(golem)
	assert_true(golem.is_in_group(BuffetProps.GOLEM_GROUP))
	var broken: Node3D = golem.get_node(BuffetProps.LOOK_BROKEN) as Node3D
	var mended: Node3D = golem.get_node(BuffetProps.LOOK_MENDED) as Node3D
	assert_true(broken.visible, "he starts broken")
	assert_false(mended.visible)
	assert_not_null(broken.get_node_or_null("Sparks"), "the sparks belong to the broken look")
	BuffetProps.set_mended(golem, true)
	assert_false(broken.visible, "no crossed-out eyes, no arms on the ground")
	assert_false((broken.get_node("Sparks") as CPUParticles3D).emitting, "no sparks")
	assert_true(mended.visible, "open eyes, a smile, his arms back on")
	assert_almost_eq((golem.get_node("Body") as Node3D).rotation_degrees.z, 0.0, 0.01, "upright")
	BuffetProps.set_mended(golem, false)
	assert_true(broken.visible)
	assert_almost_eq((golem.get_node("Body") as Node3D).rotation_degrees.z, BuffetProps.GOLEM_TILT, 0.01)


func test_old_meatloaf_is_called_old_meatloaf_once_mended() -> void:
	assert_eq(BuffetZone.MEATLOAF_NAME_BROKEN, "Old Meatloaf (Out of Order)")
	assert_eq(BuffetZone.MEATLOAF_NAME_MENDED, "Old Meatloaf")
	var source: String = FileAccess.get_file_as_string("res://world/buffet/buffet_scene.gd")
	assert_string_contains(source, "BuffetProps.set_mended(node as Node3D, mended)")
	assert_string_contains(source, "spot.title = BuffetZone.MEATLOAF_NAME_MENDED if mended else BuffetZone.MEATLOAF_NAME_BROKEN")
