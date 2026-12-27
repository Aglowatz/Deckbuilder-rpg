extends "res://tools/dec17_sims_tool.gd"
## Dec 27 (Part B): Permission to Die - Denied (N-25) and the other Reinstate effects.
##   --part=hunt [--games=12] [--seed=N] [--deck=traps|returns]   AI against AI with the returning cards stacked in a Necrocrat deck;
##       every time a unit that was just Reinstated dies again inside the same action, the events of that action are printed.
##   --part=necro --tag=before|after [--games=10] [--level=12]    Necrocrat decks holding the trap against the four plain decks.
## Run by tools/dec27_sims.gd through `bash tools/run_dec27_sims.sh <batch name> <arguments>`. Measures only.

const TRAP: String = "N-25"
const HUNT_DECKS: Dictionary = {
	"traps": ["necro_zombies", {"N-25": 8}],
	"control": ["necro_control", {"N-25": 8}],
	"returns": ["necrocrat_refusemancer", {"N-25": 4, "GRN-06": 3, "NBR-05": 3}],
	"gour": ["gourmand_necrocrat", {"N-25": 6}],
	"beef": ["necrocrat_beefcake", {"N-25": 6}],
}
const FOES: Array[String] = ["beefcake_bruisers", "necro_zombies", "refuse_rats", "gourmand_control", "beefcake_rush", "refuse_garbage", "gourmand_golems", "necro_control"]


func run() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--part="):
			var part: String = arg.substr(7)
			if part == "hunt" or part == "necro":
				for each: String in OS.get_cmdline_user_args():
					if each.begins_with("--"):
						var parts: PackedStringArray = each.substr(2).split("=", true, 1)
						args[parts[0]] = parts[1] if parts.size() > 1 else "true"
				content = ContentLibrary.load_all()
				out_path = str(args.get("out", "res://docs/design/sim/dec27/%s.md" % part))
				return _reinstate_hunt() if part == "hunt" else _necro()
	return super.run()


# ---- The hunt --------------------------------------------------------------------------------------------------------------------


func _reinstate_hunt() -> bool:
	var games: int = int(args.get("games", 12))
	var seed_value: int = int(args.get("seed", 500))
	var spec: Array = HUNT_DECKS[str(args.get("deck", "traps"))] as Array
	var mine: Deck = _deck("hunt", EnemyDecks.with_cards(EnemyDecks.recipe(str(spec[0])), spec[1] as Dictionary))
	var started: int = Time.get_ticks_msec()
	var total: int = 0
	var returns: int = 0
	var again: int = 0
	var springs: int = 0
	var wasted: int = 0
	var wasted_why: Dictionary = {}
	var same_action: int = 0
	var shown: int = 0
	for key: String in FOES:
		var foe: Deck = _deck(key, EnemyDecks.recipe(key))
		for index: int in range(games):
			if (Time.get_ticks_msec() - started) / 1000 > int(args.get("limit", 900)):
				break
			var options: GameOptions = GameOptions.new()
			options.rng_seed = seed_value + index * 17 + key.hash() % 1000
			options.first_player = index % 2
			options.turn_limit = 40
			options.record_events = true
			var game: GameState = GameState.new(options)
			game.add_player(PlayerSetup.create(mine, null, [] as Array[ModifierSource], "hunt"))
			game.add_player(PlayerSetup.create(foe, null, [] as Array[ModifierSource], key))
			game.start()
			var ais: Array[AIPlayer] = [AIPlayer.new(AIPersonality.balanced()), AIPlayer.new(AIPersonality.balanced())]
			var steps: int = 0
			var back: Dictionary = {}
			total += 1
			while not game.is_over() and steps < 3000:
				steps += 1
				var from: int = game.events.size()
				var who: int = game.awaiting_player()
				var action: GameAction = ais[who].choose_action(game)
				var text: String = _action_text(game, action)
				if not game.apply_action(action):
					if not game.apply_action(GameAction.pass_phase(who)):
						break
				# what came back, and whether it died again before the turn was over
				for i: int in range(from, game.events.size()):
					var event: GameEvent = game.events[i]
					if event.type == GameEvent.Type.TRAP_TRIGGERED:
						var sprung: CardInstance = game.find_card(event.card)
						if sprung != null and sprung.data.id == TRAP:
							springs += 1
							var next: GameEvent = game.events[i + 1] if i + 1 < game.events.size() else null
							if next == null or next.type != GameEvent.Type.UNIT_REINSTATED:
								wasted += 1
								var dead: CardInstance = game.find_card(event.other)
								var why: String = "a token" if dead != null and dead.is_token() else ("already back" if dead != null and game.players[0].field.has(dead) else "other")
								wasted_why[why] = int(wasted_why.get(why, 0)) + 1
								if why == "other" and shown < int(args.get("show", 6)):
									shown += 1
									print("HUNT: the trap sprang and nothing came back. game %d against %s, turn %d, action: %s" % [index, key, game.turn, text])
									for j: int in range(maxi(from, i - 10), mini(game.events.size(), i + 4)):
										print("HUNT:    %s%s" % [">> " if j == i else "", _event_text(game, game.events[j])])
					if event.type == GameEvent.Type.UNIT_REINSTATED:
						back[event.card] = [i, game.turn, from]
						returns += 1
					elif event.type == GameEvent.Type.UNIT_DIED and back.has(event.card):
						var came: Array = back[event.card] as Array
						back.erase(event.card)
						if int(came[1]) != game.turn:
							continue
						again += 1
						if int(came[2]) == from:
							same_action += 1
						if shown < int(args.get("show", 6)):
							shown += 1
							print("HUNT: died again in the same turn (%s). %s, game %d against %s, turn %d, action: %s" % ["the same action" if int(came[2]) == from else "a later action",
								str(args.get("deck", "traps")), index, key, game.turn, text])
							for j: int in range(maxi(0, int(came[0]) - 12), mini(game.events.size(), i + 3)):
								print("HUNT:    %s%s" % [">> " if j == int(came[0]) or j == i else "", _event_text(game, game.events[j])])
	print("HUNT: %d games, %d units Reinstated, %d of them died again in the same turn (%d inside the same action); the trap sprang %d times, %d for nothing %s; %d s" % [total, returns, again, same_action, springs, wasted, str(wasted_why), (Time.get_ticks_msec() - started) / 1000])
	return true


