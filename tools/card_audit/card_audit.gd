class_name CardAudit
extends RefCounted
## Nov 29 night, Part C: the card and mechanics audit. For every card and token it builds a small known board, plays the card (in
## the player's seat and in the AI's seat), and checks what happened against an expectation WRITTEN FROM THE CARD'S TEXT
## (`tools/card_audit/expected/*.json`, one entry per card). It also checks every keyword's behaviour against the glossary, lets
## the real AI take a turn with the card, and makes sure nothing is left broken (stuck choices, units that should be dead,
## cards in two places). docs/design/card_audit.md explains the expectation language; `bash tools/card_audit/run.sh` runs it all.
##
## THE BOARD (names used by the expectations; "me" is the seat under test, "opp" the other):
##   my units      M1 2/2 (cost 2)   M2 3/3 (cost 3)   M3 5/5 (cost 5)        all Pathless, ready
##   their units   E1 2/2 (cost 2)   E2 3/3 (cost 3)   E3 4/6 (cost 5)   EU 2/2 Untouchable
##   Tools/Wonders MT, MW (mine, blank)   ET, EW (theirs, blank)
##   resources     mine 3 Iron, 3 Red Tape, 3 Ingredients, 3 Garbage, 1 Contract; theirs 2 of each of the four
##   Infrastructure 3 of each Path on both sides, all ready
##   Refuse Piles  mine RU1 (unit, cost 1, 1/1), RU2 (cost 2, 2/2), RU4 (cost 4, 4/4), RS (a spell), RI (an Infrastructure);
##                 theirs XU2 (unit, cost 2, 2/2), XS (a spell)
##   decks         12 known cards each (DK1 is the top card: units, with a Wonder DKW and two Infrastructure DKI1, DKI2 below)
##   HP            20 of 30 on both sides; their hand: two blank units (EH1, EH2); my hand: the card under test (SELF)

const EXPECTED_DIR: String = "res://tools/card_audit/expected/"
const KIND := ResourceKind.Kind
const KW := CardEnums.Keyword
const P := Affinity.Type
const RES_WORDS: Dictionary = {"iron": KIND.IRON, "redtape": KIND.RED_TAPE, "contract": KIND.CONTRACT, "ingredient": KIND.INGREDIENT, "garbage": KIND.GARBAGE}
const KW_WORDS: Dictionary = {"flying": KW.FLYING, "swat": KW.SWAT, "hustle": KW.HUSTLE, "wallflower": KW.WALLFLOWER, "bulldoze": KW.BULLDOZE,
	"sucker_punch": KW.SUCKER_PUNCH, "nourish": KW.NOURISH, "overtime": KW.OVERTIME, "one_two_punch": KW.ONE_TWO_PUNCH, "toxic": KW.TOXIC,
	"elusive": KW.ELUSIVE, "untouchable": KW.UNTOUCHABLE, "unbreakable": KW.UNBREAKABLE}
const PATH_WORDS: Dictionary = {"B": P.BEEFCAKE, "N": P.NECROCRAT, "G": P.GOURMAND, "R": P.REFUSEMANCER, "-": P.NEUTRAL}
const SETS: Dictionary = {"U": ["M1", "M2", "M3", "E1", "E2", "E3"], "MU": ["M1", "M2", "M3"], "OU": ["E1", "E2", "E3"], "NONE": []}
const STEP_CAP: int = 60
## More game events than this from a single step is a loop (a full turn of a busy board is a few hundred).
const EVENT_FLOOD: int = 1500

static var _expected: Dictionary = {}


# ---- data ---------------------------------------------------------------------------------------------------------------------------


## Every card and token the game ships, from the saved resources (data/cards, data/tokens), by id.
static func all_data() -> Array[CardData]:
	var result: Array[CardData] = []
	for folder: String in ["res://data/cards/", "res://data/tokens/"]:
		var names: Array[String] = []
		for file: String in DirAccess.get_files_at(folder):
			if file.ends_with(".tres"):
				names.append(file)
		names.sort()
		for file: String in names:
			var data: CardData = load(folder + file) as CardData
			if data != null:
				result.append(data)
	return result


## id -> the expectation entry written from the card's text.
static func expected() -> Dictionary:
	if not _expected.is_empty():
		return _expected
	var files: Array[String] = []
	for file: String in DirAccess.get_files_at(EXPECTED_DIR):
		if file.ends_with(".json"):
			files.append(file)
	files.sort()
	for file: String in files:
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(EXPECTED_DIR + file))
		if not (parsed is Dictionary):
			push_error("card audit: %s is not valid JSON" % file)
			continue
		for id: Variant in (parsed as Dictionary).keys():
			if not str(id).begins_with("_"):
				_expected[str(id)] = (parsed as Dictionary)[id]
	return _expected


static func reload() -> void:
	_expected = {}


static func mk(id: String, type: CardEnums.CardType, cost: int, attack: int, defense: int, color: Affinity.Type = P.NEUTRAL, keywords: Array = []) -> CardData:
	var data: CardData = CardData.new()
	data.id = id
	data.display_name = id
	data.type = type
	data.generic_cost = cost
	data.attack = attack
	data.defense = defense
	data.color = color
	var typed: Array[CardEnums.Keyword] = []
	for keyword: Variant in keywords:
		typed.append(int(keyword) as CardEnums.Keyword)
	data.keywords = typed
	return data


# ---- one run: a board, a card, a list of steps and checks ----------------------------------------------------------------------------


class Run:
	extends RefCounted
	var game: GameState
	var me: int = 0
	var opp: int = 1
	var data: CardData
	var card: CardInstance
	var names: Dictionary = {}
	var fails: Array[String] = []
	var base: Dictionary = {}
	var answers: Array = []
	var played: bool = false
	var where: String = ""

	func fail(text: String) -> void:
		fails.append("%s%s" % [("[%s] " % where) if not where.is_empty() else "", text])

	func player(word: String) -> int:
		return me if word == "me" else opp

	func inst(name: String) -> CardInstance:
		if name == "SELF":
			return card
		if not names.has(name):
			fail("no object named %s" % name)
			return null
		return names[name] as CardInstance

	func ref(name: String) -> int:
		if name == "ME":
			return Targets.player(me)
		if name == "OPP":
			return Targets.player(opp)
		if name.begins_with("ORES:") or name.begins_with("MRES:"):
			# the first resource of that kind on their side / on mine ("ORES:iron")
			var side: int = opp if name.begins_with("ORES:") else me
			var kind: int = int(CardAudit.RES_WORDS[name.get_slice(":", 1)])
			for held: CardInstance in game.players[side].zone_for_kind(kind as ResourceKind.Kind):
				if held.data.resource_kind == kind:
					return held.uid
			fail("no such resource: %s" % name)
			return 0
		if name == "OINF" or name == "MINF":
			# the first Infrastructure on their side / on mine
			var infra_side: int = opp if name == "OINF" else me
			if game.players[infra_side].infrastructure.is_empty():
				fail("no Infrastructure there")
				return 0
			return game.players[infra_side].infrastructure[0].uid
		var found: CardInstance = inst(name)
		return found.uid if found != null else 0

	## [zone word, player] of a card: field hand deck refuse trap infra res limbo gone.
	func zone_of(found: CardInstance) -> Array:
		if found == null:
			return ["gone", -1]
		for index: int in range(2):
			var owner: PlayerState = game.players[index]
			if owner.field.has(found):
				return ["field", index]
			if owner.hand.has(found):
				return ["hand", index]
			if owner.deck.has(found):
				return ["deck", index]
			if owner.refuse_pile.has(found):
				return ["refuse", index]
			if owner.traps.has(found):
				return ["trap", index]
			if owner.infrastructure.has(found):
				return ["infra", index]
			if owner.resources.has(found) or owner.tokens.has(found):
				return ["res", index]
		if game.limbo.has(found):
			return ["limbo", -1]
		return ["gone", -1]

	func res(index: int, kind: int) -> int:
		return game.players[index].count_resource(kind as ResourceKind.Kind)

	func hand_size(index: int) -> int:
		var size: int = game.players[index].hand.size()
		if card != null and game.players[index].hand.has(card):
			size -= 1
		return size

	func tokens_of(index: int, id: String) -> int:
		var count: int = 0
		for unit: CardInstance in game.players[index].field:
			if unit.data.id == id and unit.is_token():
				count += 1
		return count

	func snapshot() -> Dictionary:
		var snap: Dictionary = {"hp": [game.players[0].hp, game.players[1].hp], "deck": [game.players[0].deck.size(), game.players[1].deck.size()],
			"hand": [hand_size(0), hand_size(1)], "infra": [game.players[0].infrastructure.size(), game.players[1].infrastructure.size()],
			"units": [game.players[0].units().size(), game.players[1].units().size()], "refuse": [game.players[0].refuse_pile.size(), game.players[1].refuse_pile.size()],
			"res": {}, "tok": {}}
		for word: String in CardAudit.RES_WORDS.keys():
			snap["res"][word] = [res(0, int(CardAudit.RES_WORDS[word])), res(1, int(CardAudit.RES_WORDS[word]))]
		for index: int in range(2):
			for unit: CardInstance in game.players[index].field:
				if unit.is_token():
					var key: String = "%d|%s" % [index, unit.data.id]
					snap["tok"][key] = int(snap["tok"].get(key, 0)) + 1
		return snap


