extends RefCounted
## Trailer V4: the take finder's work (see `v4_finder.gd`).

const V4Ctx: GDScript = preload("res://tools/trailer/v4/v4_ctx.gd")
const V4TakeBot: GDScript = preload("res://tools/trailer/v4/v4_take_bot.gd")
const V4Takes: GDScript = preload("res://tools/trailer/v4/v4_takes.gd")
## Trailer V5 (Jan 1): the V5 takes extend the V4 ones (tools/trailer/v5/v5_takes.gd); the finder searches both sets.
const V5Takes: GDScript = preload("res://tools/trailer/v6/v6_takes.gd")  # Trailer V6: the V6 takes extend the V5 ones

var args: Dictionary = {}
var _played: int = 0


func run() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--"):
			var parts: PackedStringArray = arg.substr(2).split("=", true, 1)
			args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	if not TrailerDirector.is_capture_dir(OS.get_user_data_dir()) or not SaveGuard.test_mode():
		print("v4 finder: refused - start it through trailer/scripts/v4/find.sh (own user-data folder, save guard on)")
		return false
	Session.save_enabled = false
	if args.has("list"):
		return _list(str(args["list"]))
	if args.has("refdeck"):
		return _refdeck(str(args["refdeck"]))
	if args.has("mkfixture"):
		return _make_fixture(str(args["mkfixture"]))
	if args.has("picks"):
		return _picks(str(args["picks"]))
	if args.has("puzzle"):
		return _puzzle(str(args["puzzle"]))
	if args.has("take"):
		return _find(str(args["take"]))
	print("v4 finder: nothing asked (--list, --refdeck, --mkfixture, --take)")
	return false


static func recipe_text(recipe: Dictionary) -> String:
	var ids: Array = recipe.keys()
	ids.sort()
	var parts: PackedStringArray = []
	for id: Variant in ids:
		parts.append("%s x%d" % [str(id), int(recipe[id])])
	return ", ".join(parts)


func _list(query: String) -> bool:
	if args.has("fixture"):
		if not _load_fixture(str(args["fixture"])):
			return false
	else:
		Session.new_game()
		Session.ensure_game(Affinity.Type.BEEFCAKE)
	for spec: EncounterSpec in DevActions.find_encounters(query, 400):
		print("%s | %s | %s | %s | level %d | HP %d | AI %s | first %d | %s%s" % [spec.id, spec.title, spec.enemy_name, EncounterSpec.kind_name(spec.kind), spec.expected_level, spec.enemy_hp, spec.enemy_ai_name, spec.first_player,
			recipe_text(spec.enemy_recipe), " | BUILDER" if spec.enemy_builder.is_valid() else ""])
	return true


func _refdeck(what: String) -> bool:
	var content: ContentSet = ContentLibrary.load_all()
	var path: Affinity.Type = Affinity.Type.BEEFCAKE
	for candidate: Affinity.Type in Affinity.colored_types():
		if Affinity.display_name(candidate).to_lower() == what.get_slice(":", 0).to_lower():
			path = candidate
	var deck: Deck = ProgressionModel.reference_deck(content, path, int(what.get_slice(":", 1)))
	print("%s level %s: %d cards: %s" % [what.get_slice(":", 0), what.get_slice(":", 1), deck.size(), recipe_text(deck.copy_counts())])
	return true


func _load_fixture(fixture: String) -> bool:
	var text: String = FileAccess.get_file_as_string("res://trailer/fixtures/%s.json" % fixture)
	if text.is_empty():
		print("v4 finder: no fixture %s" % fixture)
		return false
	DirAccess.make_dir_recursive_absolute(DevActions.SNAPSHOT_DIR)
	var copy: FileAccess = FileAccess.open(DevActions.snapshot_path("v4find_" + fixture), FileAccess.WRITE)
	copy.store_string(text)
	copy.close()
	var data: Dictionary = SaveSystem.read(DevActions.snapshot_path("v4find_" + fixture))
	if data.is_empty() or not Session.from_dict(data):
		print("v4 finder: the fixture %s did not load" % fixture)
		return false
	Session.save_enabled = false
	return true


