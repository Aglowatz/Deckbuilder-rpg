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