# ---- building the board ------------------------------------------------------------------------------------------------------------


static func _to_main(game: GameState) -> void:
	var guard: int = 0
	while game.phase == GameState.Phase.START and not game.is_over() and guard < 5:
		guard += 1
		game.advance_phase()


static func _pass_turn(run: Run) -> void:
	var game: GameState = run.game
	var start_turn: int = game.turn
	var guard: int = 0
	while game.turn == start_turn and not game.is_over() and guard < 30:
		guard += 1
		if game.pending_toss > 0:
			var uids: Array[int] = []
			var hand: Array[CardInstance] = game.players[game.active].hand
			for i: int in range(mini(game.pending_toss, hand.size())):
				uids.append(hand[hand.size() - 1 - i].uid)
			if not game.toss_for_hand_size(game.active, uids):
				run.fail("could not toss down to the hand size")
				return
		elif not game.advance_phase():
			settle(run)
			if not game.advance_phase():
				run.fail("the turn would not pass (phase %d, combat step %d)" % [int(game.phase), int(game.combat_step)])
				return
		settle(run)
	_to_main(game)
	settle(run)


## The standard board for `seat` (0: the player's seat, 1: the AI's seat), with nothing in my hand yet.
static func board(seat: int) -> Run:
	var run: Run = Run.new()
	var game: GameState = GameFactory.blank_game(7)
	run.game = game
	run.me = seat
	run.opp = 1 - seat
	if seat == 1:
		GameFactory.pass_turn(game)
		_to_main(game)
	for index: int in range(2):
		var owner: PlayerState = game.players[index]
		owner.hand.clear()
		owner.deck.clear()
		owner.refuse_pile.clear()
		owner.infrastructure.clear()
		owner.field.clear()
		owner.resources.clear()
		owner.tokens.clear()
		owner.traps.clear()
		owner.pool.clear()
		owner.max_hp = 30
		owner.hp = 20
		owner.infrastructure_played = 0
		for path: Affinity.Type in Affinity.colored_types():
			GameFactory.add_infrastructure_cards(game, index, 3, path)
	var me: int = run.me
	var opp: int = run.opp
	run.names["M1"] = GameFactory.add_to_field(game, me, mk("M1", CardEnums.CardType.UNIT, 2, 2, 2))
	run.names["M2"] = GameFactory.add_to_field(game, me, mk("M2", CardEnums.CardType.UNIT, 3, 3, 3))
	run.names["M3"] = GameFactory.add_to_field(game, me, mk("M3", CardEnums.CardType.UNIT, 5, 5, 5))
	run.names["E1"] = GameFactory.add_to_field(game, opp, mk("E1", CardEnums.CardType.UNIT, 2, 2, 2))
	run.names["E2"] = GameFactory.add_to_field(game, opp, mk("E2", CardEnums.CardType.UNIT, 3, 3, 3))
	run.names["E3"] = GameFactory.add_to_field(game, opp, mk("E3", CardEnums.CardType.UNIT, 5, 4, 6))
	run.names["EU"] = GameFactory.add_to_field(game, opp, mk("EU", CardEnums.CardType.UNIT, 2, 2, 2, P.NEUTRAL, [KW.UNTOUCHABLE]))
	run.names["MT"] = GameFactory.add_to_field(game, me, mk("MT", CardEnums.CardType.TOOL, 1, 0, 0))
	run.names["MW"] = GameFactory.add_to_field(game, me, mk("MW", CardEnums.CardType.WONDER, 1, 0, 0))
	run.names["ET"] = GameFactory.add_to_field(game, opp, mk("ET", CardEnums.CardType.TOOL, 1, 0, 0))
	run.names["EW"] = GameFactory.add_to_field(game, opp, mk("EW", CardEnums.CardType.WONDER, 1, 0, 0))
	for kind: ResourceKind.Kind in ResourceKind.all():
		ResourceRules.create(game, me, kind, 3)
		ResourceRules.create(game, opp, kind, 2)
	ResourceRules.create(game, me, KIND.CONTRACT, 1)
	_refuse(run, me, "RU1", mk("RU1", CardEnums.CardType.UNIT, 1, 1, 1))
	_refuse(run, me, "RU2", mk("RU2", CardEnums.CardType.UNIT, 2, 2, 2))
	_refuse(run, me, "RU4", mk("RU4", CardEnums.CardType.UNIT, 4, 4, 4))
	_refuse(run, me, "RS", mk("RS", CardEnums.CardType.SPELL, 1, 0, 0))
	_refuse(run, me, "RI", CardBuilder.infra(P.BEEFCAKE))
	_refuse(run, opp, "XU2", mk("XU2", CardEnums.CardType.UNIT, 2, 2, 2))
	_refuse(run, opp, "XS", mk("XS", CardEnums.CardType.SPELL, 1, 0, 0))
	for index: int in range(2):
		var tag: String = "DK" if index == me else "XK"
		var pile: Array[CardData] = []
		# bottom first: the last one appended is the top card (DK1)
		pile.append(CardBuilder.infra(P.BEEFCAKE))
		pile.append(CardBuilder.infra(P.GOURMAND))
		pile.append(mk(tag + "W", CardEnums.CardType.WONDER, 2, 0, 0))
		for number: int in range(9, 0, -1):
			pile.append(mk("%s%d" % [tag, number], CardEnums.CardType.UNIT, 1 + number % 3, 1 + number % 3, 1 + number % 3))
		var labels: Array[String] = [tag + "I1", tag + "I2", tag + "W"]
		for number: int in range(9, 0, -1):
			labels.append("%s%d" % [tag, number])
		for at: int in range(pile.size()):
			var made: CardInstance = game.create_instance(pile[at], index)
			game.players[index].deck.append(made)
			run.names[labels[at]] = made
	run.names["EH1"] = GameFactory.add_to_hand(game, opp, mk("EH1", CardEnums.CardType.UNIT, 9, 1, 1))
	run.names["EH2"] = GameFactory.add_to_hand(game, opp, mk("EH2", CardEnums.CardType.UNIT, 9, 1, 1))
	game.events.clear()
	return run


static func _refuse(run: Run, index: int, name: String, data: CardData) -> void:
	var made: CardInstance = run.game.create_instance(data, index)
	run.game.players[index].refuse_pile.append(made)
	run.names[name] = made


# ---- choices and Peeks ---------------------------------------------------------------------------------------------------------------


## Answers every waiting choice and Peek: from the case's `ans` queue for my seat (an option number, or an object's name), else the
## engine's own pick.
static func settle(run: Run) -> void:
	var game: GameState = run.game
	var guard: int = 0
	while (not game.choice_requests.is_empty() or not game.peek_requests.is_empty()) and guard < STEP_CAP:
		guard += 1
		if not game.choice_requests.is_empty():
			var request: Dictionary = game.choice_requests[0]
			var who: int = int(request["player"])
			var answer: int = game.auto_choice_answer()
			if who == run.me and not run.answers.is_empty():
				var given: Variant = run.answers.pop_front()
				answer = int(given) if (given is int or given is float) else run.ref(str(given))
			if not game.resolve_choice(who, answer):
				run.fail("a %s choice could not be answered with %d (options %s)" % [str(request.get("kind", "?")), answer, str(request.get("options", []))])
				game.choice_requests.pop_front()
		else:
			var who_peeks: int = int(game.peek_requests[0]["player"])
			var pick: Array = game.auto_peek_choice()
			var top: Array[int] = []
			var bottom: Array[int] = []
			top.assign(pick[0] as Array)
			bottom.assign(pick[1] as Array)
			if not game.resolve_peek(who_peeks, top, bottom):
				run.fail("a Peek could not be answered")
				game.peek_requests.pop_front()
	if guard >= STEP_CAP:
		run.fail("choices kept coming (%d answered): a loop" % guard)


# ---- the step language ---------------------------------------------------------------------------------------------------------------


static func _split(text: String) -> PackedStringArray:
	return text.strip_edges().split(" ", false)


## Splits words into {"targets": [refs], "x": int, "picks": [uids]} (a word "x=2", "picks=M1,M2", else a target name).
static func _args(run: Run, words: PackedStringArray, from: int) -> Dictionary:
	var targets: Array[int] = []
	var picks: Array[int] = []
	var x: int = 0
	var amount: int = -1
	for index: int in range(from, words.size()):
		var word: String = words[index]
		if word.begins_with("x="):
			x = int(word.substr(2))
		elif word.begins_with("amount="):
			amount = int(word.substr(7))  # Dec 3 (Part A2): the amount picked for "use any number of ..."
		elif word.begins_with("picks="):
			for name: String in word.substr(6).split(",", false):
				picks.append(run.ref(name))
		else:
			targets.append(run.ref(word))
	return {"targets": targets, "x": x, "picks": picks, "amount": amount}


