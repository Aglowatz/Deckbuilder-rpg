class_name DeckPile
extends Control
## One player's deck on the battleboard: a stack of card backs on the UI art kit's deck base (UI-HUD-DECK) with the count on the base front. The human's deck shows the
## back of their primary Path, the opponent's the default back (`CardView.back_id`). Purely visual: cards fly in from and out to `center()`.

const PILE_SIZE: Vector2 = Vector2(150, 150)
const BASE_SIZE: Vector2 = Vector2(150, 76)
const BACK_SIZE: Vector2 = Vector2(54, 81)

## Dec 3 sleeves (Part 0, the Dealer's Visor): the face-up top card on the human's pile, a little bigger than the backs under it.
const TOP_SIZE: Vector2 = Vector2(72, 108)

## The pointer is on (or has left) the face-up top card: the HUD shows the card large, as for a card in hand.
signal top_hovered(view: CardView)
signal top_unhovered

var player_index: int = 0
var count_label: Label
var _stack: Control
## The battle whose deck this pile shows (`watch`); null = a pile that only counts.
var _game: GameState
var _top_holder: Control
var _top_uid: int = -1


## True when the base art exists (the HUD then uses this instead of its plain counter chip).
static func available() -> bool:
	return UiArt.has("UI-HUD-DECK")


func setup(index: int) -> void:
	player_index = index
	custom_minimum_size = PILE_SIZE
	size = PILE_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	name = "DeckPile%d" % index
	var base: TextureRect = TextureRect.new()
	base.texture = UiArt.texture("UI-HUD-DECK")
	base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	base.stretch_mode = TextureRect.STRETCH_SCALE
	base.position = Vector2(0, PILE_SIZE.y - BASE_SIZE.y)
	base.size = BASE_SIZE
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	_stack = Control.new()
	_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stack)
	var back: Texture2D = UiArt.texture("UI-CARDBACK-C" if index != 0 else CardView.player_sleeve_back_id())  # Dec 3 sleeves: the deck's sleeve
	for layer: int in range(3):
		var picture: TextureRect = TextureRect.new()
		picture.texture = back
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_SCALE
		picture.size = BACK_SIZE
		picture.position = Vector2((PILE_SIZE.x - BACK_SIZE.x) * 0.5 + float(layer - 1) * 2.5, 30.0 - float(layer) * 2.5)
		picture.modulate = Color(0.78, 0.74, 0.82) if layer < 2 else Color.WHITE
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if layer == 2 and index == 0:
			picture.name = "TopBack"
			SleeveShimmer.apply(picture, CardView.player_sleeve_id())  # Dec 4 (Part A4): the Path-ology sleeve shimmers on the pile
		_stack.add_child(picture)
	count_label = UIKit.label("Deck 0", &"", 22, Color("fff3d6"), HORIZONTAL_ALIGNMENT_CENTER)
	count_label.add_theme_font_override("font", UIStyle.font_bold())
	count_label.add_theme_color_override("font_outline_color", Color("1b1020"))
	count_label.add_theme_constant_override("outline_size", 6)
	count_label.position = Vector2(0, PILE_SIZE.y - BASE_SIZE.y * 0.43)
	count_label.size = Vector2(PILE_SIZE.x, 28)
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(count_label)


## Dec 3 sleeves (Part 0, the Dealer's Visor: "You can see the top card of your deck"): from now on the pile follows `game` and, while
## its seat may look (`GameState.top_card_seen`), shows the top card of the deck face up on the pile. It is checked every frame and
## redrawn only when the top card changes (a draw, a shuffle, a card put back on top). Only the human's pile is ever watched: the
## opponent's top card is never shown, whatever it wears.
func watch(game: GameState) -> void:
	_game = game
	_top_uid = -1
	_show_top(null)
	set_process(game != null)


func _process(_delta: float) -> void:
	refresh_top()


## Redraws the face-up top card when it changed; true when it did.
func refresh_top() -> bool:
	if _game == null or player_index >= _game.players.size():
		return false
	var card: CardInstance = _game.top_card_seen(player_index)
	var uid: int = card.uid if card != null else -1
	if uid == _top_uid:
		return false
	_top_uid = uid
	_show_top(card)
	return true


## The card shown face up on the pile (null when none is).
func top_view() -> CardView:
	if _top_holder == null or not is_instance_valid(_top_holder) or _top_holder.get_child_count() == 0:
		return null
	return _top_holder.get_child(_top_holder.get_child_count() - 1) as CardView


func _show_top(card: CardInstance) -> void:
	if _top_holder != null and is_instance_valid(_top_holder):
		_top_holder.queue_free()
		top_unhovered.emit()
	_top_holder = null
	if card == null or card.data == null:
		return
	_top_holder = Control.new()
	_top_holder.name = "TopCard"
	_top_holder.size = TOP_SIZE
	_top_holder.position = Vector2((PILE_SIZE.x - TOP_SIZE.x) * 0.5, 4.0)
	_top_holder.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_top_holder)
	move_child(_top_holder, _stack.get_index() + 1)
	var rim: Panel = Panel.new()
	rim.position = Vector2(-3, -3)
	rim.size = TOP_SIZE + Vector2(6, 6)
	rim.add_theme_stylebox_override("panel", UIStyle.box(Color(0, 0, 0, 0.35), UIStyle.GOLD, 2, 6, 0))
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_holder.add_child(rim)
	var view: CardView = CardView.create(card.data, CardView.Mode.FULL, true)
	view.instance_uid = card.uid
	_top_holder.add_child(view)
	CardView.fit(view, TOP_SIZE.x / CardView.SIZE.x)  # a card scales about its centre: `fit` puts its corner back on the holder's
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child: Node in view.find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_holder.mouse_entered.connect(func() -> void: top_hovered.emit(view))
	_top_holder.mouse_exited.connect(func() -> void: top_unhovered.emit())


## Where cards leave the deck / return to it, in the pile's parent coordinates.
func center() -> Vector2:
	return position + Vector2(PILE_SIZE.x * 0.5, 70.0)
