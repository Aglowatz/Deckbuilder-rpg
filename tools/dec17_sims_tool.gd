extends RefCounted
## Dec 16 night and Dec 17: measurements, run by `tools/dec17_sims.gd`. Measures only; rows are appended to --out.
##   --part=mimic --copies=N --hp=H [--games=20]      the Pantry Mimic (D-PC:2), each Path: Mimicry copies the first N units of the game
##                                                     (0 = the first of every turn), the Mimic at H HP (0 = the data's HP).
##   --part=seasoning --tag=before|after --deck=golems|gr|gn|ref|foes [--games=10]   Seasoning Station (G-14) decks against four plain decks,
##                                                     and the Buffet fights whose foe plays it.
##   --part=clock --tag=before|after --deck=three|ref|zone [--games=15]   the Alarm Clock (B-22) in a Beefcake deck.
##   --part=hunt [--games=60] [--seed=N]   Dec 16 night (Part C2): random draft-like fights under the fight cap, looking for a hang.
##   --part=primm --path=beefcake [--games=30] [--fix=name]   Primm's three phases, one Path a batch, phase by phase.
## The hero is the expected player of the fight's level (reference deck, gear, items) played by the planning AI.

const MIMIC: String = "D-PC:2"
const OPPONENTS: Array[String] = ["beefcake_bruisers", "necro_zombies", "refuse_rats", "gourmand_control"]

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
	out_path = str(args.get("out", "res://docs/design/sim/%s/%s.md" % [str(args.get("dir", "dec17")), part]))
	match part:
		"mimic":
			return _mimic()
		"seasoning":
			return _seasoning()
		"clock":
			return _clock()
		"primm":
			return _primm()
		"hunt":
			return _hunt()
	printerr("unknown part %s" % part)
	return false


func _specs() -> Dictionary:
	var by_id: Dictionary = {}
	for spec: EncounterSpec in EncounterCatalog.all(content):
		by_id[spec.id] = spec
	return by_id


func _path_of(name: String) -> Affinity.Type:
	for path: Affinity.Type in Affinity.colored_types():
		if Affinity.display_name(path).to_lower() == name.to_lower():
			return path
	return Affinity.Type.BEEFCAKE


# ---- The Pantry Mimic ------------------------------------------------------------------------------------------------------------


func _mimic() -> bool:
	var copies: int = int(args.get("copies", 2))
	var hp: int = int(args.get("hp", 0))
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
				modifier.value = 1 if copies <= 0 else Modifier.mirror_per_game(copies)
				found += 1
	if found == 0:
		printerr("the Mimic has no Mimicry rule on the player's seat")
		return false
	if hp > 0:
		spec.enemy_hp = hp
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
	_row("| Pantry Mimic (L%d) | %s | %d | %d | **%d%%** | %s | %.1f | %d s |" % [spec.expected_level,
		"the first unit of every turn" if copies <= 0 else "the first %d unit%s of the game" % [copies, "" if copies == 1 else "s"], spec.enemy_hp, total,
		roundi(100.0 * float(wins) / float(maxi(1, total))), ", ".join(per_path), float(turns) / float(maxi(1, total)), int((Time.get_ticks_msec() - started) / 1000.0)],
		"| Fight | Mimicry copies | Mimic HP | Games | Player wins | By Path | Turns | Took |\n|---|---|---:|---:|---:|---|---:|---:|\n")
	return true


# ---- Deck against plain decks ----------------------------------------------------------------------------------------------------


func _deck(name: String, recipe: Dictionary) -> Deck:
	return ZoneDecks.from_recipe(content, name, recipe)


## One deck against the four plain decks; returns [wins, games, plays of `watch`, games `watch` was played in, of those won, per-foe text].
func _against_four(deck: Deck, level: int, games: int, watch: String) -> Array:
	var wins: int = 0
	var total: int = 0
	var plays: int = 0
	var seen: int = 0
	var seen_won: int = 0
	var per: PackedStringArray = []
	for key: String in OPPONENTS:
		var foe: Deck = _deck(key, EnemyDecks.recipe(key))
		var result: BalanceSim.Result = BalanceSim.run_matchup(content, deck, foe, games, int(args.get("seed", 3000)), level)
		wins += result.wins
		total += result.games
		var entry: Dictionary = result.cards.get(watch, {}) as Dictionary
		plays += int(entry.get("plays", 0))
		seen += int(entry.get("games", 0))
		seen_won += int(entry.get("wins", 0))
		per.append("%s %d/%d" % [key, result.wins, result.games])
	return [wins, total, plays, seen, seen_won, ", ".join(per)]


