extends GutTest
## Dec 4, Part E1: on the card reward screen the "AT CAP: becomes essence" note sits under its own card, inside the card row, and the
## instructions ("Click a card to choose it...") start below it, clear of every note and every card.


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func after_each() -> void:
	Session.pending_reward = null


func _screen(capped: Array[int]) -> RewardsScreen:
	var offer: RewardOffer = RewardOffer.new()
	offer.gold = 60
	offer.xp = 45
	offer.enemy_name = "Rival Lifter at Base Camp"
	offer.cards = RewardGenerator.card_choices(Session.content, Session.profile, Session.rng, 3, false)
	# Dec 31: the three are random, and one may be a starter card the new deck already holds at its cap; take that copy cap out of
	# the picture (the test names the cards it wants capped)
	for card: CardData in offer.cards:
		while Session.at_copy_cap(card) and Session.profile.owned_cards.has(card):
			Session.profile.owned_cards.erase(card)
	for index: int in capped:
		while not Session.at_copy_cap(offer.cards[index]):
			Session.profile.owned_cards.append(offer.cards[index])
	offer.reroll_price = 340
	offer.reroll = func() -> Array[CardData]: return offer.cards
	Session.pending_reward = offer
	var screen: RewardsScreen = (load("res://scenes/rewards.tscn") as PackedScene).instantiate() as RewardsScreen
	add_child_autofree(screen)
	await wait_process_frames(4)
	return screen


func _rect(node: Control) -> Rect2:
	return node.get_global_rect()


func test_the_cap_note_sits_under_its_card_and_the_instructions_are_clear_of_it() -> void:
	var screen: RewardsScreen = await _screen([0, 2] as Array[int])
	var where: Label = screen.find_child("WhereLabel", true, false) as Label
	assert_true(where.text.begins_with("Click a card to choose it"))
	var notes: Array[Node] = screen.find_children("AtCapTag", "Label", true, false)
	assert_eq(notes.size(), 2, "the two cards at their cap are marked")
	for node: Node in notes:
		var note: Label = node as Label
		var holder: Control = note.get_parent() as Control
		assert_true(_rect(holder).encloses(_rect(note)), "the note is inside its own card's room (%s in %s)" % [_rect(note), _rect(holder)])
		assert_false(_rect(note).intersects(_rect(where)), "the instructions do not touch the note")
		assert_true(_rect(note).position.y >= _rect(holder).position.y + CardView.SIZE.y * 0.8, "under the card, not over it")
		assert_true(_rect(where).position.y >= _rect(note).end.y, "the instructions are lower")
		# the whole note fits the width of its card
		assert_true(note.get_theme_font(&"font").get_string_size(note.text, HORIZONTAL_ALIGNMENT_LEFT, -1, note.get_theme_font_size(&"font_size")).x <= note.size.x)
	for view: CardView in screen._cards:
		assert_false(_rect(view.get_parent() as Control).intersects(_rect(where)), "nor any card")
	# every card of the row keeps the same height, so the three stay level
	var heights: Array[float] = []
	for view: CardView in screen._cards:
		heights.append((view.get_parent() as Control).size.y)
	assert_eq(heights.min(), heights.max())
	# the screen still fits: 1920x1080 and, scaled, 1280x720 (one layout)
	assert_true(_rect(screen._panel).size.y <= 1080.0, "the panel fits the screen (%s)" % str(_rect(screen._panel).size))
	assert_true(_rect(screen._take_button).end.y <= _rect(screen._panel).end.y)


func test_a_row_with_no_card_at_its_cap_is_as_tall_as_before() -> void:
	var screen: RewardsScreen = await _screen([] as Array[int])
	assert_eq(screen.find_children("AtCapTag", "Label", true, false).size(), 0)
	for view: CardView in screen._cards:
		assert_almost_eq((view.get_parent() as Control).custom_minimum_size.y, CardView.SIZE.y * 0.8, 0.5)
