class_name GearAudit
extends RefCounted
## Dec 3 (Part B): the equipment audit. Every piece of equipment in the game (the main game's and the draft pool's, all slots) is
## worn in a short scripted fight and checked against an expectation WRITTEN FROM ITS TEXT (`tools/card_audit/gear.json`):
##   - "start": what a real duel looks like when it begins with the piece worn, against the same duel without it
##       maxhp +2 | starthp +2 (HP over the maximum) | opening +1 (opening hand) | drawn1 +1 (extra cards drawn by the first main
##       phase, the opening hand apart) | drawn2 +1 (extra cards at the start of the second turn; drawn3, drawn4) | seetop |
##       hand1 +0 | refuse1 +1 |
##       maxhand +2 | res iron 2 | opphp -1 | heal 4 (from 10 HP under the maximum) | first | itemuses 2 | playcap 1
##   - "cases": steps and checks in the card audit's own language on its standard board, with the piece worn by "me"
##       (the `gear <id> ...` step; `= costcut me 1 card G-08` compares a card's generic cost with its printed one).
##   - "outside": a piece that works outside battle (walking speed, XP, hazards): the number its text names against its rule.
## Entries named "_stack_*" wear several pieces at once ("gear": [ids]). Both seats are run.
##   bash tools/card_audit/run.sh --only="^E-"        python tools/card_audit/report.py

const EXPECTED: String = "res://tools/card_audit/gear.json"
const KIND := ResourceKind.Kind

static var _pieces: Dictionary = {}
static var _expected: Dictionary = {}


## Every piece of equipment by id: the main game's catalogue and the draft pool.
static func pieces() -> Dictionary:
	if not _pieces.is_empty():
		return _pieces
	var content: ContentSet = ContentLibrary.load_all()
	for piece: EquipmentData in GearCatalog.all_pieces(content):
		if piece != null:
			_pieces[piece.id] = piece
	for piece: EquipmentData in DraftEngine.equipment_pool(content):
		if piece != null and not _pieces.has(piece.id):
			_pieces[piece.id] = piece
	return _pieces


static func piece(id: String) -> EquipmentData:
	return pieces().get(id) as EquipmentData


## Sources registered under a name for the `gear` step and the start checks (the encounter rules of `RulesAudit`).
static var extra: Dictionary = {}


## A piece of equipment by id, or a registered source.
static func source(id: String) -> ModifierSource:
	if extra.has(id):
		return extra[id] as ModifierSource
	return piece(id)


static func expected() -> Dictionary:
	if _expected.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(EXPECTED))
		if parsed is Dictionary:
			for id: Variant in (parsed as Dictionary).keys():
				if not str(id).begins_with("_about"):
					_expected[str(id)] = (parsed as Dictionary)[id]
		else:
			push_error("gear audit: %s is not valid JSON" % EXPECTED)
	return _expected


static func reload() -> void:
	_expected = {}


## The pieces an entry wears: its own id, or its "gear" list (the stacking entries).
static func worn(id: String, entry: Dictionary) -> Array[ModifierSource]:
	var result: Array[ModifierSource] = []
	var ids: Array = entry.get("gear", [id]) as Array
	for each: Variant in ids:
		var found: ModifierSource = source(str(each))
		if found != null:
			result.append(found)
	return result


## Everything an entry claims, in `seat`. Returns the failures.
static func run_entry(id: String, entry: Dictionary, seat: int) -> Array[String]:
	var fails: Array[String] = []
	var gear: Array[ModifierSource] = worn(id, entry)
	var ids: Array = entry.get("gear", [id]) as Array
	if gear.size() != ids.size():
		fails.append("no such piece of equipment: %s" % str(ids))
		return fails
	for line: Variant in entry.get("start", []) as Array:
		var problem: String = start_check(gear, str(line), seat)
		if problem != "":
			fails.append("[start: %s] %s" % [str(line), problem])
	for line: Variant in entry.get("outside", []) as Array:
		var problem: String = outside_check(gear, str(line))
		if problem != "":
			fails.append("[outside: %s] %s" % [str(line), problem])
	var cases: Array = entry.get("cases", []) as Array
	for index: int in range(cases.size()):
		var case: Dictionary = (cases[index] as Dictionary).duplicate()
		var setup: Array = ["gear " + " ".join(PackedStringArray(ids))]
		setup.append_array(case.get("setup", []) as Array)
		case["setup"] = setup
		for line: String in CardAudit.run_scenario(case, seat):
			fails.append("case %d (%s): %s" % [index + 1, str(case.get("name", "")), line])
	return fails


# ---- a real duel, with and without the pieces ------------------------------------------------------------------------------------


