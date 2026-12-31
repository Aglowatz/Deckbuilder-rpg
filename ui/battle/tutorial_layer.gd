class_name TutorialLayer
extends CanvasLayer
## Guided prompts for a new player's first battles. A short coach bubble points at the thing it talks about with a pulsing
## highlight, never on top of it, and moves on by itself when the player does it. Battle feel, Part D: one thing at a time,
## each prompt once ever (a `tut_<id>` flag), and the later topics (traps, Tools, the Refuse Pile) wait until they first come
## up, in whichever battle that is. "Skip tips" turns all of them off. It only watches the battle screen; it never touches the rules.

const STEPS: Array[Dictionary] = [
	{"id": "intro", "title": "Your first duel", "info": true,
		"text": "Bring the enemy's HP to 0 before they do it to you. Keep this hand, or take one free mulligan. No pressure. (Some pressure.)"},
	{"id": "infrastructure", "title": "Play an Infrastructure",
		"text": "[b]Click the glowing Infrastructure.[/b] It gives you energy. One per turn. The most important card of the day."},
	{"id": "energy", "title": "Energy", "info": true,
		"text": "Each Infrastructure is an [b]energy orb[/b] on your plate. Cards cost energy. Energy [b]empties at the end of each turn[/b] and the orbs fill again on your next, so spend it: it never carries over."},
	{"id": "unit", "title": "Play a unit",
		"text": "Cards [color=#ffd76a]glow gold[/color] when you can pay for them. [b]Click a unit[/b] to put it on the field."},
	{"id": "resource_made", "title": "You made a Resource!", "info": true,
		"text": "That Infrastructure also made [b]1 {resource}[/b], your Path's Resource. Unlike energy, Resources [b]stay on your tray until you use them[/b]."},
	{"id": "resource_use", "title": "Spend your {resource}",
		"text": "[b]Click your glowing {resource}[/b], then a unit: {effect}. It costs 1 energy. Do it now; the duel waits for you."},
	{"id": "resource_spend", "title": "Spend your {resource}",
		"text": "This card [b]spends {resource}[/b]. {resource} does nothing alone; your Path's cards turn it into something. [b]Use it now.[/b]"},
	{"id": "resource_why", "title": "Make it, spend it", "info": true,
		"text": "That is the loop: [b]make[/b] Resources (basic Infrastructure, some cards), then [b]spend[/b] them for an edge. Iron pumps, Red Tape shrinks, Ingredients cook, Garbage gets eaten. Your deck is built around yours."},
	{"id": "end_turn", "title": "Nothing left to play", "info": true,
		"text": "[b]To Combat[/b] goes to attacking; [b]End Turn[/b] passes. You draw a card next turn. Patience is a strategy too."},
	{"id": "attack", "title": "Attack!",
		"text": "[b]Click your units[/b], then [b]Attack[/b]. The numbers show what each hit will do. New units wait a turn. They are still tying their shoes."},
	{"id": "block", "title": "Block!",
		"text": "[b]Click your unit, then the attacker[/b] it blocks. Unblocked attackers hit you. Then [b]Confirm Blocks[/b]."},
	{"id": "trap", "title": "Traps",
		"text": "A [b]Trap[/b] is played face-down and waits for its moment. [b]Click it to set it.[/b]"},
	# Dec 30 (Part B): the first trap the player sets, and (further down) the first one set against them.
	{"id": "trap_set", "title": "Your trap is set", "info": true,
		"text": "Your trap lies [b]face-down[/b]: the enemy sees only its back. It [b]springs by itself[/b] when its condition is met, on either player's turn, then goes to your Refuse Pile. Hover it to read it again."},
	{"id": "enemy_trap", "title": "A trap!", "info": true,
		"text": "That was a trap. It is shown [b]face-up[/b] as it springs, then lies in the enemy's Refuse Pile: click the pile to read it again. Their other traps are the card backs beside their row."},
	{"id": "tool", "title": "Tools",
		"text": "A [b]Tool[/b] stays on the table. Use its ability to attach it to one of your units."},
	{"id": "refuse", "title": "The Refuse Pile", "info": true,
		"text": "Spent spells and destroyed units go to the [b]Refuse Pile[/b]. Click it to look inside. It is less gross than it sounds."},
	{"id": "keywords", "title": "Keywords", "info": true,
		"text": "Words like [b]Flying[/b] change how a unit fights. Hover one on a card to see what it does. Flying units: rude, but effective."},
	# Overnight Oct 23, Part 5: four more first-time topics, each shown the first time it comes up.
	{"id": "enemy_traps_set", "title": "Face-down cards", "info": true,
		"text": "Those [b]card backs[/b] beside the enemy's row are [b]traps set against you[/b]. Each stays face-down until its condition is met (often when you attack or play a card), then springs once, by itself, and is turned face-up so you can read it."},
	# Dec 30 (Part B): the first time the player must give up something of their own, shown before they choose.
	{"id": "sacrifice", "title": "A sacrifice", "info": true,
		"text": "{sacrifice_ask} {sacrifice_how}"},
	{"id": "token", "title": "Tokens", "info": true,
		"text": "That unit is a [b]token[/b]: made by an effect, not drawn. It fights like any card, and when it leaves the field it is gone for good."},
	{"id": "rules", "title": "Rules of this fight", "info": true,
		"text": "The list under the enemy's portrait holds [b]this fight's rules[/b]: its own first, then the zone's in one line. Hover a line to read it all; \"+N more\" opens the full list. Red helps them, green helps you."},
	{"id": "scripted", "title": "Scripted events", "info": true,
		"text": "Bosses and elites have [b]scripted events[/b]: the [color=#ff9f43]amber icons[/color]. Each happens once, at half health or on a set turn. A timed one is announced the turn before."},
	# Dec 5 night (Part D4): first-time hints for mechanics, each shown once, the first time a card of yours uses it (MECHANIC_WORDS).
	{"id": "exhaust", "title": "Exhaust", "info": true,
		"text": "[b]Exhaust[/b] means the card turns sideways and is spent until your next turn. A card with \"Exhaust:\" in its text pays that way to use its ability, so it can only do it once a turn."},
	{"id": "eat_garbage", "title": "Eat garbage", "info": true,
		"text": "[b]Eat garbage[/b] is a cost: 1 energy and one Garbage from your tray. Delicious, apparently."},
	{"id": "plate", "title": "Plate", "info": true,
		"text": "To [b]Plate[/b] a unit is to turn it into a 1/1 Snack with no abilities, however big it was. Some cards only Plate small units: the card says so."},
	{"id": "reinstate", "title": "Reinstate", "info": true,
		"text": "[b]Reinstate[/b] brings a unit back from a Refuse Pile onto the field. The Refuse Pile is a waiting room, not a grave."},
	{"id": "amount", "title": "How many?", "info": true,
		"text": "A card that says [b]\"any number\"[/b] asks how many when you play it: a small pop-up shows what each amount does, and Cancel takes the card back."},
	# Dec 31 (Part E): the rules the early fights use that only a tooltip explained (tools/dec31_untaught_check.gd). The enemy's
	# first unit with a keyword and the first Wonder on the table, then six more words, each the first time a card of yours uses it.
	{"id": "enemy_keyword", "title": "{enemy_keyword}", "info": true,
		"text": "That enemy unit has [b]{enemy_keyword}[/b]: {enemy_keyword_text} Hover any card, theirs too, to read what its words mean."},
	{"id": "wonder", "title": "Wonders", "info": true,
		"text": "That card is a [b]Wonder[/b]: it never attacks or blocks. It sits on the table and its effect keeps working until something destroys it. Hover it to read it."},
	{"id": "peek", "title": "Peek", "info": true,
		"text": "[b]Peek[/b] shows you the top cards of your deck. Send the ones you do not want to the bottom; the rest stay on top, and you draw them next."},
	{"id": "buff", "title": "Buff", "info": true,
		"text": "A [b]Buff[/b] is +1/+1 that stays for the rest of the duel. Small now, rude later."},
	{"id": "shred", "title": "Shred", "info": true,
		"text": "A [b]Shredded[/b] card is removed from the duel for good: it does not go to a Refuse Pile, so nothing brings it back."},
	{"id": "send_back", "title": "Send back", "info": true,
		"text": "[b]Send back[/b] returns a card to its owner's hand. They can play it again, but they pay for it again. A token sent back is gone."},
	{"id": "brawl", "title": "Brawl", "info": true,
		"text": "In a [b]Brawl[/b] two units deal damage equal to their attack to each other, right now, outside combat. Pick a fight you win."},
	{"id": "processing", "title": "Processing", "info": true,
		"text": "[b]Processing[/b] is a delayed effect: it happens at the start of your turn, after the number of your turns the card names. The paperwork takes a while."},
]
## Dec 5 night (Part D4): the glossary word each mechanic hint is about (KeywordInfo.mentions on the rules text of a card in your hand
## or on your side of the table).
const MECHANIC_WORDS: Dictionary = {"exhaust": "Exhaust", "eat_garbage": "Eat Garbage", "plate": "Plate", "reinstate": "Reinstate", "amount": "Any number",
	"peek": "Peek", "buff": "Buff", "shred": "Shred", "send_back": "Send back", "brawl": "Brawl", "processing": "Processing"}

