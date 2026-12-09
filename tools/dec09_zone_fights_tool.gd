extends "res://tools/zone_runs_nov26_tool.gd"
## Dec 9 (Part B; finishes Dec 8, Part A6): a zone's gatekeeper, roamers, side dungeon and main dungeon met as the player's first, second,
## third or fourth zone, BEFORE the Dec 8 rework of Caught Unprepared (the old zone-order ease: by places early, on every fight of the
## zone) and AFTER it (only the gatekeeper and the main dungeon, only until the first zone is freed; roamers and side dungeons always at
## full strength). Run by `tools/dec09_zone_fights.gd`, headless:
##   Godot --headless --path . -s res://tools/dec09_zone_fights.gd -- --zone=gourmand --place=2 --part=gate|roam|side|main [--runs=10]
##       [--out=res://docs/design/sim/dec09/zone_fights.md]      (--list=true prints every encounter id)
## Heroes: each Path's reference player (deck, gear, items) of the progression model at the level given for that place, played by the
## planning AI; `runs` games per Path. A gatekeeper or a roamer is one fight at full HP. A dungeon is one HP pool through its fights (the
## main dungeon's route A with its +5 heal room; the side dungeon's fights in order). The ease is applied as the game applies it
## (`ZoneOrderEase.apply`'s rounding, the attack ease as a zone source on the foe). The same seeds play before and after. Measures only.

const MAIN: Dictionary = {"beefcake": "D-HOG", "gourmand": "D-TTK", "necrocrat": "D-HFA", "refusemancer": "D-ROT"}
## The old rule's order of zones (removed on Dec 8; kept here only to measure "before").
const OLD_PLACE: Dictionary = {"beefcake": 1, "necrocrat": 2, "gourmand": 3, "refusemancer": 4}
## Hero level by place: [gatekeeper, roamers and side dungeon, main dungeon].
const LEVELS: Dictionary = {1: [5, 6, 8], 2: [9, 10, 11], 3: [12, 13, 14], 4: [15, 16, 17]}

var _rows: PackedStringArray = []
var _runs: int = 10
var _seed: int = 9100
var _zone: String = ""
var _place: int = 1
var _out_path: String = ""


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
	if args.has("list"):
		for id: String in ids:
			var spec: EncounterSpec = by_id[id]
			print("ENC|%s|%s|L%d|hp %d" % [spec.id, spec.enemy_name, spec.expected_level, spec.enemy_hp])
		return true
	_zone = str(args.get("zone", "beefcake"))
	_place = clampi(int(args.get("place", 1)), 1, 4)
	_runs = int(args.get("runs", 10))
	_seed = int(args.get("seed", 9100))
	var part: String = str(args.get("part", "side"))
	_out_path = str(args.get("out", "res://docs/design/sim/dec09/zone_fights.md"))
	BalanceSim.full_opponent_hands = true
	var levels: Array = LEVELS[_place]
	var freed: int = _place - 1
	# before: the old rule eased every fight of the zone by places early (and the first-zone factor)
	var early: int = maxi(0, int(OLD_PLACE[_zone]) - _place)
	var old_factor: float = ZoneOrderEase.EARLY_HP_FACTOR[early] * (ZoneOrderEase.FIRST_ZONE_FACTOR if freed == 0 else 1.0)
	old_factor = maxf(ZoneOrderEase.HP_FLOOR, old_factor) if old_factor < 1.0 else 1.0
	var old_attack: int = ZoneOrderEase.ATTACK_EASE_BY_STEP[early]
	# after: the game's own rule for gatekeepers and main dungeons; nothing for roamers and side dungeons
	var new_factor: float = ZoneOrderEase.hp_factor(_zone, freed)
	var new_attack: int = ZoneOrderEase.attack_ease(_zone, freed)
	if part == "main":
		var steps: Array = []
		for step: Variant in (ROUTES[MAIN[_zone]] as Dictionary)["A"] as Array:
			if step is String:
				steps.append(step)
			elif by_id.has("%s:%d" % [MAIN[_zone], int(step)]):
				steps.append(by_id["%s:%d" % [MAIN[_zone], int(step)]])
		_measure("main dungeon %s (route A)" % MAIN[_zone], steps, int(levels[2]), old_factor, old_attack, new_factor, new_attack, true)
	elif part == "gate":
		if by_id.has("town:npc:%s" % _zone):
			_measure("gatekeeper", [by_id["town:npc:%s" % _zone]], int(levels[0]), old_factor, old_attack, new_factor, new_attack, false)
	elif part == "roam":
		for id: String in ids:
			if id.begins_with("zone:%s:" % _zone) and (not args.has("only") or id.contains(str(args["only"]))):  # --only=casserole: one roamer
				_measure("roamer", [by_id[id]], int(levels[1]), old_factor, old_attack, 1.0, 0, false)
	else:
		var side: Array = []
		var side_key: String = str(args.get("side", SIDE.get(_zone, "")))
		for id: String in ids:
			if not side_key.is_empty() and id.begins_with(side_key + ":"):
				side.append(by_id[id])
		if not side.is_empty():
			_measure("side dungeon %s" % side_key, side, int(levels[1]), old_factor, old_attack, 1.0, 0, true)
	return not _rows.is_empty()


