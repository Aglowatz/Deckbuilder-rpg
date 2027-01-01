extends "res://tools/trailer/v4/v4_takes.gd"
## Trailer V5 (Jan 1): the takes of "Welcome to Pathordia" (docs/trailer/v5_brief.md). Same rules as V4: a campaign fixture with a legal
## deck, the game's own encounter, a fixed seed, the take bot for the lead-in turns; each `try_<name>` plays the filmed turn with the
## game actions the mouse makes on film. A take is a mid-game turn (turn 4 or later) in which the Path's tagline happens on the table:
##   pump     BEEFCAKES "Pump Iron. Get stronger."            a Powerhouse makes an Iron; Iron is used on one unit (+1/+1 each); it hits
##   bake     GOURMANDS "Cook up Ingredients. Bake Golems."    a Feastforge makes an Ingredient; two Ingredients become a Golem token
##   recycle  REFUSEMANCERS "Recycle Garbage."                 a Wasteworks makes a Garbage; the Recycling Center / Raised Bed use it
##   forge    two Paths: Protein Forge (Gourmand + Beefcake) turns two Ingredients and two Iron into a 6/6 Golem that attacks at once
##   kitchen  two Paths: Compost Kitchen (Gourmand + Refusemancer) turns two Garbage into a Compost Golem

const V5_FIXTURES: Dictionary = {
	"v5_ref": {"base": "refusemancer_four_zones", "name": "Bin Night", "deck": {
		"BAS-R": 19, "C-02": 2, "R-02": 2, "R-05": 2, "R-06": 3, "R-08": 3, "R-09": 1, "R-12": 2, "R-14": 2, "R-15": 1, "R-18": 1, "R-19": 1, "R-22": 2,
		"R-11": 2, "R-26": 2}},
	"v5_forge": {"base": "gourmand_four_zones", "name": "Protein Bake", "deck": {
		"BAS-G": 11, "BAS-B": 8, "GB-15": 1, "G-01": 3, "G-06": 3, "G-08": 2, "G-12": 2, "G-25": 2, "B-05": 3, "B-01": 2, "B-35": 2, "B-09": 2, "B-10": 1, "B-11": 1, "C-02": 2}},
	"v5_kitchen": {"base": "refusemancer_four_zones", "name": "Leftovers", "deck": {
		"BAS-R": 12, "BAS-G": 7, "GR-09": 2, "GR-12": 1, "R-36": 1, "R-08": 3, "R-06": 3, "R-02": 2, "R-05": 2, "R-12": 2, "R-14": 2, "R-22": 2, "G-01": 3, "G-06": 2, "C-02": 1}},
}

const V5_TAKES: Dictionary = {
	"pump": {"fixture": "v4_beef", "encounter": "freed:beefcake:golem", "last_turn": 22},
	"pump_brute": {"try": "pump", "fixture": "v4_beef", "encounter": "freed:beefcake:brute", "last_turn": 22},
	"bake": {"fixture": "v4_gour", "encounter": "freed:gourmand:jelly", "last_turn": 22},
	"bake_loaf": {"try": "bake", "fixture": "v4_gour", "encounter": "freed:gourmand:loaf", "last_turn": 22},
	"recycle": {"fixture": "v5_ref", "encounter": "freed:refusemancer:scarecrow", "last_turn": 24},
	"recycle_golem": {"try": "recycle", "fixture": "v5_ref", "encounter": "freed:refusemancer:golem", "last_turn": 24},
	"forge": {"fixture": "v5_forge", "encounter": "freed:gourmand:jelly", "hold": ["GB-15"], "last_turn": 24},
	"forge_golem": {"try": "forge", "fixture": "v5_forge", "encounter": "freed:beefcake:golem", "hold": ["GB-15"], "last_turn": 24},
	"kitchen": {"fixture": "v5_kitchen", "encounter": "freed:refusemancer:scarecrow", "hold": ["GR-09"], "last_turn": 24},
	"kitchen_golem": {"try": "kitchen", "fixture": "v5_kitchen", "encounter": "freed:refusemancer:golem", "hold": ["GR-09"], "last_turn": 24},
}


static func fixtures() -> Dictionary:
	var all: Dictionary = FIXTURES.duplicate()
	all.merge(V5_FIXTURES)
	return all


