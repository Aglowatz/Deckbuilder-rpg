class_name BattleLog
extends PanelContainer
## Battle feel, Part B: a collapsible log of what just happened ("Gym Bro attacked for 3", "Pink Slip destroyed Village
## Militia"). It only reads the game's events and names; it never touches the rules. Collapsed it is a small button.

const MAX_LINES: int = 40
const PANEL_SIZE: Vector2 = Vector2(330, 300)

var game: GameState
var enemy_name: String = "Enemy"
## uid -> CardData of every card the board has seen (dead cards keep their names).
var names: Dictionary = {}
var lines: Array[String] = []
var expanded: bool = false
var _list: RichTextLabel
var _toggle: FancyButton
var _body: Control
## Who last hurt each unit (uid -> source uid) and the spell being resolved, so a death can say what caused it.
var _hurt_by: Dictionary = {}
var _resolving: int = 0


func setup(game_state: GameState, enemy: String, card_names: Dictionary) -> void:
	game = game_state
	enemy_name = enemy
	names = card_names
	name = "BattleLog"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var column: VBoxContainer = UIKit.vbox(4)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	_body = UIKit.panel(&"DarkPanel")
	_body.custom_minimum_size = PANEL_SIZE
	_body.visible = false
	column.add_child(_body)
	_list = UIKit.rich("", 17, false)
	_list.name = "LogText"
	_list.fit_content = false
	_list.scroll_active = true
	_list.scroll_following = true
	_list.custom_minimum_size = PANEL_SIZE - Vector2(28, 28)
	_body.add_child(_list)
	_toggle = FancyButton.make("Battle log", &"GhostButton", Vector2(TOGGLE_WIDTH, 38))
	_toggle.name = "LogToggle"
	_toggle.add_theme_font_size_override("font_size", 18)
	_toggle.pressed.connect(toggle)
	column.add_child(_toggle)


## Fix pass Nov 7 (item 13): Esc folds an open log away (before the pause menu opens).
func _unhandled_input(event: InputEvent) -> void:
	if expanded and is_visible_in_tree() and UiInput.is_back(event):
		get_viewport().set_input_as_handled()
		toggle()


## Dec 4 (Part C7): the log's button moved (it opened or closed): what sits beside it follows.
signal moved

const TOGGLE_WIDTH: float = 150.0


func toggle() -> void:
	expanded = not expanded
	_body.visible = expanded
	_toggle.text = "Hide log" if expanded else "Battle log"
	# The log grows upward from its button.
	position.y += -(PANEL_SIZE.y + 4.0) if expanded else PANEL_SIZE.y + 4.0
	Audio.sfx(&"ui_tick")
	moved.emit()


func add_event(event: GameEvent) -> void:
	var text: String = describe(event)
	if text.is_empty():
		return
	lines.append(text)
	while lines.size() > MAX_LINES:
		lines.pop_front()
	_list.text = "\n".join(lines)