## Appends one row to the table at once (a batch cut short keeps what it measured).
func _write(row: String) -> void:
	var existing: String = FileAccess.get_file_as_string(_out_path) if FileAccess.file_exists(_out_path) else ""
	if existing.is_empty():
		existing = "| Zone | As zone | Fight | Heroes | Games | Before: foe HP, attack | Before: won | After: foe HP, attack | After: won | Change | Per fight after (won / reached) | Took |\n|---|---:|---|---:|---:|---|---:|---|---:|---:|---|---:|\n"
	var file: FileAccess = FileAccess.open(_out_path, FileAccess.WRITE)
	if file == null:
		printerr("cannot write %s" % _out_path)
		return
	file.store_string(existing + row + "\n")
	file.close()


const SIDE: Dictionary = {"beefcake": "S-IRON", "gourmand": "S-GOUR", "necrocrat": "S-NECRO", "refusemancer": "S-REF"}


func _measure(kind: String, steps: Array, level: int, old_factor: float, old_attack: int, new_factor: float, new_attack: int, pooled: bool) -> void:
	var basis: EncounterSpec = EncounterSpec.new()
	basis.expected_level = level
	var names: PackedStringArray = []
	for step: Variant in steps:
		if step is EncounterSpec:
			names.append((step as EncounterSpec).enemy_name.get_slice(",", 0))
	var started: int = Time.get_ticks_msec()
	var after: Dictionary = _play(steps, basis, new_factor, new_attack, pooled)
	var same: bool = is_equal_approx(old_factor, new_factor) and old_attack == new_attack
	var before: Dictionary = after if same else _play(steps, basis, old_factor, old_attack, pooled)
	var change: int = roundi(100.0 * (float(after["rate"]) - float(before["rate"])))
	var row: String = "| %s | %d | %s: %s | L%d | %d | %s | %s | %s | **%d%%** | %s | %s | %d s |" % [_zone, _place, kind, names[0] if names.size() == 1 else "%d fights" % names.size(), level, int(after["total"]),
		_ease_text(old_factor, old_attack), "same" if same else "%d%%" % roundi(100.0 * float(before["rate"])), _ease_text(new_factor, new_attack), roundi(100.0 * float(after["rate"])),
		"-" if same else "%+d" % change, str(after["per_fight"]), int((Time.get_ticks_msec() - started) / 1000.0)]
	print(row)
	_rows.append(row)
	_write(row)


func _ease_text(factor: float, attack: int) -> String:
	if is_equal_approx(factor, 1.0) and attack == 0:
		return "full"
	return "%d%%, %s" % [roundi(factor * 100.0), ("%d" % attack) if attack != 0 else "0"]


## Plays the steps `_runs` times per Path with the ease on every foe; returns {rate, total, per_fight}.
func _play(steps: Array, basis: EncounterSpec, factor: float, attack: int, pooled: bool) -> Dictionary:
	var kept_hp: Dictionary = {}
	var kept_sources: Dictionary = {}
	for step: Variant in steps:
		if not step is EncounterSpec:
			continue
		var spec: EncounterSpec = step as EncounterSpec
		kept_hp[spec.id] = spec.enemy_hp
		kept_sources[spec.id] = spec.enemy_sources.duplicate()
		if not is_equal_approx(factor, 1.0):
			spec.enemy_hp = maxi(4, roundi(float(spec.enemy_hp) * factor))
		if attack != 0:
			var ease: Modifier = CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, attack, Modifier.ANY_COLOR, 0)
			ease.label = ZoneOrderEase.LABEL
			spec.enemy_sources.append(CardBuilder.modifier_source(ZoneOrderEase.LABEL, ModifierSource.SourceKind.ZONE, [ease] as Array[Modifier]))
	var reached: Dictionary = {}
	var won: Dictionary = {}
	var total: int = 0
	var cleared: int = 0
	for player: PlayerSpec in _players(basis, "ref", _seed):
		for run_index: int in range(_runs):
			total += 1
			var hp: int = 0
			var max_hp: int = 0
			var items: Dictionary = player.items.duplicate()
			var alive: bool = true
			for index: int in range(steps.size()):
				var step: Variant = steps[index]
				if step is String:
					if str(step).begins_with("heal") and hp > 0 and max_hp > 0:
						hp = mini(max_hp, hp + int(str(step).substr(4)))
					continue
				var encounter: EncounterSpec = step as EncounterSpec
				reached[encounter.id] = int(reached.get(encounter.id, 0)) + 1
				var scratch: BalanceSim.Result = BalanceSim.Result.new()
				scratch.encounter = encounter
				var first: int = encounter.first_player if encounter.first_player >= 0 else (run_index + index) % 2
				var game: GameState = BalanceSim.play_game(content, player, encounter, _seed + run_index * 31 + index * 7 + total * 101, first, hp if pooled else 0, items, scratch)
				max_hp = maxi(max_hp, game.players[0].max_hp)
				if game.winner != 0:
					alive = false
					break
				won[encounter.id] = int(won.get(encounter.id, 0)) + 1
				hp = maxi(1, game.players[0].hp)
			if alive:
				cleared += 1
	var per_fight: PackedStringArray = []
	for step: Variant in steps:
		if not step is EncounterSpec:
			continue
		var spec: EncounterSpec = step as EncounterSpec
		per_fight.append("%s %d/%d" % [spec.enemy_name.get_slice(",", 0), int(won.get(spec.id, 0)), int(reached.get(spec.id, 0))])
		spec.enemy_hp = int(kept_hp[spec.id])
		spec.enemy_sources = kept_sources[spec.id]
	return {"rate": float(cleared) / float(maxi(1, total)), "total": total, "per_fight": "; ".join(per_fight)}
