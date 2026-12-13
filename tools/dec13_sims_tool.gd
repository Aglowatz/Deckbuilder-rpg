extends RefCounted
## Dec 13 (Part B, balance): one of the Warden's four Path trials against the decks a player who has the vault open brings. In a trial
## only cards of its Path may be played, so what matters is how much of the hero's deck is of that Path:
##   on        a two-Path deck that has the trial's Path (half of it can be played)
##   third     a deck of two other Paths with a third of it in the trial's Path (15 of 46 cards)
##   quarter   the same with a quarter (12 of 46)
##   rebuilt   a deck rebuilt for the trial: all of it in the trial's Path (the reference deck)
## Every deck is cut from the level's reference decks (`ProgressionModel.reference_deck`: the cards a player owns by then), with
## each Path's own share of Infrastructure (the trial Path's cards in a mixed deck are its cheap units first), and wears the level's gear and items. Heroes are level 24 (`town:vault`), or --level=.
##   --trial=beefcake|gourmand|refusemancer|necrocrat   --decks=on,third,quarter,rebuilt   --games=20   --seed=13000
##   --hp=N  --stages=T-03,T-03,...  --setup=N  --deck=BAS-B:12,B-01:2   try other numbers for the Warden (the game's own are
##       `VaultTrials.TRIALS`)   --hands=off   the Warden is dealt a plain hand, not a postgame boss's full one
##   --note="..."   a word for the row   --out=res://docs/design/sim/dec13/trials.md
## One row per deck is appended to --out as it is measured. Measures only: it changes nothing in the game.

const DECK_SIZE: int = 46
const OTHERS: Dictionary = {
	Affinity.Type.BEEFCAKE: [Affinity.Type.GOURMAND, Affinity.Type.NECROCRAT],
	Affinity.Type.GOURMAND: [Affinity.Type.REFUSEMANCER, Affinity.Type.BEEFCAKE],
	Affinity.Type.REFUSEMANCER: [Affinity.Type.NECROCRAT, Affinity.Type.GOURMAND],
	Affinity.Type.NECROCRAT: [Affinity.Type.BEEFCAKE, Affinity.Type.REFUSEMANCER],
}

var args: Dictionary = {}
var content: ContentSet
var _out_path: String = ""
var _trial: Affinity.Type = Affinity.Type.NEUTRAL


func run() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--"):
			var parts: PackedStringArray = arg.substr(2).split("=", true, 1)
			args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	content = ContentLibrary.load_all()
	var trial: Affinity.Type = Affinity.Type.NEUTRAL
	for path: Affinity.Type in VaultTrials.PATHS:
		if VaultTrials.key_of(path) == str(args.get("trial", "beefcake")):
			trial = path
	if trial == Affinity.Type.NEUTRAL:
		printerr("no trial %s" % str(args.get("trial", "")))
		return false
	_trial = trial
	_out_path = str(args.get("out", "res://docs/design/sim/dec13/trials.md"))
	var games: int = int(args.get("games", 20))
	var base_seed: int = int(args.get("seed", 13000))
	var level: int = int(args.get("level", ProgressionModel.level_for("town:vault")))
	var override: Dictionary = {}
	if args.has("hp"):
		override["hp"] = int(args["hp"])
	if args.has("stages"):
		override["stages"] = Array(str(args["stages"]).split(","))
	if args.has("deck"):
		# "BAS-B:12,B-01:2,..."
		var recipe: Dictionary = {}
		for pair: String in str(args["deck"]).split(","):
			recipe[pair.get_slice(":", 0)] = int(pair.get_slice(":", 1))
		override["deck"] = recipe
	if not override.is_empty():
		VaultTrials.tuning_override[trial] = override
	if args.has("floor"):
		GameState.trial_hand_infrastructure = int(str(args["floor"]).get_slice(",", 0))
		GameState.trial_hand_plays = int(str(args["floor"]).get_slice(",", 1))
	if args.has("setup"):
		BossTempo._registered[VaultTrials.rules_key(trial)] = int(args["setup"])
	BalanceSim.full_opponent_hands = str(args.get("hands", "on")) != "off"
	var spec: EncounterSpec = EncounterCatalog.vault_trial(trial)
	spec.expected_level = level
	var other: Array = OTHERS[trial] as Array
	for deck_name: String in str(args.get("decks", "on,third,quarter")).split(","):
		var started: int = Time.get_ticks_msec()
		var deck: Deck = _deck(deck_name, trial, other[0] as Affinity.Type, other[1] as Affinity.Type, level)
		if deck == null:
			continue
		var hero: PlayerSpec = PlayerSpec.make(deck, level, deck.deck_name)
		hero.equipment_ids = ProgressionModel.equipment_for(level)
		hero.items = ProgressionModel.items_for(level)
		var result: BalanceSim.Result = BalanceSim.Result.new()
		var turns_won: int = 0
		for index: int in range(games):
			var before_wins: int = result.wins
			var game: GameState = BalanceSim.play_game(content, hero, spec, base_seed + index * 7, index % 2, 0, hero.items.duplicate(), result)
			if result.wins > before_wins:
				turns_won += game.turn
		_row(trial, deck, level, result, turns_won, started)
	return true