func _deck_row(label: String, deck: Deck, level: int, games: int, watch: String, header_name: String) -> void:
	var started: int = Time.get_ticks_msec()
	var got: Array = _against_four(deck, level, games, watch)
	_row("| %s | %s | %d | **%d%%** | %s | %d | %s | %d s |" % [label, str(args.get("tag", "after")), int(got[1]),
		roundi(100.0 * float(got[0]) / float(maxi(1, int(got[1])))), str(got[5]), int(got[2]),
		"%d of %d" % [int(got[4]), int(got[3])], int((Time.get_ticks_msec() - started) / 1000.0)],
		"| Deck | %s | Games | Wins | By opposing deck | Times played | Won when played | Took |\n|---|---|---:|---:|---|---:|---|---:|\n" % header_name)


func _seasoning() -> bool:
	var games: int = int(args.get("games", 10))
	var which: String = str(args.get("deck", "golems"))
	match which:
		"golems":
			_deck_row("Gourmand Golems (2 Stations, Pastry Artificer, Meatloaf Mold, Chef de Golem)", _deck("Golems", EnemyDecks.recipe("gourmand_golems")), 12, games, "G-14", "Seasoning Station")
		"gr":
			_deck_row("Gourmand / Refusemancer tokens (3 Stations, Sewer Choir, Kidding Around, Compost Kitchen, Food Fight)",
				_deck("Kitchen rats", EnemyDecks.with_cards(EnemyDecks.recipe("gourmand_refusemancer"), {"G-14": 3, "R-35": 3, "R-05": 2})), 12, games, "G-14", "Seasoning Station")
		"gn":
			_deck_row("Gourmand / Necrocrat tokens (3 Stations, Skeleton Crew, Haunted Buffet, Eternal Kitchen, Pending Approval)",
				_deck("Kitchen staff", EnemyDecks.with_cards(EnemyDecks.recipe("gourmand_necrocrat"), {"G-14": 3, "N-35": 2})), 12, games, "G-14", "Seasoning Station")
		"ref":
			var ref: Deck = ProgressionModel.reference_deck(content, Affinity.Type.GOURMAND, 12)
			_deck_row("The Gourmand reference deck at level 12 (%d Station)" % ref.count_of("G-14"), ref, 12, games, "G-14", "Seasoning Station")
		"foes":
			# The Buffet's fights whose foe plays the Station: the player's side of the same change.
			var started: int = Time.get_ticks_msec()
			var wins: int = 0
			var total: int = 0
			var per: PackedStringArray = []
			for spec: EncounterSpec in EncounterCatalog.all(content):
				if int(spec.enemy_recipe.get("G-14", 0)) <= 0 or not (spec.group.begins_with("zone:") or spec.group.begins_with("dungeon:D-BUF") or spec.group.begins_with("dungeon:")):
					continue
				if per.size() >= int(args.get("fights", 4)):
					break
				var merged: BalanceSim.Result = BalanceSim.run_all_paths(content, spec, maxi(1, games / 4)).get("all") as BalanceSim.Result
				if merged == null:
					continue
				wins += merged.wins
				total += merged.games
				per.append("%s %d/%d" % [spec.title, merged.wins, merged.games])
			_row("| Fights whose foe plays the Station | %s | %d | **%d%%** | %s | | | %d s |" % [str(args.get("tag", "after")), total,
				roundi(100.0 * float(wins) / float(maxi(1, total))), ", ".join(per), int((Time.get_ticks_msec() - started) / 1000.0)],
				"| Deck | Seasoning Station | Games | Wins | By opposing deck | Times played | Won when played | Took |\n|---|---|---:|---:|---|---:|---|---:|\n")
	return true


