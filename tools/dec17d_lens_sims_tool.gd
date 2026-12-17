extends "res://tools/dec09_zone_fights_tool.gd"
## Dec 17 day (Part C): Siphon's Lens before and after it also gives 1 energy of any Path each turn.
## Heroes: each Path's reference player of the progression model at level 25 (the Lab's level, where the Lens is won), played by the
## planning AI, with the relic slot holding: nothing ("none"), the Lens as it was ("before": +1 card a turn, Max HP -2), the Lens
## as it is now ("after": the same and 1 any-Path energy a turn) or the model's own relic ("model", for scale).
## Fights: eight late single fights at full HP (FIGHTS). The same seeds play every variant. Measures only.
##   bash tools/run_dec17d_lens_sims.sh <variant> [--runs=6]        rows: docs/design/sim/dec17d/siphons_lens.md

const FIGHTS: Array[String] = ["D-LAB:16", "D-LAB:13", "S-GALLERY:13", "arena:arena_four_fists_unbound", "arena:arena_marshal", "D-PC:22:phase3", "S-BEEF:3", "S-PASTE:3"]
const LEVEL: int = 25
const LENS: String = "siphons_lens"


func run() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--"):
			var parts: PackedStringArray = arg.substr(2).split("=", true, 1)
			args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	content = ContentLibrary.load_all()
	var by_id: Dictionary = {}
	for spec: EncounterSpec in EncounterCatalog.all(content):
		by_id[spec.id] = spec
	var variant: String = str(args.get("variant", "after"))
	_runs = int(args.get("runs", 6))
	_seed = int(args.get("seed", 17120))
	_out_path = str(args.get("out", "res://docs/design/sim/dec17d/siphons_lens.md"))
	BalanceSim.full_opponent_hands = true
	var started: int = Time.get_ticks_msec()
	var basis: EncounterSpec = EncounterSpec.new()
	basis.expected_level = LEVEL
	var heroes: Array[PlayerSpec] = []
	for path: Affinity.Type in Affinity.colored_types():
		heroes.append(_with_relic(ProgressionModel.player_for(content, basis, path), variant))
	var games: int = 0
	var wins: int = 0
	var turns: int = 0
	var hp_left: int = 0
	var per_fight: PackedStringArray = []
	var per_hero: Dictionary = {}
	for fight_index: int in range(FIGHTS.size()):
		var encounter: EncounterSpec = by_id.get(FIGHTS[fight_index]) as EncounterSpec
		if encounter == null:
			printerr("no encounter %s" % FIGHTS[fight_index])
			return false
		var fight_wins: int = 0
		var fight_games: int = 0
		for hero_index: int in range(heroes.size()):
			var hero: PlayerSpec = heroes[hero_index]
			for run_index: int in range(_runs):
				var scratch: BalanceSim.Result = BalanceSim.Result.new()
				scratch.encounter = encounter
				var first: int = encounter.first_player if encounter.first_player >= 0 else run_index % 2
				var game: GameState = BalanceSim.play_game(content, hero, encounter, _seed + run_index * 31 + fight_index * 7 + hero_index * 101, first, 0, hero.items.duplicate(), scratch)
				games += 1
				fight_games += 1
				turns += game.turn
				var tally: Array = per_hero.get(hero.label, [0, 0]) as Array
				tally[1] = int(tally[1]) + 1
				if game.winner == 0:
					wins += 1
					fight_wins += 1
					hp_left += maxi(0, game.players[0].hp)
					tally[0] = int(tally[0]) + 1
				per_hero[hero.label] = tally
		per_fight.append("%s %d/%d" % [encounter.enemy_name.get_slice(",", 0), fight_wins, fight_games])
	var hero_words: PackedStringArray = []
	for label: Variant in per_hero.keys():
		hero_words.append("%s %d%%" % [str(label), roundi(100.0 * float((per_hero[label] as Array)[0]) / float(maxi(1, int((per_hero[label] as Array)[1]))))])
	var existing: String = FileAccess.get_file_as_string(_out_path) if FileAccess.file_exists(_out_path) else ""
	if existing.is_empty():
		existing = "| Relic slot | Heroes | Games | Won | Avg turns | Avg HP left in a win | By Path | By fight (won / played) | Took |\n|---|---:|---:|---:|---:|---:|---|---|---:|\n"
	var row: String = "| %s | L%d | %d | **%d%%** | %.1f | %.1f | %s | %s | %d s |" % [_relic_words(variant, heroes), LEVEL, games, roundi(100.0 * float(wins) / float(maxi(1, games))), float(turns) / float(maxi(1, games)),
		float(hp_left) / float(maxi(1, wins)), ", ".join(hero_words), "; ".join(per_fight), int((Time.get_ticks_msec() - started) / 1000.0)]
	print(row)
	DirAccess.make_dir_recursive_absolute(_out_path.get_base_dir())
	var file: FileAccess = FileAccess.open(_out_path, FileAccess.WRITE)
	if file == null:
		printerr("cannot write %s" % _out_path)
		return false
	file.store_string(existing + row + "\n")
	file.close()
	return true


func _relic_words(variant: String, heroes: Array[PlayerSpec]) -> String:
	match variant:
		"none":
			return "empty"
		"before":
			return "Siphon's Lens as it was (+1 card, Max HP -2)"
		"after":
			return "Siphon's Lens now (+1 card, +1 any-Path energy, Max HP -2)"
	var relics: PackedStringArray = []
	for hero: PlayerSpec in heroes:
		relics.append(str(hero.get_meta("model_relic", "none")))
	return "the model's own relic (%s)" % ", ".join(relics)


## The hero with the relic slot set for `variant`. The Lens "before" is built here (its two old modifiers) so the same build of the
## game measures both.
func _with_relic(spec: PlayerSpec, variant: String) -> PlayerSpec:
	var lens: EquipmentData = content.equipment_piece(LENS)
	var kept: Array[String] = []
	var model_relic: String = "none"
	for id: String in spec.equipment_ids:
		var piece: EquipmentData = content.equipment_piece(id)
		if piece != null and int(piece.slot) == int(lens.slot):
			model_relic = piece.source_name
			if variant != "model":
				continue
		kept.append(id)
	spec.set_meta("model_relic", model_relic)
	spec.equipment_ids = kept
	if variant == "after":
		spec.equipment_ids.append(LENS)
	elif variant == "before":
		var old: Array[Modifier] = []
		for modifier: Modifier in lens.modifiers:
			if modifier.kind != Modifier.Kind.START_OF_TURN_EFFECT:
				old.append(modifier)
		spec.extra_sources.append(CardBuilder.modifier_source("Siphon's Lens (before)", ModifierSource.SourceKind.EQUIPMENT, old))
	return spec
