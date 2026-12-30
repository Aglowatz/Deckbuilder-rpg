extends GutTest
## Dec 30 (Part D): "Rules of this fight" shows at most three rules (the fight's own first), the zone's effects in one line and
## the rest behind "+N more"; the full list scrolls to its last line; the words are tooltip-sized and follow the text-size
## setting; and every rule that acts during a fight sends RULE_FIRED, which the table shows as a short queued banner.


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()


func _badge(kind: String, name: String, text: String = "Does a thing that takes a sentence or so to say in full.") -> RuleBadges.Badge:
	return RuleBadges._badge(kind, name, text, RuleBadges.DEFAULT_ICON, RuleBadges.SIDE_ENEMY, false)


func _busy() -> Array[RuleBadges.Badge]:
	var list: Array[RuleBadges.Badge] = []
	list.append(_badge("zone_buff", "Pump It Up"))
	list.append(_badge("zone_debuff", "Out of Breath"))
	list.append(_badge("dungeon", "Dungeon One"))
	list.append(_badge("dungeon", "Dungeon Two"))
	list.append(_badge("encounter", "Boss Rule One"))
	list.append(_badge("scripted", "Boss Event"))
	list.append(_badge("encounter", "Boss Rule Two"))
	list.append(_badge("boon", "A Boon"))
	list.append(_badge("curse", "A Curse"))
	list.append(_badge("dungeon", "The Last Rule", "The very last line of the full list, which must be reachable by scrolling."))
	return list


func _row(badges: Array[RuleBadges.Badge], zone: String = "The Gainlands") -> RuleIconRow:
	var row: RuleIconRow = RuleIconRow.make_battle(badges, 460.0, "Rules of this fight", zone)
	add_child_autofree(row)
	row.position = Vector2(24, 166)
	return row


func test_at_most_three_rules_show_and_the_fights_own_come_first() -> void:
	var row: RuleIconRow = _row(_busy())
	var names: PackedStringArray = RuleIconRow._names(row.shown_badges())
	assert_eq(row.shown_badges().size(), 3, "three lines at most")
	assert_eq(Array(names), ["Boss Rule One", "Boss Rule Two", "Boss Event"], "the boss's own rules before the dungeon's")
	var hidden: RuleBadges.Badge = _badge("scripted", "Hidden trait ?")
	hidden.hidden = true
	var ordered: Array[RuleBadges.Badge] = RuleIconRow.fight_first([hidden, _badge("dungeon", "D"), _badge("encounter", "E"), _badge("encounter", "Phase 2: Later")] as Array[RuleBadges.Badge])
	assert_eq(Array(RuleIconRow._names(ordered)), ["Phase 2: Later", "E", "D", "Hidden trait ?"], "the phase first, the unseen trait last")
	assert_eq(row._row.get_child_count(), 3)


func test_the_zones_effects_fold_into_one_line_that_opens_on_hover_and_focus() -> void:
	var row: RuleIconRow = _row(_busy())
	assert_eq(row.zone_badges().size(), 2)
	var line: Button = row.find_child("ZoneEffects", true, false) as Button
	assert_not_null(line, "one line for the zone")
	assert_eq(line.text, "The Gainlands' effects (2)")
	assert_eq(RuleIconRow.zone_caption("The Capital", 4), "The Capital's effects (4)")
	assert_eq(RuleIconRow.zone_caption("", 2), "Zone effects (2)")
	assert_false(row.zone_effects_open())
	line.mouse_entered.emit()
	assert_true(row.zone_effects_open(), "hover lists both")
	var panel: Control = row.find_child("ZoneEffectsPanel", true, false) as Control
	var words: String = ""
	for label: Node in panel.find_children("*", "Label", true, false):
		words += (label as Label).text + "\n"
	assert_string_contains(words, "Pump It Up")
	assert_string_contains(words, "Out of Breath")
	line.mouse_exited.emit()
	assert_false(row.zone_effects_open())
	line.focus_entered.emit()
	assert_true(row.zone_effects_open(), "controller focus too")