func _clock() -> bool:
	var games: int = int(args.get("games", 15))
	var which: String = str(args.get("deck", "three"))
	var level: int = int(args.get("level", 8))
	var ref: Deck = ProgressionModel.reference_deck(content, Affinity.Type.BEEFCAKE, level)
	match which:
		"three":
			var clock: CardData = content.card("B-22")
			while ref.count_of("B-22") < 3:
				ref.cards.append(clock)
			_deck_row("The Beefcake reference deck at level %d with 3 Alarm Clocks" % level, ref, level, games, "B-22", "Clock")
		"ref":
			_deck_row("The Beefcake reference deck at level %d (%d Alarm Clock)" % [level, ref.count_of("B-22")], ref, level, games, "B-22", "Clock")
		"none":
			var kept: Array[CardData] = []
			for card: CardData in ref.cards:
				if card.id != "B-22":
					kept.append(card)
			ref.cards = kept
			_deck_row("The same deck without the Alarm Clock", ref, level, games, "B-22", "Clock")
	return true


# ---- Primm by Path ---------------------------------------------------------------------------------------------------------------


## Primm's three phases with one HP pool from full HP, the four allies and the Stolen Seasoning, one Path. `--fix` tries one proposal
## (nothing in the game changes): see `_apply_fix`.
func _primm() -> bool:
	var games: int = int(args.get("games", 30))
	var seed_value: int = int(args.get("seed", 7000))
	var path: Affinity.Type = _path_of(str(args.get("path", "beefcake")))
	var fix: String = str(args.get("fix", ""))
	var allies: Array[String] = ["beefcake", "gourmand", "necrocrat", "refusemancer"]
	EncounterCatalog.primm_allies = allies
	var by_id: Dictionary = _specs()
	var steps: Array[EncounterSpec] = []
	for phase: int in range(1, PrimmBoss.PHASES + 1):
		var spec: EncounterSpec = by_id.get("D-PC:22:phase%d" % phase) as EncounterSpec
		if spec == null:
			printerr("no phase %d" % phase)
			return false
		steps.append(spec)
	var player: PlayerSpec = ProgressionModel.player_for(content, steps[0], path)
	player.extra_sources.append(MainDungeonDef.boon_source("Stolen Seasoning", [CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, 1, Modifier.ANY_COLOR, 0)] as Array[Modifier]))
	_apply_fix(fix, player, steps, path)
	var started: int = Time.get_ticks_msec()
	var cleared: int = 0
	var lost_at: Array[int] = [0, 0, 0]
	var hp_into: Array[int] = [0, 0, 0]
	var reached: Array[int] = [0, 0, 0]
	var turns: Array[int] = [0, 0, 0]
	var foe_hp_left: Array[int] = [0, 0, 0]
	for run_index: int in range(games):
		var hp: int = 0
		var items: Dictionary = player.items.duplicate()
		var alive: bool = true
		for index: int in range(steps.size()):
			var scratch: BalanceSim.Result = BalanceSim.Result.new()
			scratch.encounter = steps[index]
			var first: int = steps[index].first_player if steps[index].first_player >= 0 else (run_index + index) % 2
			reached[index] += 1
			var game: GameState = BalanceSim.play_game(content, player, steps[index], seed_value + int(path) * 100000 + run_index * 31 + index, first, hp, items, scratch)
			turns[index] += game.turn_number()
			if game.winner != 0:
				alive = false
				lost_at[index] += 1
				foe_hp_left[index] += game.players[1].hp
				break
			hp = game.players[0].hp
			hp_into[index] += hp
		if alive:
			cleared += 1
	var phase_text: PackedStringArray = []
	for index: int in range(3):
		phase_text.append("%d lost of %d (HP after a win %.0f, turns %.1f, Primm's HP left on a loss %.0f)" % [lost_at[index], reached[index],
			float(hp_into[index]) / float(maxi(1, reached[index] - lost_at[index])), float(turns[index]) / float(maxi(1, reached[index])),
			float(foe_hp_left[index]) / float(maxi(1, lost_at[index]))])
	_row("| %s | %s | %d | **%d%%** (%d) | %s | %s | %s | %d s |" % [Affinity.display_name(path), fix if not fix.is_empty() else "as in the game", games,
		roundi(100.0 * float(cleared) / float(maxi(1, games))), cleared, phase_text[0], phase_text[1], phase_text[2], int((Time.get_ticks_msec() - started) / 1000.0)],
		"| Path | Variant | Runs | Beat all three phases | Phase 1 | Phase 2 | Phase 3 | Took |\n|---|---|---:|---:|---|---|---|---:|\n")
	return true