## Info prompts go away by themselves after this long, so a player who ignores them is never stuck with one.
const INFO_SECONDS: float = 12.0
const BUBBLE_WIDTH: float = 440.0

var screen: BattleScreen
var _host: Control
var _overlay: Overlay
var _bubble: PanelContainer
var _title: Label
var _text: RichTextLabel
var _got_it: FancyButton
var _done: Dictionary = {}
var _current: String = ""
var _flags: Dictionary = {}
var _time: float = 0.0
var _shown_at: float = 0.0
var _skipped: bool = false
## Every prompt shown this battle, in order (smokes read it instead of sampling the bubble frame by frame).
var shown_log: Array[String] = []


## Whether a battle should show tips at all: until they are skipped, while any prompt has not been seen.
## Overnight Oct 30-31 (mid-game critic #1): the first-duel basics, never shown again to a hero past them (level 5+ or a zone freed): a save
## that skipped them (an old save, a snapshot) no longer gets "Your first duel" at level 13. The later topics (traps, Tools, the Refuse Pile,
## keywords, tokens, rules) still show once, when they first come up.
const BASIC_STEPS: Array[String] = ["intro", "infrastructure", "energy", "unit", "resource_made", "resource_use", "resource_spend", "resource_why", "end_turn", "attack", "block"]


static func past_basics() -> bool:
	return Session.profile != null and (Session.profile.level >= 5 or Session.completed_zone_count() > 0)


static func step_seen(id: String) -> bool:
	return Session.flag(StringName("tut_%s" % id)) or (BASIC_STEPS.has(id) and past_basics())


static func wanted(boss: bool = false) -> bool:
	if Session.flag(&"tutorial_done") or not Settings.tutorial_tips:  # Fresh eyes round 2 (Oct 31): Settings > Text > "Tutorial tips"
		return false
	for step: Dictionary in STEPS:
		if boss and BASIC_STEPS.has(str(step["id"])):
			continue
		if not step_seen(str(step["id"])):
			return true
	return false


## Dec 30: every battle tip as [title, text] in plain words, for the Glossary's Tips page ({resource} reads as the hero's own).
static func catalogue() -> Array[Array]:
	var kind: ResourceKind.Kind = ResourceKind.Kind.IRON
	if Session.profile != null:
		kind = maxi(0, ResourceKind.created_by_basic(Session.profile.primary_affinity)) as ResourceKind.Kind
	var result: Array[Array] = []
	for step: Dictionary in STEPS:
		var text: String = str(step["text"]).replace("{sacrifice_ask}", SACRIFICE_ASK_COST).replace("{sacrifice_how}", SACRIFICE_HOW_COST)
		text = text.replace("{effect}", str(RESOURCE_EFFECTS.get(kind, "it gets stronger")))
		text = text.replace("{enemy_keyword}", "a keyword").replace("{enemy_keyword_text}", "a word like Flying that changes how it fights.")
		var title: String = str(step["title"]).replace("{enemy_keyword}", "The enemy's keywords")
		result.append([title.replace("{resource}", ResourceKind.display_name(kind)), plain(text.replace("{resource}", ResourceKind.display_name(kind)))])
	return result


