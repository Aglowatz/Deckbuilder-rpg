extends GutTest
## Dec 30 (Parts A and B): tutorial tips sit next to the thing they explain, never on it (TipPlacer), every tip is in the tips
## catalogue, energy and Resources are told one way everywhere, and the new first-time tips (your trap is set, traps set against
## you, a sacrifice) show once per save, in boss fights too. The windowed `tools/run_tip_check.sh` puts every tip on a real table.

const SCREEN: Rect2 = Rect2(0, 0, 1920, 1080)


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Settings.tutorial_tips = true


func _box(answer: Dictionary, size: Vector2) -> Rect2:
	return Rect2(answer["position"] as Vector2, size * float(answer["scale"]))


func _step(id: String) -> Dictionary:
	for step: Dictionary in TutorialLayer.STEPS:
		if str(step["id"]) == id:
			return step
	return {}


# ---- The placer ----------------------------------------------------------------------------------------------------------------

func test_a_tip_sits_beside_its_target_on_the_side_that_faces_the_middle() -> void:
	var size: Vector2 = Vector2(468, 212)
	var target: Rect2 = Rect2(1640, 640, 60, 60)  # the critic's Iron, at the right edge
	var answer: Dictionary = TipPlacer.place(target, size, [] as Array[Rect2], [] as Array[Rect2])
	var box: Rect2 = _box(answer, size)
	assert_eq(str(answer["mode"]), TipPlacer.MODE_SIDE)
	assert_false(box.intersects(target), "never on its target")
	assert_true(SCREEN.encloses(box), "fully on screen")
	assert_lt(box.end.x, target.position.x + 1.0, "left of a thing at the right edge: the side that faces the board")


func test_a_tip_never_lands_on_a_protected_thing() -> void:
	var size: Vector2 = Vector2(468, 212)
	var target: Rect2 = Rect2(1640, 640, 60, 60)
	var panel: Rect2 = Rect2(1640, 226, 250, 406)   # the turn and phase panel
	var units: Rect2 = Rect2(700, 240, 900, 520)     # both rows of units, right up to the tray
	var hand: Rect2 = Rect2(500, 800, 1000, 280)
	var hard: Array[Rect2] = [panel, units, hand]
	var answer: Dictionary = TipPlacer.place(target, size, hard, [] as Array[Rect2])
	var box: Rect2 = _box(answer, size)
	assert_false(box.intersects(target), "not on the target")
	assert_false(TipPlacer.first_overlap(box, hard).has_area(), "not on the panel, the units or the hand (%s, %s)" % [str(box), answer["mode"]])
	assert_true(SCREEN.encloses(box))


func test_a_crowded_side_shrinks_the_tip_a_little_before_it_gives_up_the_side() -> void:
	var size: Vector2 = Vector2(468, 212)
	var target: Rect2 = Rect2(900, 500, 100, 100)
	# Walls all round that leave a gap just too small for the full tip on the left, and nothing anywhere else.
	var hard: Array[Rect2] = [Rect2(0, 0, 1920, 380), Rect2(0, 720, 1920, 360), Rect2(1000, 380, 920, 340), Rect2(0, 380, 420, 340)]
	var answer: Dictionary = TipPlacer.place(target, size, hard, [] as Array[Rect2])
	assert_eq(str(answer["mode"]), TipPlacer.MODE_SHRUNK, "the gap of 480 less the arrow's room holds the smaller tip")
	assert_lt(float(answer["scale"]), 1.0)
	assert_gte(float(answer["scale"]), 0.78, "only a little")
	assert_false(TipPlacer.first_overlap(_box(answer, size), hard).has_area())


func test_with_no_side_free_the_tip_docks_away_from_everything_and_keeps_an_arrow() -> void:
	var size: Vector2 = Vector2(468, 212)
	var target: Rect2 = Rect2(900, 500, 100, 100)
	var hard: Array[Rect2] = [Rect2(300, 250, 1300, 600)]  # the whole middle is units
	var answer: Dictionary = TipPlacer.place(target, size, hard, [] as Array[Rect2])
	var box: Rect2 = _box(answer, size)
	assert_true([TipPlacer.MODE_CORNER, TipPlacer.MODE_DOCK].has(str(answer["mode"])), str(answer["mode"]))
	assert_false(TipPlacer.first_overlap(box, hard).has_area())
	assert_true(SCREEN.encloses(box))
	var start: Vector2 = TipPlacer.arrow_start(box, target)
	assert_true(box.grow(1.0).has_point(start), "the arrow leaves from the tip's own edge")