## The proposals tried for a Path that is out of band (Dec 16 night, Part D). Sim only.
func _apply_fix(fix: String, player: PlayerSpec, steps: Array[EncounterSpec], _path: Affinity.Type) -> void:
	match fix:
		"":
			pass
		"standard44":
			# Standardization makes every unit a 4/4 instead of a 3/3 (hits all Paths alike)
			for spec: EncounterSpec in steps:
				for sources: Array in [spec.player_sources, spec.enemy_sources]:
					for source: ModifierSource in sources:
						for modifier: Modifier in source.modifiers:
							if modifier.kind == Modifier.Kind.STANDARDIZE_UNITS:
								modifier.value = 4
								modifier.value2 = 4
		"no_standard":
			for spec: EncounterSpec in steps:
				for sources: Array in [spec.player_sources, spec.enemy_sources]:
					for source: ModifierSource in sources:
						var kept: Array[Modifier] = []
						for modifier: Modifier in source.modifiers:
							if modifier.kind != Modifier.Kind.STANDARDIZE_UNITS:
								kept.append(modifier)
						source.modifiers = kept
		"flex_hustle":
			# Grandmaster Flex's ally gives the hero's units Hustle (a Beefcake-side boon)
			player.extra_sources.append(MainDungeonDef.boon_source("Flex's Pep Talk", [CardBuilder.modifier(Modifier.Kind.GRANT_KEYWORD_TO_UNITS, int(CardEnums.Keyword.HUSTLE))] as Array[Modifier]))
		"cap3", "no_cap":
			# "Two Is the Perfect Number" lets three cards through a turn (or is gone: a diagnosis, not a proposal)
			for source: ModifierSource in steps[0].player_sources:
				var kept: Array[Modifier] = []
				for modifier: Modifier in source.modifiers:
					if modifier.kind == Modifier.Kind.MAX_NON_INFRASTRUCTURE_PLAYS_PER_TURN:
						if fix == "no_cap":
							continue
						modifier.value = 3
					kept.append(modifier)
				source.modifiers = kept
		"unravel11", "unravel21":
			# phase 3, "Everything He Cannot Control": his units get +1/+1 (or +2/+1) instead of +2/+2
			for source: ModifierSource in steps[2].enemy_sources:
				for modifier: Modifier in source.modifiers:
					if modifier.kind == Modifier.Kind.STAT_CHANGE and modifier.value == 2 and modifier.value2 == 2:
						modifier.value = 1 if fix == "unravel11" else 2
						modifier.value2 = 1
		"cap3_unravel21":
			_apply_fix("cap3", player, steps, _path)
			_apply_fix("unravel21", player, steps, _path)
		"hp5":
			player.extra_sources.append(MainDungeonDef.boon_source("Second Wind", [CardBuilder.modifier(Modifier.Kind.MAX_HP, 5)] as Array[Modifier]))
		_:
			printerr("unknown fix %s" % fix)


func _row(row: String, header: String) -> void:
	var existing: String = FileAccess.get_file_as_string(out_path) if FileAccess.file_exists(out_path) else ""
	if existing.is_empty():
		existing = header
	print(row)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_path.get_base_dir()))
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		printerr("cannot write %s" % out_path)
		return
	file.store_string(existing + row + "\n")
	file.close()


# ---- Dec 16 night, Part C2: the hang hunt ---------------------------------------------------------------------------------------------
# Random decks the way a draft makes them (two Paths, whatever came up), a third of each from the cards that make or copy
# tokens, the Seasoning Station in half of them. Played against each other, against the Pantry Mimic with two copies, and in
# the rooms of Primm's Castle and the House of Gains (Flex at the player's side). Every game runs under `FightCap` (60 turns,
# 5,000 actions, a dump on a cut chain) and under the stall watchdog (180 s without an action: dump and stop).


