extends Node
## Main scene of the card audit (Nov 29 night, Part C): runs CardAudit over every card and token and writes the results.
##   bash tools/card_audit/run.sh [--only=<regex of card ids>] [--ai=false] [--seats=0]
## Results: _logs/card_audit/results.json (read by tools/card_audit/report.py). A line "AUDIT <id>" is printed before each card so a
## script error in the log can be traced to its card.


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var only: RegEx = null
	var with_ai: bool = true
	var seats: Array = [0, 1]
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			only = RegEx.new()
			only.compile(arg.substr(7))
		elif arg == "--ai=false":
			with_ai = false
		elif arg.begins_with("--seats="):
			seats = []
			for word: String in arg.substr(8).split(",", false):
				seats.append(int(word))
	var expected: Dictionary = CardAudit.expected()
	var results: Dictionary = {}
	var failed: int = 0
	var missing: int = 0
	var total: int = 0
	var started: int = Time.get_ticks_msec()
	for data: CardData in CardAudit.all_data():
		if only != null and only.search(data.id) == null:
			continue
		total += 1
		print("AUDIT %s" % data.id)
		var row: Dictionary = {"name": data.display_name, "type": int(data.type), "text": data.rules_text, "cases": [], "kw": [], "ai": {}, "missing": false}
		if not expected.has(data.id):
			row["missing"] = true
			missing += 1
			results[data.id] = row
			continue
		var entry: Dictionary = expected[data.id] as Dictionary
		row["status"] = str(entry.get("status", ""))
		row["note"] = str(entry.get("note", ""))
		row["cases"] = CardAudit.run_card(data, entry, seats)
		var kw_fails: Array[String] = []
		for seat: Variant in seats:
			for line: String in CardAudit.keyword_checks(data, entry, int(seat)):
				kw_fails.append("seat %d: %s" % [int(seat), line])
		row["kw"] = kw_fails
		if with_ai:
			row["ai"] = CardAudit.ai_turn(data, entry)
		var bad: bool = not kw_fails.is_empty() or not ((row["ai"] as Dictionary).get("fails", []) as Array).is_empty()
		for case: Dictionary in row["cases"] as Array[Dictionary]:
			if not (case["fails"] as Array).is_empty():
				bad = true
		row["failed"] = bad
		if bad:
			failed += 1
			print("  FAIL %s %s" % [data.id, data.display_name])
			for case: Dictionary in row["cases"] as Array[Dictionary]:
				for line: Variant in case["fails"] as Array:
					print("    %s seat %d: %s" % [str(case["case"]), int(case["seat"]), str(line)])
			for line: String in kw_fails:
				print("    keyword, %s" % line)
			for line: Variant in (row["ai"] as Dictionary).get("fails", []) as Array:
				print("    AI: %s" % str(line))
		results[data.id] = row
	# the interaction pass
	var scenarios: Dictionary = CardAudit.interactions()
	var scenario_rows: Dictionary = {}
	var scenario_failed: int = 0
	for name: Variant in scenarios.keys():
		if only != null and only.search("X-" + str(name)) == null:
			continue
		print("AUDIT interaction %s" % str(name))
		var lines: Array[String] = []
		for seat: Variant in seats:
			for line: String in CardAudit.run_scenario(scenarios[name] as Dictionary, int(seat)):
				lines.append("seat %d: %s" % [int(seat), line])
		scenario_rows[str(name)] = {"about": str((scenarios[name] as Dictionary).get("about", "")), "status": str((scenarios[name] as Dictionary).get("status", "")),
			"note": str((scenarios[name] as Dictionary).get("note", "")), "fails": lines}
		if not lines.is_empty():
			scenario_failed += 1
			print("  FAIL interaction %s" % str(name))
			for line: String in lines:
				print("    %s" % line)
	# the items
	var item_rows: Dictionary = {}
	var listed_items: Dictionary = CardAudit.items()
	for file: String in DirAccess.get_files_at("res://data/items/"):
		if not file.ends_with(".tres"):
			continue
		var item_id: String = file.get_basename()
		if only != null and only.search("I-" + item_id) == null:
			continue
		print("AUDIT item %s" % item_id)
		var item_lines: Array[String] = []
		var item: ItemData = load("res://data/items/" + file) as ItemData
		if not listed_items.has(item_id):
			item_lines.append("no expectation written for this item")
		else:
			var cases: Array = (listed_items[item_id] as Dictionary).get("cases", []) as Array
			for index: int in range(cases.size()):
				for seat: Variant in seats:
					for line: String in CardAudit.run_scenario(cases[index] as Dictionary, int(seat)):
						item_lines.append("case %d seat %d: %s" % [index + 1, int(seat), line])
		item_rows[item_id] = {"name": item.display_name if item != null else item_id, "text": item.description if item != null else "", "fails": item_lines,
			"status": str((listed_items.get(item_id, {}) as Dictionary).get("status", "")), "note": str((listed_items.get(item_id, {}) as Dictionary).get("note", ""))}
		if not item_lines.is_empty():
			scenario_failed += 1
			print("  FAIL item %s" % item_id)
			for line: String in item_lines:
				print("    %s" % line)
	for rule_name: Variant in listed_items.keys():
		if not str(rule_name).begins_with("_rule") or (only != null and only.search("I-" + str(rule_name)) == null):
			continue
		var rule_lines: Array[String] = []
		var rule_cases: Array = (listed_items[rule_name] as Dictionary).get("cases", []) as Array
		for index: int in range(rule_cases.size()):
			for seat: Variant in seats:
				for line: String in CardAudit.run_scenario(rule_cases[index] as Dictionary, int(seat)):
					rule_lines.append("case %d seat %d: %s" % [index + 1, int(seat), line])
		item_rows[str(rule_name)] = {"name": str(rule_name).trim_prefix("_rule_").replace("_", " "), "text": "", "fails": rule_lines, "status": "", "note": ""}
		if not rule_lines.is_empty():
			scenario_failed += 1
			print("  FAIL item rule %s" % str(rule_name))
			for line: String in rule_lines:
				print("    %s" % line)
	# the equipment (Dec 3, Part B): every piece against the expectation written from its text, ids "E-<id>" for --only
	var gear_rows: Dictionary = {}
	var gear_expected: Dictionary = GearAudit.expected()
	var gear_ids: Array = GearAudit.pieces().keys()
	for stack: Variant in gear_expected.keys():
		if str(stack).begins_with("_stack"):
			gear_ids.append(stack)
	for gear_id: Variant in gear_ids:
		if only != null and only.search("E-" + str(gear_id)) == null:
			continue
		print("AUDIT gear %s" % str(gear_id))
		var worn: EquipmentData = GearAudit.piece(str(gear_id))
		var gear_lines: Array[String] = []
		var gear_entry: Dictionary = gear_expected.get(str(gear_id), {}) as Dictionary
		if not gear_expected.has(str(gear_id)):
			gear_lines.append("no expectation written for this piece")
		else:
			for seat: Variant in seats:
				for line: String in GearAudit.run_entry(str(gear_id), gear_entry, int(seat)):
					gear_lines.append("seat %d: %s" % [int(seat), line])
		gear_rows[str(gear_id)] = {"name": worn.source_name if worn != null else str(gear_entry.get("about", gear_id)), "text": worn.description if worn != null else "",
			"slot": EquipmentData.slot_name(worn.slot) if worn != null else "", "fails": gear_lines, "status": str(gear_entry.get("status", "")), "note": str(gear_entry.get("note", "")),
			"gear": gear_entry.get("gear", [])}
		if not gear_lines.is_empty():
			scenario_failed += 1
			print("  FAIL gear %s" % str(gear_id))
			for line: String in gear_lines:
				print("    %s" % line)
	results["_gear"] = gear_rows
	# the encounter rules (Dec 3, Part B.2): every rule of every "Before the fight" panel, ids "R-<key>#<n>" for --only
	var rule_rows: Dictionary = {}
	var rules_probed: int = 0
	for found: Dictionary in RulesAudit.all_specs():
		var rule_id: String = "%s#%d" % [str(found["key"]), int(found["index"]) + 1]
		if only != null and only.search("R-" + rule_id) == null:
			continue
		var spec: Dictionary = found["spec"] as Dictionary
		print("AUDIT rule %s" % rule_id)
		var rule_lines: Array[String] = []
		var probed: bool = false
		var covered: String = ""
		for seat: Variant in seats:
			var outcome: Dictionary = RulesAudit.run_rule(str(found["key"]), spec, int(seat))
			probed = bool(outcome["probed"])
			covered = str(outcome["covered"])
			for line: Variant in outcome["fails"] as Array:
				rule_lines.append("seat %d: %s" % [int(seat), str(line)])
		rules_probed += 1 if probed else 0
		rule_rows[rule_id] = {"name": str(spec.get("name", "")), "text": str(spec.get("text", "")), "kind": str(spec.get("kind", "")), "side": str(spec.get("side", "enemy")),
			"probed": probed, "covered": covered, "fails": rule_lines}
		if not rule_lines.is_empty():
			scenario_failed += 1
			print("  FAIL rule %s (%s, %s)" % [rule_id, str(spec.get("name", "")), str(spec.get("kind", ""))])
			for line: String in rule_lines:
				print("    %s" % line)
	results["_rules"] = rule_rows
	print("card_audit: %d encounter rules, %d probed" % [rule_rows.size(), rules_probed])
	print("card_audit: %d pieces of equipment and stacks" % gear_rows.size())
	results["_items"] = item_rows
	results["_interactions"] = scenario_rows
	failed += scenario_failed
	print("card_audit: %d interactions, %d failed" % [scenario_rows.size(), scenario_failed])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://_logs/card_audit"))
	var file: FileAccess = FileAccess.open("res://_logs/card_audit/results.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(results, "\t"))
	file.close()
	print("card_audit: %d cards, %d failed, %d without an expectation, %.1f s" % [total, failed, missing, float(Time.get_ticks_msec() - started) / 1000.0])
	get_tree().quit(0 if failed == 0 and missing == 0 else 1)
