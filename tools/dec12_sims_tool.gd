extends "res://tools/dec09_zone_fights_tool.gd"
## Dec 12: two measurements on the Dec 9 zone-fight sim (same heroes, levels, seeds; `tools/dec09_zone_fights_tool.gd`).
##   --part=compost [--place=2] --variant=before|after   the Rotheart (D-ROT, route A) with Archdruid Compostella at full HP, or at
##       90% HP (Part B5: the owner's "apply -10% if about 30% of the heroes who reach her win").
##   --part=alert --zone=<zone> --kind=gate|main --variant=before|after   the zone as the FOURTH zone (three free): its gatekeeper
##       or its main dungeon (route A) as the game is, or with High Alert (enemy units +1/+1, `HighAlert.source()`) on every foe.
## One variant per run (a main dungeon at level 17 takes minutes); rows are appended to --out as they are measured. Measures only.

const BOSS: String = "D-ROT:13"
const BOSS_FACTOR: float = 0.9


func run() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--"):
			var parts: PackedStringArray = arg.substr(2).split("=", true, 1)
			args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	content = ContentLibrary.load_all()
	var by_id: Dictionary = {}
	for spec: EncounterSpec in EncounterCatalog.all(content):
		by_id[spec.id] = spec
	var part: String = str(args.get("part", "alert"))
	var variant: String = str(args.get("variant", "before"))
	_runs = int(args.get("runs", 10))
	_seed = int(args.get("seed", 9100))
	_out_path = str(args.get("out", "res://docs/design/sim/dec12/%s.md" % ("compostella" if part == "compost" else "high_alert")))
	BalanceSim.full_opponent_hands = true
	var started: int = Time.get_ticks_msec()
	var label: String = ""
	var steps: Array = []
	var level: int = 0
	var pooled: bool = true
	var note: String = "as the game is"
	if part == "compost":
		_zone = "refusemancer"
		_place = clampi(int(args.get("place", 2)), 1, 4)
		level = int((LEVELS[_place] as Array)[2])
		steps = _route(by_id, MAIN[_zone])
		label = "main dungeon D-ROT (route A)"
		var freed: int = _place - 1
		var factor: float = ZoneOrderEase.hp_factor(_zone, freed)
		var attack: int = ZoneOrderEase.attack_ease(_zone, freed)
		var boss: EncounterSpec = by_id.get(BOSS) as EncounterSpec
		if boss == null:
			printerr("no %s" % BOSS)
			return false
		var full_hp: int = boss.enemy_hp
		if variant == "after":
			boss.enemy_hp = roundi(float(full_hp) * BOSS_FACTOR)
		note = "Compostella %d HP%s" % [boss.enemy_hp, "" if variant == "before" else " (was %d)" % full_hp]
		var result: Dictionary = _play(steps, _basis(level), factor, attack, true)
		_row(label, level, variant, note, result, started)
		boss.enemy_hp = full_hp
		return true
	_zone = str(args.get("zone", "beefcake"))
	_place = 4
	var kind: String = str(args.get("kind", "gate"))
	if kind == "gate":
		level = int((LEVELS[_place] as Array)[0])
		if by_id.has("town:npc:%s" % _zone):
			steps.append(by_id["town:npc:%s" % _zone])
		label = "gatekeeper"
		pooled = false
	else:
		level = int((LEVELS[_place] as Array)[2])
		steps = _route(by_id, MAIN[_zone])
		label = "main dungeon %s (route A)" % MAIN[_zone]
	if steps.is_empty():
		return false
	var kept: Dictionary = {}
	if variant == "after":
		note = "High Alert: enemy units +1/+1"
		for step: Variant in steps:
			if step is EncounterSpec:
				var spec: EncounterSpec = step as EncounterSpec
				kept[spec.id] = spec.enemy_sources.duplicate()
				spec.enemy_sources.append(HighAlert.source())
	var played: Dictionary = _play(steps, _basis(level), 1.0, 0, pooled)
	for step: Variant in steps:
		if step is EncounterSpec and kept.has((step as EncounterSpec).id):
			(step as EncounterSpec).enemy_sources = kept[(step as EncounterSpec).id]
	_row(label, level, variant, note, played, started)
	return true


func _route(by_id: Dictionary, dungeon: String) -> Array:
	var steps: Array = []
	for step: Variant in (ROUTES[dungeon] as Dictionary)["A"] as Array:
		if step is String:
			steps.append(step)
		elif by_id.has("%s:%d" % [dungeon, int(step)]):
			steps.append(by_id["%s:%d" % [dungeon, int(step)]])
	return steps


func _basis(level: int) -> EncounterSpec:
	var basis: EncounterSpec = EncounterSpec.new()
	basis.expected_level = level
	return basis


func _row(label: String, level: int, variant: String, note: String, result: Dictionary, started: int) -> void:
	var existing: String = FileAccess.get_file_as_string(_out_path) if FileAccess.file_exists(_out_path) else ""
	if existing.is_empty():
		existing = "| Zone | As zone | Fight | Heroes | Runs | Variant | Rule | Cleared | Per fight (won / reached) | Took |\n|---|---:|---|---:|---:|---|---|---:|---|---:|\n"
	var row: String = "| %s | %d | %s | L%d | %d | %s | %s | **%d%%** | %s | %d s |" % [_zone, _place, label, level, int(result["total"]), variant, note, roundi(100.0 * float(result["rate"])), str(result["per_fight"]), int((Time.get_ticks_msec() - started) / 1000.0)]
	print(row)
	var file: FileAccess = FileAccess.open(_out_path, FileAccess.WRITE)
	if file == null:
		printerr("cannot write %s" % _out_path)
		return
	file.store_string(existing + row + "\n")
	file.close()
