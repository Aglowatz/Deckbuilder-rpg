extends GutTest
## Dec 17, Part A: the Beefcake Alarm Clock (B-22, it was the "Alarm-ish Clock"). New name, new heads side (+3/+0, Hustle and
## Bulldoze until the end of the turn), the same id and art; the coin says which side came up; keyword tooltips; the AI's
## valuation of the gamble; and saves made before the rename keep their copies, decks and loadouts.

const ID: String = "B-22"


func before_each() -> void:
	CardSet.load_all()
	Session.save_enabled = false
	Session.new_game()


func after_all() -> void:
	Session.save_enabled = false
	Session.new_game()


func _clock() -> CardData:
	return CardSet.card(ID)


## A game with the Clock on a 3/3 of seat 0, at the start of seat 0's turn, before combat.
func _attached(seed_value: int, attack: int = 3) -> Array:
	var game: GameState = GameFactory.blank_game(seed_value)
	var unit: CardInstance = GameFactory.add_to_field(game, 0, GameFactory.vanilla(attack, 3))
	var tool: CardInstance = GameFactory.add_to_field(game, 0, _clock())
	game.attach_tool(tool, unit)
	return [game, unit, tool]


func test_the_name_and_the_text() -> void:
	var card: CardData = _clock()
	assert_eq(card.display_name, "Beefcake Alarm Clock")
	assert_eq(card.id, ID, "the id stays")
	assert_true(card.rules_text.contains("Exhaust, pay 1: attach to target unit you control."), card.rules_text)
	assert_true(card.rules_text.contains("Heads: attached unit gets +3/+0, Hustle and Bulldoze until the end of your turn."), card.rules_text)
	assert_true(card.rules_text.contains("Tails: attached unit becomes exhausted."), card.rules_text)
	assert_false(card.rules_text.contains("Sucker Punch"))
	assert_true(ResourceLoader.exists("res://assets/art/cards/%s.webp" % ID) or ResourceLoader.exists("res://assets/art/cards/%s.png" % ID) or card.art != null, "the art stays")
	for other: CardData in CardSet.all_cards():
		assert_ne(other.display_name, "Alarm-ish Clock", "no card carries the old name")


func test_the_tooltips_explain_hustle_and_bulldoze() -> void:
	var names: Array[String] = []
	for entry: Array in KeywordInfo.entries_for(_clock()):
		names.append(str(entry[0]))
	assert_true(names.has("Hustle"), str(names))
	assert_true(names.has("Bulldoze"), str(names))
	assert_false(names.has("Sucker Punch"), str(names))


func test_heads_and_tails_do_what_the_card_says_and_end_with_the_turn() -> void:
	var heads: int = 0
	var tails: int = 0
	for seed_value: int in range(1, 25):
		var set_up: Array = _attached(seed_value)
		var game: GameState = set_up[0]
		var unit: CardInstance = set_up[1]
		unit.exhausted = false
		while game.phase != GameState.Phase.COMBAT and not game.is_over():
			game.advance_phase()
		var flips: int = GameFactory.count_events(game, GameEvent.Type.COIN_FLIPPED)
		assert_eq(flips, 1, "one coin at the beginning of combat (seed %d)" % seed_value)
		if unit.exhausted:
			tails += 1
			assert_eq(game.get_attack(unit), 3, "tails: no bonus")
			assert_false(game.unit_has_keyword(unit, CardEnums.Keyword.HUSTLE))
		else:
			heads += 1
			assert_eq(game.get_attack(unit), 6, "heads: +3/+0")
			assert_eq(game.get_defense(unit), 3)
			assert_true(game.unit_has_keyword(unit, CardEnums.Keyword.HUSTLE), "heads: Hustle")
			assert_true(game.unit_has_keyword(unit, CardEnums.Keyword.BULLDOZE), "heads: Bulldoze")
			GameFactory.pass_turn(game)
			assert_eq(game.get_attack(unit), 3, "gone at the end of the turn")
			assert_false(game.unit_has_keyword(unit, CardEnums.Keyword.BULLDOZE))
	assert_gt(heads, 4, "both sides come up (%d heads, %d tails)" % [heads, tails])
	assert_gt(tails, 4, "both sides come up (%d heads, %d tails)" % [heads, tails])


func test_no_coin_on_the_opponents_turn() -> void:
	var set_up: Array = _attached(3)
	var game: GameState = set_up[0]
	GameFactory.pass_turn(game)
	var before: int = GameFactory.count_events(game, GameEvent.Type.COIN_FLIPPED)
	assert_eq(game.active, 1)
	while game.phase != GameState.Phase.COMBAT and not game.is_over():
		game.advance_phase()
	assert_eq(GameFactory.count_events(game, GameEvent.Type.COIN_FLIPPED), before, "only at the beginning of combat on YOUR turn")


