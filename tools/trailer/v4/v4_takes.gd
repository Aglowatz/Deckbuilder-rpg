extends RefCounted
## Trailer V4 (Dec 31): the takes the finder searches for. Each take names its fixture (a campaign save with a legal deck), the
## encounter (the game's own, from the encounter catalog), the cards the lead-in bot keeps in hand, and a `try_<name>` function that is
## called at the start of every turn of the player: it returns {} when this is not the moment, or plays the take's turn with the same
## game actions the mouse makes on film and returns what happened.

## The V4 fixtures: a campaign save of the trailer's fixture set (`base`) with a deck of its own. `find.sh --mkfixture=<name>` builds
## one and checks the deck with the game's deck rules (size, copy caps for the save's level, Path limit, ownership).
const FIXTURES: Dictionary = {
	# Necrocrat first, Beefcake second: the hook (Unconscionable Contract, Yeet)
	"v4_hook": {"base": "necrocrat_four_zones", "name": "Paperwork and Protein", "deck": {
		"BAS-N": 13, "BAS-B": 6, "N-01": 3, "N-02": 3, "N-03": 1, "N-04": 2, "N-05": 1, "N-06": 2, "N-07": 1, "N-15": 2, "N-38": 2, "N-39": 1, "N-23": 1, "N-26": 1,
		"C-02": 1, "N-32": 1, "B-25": 2, "B-01": 2}},
	# the four Path decks: the progression model's level 11 reference deck of each Path, with the card the take shows
	"v4_beef": {"base": "beefcake_four_zones", "name": "Leg Day", "deck": {
		"BAS-B": 19, "B-01": 2, "B-03": 1, "B-05": 2, "B-06": 1, "B-09": 2, "B-10": 1, "B-11": 1, "B-12": 2, "B-15": 1, "B-16": 1, "B-21": 1, "B-22": 1, "B-23": 1, "B-24": 2,
		"B-25": 1, "B-29": 1, "B-32": 1, "B-34": 1, "B-35": 1, "B-36": 1, "C-02": 1, "C-08": 1}},
	"v4_gour": {"base": "gourmand_four_zones", "name": "Set Menu", "deck": {
		"BAS-G": 19, "C-02": 2, "G-01": 3, "G-05": 1, "G-06": 3, "G-07": 1, "G-08": 2, "G-10": 1, "G-12": 2, "G-13": 1, "G-16": 1, "G-17": 1, "G-18": 1, "G-20": 1, "G-22": 2,
		"G-23": 2, "G-34": 1, "G-27": 1}},
	"v4_ref": {"base": "refusemancer_four_zones", "name": "Bin Night", "deck": {
		"BAS-R": 19, "C-02": 2, "R-02": 2, "R-05": 2, "R-06": 3, "R-08": 3, "R-09": 1, "R-12": 2, "R-14": 2, "R-15": 1, "R-18": 1, "R-19": 1, "R-22": 2, "R-24": 1, "R-25": 1,
		"R-34": 1, "R-27": 1}},
	"v4_necro": {"base": "necrocrat_four_zones", "name": "Head Count", "deck": {
		"BAS-N": 19, "C-02": 1, "N-01": 3, "N-02": 3, "N-03": 1, "N-04": 2, "N-05": 1, "N-06": 1, "N-07": 1, "N-13": 1, "N-15": 3, "N-23": 2, "N-26": 1, "N-35": 1, "N-36": 1,
		"N-37": 1, "N-38": 2, "N-29": 1}},
	# Refusemancer first, Gourmand second: the crossover board (The Mother Heap, Recyc-lops, Landfill Leviathan)
	"v4_mix": {"base": "refusemancer_four_zones", "name": "Leftovers", "deck": {
		"BAS-R": 12, "BAS-G": 7, "R-36": 2, "GR-12": 1, "R-30": 1, "R-08": 3, "R-06": 3, "R-02": 2, "R-05": 2, "R-12": 2, "R-14": 2, "R-22": 2, "G-01": 3, "G-06": 2, "C-02": 1}},
}