func _hunt_pool(first: Affinity.Type, second: Affinity.Type) -> Array:
	var ids: Array = content.cards.keys()
	ids.sort()
	var plain: Array[CardData] = []
	var tokeners: Array[CardData] = []
	for id: Variant in ids:
		var card: CardData = content.cards[id] as CardData
		if card == null or card.is_token or card.is_infrastructure():
			continue
		var fits: bool = true
		for path: Affinity.Type in card.paths():
			fits = fits and (path == first or path == second)
		if not fits:
			continue
		var low: String = card.rules_text.to_lower()
		if low.contains("token") or low.contains("copy") or low.contains("copies"):
			tokeners.append(card)
		else:
			plain.append(card)
	return [plain, tokeners]


func _random_deck(rng: RandomNumberGenerator, label: String) -> Array:
	var paths: Array[Affinity.Type] = Affinity.colored_types()
	var first: Affinity.Type = paths[rng.randi() % paths.size()]
	var second: Affinity.Type = paths[rng.randi() % paths.size()]
	var recipe: Dictionary = {}
	var infra: int = 0
	for source: Affinity.Type in [first, second]:
		var taken: int = 0
		for card: CardData in ProgressionModel.reference_deck(content, source, 16).cards:
			if card.is_infrastructure() and taken < 9:
				recipe[card.id] = int(recipe.get(card.id, 0)) + 1
				taken += 1
				infra += 1
	var pools: Array = _hunt_pool(first, second)
	var plain: Array[CardData] = pools[0]
	var tokeners: Array[CardData] = pools[1]
	var want: int = 45 - infra
	var from_tokeners: int = want / 3 if not tokeners.is_empty() else 0
	if rng.randf() < 0.5 and (first == Affinity.Type.GOURMAND or second == Affinity.Type.GOURMAND):
		recipe["G-14"] = 2
		want -= 2
	var guard: int = 0
	while want > 0 and guard < 2000:
		guard += 1
		var source: Array[CardData] = tokeners if from_tokeners > 0 else plain
		if source.is_empty():
			source = tokeners if plain.is_empty() else plain
		if source.is_empty():
			break
		var card: CardData = source[rng.randi() % source.size()]
		if int(recipe.get(card.id, 0)) >= 3:
			continue
		recipe[card.id] = int(recipe.get(card.id, 0)) + 1
		want -= 1
		from_tokeners -= 1
	return [_deck(label, recipe), first]


