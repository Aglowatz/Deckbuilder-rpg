extends GutTest
## Dec 31 (Part A5, the owner's answer to the Dec 30 decision): the ending's File Complete beat is read in two pages, split at a
## sentence break, with its picture and framing kept; and no beat's narration box runs past the lower edge of the screen.


func _ending(args: Dictionary) -> EndingScreen:
	var ending: EndingScreen = (load("res://scenes/ending.tscn") as PackedScene).instantiate() as EndingScreen
	args["nostill"] = true
	ending.screenshot_prepare(args)
	add_child_autofree(ending)
	return ending


func _file_complete_index() -> int:
	for index: int in EndingDefs.BEATS.size():
		if int(EndingDefs.BEATS[index]["n"]) == 10:
			return index
	return -1


func test_file_complete_is_two_pages_split_between_whole_lines() -> void:
	var lines: Array[String] = ZoneStoryText.for_zone(CapitalZone.ID).get_lines(EndingDefs.beat_key(10))
	assert_eq(lines.size(), 5, "the beat keeps its five lines")
	var pages: Array[PackedStringArray] = EndingDefs.pages(10, lines)
	assert_eq(pages.size(), 2)
	assert_eq(pages[0].size(), 2)
	assert_eq(pages[1].size(), 3)
	assert_true(pages[0][1].ends_with("HEIR: ALIVE. FILE COMPLETE."), "page one ends on the stamp, the picture's moment")
	assert_true(pages[1][0].begins_with("Maren pushes through the crowd"), "page two opens on Maren")
	var joined: Array[String] = []
	for page: PackedStringArray in pages:
		for line: String in page:
			joined.append(line)
	assert_eq(joined, lines, "no line is lost, repeated or reordered")


func test_other_beats_are_one_page_and_odd_counts_are_safe() -> void:
	for beat: Dictionary in EndingDefs.BEATS:
		var n: int = int(beat["n"])
		if n == 10:
			continue
		var lines: Array[String] = ZoneStoryText.for_zone(CapitalZone.ID).get_lines(EndingDefs.beat_key(n))
		assert_eq(EndingDefs.pages(n, lines).size(), 1, "beat %d" % n)
	var short: Array[String] = ["a"]
	assert_eq(EndingDefs.pages(10, short).size(), 1, "fewer lines than the split asks for")
	var long: Array[String] = ["a", "b", "c", "d", "e", "f", "g"]
	var pages: Array[PackedStringArray] = EndingDefs.pages(10, long)
	assert_eq(pages.size(), 2)
	assert_eq(pages[1].size(), 5, "extra lines join the last page")
	var none: Array[String] = []
	assert_eq(EndingDefs.pages(3, none).size(), 1, "an empty beat is one empty page")


func test_advance_turns_the_page_before_the_beat_and_keeps_the_picture() -> void:
	var index: int = _file_complete_index()
	assert_true(index >= 0)
	var ending: EndingScreen = _ending({"beat": index})
	await wait_frames(3)
	assert_eq(ending.page_count(), 2)
	assert_eq(ending.page(), 0)
	var backdrop: StillBackdrop = ending._backdrop
	assert_not_null(backdrop)
	assert_eq(backdrop.still_id, "STORY-EPI-FILE-COMPLETE")
	assert_string_contains(ending._text.text, "FILE COMPLETE.")
	assert_false(ending._text.text.contains("Welcome home"), "page one stops before Maren")
	ending.advance()  # finishes the typing
	ending.advance()  # page two
	await wait_frames(3)
	assert_eq(ending.page(), 1)
	assert_eq(ending._index, index, "still the same beat")
	assert_same(ending._backdrop, backdrop, "the picture stays up, with its framing")
	assert_almost_eq(StoryStills.lift("STORY-EPI-FILE-COMPLETE"), 0.2, 0.001)
	assert_string_contains(ending._text.text, "Welcome home")
	assert_false(ending._text.text.contains("HEIR: ALIVE"), "page two does not repeat page one")
	assert_eq(ending._heading.text, "File Complete")
	ending.advance()
	ending.advance()
	await wait_frames(3)
	assert_eq(ending._index, index + 1, "then the next beat")
	assert_eq(ending.page(), 0)


func test_no_beat_page_runs_past_the_screen() -> void:
	for index: int in EndingDefs.BEATS.size():
		var probe: EndingScreen = _ending({"beat": index})
		await wait_frames(2)
		var count: int = probe.page_count()
		probe.queue_free()
		for page: int in count:
			var ending: EndingScreen = _ending({"beat": index, "page": page})
			await wait_frames(4)
			var panel: PanelContainer = ending.narration_panel()
			var bottom: float = panel.position.y + panel.size.y
			assert_true(bottom <= 1080.0, "beat %d page %d: the box ends at %.0f" % [int(EndingDefs.BEATS[index]["n"]), page + 1, bottom])
			assert_true(panel.size.y + 0.5 >= panel.get_combined_minimum_size().y, "beat %d page %d: the words fit inside the box" % [int(EndingDefs.BEATS[index]["n"]), page + 1])
			assert_true(panel.position.y >= 560.0, "beat %d page %d: the box leaves the picture room (top %.0f)" % [int(EndingDefs.BEATS[index]["n"]), page + 1, panel.position.y])
			ending.queue_free()
			await wait_frames(1)


func test_the_last_page_of_the_last_beat_names_the_credits() -> void:
	var ending: EndingScreen = _ending({"beat": EndingDefs.BEATS.size() - 1})
	await wait_frames(3)
	assert_eq(ending._hint.text, "E / Click to see the credits")
	var middle: EndingScreen = _ending({"beat": _file_complete_index(), "page": 1})
	await wait_frames(3)
	assert_eq(middle._hint.text, "E / Click to continue")