static func takes() -> Dictionary:
	var all: Dictionary = TAKES.duplicate()
	all.merge(V5_TAKES)
	return all


func _wonder(ctx: RefCounted, id: String) -> CardInstance:
	for card: CardInstance in ctx.call("me").wonders():
		if card.data.id == id:
			return card
	return null


func _best_ready(ctx: RefCounted) -> CardInstance:
	var best: CardInstance = null
	for card: CardInstance in ctx.call("me").field:
		if card.data.is_unit() and ctx.call("ready", card) and (best == null or ctx.game.get_attack(card) > ctx.game.get_attack(best)):
			best = card
	return best


func _stats(ctx: RefCounted, card: CardInstance) -> String:
	return "%d/%d" % [ctx.game.get_attack(card), ctx.game.get_defense(card)]


## The attack that follows: everything swings. Fills the damage facts; false when nothing could attack.
func _swing(ctx: RefCounted, facts: Dictionary) -> bool:
	var game: GameState = ctx.game
	facts["foe_hp_before"] = game.players[1].hp
	facts["foe_units"] = game.players[1].units().size()
	if not ctx.call("attack_all"):
		return false
	facts["foe_hp_after"] = game.players[1].hp
	facts["foe_units_after"] = game.players[1].units().size()
	facts["won"] = game.is_over() and game.winner == 0
	facts["dealt"] = int(facts["foe_hp_before"]) - game.players[1].hp
	return true


