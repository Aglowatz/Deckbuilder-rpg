extends "res://tools/dec17_sims_tool.gd"
## Dec 22 (Part B): the five card changes, before and after, each in a deck built round the card, against the four plain decks.
## Measures only; rows are appended to docs/design/sim/dec22/cards.md.
##   --part=cards --card=GB-07|GRB-03|NBR|GRN-05 --tag=before|after [--games=10] [--level=12]
## Run by tools/dec22_sims.gd through `bash tools/run_dec22_sims.sh <batch name> <arguments>`.

const G: Affinity.Type = Affinity.Type.GOURMAND
const B: Affinity.Type = Affinity.Type.BEEFCAKE
const R: Affinity.Type = Affinity.Type.REFUSEMANCER
const N: Affinity.Type = Affinity.Type.NECROCRAT


## The opposing decks of a row (the four plain ones unless a part names others).
var foes: Array[String] = []


func _against_four(deck: Deck, level: int, games: int, watch: String) -> Array:
	if foes.is_empty():
		return super._against_four(deck, level, games, watch)
	var wins: int = 0
	var total: int = 0
	var plays: int = 0
	var seen: int = 0
	var seen_won: int = 0
	var per: PackedStringArray = []
	for key: String in foes:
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


func run() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--"):
			var parts: PackedStringArray = arg.substr(2).split("=", true, 1)
			args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	content = ContentLibrary.load_all()
	out_path = str(args.get("out", "res://docs/design/sim/dec22/cards.md"))
	var games: int = int(args.get("games", 10))
	var level: int = int(args.get("level", 12))
	match str(args.get("card", "GB-07")):
		"GB-07":
			_deck_row("Bulking Program (GB-07) x3 in the Gourmand / Beefcake bulk deck", _deck("Bulk", EnemyDecks.with_cards(EnemyDecks.recipe("gourmand_beefcake_bulk", 17), {"GB-07": 3})), level, games, "GB-07", "Variant")
		"GRB-03":
			_deck_row("County Fairgrounds (GRB-03) x3 in a Gourmand / Refusemancer / Beefcake deck", _deck("Fair", EnemyDecks.with_cards(EnemyDecks.mixed("gourmand_refusemancer", 22, [G, R, B] as Array[Affinity.Type], 18), {"GRB-03": 3, "B-01": 2})), level, games, "GRB-03", "Variant")
		"NBR":
			_deck_row("Demolition Permit (NBR-03) x3 and the Drill (NBR-06) x2 in a Necrocrat / Beefcake / Refusemancer deck", _deck("Permit", EnemyDecks.with_cards(EnemyDecks.mixed("necrocrat_beefcake", 20, [N, B, R] as Array[Affinity.Type], 18), {"NBR-03": 3, "NBR-06": 2, "R-06": 2})), level, games, "NBR-03", "Variant")
		"GRN-05":
			_deck_row("The Great Compost Cycle (GRN-05) x3 in a Gourmand / Refusemancer / Necrocrat deck", _deck("Compost", EnemyDecks.with_cards(EnemyDecks.mixed("gourmand_necrocrat", 22, [G, R, N] as Array[Affinity.Type], 18), {"GRN-05": 3, "R-06": 2})), level, games, "GRN-05", "Variant")
		"NBR-tools":
			# the same Permit deck against the two plain decks that field Tools and Wonders (the four above field almost none);
			# --old=true plays the Permit as it was (units only), so before and after can both be measured on today's data
			foes = ["beefcake_tools", "gourmand_golems"] as Array[String]
			if str(args.get("old", "false")) == "true":
				content.card("NBR-03").script_text = "play t=unit => set(c,ctl(t)); destroy(t); create(garbage,1,$c); create(iron); create(redtape)"
			_deck_row("Demolition Permit (NBR-03) x3 against the Tool and Wonder decks", _deck("Permit", EnemyDecks.with_cards(EnemyDecks.mixed("necrocrat_beefcake", 20, [N, B, R] as Array[Affinity.Type], 18), {"NBR-03": 3, "NBR-06": 2, "R-06": 2})), level, games, "NBR-03", "Variant")
		_:
			printerr("unknown card %s" % str(args.get("card", "")))
			return false
	return true
