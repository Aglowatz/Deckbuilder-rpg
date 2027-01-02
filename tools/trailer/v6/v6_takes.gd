extends "res://tools/trailer/v5/v5_takes.gd"
## Trailer V6 (Jan 2): the extra takes of the V6 cut (docs/trailer/v6_brief.md). Same rules as V4 and V5: a campaign fixture, the
## game's own encounter, a fixed seed, the take bot for the lead-in turns; `try_<name>` plays the filmed turn with the game actions
## the mouse makes on film.
##   dwin   "Defeat dungeons.": a House of Gains room fought with the campaign's own first-zone save; on a mid-game turn every unit
##          attacks and the fight is won (the hit, then the game's own VICTORY).

const V6_TAKES: Dictionary = {
	"dwin": {"fixture": "beefcake_first_zone", "encounter": "D-HOG:2", "last_turn": 26},
	"dwin_lifter": {"try": "dwin", "fixture": "beefcake_first_zone", "encounter": "D-HOG:3", "last_turn": 26},
	"dwin_brawler": {"try": "dwin", "fixture": "beefcake_first_zone", "encounter": "D-HOG:8", "last_turn": 26},
}


static func takes() -> Dictionary:
	var all: Dictionary = super.takes()
	all.merge(V6_TAKES)
	return all


## Everyone attacks and the dungeon fight is won: a readable mid-game table (two to five units of mine, one to four of theirs), a foe
## with enough HP left that the hit is a real number.
func try_dwin(ctx: RefCounted) -> Dictionary:
	var game: GameState = ctx.game
	if game.turn_number() < 4:
		return {}
	var mine: int = game.players[0].units().size()
	var theirs: int = game.players[1].units().size()
	var foe_hp: int = game.players[1].hp
	if mine < 2 or mine > 5 or theirs < 1 or theirs > 4 or foe_hp < 4:
		return {}
	# only a turn that can win is tried (an attack is a commitment: a seed is spent on its first try)
	var reach: int = 0
	for card: CardInstance in game.possible_attackers(0):
		reach += game.get_attack(card)
	if reach < foe_hp + 2:
		return {}
	var facts: Dictionary = {"turn": game.turn_number(), "mine": mine, "theirs": theirs, "my_hp": game.players[0].hp, "reach": reach}
	if not _swing(ctx, facts) or not bool(facts["won"]):
		return {}
	facts["score"] = mini(6, int(facts["dealt"]) / 2) + mine + (1 if game.players[0].hp >= 8 else 0)
	return facts