func _hunt() -> bool:
	var games: int = int(args.get("games", 60))
	var seed_value: int = int(args.get("seed", 9000))
	FightCap.dump_dir = "res://_logs/dec16_night"
	FightCap.watch_stalls()
	if args.has("probe"):
		FightCap.on_slow = _probe_costs  # --probe: what the thinking costs at a slow step
	var by_id: Dictionary = _specs()
	var rooms: Array[EncounterSpec] = []
	var room_ids: Array = by_id.keys()
	room_ids.sort()
	for id: Variant in room_ids:
		if str(id).begins_with("D-PC:") or str(id).begins_with("D-HOG:"):
			rooms.append(by_id[id] as EncounterSpec)
	var mimic: EncounterSpec = by_id.get(MIMIC) as EncounterSpec
	if mimic != null:
		for source: ModifierSource in mimic.player_sources:
			for modifier: Modifier in source.modifiers:
				if modifier.kind == Modifier.Kind.MIRROR_FIRST_UNIT:
					modifier.value = Modifier.mirror_per_game(2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var started: int = Time.get_ticks_msec()
	var longest_ms: int = 0
	var longest: String = ""
	var most_turns: int = 0
	var kinds: Dictionary = {"deck against deck": 0, "the Pantry Mimic": 0, "castle and House of Gains rooms": 0}
	var ended: int = 0
	var only_game: int = int(args.get("game", -1))
	for index: int in range(games):
		if only_game >= 0 and index != only_game:
			continue
		rng.seed = hash([seed_value, index])
		var made: Array = _random_deck(rng, "hunt %d-%d A" % [seed_value, index])
		var deck: Deck = made[0]
		var game_started: int = Time.get_ticks_msec()
		var what: String = ""
		var game: GameState = null
		var kind: int = index % 3
		if kind == 0 or rooms.is_empty():
			var other: Array = _random_deck(rng, "hunt %d-%d B" % [seed_value, index])
			var foe: EncounterSpec = EncounterSpec.new()
			foe.id = "deck:hunt"
			foe.title = "a random draft deck"
			foe.group = "decks"
			foe.kind = EncounterSpec.Kind.ELITE
			foe.enemy_name = "Random drafter %d" % index
			foe.enemy_hp = ProgressionTable.row(18).max_hp
			foe.enemy_recipe = (other[0] as Deck).copy_counts()
			foe.expected_level = 18
			var scratch: BalanceSim.Result = BalanceSim.Result.new()
			scratch.encounter = foe
			game = BalanceSim.play_game(content, PlayerSpec.make(deck, 18), foe, seed_value * 1000 + index, index % 2, 0, {}, scratch)
			what = "deck against deck"
		else:
			var spec: EncounterSpec = mimic if kind == 1 and mimic != null else rooms[rng.randi() % rooms.size()]
			var player: PlayerSpec = ProgressionModel.player_for(content, spec, made[1] as Affinity.Type)
			player.deck = deck
			var scratch: BalanceSim.Result = BalanceSim.Result.new()
			scratch.encounter = spec
			game = BalanceSim.play_game(content, player, spec, seed_value * 1000 + index, index % 2, 0, player.items.duplicate(), scratch)
			what = "the Pantry Mimic" if spec == mimic else "castle and House of Gains rooms"
		kinds[what] = int(kinds[what]) + 1
		ended += 1 if game != null and game.is_over() else 0
		most_turns = maxi(most_turns, game.turn_number() if game != null else 0)
		var took: int = Time.get_ticks_msec() - game_started
		if took > longest_ms:
			longest_ms = took
			longest = "%s, seed %d game %d" % [what, seed_value, index]
	FightCap.stop_watching()
	_row("| %d | %d | %d deck against deck, %d Pantry Mimic (two copies), %d castle and House of Gains rooms | %d | %d | %d | %d | %d | %.1f s (%s) | %d s |" % [seed_value, games,
		int(kinds["deck against deck"]), int(kinds["the Pantry Mimic"]), int(kinds["castle and House of Gains rooms"]), ended, FightCap.capped.size(),
		FightCap.dump_paths.size() - FightCap.capped.size(), FightCap.slow_actions.size(), most_turns, float(longest_ms) / 1000.0, longest,
		int((Time.get_ticks_msec() - started) / 1000.0)],
		"| Seed | Games | Of which | Ended | Over a cap | Chains cut | Actions over 20 s | Most turns | Longest game | Took |\n|---:|---:|---|---:|---:|---:|---:|---:|---|---:|\n")
	for line: String in FightCap.capped:
		print("hunt: CAPPED %s" % line)
	for line: String in FightCap.slow_actions:
		print("hunt: SLOW %s" % line)
	return FightCap.capped.is_empty()


## What one piece of the AI's thinking costs on the board of a slow step: a copy of the game, a score of the board, and a whole
## decision at each skill, counted by nodes (the sims) and against the live game's clock (500 ms).
func _probe_costs(game: GameState) -> void:
	var who: int = game.awaiting_player()
	if who < 0:
		return
	var started: int = Time.get_ticks_usec()
	for i: int in 5:
		game.clone(false, 1 - who)
	var clone_ms: float = float(Time.get_ticks_usec() - started) / 5000.0
	var scorer: AIEvaluator = AIEvaluator.new(AIPersonality.new())
	started = Time.get_ticks_usec()
	for i: int in 5:
		scorer.evaluate(game, who)
	var score_ms: float = float(Time.get_ticks_usec() - started) / 5000.0
	var parts: PackedStringArray = []
	for skill: int in [0, 1, 2]:
		for by_nodes: bool in [true, false]:
			var personality: AIPersonality = AIPersonality.new()
			personality.skill = skill
			var ai: AIPlayer = AIPlayer.new(personality)
			ai.deterministic = by_nodes
			var copy: GameState = game.clone()
			started = Time.get_ticks_usec()
			ai.choose_action(copy)
			parts.append("skill %d %s %.1f s" % [skill, "by nodes" if by_nodes else "live clock", float(Time.get_ticks_usec() - started) / 1000000.0])
	print("hunt: PROBE turn %d phase %d step %d, units %d against %d: a copy %.0f ms, a score %.0f ms; one decision: %s" % [game.turn, int(game.phase), int(game.combat_step),
		game.players[0].units().size(), game.players[1].units().size(), clone_ms, score_ms, ", ".join(parts)])