func test_the_rest_sits_behind_plus_n_more_and_opens_on_click_hover_and_focus() -> void:
	var row: RuleIconRow = _row(_busy())
	var more: Button = row.find_child("MoreRules", true, false) as Button
	assert_not_null(more)
	assert_eq(more.text, "+3 more", "two dungeon rules and the last rule")
	assert_eq(row.more_badges().size(), 3)
	assert_false(row.is_open())
	more.mouse_entered.emit()
	assert_true(row.is_open(), "hover shows the full list")
	more.mouse_exited.emit()
	assert_false(row.is_open(), "and it goes when the pointer leaves")
	more.focus_entered.emit()
	assert_true(row.is_open(), "pad focus shows it")
	more.focus_exited.emit()
	assert_false(row.is_open())
	more.pressed.emit()
	assert_true(row.is_open(), "a click keeps it open")
	more.mouse_exited.emit()
	assert_true(row.is_open(), "so it can be scrolled")
	more.pressed.emit()
	assert_false(row.is_open(), "the next click closes it")
	# a fight with three rules or fewer has no such line
	var few: Array[RuleBadges.Badge] = [_badge("encounter", "Only One")]
	assert_null(_row(few).find_child("MoreRules", true, false))


func test_the_full_list_holds_every_rule_and_scrolls_to_its_last_line() -> void:
	var row: RuleIconRow = _row(_busy())
	row.press_more()
	await wait_frames(4)
	var rows: Control = row.find_child("RulesRows", true, false) as Control
	var scroll: ScrollContainer = row.find_child("RulesScroll", true, false) as ScrollContainer
	assert_eq(rows.get_child_count(), _busy().size(), "every rule of the fight, the zone's and the run's too")
	var panel: Control = row.find_child("RulesPanel", true, false) as Control
	assert_lte(panel.get_global_rect().end.y, 1080.0, "the list ends on screen")
	row.scroll_full_list_to_end()
	await wait_frames(3)
	var last: Control = rows.get_child(rows.get_child_count() - 1) as Control
	var view: Rect2 = scroll.get_global_rect()
	assert_gte(last.get_global_rect().position.y, view.position.y - 1.0, "the last line is inside the view")
	assert_lte(last.get_global_rect().end.y, view.end.y + 1.0, "all of it")


func test_the_words_are_tooltip_sized_and_follow_the_text_size_setting() -> void:
	var before: int = Settings.text_tooltips
	Settings.text_tooltips = 1  # Normal
	var row: RuleIconRow = _row(_busy())
	assert_eq(row.line_font(), Settings.tooltip_font(20), "the size of a normal tooltip's words")
	assert_gte(row.line_font(), 20, "it was 15")
	var text: RichTextLabel = row._row.get_child(0).find_child("Text", true, false) as RichTextLabel
	assert_eq(text.get_theme_font_size("normal_font_size"), row.line_font())
	var small: int = row.line_font()
	Settings.text_tooltips = 2
	var big: RuleIconRow = _row(_busy())
	assert_gt(big.line_font(), small, "a larger text setting makes the rules larger")
	Settings.text_tooltips = before
	assert_lte(row.custom_minimum_size.y, 460.0, "three lines, the zone line, +N more and the run line fit the panel's room")
	Settings.text_tooltips = 0
	assert_lt(_row(_busy()).line_font(), small, "and a smaller one makes them smaller")
	Settings.text_tooltips = before


# ---- banners -------------------------------------------------------------------------------------------------------------------

func test_every_rule_that_acts_mid_fight_has_a_badge_for_its_banner() -> void:
	var checked: int = 0
	for key: String in EncounterModifiers.keys():
		var rules: Array[EncounterModifiers.Rule] = EncounterModifiers.rules(key)
		var badges: Array[RuleBadges.Badge] = RuleBadges.for_encounter(rules)
		for rule: EncounterModifiers.Rule in rules:
			for modifier: Modifier in rule.modifiers:
				if not RuleAudit.FIRING_KINDS.has(modifier.kind):
					continue
				checked += 1
				var signature: String = RuleAudit.signature(modifier)
				var found: bool = false
				for badge: RuleBadges.Badge in badges:
					if badge.name == rule.name and badge.covers.has(signature):
						found = true
				assert_true(found, "%s: '%s' acts mid-fight (%s) and its badge answers for it" % [key, rule.name, Modifier.Kind.keys()[modifier.kind]])
	assert_gt(checked, 10, "the rule tables have mid-fight rules (%d checked)" % checked)