static func _activated_index(data: CardData, number: int, attach: bool = false) -> int:
	var seen: int = 0
	var abilities: Array[CardAbility] = data.abilities()
	for index: int in range(abilities.size()):
		if attach:
			if abilities[index].kind == CardAbility.Kind.ATTACH:
				return index
			continue
		if abilities[index].kind == CardAbility.Kind.ACT:
			if seen == number:
				return index
			seen += 1
	return -1


static func _make_data(run: Run, words: PackedStringArray, from: int) -> Dictionary:
	# "unit A/D [cN] [B|N|G|R] [kw,kw]" | "tool" | "wonder" | "spell [cN]" | "trap" | "infra [PATH]" | "card ID" | "tok ID" ... "as NAME" "xN"
	var kind: String = words[from]
	var name: String = ""
	var count: int = 1
	var cost: int = -1
	var path: Affinity.Type = P.NEUTRAL
	var keywords: Array = []
	var stats: Vector2i = Vector2i(1, 1)
	var id: String = ""
	var rest: PackedStringArray = PackedStringArray()
	var index: int = from + 1
	while index < words.size():
		var word: String = words[index]
		if word == "as" and index + 1 < words.size():
			name = words[index + 1]
			index += 2
			continue
		if word.begins_with("x") and word.substr(1).is_valid_int():
			count = int(word.substr(1))
		elif word.begins_with("c") and word.substr(1).is_valid_int():
			cost = int(word.substr(1))
		elif word.contains("/") and (kind == "unit"):
			stats = Vector2i(int(word.get_slice("/", 0)), int(word.get_slice("/", 1)))
		elif PATH_WORDS.has(word) and kind != "card" and kind != "tok":
			path = PATH_WORDS[word] as Affinity.Type
		elif (kind == "card" or kind == "tok") and id.is_empty():
			id = word
		elif KW_WORDS.has(word.get_slice(",", 0)):
			for key: String in word.split(",", false):
				keywords.append(int(KW_WORDS[key]))
		else:
			rest.append(word)
		index += 1
	var data: CardData = null
	match kind:
		"unit":
			data = mk(name if not name.is_empty() else "unit", CardEnums.CardType.UNIT, cost if cost >= 0 else 1, stats.x, stats.y, path, keywords)
		"tool":
			data = mk(name if not name.is_empty() else "tool", CardEnums.CardType.TOOL, cost if cost >= 0 else 1, 0, 0, path)
		"wonder":
			data = mk(name if not name.is_empty() else "wonder", CardEnums.CardType.WONDER, cost if cost >= 0 else 1, 0, 0, path)
		"spell":
			data = mk(name if not name.is_empty() else "spell", CardEnums.CardType.SPELL, cost if cost >= 0 else 1, 0, 0, path)
		"trap":
			data = mk(name if not name.is_empty() else "trap", CardEnums.CardType.TRAP, cost if cost >= 0 else 1, 0, 0, path)
		"infra":
			data = CardBuilder.infra(path if path != P.NEUTRAL else P.BEEFCAKE)
		"card":
			data = load("res://data/cards/%s.tres" % id) as CardData
		"tok":
			data = TokenRegistry.data(id)
	if data == null:
		run.fail("cannot make '%s'" % " ".join(words))
	return {"data": data, "name": name, "count": count, "rest": rest, "kind": kind}


static func _name_it(run: Run, made: CardInstance, name: String, count: int, number: int, fallback: String) -> void:
	var label: String = name if not name.is_empty() else fallback
	run.names[label if count == 1 else "%s%d" % [label, number + 1]] = made


static func _combat(run: Run, attacker_side: int, words: PackedStringArray, from: int) -> void:
	var game: GameState = run.game
	if game.active != attacker_side:
		run.fail("it is not that player's turn to attack")
		return
	var attackers: Array[int] = []
	var blocks: Dictionary = {}
	var blocking: bool = false
	for index: int in range(from, words.size()):
		var word: String = words[index]
		if word == "|":
			blocking = true
		elif blocking:
			blocks[run.ref(word.get_slice(">", 1))] = run.ref(word.get_slice(">", 0))
		else:
			attackers.append(run.ref(word))
	var guard: int = 0
	while game.phase != GameState.Phase.COMBAT and guard < 4:
		guard += 1
		if game.phase == GameState.Phase.MAIN2:
			run.fail("combat is already over this turn")
			return
		game.advance_phase()
		settle(run)
	if not game.declare_attackers(attackers):
		run.fail("could not declare attackers %s" % " ".join(words))
		return
	settle(run)
	if game.phase == GameState.Phase.COMBAT and game.combat_step == GameState.CombatStep.DECLARE_BLOCKERS:
		# an attacker that left combat (a trap) takes its block with it
		var live: Dictionary = {}
		for attacker: Variant in blocks.keys():
			if game.attackers.has(int(attacker)):
				live[attacker] = blocks[attacker]
		if not game.declare_blockers(live):
			run.fail("could not declare blockers %s" % " ".join(words))
			return
		settle(run)
	game.check_state()


static func _set_res(run: Run, index: int, kind: int, want: int) -> void:
	var game: GameState = run.game
	var have: int = run.res(index, kind)
	if have < want:
		ResourceRules.create(game, index, kind as ResourceKind.Kind, want - have)
	while run.res(index, kind) > want:
		var zone: Array[CardInstance] = game.players[index].zone_for_kind(kind as ResourceKind.Kind)
		var removed: bool = false
		for at: int in range(zone.size() - 1, -1, -1):
			if zone[at].data.resource_kind == kind:
				zone.remove_at(at)
				removed = true
				break
		if not removed:
			break