## Text without its [b] / [color] marks.
static func plain(text: String) -> String:
	var regex: RegEx = RegEx.new()
	regex.compile("\\[/?[a-z]+(=[^\\]]*)?\\]")
	return regex.sub(text, "", true)


func setup(battle: BattleScreen) -> void:
	screen = battle
	layer = 30
	for step: Dictionary in STEPS:
		if step_seen(str(step["id"])):
			_done[str(step["id"])] = true
	# Dec 30 (Part B): a boss or gatekeeper fight shows only the later topics (traps, a sacrifice, the rules...), never the
	# first-duel basics (the Oct 31 critic met "Your first duel" on a level-8 boss); they count as done for this fight only.
	if screen.context != null and screen.context.is_boss and not screen.context.tutorial:
		for id: String in BASIC_STEPS:
			_done[id] = true
	_host = UIKit.layer_host(self)
	_overlay = Overlay.new()
	_overlay.size = Vector2(1920, 1080)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_host.add_child(_overlay)
	_bubble = UIKit.panel()
	_bubble.name = "TutorialBubble"
	_bubble.custom_minimum_size = Vector2(BUBBLE_WIDTH, 0)
	_bubble.size = Vector2(BUBBLE_WIDTH, 10)
	_bubble.visible = false
	_bubble.z_index = 5
	# Clicks pass through the bubble (only its buttons take them), so it never blocks a card under it.
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_host.add_child(_bubble)
	var column: VBoxContainer = UIKit.vbox(6)
	_bubble.add_child(column)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title = UIKit.label("", &"HeadingLabel", 26)
	column.add_child(_title)
	_text = UIKit.rich("", 21)
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.custom_minimum_size = Vector2(BUBBLE_WIDTH - 40.0, 0)
	column.add_child(_text)
	var row: HBoxContainer = UIKit.hbox(10)
	column.add_child(row)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_got_it = FancyButton.make("Got it", &"PrimaryButton", Vector2(130, 42))
	_got_it.pressed.connect(_on_got_it)
	row.add_child(_got_it)
	row.add_child(UIKit.filler())
	var skip: FancyButton = FancyButton.make("Skip tips", &"GhostButton", Vector2(150, 42))
	skip.add_theme_font_size_override("font_size", 19)
	skip.pressed.connect(skip_tutorial)
	row.add_child(skip)


func skip_tutorial() -> void:
	_skipped = true
	Session.set_flag(&"tutorial_done")
	_hide()
	set_process(false)


## The id of the prompt on screen ("" when none).
func current_step() -> String:
	return _current


func bubble_rect() -> Rect2:
	return Rect2(_bubble.position, _bubble.size * _bubble.scale) if _bubble.visible else Rect2()


func _hide() -> void:
	_bubble.visible = false
	_overlay.target = Rect2()
	_overlay.queue_redraw()
	_current = ""


## A prompt counts as seen once it has been shown and closed (done, dismissed or no longer relevant).
func _mark_done(id: String) -> void:
	_done[id] = true
	Session.set_flag(StringName("tut_%s" % id))


func on_battle_event(event: GameEvent) -> void:
	match event.type:
		GameEvent.Type.INFRASTRUCTURE_PLAYED:
			if event.player == 0:
				_flags["infrastructure_played"] = true
		GameEvent.Type.RESOURCE_CREATED:
			if event.player == 0:
				_flags["resource_made"] = true
		GameEvent.Type.RESOURCE_USED:
			if event.player == 0:
				_flags["resource_used"] = true
		GameEvent.Type.CARD_PLAYED:
			if event.player == 0:
				_flags["cast"] = true
				var card: CardInstance = screen.game.find_card(event.card)
				if card != null and card.data.is_tool():
					_flags["tool_played"] = true
		GameEvent.Type.PERMANENT_ENTERED:
			if event.player == 0:
				_flags["unit_played"] = true
		GameEvent.Type.TRAP_SET:
			if event.player == 0:
				_flags["trap_set"] = true
		GameEvent.Type.TRAP_TRIGGERED:
			if event.player != 0:
				_flags["enemy_trap"] = event.card
		GameEvent.Type.ATTACKERS_DECLARED:
			if event.player == 0:
				_flags["attacked"] = true
		GameEvent.Type.BLOCKER_ASSIGNED:
			_flags["blocked"] = true
		GameEvent.Type.UNIT_DIED, GameEvent.Type.CARD_TOSSED:
			_flags["refuse"] = true
		GameEvent.Type.TOKEN_CREATED:
			var made: CardInstance = screen.game.find_card(event.card)
			if made != null and made.data.is_unit():
				_flags["token"] = event.card
		GameEvent.Type.SCRIPT_TRIGGERED:
			_flags["scripted"] = true


func on_mode_changed(_mode: int) -> void:
	pass


func on_attackers_changed(_count: int) -> void:
	pass


## Fresh eyes round 2 (Oct 31): E and Enter (the keys the game calls "interact" and "confirm") press "Got it" while an info tip is up, as the
## click does; the pad's cursor already reaches the button (`BattlePad`). Space stays the battle's own phase key and is left alone, so a
## Space meant for To Combat never also closes a tip. A short guard after the tip opens keeps the key that caused it from closing it unread.
const GOT_IT_GUARD: float = 0.6


func _unhandled_input(event: InputEvent) -> void:
	if _skipped or _current == "" or not _bubble.visible or not _got_it.visible or _time - _shown_at < GOT_IT_GUARD:
		return
	var key: InputEventKey = event as InputEventKey
	var enter: bool = key != null and key.pressed and not key.echo and (key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER)
	if enter or (InputMap.has_action(&"interact") and event.is_action_pressed(&"interact") and not event.is_echo()):
		get_viewport().set_input_as_handled()
		_on_got_it()