func _action_text(game: GameState, action: GameAction) -> String:
	var card: CardInstance = game.find_card(action.card_uid) if action.card_uid > 0 else null
	return "%s %s" % [GameAction.Type.keys()[action.type], "%s (%s)" % [card.data.display_name, card.data.id] if card != null else ""]


func _event_text(game: GameState, event: GameEvent) -> String:
	var card: CardInstance = game.find_card(event.card) if event.card > 0 else null
	var other: CardInstance = game.find_card(event.other) if event.other > 0 else null
	return "%s p%d card %s #%d other %s #%d amount %d value %d %s" % [GameEvent.Type.keys()[event.type], event.player,
		card.data.display_name if card != null else "-", event.card, other.data.display_name if other != null else "-", event.other, event.amount, event.value, event.detail]


# ---- Necrocrat decks with the trap -------------------------------------------------------------------------------------------------


func _necro() -> bool:
	var tag: String = str(args.get("tag", "before"))
	var games: int = int(args.get("games", 10))
	var level: int = int(args.get("level", 12))
	var header: String = "| Deck | Run | Level | Games | Wins | By foe | Trap set | Games with it | Won of those | Took |\n|---|---|---:|---:|---:|---|---:|---:|---:|---:|\n"
	for row: Array in [
		["Necrocrat zombies + Permission to Die - Denied x3", "necro_zombies", {"N-25": 3}],
		["Necrocrat control + Permission to Die - Denied x3", "necro_control", {"N-25": 3}],
		["Necrocrat / Refusemancer + the trap x3 and Recycled Remains x2", "necrocrat_refusemancer", {"N-25": 3, "GRN-06": 2}],
	]:
		var started: int = Time.get_ticks_msec()
		var deck: Deck = _deck(str(row[0]), EnemyDecks.with_cards(EnemyDecks.recipe(str(row[1])), row[2] as Dictionary))
		var result: Array = _against_four(deck, level, games, TRAP)
		_row("| %s | %s | %d | %d | **%d%%** | %s | %d | %d | %d%% | %d s |" % [str(row[0]), tag, level, int(result[1]),
			roundi(100.0 * float(result[0]) / float(maxi(1, int(result[1])))), str(result[5]), int(result[2]), int(result[3]),
			roundi(100.0 * float(result[4]) / float(maxi(1, int(result[3])))), (Time.get_ticks_msec() - started) / 1000], header)
	return true