## Runs one step. A step that starts with "=" is a check.
static func step(run: Run, text: String) -> void:
	run.where = text
	var words: PackedStringArray = _split(text)
	if words.is_empty():
		return
	var game: GameState = run.game
	var me: int = run.me
	match words[0]:
		"=":
			_check(run, words)
			return
		"play", "noplay":
			var args: Dictionary = _args(run, words, 1)
			var targets: Array[int] = args["targets"]
			var ready_before: int = game.players[me].infrastructure.size() - game.players[me].ready_infrastructure().size()
			var first: int = targets[0] if not targets.is_empty() else 0
			var rest: Array[int] = targets.slice(1) if targets.size() > 1 else ([] as Array[int])
			var ok: bool = false
			if run.data.is_infrastructure():
				ok = game.play_infrastructure(me, run.card.uid)
			else:
				ok = game.play_card(me, run.card.uid, first, [] as Array[int], rest, args["picks"] as Array[int], int(args["amount"]))
			if words[0] == "noplay":
				if ok:
					run.fail("the card could be played, and the text says it cannot here")
				return
			if not ok:
				run.fail("the card could not be played")
				return
			run.played = true
			run.base["spent"] = game.players[me].infrastructure.size() - game.players[me].ready_infrastructure().size() - ready_before
			settle(run)
		"act", "noact", "attach", "noattach":
			# "act 0 E2" on SELF; "act@NAME 0 E2" on another card
			var holder: CardInstance = run.card
			var number: int = 0
			var from: int = 1
			var verb: String = words[0]
			if words.size() > 1 and words[1].begins_with("@"):
				holder = run.inst(words[1].substr(1))
				from = 2
			if holder == null:
				return
			var attach: bool = verb.ends_with("attach")
			if not attach:
				number = int(words[from]) if from < words.size() else 0
				from += 1
			var index: int = _activated_index(holder.data, number, attach)
			if index < 0:
				run.fail("%s has no such ability (%s %d)" % [holder.data.id, verb, number])
				return
			var act_args: Dictionary = _args(run, words, from)
			var can: bool = game.can_activate_ability(game.active, holder.uid, index, act_args["targets"] as Array[int], int(act_args["x"]), act_args["picks"] as Array[int])
			if verb.begins_with("no"):
				if can:
					run.fail("the ability can be used, and the text says it cannot here")
				return
			if not can or not game.activate_ability(game.active, holder.uid, index, act_args["targets"] as Array[int], int(act_args["x"]), act_args["picks"] as Array[int]):
				run.fail("the ability could not be used")
				return
			settle(run)
		"use", "nouse":
			var kind: int = int(RES_WORDS[words[1]])
			var target_uid: int = run.ref(words[2])
			var used: bool = game.can_use_resource(game.active, kind as ResourceKind.Kind, target_uid) and (words[0] == "nouse" or game.use_resource(game.active, kind as ResourceKind.Kind, target_uid))
			if words[0] == "nouse":
				if used:
					run.fail("the resource can be used, and it should not be")
			elif not used:
				run.fail("the resource could not be used")
			settle(run)
		"attack":
			_combat(run, me, words, 1)
		"oppattack":
			_combat(run, run.opp, words, 1)
		"endturn":
			_pass_turn(run)
		"nextturn":
			_pass_turn(run)
			_pass_turn(run)
		"main2":
			var guard: int = 0
			while game.phase != GameState.Phase.MAIN2 and guard < 5 and not game.is_over():
				guard += 1
				game.advance_phase()
				settle(run)
		"myplay", "oppplay", "mynoplay", "oppnoplay":
			var who: int = me if words[0].begins_with("my") else run.opp
			var made: Dictionary = _make_data(run, words, 1)
			if made["data"] == null:
				return
			var data: CardData = made["data"] as CardData
			var held: CardInstance = GameFactory.add_to_hand(game, who, data)
			_name_it(run, held, str(made["name"]), 1, 0, "MP" if who == me else "OP")
			var play_args: Dictionary = _args(run, made["rest"] as PackedStringArray, 0)
			var play_targets: Array[int] = play_args["targets"]
			var ok_play: bool = false
			if data.is_infrastructure():
				ok_play = game.play_infrastructure(who, held.uid)
			else:
				ok_play = game.play_card(who, held.uid, play_targets[0] if not play_targets.is_empty() else 0, [] as Array[int],
					play_targets.slice(1) if play_targets.size() > 1 else ([] as Array[int]), play_args["picks"] as Array[int])
			if words[0].ends_with("noplay"):
				if ok_play:
					run.fail("that card could be played, and it should not be")
				else:
					game.players[who].hand.erase(held)
				return
			if not ok_play:
				run.fail("%s could not play %s" % ["I" if who == me else "the opponent", data.id])
				return
			settle(run)
		"kill":
			for index: int in range(1, words.size()):
				var victim: CardInstance = run.inst(words[index])
				if victim != null:
					game.destroy_unit(victim)
			game.check_state()
			settle(run)
		"item", "noitem":
			# "item healing_salve" / "item firebrand_charm E3" / "item energy_draught B" (a Path); "noitem ..." expects a refusal
			var item: ItemData = load("res://data/items/%s.tres" % words[1]) as ItemData
			if item == null:
				run.fail("no item %s" % words[1])
				return
			var aim: int = 0
			if words.size() > 2:
				aim = int(PATH_WORDS[words[2]]) if PATH_WORDS.has(words[2]) else run.ref(words[2])
			var item_ok: bool = game.use_item(game.active, item, aim)
			if words[0] == "noitem":
				if item_ok:
					run.fail("the item could be used, and it should not be")
			elif not item_ok:
				run.fail("the item could not be used")
			settle(run)
		"itemuses":
			game.players[run.player(words[1])].item_uses_per_battle = int(words[2])
		"deckpaths":
			var listed: Array[int] = []
			for index: int in range(2, words.size()):
				listed.append(int(PATH_WORDS[words[index]]))
			game.players[me].deck_paths = listed
		"gear":
			# Dec 3 (Part B): "gear earned_blade solid_plate": I wear these pieces of equipment for the rest of the fight
			for index: int in range(1, words.size()):
				var worn: ModifierSource = GearAudit.source(words[index])
				if worn == null:
					run.fail("no piece of equipment '%s'" % words[index])
					return
				var wearer: PlayerState = game.players[me]
				wearer.modifiers.add_source(worn)
				wearer.non_infrastructure_play_cap = wearer.modifiers.cap(Modifier.Kind.MAX_NON_INFRASTRUCTURE_PLAYS_PER_TURN)
				wearer.item_uses_per_battle = maxi(1, 1 + wearer.modifiers.sum(Modifier.Kind.ITEM_USES_PER_BATTLE))
				wearer.max_traps = maxi(0, GameState.MAX_TRAPS + wearer.modifiers.sum(Modifier.Kind.MAX_TRAPS))  # Dec 5: as add_player sets it
		"mod":
			# "mod me FIRST_CARD_COST_CHANGE -1": a rule on that player for the rest of the fight (an encounter's or an ally's)
			if not Modifier.Kind.has(words[2]):
				run.fail("no modifier kind %s" % words[2])
				return
			game.players[run.player(words[1])].modifiers.add(CardBuilder.modifier(Modifier.Kind[words[2]] as Modifier.Kind, int(words[3])))
		"killtok":
			# "killtok opp T-23": the first token of that id on that side dies
			var tok_side: int = run.player(words[1])
			var slain: bool = false
			for token: CardInstance in game.players[tok_side].field.duplicate():
				if not slain and token.is_token() and token.data.id == words[2]:
					game.destroy_unit(token)
					slain = true
			if not slain:
				run.fail("no %s token to kill" % words[2])
			game.check_state()
			settle(run)
		"dmgto":
			var hurt: CardInstance = run.inst(words[1])
			if hurt != null:
				game.deal_damage_to_unit(0, hurt, int(words[2]))
				game.check_state()
				settle(run)
		"hit":
			game.deal_damage_to_player(0, run.player(words[1]), int(words[2]))
			game.check_state()
			settle(run)
		"draw":
			game.draw_cards(run.player(words[1]), int(words[2]))
			settle(run)
		"interactive":
			game.interactive_choices[me] = true
		"ans":
			for index: int in range(1, words.size()):
				run.answers.append(int(words[index]) if words[index].is_valid_int() else words[index])
			game.interactive_choices[me] = true
		# ---- set-up commands ----
		"hp":
			game.players[run.player(words[1])].hp = int(words[2])
		"res":
			_set_res(run, run.player(words[1]), int(RES_WORDS[words[2]]), int(words[3]))
		"field", "refuse", "deck", "hand", "trap":
			var owner: int = run.player(words[1])
			var made_card: Dictionary = _make_data(run, words, 2)
			if made_card["data"] == null:
				return
			for number: int in range(int(made_card["count"])):
				var placed: CardInstance = null
				var card_data: CardData = made_card["data"] as CardData
				match words[0]:
					"field":
						if str(made_card["kind"]) == "tok":
							placed = game.create_token(owner, card_data)
							if placed != null:
								placed.just_arrived = false
						elif card_data.is_infrastructure():
							placed = GameFactory.add_infrastructure(game, owner, card_data)
						else:
							placed = GameFactory.add_to_field(game, owner, card_data)
					"refuse":
						placed = game.create_instance(card_data, owner)
						game.players[owner].refuse_pile.append(placed)
					"deck":
						placed = game.create_instance(card_data, owner)
						game.players[owner].deck.append(placed)
					"hand":
						placed = GameFactory.add_to_hand(game, owner, card_data)
					"trap":
						placed = game.create_instance(card_data, owner)
						placed.face_down = true
						game.players[owner].traps.append(placed)
				_name_it(run, placed, str(made_card["name"]), int(made_card["count"]), number, "X")
		"clear":
			var cleared: PlayerState = game.players[run.player(words[2])]
			match words[1]:
				"units":
					for unit: CardInstance in cleared.units():
						cleared.field.erase(unit)
				"refuse":
					cleared.refuse_pile.clear()
				"deck":
					cleared.deck.clear()
				"infra":
					cleared.infrastructure.clear()
				"hand":
					for held_card: CardInstance in cleared.hand.duplicate():
						if held_card != run.card:
							cleared.hand.erase(held_card)
				"tools":
					for tool_card: CardInstance in cleared.tools():
						cleared.field.erase(tool_card)
				"wonders":
					for wonder_card: CardInstance in cleared.wonders():
						cleared.field.erase(wonder_card)
				"field":
					cleared.field.clear()
				_:
					run.fail("clear what?")
		"infra":
			GameFactory.add_infrastructure_cards(game, run.player(words[1]), int(words[3]), PATH_WORDS[words[2]] as Affinity.Type)
		"dmg":
			var marked: CardInstance = run.inst(words[1])
			if marked != null:
				marked.damage = int(words[2])
		"buff":
			var buffed: CardInstance = run.inst(words[1])
			if buffed != null:
				game.buff_unit(buffed, int(words[2]))
		"exh":
			var spent: CardInstance = run.inst(words[1])
			if spent != null:
				spent.exhausted = true
		"fresh":
			# a unit that arrived this turn (it cannot attack without Hustle)
			var arrived: CardInstance = run.inst(words[1])
			if arrived != null:
				arrived.just_arrived = true
		_:
			run.fail("unknown step '%s'" % words[0])


static func _names_to_uids(run: Run, words: PackedStringArray, from: int) -> Array[int]:
	var result: Array[int] = []
	for index: int in range(from, words.size()):
		if SETS.has(words[index]):
			for name: Variant in SETS[words[index]] as Array:
				result.append(run.ref(str(name)))
		else:
			result.append(run.ref(words[index]))
	result.sort()
	return result


static func _uid_names(run: Run, uids: Array[int]) -> String:
	var parts: Array[String] = []
	for uid: int in uids:
		var label: String = "ME" if uid == Targets.player(run.me) else ("OPP" if uid == Targets.player(run.opp) else "")
		if label.is_empty():
			for name: Variant in run.names.keys():
				if (run.names[name] as CardInstance) != null and (run.names[name] as CardInstance).uid == uid:
					label = str(name)
			if run.card != null and run.card.uid == uid:
				label = "SELF"
		parts.append(label if not label.is_empty() else "#%d" % uid)
	parts.sort()
	return " ".join(parts)


static func _delta(words: PackedStringArray, at: int) -> Array:
	# "+2" / "-1" (a change from the start) or "5" (an absolute value): [is_delta, value]
	var word: String = words[at]
	return [word.begins_with("+") or word.begins_with("-"), int(word)]


static func _expect(run: Run, what: String, got: int, start: int, words: PackedStringArray, at: int) -> void:
	var want: Array = _delta(words, at)
	if bool(want[0]):
		if got - start != int(want[1]):
			run.fail("%s changed by %+d, the text says %+d" % [what, got - start, int(want[1])])
	elif got != int(want[1]):
		run.fail("%s is %d, the text says %d" % [what, got, int(want[1])])