func _on_got_it() -> void:
	if _current != "":
		_mark_done(_current)
		_hide()


# ---- Step logic -------------------------------------------------------------------------


func _process(delta: float) -> void:
	if _skipped or screen == null:
		return
	_time += delta
	# Import Nov 8 (C3 F6): a tip already up when a confirm opens ("Tools" over "End your turn?") steps aside until it closes.
	var confirm_open: bool = not get_tree().root.find_children("*", "ConfirmDialog", true, false).is_empty()
	visible = not confirm_open
	if confirm_open:
		return
	if held_for_check:
		if _current != "":
			_place()
			_overlay.pulse = 0.5
			_overlay.queue_redraw()
		return
	if _current == "":
		# Fable pass Nov 1 (critic 12 #4): a tip never opens over a confirm dialog ("Play a unit" sat on "End your turn?"); it waits.
		if not get_tree().root.find_children("*", "ConfirmDialog", true, false).is_empty():
			return
		for step: Dictionary in STEPS:
			var id: String = str(step["id"])
			if not _done.has(id) and _triggered(id):
				_show(step)
				break
	else:
		var info: bool = _is_info(_current)
		if _finished(_current) or not _still_relevant(_current) or (info and _time - _shown_at > INFO_SECONDS):
			_mark_done(_current)
			_hide()
			return
		_place()
	_overlay.pulse = 0.5 + 0.5 * sin(_time * 5.0)
	_overlay.queue_redraw()


func _is_info(id: String) -> bool:
	for step: Dictionary in STEPS:
		if str(step["id"]) == id:
			return bool(step.get("info", false))
	return false


func _show(step: Dictionary) -> void:
	_current = str(step["id"])
	shown_log.append(_current)
	_shown_at = _time
	_title.text = _fill(str(step["title"]))
	_text.text = _fill(str(step["text"]))
	_got_it.visible = bool(step.get("info", false))
	_bubble.visible = true
	_bubble.reset_size()
	_bubble.size = Vector2(BUBBLE_WIDTH, _bubble.size.y)
	# The first placement is exact (no glide from wherever the last bubble was).
	_spot = {}
	_place(true)
	Audio.sfx(&"ui_open", -8.0)
	UIKit.pop_in(_bubble)


# ---- Resources (Overnight Oct 17, Part 9) ------------------------------------------------------------------------

## What each Resource's own use does, for the "spend it" prompt.
const RESOURCE_EFFECTS: Dictionary = {
	ResourceKind.Kind.IRON: "your unit gets [b]+1/+1 until the end of your turn[/b] (use it before you attack)",
	ResourceKind.Kind.RED_TAPE: "an enemy unit gets [b]-2 attack until the start of your next turn[/b] (shrink a blocker, then attack; it stays shrunk through their turn)",
}
## Words in a card's rules text that mean it spends a Resource.
const SPEND_WORDS: Array[String] = ["use an Ingredient", "use two Ingredients", "use an Iron", "use a Red Tape", "use a Garbage", "Eat garbage", "eat garbage"]


## The player's Path Resource (the kind their coins are, else their Path's).
func _resource_kind() -> ResourceKind.Kind:
	for uid: int in _resource_coins():
		var view: CardView = screen.board.view_for(uid)
		if view != null and view.data != null:
			return view.data.resource_kind as ResourceKind.Kind
	return maxi(0, ResourceKind.created_by_basic(Session.profile.primary_affinity)) as ResourceKind.Kind if Session.profile != null else ResourceKind.Kind.IRON


func _fill(text: String) -> String:
	if not text.contains("{"):
		return text
	var kind: ResourceKind.Kind = _resource_kind()
	var ask: Dictionary = screen.sacrifice_ask() if screen != null else {}
	var cost: bool = bool(ask.get("cost", true))
	return text.replace("{resource}", ResourceKind.display_name(kind)).replace("{effect}", str(RESOURCE_EFFECTS.get(kind, "it gets stronger"))) \
		.replace("{sacrifice_ask}", SACRIFICE_ASK_COST if cost else SACRIFICE_ASK_EFFECT).replace("{sacrifice_how}", _sacrifice_how(cost)) \
		.replace("{enemy_keyword_text}", _enemy_keyword_words()[1]).replace("{enemy_keyword}", _enemy_keyword_words()[0])


## Dec 31 (Part E): the enemy's units on the table that have a keyword.
func _enemy_keyword_cards() -> Array[int]:
	var result: Array[int] = []
	if screen == null or screen.game == null:
		return result
	for card: CardInstance in screen.game.players[1].field:
		if card.data != null and card.data.is_unit() and not card.data.keywords.is_empty() and screen.board.view_for(card.uid) != null:
			result.append(card.uid)
	return result


## [name, what it does] of the first such unit's first keyword.
func _enemy_keyword_words() -> Array[String]:
	var uids: Array[int] = _enemy_keyword_cards()
	var card: CardInstance = screen.game.find_card(uids[0]) if not uids.is_empty() else null
	if card == null or card.data.keywords.is_empty():
		return ["a keyword", "a word that changes how it fights."]
	var keyword: CardEnums.Keyword = int(card.data.keywords[0]) as CardEnums.Keyword
	return [KeywordInfo.keyword_name(keyword), KeywordInfo.keyword_description(keyword)]


## The Wonders on the table, either side's.
func _wonder_cards() -> Array[int]:
	var result: Array[int] = []
	if screen == null or screen.game == null:
		return result
	for player: PlayerState in screen.game.players:
		for card: CardInstance in player.wonders():
			if screen.board.view_for(card.uid) != null:
				result.append(card.uid)
	return result


