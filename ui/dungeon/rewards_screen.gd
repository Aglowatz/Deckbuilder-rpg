class_name RewardsScreen
extends Control
## After a victory: gold and a choice of one card (Part C: on the trial's first clear, the choice
## is restricted to the player's own element - see Session.complete_battle). After the boss,
## Session.complete_trial() runs and this shows the "Trial Complete" step.

var _offer: RewardOffer
var _panel: PanelContainer
var _column: VBoxContainer
var _cards: Array[CardView] = []
var _selected: int = -1
var _take_button: FancyButton
var _where_label: Label
## Dec 31 (Part C2): the room a hover-grown card needs: between two cards, and above and below the row.
## Under the row there is also room for the "You own 1/3" plate that hangs below the grown card.
const CARD_GAP: float = 40.0
const ZOOM_ROOM_TOP: float = 36.0
const ZOOM_ROOM_BOTTOM: float = 86.0
## The column's spacing (14 before Dec 31): what the row's room costs in height is won back here, so the tallest panel still fits.
const COLUMN_GAP: int = 11
var _to_deck: bool = false
var _screenshot_args: Dictionary = {}
var _card_row: HBoxContainer
var _reroll_button: FancyButton
var _boss_talk_done: bool = false
## Fresh eyes Oct 30: the hovered (else the chosen) card's keywords, explained under the row - a reward cannot be judged on "Hustle." alone.
var _keyword_help: VBoxContainer


func screenshot_prepare(args: Dictionary) -> void:
	_screenshot_args = args


var _holding_toasts: bool = false


func _exit_tree() -> void:
	if _holding_toasts and Session.toasts != null:
		Session.toasts.release()
		_holding_toasts = false


func _ready() -> void:
	PickGuard.register(self)  # Dec 17 (Part B): watched - never open under a live dialogue
	PadFocus.register(self)  # controller support (Oct 26): the pad focuses this screen's buttons
	# Overnight Oct 31 - Nov 1 (mid-game critic #15): toasts (a feat earned by the fight) wait until the pick is made.
	if Session.toasts != null:
		Session.toasts.hold()
		_holding_toasts = true
	SceneManager.pause_allowed = false
	Audio.play_music(StringName(MusicDirector.dungeon_exploration(MusicDirector.session_dungeon_id())))
	if Session.pending_reward == null:
		# Launched directly (screenshots): fake a boss reward.
		Session.ensure_game()
		var offer: RewardOffer = RewardOffer.new()
		offer.gold = 120
		offer.enemy_name = "Hollow Warden"
		offer.is_boss = str(_screenshot_args.get("boss", "true")) == "true"
		offer.cards = RewardGenerator.card_choices(Session.content, Session.profile, Session.rng, 3, offer.is_boss)
		offer.reroll_price = Economy.reroll_price(Session.profile.level)
		offer.reroll = func() -> Array[CardData]: return RewardGenerator.card_choices(Session.content, Session.profile, Session.rng, 3, offer.is_boss)
		Session.pending_reward = offer
		# Dec 4 (screenshots): `--at_cap=true` - the first and the last card offered are already owned to their cap
		if _screenshot_args.has("at_cap"):
			for capped: int in [0, offer.cards.size() - 1]:
				while not Session.at_copy_cap(offer.cards[capped]):
					Session.profile.owned_cards.append(offer.cards[capped])
		if _screenshot_args.has("board"):
			offer.board_key = str(_screenshot_args["board"])
		Session.trial_finished = offer.is_boss
	_offer = Session.pending_reward
	# Oct 19: the place of the fight just won (its battleboard, blurred) - it used to be the arena for every dungeon.
	add_child(PostBattleBackdrop.for_board(_offer.board_key if not _offer.board_key.is_empty() else PostBattleBackdrop.dungeon_board_key()))
	var center: CenterContainer = CenterContainer.new()
	UIKit.full_rect(center)
	add_child(center)
	_panel = UIKit.panel()
	center.add_child(_panel)
	_column = UIKit.vbox(COLUMN_GAP)
	_panel.add_child(_column)
	_build_rewards()
	if _screenshot_args.has("warden"):  # Fable Nov 12c (A2): the shot of the Warden's closing words
		_play_warden_closing.call_deferred(func() -> void: pass)
	# The battle's own result already rang STG-VICTORY a moment ago; a second fanfare would stack on it.