func test_the_engine_says_when_a_rule_acts_and_never_for_gear() -> void:
	# a real rule from the tables with a start-of-turn effect
	var rule_modifier: Modifier = null
	for key: String in EncounterModifiers.keys():
		for rule: EncounterModifiers.Rule in EncounterModifiers.rules(key):
			for modifier: Modifier in rule.modifiers:
				if modifier.kind == Modifier.Kind.START_OF_TURN_EFFECT and modifier.effect != null and rule_modifier == null:
					rule_modifier = modifier
	assert_not_null(rule_modifier, "the tables have a start-of-turn rule")
	var game: GameState = GameFactory.blank_game()
	var source: ModifierSource = ModifierSource.new()
	source.source_name = "A rule"
	source.source_kind = ModifierSource.SourceKind.DUNGEON
	source.modifiers.append(rule_modifier)
	game.players[1].modifiers.add_source(source)
	var before: int = game.events.size()
	game._fire_start_of_turn_effects(1)
	var fired: Array[GameEvent] = []
	for index: int in range(before, game.events.size()):
		if game.events[index].type == GameEvent.Type.RULE_FIRED:
			fired.append(game.events[index])
	assert_eq(fired.size(), 1, "one RULE_FIRED")
	assert_eq(fired[0].player, 1)
	assert_eq(fired[0].detail, RuleAudit.signature(rule_modifier))
	# the same effect on a piece of equipment is not a rule of the fight
	var quiet: GameState = GameFactory.blank_game()
	var gear: ModifierSource = ModifierSource.new()
	gear.source_name = "A sword"
	gear.source_kind = ModifierSource.SourceKind.EQUIPMENT
	gear.modifiers.append(rule_modifier)
	quiet.players[0].modifiers.add_source(gear)
	quiet._fire_start_of_turn_effects(0)
	for event: GameEvent in quiet.events:
		assert_ne(event.type, GameEvent.Type.RULE_FIRED, "gear sends none")


func test_banners_queue_one_at_a_time_never_block_and_hold_about_2_5_seconds() -> void:
	var banner: RuleBanner = RuleBanner.new()
	add_child_autofree(banner)
	assert_eq(banner.mouse_filter, Control.MOUSE_FILTER_IGNORE, "clicks pass through")
	assert_almost_eq(RuleBanner.hold_for(1.0, false), 2.5, 0.01)
	assert_lt(RuleBanner.hold_for(1.0, true), 2.0, "a rule that fires again holds for less")
	assert_gte(RuleBanner.hold_for(4.0, false), 1.0, "shown at the fastest speed too, never under a second")
	banner.push("Rot Takes Root", "Compostella's units get +2/+2.", Color.RED)
	banner.push("Roots Spread", "A Sporeling joins.", Color.RED)
	assert_true(banner.is_showing())
	assert_eq(banner.current_title(), "Rot Takes Root", "the first is up")
	assert_eq(banner.queued(), 1, "the second waits")
	var rect: Rect2 = banner.panel_rect()
	assert_lt(rect.position.y, 200.0, "near the top of the board")
	assert_eq(banner.shown.size(), 1)
	for index: int in range(8):
		banner.push("Burst %d" % index, "", Color.RED)
	assert_lte(banner.queued(), RuleBanner.MAX_QUEUE, "a burst is capped")


func test_compostellas_rule_text_says_what_the_board_shows() -> void:
	var rules: Array[EncounterModifiers.Rule] = EncounterModifiers.rules("Compostella, the Rotheart")
	var attack: int = 0
	var defense: int = 0
	for rule: EncounterModifiers.Rule in rules:
		for modifier: Modifier in rule.modifiers:
			if modifier.kind == Modifier.Kind.STAT_CHANGE:
				attack += modifier.value
				defense += modifier.value2
	var badges: Array[RuleBadges.Badge] = RuleBadges.for_encounter(rules)
	var shown: String = ""
	for badge: RuleBadges.Badge in badges:
		if badge.name == "Rot Takes Root":
			shown = badge.text
	assert_string_contains(shown, "+%d/+%d" % [attack, defense], "the list's text and the rule's real numbers agree")
	assert_false(shown.contains("+0/+1"), "the stale +0/+1 is gone")