## Dec 30 (Part B): the two halves of the sacrifice tip. A card of the player's own asks as a cost (cancel takes the card back); an
## effect, usually the enemy's, asks with no way out.
const SACRIFICE_ASK_COST: String = "This card asks you to [b]destroy one of your own[/b]. That is [b]part of its cost[/b], paid first: without it the card does nothing."
const SACRIFICE_ASK_EFFECT: String = "This effect makes you [b]destroy one of your own[/b]. You choose which one is lost."
const SACRIFICE_HOW_COST: String = "[b]Click the one to give up.[/b] Right-click cancels and takes the card back."
const SACRIFICE_HOW_COST_PAD: String = "[b]Pick the one to give up.[/b] {back} cancels and takes the card back."
const SACRIFICE_HOW_EFFECT: String = "[b]Click it on the table[/b], or pick it in the panel. This one can't be cancelled."


func _sacrifice_how(cost: bool) -> String:
	if not cost:
		return SACRIFICE_HOW_EFFECT
	return BattleScreen._how(SACRIFICE_HOW_COST, SACRIFICE_HOW_COST_PAD)


## The player's Resource coins on the table.
func _resource_coins() -> Array[int]:
	var result: Array[int] = []
	for uid: Variant in screen.board.zones.keys():
		if int(screen.board.zones[uid]) != BattleBoard.Zone.RESOURCES:
			continue
		var view: CardView = screen.board.view_for(int(uid))
		if view != null and int(view.get_meta("owner", 0)) == 0:
			result.append(int(uid))
	return result


## Coins the player could use right now (Iron and Red Tape have their own use; it costs 1 energy and needs a target).
func _usable_resource_coins() -> Array[int]:
	var result: Array[int] = []
	var game: GameState = screen.game
	if game.active != 0 or not game.in_main_phase() or not game.can_pay_energy(0, 1, [] as Array[Affinity.Type]):
		return result
	for uid: int in _resource_coins():
		var view: CardView = screen.board.view_for(uid)
		var kind: ResourceKind.Kind = view.data.resource_kind as ResourceKind.Kind
		if ResourceKind.has_use_ability(kind) and _has_own_target(game, kind):
			result.append(uid)
	return result


## Fresh eyes Oct 30: the "spend your Iron" prompt (and its hold on the turn) wants a unit of the player's OWN to buff. `use_targets` lists
## every unit, the enemy's included, so the prompt fired - and held End Turn - while the only unit on the table was the enemy's.
static func _has_own_target(game: GameState, kind: ResourceKind.Kind) -> bool:
	var targets: Array[int] = ResourceRules.use_targets(game, 0, kind)
	for unit: CardInstance in game.players[0].units():
		if targets.has(unit.uid):
			return true
	return false


## Cards in hand or on the field that spend a Resource and could be played or used now (only while the player has one).
func _spenders() -> Array[int]:
	var result: Array[int] = []
	if _resource_coins().is_empty() or screen.game.active != 0:
		return result
	for card: CardInstance in _hand_cards():
		if _spends(card.data) and screen.game.can_play_card(0, card.uid):
			result.append(card.uid)
	for card: CardInstance in screen.game.players[0].field:
		if _spends(card.data) and not card.exhausted:
			result.append(card.uid)
	return result


static func _spends(data: CardData) -> bool:
	if data == null:
		return false
	for word: String in SPEND_WORDS:
		if data.rules_text.contains(word):
			return true
	return false


## While the "spend your Iron / Red Tape" prompt is up, the duel waits: To Combat / End Turn ask the player to use it first. Only while
## it can really be used, so nothing can lock up.
func blocks_turn_end() -> bool:
	if _skipped or _current != "resource_use":
		return false
	return _still_relevant(_current)


func _mode() -> BattleScreen.Mode:
	return screen.mode


func _hand_cards() -> Array[CardInstance]:
	return screen.game.players[0].hand


func _hand_where(test: Callable) -> Array[int]:
	var result: Array[int] = []
	for card: CardInstance in _hand_cards():
		if bool(test.call(card)):
			result.append(card.uid)
	return result


func _castable_units() -> Array[int]:
	return _hand_where(func(card: CardInstance) -> bool: return card.data.is_unit() and screen.game.can_play_card(0, card.uid))


func _castable() -> Array[int]:
	return _hand_where(func(card: CardInstance) -> bool: return not card.data.is_infrastructure() and screen.game.can_play_card(0, card.uid))


func _playable_infrastructure() -> Array[int]:
	return _hand_where(func(card: CardInstance) -> bool: return card.data.is_infrastructure() and screen.game.can_play_infrastructure(0, card.uid))


func _keyword_cards() -> Array[int]:
	var result: Array[int] = []
	for card: CardInstance in screen.game.players[0].field:
		if not card.data.keywords.is_empty():
			result.append(card.uid)
	return result


## Dec 5 night (Part D4): your cards (hand, table, Infrastructure, Tools) whose text uses a mechanic's word.
func mechanic_cards(id: String) -> Array[int]:
	var result: Array[int] = []
	var word: String = str(MECHANIC_WORDS.get(id, ""))
	if word.is_empty():
		return result
	var me: PlayerState = screen.game.players[0]
	for card: CardInstance in _hand_cards() + me.field + me.infrastructure:
		var text: String = card.data.rules_text
		if word == "Any number":
			if text.to_lower().contains("any number"):
				result.append(card.uid)
		elif word == "Eat Garbage":
			if text.to_lower().contains("eat garbage"):
				result.append(card.uid)
		elif KeywordInfo.mentions(text, word):
			result.append(card.uid)
	return result


func _trap_cards() -> Array[int]:
	return _hand_where(func(card: CardInstance) -> bool: return card.data.type == CardEnums.CardType.TRAP and screen.game.can_play_card(0, card.uid))


func _tool_cards() -> Array[int]:
	return _hand_where(func(card: CardInstance) -> bool: return card.data.is_tool() and screen.game.can_play_card(0, card.uid))