## A deck of plain 1-cost units and Infrastructure (nothing in it does anything by itself).
static func plain_deck() -> Deck:
	var deck: Deck = Deck.new()
	for index: int in range(18):
		deck.cards.append(CardBuilder.infra(Affinity.Type.BEEFCAKE))
	for index: int in range(27):
		deck.cards.append(CardAudit.mk("plain", CardEnums.CardType.UNIT, 1, 1, 1))
	return deck


## A started duel: `seat` wears `gear`. `first` -1 = the game's own coin flip (or "always first"); `start_hp` -1 = full.
## `keep` false stops at the mulligan (the opening hands just dealt).
static func duel(gear: Array[ModifierSource], seat: int, first: int, seed_value: int = 11, start_hp: int = -1, keep: bool = true) -> GameState:
	var options: GameOptions = GameOptions.new()
	options.rng_seed = seed_value
	options.first_player = first
	var game: GameState = GameState.new(options)
	for index: int in range(2):
		var sources: Array[ModifierSource] = []
		if index == seat:
			sources.append_array(gear)
		var profile: PlayerProfile = PlayerProfile.new()
		profile.max_hp = 30  # a late hero: a new one has 10, and "Max HP -10" or a hit at 0 HP would hide what a piece does
		var setup: PlayerSetup = PlayerSetup.create(plain_deck(), profile, sources, "P%d" % index)
		if index == seat and start_hp >= 0:
			setup.starting_hp = start_hp
		game.add_player(setup)
	game.start()
	if keep:
		while game.stage == GameState.Stage.MULLIGAN:
			game.keep_hand(game.awaiting_player())
		CardAudit._to_main(game)
	return game


static func _delta(text: String) -> int:
	return int(text.trim_prefix("+"))