const TAKES: Dictionary = {
	"hook_guard": {"try": "hook", "fixture": "v4_hook", "encounter": "D-HOG:11", "hold": ["N-32", "B-25"]},
	"hook_quota": {"try": "hook", "fixture": "v4_hook", "encounter": "D-HOG:6", "hold": ["N-32", "B-25"]},
	"hook_clench": {"try": "hook", "fixture": "v4_hook", "encounter": "D-HOG:13", "hold": ["N-32", "B-25"]},
	"iron": {"fixture": "v4_beef", "encounter": "freed:beefcake:golem", "last_turn": 12},
	"iron_brute": {"try": "iron", "fixture": "v4_beef", "encounter": "freed:beefcake:brute", "last_turn": 12},
	"feast": {"fixture": "v4_gour", "encounter": "freed:gourmand:jelly", "last_turn": 8},
	"feast_loaf": {"try": "feast", "fixture": "v4_gour", "encounter": "freed:gourmand:loaf", "last_turn": 8},
	"possum": {"fixture": "v4_ref", "encounter": "freed:refusemancer:scarecrow", "last_turn": 14},
	"possum_golem": {"try": "possum", "fixture": "v4_ref", "encounter": "freed:refusemancer:golem", "last_turn": 14},
	"layoffs": {"fixture": "v4_necro", "encounter": "freed:necrocrat:manager", "hold": ["N-29"]},
	"layoffs_intern": {"try": "layoffs", "fixture": "v4_necro", "encounter": "freed:necrocrat:intern", "hold": ["N-29"]},
	"giant": {"fixture": "v4_beef", "encounter": "zone:final:officer"},
	"giant_wretch": {"try": "giant", "fixture": "v4_beef", "encounter": "zone:final:wretch"},
	"giant_brute": {"try": "giant", "fixture": "v4_beef", "encounter": "freed:beefcake:brute"},
	"mix": {"fixture": "v4_mix", "encounter": "freed:refusemancer:scarecrow", "hold": ["R-36"]},
	"mix_golem": {"try": "mix", "fixture": "v4_mix", "encounter": "freed:refusemancer:golem", "hold": ["R-36"]},
}


## An Infrastructure from the hand first, as a player does (the one of the Path named first, when there is a choice).
func _lay_infrastructure(ctx: RefCounted, prefer: String = "") -> void:
	var pick: CardInstance = null
	for card: CardInstance in ctx.call("me").hand:
		if card.data.is_infrastructure() and ctx.game.can_play_infrastructure(0, card.uid):
			if pick == null or card.data.id == prefer:
				pick = card
	if pick != null:
		ctx.call("play", pick)


## How many draws away a card is for a seat: 0 = in hand or the next card, 99 = not in the deck.
static func draws_to(game: GameState, seat: int, id: String) -> int:
	var player: PlayerState = game.players[seat]
	for card: CardInstance in player.hand:
		if card.data.id == id:
			return 0
	for index: int in range(player.deck.size() - 1, -1, -1):
		if player.deck[index].data.id == id:
			return player.deck.size() - 1 - index
	return 99


func pre_hook(game: GameState) -> bool:
	return draws_to(game, 1, "B-32") <= 8 and draws_to(game, 0, "N-32") <= 10 and draws_to(game, 0, "B-25") <= 11


func pre_feast(game: GameState) -> bool:
	return draws_to(game, 0, "G-27") <= 4


func pre_giant(game: GameState) -> bool:
	return draws_to(game, 0, "B-32") <= 11


func pre_layoffs(game: GameState) -> bool:
	return draws_to(game, 0, "N-29") <= 11


func pre_mix(game: GameState) -> bool:
	return draws_to(game, 0, "R-36") <= 13 and (draws_to(game, 0, "R-30") <= 11 or draws_to(game, 0, "GR-12") <= 11)