## BEEFCAKES: a Powerhouse enters and makes an Iron; two or three Iron go on one unit (+1/+1 each, one energy each); everyone attacks.
func try_pump(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	if game.turn_number() < 4:
		return {}
	var house: CardInstance = ctx.call("in_hand", "BAS-B")
	var hitter: CardInstance = _best_ready(ctx)
	if house == null or hitter == null or not game.can_play_infrastructure(0, house.uid):
		return {}
	var mine: int = game.players[0].units().size()
	var theirs: int = game.players[1].units().size()
	var iron_before: int = ctx.call("res", ResourceKind.Kind.IRON)
	if mine < 2 or mine > 5 or theirs > 4 or iron_before < 1 or iron_before > 4:
		return {}
	var facts: Dictionary = {"turn": game.turn_number(), "iron_before": iron_before, "hitter": hitter.data.display_name, "hitter_uid": hitter.uid, "stats_before": _stats(ctx, hitter),
		"mine": mine, "theirs": theirs, "trainer": ctx.call("on_field", 0, "B-09") != null, "sergeant": ctx.call("on_field", 0, "B-29") != null}
	if not ctx.call("play", house) or ctx.call("res", ResourceKind.Kind.IRON) != iron_before + 1:
		return {}
	var uses: int = 0
	while uses < 3 and ctx.call("res", ResourceKind.Kind.IRON) > 0 and game.energy_available(0) > 0:
		if not ctx.call("use_resource", ResourceKind.Kind.IRON, hitter):
			break
		uses += 1
	if uses < 2:
		return {}
	facts["uses"] = uses
	facts["stats_after"] = _stats(ctx, hitter)
	var swing: int = game.get_attack(hitter)
	if not _swing(ctx, facts):
		return {}
	if int(facts["dealt"]) < swing and not bool(facts["won"]):
		return {}
	facts["score"] = uses * 2 + (2 if bool(facts["trainer"]) else 0) + (1 if bool(facts["sergeant"]) else 0) + mini(4, int(facts["dealt"]) / 2) + (1 if theirs > 0 else 0)
	return facts


## GOURMANDS: a Feastforge enters and makes an Ingredient; the Meatloaf Mold (and the Pastry Artificer) turn two Ingredients into a Golem.
func try_bake(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	if game.turn_number() < 4:
		return {}
	var forge: CardInstance = ctx.call("in_hand", "BAS-G")
	var mold: CardInstance = _wonder(ctx, "G-12")
	var artificer: CardInstance = ctx.call("on_field", 0, "G-08")
	if artificer != null and (artificer.exhausted or artificer.just_arrived):
		artificer = null
	if forge == null or (mold == null and artificer == null) or not game.can_play_infrastructure(0, forge.uid):
		return {}
	var before: int = ctx.call("res", ResourceKind.Kind.INGREDIENT)
	var mine: int = game.players[0].units().size()
	if before < 1 or before > 4 or mine > 4:
		return {}
	var facts: Dictionary = {"turn": game.turn_number(), "ingredients_before": before, "mine": mine, "theirs": game.players[1].units().size(), "mold": mold != null, "artificer": artificer != null,
		"golems_before": game.players[0].units().size()}
	if not ctx.call("play", forge) or ctx.call("res", ResourceKind.Kind.INGREDIENT) != before + 1:
		return {}
	var golems: int = 0
	if mold != null and ctx.call("res", ResourceKind.Kind.INGREDIENT) >= 2:
		var units_now: int = game.players[0].units().size()
		if ctx.call("activate", mold) and game.players[0].units().size() == units_now + 1:
			golems += 1
			facts["mold_used"] = true
	if artificer != null and ctx.call("res", ResourceKind.Kind.INGREDIENT) >= 2 and game.energy_available(0) >= 1:
		var units_then: int = game.players[0].units().size()
		if ctx.call("activate", artificer) and game.players[0].units().size() == units_then + 1:
			golems += 1
			facts["artificer_used"] = true
	if golems == 0:
		return {}
	facts["golems"] = golems
	facts["ingredients_after"] = ctx.call("res", ResourceKind.Kind.INGREDIENT)
	facts["score"] = golems * 3 + (2 if facts.has("mold_used") else 0) + (1 if int(facts["theirs"]) > 0 else 0) + (1 if mine >= 2 else 0)
	return facts


## REFUSEMANCERS: a Wasteworks enters and makes a Garbage; the Recycling Center takes two and brings a card back from the Refuse Pile; the
## Raised Bed takes one and grows a unit; everyone attacks.
func try_recycle(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	if game.turn_number() < 4:
		return {}
	var works: CardInstance = ctx.call("in_hand", "BAS-R")
	var center: CardInstance = _wonder(ctx, "R-26")
	var bed: CardInstance = _wonder(ctx, "R-11")
	if works == null or (center == null and bed == null) or not game.can_play_infrastructure(0, works.uid):
		return {}
	var before: int = ctx.call("res", ResourceKind.Kind.GARBAGE)
	var mine: int = game.players[0].units().size()
	if before > 4 or mine < 1 or mine > 5:
		return {}
	var back: CardInstance = null
	for card: CardInstance in game.players[0].refuse_pile:
		if card.data.is_unit() and (back == null or card.data.cost > back.data.cost):
			back = card
	var facts: Dictionary = {"turn": game.turn_number(), "garbage_before": before, "mine": mine, "theirs": game.players[1].units().size(), "center": center != null, "bed": bed != null,
		"refuse": ctx.call("cards_text", game.players[0].refuse_pile)}
	if not ctx.call("play", works) or ctx.call("res", ResourceKind.Kind.GARBAGE) != before + 1:
		return {}
	var done: int = 0
	if center != null and back != null and ctx.call("res", ResourceKind.Kind.GARBAGE) >= 2:
		var hand_before: int = game.players[0].hand.size()
		if ctx.call("activate", center, -1, [back.uid] as Array[int]) and game.players[0].hand.size() == hand_before + 1:
			done += 3
			facts["returned"] = back.data.display_name
			facts["returned_id"] = back.data.id
	var grower: CardInstance = _best_ready(ctx)
	if bed != null and grower != null and ctx.call("res", ResourceKind.Kind.GARBAGE) >= 1:
		var stats: String = _stats(ctx, grower)
		if ctx.call("activate", bed, -1, [grower.uid] as Array[int]) and _stats(ctx, grower) != stats:
			done += 2
			facts["grown"] = "%s %s -> %s" % [grower.data.display_name, stats, _stats(ctx, grower)]
			facts["grower_uid"] = grower.uid
	if done == 0:
		return {}
	facts["garbage_after"] = ctx.call("res", ResourceKind.Kind.GARBAGE)
	if _best_ready(ctx) != null:
		_swing(ctx, facts)
	facts["score"] = done + mini(3, int(facts.get("dealt", 0)) / 2) + (1 if int(facts["theirs"]) > 0 else 0)
	return facts


## Two Paths: Protein Forge (Gourmand + Beefcake, a Tool) goes on a unit; two Ingredients and two Iron become a 6/6 Protein Golem with
## Hustle, which attacks with the rest this same turn.
func try_forge(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	if game.turn_number() < 4:
		return {}
	var forge: CardInstance = ctx.call("in_hand", "GB-15")
	if forge == null or game.players[0].units().is_empty():
		return {}
	var iron: int = ctx.call("res", ResourceKind.Kind.IRON)
	var ingredients: int = ctx.call("res", ResourceKind.Kind.INGREDIENT)
	var infra_b: CardInstance = ctx.call("in_hand", "BAS-B")
	var infra_g: CardInstance = ctx.call("in_hand", "BAS-G")
	var lay: String = ""
	if iron < 2 and infra_b != null:
		lay = "BAS-B"
	elif ingredients < 2 and infra_g != null:
		lay = "BAS-G"
	elif infra_g != null:
		lay = "BAS-G"
	elif infra_b != null:
		lay = "BAS-B"
	if iron + (1 if lay == "BAS-B" else 0) < 2 or ingredients + (1 if lay == "BAS-G" else 0) < 2:
		return {}
	var facts: Dictionary = {"turn": game.turn_number(), "iron_before": iron, "ingredients_before": ingredients, "laid": lay, "mine": game.players[0].units().size(), "theirs": game.players[1].units().size()}
	if not lay.is_empty():
		_lay_infrastructure(ctx, lay)
	var host: CardInstance = null
	for card: CardInstance in game.players[0].units():
		if host == null or game.get_attack(card) > game.get_attack(host):
			host = card
	var targets: Array[int] = [host.uid] as Array[int]
	if not game.can_play_card(0, forge.uid, targets):
		targets = [] as Array[int]
		if not game.can_play_card(0, forge.uid):
			return {}
	if not ctx.call("play", forge, targets):
		return {}
	facts["host"] = host.data.display_name if not targets.is_empty() else ""
	var units_now: int = game.players[0].units().size()
	if not ctx.call("activate", forge) or game.players[0].units().size() != units_now + 1:
		return {}
	facts["iron_after"] = ctx.call("res", ResourceKind.Kind.IRON)
	facts["ingredients_after"] = ctx.call("res", ResourceKind.Kind.INGREDIENT)
	if not _swing(ctx, facts):
		return {}
	facts["score"] = 4 + mini(5, int(facts["dealt"]) / 2) + (1 if int(facts["theirs"]) > 0 else 0) + (3 if bool(facts["won"]) else 0)
	return facts


## Two Paths: Compost Kitchen (Gourmand + Refusemancer, a Wonder) enters; two Garbage become a 3/3 Compost Golem.
func try_kitchen(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	if game.turn_number() < 4:
		return {}
	var kitchen: CardInstance = ctx.call("in_hand", "GR-09")
	if kitchen == null:
		return {}
	var garbage: int = ctx.call("res", ResourceKind.Kind.GARBAGE)
	var works: CardInstance = ctx.call("in_hand", "BAS-R")
	if garbage + (1 if works != null else 0) < 2:
		return {}
	var facts: Dictionary = {"turn": game.turn_number(), "garbage_before": garbage, "mine": game.players[0].units().size(), "theirs": game.players[1].units().size(),
		"cyclops": ctx.call("on_field", 0, "GR-12") != null, "ingredients_before": ctx.call("res", ResourceKind.Kind.INGREDIENT)}
	_lay_infrastructure(ctx, "BAS-R")
	if not game.can_play_card(0, kitchen.uid) or not ctx.call("play", kitchen):
		return {}
	var units_now: int = game.players[0].units().size()
	if not ctx.call("activate", kitchen) or game.players[0].units().size() != units_now + 1:
		return {}
	facts["garbage_after"] = ctx.call("res", ResourceKind.Kind.GARBAGE)
	facts["ingredients_after"] = ctx.call("res", ResourceKind.Kind.INGREDIENT)
	if _best_ready(ctx) != null:
		_swing(ctx, facts)
	facts["score"] = 3 + (2 if bool(facts["cyclops"]) else 0) + mini(3, int(facts.get("dealt", 0)) / 2) + (1 if int(facts["mine"]) >= 2 else 0)
	return facts
