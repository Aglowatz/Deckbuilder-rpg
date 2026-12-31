extends RefCounted
## Dec 31 (Part E, the first hour): the first duel (the Scavenger's Den) played by three kinds of new player, each Path's starter,
## the teaching hand and the cave's rules as in the game. Measures only.
##   --part=tutorial [--recipe=current|<name>] [--games=25] [--tag=before|after]
## Pilots:
##   newbie  follows the tips (plays an Infrastructure and what it can pay for every turn, attacks, blocks) but a little badly:
##           the search of a Normal foe with more than twice its mistakes, it forgets to attack one turn in four, and it leaves
##           an attack unblocked half the time
##   timid   plays its cards, never attacks, blocks the first attack only (the critic's by-hand loss on turn 5)
##   idle    plays its cards, never attacks, never blocks
##   nothing passes every turn: no card, no attack, no block (the slowest a living player can be)
##   clumsy  the newbie on a bad day: forgets to attack every second turn, leaves four attacks in five unblocked, picks a
##           second-best play six times in ten
## --turns=N stops a game after round N (a quick look at "can it be lost before turn 8": unfinished games are survivors).
## Rows go to docs/design/sim/dec31/tutorial.md and to the log.

const PATHS: Array[Affinity.Type] = [Affinity.Type.BEEFCAKE, Affinity.Type.GOURMAND, Affinity.Type.NECROCRAT, Affinity.Type.REFUSEMANCER]
## Enemy decks to compare: the first is the game's own (`TrialOfTheHollow.enemy_recipe`).
const RECIPES: Dictionary = {
	"before": {"BAS-G": 19, "C-01": 3, "C-04": 3},
	"a_two_fodder": {"BAS-G": 20, "C-01": 2, "C-04": 3},
	"b_one_fodder": {"BAS-G": 21, "C-01": 1, "C-04": 3},
	"c_two_two": {"BAS-G": 21, "C-01": 2, "C-04": 2},
	"d_pigeons": {"BAS-G": 21, "C-04": 4},
	"e_one_two": {"BAS-G": 22, "C-01": 1, "C-04": 2},
}
const TURN_LIMIT: int = 60
const MAX_STEPS: int = 4000

var args: Dictionary = {}
var content: ContentSet
var out_path: String = "res://docs/design/sim/dec31/tutorial.md"


func run() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--"):
			var parts: PackedStringArray = arg.substr(2).split("=", true, 1)
			args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	content = ContentLibrary.load_all()
	match str(args.get("part", "tutorial")):
		"tutorial":
			return _tutorial()
	printerr("unknown part")
	return false


func _newbie(clumsy: bool = false) -> AIPlayer:
	var personality: AIPersonality = AIPersonality.balanced().duplicate_personality()
	personality.skill = 0
	personality.mistake_rate = 0.6 if clumsy else 0.35
	personality.careless_blocks = 0.8 if clumsy else 0.5
	personality.path_profile = "none"
	var ai: AIPlayer = AIPlayer.new(personality)
	ai.deterministic = true
	return ai


## One game. Returns {won, turn (the round it ended in), hp (the hero's at the end), enemy_hp}.
func _play(pilot: String, path: Affinity.Type, recipe: Dictionary, seed_value: int) -> Dictionary:
	var deck: Deck = CampaignStart.starter_deck(content, path)
	var profile: PlayerProfile = PlayerProfile.new()
	profile.apply_level(ProgressionTable.row(1))
	var setup: PlayerSetup = PlayerSetup.create(deck, profile, [] as Array[ModifierSource], "New player")
	var spec: EncounterSpec = EncounterCatalog.tutorial()[0]
	spec.enemy_recipe = recipe
	var enemy: PlayerSetup = spec.build_enemy(content, deck)
	var options: GameOptions = GameOptions.new()
	options.rng_seed = seed_value
	options.first_player = 0
	options.turn_limit = TURN_LIMIT
	options.record_events = false
	var last_round: int = int(args.get("turns", 0))
	FirstDuel.apply(options, deck)
	FirstDuel.apply_flood_guard(options)
	var game: GameState = GameState.new(options)
	game.add_player(setup)
	game.add_player(enemy)
	game.start()
	var hero: AIPlayer = _newbie(pilot == "clumsy")
	var foe: AIPlayer = AIPlayer.for_foe(ZoneDecks.personality(content, spec.enemy_ai_name), EncounterSpec.skill_for(spec.kind), spec.enemy_name)
	foe.deterministic = true
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value * 31 + 7
	var skip_attack_turn: int = -1
	var blocks_made: int = 0
	var steps: int = 0
	var rolled_turn: int = -1
	while not game.is_over() and steps < MAX_STEPS:
		if last_round > 0 and GameState.turn_number_of(game.turn) > last_round:
			break
		steps += 1
		var who: int = game.awaiting_player()
		var action: GameAction = GameAction.pass_phase(0) if who == 0 and pilot == "nothing" else (hero if who == 0 else foe).choose_action(game)
		if who == 0:
			match pilot:
				"newbie", "clumsy":
					if action.type == GameAction.Type.DECLARE_ATTACKERS:
						if rolled_turn != game.turn:
							rolled_turn = game.turn
							if rng.randf() < (0.5 if pilot == "clumsy" else 0.25):
								skip_attack_turn = game.turn
						if skip_attack_turn == game.turn:
							action = GameAction.pass_phase(0)
				"timid":
					if action.type == GameAction.Type.DECLARE_ATTACKERS:
						action = GameAction.pass_phase(0)
					elif action.type == GameAction.Type.DECLARE_BLOCKERS:
						if blocks_made >= 1:
							action = GameAction.pass_phase(0)
						else:
							blocks_made += 1
				"idle":
					if action.type == GameAction.Type.DECLARE_ATTACKERS or action.type == GameAction.Type.DECLARE_BLOCKERS:
						action = GameAction.pass_phase(0)
		if not game.apply_action(action):
			if not game.apply_action(GameAction.pass_phase(who)):
				break
	return {"won": game.winner == 0, "over": game.is_over(), "turn": GameState.turn_number_of(game.turn), "hp": game.players[0].hp, "enemy_hp": game.players[1].hp}


