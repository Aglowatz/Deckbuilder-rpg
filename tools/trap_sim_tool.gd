extends "res://tools/draft_sim_tool.gd"
## Dec 5 (Part A): the trap sims. Run before and after the tuning pass (the same seeds; the card files decide which is which).
##   --what=cards --cards=R-14,B-19,...   each trap by itself, in drafted decks: every Classic Draft deck of the trap's own Paths as
##                                        drafted, and with --copies (3) of the trap in place of its weakest picks, against the same
##                                        three rivals on the same seeds. A Pathless trap is measured in a deck of each single Path
##                                        in turn. Also: how often the trap was set, and the win rate of the games it was set in.
##   --what=heavy                         trap-heavy decks against standard decks, in the main game: each Path's reference deck at
##                                        --level (14) against the four reference decks, as it is and with --traps (8) of its
##                                        cards swapped for its Path's traps and Pathless ones.
##   --what=draftheavy                    the same in drafted decks: each single-Path draft deck with --traps (6) traps.
## At most 30 cards per run (the house rule); one Godot, headless:
##   Godot --headless --path . -s res://tools/trap_sim.gd -- --what=cards --cards=R-14,R-15 --seeds=3 --games=4 --out=res://docs/design/sim/dec05/x.md

const SINGLE: Array[String] = ["beefcake", "gourmand", "necrocrat", "refusemancer"]


func run() -> bool:
	for raw: String in OS.get_cmdline_user_args():
		if raw.begins_with("--") and raw.contains("="):
			args[raw.substr(2, raw.find("=") - 2)] = raw.substr(raw.find("=") + 1)
	content = ContentLibrary.load_all()
	if args.has("skill"):  # the rivals' search depth (the draft's own is "boss": three times slower to simulate than "elite")
		(DraftRules.data()["rivals"] as Dictionary)["skill"] = str(args["skill"])
	var what: String = str(args.get("what", "cards"))
	var started: int = Time.get_ticks_msec()
	lines.append("# Trap sim: %s (%s)" % [what, str(args.get("tag", "now"))])
	lines.append("")
	match what:
		"heavy":
			_heavy()
		"draftheavy":
			_draft_heavy()
		_:
			_cards()
	lines.append("")
	lines.append("Simulated in %.0f s on %s." % [float(Time.get_ticks_msec() - started) / 1000.0, Time.get_datetime_string_from_system()])
	print("\n".join(lines))
	return _flush()


