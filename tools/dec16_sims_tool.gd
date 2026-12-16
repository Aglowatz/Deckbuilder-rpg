extends RefCounted
## Dec 16 (Part B3, B4): two measurements, run by `tools/dec16_sims.gd`. Measures only; rows are appended to --out.
##   --part=mimic --variant=before|after   the Pantry Mimic alone (D-PC:2) at full HP, each Path: Mimicry copying the first unit of
##       every turn (before) or only the first unit of the game (after).
## The hero is the expected player of the fight's level (reference deck, gear, items) played by the planning AI.

const MIMIC: String = "D-PC:2"

var args: Dictionary = {}
var content: ContentSet = null
var out_path: String = ""


func run() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--"):
			var parts: PackedStringArray = arg.substr(2).split("=", true, 1)
			args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	content = ContentLibrary.load_all()
	var part: String = str(args.get("part", "mimic"))
	out_path = str(args.get("out", "res://docs/design/sim/dec16/%s.md" % part))
	if part == "mimic":
		return _mimic()
	return _primm()


func _specs() -> Dictionary:
	var by_id: Dictionary = {}
	for spec: EncounterSpec in EncounterCatalog.all(content):
		by_id[spec.id] = spec
	return by_id


func _mimic() -> bool:
	var variant: String = str(args.get("variant", "after"))
	var games: int = int(args.get("games", 20))
	var seed_value: int = int(args.get("seed", 7000))
	var spec: EncounterSpec = _specs().get(MIMIC) as EncounterSpec
	if spec == null:
		printerr("no %s" % MIMIC)
		return false
	var found: int = 0
	for source: ModifierSource in spec.player_sources:
		for modifier: Modifier in source.modifiers:
			if modifier.kind == Modifier.Kind.MIRROR_FIRST_UNIT:
				modifier.value = 1 if variant == "before" else Modifier.MIRROR_ONCE_A_GAME
				found += 1
	if found == 0:
		printerr("the Mimic has no Mimicry rule on the player's seat")
		return false
	var started: int = Time.get_ticks_msec()
	var wins: int = 0
	var total: int = 0
	var turns: int = 0
	var per_path: PackedStringArray = []
	for path: Affinity.Type in Affinity.colored_types():
		var player: PlayerSpec = ProgressionModel.player_for(content, spec, path)
		var won: int = 0
		for index: int in range(games):
			var scratch: BalanceSim.Result = BalanceSim.Result.new()
			scratch.encounter = spec
			var game: GameState = BalanceSim.play_game(content, player, spec, seed_value + int(path) * 100000 + index * 31, index % 2, 0, player.items.duplicate(), scratch)
			total += 1
			turns += game.turn_number()
			if game.winner == 0:
				won += 1
		wins += won
		per_path.append("%s %d/%d" % [Affinity.display_name(path), won, games])
	_row("| Pantry Mimic (L%d) | %s | %s | %d | **%d%%** | %s | %.1f | %d s |" % [spec.expected_level, variant,
		"copies the first unit of every turn" if variant == "before" else "copies only the first unit of the game", total,
		roundi(100.0 * float(wins) / float(maxi(1, total))), ", ".join(per_path), float(turns) / float(maxi(1, total)), int((Time.get_ticks_msec() - started) / 1000.0)],
		"| Fight | Variant | Rule | Games | Player wins | By Path | Turns | Took |\n|---|---|---|---:|---:|---|---:|---:|\n")
	return true