func test_soft_things_are_avoided_only_while_a_side_allows_it() -> void:
	var size: Vector2 = Vector2(468, 212)
	var target: Rect2 = Rect2(900, 500, 100, 100)
	var pile: Rect2 = Rect2(360, 440, 500, 300)  # on the left, the first side tried
	var with_soft: Dictionary = TipPlacer.place(target, size, [] as Array[Rect2], [pile] as Array[Rect2])
	assert_false(_box(with_soft, size).intersects(pile), "another side is free: the pile is left alone")
	assert_eq(float(with_soft["scale"]), 1.0, "and the tip is not shrunk for it")


# ---- The catalogue and the words -----------------------------------------------------------------------------------------------

func test_every_tip_of_the_game_is_in_the_catalogue() -> void:
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	var entries: Array[Array] = TipCatalogue.entries()
	assert_eq(entries.size(), TutorialLayer.STEPS.size() + TipCatalogue.SCREEN_TIPS.size())
	var titles: Array[String] = []
	for entry: Array in entries:
		titles.append(str(entry[0]))
		assert_false(str(entry[1]).strip_edges().is_empty(), "%s has words" % entry[0])
		assert_false(str(entry[1]).contains("["), "%s is plain text" % entry[0])
		assert_false(str(entry[1]).contains("{"), "%s has no unfilled blank: %s" % [entry[0], entry[1]])
	for title: String in ["Your trap is set", "Face-down cards", "A sacrifice", "Buying cards", "The dungeon map"]:
		assert_true(titles.has(title), title)


func test_every_first_visit_tip_in_the_code_is_listed() -> void:
	# A new TipPanel.show_once somewhere must be added to TipCatalogue.SCREEN_TIPS (and so to the tip check).
	var listed: Array[String] = []
	for tip: Array in TipCatalogue.SCREEN_TIPS:
		listed.append(str(tip[0]))
	var regex: RegEx = RegEx.new()
	regex.compile("TipPanel\\.show_once\\([^,]+,\\s*&?\"?([A-Za-z_\\.]+)\"?")
	var found: int = 0
	for folder: String in ["res://ui", "res://world", "res://app"]:
		for path: String in _scripts(folder):
			for hit: RegExMatch in regex.search_all(FileAccess.get_file_as_string(path)):
				found += 1
				var flag: String = hit.get_string(1)
				if flag.begins_with("tip_"):
					assert_true(listed.has(flag), "%s (%s) is in the catalogue" % [flag, path])
	assert_gt(found, 6, "the search found the tips")
	assert_true(listed.has(str(CapitalScene.DEBUFF_TUTORIAL_FLAG)))


func _scripts(folder: String) -> PackedStringArray:
	var result: PackedStringArray = []
	var dir: DirAccess = DirAccess.open(folder)
	if dir == null:
		return result
	for file: String in dir.get_files():
		if file.ends_with(".gd"):
			result.append(folder + "/" + file)
	for sub: String in dir.get_directories():
		result.append_array(_scripts(folder + "/" + sub))
	return result


func test_the_glossary_has_a_tips_page_and_the_new_terms() -> void:
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	var index: int = GlossaryPanel.TABS.find("Tips")
	assert_gt(index, -1, "the Tips page")
	assert_eq(GlossaryPanel.entries(index).size(), TipCatalogue.entries().size())
	for term: String in ["Energy", "Sacrifice", "Trap"]:
		assert_true(KeywordInfo.GLOSSARY.has(term), term)
	assert_string_contains(str(KeywordInfo.GLOSSARY["Trap"]), "face-down")
	assert_string_contains(str(KeywordInfo.GLOSSARY["Sacrifice"]), "cost")