## H: the foe has The Big Unit; Unconscionable Contract signs it over; Yeet throws it at its old owner. Best: both in one turn and the
## throw wins. Also kept: the throw (or an attack with the giant) winning on the next turn.
func try_hook(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	var giant: CardInstance = ctx.call("on_field", 1, "B-32")
	var contract: CardInstance = ctx.call("in_hand", "N-32")
	if giant == null or contract == null:
		return {}
	var facts: Dictionary = {"foe_hp_before": game.players[1].hp, "my_hp": game.players[0].hp, "turn_steal": game.turn_number(),
		"clutter": game.players[1].field.size() - 1 + game.players[0].field.size()}
	_lay_infrastructure(ctx, "BAS-N")
	if not game.can_play_card(0, contract.uid, [giant.uid] as Array[int]):
		return {}
	if not ctx.call("play", contract, [giant.uid] as Array[int]):
		return {}
	if ctx.call("on_field", 0, "B-32") == null:
		return {}
	facts["giant"] = "%d/%d" % [game.get_attack(giant), game.get_defense(giant)]
	var foe_ref: int = Targets.player(1)
	var yeet: CardInstance = ctx.call("in_hand", "B-25")
	if yeet != null and game.players[1].hp <= game.get_attack(giant) and game.can_play_card(0, yeet.uid, [giant.uid, foe_ref] as Array[int]):
		ctx.call("play", yeet, [giant.uid, foe_ref] as Array[int])
		if game.is_over() and game.winner == 0:
			facts["how"] = "steal and throw in one turn"
			facts["score"] = 20 + int(facts["foe_hp_before"]) - int(facts["clutter"])
			return facts
		return {}
	# the throw on the next turn: the stolen giant waits a turn
	ctx.call("end_turn")
	if game.is_over() or not ctx.call("to_my_next_turn"):
		return {}
	giant = ctx.call("on_field", 0, "B-32")
	if giant == null:
		return {}
	facts["turn_throw"] = game.turn_number()
	facts["foe_hp_at_throw"] = game.players[1].hp
	ctx.call("say", "next turn: %s" % str(ctx.call("board_text")))
	_lay_infrastructure(ctx, "BAS-B")
	yeet = ctx.call("in_hand", "B-25")
	if yeet != null and game.players[1].hp <= game.get_attack(giant) and game.can_play_card(0, yeet.uid, [giant.uid, foe_ref] as Array[int]):
		ctx.call("play", yeet, [giant.uid, foe_ref] as Array[int])
		if game.is_over() and game.winner == 0:
			facts["how"] = "steal, then throw on the next turn"
			facts["score"] = int(facts["foe_hp_at_throw"]) - int(facts["clutter"])
			return facts
	return {}


## B: a Powerhouse enters and makes an Iron; one energy and that Iron make a ready attacker +1/+1; it swings.
func try_iron(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	var house: CardInstance = ctx.call("in_hand", "BAS-B")
	if house == null or not game.can_play_infrastructure(0, house.uid):
		return {}
	var hitter: CardInstance = null
	var ready_count: int = 0
	for card: CardInstance in ctx.call("me").field:
		if ctx.call("ready", card):
			ready_count += 1
			if hitter == null or card.data.id == "B-01" or (hitter.data.id != "B-01" and game.get_attack(card) > game.get_attack(hitter)):
				hitter = card
	var iron_before: int = ctx.call("res", ResourceKind.Kind.IRON)
	if hitter == null or iron_before > 1 or ready_count > 3:
		return {}
	var facts: Dictionary = {"turn": game.turn_number(), "iron_before": iron_before, "hitter": hitter.data.display_name, "hitter_uid": hitter.uid,
		"stats_before": "%d/%d" % [game.get_attack(hitter), game.get_defense(hitter)], "foe_hp_before": game.players[1].hp, "foe_units": game.players[1].units().size()}
	if not ctx.call("play", house) or ctx.call("res", ResourceKind.Kind.IRON) != iron_before + 1:
		return {}
	if not ctx.call("use_resource", ResourceKind.Kind.IRON, hitter):
		return {}
	facts["stats_after"] = "%d/%d" % [game.get_attack(hitter), game.get_defense(hitter)]
	var swing: int = game.get_attack(hitter)
	if not ctx.call("attack_all"):
		return {}
	facts["foe_hp_after"] = game.players[1].hp
	facts["foe_units_after"] = game.players[1].units().size()
	facts["hitter_alive"] = ctx.call("me").find_field(hitter.uid) != null
	facts["won"] = game.is_over() and game.winner == 0
	var dealt: int = int(facts["foe_hp_before"]) - game.players[1].hp
	if dealt < swing and int(facts["foe_units_after"]) >= int(facts["foe_units"]):
		return {}
	facts["score"] = (2 if dealt >= swing else 0) + (1 if hitter.data.id == "B-01" else 0) + (1 if iron_before == 0 else 0) + (1 if ready_count == 1 else 0)
	return facts


## F: two Feastforges and two Ingredients; the third Feastforge brings the third energy and the third Ingredient; Toro Toro eats all three.
func try_feast(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	var forge: CardInstance = ctx.call("in_hand", "BAS-G")
	var bull: CardInstance = ctx.call("in_hand", "G-27")
	if forge == null or bull == null or ctx.call("me").infrastructure.size() != 2 or ctx.call("count_infra", "BAS-G") != 2 or ctx.call("res", ResourceKind.Kind.INGREDIENT) != 2:
		return {}
	var facts: Dictionary = {"turn": game.turn_number(), "foe_units": game.players[1].units().size(), "my_units": game.players[0].units().size(), "hand": game.players[0].hand.size()}
	if not ctx.call("play", forge) or ctx.call("res", ResourceKind.Kind.INGREDIENT) != 3:
		return {}
	if not ctx.call("play", bull) or ctx.call("on_field", 0, "G-27") == null or ctx.call("res", ResourceKind.Kind.INGREDIENT) != 0:
		return {}
	facts["score"] = 2 + (1 if int(facts["foe_units"]) > 0 else 0)
	return facts


## R: a Wasteworks makes a Garbage; the Possum Prowler eats Garbage (+2/+2 each, this turn) and swings. The Raccoon makes the eating free.
func try_possum(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	var possum: CardInstance = null
	for card: CardInstance in ctx.call("me").field:
		if card.data.id == "R-08" and ctx.call("ready", card):
			possum = card
	if possum == null:
		return {}
	var works: CardInstance = ctx.call("in_hand", "BAS-R")
	var garbage: int = ctx.call("res", ResourceKind.Kind.GARBAGE)
	var will_have: int = garbage + (1 if works != null and game.can_play_infrastructure(0, works.uid) else 0)
	if will_have < 2 or will_have > 4:
		return {}
	var facts: Dictionary = {"turn": game.turn_number(), "garbage_before": garbage, "raccoon": ctx.call("on_field", 0, "R-27") != null, "possum_uid": possum.uid,
		"stats_before": "%d/%d" % [game.get_attack(possum), game.get_defense(possum)], "foe_hp_before": game.players[1].hp, "foe_units": game.players[1].units().size(), "laid": will_have > garbage}
	if will_have > garbage and not ctx.call("play", works):
		return {}
	var bites: int = 0
	while bites < 3 and ctx.call("res", ResourceKind.Kind.GARBAGE) > 0 and ctx.call("activate", possum):
		bites += 1
	if bites < 2:
		return {}
	facts["bites"] = bites
	facts["stats_after"] = "%d/%d" % [game.get_attack(possum), game.get_defense(possum)]
	facts["energy_left"] = game.energy_available(0)
	var swing: int = game.get_attack(possum)
	if not ctx.call("attack_all"):
		return {}
	facts["foe_hp_after"] = game.players[1].hp
	facts["foe_units_after"] = game.players[1].units().size()
	facts["won"] = game.is_over() and game.winner == 0
	var dealt: int = int(facts["foe_hp_before"]) - game.players[1].hp
	if dealt <= 0 and int(facts["foe_units_after"]) >= int(facts["foe_units"]):
		return {}
	facts["score"] = (2 if bool(facts["raccoon"]) else 0) + (1 if bool(facts["laid"]) else 0) + (2 if dealt >= swing else 0)
	return facts


## N: both sides have units; Mass Layoffs destroys them all and every unit destroyed is a Red Tape.
func try_layoffs(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	var spell: CardInstance = ctx.call("in_hand", "N-29")
	var theirs: int = game.players[1].units().size()
	var mine: int = game.players[0].units().size()
	if spell == null or theirs < 3 or mine < 1 or theirs + mine > 7:
		return {}
	_lay_infrastructure(ctx, "BAS-N")
	if not game.can_play_card(0, spell.uid):
		return {}
	var tape_before: int = ctx.call("res", ResourceKind.Kind.RED_TAPE)
	var facts: Dictionary = {"turn": game.turn_number(), "theirs": theirs, "mine": mine, "tape_before": tape_before, "foe_hp": game.players[1].hp, "my_hp": game.players[0].hp,
		"my_units": ctx.call("cards_text", game.players[0].field, true), "foe_units": ctx.call("cards_text", game.players[1].field, true)}
	if not ctx.call("play", spell):
		return {}
	facts["tape_after"] = ctx.call("res", ResourceKind.Kind.RED_TAPE)
	facts["left_mine"] = game.players[0].units().size()
	facts["left_theirs"] = game.players[1].units().size()
	if int(facts["left_mine"]) + int(facts["left_theirs"]) > 0:
		return {}
	facts["score"] = theirs + (2 if int(facts["tape_after"]) - tape_before == theirs + mine else 0) + (1 if tape_before <= 2 else 0)
	return facts


var _giant_summon: Dictionary = {}


## G: The Big Unit is played from the hand at its real cost; on a later turn of the same duel the whole line attacks and wins.
func try_giant(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	var giant: CardInstance = ctx.call("in_hand", "B-32")
	if giant == null or ctx.call("on_field", 0, "B-32") != null:
		return {}
	var hand_infra: bool = ctx.call("in_hand", "BAS-B") != null
	if game.energy_available(0) + (1 if hand_infra else 0) < 7:
		return {}
	var facts: Dictionary = {"turn_summon": game.turn_number(), "half_summon": game.turn, "foe_hp_at_summon": game.players[1].hp, "my_hp_at_summon": game.players[0].hp,
		"my_units_at_summon": ctx.call("cards_text", game.players[0].field, true), "foe_units_at_summon": ctx.call("cards_text", game.players[1].field, true)}
	_lay_infrastructure(ctx, "BAS-B")
	if not ctx.call("play", giant):
		return {}
	# the bot plays out the turn and the turns after it, until an attack with everything wins
	for round: int in range(5):
		if not ctx.call("to_my_next_turn"):
			return {}
		giant = ctx.call("on_field", 0, "B-32")
		if giant == null:
			return {}
		if not ctx.call("ready", giant):
			continue
		var trial: GameState = game.clone()
		var judge: AIPlayer = AIPlayer.new(ctx.foe.personality)
		judge.deterministic = true
		var trial_ctx: RefCounted = (load("res://tools/trailer/v4/v4_ctx.gd") as GDScript).new(trial, judge, ctx.bot)
		trial_ctx.call("attack_all")
		if not (trial.is_over() and trial.winner == 0):
			continue
		facts["turn_final"] = game.turn_number()
		facts["half_final"] = game.turn
		facts["final_signature"] = str((load("res://tools/trailer/v4/v4_ctx.gd") as GDScript).call("signature", game))
		facts["foe_hp_at_final"] = game.players[1].hp
		facts["board_at_final"] = ctx.call("board_text")
		ctx.call("attack_all")
		if not (game.is_over() and game.winner == 0):
			return {}
		facts["score"] = 3 - round + mini(3, game.players[0].units().size())
		return facts
	return {}


## L: The Mother Heap and Recyc-lops are out; Landfill Leviathan enters and makes two Garbage: two Rats and two Ingredients follow.
func try_mix(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	var leviathan: CardInstance = ctx.call("in_hand", "R-36")
	var heap: bool = false
	for card: CardInstance in ctx.call("me").wonders():
		if card.data.id == "R-30":
			heap = true
	var cyclops: bool = ctx.call("on_field", 0, "GR-12") != null
	if leviathan == null or not (heap or cyclops):
		return {}
	_lay_infrastructure(ctx, "BAS-R")
	if not game.can_play_card(0, leviathan.uid):
		return {}
	var facts: Dictionary = {"turn": game.turn_number(), "heap": heap, "cyclops": cyclops, "units_before": game.players[0].units().size(), "garbage_before": ctx.call("res", ResourceKind.Kind.GARBAGE),
		"ingredients_before": ctx.call("res", ResourceKind.Kind.INGREDIENT), "field": ctx.call("cards_text", game.players[0].field, true)}
	if not ctx.call("play", leviathan):
		return {}
	facts["units_after"] = game.players[0].units().size()
	facts["garbage_after"] = ctx.call("res", ResourceKind.Kind.GARBAGE)
	facts["ingredients_after"] = ctx.call("res", ResourceKind.Kind.INGREDIENT)
	facts["score"] = (3 if heap and cyclops else 1) + (1 if int(facts["units_before"]) <= 3 else 0)
	return facts