func _deck(deck_name: String, trial: Affinity.Type, first: Affinity.Type, second: Affinity.Type, level: int) -> Deck:
	match deck_name:
		"on":
			return _mix("%s + %s (on-Path)" % [Affinity.display_name(trial), Affinity.display_name(first)], [[trial, 23], [first, 23]], level)
		"third":
			return _mix("%s + %s, a third %s" % [Affinity.display_name(first), Affinity.display_name(second), Affinity.display_name(trial)], [[first, 16], [second, 15], [trial, 15]], level)
		"quarter":
			return _mix("%s + %s, a quarter %s" % [Affinity.display_name(first), Affinity.display_name(second), Affinity.display_name(trial)], [[first, 17], [second, 17], [trial, 12]], level)
		"rebuilt":
			return _mix("%s only (rebuilt for the trial)" % Affinity.display_name(trial), [[trial, DECK_SIZE]], level)
	printerr("no deck %s" % deck_name)
	return null


## `parts`: [[Path, cards]...]. Each Path gives that many cards of its reference deck: its Infrastructure in the deck's own
## share, then its best other cards (the upgrades are at the end of a reference deck; the first starter cards are the weakest).
func _mix(deck_name: String, parts: Array, level: int) -> Deck:
	var deck: Deck = Deck.new()
	deck.deck_name = deck_name
	for part: Variant in parts:
		var path: Affinity.Type = (part as Array)[0] as Affinity.Type
		var want: int = int((part as Array)[1])
		var source: Deck = ProgressionModel.reference_deck(content, path, level)
		var infrastructure: Array[CardData] = []
		var others: Array[CardData] = []
		for card: CardData in source.cards:
			if card.is_infrastructure():
				infrastructure.append(card)
			else:
				others.append(card)
		var want_infrastructure: int = mini(infrastructure.size(), roundi(float(want) * float(infrastructure.size()) / float(maxi(1, source.cards.size()))))
		for index: int in range(want_infrastructure):
			deck.cards.append(infrastructure[index])
		var want_others: int = mini(others.size(), want - want_infrastructure)
		if want < DECK_SIZE and path == _trial:
			# the cards of the trial's Path in a deck that has only some: what a player would pick knowing little energy comes -
			# units first, the cheap ones (cost 2 to 4) before the costly ones
			others.sort_custom(func(a: CardData, b: CardData) -> bool:
				var a_key: int = (0 if a.is_on_path(path) else 1000) + (0 if a.is_unit() else 100) + absi(a.energy_value() - 3) * 10
				var b_key: int = (0 if b.is_on_path(path) else 1000) + (0 if b.is_unit() else 100) + absi(b.energy_value() - 3) * 10
				return a_key > b_key if a_key != b_key else a.id > b.id)
		for index: int in range(others.size() - want_others, others.size()):
			deck.cards.append(others[index])
	return deck


func _playable(deck: Deck, trial: Affinity.Type) -> Vector2i:
	var all: int = 0
	var infrastructure: int = 0
	for card: CardData in deck.cards:
		if card.is_on_path(trial):
			all += 1
			if card.is_infrastructure():
				infrastructure += 1
	return Vector2i(all, infrastructure)


func _row(trial: Affinity.Type, deck: Deck, level: int, result: BalanceSim.Result, turns_won: int, started: int) -> void:
	var existing: String = FileAccess.get_file_as_string(_out_path) if FileAccess.file_exists(_out_path) else ""
	if existing.is_empty():
		existing = "| Trial | Warden | Guardians | Setup | Hero's deck | Playable (Infrastructure) | Heroes | Games | Won | Hero HP left on a win | Warden HP left on a loss | Turns of a win | Note | Took |\n|---|---:|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---|---:|\n"
	var playable: Vector2i = _playable(deck, trial)
	var losses: int = result.games - result.wins - result.draws
	var row: String = "| %s | %d HP | %s | %d | %s | %d of %d (%d) | L%d | %d | **%d%%** | %s | %s | %s | %s | %d s |" % [
		VaultTrials.trial_name(trial), VaultTrials.hp(trial), " ".join(VaultTrials.stage_ids(trial)), EncounterModifiers.setup_turns(VaultTrials.rules_key(trial)), deck.deck_name,
		playable.x, deck.cards.size(), playable.y, level, result.games, roundi(100.0 * float(result.wins) / float(maxi(1, result.games))),
		"%.1f" % (float(result.hp_left_on_win) / float(result.wins)) if result.wins > 0 else "-",
		"%.1f" % (float(result.enemy_hp_left_on_loss) / float(losses)) if losses > 0 else "-",
		"%.1f" % (float(turns_won) / float(result.wins)) if result.wins > 0 else "-",
		str(args.get("note", "")) + (" (%d illegal)" % result.illegal_actions if result.illegal_actions > 0 else ""), int((Time.get_ticks_msec() - started) / 1000.0)]
	print(row)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out_path.get_base_dir()))
	var file: FileAccess = FileAccess.open(_out_path, FileAccess.WRITE)
	if file == null:
		printerr("cannot write %s" % _out_path)
		return
	file.store_string(existing + row + "\n")
	file.close()