static func _check(run: Run, words: PackedStringArray) -> void:
	var game: GameState = run.game
	if words.size() < 2:
		return
	var base: Dictionary = run.base
	match words[1]:
		"hp":
			var who: int = run.player(words[2])
			_expect(run, "%s HP" % words[2], game.players[who].hp, int(base["hp"][who]), words, 3)
		"res":
			var owner: int = run.player(words[2])
			_expect(run, "%s %s" % [words[2], words[3]], run.res(owner, int(RES_WORDS[words[3]])), int(base["res"][words[3]][owner]), words, 4)
		"deck":
			var deck_of: int = run.player(words[2])
			_expect(run, "%s deck" % words[2], game.players[deck_of].deck.size(), int(base["deck"][deck_of]), words, 3)
		"hand":
			var hand_of: int = run.player(words[2])
			_expect(run, "%s hand" % words[2], run.hand_size(hand_of), int(base["hand"][hand_of]), words, 3)
		"infra":
			var infra_of: int = run.player(words[2])
			_expect(run, "%s Infrastructure" % words[2], game.players[infra_of].infrastructure.size(), int(base["infra"][infra_of]), words, 3)
		"units":
			var units_of: int = run.player(words[2])
			_expect(run, "%s units" % words[2], game.players[units_of].units().size(), int(base["units"][units_of]), words, 3)
		"refuse":
			var refuse_of: int = run.player(words[2])
			_expect(run, "%s Refuse Pile" % words[2], game.players[refuse_of].refuse_pile.size(), int(base["refuse"][refuse_of]), words, 3)
		"tok":
			var tok_of: int = run.player(words[2])
			_expect(run, "%s %s tokens" % [words[2], words[3]], run.tokens_of(tok_of, words[3]), int(base["tok"].get("%d|%s" % [tok_of, words[3]], 0)), words, 4)
		"tokstat":
			# "= tokstat me T-08 4/4": that player has a token of that id with those stats
			var stat_owner: int = run.player(words[2])
			var any_match: bool = false
			var seen_stats: Array[String] = []
			for token: CardInstance in game.players[stat_owner].field:
				if token.data.id == words[3] and token.is_token():
					var stats_now: String = "%d/%d" % [game.get_attack(token), game.get_defense(token)]
					seen_stats.append(stats_now)
					if stats_now == words[4]:
						any_match = true
			if not any_match:
				run.fail("%s has no %s token that is %s (found: %s)" % [words[2], words[3], words[4], ", ".join(seen_stats)])
		"restotal":
			# "= restotal opp -2": the four resources together (Contracts are not resources)
			var total_owner: int = run.player(words[2])
			var now_total: int = 0
			var start_total: int = 0
			for word: String in ["iron", "redtape", "ingredient", "garbage"]:
				now_total += run.res(total_owner, int(RES_WORDS[word]))
				start_total += int(base["res"][word][total_owner])
			_expect(run, "%s resources" % words[2], now_total, start_total, words, 3)
		"cantarget", "notarget":
			# "= notarget M1 opp": that player's cards cannot target it
			var aimed: CardInstance = run.inst(words[2])
			if aimed != null:
				var allowed: bool = game.can_be_targeted_by(aimed, run.player(words[3]))
				if allowed != (words[1] == "cantarget"):
					run.fail("%s %s target %s, the text says the opposite" % [words[3], "can" if allowed else "cannot", words[2]])
		"oneunit":
			# "= oneunit 2": exactly one unit on the board took that much damage (or died of it) and no other was touched
			var hurt_units: int = 0
			var others: int = 0
			for index: int in range(2):
				for unit: CardInstance in game.players[index].units():
					if unit.damage == int(words[2]):
						hurt_units += 1
					elif unit.damage != 0:
						others += 1
			var died: int = int(base["units"][0]) + int(base["units"][1]) - game.players[0].units().size() - game.players[1].units().size()
			if hurt_units + died != 1 or others != 0:
				run.fail("%d units carry %s damage, %d died, %d carry other damage: the text says exactly one unit takes it" % [hurt_units, words[2], died, others])
		"tokkw":
			# "= tokkw me T-02 +hustle": every token of that id on that side has (or lacks) the keyword
			var kw_owner: int = run.player(words[2])
			var counted: int = 0
			for token: CardInstance in game.players[kw_owner].field:
				if token.data.id != words[3] or not token.is_token():
					continue
				counted += 1
				var token_has: bool = game.unit_has_keyword(token, int(KW_WORDS[words[4].substr(1)]) as CardEnums.Keyword)
				if token_has != words[4].begins_with("+"):
					run.fail("a %s token %s %s, the text says %s" % [words[3], "has" if token_has else "lacks", words[4].substr(1), "it should have it" if words[4].begins_with("+") else "it should not"])
			if counted == 0:
				run.fail("no %s token to check" % words[3])
		"hurt", "unhurt":
			var harmed: CardInstance = run.inst(words[2])
			if harmed != null:
				var touched: bool = harmed.damage > 0 or str(run.zone_of(harmed)[0]) != "field"
				if touched != (words[1] == "hurt"):
					run.fail("%s is %s, the text says %s" % [words[2], "damaged or gone" if touched else "untouched", words[1]])
		"produces":
			# "= produces N B": the Paths of energy the Infrastructure under test can make
			var made_paths: Array[int] = []
			for path: Affinity.Type in run.data.produced_paths():
				made_paths.append(int(path))
			made_paths.sort()
			var want_paths: Array[int] = []
			for index: int in range(2, words.size()):
				want_paths.append(int(PATH_WORDS[words[index]]))
			want_paths.sort()
			if made_paths != want_paths:
				run.fail("it produces %s, the text says %s" % [str(made_paths), str(want_paths)])
		"hpeither":
			# "= hpeither me +5 -1": one of two changes (an item that may backfire)
			var either_who: int = run.player(words[2])
			var change: int = game.players[either_who].hp - int(base["hp"][either_who])
			if change != int(words[3]) and change != int(words[4]):
				run.fail("%s HP changed by %+d, the text says %s or %s" % [words[2], change, words[3], words[4]])
		"traps":
			var traps_of: int = run.player(words[2])
			if game.players[traps_of].traps.size() != int(words[3]):
				run.fail("%s has %d set traps, expected %d" % [words[2], game.players[traps_of].traps.size(), int(words[3])])
		"pool":
			var pool_of: int = run.player(words[2])
			if game.players[pool_of].pool.size() != int(words[3]):
				run.fail("%s has %d floating energy, the text says %d" % [words[2], game.players[pool_of].pool.size(), int(words[3])])
		"poolpath":
			var pool_owner: PlayerState = game.players[run.player(words[2])]
			var want_path: int = int(PATH_WORDS[words[3]])
			var have: int = 0
			for energy: int in pool_owner.pool:
				if energy == want_path:
					have += 1
			if have != int(words[4]):
				run.fail("%s has %d floating %s energy, the text says %d" % [words[2], have, words[3], int(words[4])])
		"exhinfra":
			# "= exhinfra me 3": how many of that player's Infrastructure are exhausted now (the energy paid so far this turn)
			var payer_state: PlayerState = game.players[run.player(words[2])]
			var tapped_count: int = payer_state.infrastructure.size() - payer_state.ready_infrastructure().size()
			if tapped_count != int(words[3]):
				run.fail("%s has %d exhausted Infrastructure, the text says %d (energy paid)" % [words[2], tapped_count, int(words[3])])
		"spent":
			if int(base.get("spent", -1)) != int(words[2]):
				run.fail("playing it exhausted %d Infrastructure, its cost is %d" % [int(base.get("spent", -1)), int(words[2])])
		"dmg":
			var hurt: CardInstance = run.inst(words[2])
			if hurt != null and hurt.damage != int(words[3]):
				run.fail("%s has %d damage, the text says %d" % [words[2], hurt.damage, int(words[3])])
		"dead", "alive", "gone", "inhand", "indeck", "inrefuse", "onfield", "intrap", "isinfra":
			var found: CardInstance = run.inst(words[2])
			if found == null:
				return
			var zone: Array = run.zone_of(found)
			var want_zone: String = {"dead": "refuse", "alive": "field", "gone": "gone", "inhand": "hand", "indeck": "deck", "inrefuse": "refuse",
				"onfield": "field", "intrap": "trap", "isinfra": "infra"}[words[1]]
			var okay: bool = str(zone[0]) == want_zone
			if words[1] == "dead" and found.is_token():
				okay = str(zone[0]) == "gone" or str(zone[0]) == "refuse"
			if words[1] == "dead" and str(zone[0]) != "field" and str(zone[0]) != "hand" and str(zone[0]) != "deck":
				okay = true
			if not okay:
				run.fail("%s is in '%s', the text says '%s'" % [words[2], str(zone[0]), words[1]])
			elif words.size() > 3 and int(zone[1]) != run.player(words[3]):
				run.fail("%s is on the other side: the text says %s" % [words[2], words[3]])
		"self":
			var self_zone: Array = run.zone_of(run.card)
			if str(self_zone[0]) != words[2]:
				run.fail("after that the card is in '%s', expected '%s'" % [str(self_zone[0]), words[2]])
			elif words.size() > 3 and int(self_zone[1]) != run.player(words[3]):
				run.fail("the card is on the other side: expected %s" % words[3])
		"stat":
			var unit: CardInstance = run.inst(words[2])
			if unit != null:
				var got: String = "%d/%d" % [game.get_attack(unit), game.get_defense(unit)]
				if got != words[3]:
					run.fail("%s is %s, the text says %s" % [words[2], got, words[3]])
		"atk":
			var atk_unit: CardInstance = run.inst(words[2])
			if atk_unit != null and game.get_attack(atk_unit) != int(words[3]):
				run.fail("%s has %d attack, the text says %d" % [words[2], game.get_attack(atk_unit), int(words[3])])
		"def":
			var def_unit: CardInstance = run.inst(words[2])
			if def_unit != null and game.get_defense(def_unit) != int(words[3]):
				run.fail("%s has %d defense, the text says %d" % [words[2], game.get_defense(def_unit), int(words[3])])
		"kw":
			var kw_unit: CardInstance = run.inst(words[2])
			if kw_unit == null:
				return
			for index: int in range(3, words.size()):
				var word: String = words[index]
				var has: bool = game.unit_has_keyword(kw_unit, int(KW_WORDS[word.substr(1)]) as CardEnums.Keyword)
				if has != word.begins_with("+"):
					run.fail("%s %s %s, the text says %s" % [words[2], "has" if has else "does not have", word.substr(1), "it should" if word.begins_with("+") else "it should not"])
		"buffs":
			var buffed: CardInstance = run.inst(words[2])
			if buffed != null and buffed.buffs != int(words[3]):
				run.fail("%s has %d buffs, the text says %d" % [words[2], buffed.buffs, int(words[3])])
		"exh", "ready":
			var tapped: CardInstance = run.inst(words[2])
			if tapped != null and tapped.exhausted != (words[1] == "exh"):
				run.fail("%s is %s, the text says %s" % [words[2], "exhausted" if tapped.exhausted else "ready", words[1]])
		"attached":
			var tool_card: CardInstance = run.inst(words[2])
			var host: CardInstance = run.inst(words[3]) if words[3] != "none" else null
			if tool_card != null and tool_card.attached_to != (host.uid if host != null else 0):
				run.fail("%s is not attached to %s" % [words[2], words[3]])
		"canattack", "cantattack":
			var fighter: CardInstance = run.inst(words[2])
			if fighter != null:
				var able: bool = false
				for candidate: CardInstance in game.possible_attackers(int(run.zone_of(fighter)[1])):
					if candidate == fighter:
						able = true
				# possible_attackers is asked in MAIN1 too: readiness is what matters
				if able != (words[1] == "canattack"):
					run.fail("%s %s attack, the text says the opposite" % [words[2], "can" if able else "cannot"])
		"canblock", "cantblock":
			var blocker: CardInstance = run.inst(words[2])
			var attacker: CardInstance = run.inst(words[3])
			if blocker != null and attacker != null:
				var may: bool = CombatResolver.can_block(game, attacker, blocker) and CombatResolver._can_ever_block(game, blocker)
				if may != (words[1] == "canblock"):
					run.fail("%s %s block %s, the text says the opposite" % [words[2], "can" if may else "cannot", words[3]])
		"targets":
			# "= targets 0 U" : the legal choices of the card's play/enter target number 0, while it is in hand
			var legal: Array[int] = game.legal_play_targets(run.me, run.card.uid, int(words[2]))
			legal.sort()
			var want: Array[int] = _names_to_uids(run, words, 3)
			if legal != want:
				run.fail("target %s offers [%s], the text says [%s]" % [words[2], _uid_names(run, legal), _uid_names(run, want)])
		"acttargets":
			# "= acttargets 0 0 U" : activated ability number, target number, names (the card is on the field)
			var holder: CardInstance = run.card
			var from: int = 2
			if words[2].begins_with("@"):
				holder = run.inst(words[2].substr(1))
				from = 3
			var attach: bool = words[from] == "attach"
			var ability_index: int = _activated_index(holder.data, 0 if attach else int(words[from]), attach)
			if ability_index < 0:
				run.fail("no such ability to read targets from")
				return
			var ability: CardAbility = holder.data.abilities()[ability_index]
			var decl_index: int = int(words[from + 1])
			if decl_index >= ability.targets.size():
				run.fail("the ability declares no target %d" % decl_index)
				return
			var ctx: AbilityContext = game.activation_context(int(run.zone_of(holder)[1]), holder, ability)
			var offered: Array[int] = TargetResolver.legal_targets(ability.targets[decl_index], ctx)
			offered.sort()
			var wanted: Array[int] = _names_to_uids(run, words, from + 2)
			if offered != wanted:
				run.fail("the ability's target offers [%s], the text says [%s]" % [_uid_names(run, offered), _uid_names(run, wanted)])
		"costfor":
			# "= costfor opp spell 2": what a blank card of that type (base cost 1) costs that player now
			var payer: int = run.player(words[2])
			var types: Dictionary = {"spell": CardEnums.CardType.SPELL, "unit": CardEnums.CardType.UNIT, "tool": CardEnums.CardType.TOOL, "wonder": CardEnums.CardType.WONDER, "trap": CardEnums.CardType.TRAP}
			var probe: CardData = mk("probe", types[words[3]] as CardEnums.CardType, 1, 1, 1)
			var cost: int = game.generic_cost_for(payer, probe)
			if cost != int(words[4]):
				run.fail("a 1-cost %s costs %s %d, the text says %d" % [words[3], words[2], cost, int(words[4])])
		"costcut":
			# Dec 3 (Part B): "= costcut me 1 card G-08": that card's generic cost for that player is its printed one less 1
			# (0 = unchanged). The card must have that much generic cost to cut, or the check proves nothing.
			var cutter: int = run.player(words[2])
			var cut_made: Dictionary = _make_data(run, words, 4)
			var cut_data: CardData = cut_made["data"] as CardData
			if cut_data != null:
				var now_cost: int = game.generic_cost_for(cutter, cut_data)
				var cut: int = int(words[3])
				if cut > 0 and cut_data.generic_cost < cut:
					run.fail("%s has %d generic cost: nothing to cut %d from" % [cut_data.id, cut_data.generic_cost, cut])
				elif cut_data.generic_cost - now_cost != cut:
					run.fail("%s costs %d generic (printed %d): %d less, the text says %d less" % [cut_data.id, now_cost, cut_data.generic_cost, cut_data.generic_cost - now_cost, cut])
		"mycost":
			# "= mycost 1": what the card under test costs in all (generic + pips) while in hand
			var total: int = game.generic_cost_for(run.me, run.data, run.card) + game.pips_for(run.me, run.data, run.card).size()
			if total != int(words[2]):
				run.fail("the card costs %d here, the text says %d" % [total, int(words[2])])
		"over":
			if not game.is_over():
				run.fail("the game is not over")
		"notover":
			if game.is_over():
				run.fail("the game ended")
		"choices":
			if game.choice_requests.size() != int(words[2]):
				run.fail("%d choices are waiting, expected %d" % [game.choice_requests.size(), int(words[2])])
		"drops":
			# "= drops me 2": Infrastructure plays allowed this turn
			var dropper: int = run.player(words[2])
			var held: CardInstance = GameFactory.add_to_hand(game, dropper, CardBuilder.infra(P.BEEFCAKE))
			var count: int = 0
			var guard: int = 0
			while game.can_play_infrastructure(dropper, held.uid) and guard < 5:
				guard += 1
				game.play_infrastructure(dropper, held.uid)
				count += 1
				held = GameFactory.add_to_hand(game, dropper, CardBuilder.infra(P.BEEFCAKE))
			game.players[dropper].hand.erase(held)
			if count != int(words[3]):
				run.fail("%s may play %d Infrastructure this turn, the text says %d" % [words[2], count, int(words[3])])
		_:
			run.fail("unknown check '%s'" % words[1])