func _triggered(id: String) -> bool:
	if screen.busy or (is_instance_valid(screen.boss_intro) and not screen.boss_intro.is_done()):
		return false
	var mode: BattleScreen.Mode = _mode()
	var main: bool = mode == BattleScreen.Mode.MAIN
	match id:
		"intro":
			return mode == BattleScreen.Mode.MULLIGAN
		"infrastructure":
			return main and not _playable_infrastructure().is_empty()
		"energy":
			return main and bool(_flags.get("infrastructure_played", false))
		"resource_made":
			return main and (_done.has("unit") or _castable_units().is_empty()) and bool(_flags.get("resource_made", false)) and not _resource_coins().is_empty()
		"unit":
			return main and _done.has("energy") and not _castable_units().is_empty()
		"resource_use":
			return main and _done.has("resource_made") and not _usable_resource_coins().is_empty()
		"resource_spend":
			return main and _done.has("resource_made") and _usable_resource_coins().is_empty() and not _spenders().is_empty()
		"resource_why":
			return main and bool(_flags.get("resource_used", false))
		"end_turn":
			return main and _done.has("unit") and screen.game.phase == GameState.Phase.MAIN1 and _castable().is_empty() and _playable_infrastructure().is_empty()
		"attack":
			return mode == BattleScreen.Mode.ATTACK and not screen.game.possible_attackers(0).is_empty()
		"block":
			return mode == BattleScreen.Mode.BLOCK
		"trap":
			return main and _done.has("unit") and not _trap_cards().is_empty()
		"trap_set":
			return main and bool(_flags.get("trap_set", false)) and _rect_of(_own_trap_uids()).has_area()
		"sacrifice":
			return not screen.sacrifice_ask().is_empty()
		"enemy_trap":
			return int(_flags.get("enemy_trap", 0)) > 0 and screen.board.view_for(int(_flags["enemy_trap"])) != null
		"tool":
			return main and _done.has("unit") and not _tool_cards().is_empty()
		"refuse":
			var fought: bool = _done.has("attack") or _done.has("block")
			return main and fought and bool(_flags.get("refuse", false)) and not screen.game.players[0].refuse_pile.is_empty()
		"keywords":
			return main and _done.has("attack") and not _keyword_cards().is_empty()
		"enemy_traps_set":
			return main and _done.has("unit") and _rect_of(_enemy_trap_uids()).has_area()
		"token":
			return main and _done.has("unit") and screen.board.view_for(int(_flags.get("token", 0))) != null
		"rules":
			return main and (_done.has("unit") or screen.game.turn >= 4) and screen.hud.rule_row != null and is_instance_valid(screen.hud.rule_row)
		"scripted":
			return main and bool(_flags.get("scripted", false)) and screen.hud.rule_row != null and is_instance_valid(screen.hud.rule_row)
		"enemy_keyword":
			return main and (_done.has("unit") or past_basics()) and not _enemy_keyword_cards().is_empty()
		"wonder":
			return main and (_done.has("unit") or past_basics()) and not _wonder_cards().is_empty()
		"exhaust", "eat_garbage", "plate", "reinstate", "amount", "peek", "buff", "shred", "send_back", "brawl", "processing":
			return main and (_done.has("unit") or past_basics()) and not mechanic_cards(id).is_empty()
	return false


func _finished(id: String) -> bool:
	match id:
		"infrastructure":
			return bool(_flags.get("infrastructure_played", false))
		"unit":
			return bool(_flags.get("unit_played", false))
		"resource_use", "resource_spend":
			return bool(_flags.get("resource_used", false))
		"trap":
			return bool(_flags.get("trap_set", false))
		"tool":
			return bool(_flags.get("tool_played", false))
		"attack":
			return bool(_flags.get("attacked", false))
		"block":
			return bool(_flags.get("blocked", false))
	return false


## A step goes away when the moment it explains has passed.
func _still_relevant(id: String) -> bool:
	var mode: BattleScreen.Mode = _mode()
	match id:
		"intro":
			return mode == BattleScreen.Mode.MULLIGAN
		"resource_use":
			return (mode == BattleScreen.Mode.MAIN and not _usable_resource_coins().is_empty()) or mode == BattleScreen.Mode.TARGETING
		"resource_spend":
			return (mode == BattleScreen.Mode.MAIN and not _spenders().is_empty()) or mode == BattleScreen.Mode.TARGETING
		"infrastructure", "energy", "unit", "trap", "tool", "end_turn", "keywords", "refuse", "resource_made", "resource_why", "rules", "scripted", \
				"exhaust", "eat_garbage", "plate", "reinstate", "amount", "peek", "buff", "shred", "send_back", "brawl", "processing":
			return mode == BattleScreen.Mode.MAIN or mode == BattleScreen.Mode.TARGETING
		"enemy_keyword":
			return (mode == BattleScreen.Mode.MAIN or mode == BattleScreen.Mode.TARGETING) and not _enemy_keyword_cards().is_empty()
		"wonder":
			return (mode == BattleScreen.Mode.MAIN or mode == BattleScreen.Mode.TARGETING) and not _wonder_cards().is_empty()
		"enemy_traps_set":
			return (mode == BattleScreen.Mode.MAIN or mode == BattleScreen.Mode.TARGETING) and _rect_of(_enemy_trap_uids()).has_area()
		"trap_set":
			return (mode == BattleScreen.Mode.MAIN or mode == BattleScreen.Mode.TARGETING) and _rect_of(_own_trap_uids()).has_area()
		"sacrifice":
			return not screen.sacrifice_ask().is_empty()
		"token":
			return (mode == BattleScreen.Mode.MAIN or mode == BattleScreen.Mode.TARGETING) and screen.board.view_for(int(_flags.get("token", 0))) != null
		"attack":
			return mode == BattleScreen.Mode.ATTACK
		"block":
			return mode == BattleScreen.Mode.BLOCK
		"enemy_trap":
			return screen.board.view_for(int(_flags.get("enemy_trap", 0))) != null
	return true


# ---- Placement --------------------------------------------------------------------------