## --part=primm --variant=before|after [--allies=beefcake,gourmand,necrocrat,refusemancer] [--seasoning=1] [--games=8]
## Primm's three phases with one HP pool from full HP, each Path. The Stolen Seasoning (+1/+0) rides on the hero's seat when asked.
## before = Grandmaster Flex, as a castle ally, still gives the hero's other units +1/+1 at the start of each of the hero's turns
## (his House of Gains token's script, unnamed in this fight until Dec 16); after = he only stands and fights.
func _primm() -> bool:
	var variant: String = str(args.get("variant", "after"))
	var games: int = int(args.get("games", 8))
	var seed_value: int = int(args.get("seed", 7000))
	var allies: Array[String] = []
	for zone_id: String in str(args.get("allies", "beefcake,gourmand,necrocrat,refusemancer")).split(",", false):
		allies.append(zone_id)
	var seasoning: bool = str(args.get("seasoning", "1")) != "0"
	EncounterCatalog.primm_allies = allies
	var by_id: Dictionary = _specs()
	var steps: Array[EncounterSpec] = []
	var house_token: CardData = TokenRegistry.data(CastleAllies.FLEX_TOKEN)
	for phase: int in range(1, PrimmBoss.PHASES + 1):
		var spec: EncounterSpec = by_id.get("D-PC:22:phase%d" % phase) as EncounterSpec
		if spec == null:
			printerr("no phase %d" % phase)
			return false
		for source: ModifierSource in spec.player_sources:
			for modifier: Modifier in source.modifiers:
				if modifier.kind == Modifier.Kind.ARRIVING_UNIT:
					for token: CardData in modifier.tokens:
						token.script_text = house_token.script_text if variant == "before" else CastleAllies.FLEX_SCRIPT
		steps.append(spec)
	var started: int = Time.get_ticks_msec()
	var total: int = 0
	var cleared: int = 0
	var lost_at: Array[int] = [0, 0, 0]
	var per_path: PackedStringArray = []
	for path: Affinity.Type in Affinity.colored_types():
		var player: PlayerSpec = ProgressionModel.player_for(content, steps[0], path)
		if seasoning:
			player.extra_sources.append(MainDungeonDef.boon_source("Stolen Seasoning", [CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, 1, Modifier.ANY_COLOR, 0)] as Array[Modifier]))
		var won: int = 0
		for run_index: int in range(games):
			total += 1
			var hp: int = 0
			var items: Dictionary = player.items.duplicate()
			var alive: bool = true
			for index: int in range(steps.size()):
				var scratch: BalanceSim.Result = BalanceSim.Result.new()
				scratch.encounter = steps[index]
				var first: int = steps[index].first_player if steps[index].first_player >= 0 else (run_index + index) % 2
				var game: GameState = BalanceSim.play_game(content, player, steps[index], seed_value + int(path) * 100000 + run_index * 31 + index, first, hp, items, scratch)
				if game.winner != 0:
					alive = false
					lost_at[index] += 1
					break
				hp = game.players[0].hp
			if alive:
				won += 1
		cleared += won
		per_path.append("%s %d/%d" % [Affinity.display_name(path), won, games])
	_row("| Primm, three phases (L%d) | %s | %s | %s%s | %d | **%d%%** | %s | %d / %d / %d | %d s |" % [steps[0].expected_level, variant,
		"Flex pumps the hero's other units +1/+1 each turn" if variant == "before" else "Flex only stands and fights",
		", ".join(allies) if not allies.is_empty() else "no ally", " + Stolen Seasoning" if seasoning else "", total,
		roundi(100.0 * float(cleared) / float(maxi(1, total))), ", ".join(per_path), lost_at[0], lost_at[1], lost_at[2], int((Time.get_ticks_msec() - started) / 1000.0)],
		"| Fight | Variant | Flex | Allies and boons | Runs | Beat all three phases | By Path | Lost in phase 1 / 2 / 3 | Took |\n|---|---|---|---|---:|---:|---|---|---:|\n")
	return true


func _row(row: String, header: String) -> void:
	var existing: String = FileAccess.get_file_as_string(out_path) if FileAccess.file_exists(out_path) else ""
	if existing.is_empty():
		existing = header
	print(row)
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		printerr("cannot write %s" % out_path)
		return
	file.store_string(existing + row + "\n")
	file.close()