# ---- what must hold after anything ---------------------------------------------------------------------------------------------------


static func invariants(run: Run, tag: String) -> void:
	var game: GameState = run.game
	run.where = tag
	if not game.choice_requests.is_empty() or not game.peek_requests.is_empty():
		run.fail("a choice or Peek is still waiting (stuck targeting)")
	if game.trigger_depth != 0 or game.defer_state_checks != 0:
		run.fail("the engine is still mid-resolution (trigger depth %d, deferred checks %d)" % [game.trigger_depth, game.defer_state_checks])
	var seen: Dictionary = {}
	for index: int in range(2):
		var owner: PlayerState = game.players[index]
		if owner.hp > owner.max_hp:
			run.fail("player %d has %d HP, over the maximum of %d" % [index, owner.hp, owner.max_hp])
		for kind: int in RES_WORDS.values():
			if owner.count_resource(kind as ResourceKind.Kind) < 0:
				run.fail("a negative resource count")
		var zones: Dictionary = {"field": owner.field, "hand": owner.hand, "deck": owner.deck, "refuse": owner.refuse_pile, "traps": owner.traps,
			"infra": owner.infrastructure, "resources": owner.resources, "tokens": owner.tokens}
		for zone_name: Variant in zones.keys():
			for held: CardInstance in zones[zone_name] as Array[CardInstance]:
				if held == null:
					run.fail("a null card in player %d's %s" % [index, str(zone_name)])
					continue
				if seen.has(held.uid):
					run.fail("%s is in two places (%s and %s)" % [held.data.id, str(seen[held.uid]), str(zone_name)])
				seen[held.uid] = zone_name
		if not game.is_over():
			for unit: CardInstance in owner.units():
				if game.get_defense(unit) <= 0:
					run.fail("%s is on the field with %d defense" % [unit.data.id, game.get_defense(unit)])
				elif unit.damage >= game.get_defense(unit) and not game.unit_has_keyword(unit, KW.UNBREAKABLE) and game.turn > unit.protected_until_turn:
					run.fail("%s is on the field with lethal damage (%d of %d)" % [unit.data.id, unit.damage, game.get_defense(unit)])
			for tool_card: CardInstance in owner.tools():
				if tool_card.attached_to != 0 and game.find_permanent(tool_card.attached_to) == null:
					run.fail("%s is attached to a unit that is gone" % tool_card.data.id)
	if not game.is_over():
		if game.phase != GameState.Phase.COMBAT and game.combat_step != GameState.CombatStep.NONE:
			run.fail("a combat step is open outside combat")
		if game.awaiting_player() < 0:
			run.fail("nobody is to act: a softlock")
		elif game.legal_actions().is_empty():
			run.fail("the player to act has no legal action: a softlock")