func _tutorial() -> bool:
	var games: int = int(args.get("games", 25))
	var wanted: String = str(args.get("recipe", "before"))
	var recipe: Dictionary = RECIPES.get(wanted, {}) as Dictionary
	if wanted == "current":
		recipe = TrialOfTheHollow.enemy_recipe("Cave Scavenger")
	if recipe.is_empty():
		printerr("unknown recipe %s" % wanted)
		return false
	var tag: String = str(args.get("tag", wanted))
	var lines: PackedStringArray = []
	for pilot: String in str(args.get("pilots", "newbie,timid,idle")).split(","):
		var wins: int = 0
		var total: int = 0
		var earliest_loss: int = 999
		var losses_before_8: int = 0
		var win_turns: int = 0
		var loss_turns: int = 0
		var losses: int = 0
		var unfinished: int = 0
		var per_path: PackedStringArray = []
		for path: Affinity.Type in PATHS:
			var path_wins: int = 0
			for index: int in games:
				var result: Dictionary = _play(pilot, path, recipe, 5000 + int(path) * 1000 + index)
				total += 1
				if not bool(result["over"]):
					unfinished += 1
				elif bool(result["won"]):
					wins += 1
					path_wins += 1
					win_turns += int(result["turn"])
				else:
					losses += 1
					loss_turns += int(result["turn"])
					earliest_loss = mini(earliest_loss, int(result["turn"]))
					if int(result["turn"]) < 8:
						losses_before_8 += 1
			per_path.append("%s %d/%d" % [Affinity.display_name(path).substr(0, 4), path_wins, games])
		var line: String = "| %s | %s | %s | %d | %.0f %% | %s | %s | %d | %s | %s |" % [tag, _recipe_text(recipe), pilot, total, 100.0 * float(wins) / float(maxi(1, total)),
			("%.1f" % (float(win_turns) / float(wins))) if wins > 0 else "-", ("%.1f" % (float(loss_turns) / float(losses))) if losses > 0 else "-", losses_before_8,
			str(earliest_loss) if losses > 0 else "-", ", ".join(per_path) + (" (%d unfinished)" % unfinished if unfinished > 0 else "")]
		print(line)
		lines.append(line)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_path.get_base_dir()))
	var header: String = "| Run | Enemy deck | Pilot | Games | Wins | Avg turn of a win | Avg turn of a loss | Losses before turn 8 | Earliest loss (turn) | Wins by Path |\n|---|---|---|---:|---:|---:|---:|---:|---:|---|\n"
	var existing: String = FileAccess.get_file_as_string(out_path) if FileAccess.file_exists(out_path) else ""
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	file.store_string((existing if not existing.is_empty() else "# Dec 31: the first duel played by new players\n\nPilots: newbie (follows the tips, a little badly), timid (never attacks, blocks once), idle (never attacks, never blocks). Each row: every Path's starter, the teaching hand, the hero first.\n\n" + header) + "\n".join(lines) + "\n")
	file.close()
	return true


func _recipe_text(recipe: Dictionary) -> String:
	var parts: PackedStringArray = []
	for id: Variant in recipe.keys():
		if not str(id).begins_with("BAS"):
			var card: CardData = content.card(str(id))
			parts.append("%d %s" % [int(recipe[id]), card.display_name if card != null else str(id)])
		else:
			parts.append("%d basics" % int(recipe[id]))
	return ", ".join(parts)
