
extends AIPlayer
## Trailer V4 (Dec 31): the player who plays the turns BEFORE a filmed moment. The game's own Elite AI, with one habit a person
## setting up a play has: it keeps the cards named in `hold` in hand (it plans its turn as if they were not there). The headless take
## finder (`v4_finder_tool.gd`) and the filming director use the same bot with the same seed, so the game on film is the game the
## finder found: a legal fight from a campaign save, with the deck's own draws and the foe's own AI. Nothing is planted.

var hold: PackedStringArray = []


static func make(held: PackedStringArray) -> AIPlayer:
	var made: AIPersonality = AIPersonality.balanced().duplicate_personality()
	made.skill = int(AIPlayer.Skill.ELITE)
	made.mistake_rate = 0.0
	made.careless_blocks = 0.0
	var bot: AIPlayer = (load("res://tools/trailer/v4/v4_take_bot.gd") as GDScript).new(made) as AIPlayer
	bot.deterministic = true
	bot.set("hold", held)
	return bot


func choose_action(state: GameState) -> GameAction:
	if hold.is_empty() or state.awaiting_player() != 0 or state.stage != GameState.Stage.PLAYING:
		return super.choose_action(state)
	var hand: Array[CardInstance] = state.players[0].hand
	var stash: Array = []
	for index: int in range(hand.size() - 1, -1, -1):
		if hold.has(hand[index].data.id):
			stash.append([index, hand[index]])
			hand.remove_at(index)
	var action: GameAction = super.choose_action(state)
	stash.reverse()
	for pair: Array in stash:
		hand.insert(mini(int(pair[0]), hand.size()), pair[1] as CardInstance)
	return action