## One readable line for an event, or "" for the bookkeeping ones (draws, phases, energy).
func describe(event: GameEvent) -> String:
	match event.type:
		GameEvent.Type.TURN_STARTED:
			_hurt_by.clear()
			_resolving = 0
			# Fable pass Nov 10 (Part 2): the turn number the HUD shows (one turn = both players' turns), then whose half it is
			return "[color=#c9b98f]-- Turn %d: %s --[/color]" % [GameState.turn_number_of(event.value), "your turn" if event.player == 0 else "%s's turn" % enemy_name]
		GameEvent.Type.CARD_PLAYED:
			_resolving = event.card if _data(event.card) != null and not _data(event.card).is_unit() else 0
			if _data(event.card) != null and _data(event.card).type == CardEnums.CardType.TRAP and event.player != 0:
				return "%s set a trap" % _who(event.player)
			if event.other != 0:
				return "%s played %s on %s" % [_who(event.player), _card(event.card), _target(event.other)]
			return "%s played %s" % [_who(event.player), _card(event.card)]
		GameEvent.Type.INFRASTRUCTURE_PLAYED:
			return "%s played %s" % [_who(event.player), _card(event.card)]
		GameEvent.Type.SCRIPT_TRIGGERED:
			var trigger: EncounterScripts.Trigger = EncounterScripts.trigger_for_event(event.detail)
			if trigger == null:
				return ""
			return "[color=#ff9f43]%s: %s[/color]" % [trigger.name, trigger.banner if trigger.banner != trigger.name else trigger.text]
		GameEvent.Type.HAND_REVEALED:
			# Fable big pass Nov 23 (Signal Reader): the looker sees the names; the other side only learns that it was looked at
			if event.player != 0:
				return "%s looked at your hand" % _who(event.player)
			if event.detail.is_empty():
				return "[color=#9fd3ff]%s's hand is empty[/color]" % enemy_name
			return "[color=#9fd3ff]%s's hand: %s[/color]" % [enemy_name, ", ".join(event.detail.split("|"))]
		GameEvent.Type.SCRIPT_WARNING:
			return "[color=#ff9f43]%s[/color]" % event.detail
		GameEvent.Type.TRAP_TRIGGERED:
			return "[color=#ffcf70]Trap! %s sprang[/color]" % _card(event.card)
		GameEvent.Type.ATTACKERS_DECLARED:
			return "%s attacked" % _card(event.card)
		GameEvent.Type.BLOCKER_ASSIGNED:
			return "%s blocked %s" % [_card(event.card), _card(event.other)]
		GameEvent.Type.DAMAGE_DEALT:
			if not Targets.is_player(event.other):
				_hurt_by[event.other] = event.card
			if event.amount <= 0:
				return ""
			return "%s hit %s for %d" % [_card(event.card), _target(event.other), event.amount]
		GameEvent.Type.UNIT_DIED:
			var cause: int = int(_hurt_by.get(event.card, _resolving))
			if cause > 0 and cause != event.card:
				return "[color=#ff8a7a]%s destroyed %s[/color]" % [_card(cause), _card(event.card)]
			return "[color=#ff8a7a]%s was destroyed[/color]" % _card(event.card)
		GameEvent.Type.CARD_DRAWN:
			if event.detail == "mirror":
				return "[color=#c9d8ff]Mirrors copied %s into %s hand[/color]" % [_card(event.card), "your" if event.player == 0 else "%s's" % enemy_name]
			return ""
		GameEvent.Type.HP_CHANGED:
			if event.amount > 0:
				# Fix pass Nov 7 (item 14): what healed, when known ("Hollow Stalker's Nourish: Hollow Stalker healed 2 (HP 9)").
				var cause: String = ""
				if event.card > 0 and event.detail != "":
					cause = "%s's %s: " % [_card(event.card), event.detail]
				elif event.detail != "" and event.detail != "shield":
					cause = "%s: " % event.detail
				return "[color=#8fe39a]%s%s healed %d (HP %d)[/color]" % [cause, _who(event.player), event.amount, event.value]
			return ""
		GameEvent.Type.CARD_SENT_BACK:
			return "%s was sent back to hand" % _card(event.card)
		GameEvent.Type.TOKEN_CREATED:
			return "%s got a %s" % [_who(event.player), _card(event.card)]
		GameEvent.Type.ABILITY_ACTIVATED:
			return "%s used an ability" % _card(event.card)
		GameEvent.Type.COMBAT_FOGGED:
			return "%s: all combat damage is prevented this turn" % _card(event.card)
		GameEvent.Type.AMOUNT_CHOSEN:
			# Dec 3 (Part A2): the amount chosen for "use any number of ..." / "use X ..."
			var kind: ResourceKind.Kind = event.value as ResourceKind.Kind
			var what: String = ResourceKind.display_name(kind) if event.amount == 1 else str(ResourceKind.PLURALS[kind])
			if event.amount <= 0:
				return "%s used no %s for %s" % [_who(event.player), str(ResourceKind.PLURALS[kind]), _card(event.card)]
			return "%s used %d %s for %s%s" % [_who(event.player), event.amount, what, _card(event.card), (": " + event.detail) if event.detail != "" else ""]
		GameEvent.Type.STATS_CHANGED:
			if event.amount == 0 and event.value == 0:
				return ""  # Dec 4: a redraw, not a change
			return "%s got %+d/%+d" % [_card(event.card), event.amount, event.value]
		GameEvent.Type.CARD_SHREDDED:
			return "%s was shredded" % _card(event.card)
		GameEvent.Type.COIN_FLIPPED:
			# Dec 17 (Part A): which side came up
			return "%s flipped a coin: [color=%s]%s[/color]" % [_card(event.card), "#ffd76a" if event.amount == 1 else "#a9c4e8", "heads" if event.amount == 1 else "tails"]
		GameEvent.Type.UNIT_REINSTATED:
			return "%s came back from the Refuse Pile" % _card(event.card)
		GameEvent.Type.CONTROL_CHANGED:
			return "[color=#c9a0ff]%s took control of %s[/color]" % [_who(event.player), _card(event.card)]
		GameEvent.Type.GAME_OVER:
			return "[color=#ffd76a]The battle is over[/color]"
	return ""


func _who(player_index: int) -> String:
	return "You" if player_index == 0 else enemy_name


func _data(uid: int) -> CardData:
	if names.has(uid):
		return names[uid] as CardData
	var card: CardInstance = game.find_card(uid) if game != null else null
	return card.data if card != null else null


func _card(uid: int) -> String:
	var data: CardData = _data(uid)
	return "[b]%s[/b]" % data.display_name if data != null else "a card"


func _target(ref: int) -> String:
	if Targets.is_player(ref):
		return "you" if Targets.player_index(ref) == 0 else enemy_name
	return _card(ref)