func _target_rect(id: String) -> Rect2:
	match id:
		"intro":
			return Rect2()
		"infrastructure":
			return _union(_playable_infrastructure())
		"energy":
			return screen.hud.portrait_rect(0)
		"unit":
			return _union(_castable_units())
		"keywords":
			return _union(_keyword_cards())
		"resource_made", "resource_why":
			return _union(_resource_coins())
		"resource_use":
			return _union(_usable_resource_coins())
		"resource_spend":
			return _union(_spenders())
		"trap":
			return _union(_trap_cards())
		"tool":
			return _union(_tool_cards())
		"enemy_trap":
			return _union([int(_flags.get("enemy_trap", 0))] as Array[int])
		"refuse":
			return screen.refuse_widgets[0].get_global_rect() if not screen.refuse_widgets.is_empty() else Rect2()
		"end_turn":
			return screen.hud.primary_button.get_global_rect()
		"attack":
			var uids: Array[int] = []
			for card: CardInstance in screen.game.possible_attackers(0):
				uids.append(card.uid)
			return _union(uids)
		"block":
			return _union(screen.game.attackers)
		"enemy_traps_set":
			return _rect_of(_enemy_trap_uids())
		"trap_set":
			return _rect_of(_own_trap_uids())
		"sacrifice":
			var asked: Array[int] = []
			asked.assign(screen.sacrifice_ask().get("uids", []) as Array)
			return _rect_of(asked)
		"token":
			return _union([int(_flags.get("token", 0))] as Array[int])
		"rules", "scripted":
			return screen.hud.rule_row.get_global_rect() if screen.hud.rule_row != null and is_instance_valid(screen.hud.rule_row) else Rect2()
		"exhaust", "eat_garbage", "plate", "reinstate", "amount", "peek", "buff", "shred", "send_back", "brawl", "processing":
			return _rect_of(mechanic_cards(id))
		"enemy_keyword":
			var with_keyword: Array[int] = _enemy_keyword_cards()
			return _rect_of(with_keyword.slice(0, 1))
		"wonder":
			return _rect_of(_wonder_cards().slice(0, 1))
	return Rect2()


## The enemy's set traps (their face-down card backs).
func _enemy_trap_uids() -> Array[int]:
	var result: Array[int] = []
	for card: CardInstance in screen.game.players[1].traps:
		result.append(card.uid)
	return result


## The player's own set traps.
func _own_trap_uids() -> Array[int]:
	var result: Array[int] = []
	for card: CardInstance in screen.game.players[0].traps:
		result.append(card.uid)
	return result


func _rect_of(uids: Array[int]) -> Rect2:
	return _union(uids) if not uids.is_empty() else Rect2()


## Dec 30 (Part A): everything a tip may never cover. The thing it points at; every unit on the board, either side; the hand; the
## turn and phase panel; To Combat, End Turn and Select All Attackers; both resource trays; both plates (the energy orbs are on
## them); the rules list; the enlarged card preview; and the Opening-hand panel while it is up. The tip check
## (`tools/tip_check.gd`) reads this list too.
func protected_rects(id: String) -> Array[Rect2]:
	var rects: Array[Rect2] = [_target_rect(id)]
	if screen == null or screen.board == null:
		return rects
	for uid: Variant in screen.board.zones.keys():
		if int(screen.board.zones[uid]) == BattleBoard.Zone.FIELD:
			rects.append(_union([int(uid)] as Array[int]))
	rects.append(hand_rect())
	for owner_index: int in range(2):
		rects.append(screen.board.tray_rect(owner_index))
	if screen.hud != null:
		rects.append(screen.hud.preview_rect())
		rects.append(screen.hud.plate_rect(0))
		rects.append(screen.hud.plate_rect(1))
		rects.append(screen.hud.turn_panel_rect())
		for button: Control in [screen.hud.primary_button, screen.hud.end_turn_button, screen.hud.attack_all_button]:
			if button != null and is_instance_valid(button) and button.is_visible_in_tree():
				rects.append(button.get_global_rect())
		if screen.hud.rule_row != null and is_instance_valid(screen.hud.rule_row):
			rects.append(screen.hud.rule_row.get_global_rect())
			# Dec 30 (Part D): the lists the rules open beside themselves (zone effects, run effects, the full list) stay readable
			rects.append_array(screen.hud.rule_row.open_panel_rects())
	rects.append(screen.mulligan_rect())
	rects.append(screen.choice_rect())
	var result: Array[Rect2] = []
	for rect: Rect2 in rects:
		if rect.has_area():
			result.append(rect.intersection(SCREEN))
	return result


## Things a tip keeps off when a spot beside its target allows it: the piles, the cards that are not units (Infrastructure, traps,
## token stacks, the enemy's hand), the battle log's button and the items.
func soft_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	if screen == null or screen.board == null:
		return rects
	for widget: RefusePileWidget in screen.refuse_widgets:
		rects.append(widget.get_global_rect())
	for uid: Variant in screen.board.zones.keys():
		var zone: int = int(screen.board.zones[uid])
		if zone == BattleBoard.Zone.FIELD or zone == BattleBoard.Zone.RESOURCES:
			continue
		var view: CardView = screen.board.view_for(int(uid))
		if zone == BattleBoard.Zone.HAND and view != null and int(view.get_meta("owner", 0)) == 0:
			continue
		rects.append(_union([int(uid)] as Array[int]))
	for extra: Control in [screen.battle_log, screen.item_bar]:
		if extra != null and is_instance_valid(extra) and extra.is_visible_in_tree():
			rects.append(extra.get_global_rect())
	if screen.hud != null:
		for index: int in range(2):
			rects.append(Rect2(screen.hud.deck_center(index) - Vector2(70, 70), Vector2(140, 140)))
	var result: Array[Rect2] = []
	for rect: Rect2 in rects:
		if rect.has_area():
			result.append(rect.intersection(SCREEN))
	return result


const SCREEN: Rect2 = Rect2(0, 0, 1920, 1080)


## The part of the player's hand that is on screen.
func hand_rect() -> Rect2:
	return _union(_hand_where(func(_card: CardInstance) -> bool: return true)).intersection(SCREEN)


func _union(uids: Array[int]) -> Rect2:
	var result: Rect2 = Rect2()
	var first: bool = true
	for uid: int in uids:
		var view: CardView = screen.board.view_for(uid)
		if view == null:
			continue
		var transform: Transform2D = view.get_global_transform()
		var corners: Array[Vector2] = [
			transform * Vector2.ZERO, transform * Vector2(CardView.SIZE.x, 0.0),
			transform * CardView.SIZE, transform * Vector2(0.0, CardView.SIZE.y),
		]
		var rect: Rect2 = Rect2(corners[0], Vector2.ZERO)
		for corner: Vector2 in corners:
			rect = rect.expand(corner)
		result = rect if first else result.merge(rect)
		first = false
	return result