# ---- a card's cases -------------------------------------------------------------------------------------------------------------------


static func _zone_after_play(data: CardData) -> String:
	match data.type:
		CardEnums.CardType.SPELL:
			return "refuse"
		CardEnums.CardType.TRAP:
			return "trap"
		CardEnums.CardType.INFRASTRUCTURE:
			return "infra"
	return "field"


## Runs one case of a card's entry in `seat`. Returns the failures (empty: it passed).
static func run_case(data: CardData, entry: Dictionary, case: Dictionary, seat: int) -> Array[String]:
	var run: Run = board(seat)
	run.data = data
	for line: Variant in case.get("setup", []) as Array:
		step(run, str(line))
	var token_card: bool = (data.is_token or data.is_resource() or data.type == CardEnums.CardType.TOKEN) and not bool(entry.get("from_hand", false))
	if bool(case.get("no_card", false)):
		run.card = null
	elif not token_card:
		run.card = GameFactory.add_to_hand(run.game, run.me, data)
	elif data.is_unit():
		# a unit token under test stands on my field, ready
		run.card = run.game.create_token(run.me, data)
		if run.card != null:
			run.card.just_arrived = false
	run.base = run.snapshot()
	run.base["spent"] = -1
	var auto: bool = bool(case.get("auto", true))
	var first_play_done: bool = false
	for line: Variant in case.get("do", []) as Array:
		var events_before: int = run.game.events.size()
		step(run, str(line))
		if run.game.events.size() - events_before > EVENT_FLOOD:
			run.where = str(line)
			run.fail("%d game events from one step: a loop" % (run.game.events.size() - events_before))
		if run.played and not first_play_done:
			first_play_done = true
			if auto and not str(line).begins_with("noplay"):
				run.where = "after playing it"
				var want_cost: int = int(case.get("cost", entry.get("cost", data.energy_value())))
				if int(run.base["spent"]) != want_cost:
					run.fail("playing it exhausted %d Infrastructure, its cost is %d" % [int(run.base["spent"]), want_cost])
				var want_zone: String = str(case.get("zone", entry.get("zone", _zone_after_play(data))))
				var zone: Array = run.zone_of(run.card)
				if want_zone != "any" and str(zone[0]) != want_zone:
					run.fail("after it is played the card is in '%s', expected '%s'" % [str(zone[0]), want_zone])
		invariants(run, str(line))
		if run.fails.size() > 12:
			break
	# nothing broken afterwards: two full turns each pass without a hitch
	if run.fails.is_empty() and bool(case.get("soak", true)):
		for turn: int in range(4):
			if run.game.is_over():
				break
			_pass_turn(run)
			invariants(run, "turn %d afterwards" % (turn + 1))
			if not run.fails.is_empty():
				break
	return run.fails


## Every case of a card in both seats: [{"case", "seat", "fails"}].
static func run_card(data: CardData, entry: Dictionary, seats: Array = [0, 1]) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var cases: Array = entry.get("cases", []) as Array
	for index: int in range(cases.size()):
		for seat: Variant in seats:
			var case: Dictionary = cases[index] as Dictionary
			results.append({"case": str(case.get("name", "case %d" % (index + 1))), "seat": int(seat), "fails": run_case(data, entry, case, int(seat))})
	return results


## The interaction pass: name -> {"about", "card" (optional: the card that is SELF, in my hand), "setup", "do"}.
static func interactions() -> Dictionary:
	return _named("res://tools/card_audit/interactions.json", false)


## The items: id -> {"cases"} (tools/card_audit/items.json), each case run like a scenario. Keys that start with "_rule" are the
## rules about items themselves (once a battle; the Extra Pocket).
static func items() -> Dictionary:
	return _named("res://tools/card_audit/items.json", true)


static func _named(path: String, keep_rules: bool) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var result: Dictionary = {}
	if parsed is Dictionary:
		for name: Variant in (parsed as Dictionary).keys():
			if not str(name).begins_with("_") or (keep_rules and str(name).begins_with("_rule")):
				result[str(name)] = (parsed as Dictionary)[name]
	return result


## One interaction scenario in `seat`: the same board, steps and checks as a card's case, with no cost or zone check of its own.
static func run_scenario(scenario: Dictionary, seat: int) -> Array[String]:
	var data: CardData = null
	if scenario.has("card"):
		data = load("res://data/cards/%s.tres" % str(scenario["card"])) as CardData
	if data == null:
		data = mk("none", CardEnums.CardType.SPELL, 0, 0, 0)
	var case: Dictionary = scenario.duplicate()
	case["auto"] = false
	if not scenario.has("card"):
		case["no_card"] = true
	return run_case(data, {"from_hand": true}, case, seat)


# ---- keywords, checked against the glossary ---------------------------------------------------------------------------------------------


