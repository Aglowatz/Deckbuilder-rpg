class_name BuntingProbe
extends Node
## Nov 29 (Part A.1): every string of flags in the game hangs from something at both ends. Crosspath, the four Path zones and the Capital
## are each loaded twice - as a new game finds them (oppressed), and with every zone freed and Primm fallen (the freed zones' hub bunting,
## the Capital's restored arches and its celebration) - and for every string recorded with `Bunting.record` the probe measures the gap
## from each end to the nearest solid triangle that is not the string itself (`BuntingCheck`). PASS when every gap is within
## `BuntingCheck.TOLERANCE`.
##   bash tools/run_bunting_probe.sh     (BUNTING_AREAS=gourmand,town to limit it)
## Report: _screenshots/bunting_probe/report.md

const OUT_DIR: String = "res://_screenshots/bunting_probe/"
const TAG: String = "bunting_probe"
const AREAS: Array[String] = ["town", "beefcake", "necrocrat", "gourmand", "refusemancer", "final"]

var driver: UiDriver
var _rows: PackedStringArray = []
var _failures: PackedStringArray = []
var _strings: int = 0


func run() -> void:
	if not SaveGuard.test_mode():
		print("%s: FAILED - not started under the save guard (use tools/run_bunting_probe.sh)" % TAG)
		get_tree().quit(1)
		return
	Session.save_enabled = false
	SceneManager.show_loading_screens = false
	driver = UiDriver.new(get_tree())
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var wanted: String = OS.get_environment("BUNTING_AREAS")
	for freed: bool in [false, true]:
		_new_game(freed)
		await driver.frames(5)
		for area: String in AREAS:
			if wanted != "" and not wanted.split(",").has(area):
				continue
			await _area(area, freed)
	var report: FileAccess = FileAccess.open(OUT_DIR + "report.md", FileAccess.WRITE)
	if report != null:
		report.store_string("# Bunting probe (Nov 29)\n\nEvery string of flags, both ends: the gap in metres from the end to the nearest solid thing that is not the string itself. PASS within %.2f m.\n\n| Area | State | String (node) | Span | Gap at one end | Gap at the other | Result |\n|---|---|---|---:|---:|---:|---|\n%s\n" % [BuntingCheck.TOLERANCE, "\n".join(_rows)])
		report.close()
	print("%s: %s - %d strings, %d failed" % [TAG, "PASSED" if _failures.is_empty() and _strings > 0 else "FAILED", _strings, _failures.size()])
	for failure: String in _failures:
		print("%s:   %s" % [TAG, failure])
	get_tree().quit(0 if _failures.is_empty() and _strings > 0 else 1)


func _new_game(freed: bool) -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.flags[QuestDefinitions.LEGACY_FLAG] = true
	for zone_id: String in Gatekeepers.IDS:
		Session.set_flag(CorruptedNpcs.unlock_flag(zone_id))
	Session.set_flag(CapitalZone.FLAG_GATE_OPEN)
	Session.set_flag(CapitalZone.FLAG_INSIDE)
	Session.set_flag(CapitalZone.FLAG_HUB_KNOWN)
	if freed:
		for zone_id: String in DraftChallenges.ZONES:
			Session.flags[str(ZoneCompletion.flag_name(zone_id))] = true
		Session.set_flag(CapitalZone.FLAG_FREED)


func _area(area: String, freed: bool) -> void:
	if area == "town":
		SceneManager.go_to_town()
	else:
		Session.enter_zone(area)
	var scene: Node = await _wait_for_world()
	var state: String = "freed" if freed else "oppressed"
	if scene == null:
		_failures.append("%s (%s): the scene did not load" % [area, state])
		return
	await driver.seconds(2.0)
	var rows: Array[Dictionary] = BuntingCheck.check_all(scene)
	for row: Dictionary in rows:
		_strings += 1
		var ok: bool = bool(row["ok"])
		_rows.append("| %s | %s | %s | %.1f | %.2f | %.2f | %s |" % [area, state, str(row["node"]), float(row["span"]), float(row["gap_from"]), float(row["gap_to"]), "ok" if ok else "**FAIL**"])
		if not ok:
			_failures.append("%s (%s): %s - a string %.1f m long ends %.2f m and %.2f m from anything solid (%s -> %s)" % [area, state, str(row["node"]), float(row["span"]), float(row["gap_from"]), float(row["gap_to"]), str(row["from"]), str(row["to"])])
	print("%s: %s (%s): %d strings" % [TAG, area, state, rows.size()])


func _wait_for_world() -> Node:
	var elapsed: float = 0.0
	while elapsed < 60.0:
		var scene: Node = get_tree().current_scene
		if scene != null and (scene is TownScene or scene is ZoneScene) and not SceneManager.busy and scene.get("player") != null:
			return scene
		await driver.frames(5)
		elapsed += 5.0 / 60.0
	return null