## Writes what has been measured so far (after every row: a batch stopped at its time limit keeps its finished rows).
func _flush() -> bool:
	var out: String = str(args.get("out", "res://docs/design/sim/dec05/%s.md" % str(args.get("what", "cards"))))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	var file: FileAccess = FileAccess.open(out, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string("\n".join(lines) + "\n")
	file.close()
	return true


## The single Paths a run covers (--paths=beefcake,gourmand; default all four).
func _singles() -> Array[String]:
	var wanted: Array[String] = []
	for word: String in str(args.get("paths", ",".join(SINGLE))).split(",", false):
		if SINGLE.has(word):
			wanted.append(word)
	return wanted


func _path_word(path: Affinity.Type) -> String:
	for word: Variant in PATHS.keys():
		if int(PATHS[word]) == int(path):
			return str(word)
	return ""


## Every trap card of the game, by id.
func _all_traps() -> Array[CardData]:
	var found: Array[CardData] = []
	for entry: Variant in content.cards.values():
		var card: CardData = entry as CardData
		if card != null and card.type == CardEnums.CardType.TRAP:
			found.append(card)
	found.sort_custom(func(a: CardData, b: CardData) -> bool: return a.id < b.id)
	return found


## The Path words a card's decks are drafted with for a seed: its own Path set, or each single Path in turn for a Pathless card.
func _word_for(card: CardData, seed_index: int) -> String:
	var own: Array[Affinity.Type] = card.paths()
	var words: PackedStringArray = []
	for path: Affinity.Type in own:
		var word: String = _path_word(path)
		if not word.is_empty():
			words.append(word)
	if words.is_empty():
		return SINGLE[seed_index % SINGLE.size()]
	return "+".join(words)


func _draft_for(word: String, seed_index: int) -> DraftState:
	args["challenge"] = "open"
	args["max_paths"] = "4" if word.count("+") >= 2 else "2"
	return _player_draft(word, 100 + seed_index * 17)


## `deck` with `swap` in place of its last non-Infrastructure cards that are not already one of them (a draft deck's weakest picks).
func _swapped(base: Deck, swap: Array[CardData], label: String) -> Deck:
	var cards: Array[CardData] = base.cards.duplicate()
	var next: int = 0
	var ids: Dictionary = {}
	for card: CardData in swap:
		ids[card.id] = true
	for index: int in range(cards.size() - 1, -1, -1):
		if next >= swap.size():
			break
		if not cards[index].is_infrastructure() and not ids.has(cards[index].id):
			cards[index] = swap[next]
			next += 1
	var deck: Deck = Deck.new()
	deck.deck_name = label
	deck.cards = cards
	return deck


func _cards() -> void:
	var copies: int = int(args.get("copies", 3))
	var wanted: PackedStringArray = str(args.get("cards", "")).split(",", false)
	if wanted.size() > 30:
		lines.append("More than 30 cards in one run: split it.")
		return
	lines.append("Each trap by itself in drafted decks (Classic Draft, level %d): the deck as drafted, and with %d copies of the trap in place of its weakest picks; the same three rivals, the same seeds. %d seeds, %d games per rival and seed." % [_level(), copies, _seeds(), _games()])
	lines.append("")
	lines.append("| Card | Cost | Without | With %d | Change | Games each | Set per game | Win rate when set |" % copies)
	lines.append("|---|---:|---:|---:|---:|---:|---:|---:|")
	var baselines: Dictionary = {}  # "word|seed" -> {"state": DraftState, "wins": int, "games": int}
	var total: Array[int] = [0, 0, 0, 0]
	for id: String in wanted:
		var card: CardData = content.card(id)
		if card == null:
			lines.append("| %s | no such card |" % id)
			continue
		var without: Array[int] = [0, 0]
		var with_card: Array[int] = [0, 0]
		var set_games: int = 0
		var set_wins: int = 0
		var plays: int = 0
		for seed_index: int in range(int(args.get("seed_from", 0)), int(args.get("seed_from", 0)) + _seeds()):
			var word: String = _word_for(card, seed_index)
			var key: String = "%s|%d" % [word, seed_index]
			if not baselines.has(key):
				var state: DraftState = _draft_for(word, seed_index)
				var plain: PlayerSpec = _spec(state, state.equipment, state.items)
				var wins: int = 0
				var games: int = 0
				for i: int in range(state.rivals.size()):
					var a: BalanceSim.Result = BalanceSim.run(content, plain, _encounter(state.rivals[i], i), _games(), 5000 + seed_index * 31 + i)
					wins += a.wins
					games += a.games
				baselines[key] = {"state": state, "wins": wins, "games": games}
			var base: Dictionary = baselines[key] as Dictionary
			var drafted: DraftState = base["state"] as DraftState
			without[0] += int(base["wins"])
			without[1] += int(base["games"])
			var swapped: PlayerSpec = _spec(drafted, drafted.equipment, drafted.items)
			var extra: Array[CardData] = []
			for _copy: int in range(copies):
				extra.append(card)
			swapped.deck = _swapped(swapped.deck, extra, "with %s" % card.display_name)
			for i: int in range(drafted.rivals.size()):
				var b: BalanceSim.Result = BalanceSim.run(content, swapped, _encounter(drafted.rivals[i], i), _games(), 5000 + seed_index * 31 + i)
				with_card[0] += b.wins
				with_card[1] += b.games
				var row: Dictionary = b.cards.get(id, {}) as Dictionary
				set_games += int(row.get("games", 0))
				set_wins += int(row.get("wins", 0))
				plays += int(row.get("plays", 0))
			print("trap %s seed %d (%s): %d/%d without, %d/%d with so far" % [id, seed_index, word, without[0], without[1], with_card[0], with_card[1]])
		lines.append("| %s (`%s`) | %d | %d%% | %d%% | %+d | %d | %.2f | %s |" % [card.display_name, id, card.energy_value(), _pct(without[0], without[1]), _pct(with_card[0], with_card[1]), _pct(with_card[0], with_card[1]) - _pct(without[0], without[1]), with_card[1], float(plays) / float(maxi(1, with_card[1])), ("%d%% (%d)" % [_pct(set_wins, set_games), set_games]) if set_games > 0 else "never set"])
		total[0] += without[0]
		total[1] += without[1]
		total[2] += with_card[0]
		total[3] += with_card[1]
		lines.append("ROW card %s without=%d/%d with=%d/%d set=%d setgames=%d setwins=%d" % [id, without[0], without[1], with_card[0], with_card[1], plays, set_games, set_wins])
		_flush()
	lines.append("| **All** | | **%d%%** | **%d%%** | **%+d** | %d | | |" % [_pct(total[0], total[1]), _pct(total[2], total[3]), _pct(total[2], total[3]) - _pct(total[0], total[1]), total[3]])
	lines.append("")
	lines.append("TOTALS without=%d/%d with=%d/%d" % [total[0], total[1], total[2], total[3]])


## The traps a deck of `path` would run when it goes heavy on them: its own Path's traps (two copies of each), then the Pathless
## ones, `count` cards in all.
func _trap_package(path: Affinity.Type, count: int) -> Array[CardData]:
	var own: Array[CardData] = []
	var pathless: Array[CardData] = []
	for card: CardData in _all_traps():
		var paths: Array[Affinity.Type] = card.paths()
		if paths.size() == 1 and int(paths[0]) == int(path) and int(card.rarity) <= int(CardEnums.Rarity.UNCOMMON):
			own.append(card)
		elif paths.is_empty() and int(card.rarity) <= int(CardEnums.Rarity.UNCOMMON):
			pathless.append(card)
	var package: Array[CardData] = []
	for copy: int in range(2):
		for card: CardData in own:
			if package.size() < count:
				package.append(card)
	for card: CardData in pathless:
		if package.size() < count:
			package.append(card)
	return package


func _heavy() -> void:
	var level: int = int(args.get("level", 14))
	var count: int = int(args.get("traps", 8))
	var games: int = int(args.get("games", 10))
	lines.append("Trap-heavy decks against standard decks (the main game's reference decks at level %d, both sides played by the AI): each Path's deck as it is, and with %d of its cards swapped for traps (its spells, Tools and Wonders first; the traps are its own Path's commons and uncommons, twice where needed, then Pathless ones), against the four standard decks. %d games per pairing." % [level, count, games])
	lines.append("")
	lines.append("| Deck | Its traps | Standard deck | Trap-heavy deck | Change | Games each | Traps set per game |")
	lines.append("|---|---|---:|---:|---:|---:|---:|")
	var total: Array[int] = [0, 0, 0, 0]
	for word: String in _singles():
		var path: Affinity.Type = PATHS[word] as Affinity.Type
		var plain: Deck = ProgressionModel.reference_deck(content, path, level)
		var package: Array[CardData] = _trap_package(path, count)
		var cards: Array[CardData] = plain.cards.duplicate()
		var next: int = 0
		# a trap deck gives up its spells, Tools and Wonders for traps first, and only then units (the dearest first)
		for want_unit: bool in [false, true]:
			for index: int in range(cards.size() - 1, -1, -1):
				if next >= package.size():
					break
				if not cards[index].is_infrastructure() and cards[index].type != CardEnums.CardType.TRAP and cards[index].is_unit() == want_unit:
					cards[index] = package[next]
					next += 1
		var heavy: Deck = Deck.new()
		heavy.deck_name = "%s traps" % word.capitalize()
		heavy.cards = cards
		var names: Dictionary = {}
		for card: CardData in package:
			names[card.display_name] = int(names.get(card.display_name, 0)) + 1
		var listed: PackedStringArray = []
		for name: Variant in names.keys():
			listed.append("%s x%d" % [name, int(names[name])])
		var a: Array[int] = [0, 0]
		var b: Array[int] = [0, 0]
		var plays: int = 0
		for other_word: String in SINGLE:
			var other: Deck = ProgressionModel.reference_deck(content, PATHS[other_word] as Affinity.Type, level)
			var base: BalanceSim.Result = BalanceSim.run_matchup(content, plain, other, games, 3000, level)
			var trapped: BalanceSim.Result = BalanceSim.run_matchup(content, heavy, other, games, 3000, level)
			a[0] += base.wins
			a[1] += base.games
			b[0] += trapped.wins
			b[1] += trapped.games
			for card: CardData in package:
				plays += int((trapped.cards.get(card.id, {}) as Dictionary).get("plays", 0)) if names.has(card.display_name) else 0
				names.erase(card.display_name)
			for card: CardData in package:
				names[card.display_name] = 1
			print("heavy %s vs %s: %d/%d standard, %d/%d trap-heavy" % [word, other_word, base.wins, base.games, trapped.wins, trapped.games])
		lines.append("| %s | %s | %d%% | %d%% | %+d | %d | %.1f |" % [word.capitalize(), ", ".join(listed), _pct(a[0], a[1]), _pct(b[0], b[1]), _pct(b[0], b[1]) - _pct(a[0], a[1]), b[1], float(plays) / float(maxi(1, b[1]))])
		lines.append("ROW heavy %s without=%d/%d with=%d/%d set=%d" % [word, a[0], a[1], b[0], b[1], plays])
		_flush()
		for i: int in range(2):
			total[i] += a[i]
			total[i + 2] += b[i]
	lines.append("| **All** | | **%d%%** | **%d%%** | **%+d** | %d | |" % [_pct(total[0], total[1]), _pct(total[2], total[3]), _pct(total[2], total[3]) - _pct(total[0], total[1]), total[3]])
	lines.append("")
	lines.append("TOTALS without=%d/%d with=%d/%d" % [total[0], total[1], total[2], total[3]])


func _draft_heavy() -> void:
	var count: int = int(args.get("traps", 6))
	lines.append("Trap-heavy drafted decks (Classic Draft, level %d): each single-Path draft deck as drafted, and with its %d weakest picks swapped for traps, against the same three rivals. %d seeds, %d games per rival and seed." % [_level(), count, _seeds(), _games()])
	lines.append("")
	lines.append("| Path | As drafted | With %d traps | Change | Games each |" % count)
	lines.append("|---|---:|---:|---:|---:|")
	var total: Array[int] = [0, 0, 0, 0]
	for word: String in _singles():
		var a: Array[int] = [0, 0]
		var b: Array[int] = [0, 0]
		for seed_index: int in range(_seeds()):
			var state: DraftState = _draft_for(word, seed_index)
			var plain: PlayerSpec = _spec(state, state.equipment, state.items)
			var swapped: PlayerSpec = _spec(state, state.equipment, state.items)
			swapped.deck = _swapped(swapped.deck, _trap_package(PATHS[word] as Affinity.Type, count), "%s traps" % word)
			for i: int in range(state.rivals.size()):
				var base: BalanceSim.Result = BalanceSim.run(content, plain, _encounter(state.rivals[i], i), _games(), 5000 + seed_index * 31 + i)
				var trapped: BalanceSim.Result = BalanceSim.run(content, swapped, _encounter(state.rivals[i], i), _games(), 5000 + seed_index * 31 + i)
				a[0] += base.wins
				a[1] += base.games
				b[0] += trapped.wins
				b[1] += trapped.games
			print("draftheavy %s seed %d: %d/%d as drafted, %d/%d with traps" % [word, seed_index, a[0], a[1], b[0], b[1]])
		lines.append("| %s | %d%% | %d%% | %+d | %d |" % [word.capitalize(), _pct(a[0], a[1]), _pct(b[0], b[1]), _pct(b[0], b[1]) - _pct(a[0], a[1]), b[1]])
		lines.append("ROW draftheavy %s without=%d/%d with=%d/%d" % [word, a[0], a[1], b[0], b[1]])
		_flush()
		for i: int in range(2):
			total[i] += a[i]
			total[i + 2] += b[i]
	lines.append("| **All** | **%d%%** | **%d%%** | **%+d** | %d |" % [_pct(total[0], total[1]), _pct(total[2], total[3]), _pct(total[2], total[3]) - _pct(total[0], total[1]), total[3]])
	lines.append("")
	lines.append("TOTALS without=%d/%d with=%d/%d" % [total[0], total[1], total[2], total[3]])