## One "start" claim: "" when it holds, else what the duel shows.
static func start_check(gear: Array[ModifierSource], line: String, seat: int) -> String:
	var words: PackedStringArray = line.split(" ", false)
	var none: Array[ModifierSource] = []
	var with: GameState = duel(gear, seat, seat)
	var bare: GameState = duel(none, seat, seat)
	var mine: PlayerState = with.players[seat]
	var plain: PlayerState = bare.players[seat]
	var opening: int = duel(gear, seat, seat, 11, -1, false).players[seat].hand.size() - duel(none, seat, seat, 11, -1, false).players[seat].hand.size()
	match words[0]:
		"maxhp":
			return _want("max HP", mine.max_hp - plain.max_hp, _delta(words[1]))
		"starthp":
			return _want("HP over the maximum at the start", mine.hp - mine.max_hp, _delta(words[1]))
		"maxhand":
			return _want("max hand size", mine.max_hand_size - plain.max_hand_size, _delta(words[1]))
		"opening":
			return _want("opening hand", opening, _delta(words[1]))
		"drawn1":
			return _want("extra cards drawn by the first main phase (the opening hand apart)", (plain.deck.size() - mine.deck.size()) - opening, _delta(words[1]))
		"hand1":
			return _want("extra cards in hand in the first main phase (the opening hand apart)", (mine.hand.size() - plain.hand.size()) - opening, _delta(words[1]))
		"refuse1":
			return _want("cards in the Refuse Pile in the first main phase", mine.refuse_pile.size() - plain.refuse_pile.size(), _delta(words[1]))
		"seetop":
			# Dec 3 sleeves (the Dealer's Visor): I may look at the top card of my deck, it is the card I draw next, and nobody else may
			if not with.sees_top_card(seat) or with.top_card_seen(seat) == null:
				return "the wearer may not look at the top card of their deck"
			if with.sees_top_card(1 - seat) or with.top_card_seen(1 - seat) != null:
				return "the other player may look at the top card of their deck too"
			if bare.sees_top_card(seat):
				return "the top card can be seen without the piece"
			var walker_top: CardAudit.Run = CardAudit.Run.new()
			walker_top.game = with
			walker_top.me = seat
			walker_top.opp = 1 - seat
			CardAudit._pass_turn(walker_top)
			var seen: CardInstance = with.top_card_seen(seat)
			CardAudit._pass_turn(walker_top)
			if seen == null or not with.players[seat].hand.has(seen):
				return "the card seen on top was not the card drawn next"
			return "" if with.top_card_seen(seat) != seen else "the top card did not change after the draw"
		"drawn2", "drawn3", "drawn4":
			# the extra cards at the start of my 2nd (3rd, 4th) turn: pass to the opponent's turn before it, count, pass once more
			var nth: int = int(words[0].trim_prefix("drawn"))
			var took: Array[int] = []
			for game: GameState in [with, bare]:
				var run: CardAudit.Run = CardAudit.Run.new()
				run.game = game
				run.me = seat
				run.opp = 1 - seat
				for _skip: int in range(2 * (nth - 1) - 1):
					CardAudit._pass_turn(run)
				var before: int = game.players[seat].deck.size() + game.players[seat].hand.size() + game.players[seat].refuse_pile.size()
				var deck_before: int = game.players[seat].deck.size()
				CardAudit._pass_turn(run)
				took.append(deck_before - game.players[seat].deck.size())
				if before != game.players[seat].deck.size() + game.players[seat].hand.size() + game.players[seat].refuse_pile.size():
					return "cards went missing over the turn"
			return _want("extra cards drawn at the start of turn %d" % nth, took[0] - took[1], _delta(words[1]))
		"res":
			var kind: KIND = int(CardAudit.RES_WORDS[words[1]]) as KIND
			return _want("%s at the start" % words[1], mine.count_resource(kind) - plain.count_resource(kind), int(words[2]))
		"opphp":
			return _want("the opponent's HP at the start", with.players[1 - seat].hp - bare.players[1 - seat].hp, _delta(words[1]))
		"heal":
			var low: int = plain.max_hp - 10
			var hurt_with: GameState = duel(gear, seat, seat, 11, low)
			var hurt_bare: GameState = duel(none, seat, seat, 11, low)
			return _want("HP gained when the duel starts (from 10 under the maximum)", hurt_with.players[seat].hp - hurt_bare.players[seat].hp, int(words[1]))
		"first":
			var seen_other: bool = false
			for seed_value: int in range(1, 13):
				if duel(gear, seat, -1, seed_value).first_player != seat:
					return "with seed %d the other player went first" % seed_value
				seen_other = seen_other or duel(none, seat, -1, seed_value).first_player != seat
			return "" if seen_other else "the coin flip never chose the other player without the piece either: the check proves nothing"
		"tok":
			# "tok 2": that many more token units on my field when the duel starts
			return _want("token units on the field at the start", _tokens(mine) - _tokens(plain), int(words[1]))
		"infra":
			return _want("Infrastructure in play at the start", mine.infrastructure.size() - plain.infrastructure.size(), int(words[1]))
		"summon":
			# "summon 2 1": every 2nd turn of mine, 1 token unit enters (never on the first turn unless it is every turn)
			var every: int = maxi(1, int(words[1]))
			var each_time: int = maxi(1, int(words[2]))
			var walker: CardAudit.Run = CardAudit.Run.new()
			walker.game = with
			walker.me = seat
			walker.opp = 1 - seat
			var start_tokens: int = _tokens(mine)
			if every > 1 and start_tokens != _tokens(plain):
				return "a token entered on the first turn"
			for turn: int in range(1, 2 * every + 1):
				var want_now: int = each_time * (turn / every)
				if _tokens(with.players[seat]) - (start_tokens if every > 1 else 0) != want_now:
					return "on my turn %d there are %d summoned units, the rule says %d (%d every %d turn(s))" % [turn, _tokens(with.players[seat]) - (start_tokens if every > 1 else 0), want_now, each_time, every]
				CardAudit._pass_turn(walker)
				CardAudit._pass_turn(walker)
			return ""
		"itemuses":
			return _want("uses of each item per duel", mine.item_uses_per_battle, int(words[1]))
		"playcap":
			return _want("non-Infrastructure cards allowed per turn", mine.non_infrastructure_play_cap, int(words[1]))
	return "unknown start check '%s'" % words[0]


static func _tokens(player: PlayerState) -> int:
	var count: int = 0
	for card: CardInstance in player.field:
		if card.data.is_unit() and card.is_token():
			count += 1
	return count


static func _want(what: String, got: int, want: int) -> String:
	return "" if got == want else "%s: %+d, the text says %+d" % [what, got, want]


## A piece that works outside battle: "speed 35" (walking speed %), "xp 15" (XP %), "immune" (roamers and hazards).
static func outside_check(gear: Array[ModifierSource], line: String) -> String:
	var words: PackedStringArray = line.split(" ", false)
	var kinds: Dictionary = {"speed": Modifier.Kind.OVERWORLD_SPEED_PERCENT, "xp": Modifier.Kind.XP_BONUS_PERCENT, "immune": Modifier.Kind.WORLD_IMMUNITY}
	if not kinds.has(words[0]):
		return "unknown outside check '%s'" % words[0]
	var total: int = 0
	for each: ModifierSource in gear:
		for modifier: Modifier in each.modifiers:
			if modifier.kind == int(kinds[words[0]]):
				total += modifier.value
	var want: int = int(words[1]) if words.size() > 1 else 1
	return "" if total == want else "%s: the rule says %d, the text says %d" % [words[0], total, want]
