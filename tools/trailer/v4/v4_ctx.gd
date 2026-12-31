
extends RefCounted
## Trailer V4: one headless game for the take finder, stepped the way `BattleScreen._drive` steps it, plus the plays a take's own turn
## is made of (the same game actions the mouse makes on film).

var game: GameState
var foe: AIPlayer
var bot: AIPlayer
var log: PackedStringArray = []
## true once a take's own plays have changed the game (a failed plan after that ends the seed)
var committed: bool = false


func _init(state: GameState, foe_ai: AIPlayer, take_bot: AIPlayer) -> void:
	game = state
	foe = foe_ai
	bot = take_bot


## One decision, by whoever the game waits for: the foe's AI, or the bot in the player's seat.
func step() -> void:
	var who: int = game.awaiting_player()
	if who == 1:
		var action: GameAction = foe.choose_action(game)
		if not game.apply_action(action):
			if not game.apply_action(GameAction.pass_phase(1)):
				game.advance_phase()
		return
	if not game.choice_requests.is_empty():
		var answer: GameAction = GameAction.make(GameAction.Type.CHOOSE, 0)
		answer.target = game.auto_choice_answer()
		game.apply_action(answer)
		return
	if not game.peek_requests.is_empty():
		var auto: Array = game.auto_peek_choice()
		game.apply_action(GameAction.peek(0, auto[0], auto[1]))
		return
	var mine: GameAction = bot.choose_action(game)
	if not game.apply_action(mine):
		game.apply_action(GameAction.pass_phase(0))


## True at the start of the player's own turn, before anything is played.
func my_turn_start() -> bool:
	return game.stage == GameState.Stage.PLAYING and game.awaiting_player() == 0 and game.active == 0 and game.phase == GameState.Phase.MAIN1 and game.choice_requests.is_empty() and game.peek_requests.is_empty()


## Runs on (the bot blocks, the foe plays) until the player's next turn starts or the game ends.
func to_my_next_turn(limit: int = 600) -> bool:
	var from_turn: int = game.turn
	while not game.is_over() and limit > 0:
		limit -= 1
		if game.turn != from_turn and my_turn_start():
			return true
		step()
	return false


func me() -> PlayerState:
	return game.players[0]


func them() -> PlayerState:
	return game.players[1]


func in_hand(id: String) -> CardInstance:
	for card: CardInstance in me().hand:
		if card.data.id == id:
			return card
	return null


func count_hand(id: String) -> int:
	var count: int = 0
	for card: CardInstance in me().hand:
		if card.data.id == id:
			count += 1
	return count


func on_field(seat: int, id: String) -> CardInstance:
	for card: CardInstance in game.players[seat].field:
		if card.data.id == id:
			return card
	return null


func count_infra(id: String) -> int:
	var count: int = 0
	for card: CardInstance in me().infrastructure:
		if card.data.id == id:
			count += 1
	return count


func name_of(uid: int) -> String:
	var card: CardInstance = game.find_card(uid)
	return "%s#%d" % [card.data.display_name, uid] if card != null else ("seat%d" % Targets.player_index(uid) if uid < 0 else "#%d" % uid)


func say(text: String) -> void:
	log.append("T%d(%d) %s" % [game.turn_number(), game.turn, text])


## Plays a hand card (an Infrastructure, a unit, a spell with its targets).
func play(card: CardInstance, targets: Array[int] = [] as Array[int]) -> bool:
	if card == null:
		return false
	committed = true
	var ok: bool = false
	if card.data.is_infrastructure():
		ok = game.apply_action(GameAction.play_infrastructure(0, card.uid))
	else:
		var action: GameAction = GameAction.play_card(0, card.uid, targets[0] if not targets.is_empty() else 0)
		action.targets = targets.duplicate()
		ok = game.apply_action(action)
	say("play %s%s -> %s" % [name_of(card.uid), (" at " + ", ".join(targets.map(func(t: int) -> String: return name_of(t)))) if not targets.is_empty() else "", "ok" if ok else "REFUSED (%s)" % game.why_not_playable(0, card.uid)])
	return ok


func use_resource(kind: ResourceKind.Kind, target: CardInstance) -> bool:
	committed = true
	var ok: bool = target != null and game.apply_action(GameAction.use_resource(0, kind, target.uid))
	say("use %s on %s -> %s" % [ResourceKind.NAMES[kind], name_of(target.uid) if target != null else "?", "ok" if ok else "REFUSED"])
	return ok