func test_energy_empties_and_resources_stay_is_told_one_way() -> void:
	var energy: String = str(_step("energy")["text"])
	assert_string_contains(energy, "empties at the end of each turn")
	assert_string_contains(energy, "never carries over")
	var made: String = str(_step("resource_made")["text"])
	assert_string_contains(made, "stay on your tray until you use them")
	assert_string_contains(str(KeywordInfo.GLOSSARY["Energy"]), "empties at the end of each turn")
	assert_string_contains(str(KeywordInfo.GLOSSARY["Energy"]), "Iron, Ingredients, Garbage, Red Tape")
	# No tip, term or glossary line says the opposite of either half.
	var wrong: RegEx = RegEx.new()
	wrong.compile("(?i)(resources?|iron|ingredients?|garbage)[^.]{0,60}(vanish|are lost|empt(y|ies) at the end|until the end of (the|your) turn you made)|energy[^.]{0,60}(carries over|is kept|stays until|piles? up)")
	var texts: Array[String] = []
	for entry: Array in TipCatalogue.entries():
		texts.append(str(entry[1]))
	for term: Variant in KeywordInfo.GLOSSARY.keys():
		texts.append(str(KeywordInfo.GLOSSARY[term]))
	for tab: int in range(GlossaryPanel.TABS.size()):
		for entry: Array in GlossaryPanel.entries(tab):
			texts.append(str(entry[1]))
	for text: String in texts:
		var hit: RegExMatch = wrong.search(text.replace("never carries over", ""))
		assert_null(hit, "contradicts the rule: %s" % text)


# ---- Part B: the new first-time tips -------------------------------------------------------------------------------------------

func test_the_trap_and_sacrifice_tips_exist_and_are_short() -> void:
	for id: String in ["trap", "trap_set", "enemy_trap", "enemy_traps_set", "sacrifice"]:
		assert_false(_step(id).is_empty(), id)
	assert_string_contains(str(_step("trap_set")["text"]), "face-down")
	assert_string_contains(str(_step("trap_set")["text"]), "springs")
	assert_string_contains(str(_step("enemy_traps_set")["text"]), "set against you")
	assert_string_contains(str(_step("enemy_traps_set")["text"]), "face-up")
	assert_string_contains(TutorialLayer.SACRIFICE_ASK_COST, "part of its cost")
	assert_string_contains(TutorialLayer.SACRIFICE_HOW_COST, "cancels")
	for text: String in [TutorialLayer.SACRIFICE_ASK_COST + " " + TutorialLayer.SACRIFICE_HOW_COST, TutorialLayer.SACRIFICE_ASK_EFFECT + " " + TutorialLayer.SACRIFICE_HOW_EFFECT]:
		assert_lt(TutorialLayer.plain(text).length(), 260, "one short tip")


func test_the_new_tips_show_once_per_save() -> void:
	for id: String in ["trap_set", "enemy_traps_set", "sacrifice"]:
		assert_false(TutorialLayer.step_seen(id), "%s is new on a new save" % id)
		Session.set_flag(StringName("tut_%s" % id))
		assert_true(TutorialLayer.step_seen(id), "%s is seen once shown" % id)
	Session.new_game()
	assert_false(TutorialLayer.step_seen("sacrifice"), "another save starts fresh")


func test_boss_and_gatekeeper_fights_teach_the_later_topics_but_not_the_basics() -> void:
	for id: String in ["trap_set", "enemy_trap", "enemy_traps_set", "sacrifice"]:
		assert_false(TutorialLayer.BASIC_STEPS.has(id), "%s is not a basic of the first duel" % id)
	assert_true(TutorialLayer.wanted(true), "a boss fight of a new save has tips to give")
	for step: Dictionary in TutorialLayer.STEPS:
		if not TutorialLayer.BASIC_STEPS.has(str(step["id"])):
			Session.set_flag(StringName("tut_%s" % step["id"]))
	assert_false(TutorialLayer.wanted(true), "with every later topic seen a boss fight has no tutorial layer")
	assert_true(TutorialLayer.wanted(false), "the first duels still have the basics to teach")
	Settings.tutorial_tips = false
	assert_false(TutorialLayer.wanted(false), "Settings > Tutorial tips off: none")
	Settings.tutorial_tips = true