func _build_rewards() -> void:
	_column.add_child(UIKit.label("Victory!", &"TitleLabel", 72, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	_column.add_child(UIKit.label("%s is defeated." % _offer.enemy_name, &"", 24, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER))
	var gold_row: HBoxContainer = UIKit.hbox(12)
	gold_row.alignment = BoxContainer.ALIGNMENT_CENTER
	gold_row.add_child(IconArt.glyph_or("ICON-GOLD", CardIcons.ui("coins"), UIStyle.GOLD, 44.0))
	var gold_label: Label = UIKit.label("+0 gold", &"", 40, UIStyle.GOLD)
	gold_label.add_theme_font_override("font", UIStyle.font_title())
	gold_row.add_child(gold_label)
	_column.add_child(gold_row)
	var count: Tween = create_tween()
	count.tween_interval(0.4)
	count.tween_method(func(value: float) -> void: gold_label.text = "+%d gold" % roundi(value), 0.0, float(_offer.gold), 0.8)
	count.tween_callback(func() -> void: Audio.sfx(&"coins"))
	if _offer.xp > 0:
		_column.add_child(UIKit.label("+%d XP" % _offer.xp, &"", 22, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER))
	# Overnight Nov 4-5, Part 2.2: the boss is down, so the run's gold is paid again (Session.pay_clear_bonus does it as the dungeon closes).
	var bonus: int = Session.clear_bonus_preview(_offer.gold) if Session.trial_finished else 0
	if bonus > 0:
		var bonus_label: Label = UIKit.label("Clear bonus: +%d gold  (the gold this dungeon's rooms paid you, once more)" % bonus, &"", 26, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		bonus_label.name = "ClearBonus"
		_column.add_child(bonus_label)
	if _offer.cards.is_empty():
		_add_buttons()
		return
	# Cards Oct 27, Part 3: in the tutorial cave the pick joins the deck; everywhere else it goes to the collection, for the Deck Station.
	_to_deck = Session.rewards_go_to_deck()
	# Dec 31 (Part E): a prize pick says so, in gold, over the cards (the first boss of a campaign): its name leads the heading and
	# one plain line under it says what is special about these cards
	var heading: Label = UIKit.label("Choose a card for your deck" if _to_deck else "Choose a card for your collection", &"HeadingLabel", 28, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	_column.add_child(heading)
	if not _offer.prize_title.is_empty():
		heading.name = "PrizeLine"
		heading.text = "%s: %s" % [_offer.prize_title, heading.text.to_lower()]
		heading.add_theme_color_override("font_color", UIStyle.GOLD)
		var prize_note: Label = UIKit.label(_offer.prize_note, &"", 20, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
		prize_note.name = "PrizeNote"
		_column.add_child(prize_note)
	# Dec 31 (Part C2, the critic's a1080_06): a card grows under the pointer (to 450 px tall). The row keeps that much room round
	# every card, so the grown card covers neither the heading, a neighbour's name nor the "joins your deck" line.
	_card_row = UIKit.hbox(int(CARD_GAP))
	_card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var row_room: MarginContainer = MarginContainer.new()
	row_room.name = "CardRowRoom"
	row_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row_room.add_theme_constant_override("margin_top", int(ZOOM_ROOM_TOP))
	row_room.add_theme_constant_override("margin_bottom", int(ZOOM_ROOM_BOTTOM))
	row_room.add_child(_card_row)
	_column.add_child(row_room)
	_fill_cards()
	_where_label = UIKit.label("", &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	_where_label.name = "WhereLabel"
	_where_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_where_label.custom_minimum_size = Vector2(760, 0)
	_column.add_child(_where_label)
	no_pick = NoPickWarning.make(24)
	no_pick.custom_minimum_size = Vector2(760, 0)
	_column.add_child(no_pick)
	_keyword_help = UIKit.vbox(2)
	_keyword_help.name = "KeywordHelp"
	_keyword_help.alignment = BoxContainer.ALIGNMENT_CENTER
	_column.add_child(_keyword_help)
	if not _to_deck and Session.take_collection_tip():
		var tip: Label = UIKit.label("New: cards you win go to your collection, not straight into your deck. Build them in at the Deck Station in Crosspath once this run is over: a dungeon is played with the deck you brought.", &"", 20, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		tip.name = "CollectionTip"
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip.custom_minimum_size = Vector2(760, 0)
		_column.add_child(tip)
	_add_buttons()
	# Fresh eyes Oct 30: the middle card starts chosen, so "Take" is the live gold button from the first frame (with nothing chosen the
	# plain "Skip card" read as the primary button and the critic skipped the first reward).
	# Fable pass Nov 1 (Part 7): the rarest card starts chosen (a critic took an Uncommon over an Epic with E); ties keep the middle.
	# Fix pass Nov 7 (item 5, C1 F5): nothing starts chosen - E had been taught as "continue" and took the pre-selected card. The gold
	# button asks for a pick instead, and E / Enter only take a card the player chose.
	if not _cards.is_empty():
		_await_pick()
	if not _offer.prize_title.is_empty():
		_celebrate_prize()


## Dec 31 (Part E): the prize pick's short moment (about a second, nothing to wait for or click through). The gold line swells
## once, the cards arrive one after another, each with the pack's card flip, and the Epic one rings as it lands. One small chime,
## not a second fanfare: the battle's victory sting has only just played.
const PRIZE_CARD_STEP: float = 0.16
var prize_celebrated: bool = false


func _celebrate_prize() -> void:
	prize_celebrated = true
	var line: Control = _column.get_node_or_null("PrizeLine") as Control
	if line != null:
		line.pivot_offset = line.get_combined_minimum_size() / 2.0
		line.modulate = Color(1.6, 1.4, 0.8, 0.0)
		var swell: Tween = create_tween()
		swell.tween_property(line, "modulate", Color(1.3, 1.2, 0.9, 1.0), 0.25)
		swell.tween_property(line, "modulate", Color.WHITE, 0.5)
	for index: int in range(_cards.size()):
		var view: CardView = _cards[index]
		if not is_instance_valid(view):
			continue
		var epic: bool = view.data != null and int(view.data.rarity) >= int(CardEnums.Rarity.EPIC)
		view.modulate.a = 0.0
		var arrive: Tween = create_tween()
		arrive.tween_interval(0.3 + PRIZE_CARD_STEP * float(index))
		arrive.tween_callback(func() -> void: Audio.sfx(&"pack_reveal_rare" if epic else &"pack_flip", -6.0))
		arrive.tween_property(view, "modulate:a", 1.0, 0.18)
		if epic:
			arrive.tween_property(view, "modulate", Color(1.35, 1.25, 1.0, 1.0), 0.12)
			arrive.tween_property(view, "modulate", Color.WHITE, 0.4)


## Dec 4 (Part E1): the room under a card for its "AT CAP: becomes essence" note.
const CAP_NOTE_ROOM: float = 32.0


## The card views of the offer's current cards, in the card row (built once, and again after a reroll).
func _fill_cards() -> void:
	# Dec 4 (Part E1): the "AT CAP" note hung below its card, outside the card's own room, and ran into the line under the row
	# ("Click a card to choose it..."). When any card of the row is at its cap, every card's holder is that much taller: the note
	# sits neatly under its card, inside the row, and the instructions start below it.
	var cap_room: float = 0.0
	for offered: CardData in _offer.cards:
		if Session.at_copy_cap(offered):
			cap_room = CAP_NOTE_ROOM
	for index: int in range(_offer.cards.size()):
		var holder: Control = Control.new()
		holder.custom_minimum_size = CardView.SIZE * 0.8 + Vector2(0, cap_room)
		var view: CardView = CardView.create(_offer.cards[index], CardView.Mode.FULL)
		holder.add_child(view)
		CardView.fit(view, 0.8)
		view.gui_event.connect(func(_v: CardView, event: InputEvent) -> void:
			var click: InputEventMouseButton = event as InputEventMouseButton
			if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
				_select(index))
		PadClick.enable(view)  # controller support (Oct 26): A picks the card
		view.hovered.connect(func(_v: CardView) -> void:
			Audio.sfx(&"card_hover", -12.0)
			_show_keywords(_offer.cards[index]))
		view.unhovered.connect(func(_v: CardView) -> void:
			_show_keywords(_offer.cards[_selected] if _selected >= 0 and _selected < _offer.cards.size() else null))
		# Nov 18 day (Part 3): the hovered / focused card grows to the battle preview's size (it replaced a 14 px lift).
		holder.pivot_offset = CardView.SIZE * 0.8 * 0.5
		CardHoverZoom.attach(holder, view)
		OwnedCaption.attach(holder, _offer.cards[index])  # Dec 17 (Part D): a fight's reward
		if Session.at_copy_cap(_offer.cards[index]):
			# Overnight Nov 7-8, Part 0 (critic CF #4): marked before the choice.
			# Dec 17 (Part D): a Pathless card at its cap becomes gold, not essence; the note says which
			var becomes_gold: bool = int(Essence.conversion(_offer.cards[index]).get("gold", 0)) > 0
			var tag: Label = UIKit.label("AT CAP: becomes gold" if becomes_gold else "AT CAP: becomes essence", &"", 16, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
			tag.name = "AtCapTag"
			tag.position = Vector2(0, CardView.SIZE.y * 0.8 + 6.0)
			tag.size = Vector2(CardView.SIZE.x * 0.8, CAP_NOTE_ROOM - 8.0)
			tag.clip_text = true
			holder.add_child(tag)
		_card_row.add_child(holder)
		_cards.append(view)


## Oct 29, Phase 2: pays the reroll and shows three fresh cards in the same row; the button goes once used.
func _reroll() -> void:
	if not Session.reroll_dungeon_pick(_offer):
		Audio.sfx(&"ui_error", -4.0)
		return
	Audio.sfx(&"card_shuffle")
	for holder: Node in _card_row.get_children():
		holder.queue_free()
	_cards.clear()
	_selected = -1
	_fill_cards()
	_await_pick()
	if _reroll_button != null:
		_reroll_button.queue_free()
		_reroll_button = null
	if InputDevice.using_pad() and not _cards.is_empty():
		_cards[0].grab_focus.call_deferred()


func _add_buttons() -> void:
	var buttons: HBoxContainer = UIKit.hbox(16)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_column.add_child(buttons)
	_take_button = FancyButton.make("Take card" if not _offer.cards.is_empty() else "Continue", &"PrimaryButton", Vector2(240, 60))
	_take_button.disabled = not _offer.cards.is_empty()
	_take_button.pressed.connect(_confirm)
	buttons.add_child(_take_button)
	if not _offer.cards.is_empty():
		# Dec 30 (Part E): named for what it does ("Skip card" read as "next")
		var skip: FancyButton = FancyButton.make("No reward", &"", Vector2(200, 60))
		skip.name = "NoRewardButton"
		skip.pressed.connect(func() -> void:
			_selected = -1
			_confirm())
		buttons.add_child(skip)
		# Oct 29, Phase 2: one reroll for gold (the late sink, inside dungeons too); greyed out when the purse is short.
		if _offer.can_reroll():
			_reroll_button = FancyButton.make("Reroll (%d gold)" % _offer.reroll_price, &"", Vector2(200, 60))
			_reroll_button.name = "RerollButton"
			_reroll_button.disabled = Session.gold < _offer.reroll_price
			_reroll_button.tooltip_text = "Not enough gold (you have %d)." % Session.gold if _reroll_button.disabled else "Pay %d gold for three different cards. Once per pick." % _offer.reroll_price
			_reroll_button.pressed.connect(_reroll)
			buttons.add_child(_reroll_button)


## Fix pass Nov 7 (item 5): no card chosen yet - the gold button says what to do and stays shut until a card is clicked (or 1-3 / arrows).
func _await_pick() -> void:
	_selected = -1
	_take_button.disabled = true
	_take_button.text = "Choose a card"
	if _where_label != null:
		_where_label.text = "Click a card to choose it (or press 1-%d), then take it. Or choose No reward." % _cards.size()


## The index of the rarest card of the offer; the middle card among equals.
func _best_index() -> int:
	var best: int = 1 if _offer.cards.size() > 1 else 0
	for index: int in range(_offer.cards.size()):
		if int(_offer.cards[index].rarity) > int(_offer.cards[best].rarity):
			best = index
	return best


func _select(index: int, quiet: bool = false) -> void:
	_selected = index
	if no_pick != null and is_instance_valid(no_pick):
		no_pick.cancel()
	if not quiet:
		Audio.sfx(&"ui_select")
	for i: int in range(_cards.size()):
		_cards[i].set_glow(CardView.Glow.SELECTED if i == index else CardView.Glow.NONE)
		_cards[i].modulate = Color.WHITE if i == index else Color(0.7, 0.7, 0.78)
	_take_button.disabled = false
	_take_button.text = "Take %s" % _offer.cards[index].display_name
	if _where_label != null:
		var picked: CardData = _offer.cards[index]
		if Session.at_copy_cap(picked):
			# Overnight Nov 7-8, Part 0 (critic CF #4): say it before the choice - a capped pick becomes essence (or gold), it does not join.
			var conversion: Dictionary = Essence.conversion(picked)
			_where_label.text = "You already own the most copies of %s allowed: taking it gives %s instead." % [picked.display_name, Essence.message(picked, conversion).get_slice(" converted into ", 1).trim_suffix(".")]
		else:
			_where_label.text = ("%s joins your deck." if _to_deck else "Take it and %s goes to your collection (find it at the Deck Station).") % picked.display_name
	_show_keywords(_offer.cards[index])


## Fresh eyes Oct 30: the card's keywords and the resources its text names, each with its one-line meaning (KeywordInfo, as the Deck
## Station's hover preview shows them); nothing for a card without any.
func _show_keywords(card: CardData) -> void:
	if _keyword_help == null:
		return
	for child: Node in _keyword_help.get_children():
		child.queue_free()
	if card == null:
		return
	for entry: Array in KeywordInfo.entries_for(card):
		var line: Label = UIKit.label("%s: %s" % [str(entry[0]), str(entry[1])], &"", 19, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
		line.name = "Keyword_%s" % str(entry[0]).replace(" ", "_")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size = Vector2(900, 0)
		_keyword_help.add_child(line)
	if InputDevice.using_pad() and _take_button.is_visible_in_tree():
		_take_button.grab_focus.call_deferred()  # Fixes Oct 27: the next A takes it


## Fixes Oct 27, Part 1: the pad starts on the first card of the pick (else the first button).
func pad_first_focus() -> Control:
	if not _cards.is_empty() and _cards[0].focus_mode != Control.FOCUS_NONE:
		return _cards[0]
	return _take_button


## Fixes Oct 27, Part 1: the keyboard chooses too - Left / Right step the chosen card, 1-3 choose one, Enter / Space / E takes it.
func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if _cards.is_empty() or not is_instance_valid(_take_button) or key == null or not key.pressed or key.echo or InputDevice.using_pad() or PadFocus.top_root(get_tree()) != self:
		return
	# Overnight Nov 10-11 (Part 4, resumed Nov 11): once the pick is taken or skipped the keys belong to what follows - after "Skip card"
	# the cards and the Take button were still alive, so every E went to "E never takes a card you did not choose" (swallowed) and the
	# boss's closing words (Primm's: the way to the ending) never advanced on E.
	if _confirmed or not _panel.is_visible_in_tree():
		return
	var index: int = -1
	if key.keycode >= KEY_1 and key.keycode <= KEY_9:
		index = int(key.keycode - KEY_1)
	elif key.keycode == KEY_LEFT or key.keycode == KEY_A:
		index = maxi(0, _selected - 1) if _selected >= 0 else 0
	elif key.keycode == KEY_RIGHT or key.keycode == KEY_D:
		index = mini(_cards.size() - 1, _selected + 1)
	elif UiInput.is_confirm(event) and _selected < 0:
		get_viewport().set_input_as_handled()  # Fix pass Nov 7: E never takes or skips a card the player did not choose
		_confirm_without_pick(event)
		return
	elif UiInput.is_confirm(event) and _selected >= 0 and is_instance_valid(_take_button) and not _take_button.disabled and _take_button.is_visible_in_tree():  # Oct 31 - Nov 1: the button is gone once a card is taken (20 SCRIPT ERRORs on E)
		get_viewport().set_input_as_handled()
		_take_button.pressed.emit()
		return
	if index < 0 or index >= _cards.size():
		return
	_select(index)
	get_viewport().set_input_as_handled()


## Dec 30 (Part E): the confirm key with no card picked warns first ("You haven't picked a card. Press E again to leave with no
## reward."); the second press leaves with no reward, any other input takes the warning back (NoPickWarning).
var no_pick: NoPickWarning


func _confirm_without_pick(event: InputEvent = null) -> void:
	if no_pick == null or not is_instance_valid(no_pick):
		Audio.sfx(&"ui_error", -10.0)
		return
	if no_pick.confirm_pressed(event):
		_selected = -1
		_confirm()


## The pad's confirm with nothing focused (a focused card or button takes A itself) follows the same rule.
func _unhandled_input(event: InputEvent) -> void:
	if _cards.is_empty() or _confirmed or not InputDevice.using_pad() or not UiInput.is_confirm(event):
		return
	if not is_instance_valid(_take_button) or not _panel.is_visible_in_tree() or PadFocus.top_root(get_tree()) != self:
		return
	get_viewport().set_input_as_handled()
	if _selected >= 0 and not _take_button.disabled:
		_take_button.pressed.emit()
	else:
		_confirm_without_pick(event)


## Overnight Nov 9: a second press of Take / Skip (a double click, or E right after a click) is ignored - it used to apply the rewards again,
## stack a second level-up panel and run the after-rewards step twice.
var _confirmed: bool = false


func _confirm() -> void:
	if _confirmed:
		return
	_confirmed = true
	if is_instance_valid(_take_button):
		_take_button.disabled = true
	if _selected >= 0:
		_offer.taken = _offer.cards[_selected]
	var was_boss: bool = _offer.is_boss
	var first_clear: bool = not Session.flag(&"trial_cleared")
	var continues: bool = Session.apply_rewards()
	if not _offer.levels_gained.is_empty():
		var screen: LevelUpScreen = LevelUpScreen.new()
		screen.setup(_offer.levels_gained)
		add_child(screen)
		screen.finished.connect(func() -> void:
			screen.queue_free()
			_after_rewards(continues, was_boss, first_clear))
		return
	_after_rewards(continues, was_boss, first_clear)


func _after_rewards(continues: bool, was_boss: bool, first_clear: bool) -> void:
	# Oct 21: a boss's closing story scene (Crumb in the Paste Works, Siphon and his daughter) before the dungeon wraps up.
	var boss: DungeonMap.MapNode = Session.dungeon_map.boss() if Session.dungeon_map != null else null
	if was_boss and not continues and boss != null and not _boss_talk_done:
		var talk: String = BossTalks.after_boss(boss, Session.dungeon_key, Session.run)
		if StoryScenes.should_play(talk, Session.flags):
			_boss_talk_done = true
			_panel.visible = false
			var dialogue: DialogueBox = DialogueBox.new()
			add_child(dialogue)
			StoryScenePlayer.play(dialogue, talk, _after_rewards.bind(continues, was_boss, first_clear))
			return
	if Session.main_dungeon_active and was_boss and not continues:
		_main_boss_epilogue()
		return
	if Session.mini_active and was_boss and not continues:
		Session.finish_mini_dungeon(true)
		return
	if continues or not was_boss:
		SceneManager.change_scene("res://scenes/dungeon_map.tscn")
		return
	# Fable Nov 12c (A2): the Cave Warden's closing words come in the dialogue box with his picture, like every other speaker (they
	# used to be plain text in the "Through the Forgotten Cave" panel); the line that describes him going dark is narration.
	if first_clear and not _warden_done:
		_warden_done = true
		_play_warden_closing(_after_rewards.bind(continues, was_boss, first_clear))
		return
	_panel.visible = true
	Session.complete_trial()
	_show_trial_complete(first_clear)


const WARDEN_NPC_ID: String = "NPC-WARDEN"
const WARDEN_AFTER_KEY: String = "tutorial.warden.after"
var _warden_done: bool = false


func _play_warden_closing(then: Callable) -> void:
	_panel.visible = false
	var closing: DialogueBox = DialogueBox.new()
	closing.name = "WardenClosing"
	add_child(closing)
	var narrated: Array[String] = warden_narration()
	closing.start("", warden_spoken(), WARDEN_NPC_ID)
	closing.finished.connect(func() -> void:
		if narrated.is_empty():
			then.call()
		else:
			closing.start("", narrated)
			closing.finished.connect(then, CONNECT_ONE_SHOT), CONNECT_ONE_SHOT)


## The Warden's own closing words (the first line of `tutorial.warden.after`); the rest of the beat describes him and is narration.
static func warden_spoken() -> Array[String]:
	var lines: Array[String] = StoryText.shared().get_lines(WARDEN_AFTER_KEY)
	return lines.slice(0, 1)


static func warden_narration() -> Array[String]:
	var lines: Array[String] = StoryText.shared().get_lines(WARDEN_AFTER_KEY)
	return lines.slice(1)


## Part E: after a zone dungeon's boss falls: the boss node's closing story lines, then its cutscene (the
## Archdruid cut free from the Rotheart...), then the zone is freed (`Session.finish_main_dungeon`).
func _main_boss_epilogue() -> void:
	var boss: DungeonMap.MapNode = Session.dungeon_map.boss()
	var story: ZoneStoryText = ZoneStoryText.for_zone(MainDungeons.def(Session.dungeon_key).zone_id)
	var finish: Callable = func() -> void: Session.finish_main_dungeon(true)
	var after_scene: Callable = func() -> void:
		if boss != null and not boss.after_scene.is_empty() and CutsceneDefs.has_scene(boss.after_scene):
			var scene: CutsceneScreen = CutsceneScreen.make(boss.after_scene)
			add_child(scene)
			scene.finished.connect(finish, CONNECT_ONE_SHOT)
		else:
			finish.call()
	# The story still of the boss's fall (the stamp shatters, the Rotheart splits, Primm kneels) comes between his closing words and the aftermath scene.
	var after_still: Callable = func() -> void:
		var still: String = StoryStills.after_boss(Session.dungeon_key)
		if still.is_empty():
			after_scene.call()
		else:
			_panel.visible = false
			StoryStillScreen.play(self, still, after_scene)
	if boss != null and not boss.story_after.is_empty():
		_panel.visible = false
		var dialogue: DialogueBox = DialogueBox.new()
		add_child(dialogue)
		dialogue.start("", story.get_lines(HouseOfGainsDungeon.boss_story_key(boss.story_after, Session.run)), NpcRegistry.story_speaker(boss.story_after))
		dialogue.finished.connect(after_still, CONNECT_ONE_SHOT)
	else:
		after_still.call()

## Part C: the boss reward is what actually completes the trial now - there is no separate
## deck-choice step (the starter deck already grew to 45 cards via the 3 on-element reward
## picks). First clear unlocks the town; a replay is just a recap.
func _show_trial_complete(first_clear: bool) -> void:
	for child: Node in _column.get_children():
		child.queue_free()
	Audio.sting(&"STG-DUNGEON")
	_column.add_child(UIKit.label("Through the Forgotten Cave", &"TitleLabel", 64, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	var body_text: String = "The Forgotten Cave is quiet again. You gather what it offered and head back to town."
	if first_clear:
		body_text = "Daylight at last. Your deck is whole, and the way out is open."  # the Warden's words: the dialogue box before this panel (A2)
		Session.town_notice = "The %s deck is yours. The road to town is open." % UIStyle.affinity_name(Session.profile.primary_affinity)
	var text: Label = UIKit.label(body_text, &"", 26, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(1100, 0)
	_column.add_child(text)
	var home: FancyButton = FancyButton.make("Step outside" if first_clear else "Enter town", &"PrimaryButton", Vector2(300, 62))
	home.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	home.pressed.connect(func() -> void:
		if first_clear:
			# Playtest v0.4.0 Part C: straight into Crosspath, beside Elder Maren, with her welcome opening as the town appears.
			# v0.4.2 hotfix: with the loading screen again - the town's first build takes seconds, and a black screen there looked frozen.
			Session.cave_exit_pending = true
		SceneManager.go_to_town())
	_column.add_child(home)
	ConfirmKey.attach(self, home)  # Oct 31 - Nov 1 (first-hour critic): E / Enter / Space step outside too
	UIKit.pop_in(_panel)