func activate(card: CardInstance, ability_index: int = -1, targets: Array[int] = [] as Array[int]) -> bool:
	committed = true
	if card == null:
		return false
	var index: int = ability_index
	if index < 0:
		var abilities: Array[CardAbility] = card.data.abilities()
		for i: int in range(abilities.size()):
			if abilities[i].is_activated():
				index = i
				break
	var ok: bool = game.apply_action(GameAction.activate_ability(0, card.uid, index, targets))
	say("activate %s [%d] -> %s" % [name_of(card.uid), index, "ok" if ok else "REFUSED"])
	return ok


## "To Combat", then the attackers; the foe blocks and the damage lands. Ends in the second main phase (or with the game over).
func attack(cards: Array[CardInstance]) -> bool:
	committed = true
	if game.phase == GameState.Phase.MAIN1:
		game.apply_action(GameAction.pass_phase(0))
	var declare: GameAction = GameAction.make(GameAction.Type.DECLARE_ATTACKERS, 0)
	for card: CardInstance in cards:
		declare.uids.append(card.uid)
	var ok: bool = game.apply_action(declare)
	say("attack with %s -> %s" % [", ".join(cards.map(func(c: CardInstance) -> String: return "%s %d/%d" % [name_of(c.uid), game.get_attack(c), game.get_defense(c)])), "ok" if ok else "REFUSED"])
	var limit: int = 50
	while ok and not game.is_over() and game.phase == GameState.Phase.COMBAT and limit > 0:
		limit -= 1
		if game.awaiting_player() == 1:
			var before: String = str(game.blocks)
			step()
			if str(game.blocks) != before:
				say("foe blocks %s" % str(game.blocks))
		else:
			game.apply_action(GameAction.pass_phase(0))
	return ok


## "To Combat", "Select All Attackers", "Attack": every unit that can attack and has attack.
func attack_all() -> bool:
	committed = true
	if game.phase == GameState.Phase.MAIN1:
		game.apply_action(GameAction.pass_phase(0))
	var cards: Array[CardInstance] = []
	for card: CardInstance in game.possible_attackers(0):
		if game.get_attack(card) > 0:
			cards.append(card)
	return not cards.is_empty() and attack(cards)


func ready(card: CardInstance) -> bool:
	return card != null and not card.exhausted and not card.just_arrived and game.get_attack(card) > 0


func res(kind: ResourceKind.Kind) -> int:
	return me().count_resource(kind)


func end_turn() -> void:
	committed = true
	var limit: int = 20
	while not game.is_over() and game.active == 0 and limit > 0:
		limit -= 1
		if game.awaiting_player() == 0:
			if game.pending_toss > 0 or not game.choice_requests.is_empty() or not game.peek_requests.is_empty():
				step()
			else:
				game.apply_action(GameAction.pass_phase(0))
		else:
			step()
	say("end turn")


func cards_text(cards: Array[CardInstance], stats: bool = false) -> String:
	var parts: PackedStringArray = []
	for card: CardInstance in cards:
		parts.append("%s#%d%s" % [card.data.id, card.uid, (" %d/%d%s" % [game.get_attack(card), game.get_defense(card), "z" if card.exhausted or card.just_arrived else ""]) if stats else ""])
	return ", ".join(parts)


func resources_text(player: PlayerState) -> String:
	var parts: PackedStringArray = []
	for kind: int in ResourceKind.NAMES.keys():
		var count: int = player.count_resource(kind as ResourceKind.Kind)
		if count > 0:
			parts.append("%s %d" % [ResourceKind.NAMES[kind], count])
	return ", ".join(parts)


## The table in a few lines: what the director's hand-over check compares and what the take notes print.
func board_text() -> String:
	return "turn %d (half %d) | me %d HP, energy %d, infra [%s], res [%s]\n    hand [%s]\n    field [%s]\n  foe %s %d HP, infra %d, hand %d, res [%s]\n    field [%s]" % [
		game.turn_number(), game.turn, me().hp, game.energy_available(0), cards_text(me().infrastructure), resources_text(me()), cards_text(me().hand), cards_text(me().field, true),
		them().player_name, them().hp, them().infrastructure.size(), them().hand.size(), resources_text(them()), cards_text(them().field, true)]


## One short line that is the same in the finder and on film when the two games are the same game.
static func signature(state: GameState) -> String:
	var parts: PackedStringArray = [str(state.turn), str(state.players[0].hp), str(state.players[1].hp)]
	for seat: int in range(2):
		for zone: Array in [state.players[seat].hand, state.players[seat].field, state.players[seat].infrastructure]:
			var ids: PackedStringArray = []
			for card: Variant in zone:
				ids.append("%s#%d" % [(card as CardInstance).data.id, (card as CardInstance).uid])
			parts.append(",".join(ids))
	return str(hash("|".join(parts)))