func test_the_coin_says_which_side_came_up() -> void:
	assert_eq(BattleBoard.coin_words(1), "HEADS!")
	assert_eq(BattleBoard.coin_words(0), "TAILS!")
	assert_ne(BattleBoard.coin_color(1), BattleBoard.coin_color(0))
	var set_up: Array = _attached(1)
	var game: GameState = set_up[0]
	var tool: CardInstance = set_up[2]
	var log: BattleLog = BattleLog.new()
	add_child_autofree(log)
	log.setup(game, "Foe", {})
	for side: int in [1, 0]:
		var event: GameEvent = GameEvent.new()
		event.type = GameEvent.Type.COIN_FLIPPED
		event.player = 0
		event.card = tool.uid
		event.amount = side
		var line: String = log.describe(event)
		assert_true(line.contains("Beefcake Alarm Clock"), line)
		assert_true(line.contains("heads" if side == 1 else "tails"), line)
		assert_false(line.contains("tails" if side == 1 else "heads"), line)
	var board: String = FileAccess.get_file_as_string("res://ui/battle/battle_board.gd")
	assert_true(board.contains("coin_words(event.amount)"), "the board shows the words over the card that flipped")


func test_the_ai_values_the_gamble_by_the_units_own_attack() -> void:
	var ai: AIEvaluator = AIEvaluator.new(AIPersonality.new())
	assert_true(AIEvaluator.is_gamble_tool(_clock()))
	var worth: Array[float] = []
	for attack: int in [1, 3, 6]:
		var set_up: Array = _attached(1, attack)
		worth.append(ai.gamble_worth(set_up[0], set_up[2]))
	assert_gt(worth[0], 0.0, "on a small unit the coin is worth it (+3 or nothing much lost)")
	assert_almost_eq(worth[1], 0.0, 0.01, "on a 3-attack unit it evens out")
	assert_lt(worth[2], 0.0, "on a big hitter tails costs more than heads gives")
	assert_gt(worth[0], worth[1])
	assert_gt(worth[1], worth[2])
	# and the board's worth follows: the same Clock is worth more on the 1/3 than on the 6/3
	var small: Array = _attached(1, 1)
	var big: Array = _attached(1, 6)
	var plain_small: GameState = GameFactory.blank_game(1)
	GameFactory.add_to_field(plain_small, 0, GameFactory.vanilla(1, 3))
	var plain_big: GameState = GameFactory.blank_game(1)
	GameFactory.add_to_field(plain_big, 0, GameFactory.vanilla(6, 3))
	var gain_small: float = ai.board_value(small[0], (small[0] as GameState).players[0]) - ai.board_value(plain_small, plain_small.players[0])
	var gain_big: float = ai.board_value(big[0], (big[0] as GameState).players[0]) - ai.board_value(plain_big, plain_big.players[0])
	assert_gt(gain_small, gain_big, "the AI would rather hang it on the small unit (%.2f against %.2f)" % [gain_small, gain_big])
	# no other Tool is a gamble
	for card: CardData in CardSet.all_cards():
		if card.is_tool() and card.id != ID:
			assert_false(AIEvaluator.is_gamble_tool(card), card.display_name)


func test_a_save_from_before_the_rename_keeps_its_copies_decks_and_loadouts() -> void:
	# a real save of the Nov 16 build with the Clock in its collection, its deck and its saved decks
	var path: String = "res://tests/fixtures/old_saves/nov16_refusemancer_capital_ready.json"
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary
	var owned_before: int = 0
	for id: Variant in data["owned"] as Array:
		owned_before += 1 if str(id) == ID else 0
	assert_gt(owned_before, 0, "the fixture owns the card")
	var in_text: int = FileAccess.get_file_as_string(path).count("\"%s\"" % ID)
	assert_gt(in_text, owned_before, "and has it in a deck too")
	assert_true(Session.from_dict(data), "the old save loads")
	assert_eq(Session.profile.owned_copies(ID), mini(owned_before, 3), "the owned copies are kept")
	var in_deck: int = 0
	for card: CardData in Session.deck.cards:
		if card.id == ID:
			in_deck += 1
			assert_eq(card.display_name, "Beefcake Alarm Clock", "under its new name")
	assert_gt(in_deck, 0, "the deck in use still holds it")
	assert_eq(Session.card_by_id(ID).display_name, "Beefcake Alarm Clock")
	# through today's format and back: still there
	var again: Dictionary = Session.to_dict()
	Session.new_game()
	assert_true(Session.from_dict(again))
	assert_eq(Session.profile.owned_copies(ID), mini(owned_before, 3))
	assert_false(JSON.stringify(again).contains("Alarm-ish"), "the save stores the id, never the name")