## A V4 fixture: a campaign save of the trailer's fixture set with a deck of its own. Cards the save lacks are added with the game's own
## grant (`Session.add_cards`, which keeps the three-copy rule); the deck must then pass the game's deck rules, ownership included.
func _make_fixture(fixture: String) -> bool:
	var plan: Dictionary = (V5Takes.call("fixtures") as Dictionary).get(fixture, {}) as Dictionary
	if plan.is_empty():
		print("v4 finder: no fixture plan %s" % fixture)
		return false
	if not _load_fixture(str(plan["base"])):
		return false
	var recipe: Dictionary = plan["deck"] as Dictionary
	var deck: Deck = Deck.new()
	deck.deck_name = str(plan.get("name", "Trailer deck"))
	var granted: PackedStringArray = []
	for id: Variant in recipe.keys():
		var card: CardData = Session.content.card(str(id))
		if card == null:
			print("v4 finder: no card %s" % str(id))
			return false
		var missing: int = 0 if card.is_unlimited() else int(recipe[id]) - Session.profile.owned_copies(card.id)
		if missing > 0:
			var grants: Array[CardData] = []
			for n: int in range(missing):
				grants.append(card)
			Session.add_cards(grants)
			granted.append("%s x%d" % [card.id, missing])
		for n: int in range(int(recipe[id])):
			deck.cards.append(card)
	for flag: Variant in (plan.get("flags", {}) as Dictionary).keys():
		Session.flags[flag] = (plan["flags"] as Dictionary)[flag]
	var issues: Array[DeckValidator.Issue] = DeckValidator.validate(deck, Session.profile, null, true)
	for issue: DeckValidator.Issue in issues:
		print("v4 finder: DECK RULE BROKEN: %s" % issue.message)
	if not issues.is_empty():
		return false
	Session.new_cards.clear()
	Session.deck = deck
	var data: Dictionary = Session.to_dict()
	data["meta"] = Session.slot_meta("trailer_" + fixture)
	var temp: String = DevActions.snapshot_path("v4out_" + fixture)
	if not SaveSystem.write(data, temp):
		print("v4 finder: could not write %s (%s)" % [temp, SaveSystem.last_error])
		return false
	var out: FileAccess = FileAccess.open("res://trailer/fixtures/%s.json" % fixture, FileAccess.WRITE)
	out.store_string(FileAccess.get_file_as_string(temp))
	out.close()
	print("v4 fixture %s: from %s, level %d, %d Paths allowed, deck of %d passes the deck rules (ownership included)" % [fixture, str(plan["base"]), Session.profile.level, DeckValidator.max_colors(Session.profile), deck.size()])
	print("  deck: %s" % recipe_text(recipe))
	print("  added to the collection: %s" % (", ".join(granted) if not granted.is_empty() else "nothing"))
	return true


## `--picks=<encounter id> --zone=<zone id> [--fixture=<name>] [--from=1 --count=300] [--want=B-25]`: the three cards the game's own
## reward pick offers after that fight for each session seed (set right before the result panel's Continue), from the same function the
## reward screen calls (GameSession.reward_pick). With --want only the seeds whose pick holds that card are printed.
func _picks(encounter: String) -> bool:
	if not _load_fixture(str(args.get("fixture", "beefcake_first_zone"))):
		return false
	if args.has("zone"):
		Session.begin_zone_visit(str(args["zone"]))
	var context: BattleContext = DevActions.make_encounter_battle(encounter)
	if context == null:
		print("v4 finder: no encounter %s" % encounter)
		return false
	context.is_boss = false
	var want: String = str(args.get("want", ""))
	var first: int = int(args.get("from", 1))
	for seed_value: int in range(first, first + int(args.get("count", 300))):
		Session.rng.seed = seed_value
		var cards: Array[CardData] = Session.reward_pick(context, false, false)
		var ids: PackedStringArray = []
		for card: CardData in cards:
			ids.append("%s %s" % [card.id, card.display_name])
		var line: String = ", ".join(ids)
		if want.is_empty() or line.contains(want + " "):
			print("picks seed=%d: %s" % [seed_value, line])
	return true


