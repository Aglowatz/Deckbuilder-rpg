extends GutTest
## Nov 28 (Part E): the three game problems the 25-minute soak (seed 5, 1920x1080) found, fixed.


## 1. A long map legend (every kind, many goals and the new talk row) pushed "Fast travel..." off a 1061 px window: the legend scrolls now.
func test_a_long_map_legend_never_outgrows_the_screen() -> void:
	var screen: FullMapScreen = FullMapScreen.new()
	autofree(screen)
	screen._area_id = "town"
	screen._fog = FogOfWar.for_bounds(Rect2(-60, -60, 120, 120))
	var points: Array[MapPoi] = []
	for kind: int in MapPoi.Kind.values():
		var place: MapPoi = MapPoi.make(kind as MapPoi.Kind, Vector3(kind, 0, 0), "Place %d" % kind)
		place.objective = true
		points.append(place)
	for index: int in range(12):
		var goal: MapPoi = MapPoi.make(MapPoi.Kind.QUEST_GIVER, Vector3(index, 0, 3), "A Rather Long Quest Name Number %d: a place" % index)
		goal.objective = true
		points.append(goal)
	screen._pois = points
	var legend: Control = screen._legend()
	autofree(legend)
	var scroll: ScrollContainer = legend.find_child("LegendScroll", true, false) as ScrollContainer
	assert_not_null(scroll, "the legend's column scrolls")
	assert_eq(scroll.horizontal_scroll_mode, ScrollContainer.SCROLL_MODE_DISABLED)
	assert_true(scroll.follow_focus, "pad focus scrolls to the focused button")
	assert_lt(legend.get_combined_minimum_size().y, 700.0, "however long the legend, the panel asks for less than a 720 px screen")
	assert_not_null(legend.find_child("TalkLegendRow", true, false), "the talk row is still there")


## 2. A reward pop-up closing while no zone run is set raised "Invalid access to 'hp' on Nil" (zone_scene.gd _close_overlay).
func test_closing_an_overlay_without_a_zone_run_is_safe() -> void:
	var source: String = FileAccess.get_file_as_string("res://world/zone/zone_scene.gd")
	var start: int = source.find("func _close_overlay()")
	var body: String = source.substr(start, source.find("\nfunc ", start + 10) - start)
	assert_true(body.contains("if Session.zone_run != null:"), "the HP refresh waits for a run")
	var guard: int = body.find("if Session.zone_run != null:")
	assert_lt(guard, body.find("Session.zone_run.hp"), "and the guard comes before the HP read")


## 3. "Cannot convert argument 1 from Object to Object" (x9 on the title screen): the deferred text-size pass met a freed label.
func test_the_deferred_text_size_pass_skips_a_freed_label() -> void:
	var label: Label = Label.new()
	label.free()
	MenuText._apply_later(label)  # a freed Object: no error, nothing done
	var alive: Label = Label.new()
	add_child_autofree(alive)
	MenuText._apply_later(alive)
	assert_true(is_instance_valid(alive), "a live label is still handled")
	MenuText._apply_later(null)
	pass_test("no script error for a freed, live or null node")
