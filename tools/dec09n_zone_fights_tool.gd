extends "res://tools/dec09_zone_fights_tool.gd"
## Dec 9 night (Part A3): the Dec 9 zone sims again under tonight's rules, for every zone as the second and third zone (and any
## place asked for). "Before" is the game as of Dec 9 (Caught Unprepared on gatekeepers and main dungeons until the first zone is
## freed; nothing else). "After" is tonight: roamers get Caught Unprepared back until the first zone is freed, and the Test
## Kitchen's enemy units have -1 attack until two zones are freed (the Half-Built Arsenal badge). Same heroes, levels, seeds and
## counts as the Dec 9 run, so the rows compare directly. Run by `tools/dec09n_zone_fights.gd`, headless. Measures only.


func run() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--"):
			var parts: PackedStringArray = arg.substr(2).split("=", true, 1)
			args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	content = ContentLibrary.load_all()
	var by_id: Dictionary = {}
	var ids: Array[String] = []
	for spec: EncounterSpec in EncounterCatalog.all(content):
		by_id[spec.id] = spec
		ids.append(spec.id)
	_zone = str(args.get("zone", "beefcake"))
	_place = clampi(int(args.get("place", 2)), 1, 4)
	_runs = int(args.get("runs", 10))
	_seed = int(args.get("seed", 9100))
	var part: String = str(args.get("part", "side"))
	_out_path = str(args.get("out", "res://docs/design/sim/dec09n/zone_fights.md"))
	BalanceSim.full_opponent_hands = true
	var levels: Array = LEVELS[_place]
	var freed: int = _place - 1
	# Dec 9: the gatekeeper and the main dungeon until the first zone is freed
	var gate_factor: float = ZoneOrderEase.hp_factor(_zone, freed)
	var gate_attack: int = ZoneOrderEase.attack_ease(_zone, freed)
	# tonight: the same ease on roamers; the Test Kitchen's -1 attack on top in its main dungeon
	var kitchen: int = ZoneOrderEase.kitchen_attack_ease(_zone, freed)
	if part == "main":
		var steps: Array = []
		for step: Variant in (ROUTES[MAIN[_zone]] as Dictionary)["A"] as Array:
			if step is String:
				steps.append(step)
			elif by_id.has("%s:%d" % [MAIN[_zone], int(step)]):
				steps.append(by_id["%s:%d" % [MAIN[_zone], int(step)]])
		_measure("main dungeon %s (route A)" % MAIN[_zone], steps, int(levels[2]), gate_factor, gate_attack, gate_factor, gate_attack + kitchen, true)
	elif part == "gate":
		if by_id.has("town:npc:%s" % _zone):
			_measure("gatekeeper", [by_id["town:npc:%s" % _zone]], int(levels[0]), gate_factor, gate_attack, gate_factor, gate_attack, false)
	elif part == "roam":
		for id: String in ids:
			if id.begins_with("zone:%s:" % _zone) and (not args.has("only") or id.contains(str(args["only"]))):
				_measure("roamer", [by_id[id]], int(levels[1]), 1.0, 0, gate_factor, gate_attack, false)
	else:
		var side: Array = []
		var side_key: String = str(args.get("side", SIDE.get(_zone, "")))
		for id: String in ids:
			if not side_key.is_empty() and id.begins_with(side_key + ":"):
				side.append(by_id[id])
		if not side.is_empty():
			_measure("side dungeon %s" % side_key, side, int(levels[1]), 1.0, 0, 1.0, 0, true)
	return not _rows.is_empty()