## `--puzzle=<arena puzzle id> [--fixture=<name>]`: the puzzle's winning lines, from the game's own PuzzleSolver (the smallest ones).
func _puzzle(puzzle_id: String) -> bool:
	if not _load_fixture(str(args.get("fixture", "beefcake_four_zones"))):
		return false
	if ArenaDefs.find(puzzle_id) == null:
		print("v4 finder: no arena encounter %s" % puzzle_id)
		return false
	var context: BattleContext = Session.make_arena_battle(puzzle_id)
	var game: GameState = context.game
	print("v4 puzzle %s: %s, turn %d, me %d HP, foe %d HP" % [puzzle_id, context.enemy_name, game.turn_number(), game.players[0].hp, game.players[1].hp])
	var solver: PuzzleSolver = PuzzleSolver.new()
	var result: PuzzleSolver.Result = solver.solve(game.clone(), 0)
	print("  solvable %s, complete %s, %d states, %d lines, %d minimal" % [result.solvable, result.complete, result.states, result.lines.size(), result.minimal.size()])
	for line: PackedStringArray in result.minimal_lines():
		print("  line: " + " | ".join(line))
	return true


func _find(take_id: String) -> bool:
	var take: Dictionary = (V5Takes.call("takes") as Dictionary).get(take_id, {}) as Dictionary
	if take.is_empty():
		print("v4 finder: no take %s" % take_id)
		return false
	if not _load_fixture(str(take["fixture"])):
		return false
	var takes: RefCounted = V5Takes.new() as RefCounted
	var first: int = int(args.get("from", 1))
	var count: int = int(args.get("count", 200))
	var wanted: int = int(args.get("max", 3))
	var found: int = 0
	var started: int = Time.get_ticks_msec()
	var best: Array = []
	for seed_value: int in range(first, first + count):
		var result: Dictionary = _play_seed(takes, take_id, take, seed_value)
		if result.is_empty():
			continue
		found += 1
		best.append(result)
		print("FOUND take=%s seed=%d turn=%d signature=%s score=%s" % [take_id, seed_value, int(result["turn"]), str(result["signature"]), str(result.get("score", 0))])
		print("  at hand-over: %s" % str(result["board"]))
		for line: String in result["log"] as PackedStringArray:
			print("  " + line)
		print("  after: %s" % str(result["after"]))
		print("  facts: %s" % JSON.stringify(result.get("facts", {})))
		if found >= wanted:
			break
	print("v4 finder: take %s, seeds %d..%d: %d found in %.0f s (%d games played out)" % [take_id, first, first + count - 1, found, float(Time.get_ticks_msec() - started) / 1000.0, _played])
	return true


func _play_seed(takes: RefCounted, take_id: String, take: Dictionary, seed_value: int) -> Dictionary:
	Session.rng.seed = seed_value
	var context: BattleContext = DevActions.make_encounter_battle(str(take["encounter"]))
	if context == null:
		print("v4 finder: unknown encounter %s" % str(take["encounter"]))
		return {}
	var game: GameState = context.game
	# as `BattleScreen._ready` sets them: the player's own Peeks and choices wait for an answer
	game.interactive_peek[0] = true
	game.interactive_choices[0] = true
	context.ai.deterministic = true
	# a look at the two decks before a game is played out: a seed whose decks cannot hold the play is skipped (the game itself is untouched)
	var pre: String = "pre_" + str(take.get("try", take_id))
	if takes.has_method(pre) and not bool(takes.call(pre, game)):
		return {}
	_played += 1
	var ctx: RefCounted = V4Ctx.new(game, context.ai, V4TakeBot.call("make", PackedStringArray(take.get("hold", []) as Array)))
	var checked: int = -1
	var steps: int = 0
	var last_turn: int = int(take.get("last_turn", 30))
	while not game.is_over() and steps < 3000 and game.turn <= last_turn:
		steps += 1
		if game.turn != checked and bool(ctx.call("my_turn_start")):
			checked = game.turn
			var board: String = str(ctx.call("board_text"))
			var sign: String = str(V4Ctx.call("signature", game))
			var facts: Dictionary = takes.call("try_" + str(take.get("try", take_id)), ctx) as Dictionary
			if not facts.is_empty():
				return {"turn": checked, "signature": sign, "board": board, "log": ctx.get("log"), "after": str(ctx.call("board_text")), "facts": facts, "score": facts.get("score", 0)}
			if bool(ctx.get("committed")):
				if args.has("verbose"):
					print("seed %d: plan failed at turn %d: %s" % [seed_value, checked, " / ".join(ctx.get("log") as PackedStringArray)])
				return {}
		ctx.call("step")
	if args.has("verbose"):
		print("seed %d: no moment (ended turn %d, winner %d)" % [seed_value, game.turn, game.winner])
	return {}