## Dec 30 (Part A): where the bubble goes and how large (`TipPlacer`): beside the target, the side facing the middle of the board
## first; a little smaller if no side fits; else the nearest free corner or free spot. {"position", "scale", "mode"}.
func _solve(id: String) -> Dictionary:
	var target: Rect2 = _target_rect(id)
	var size: Vector2 = _bubble.size
	if target.size == Vector2.ZERO:
		# Overnight Nov 4-5, Part 1: a tip with no target (the first duel's) sits above the Opening-hand panel and its Keep / Mulligan buttons.
		var spot: Vector2 = Vector2((1920.0 - size.x) * 0.5, 300.0)
		var panel: Rect2 = screen.mulligan_rect() if screen != null else Rect2()
		if panel.size != Vector2.ZERO and Rect2(spot, size).intersects(panel.grow(8.0)):
			spot.y = maxf(16.0, panel.position.y - size.y - 24.0)
		return {"position": spot, "scale": 1.0, "mode": TipPlacer.MODE_SIDE}
	var hard: Array[Rect2] = protected_rects(id)
	hard.remove_at(0)  # the target itself: TipPlacer keeps off it by its own rule
	return TipPlacer.place(target.intersection(SCREEN), size, hard, soft_rects(), SCREEN)


## The spot in use, and what it was chosen for: the bubble only moves when the board changes under it (a unit enters, the hand
## grows, the target moves, the bubble's own size changes), never from frame to frame.
var _spot: Dictionary = {}
var _spot_target: Rect2 = Rect2()
var _spot_size: Vector2 = Vector2.ZERO
var placement_mode: String = ""
var _solved_at: float = -1.0
const RESOLVE_GAP: float = 0.15


func _spot_still_good(target: Rect2) -> bool:
	if _spot.is_empty() or _spot_size != _bubble.size:
		return false
	if not target.position.is_equal_approx(_spot_target.position) or not target.size.is_equal_approx(_spot_target.size):
		return false
	if target.size == Vector2.ZERO:
		return not Rect2(_spot["position"] as Vector2, _bubble.size).intersects(screen.mulligan_rect().grow(8.0))
	var box: Rect2 = Rect2(_spot["position"] as Vector2, _bubble.size * float(_spot["scale"]))
	return TipPlacer.is_clear(box, protected_rects(_current), SCREEN.grow(-TipPlacer.MARGIN))


func _place(snap: bool = false) -> void:
	var target: Rect2 = _target_rect(_current)
	_overlay.target = target
	# A new answer at most every RESOLVE_GAP seconds: a card gliding across the table changes the picture every frame.
	if _spot.is_empty() or (_time - _solved_at >= RESOLVE_GAP and not _spot_still_good(target)):
		_solved_at = _time
		_spot = _solve(_current)
		_spot_target = target
		_spot_size = _bubble.size
		placement_mode = str(_spot["mode"])
	var spot: Vector2 = _spot["position"] as Vector2
	var bubble_scale: float = float(_spot["scale"])
	_bubble.pivot_offset = Vector2.ZERO
	_bubble.scale = Vector2.ONE * bubble_scale
	# Close enough is there: the tip check and the tests read a settled rectangle.
	_bubble.position = spot if snap or _bubble.position.distance_to(spot) < 1.0 else _bubble.position.lerp(spot, 0.35)
	if target.size == Vector2.ZERO:
		_overlay.arrow_from = Vector2.ZERO
		return
	# The arrow leaves the bubble's edge nearest the target.
	_overlay.arrow_from = TipPlacer.arrow_start(Rect2(spot, _bubble.size * bubble_scale), target)


## Tests and the tip check: show one tip now, whatever the order, and keep it up (`held_for_check`) until `end_step`.
var held_for_check: bool = false


func show_step(id: String) -> bool:
	for step: Dictionary in STEPS:
		if str(step["id"]) == id:
			if _current != "":
				_hide()
			_show(step)
			return true
	return false


func end_step() -> void:
	if _current != "":
		_hide()


## Tests and the tip check: put the bubble where it belongs now (no glide).
func place_now() -> void:
	if _current != "" and _bubble.visible:
		_spot = {}
		_place(true)


class Overlay:
	extends Control
	var target: Rect2 = Rect2()
	var arrow_from: Vector2 = Vector2.ZERO
	var pulse: float = 0.0

	func _draw() -> void:
		if target.size == Vector2.ZERO:
			return
		var ring: Rect2 = target.grow(8.0 + pulse * 5.0)
		draw_rect(ring, Color(1.0, 0.85, 0.35, 0.10 + pulse * 0.08), true)
		draw_rect(ring, Color(1.0, 0.85, 0.35, 0.95), false, 4.0)
		if arrow_from != Vector2.ZERO:
			var tip: Vector2 = target.get_center()
			var direction: Vector2 = (tip - arrow_from).normalized()
			var end: Vector2 = target.get_center() - direction * minf(target.size.length() * 0.3, 90.0)
			end = _clip_to_ring(arrow_from, end, ring)
			draw_line(arrow_from, end, Color(1.0, 0.85, 0.35, 0.95), 5.0, true)
			var side: Vector2 = Vector2(-direction.y, direction.x)
			draw_colored_polygon(PackedVector2Array([end + direction * 6.0, end - direction * 16.0 + side * 12.0, end - direction * 16.0 - side * 12.0]), Color(1.0, 0.85, 0.35, 0.95))

	func _clip_to_ring(from: Vector2, to: Vector2, ring: Rect2) -> Vector2:
		var point: Vector2 = to
		var steps: int = 30
		for step: int in range(steps + 1):
			var candidate: Vector2 = to.lerp(from, float(step) / float(steps))
			point = candidate
			if not ring.has_point(candidate):
				break
		return point