## The keyword list the TEXT gives (the entry's "kw") against the card's data, then each keyword's behaviour (and, for Hustle and
## Overtime, the behaviour of a unit without it). Unit cards only. Returns failures.
static func keyword_checks(data: CardData, entry: Dictionary, seat: int) -> Array[String]:
	var fails: Array[String] = []
	var want: Array[String] = []
	for word: Variant in entry.get("kw", []) as Array:
		want.append(str(word))
	want.sort()
	var have: Array[String] = []
	for keyword: CardEnums.Keyword in data.keywords:
		for word: Variant in KW_WORDS.keys():
			if int(KW_WORDS[word]) == int(keyword):
				have.append(str(word))
	have.sort()
	if want != have:
		fails.append("keywords: the text gives [%s], the card has [%s]" % [", ".join(want), ", ".join(have)])
	if not data.is_unit() or bool(entry.get("skip_kw_behaviour", false)):
		return fails
	var has: Callable = func(word: String) -> bool: return have.has(word)
	# Hustle: can attack the turn it arrives
	var run: Run = _kw_board(data, seat, true)
	var can_now: bool = run.game.possible_attackers(run.me).has(run.card)
	var should: bool = bool(has.call("hustle")) and not bool(has.call("wallflower")) and not bool(entry.get("cant_attack", false))
	if can_now != should:
		fails.append("Hustle: on the turn it arrives it %s attack" % ("can" if can_now else "cannot"))
	# Wallflower: never attacks
	run = _kw_board(data, seat, false)
	var can_later: bool = run.game.possible_attackers(run.me).has(run.card)
	if can_later == (bool(has.call("wallflower")) or bool(entry.get("cant_attack", false))):
		fails.append("Wallflower: a ready one %s attack" % ("can" if can_later else "cannot"))
	var attack: int = run.game.get_attack(run.card)
	if can_later:
		# Overtime: attacking does not exhaust it. Nourish: its damage heals. Elusive / Flying: who may block.
		var hp_before: int = run.game.players[run.me].hp
		var foe_before: int = run.game.players[run.opp].hp
		step(run, "attack SELF")
		if run.card.exhausted == bool(has.call("overtime")):
			fails.append("Overtime: after attacking it is %s" % ("exhausted" if run.card.exhausted else "ready"))
		var hit: int = foe_before - run.game.players[run.opp].hp
		var twice: int = 2 if bool(has.call("one_two_punch")) else 1
		if hit != attack * twice:
			fails.append("unblocked, it dealt %d to the opponent with %d attack" % [hit, attack])
		var healed: int = run.game.players[run.me].hp - hp_before
		if healed != (hit if bool(has.call("nourish")) else 0):
			fails.append("Nourish: it dealt %d and its controller gained %d" % [hit, healed])
		fails.append_array(run.fails)
		# blocked by a 0/1 wall: Bulldoze carries the rest over; Toxic kills a big wall
		run = _kw_board(data, seat, false)
		var blockable: bool = not bool(has.call("elusive")) and not bool(has.call("flying"))
		var wall: CardInstance = run.inst("E1")
		var wall_ok: bool = CombatResolver.can_block(run.game, run.card, wall)
		if wall_ok != blockable:
			fails.append("%s: a ground unit %s block it" % ["Elusive" if bool(has.call("elusive")) else "Flying", "can" if wall_ok else "cannot"])
		var flyer: CardInstance = run.inst("EF")
		var swatter: CardInstance = run.inst("ES")
		if CombatResolver.can_block(run.game, run.card, flyer) == bool(has.call("elusive")):
			fails.append("Elusive: a flying unit %s block it" % ("can" if not bool(has.call("elusive")) else "cannot"))
		if CombatResolver.can_block(run.game, run.card, swatter) == bool(has.call("elusive")):
			fails.append("Elusive: a Swat unit %s block it" % ("can" if not bool(has.call("elusive")) else "cannot"))
		if blockable and attack >= 2:
			var foe_hp: int = run.game.players[run.opp].hp
			step(run, "attack SELF | EW1>SELF")
			var through: int = foe_hp - run.game.players[run.opp].hp
			var carried: int = (attack - 1) if bool(has.call("bulldoze")) else 0
			if bool(has.call("one_two_punch")) and bool(has.call("bulldoze")):
				carried = attack - 1 + attack
			if through != carried:
				fails.append("Bulldoze: blocked by a 0/1 with %d attack, %d went through" % [attack, through])
			fails.append_array(run.fails)
		if blockable and attack >= 1:
			run = _kw_board(data, seat, false)
			step(run, "attack SELF | EB>SELF")
			var big_dead: bool = str(run.zone_of(run.inst("EB"))[0]) != "field"
			if big_dead != bool(has.call("toxic")):
				fails.append("Toxic: a 0/20 blocker it damaged is %s" % ("destroyed" if big_dead else "still there"))
			fails.append_array(run.fails)
			# Sucker Punch: against a 9/1 blocker it strikes first and takes nothing
			run = _kw_board(data, seat, false)
			step(run, "attack SELF | EG>SELF")
			var unhurt: bool = str(run.zone_of(run.card)[0]) == "field" and run.card.damage == 0
			var first: bool = bool(has.call("sucker_punch")) or bool(has.call("one_two_punch"))
			if unhurt != (first or bool(has.call("unbreakable")) and false):
				if not (bool(has.call("unbreakable")) and not first and str(run.zone_of(run.card)[0]) == "field"):
					fails.append("Sucker Punch: blocked by a 9/1 it %s" % ("took no damage" if unhurt else "was hurt"))
			fails.append_array(run.fails)
	# Swat / Flying as a blocker: may it block a flyer?
	run = _kw_board(data, seat, false)
	var blocks_flyer: bool = CombatResolver.can_block(run.game, run.inst("EF"), run.card) and CombatResolver._can_ever_block(run.game, run.card)
	var should_block: bool = (bool(has.call("swat")) or bool(has.call("flying"))) and not bool(entry.get("cant_block", false))
	if blocks_flyer != should_block:
		fails.append("Swat: it %s block a flying unit" % ("can" if blocks_flyer else "cannot"))
	var blocks_ground: bool = CombatResolver.can_block(run.game, run.inst("E1"), run.card) and CombatResolver._can_ever_block(run.game, run.card)
	if blocks_ground == bool(entry.get("cant_block", false)):
		fails.append("blocking: it %s block a ground unit" % ("can" if blocks_ground else "cannot"))
	# Untouchable: the opponent's cards cannot target it, its controller's can
	if run.game.can_be_targeted_by(run.card, run.opp) == bool(has.call("untouchable")):
		fails.append("Untouchable: the opponent %s target it" % ("can" if not bool(has.call("untouchable")) else "cannot"))
	if not run.game.can_be_targeted_by(run.card, run.me):
		fails.append("Untouchable: its own controller cannot target it")
	# Unbreakable: damage and destroy effects do not destroy it; Shred does
	run.game.deal_damage_to_unit(0, run.card, 50)
	run.game.check_state()
	var survived: bool = str(run.zone_of(run.card)[0]) == "field"
	if survived != bool(has.call("unbreakable")):
		fails.append("Unbreakable: after 50 damage it is %s" % ("still on the field" if survived else "destroyed"))
	run = _kw_board(data, seat, false)
	run.game.destroy_card(run.card)
	run.game.check_state()
	survived = str(run.zone_of(run.card)[0]) == "field"
	if survived != bool(has.call("unbreakable")):
		fails.append("Unbreakable: after a destroy effect it is %s" % ("still on the field" if survived else "destroyed"))
	if bool(has.call("unbreakable")):
		run.game.shred_card(run.card)
		run.game.check_state()
		if str(run.zone_of(run.card)[0]) == "field":
			fails.append("Unbreakable: Shred did not remove it")
	return fails


## A bare board for keyword checks: the unit alone on my side (fresh from hand when `arriving`), on theirs E1 2/2, a 0/1 wall EW1,
## a 0/20 wall EB, a 9/1 EG, a flyer EF and a Swat unit ES; plenty of HP.
static func _kw_board(data: CardData, seat: int, arriving: bool) -> Run:
	var run: Run = board(seat)
	run.data = data
	for index: int in range(2):
		run.game.players[index].field.clear()
		run.game.players[index].hp = 40
		run.game.players[index].max_hp = 99
		run.game.players[index].traps.clear()
	run.card = GameFactory.add_to_field(run.game, run.me, data, not arriving)
	if data.is_token:
		run.card.token_override = true
	run.card.entered_turn = run.game.turn if arriving else 0
	run.names["E1"] = GameFactory.add_to_field(run.game, run.opp, mk("E1", CardEnums.CardType.UNIT, 2, 2, 2))
	run.names["EW1"] = GameFactory.add_to_field(run.game, run.opp, mk("EW1", CardEnums.CardType.UNIT, 1, 0, 1))
	run.names["EB"] = GameFactory.add_to_field(run.game, run.opp, mk("EB", CardEnums.CardType.UNIT, 1, 0, 20))
	run.names["EG"] = GameFactory.add_to_field(run.game, run.opp, mk("EG", CardEnums.CardType.UNIT, 1, 9, 1))
	run.names["EF"] = GameFactory.add_to_field(run.game, run.opp, mk("EF", CardEnums.CardType.UNIT, 1, 1, 1, P.NEUTRAL, [KW.FLYING]))
	run.names["ES"] = GameFactory.add_to_field(run.game, run.opp, mk("ES", CardEnums.CardType.UNIT, 1, 1, 1, P.NEUTRAL, [KW.SWAT]))
	run.base = run.snapshot()
	return run


# ---- the AI's turn with the card ----------------------------------------------------------------------------------------------------


## The real AI takes a turn on the standard board with the card in hand. {"played": bool, "fails": [...], "actions": int}.
static func ai_turn(data: CardData, entry: Dictionary) -> Dictionary:
	var run: Run = board(1)
	run.data = data
	for line: Variant in entry.get("ai_setup", []) as Array:
		step(run, str(line))
	if data.is_token or data.is_resource() or data.type == CardEnums.CardType.TOKEN:
		return {"played": false, "fails": [] as Array[String], "actions": 0, "skipped": true}
	run.card = GameFactory.add_to_hand(run.game, 1, data)
	run.base = run.snapshot()
	var ai: AIPlayer = AIPlayer.new()
	var game: GameState = run.game
	var start_turn: int = game.turn
	var actions: int = 0
	var played: bool = false
	while game.turn == start_turn and not game.is_over() and actions < STEP_CAP:
		var acting: int = game.awaiting_player()
		var action: GameAction = null
		if acting == 1:
			action = ai.choose_action(game)
		else:
			# the other seat only ever answers blocks and choices here: it passes
			action = GameAction.pass_phase(acting)
			if game.phase == GameState.Phase.COMBAT and game.combat_step == GameState.CombatStep.DECLARE_BLOCKERS:
				action = GameAction.make(GameAction.Type.DECLARE_BLOCKERS, acting)
			if game.pending_toss > 0 or not game.choice_requests.is_empty() or not game.peek_requests.is_empty():
				action = null
		actions += 1
		if action == null:
			settle(run)
			if game.pending_toss > 0:
				var uids: Array[int] = []
				for i: int in range(game.pending_toss):
					uids.append(game.players[game.active].hand[i].uid)
				game.toss_for_hand_size(game.active, uids)
			continue
		if not game.apply_action(action):
			run.fail("the AI chose an action the game refused: %s" % action.describe())
			break
		if not played and str(run.zone_of(run.card)[0]) != "hand":
			played = true
		invariants(run, "AI action %d (%s)" % [actions, action.describe()])
		if not run.fails.is_empty():
			break
	if actions >= STEP_CAP:
		run.fail("the AI's turn took %d actions and did not end: a loop" % actions)
	return {"played": played, "fails": run.fails, "actions": actions, "skipped": false}
