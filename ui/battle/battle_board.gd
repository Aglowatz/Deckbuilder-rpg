class_name BattleBoard
extends Control
## The card table: creates a CardView per card, lays them out per zone (hands, fields,
## infrastructure rows, set traps) and animates the rules engine's event log. It never decides anything
## about the rules; it only shows what GameState already did.

signal card_hovered(view: CardView)
signal card_unhovered(view: CardView)
signal card_input(view: CardView, event: InputEvent)

enum Zone { HAND, FIELD, INFRASTRUCTURE, TRAPS, CENTER, RESOURCES, TOKENS }

const CENTER_X: float = 985.0
const ENEMY_HAND_Y: float = 6.0
const ENEMY_INFRASTRUCTURE_Y: float = 152.0
const ENEMY_BF_Y: float = 366.0
const PLAYER_BF_Y: float = 620.0
const PLAYER_INFRASTRUCTURE_Y: float = 806.0
const HAND_Y: float = 985.0
## Fresh eyes round 2 (Oct 31): how the player's hand is laid out. Both critics read a hand card's rules text only by hovering: at the
## classic scale (0.68, centre y 985) a 450-tall card's bottom third - the rules box - lies below the 1080 edge. "compact" draws the hand a
## little smaller (0.58, 261 tall) with its centre at 950 so the whole card is on screen (bottom at 1080) and its top stays where it was
## (~820, under the Infrastructure row's bottom edge as before); "fan" keeps the classic size but spreads the cards in a wider arc with more
## tilt, which shows each card's text band between its neighbours. The default is "compact" (see docs/review/fresh_eyes_fixes_oct31/hand_*.png);
## `--hand_style=classic|compact|fan` on a battle screenshot picks one.
const HAND_STYLES: Dictionary = {
	"classic": {"scale": 0.68, "y": 985.0, "spacing": 200.0, "arc": 2.2, "rot": 2.6},
	"compact": {"scale": 0.58, "y": 950.0, "spacing": 182.0, "arc": 2.0, "rot": 2.4},
	"fan": {"scale": 0.68, "y": 975.0, "spacing": 150.0, "arc": 6.0, "rot": 5.0},
}
static var hand_style: String = "compact"
## Fix pass Nov 7 (item 12): hand cards drawn compact (cost, name, stats) until hovered. Off = the full face in the hand (tests, shots).
static var compact_hand: bool = true
## Fix pass Nov 7 (item 12, C1b F10): above this many cards the hand is laid out in two rows (the back row higher and behind).
const TWO_ROW_HAND: int = 10
## Dec 31 (Part C): the widest the player's hand is laid out (first card's centre to the last one's), so its last card, tilted, ends
## left of the deck pile and the Refuse Pile (x 1524).
const HAND_SPAN: float = 820.0
const HAND_SPAN_TWO_ROWS: float = 680.0
const TWO_ROW_LIFT: float = 92.0
const CENTER_POINT: Vector2 = Vector2(985.0, 500.0)
const BF_SPACING: float = 182.0
## Nov 18 day (Part 2.2): 86 -> 96 so a tilted (exhausted) infrastructure card no longer covers its neighbour's name bar.
const INFRASTRUCTURE_SPACING: float = 96.0
## Nov 18 day (Part 2.2): an exhausted infrastructure card tilts 8 degrees (it was 14, which pushed it over the next card).
const INFRA_EXHAUST_TILT: float = 8.0
const SCALE_HAND: float = 0.68
const SCALE_ENEMY_HAND: float = 0.3
const SCALE_BF: float = 0.56
const SCALE_INFRASTRUCTURE: float = 0.27
const SCALE_TRAP: float = 0.32
const SCALE_RESOURCE: float = 0.17
## UI art kit: with UI-HUD-RESOURCES the coins are a little smaller so they sit in the tray sockets.
const SCALE_RESOURCE_ART: float = 0.15
## The resource tray lies on its side: top-left x, size, and the socket centres along its length (fractions measured on the image, first kind first).
const ART_TRAY_X: float = 1610.0
const ART_TRAY_SIZE: Vector2 = Vector2(280, 79)
const ART_TRAY_SOCKETS: Array[float] = [0.232, 0.409, 0.586, 0.763]
## Where the newest set trap sits (the fan opens to the left): clear of the deck piles in the corner.
const TRAP_X: float = 1430.0
## Where each side's resource tray sits (centre of the first coin): the right-hand column, above the turn panel for the enemy and below it for you.
const RESOURCE_ORIGIN: Array[Vector2] = [Vector2(1671, 668), Vector2(1671, 166)]
const RESOURCE_SLOT_PITCH: float = 62.0
const SCALE_CENTER: float = 0.85

var game: GameState
var fx: BattleFX
var human: int = 0
## Fable Nov 12 (Part 4.2): the seat whose cards are reflections of the other player's deck (Primm's Phase 2), -1 = nobody. Their face-up
## cards wear the silver mirror sheen (`CardView.show_as_mirror_copy`).
var mirror_owner: int = -1
## The battle speed (1 = normal). Overnight Oct 28-29: the effects layer follows it too.
var speed: float = 1.0:
	set(value):
		speed = value
		if fx != null:
			fx.speed = value

var views: Dictionary = {}
var zones: Dictionary = {}
var card_data: Dictionary = {}
var order: Array[int] = []
var attacking: Dictionary = {}
var blockers: Dictionary = {}
var hover_uid: int = 0
var drag_uid: int = 0
var drag_center: Vector2 = Vector2.ZERO
var deck_anchor: Array[Vector2] = [Vector2(1720, 858), Vector2(1765, 84)]
var grave_anchor: Array[Vector2] = [Vector2(1830, 858), Vector2(1830, 84)]
var portrait_anchor: Array[Vector2] = [Vector2(180, 960), Vector2(180, 100)]
var _targets: Dictionary = {}
var _center_uid: int = 0
var _last_damage_seq: int = -10
var _hover_zone_lift: bool = true


func setup(game_state: GameState, effects: BattleFX) -> void:
	game = game_state
	fx = effects
	if fx != null:
		fx.speed = speed
	human = 0
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	register_all()


# ---- Card registry ----------------------------------------------------------------------


func register_all() -> void:
	for player: PlayerState in game.players:
		for zone_cards: Array[CardInstance] in [player.deck, player.hand, player.field, player.infrastructure, player.refuse_pile, player.traps, player.resources, player.tokens]:
			for card: CardInstance in zone_cards:
				card_data[card.uid] = card.data


func register_uid(uid: int) -> void:
	if uid <= 0 or card_data.has(uid):
		return
	var card: CardInstance = game.find_card(uid)
	if card != null:
		card_data[uid] = card.data


func _slot(uid: int) -> int:
	return (game.find_card(uid).owner if game.find_card(uid) != null else _owner_of_view(uid))


func _owner_of_view(uid: int) -> int:
	var view: CardView = views.get(uid) as CardView
	return int(view.get_meta("owner", 0)) if view != null else 0


func owner_of(uid: int) -> int:
	if views.has(uid):
		return _owner_of_view(uid)
	var card: CardInstance = game.find_card(uid)
	return card.owner if card != null else 0


func view_for(uid: int) -> CardView:
	return views.get(uid) as CardView


# ---- View creation ----------------------------------------------------------------------


func ensure_view(uid: int, zone: Zone, owner_index: int, from: Vector2 = Vector2(-1, -1), start_scale: float = 0.0) -> CardView:
	if views.has(uid):
		return views[uid] as CardView
	register_uid(uid)
	var data: CardData = card_data.get(uid) as CardData
	if data == null:
		return null
	var hidden: bool = _is_hidden(owner_index, zone)
	var view: CardView = CardView.create(data, CardView.Mode.BACK if hidden else _mode_for(zone, owner_index))
	view.instance_uid = uid
	view.set_meta("owner", owner_index)
	if owner_index == mirror_owner:
		view.mirror_copy = true  # a card revealed later (played from his hidden hand) builds its face with the sheen
		if not hidden:
			view.show_as_mirror_copy()
	view.set_meta("opponent_back", owner_index != human)
	view.set_meta("player_sleeve", owner_index == human)  # Dec 3 sleeves: the human's cards wear the deck's sleeve
	view.set_meta("hidden", hidden)
	_mark_trap(view, zone, hidden)
	view.hovered.connect(func(v: CardView) -> void: _on_hover(v))
	view.unhovered.connect(func(v: CardView) -> void: _on_unhover(v))
	view.gui_event.connect(func(v: CardView, e: InputEvent) -> void: card_input.emit(v, e))
	add_child(view)
	# Graphics Tier 1, Part 3: cards take the effect lights (no 2D occluders: a hit lands on a card, and a light inside a card's occluder went black).
	BattleLights.mark_lit(view)
	views[uid] = view
	zones[uid] = zone
	order.append(uid)
	var origin: Vector2 = from if from.x >= 0.0 else deck_anchor[owner_index]
	view.scale = Vector2.ONE * (start_scale if start_scale > 0.0 else 0.2)
	view.position = origin - CardView.SIZE * 0.5
	view.modulate.a = 0.0
	# Fix pass Nov 7 (item 10, C4c F6): a new view shows the card's live stats at once - a card drawn into the hand showed its printed
	# stats (7/4) under Primm's Standardization (3/3 plus buffs) until it was played.
	_refresh_view.call_deferred(uid)
	return view


## New brief, Part B: X-Ray Goggles (Modifier.Kind.REVEAL_OPPONENT_HAND) reveals the opponent's
## hand to the human - but never a set trap, whatever equipment either side has. TRAPS always
## stays hidden here regardless of any modifier; only HAND is ever affected.
func _is_hidden(owner_index: int, zone: Zone) -> bool:
	if owner_index == human:
		return false
	if zone == Zone.TRAPS:
		return true
	if zone == Zone.HAND:
		return not game.players[human].modifiers.has(Modifier.Kind.REVEAL_OPPONENT_HAND)
	return false


## Fix pass Nov 7 (item 12, C7 F2): the player's hand cards show cost, name and stats (the compact face); the hovered one is shown whole.
func _mode_for(zone: Zone, owner_index: int = -1) -> CardView.Mode:
	if zone == Zone.HAND and owner_index == human and compact_hand:
		return CardView.Mode.COMPACT
	match zone:
		Zone.FIELD:
			return CardView.Mode.COMPACT
		Zone.RESOURCES:
			return CardView.Mode.COIN
		Zone.TRAPS:
			return CardView.Mode.BACK
		_:
			return CardView.Mode.FULL


func _on_hover(view: CardView) -> void:
	var uid: int = view.instance_uid
	if zones.get(uid, -1) == Zone.HAND and int(view.get_meta("owner", 0)) == human:
		var before: int = hover_uid
		hover_uid = uid
		# Fix pass Nov 7 (item 12): the raised card is shown whole (rules text and all); the others stay compact.
		if before != 0 and before != uid and zones.get(before, -1) == Zone.HAND and view_for(before) != null:
			view_for(before).set_mode(_mode_for(Zone.HAND, human))
		view.set_mode(CardView.Mode.FULL)
		layout()
	elif zones.get(uid, -1) == Zone.FIELD and field_hover_uid != uid:
		# Dec 31 (Part C): a unit of a crowded row lifts to full size while the pointer is on it
		field_hover_uid = uid
		if row_is_crowded(int(view.get_meta("owner", 0))):
			layout()
	card_hovered.emit(view)


func _on_unhover(view: CardView) -> void:
	if hover_uid == view.instance_uid:
		hover_uid = 0
		if zones.get(view.instance_uid, -1) == Zone.HAND and not bool(view.get_meta("hidden", false)):
			view.set_mode(_mode_for(Zone.HAND, int(view.get_meta("owner", 0))))
		layout()
	if field_hover_uid == view.instance_uid:
		field_hover_uid = 0
		if row_is_crowded(int(view.get_meta("owner", 0))):
			layout()
	card_unhovered.emit(view)


## Dec 31 (Part C): the player's hand as drawn now (the union of its cards, turned ones included), in canvas units; empty with no hand.
func player_hand_rect() -> Rect2:
	var result: Rect2 = Rect2()
	for uid: int in _cards_in(human, Zone.HAND):
		var view: CardView = view_for(uid)
		if view == null:
			continue
		var transform: Transform2D = view.get_global_transform()
		var rect: Rect2 = Rect2(transform * Vector2.ZERO, Vector2.ZERO)
		for corner: Vector2 in [Vector2(CardView.SIZE.x, 0.0), CardView.SIZE, Vector2(0.0, CardView.SIZE.y)]:
			rect = rect.expand(transform * corner)
		result = rect if not result.has_area() else result.merge(rect)
	return result


## Dec 31 (Part C): true when a player's battlefield row is drawn smaller or overlapped (more units than fit at full size).
func row_is_crowded(owner_index: int) -> bool:
	var count: int = _field_stacks(_cards_in(owner_index, Zone.FIELD), Zone.FIELD).size()
	var mine: bool = owner_index == human
	return bool(row_fit(count, SCALE_BF, BF_SPACING, player_row_left if mine else ROW_LEFT, FIELD_RIGHT[0 if mine else 1], CENTER_X)["crowded"])


func set_zone(uid: int, zone: Zone) -> void:
	var view: CardView = view_for(uid)
	if view == null:
		return
	zones[uid] = zone
	order.erase(uid)
	order.append(uid)
	var hidden: bool = _is_hidden(int(view.get_meta("owner", 0)), zone)
	view.set_meta("hidden", hidden)
	_mark_trap(view, zone, hidden)
	# Nov 18 day (Part 2.3): only a hovered HAND card is shown whole. A hand card clicked while hovered kept hover_uid, so it landed on the
	# field in the detail look (rules text) next to its full-art twin; every unit and token on the field now uses the field look.
	if hover_uid == uid and zone != Zone.HAND:
		hover_uid = 0
	view.set_mode(CardView.Mode.BACK if hidden else (CardView.Mode.FULL if uid == hover_uid and zone == Zone.HAND else _mode_for(zone, int(view.get_meta("owner", 0)))))
	_refresh_view(uid)


## Traps as face-down cards (Oct 19): every set trap shows the card back, the owner's included. `face_down_trap` marks a set trap (the
## enemy's hover reads "Face-down Trap"); `trap_peek` lets the player read their own (the HUD preview shows the card behind the back).
func _mark_trap(view: CardView, zone: Zone, hidden: bool) -> void:
	view.set_meta("face_down_trap", zone == Zone.TRAPS)
	view.set_meta("trap_peek", zone == Zone.TRAPS and not hidden)


func _refresh_view(uid: int) -> void:
	var view: CardView = view_for(uid)
	var card: CardInstance = game.find_card(uid)
	if view != null and card != null and not bool(view.get_meta("hidden", false)):
		view.apply_instance(card, game)


func refresh_all() -> void:
	for uid: int in views.keys():
		_refresh_view(uid)


# ---- Layout -----------------------------------------------------------------------------


func _cards_in(owner_index: int, zone: Zone) -> Array[int]:
	var result: Array[int] = []
	for uid: int in order:
		if views.has(uid) and zones.get(uid) == zone and int(view_for(uid).get_meta("owner", 0)) == owner_index:
			result.append(uid)
	return result


func layout(animated: bool = true) -> void:
	_targets.clear()
	for owner_index: int in range(2):
		_layout_hand(owner_index)
		_layout_row(owner_index, Zone.FIELD, PLAYER_BF_Y if owner_index == human else ENEMY_BF_Y, SCALE_BF, BF_SPACING, CENTER_X, 1250.0)
		_layout_row(owner_index, Zone.INFRASTRUCTURE, PLAYER_INFRASTRUCTURE_Y if owner_index == human else ENEMY_INFRASTRUCTURE_Y, SCALE_INFRASTRUCTURE, INFRASTRUCTURE_SPACING, CENTER_X - 130.0, 950.0)
		_layout_traps(owner_index)
		_layout_resources(owner_index)
		_layout_tokens(owner_index)
	_place_blockers()
	var center: Array[int] = []
	for uid: int in order:
		if views.has(uid) and zones.get(uid) == Zone.CENTER:
			center.append(uid)
	for index: int in range(center.size()):
		_targets[center[index]] = {"pos": CENTER_POINT + Vector2(float(index) * 60.0, 0.0), "rot": 0.0, "scale": SCALE_CENTER, "z": 120 + index}
	if drag_uid != 0 and views.has(drag_uid):
		_targets[drag_uid] = {"pos": drag_center, "rot": 0.0, "scale": 0.78, "z": 200, "instant": true}
	for uid: int in _targets.keys():
		_apply_target(uid, _targets[uid] as Dictionary, animated)


func _layout_hand(owner_index: int) -> void:
	var cards: Array[int] = _cards_in(owner_index, Zone.HAND)
	var count: int = cards.size()
	if count == 0:
		return
	var mine: bool = owner_index == human
	var style: Dictionary = HAND_STYLES.get(hand_style, HAND_STYLES["compact"]) as Dictionary
	var hand_y: float = float(style["y"]) if mine else ENEMY_HAND_Y
	var rows: int = 2 if mine and count > TWO_ROW_HAND else 1
	var back_count: int = count / 2 if rows == 2 else 0
	for index: int in range(count):
		# Fix pass Nov 7 (item 12): two rows above TWO_ROW_HAND cards - the first half in a back row, higher and behind the front row.
		var in_back: bool = index < back_count
		var row_count: int = back_count if in_back else count - back_count
		var row_index: int = index if in_back else index - back_count
		# Dec 31 (Part C): the player's hand ends left of the deck and the Refuse Pile (HAND_SPAN; the back row of a two-row hand is
		# drawn half a step to the right, so it gets less)
		var spacing: float = minf((float(style["spacing"]) if mine else 62.0), ((HAND_SPAN_TWO_ROWS if rows == 2 else HAND_SPAN) if mine else 520.0) / float(maxi(row_count - 1, 1)))
		var offset: float = float(row_index) - float(row_count - 1) * 0.5
		var arc: float = offset * offset * (float(style["arc"]) if mine else 1.0)
		var uid: int = cards[index]
		var center: Vector2 = Vector2(CENTER_X + offset * spacing + (spacing * 0.5 if in_back else 0.0), hand_y + arc - (TWO_ROW_LIFT if in_back else 0.0))
		var rotation_degrees: float = offset * (float(style["rot"]) if mine else -1.8)
		var card_scale: float = float(style["scale"]) if mine else SCALE_ENEMY_HAND
		var z: int = 10 + index + (0 if in_back else 30)
		if uid == hover_uid and mine and _hover_zone_lift:
			center = Vector2(center.x, HAND_Y - 150.0)
			rotation_degrees = 0.0
			card_scale = 0.86
			z = 100
		_targets[uid] = {"pos": center, "rot": rotation_degrees, "scale": card_scale, "z": z}


## Dec 31 (Part C, busy boards): every row has a free band between the fixed interface on its left (the rules list, the items) and on
## its right (the turn and phase panel, the resource counters, the Refuse Piles and decks, its own trap fan). A row that is too long
## for its band first closes its gaps, then draws its cards a little smaller (never under `ROW_MIN_SHARE` of their size), then
## overlaps them like a fanned hand, each card showing its left part with its name, keyword chips and its attack / health plate
## (`CardView.set_strip`). A hovered card of a crowded row lifts to full size on top. The bands, in canvas px:
const ROW_LEFT: float = 384.0
## Right limits of the battlefield rows, [the player's, the enemy's]: both end left of the Refuse Piles (x 1524; a turned unit of
## the player's reaches down to the top of theirs), which also keeps them off the resource counters and the turn panel.
const FIELD_RIGHT: Array[float] = [1516.0, 1516.0]
## The Infrastructure rows end where the trap fan starts (`_trap_fan_left`), at most here (the Refuse Piles and decks).
const INFRA_RIGHT: float = 1516.0
const ROW_MIN_SHARE: float = 0.82
const ROW_GAP: float = 6.0
## How much wider than upright a card is drawn when it is turned (an exhausted unit 7 degrees, an Infrastructure 8).
const FIELD_TILT_PAD: float = 1.175
const INFRA_TILT_PAD: float = 1.2
## The left limit of the player's rows: the screen moves it right when the item bar is long (`BattleScreen`).
var player_row_left: float = ROW_LEFT
## The unit under the pointer (either side): in a crowded row it is drawn at full size on top.
var field_hover_uid: int = 0


## How a row of `count` slots fits the band from `left` to `right`: {"scale", "step" (px between two centres), "center" (x of the
## row's middle), "strip" (the share of a card's width that shows beside its neighbour, 1.0 = nothing overlaps), "crowded"}.
## Up to the count that fits at `card_scale` with `spacing` the row is unchanged and stays centred on `center_x`.
static func row_fit(count: int, card_scale: float, spacing: float, left: float, right: float, center_x: float, min_share: float = ROW_MIN_SHARE, tilt_pad: float = FIELD_TILT_PAD) -> Dictionary:
	var width: float = maxf(right - left, 1.0)
	var scale: float = card_scale
	var step: float = spacing
	if count > 1:
		var end_width: float = CardView.SIZE.x * scale * tilt_pad
		if float(count - 1) * step + end_width > width:
			# smaller cards, edge to edge with a small gap...
			var fitting: float = (width - float(count - 1) * ROW_GAP) / (CardView.SIZE.x * (float(count - 1) + tilt_pad))
			scale = clampf(fitting, card_scale * min_share, card_scale)
			end_width = CardView.SIZE.x * scale * tilt_pad
			# ...and past that they overlap
			step = minf(spacing, (width - end_width) / float(count - 1))
	var half: float = (float(maxi(count - 1, 0)) * step + CardView.SIZE.x * scale * tilt_pad) * 0.5
	var center: float = center_x
	if half * 2.0 >= width:
		center = (left + right) * 0.5
	else:
		center = clampf(center_x, left + half, right - half)
	var strip: float = clampf(step / (CardView.SIZE.x * scale), 0.0, 1.0)
	return {"scale": scale, "step": step, "center": center, "strip": strip, "crowded": scale < card_scale - 0.0005 or strip < 0.999}


## The left edge of a player's trap fan (the Infrastructure row ends before it); the band's own limit when no trap is set.
func _trap_fan_left(owner_index: int) -> float:
	var count: int = _cards_in(owner_index, Zone.TRAPS).size()
	if count == 0:
		return INFRA_RIGHT
	return minf(INFRA_RIGHT, TRAP_X - float(count - 1) * TRAP_FAN_STEP - CardView.SIZE.x * SCALE_TRAP * 0.5 * 1.3 - 8.0)


func _layout_row(owner_index: int, zone: Zone, y: float, card_scale: float, spacing: float, center_x: float, _max_width: float) -> void:
	var cards: Array[int] = _cards_in(owner_index, zone)
	if cards.is_empty():
		if zone == Zone.FIELD:
			_hide_stack_badges(owner_index, 0)
		return
	# Overnight Nov 10-11 (Part 1.4, the exported-build critic's #4): identical tokens on the battlefield share one slot - one card with a
	# "xN" count - so a boss's swarm (seven Sashimi Weenies) never overlaps the row. Nothing else about the row moves (`_field_stacks`).
	var slots: Array = _field_stacks(cards, zone)
	var count: int = slots.size()
	var mine: bool = owner_index == human
	var left: float = player_row_left if mine else ROW_LEFT
	var right: float = FIELD_RIGHT[0 if mine else 1] if zone == Zone.FIELD else _trap_fan_left(owner_index)
	var fit: Dictionary = row_fit(count, card_scale, spacing, left, right, center_x, ROW_MIN_SHARE if zone == Zone.FIELD else 1.0, FIELD_TILT_PAD if zone == Zone.FIELD else INFRA_TILT_PAD)
	var base_scale: float = card_scale
	card_scale = float(fit["scale"])
	var step: float = float(fit["step"])
	center_x = float(fit["center"])
	var crowded: bool = bool(fit["crowded"])
	var stack_badges: int = 0
	for index: int in range(count):
		var members: Array = slots[index] as Array
		var offset: float = float(index) - float(count - 1) * 0.5
		var spread: Dictionary = stack_spread(members.size(), card_scale)
		for depth: int in range(members.size()):
			var uid: int = int(members[depth])
			var pos: Vector2 = Vector2(center_x + offset * step, y) + stack_offset(members.size(), depth, card_scale)
			var rot: float = 0.0
			var card: CardInstance = game.find_card(uid)
			if zone == Zone.FIELD:
				var dir: float = -1.0 if owner_index == human else 1.0
				if attacking.has(uid):
					pos.y += dir * 70.0
			if card != null and card.exhausted and zone != Zone.FIELD:
				rot = INFRA_EXHAUST_TILT
			elif card != null and card.exhausted:
				rot = 7.0
			var z: int = 5 + index + depth
			if uid == hover_uid:
				z = 90
			var shown_at: float = float(spread["scale"])
			var view: CardView = view_for(uid)
			if zone == Zone.FIELD and view != null:
				# a crowded row: the hovered unit lifts to full size on top (kept inside the band); the others show their left part
				var lifted: bool = crowded and uid == field_hover_uid and members.size() == 1
				if lifted:
					shown_at = base_scale
					z = 90
					rot = 0.0
					var reach: float = CardView.SIZE.x * base_scale * 0.5
					pos.x = clampf(pos.x, left + reach, maxf(left + reach, right - reach))
				view.set_strip(1.0 if lifted or index == count - 1 else float(fit["strip"]))
			_targets[uid] = {"pos": pos, "rot": rot, "scale": shown_at, "z": z}
			if view != null:
				view.set_meta("stack_depth", depth)
		if members.size() > 1 and zone == Zone.FIELD:
			var top: Vector2 = (_targets[int(members[0])] as Dictionary)["pos"] as Vector2
			var shown_scale: float = float(spread["scale"])
			var badge: Label = _stack_badge(owner_index, stack_badges)
			badge.visible = true
			badge.text = "x%d" % members.size()
			badge.position = top + Vector2(CardView.SIZE.x * shown_scale * 0.5 - 30.0, -CardView.SIZE.y * shown_scale * 0.5 - 10.0)
			stack_badges += 1
	if zone == Zone.FIELD:
		_hide_stack_badges(owner_index, stack_badges)


## Nov 18 day (Part 2.2): a stack of identical tokens fans upward inside its lane so a clear strip of every card underneath shows - its
## name bar and a little art (`STACK_PEEK` of the card's height) - instead of 6 px. At most `STACK_SHOWN` cards are fanned (the rest lie
## under the front card; the "x5" badge counts them). To keep the lane's height (the board layout does not move) a fanned stack draws
## its cards a little smaller: a lone card is unchanged.
const STACK_PEEK: float = 0.2
const STACK_SHOWN: int = 3
const STACK_NUDGE_X: float = 8.0


## {"scale", "peek" (px between two fanned cards), "shown"} for a stack of `size` cards in a lane drawn at `card_scale`.
static func stack_spread(size: int, card_scale: float) -> Dictionary:
	var shown: int = clampi(size, 1, STACK_SHOWN)
	var scale: float = card_scale / (1.0 + STACK_PEEK * float(shown - 1))
	return {"scale": scale, "peek": CardView.SIZE.y * scale * STACK_PEEK, "shown": shown}


## Where card `depth` of a `size`-card stack sits from the slot's centre: depth 0 (drawn first, underneath) highest, the front card
## lowest, all inside the lane a lone card would fill.
static func stack_offset(size: int, depth: int, card_scale: float) -> Vector2:
	if size <= 1:
		return Vector2.ZERO
	var spread: Dictionary = stack_spread(size, card_scale)
	var shown: int = int(spread["shown"])
	var row: int = mini(depth, shown - 1)
	var lane_top: float = -CardView.SIZE.y * card_scale * 0.5
	var y: float = lane_top + float(row) * float(spread["peek"]) + CardView.SIZE.y * float(spread["scale"]) * 0.5
	return Vector2(STACK_NUDGE_X * (float(row) - float(shown - 1) * 0.5), y)


## The row's slots: each an Array of uids that share one place - a lone card, or identical tokens (same card, same live numbers, same
## state) that are neither attacking, blocking, blocked nor being dragged. Only the battlefield stacks; authoring order is kept.


func _field_stacks(cards: Array[int], zone: Zone) -> Array:
	var slots: Array = []
	if zone != Zone.FIELD:
		for uid: int in cards:
			slots.append([uid])
		return slots
	var by_signature: Dictionary = {}
	for uid: int in cards:
		var signature: String = _stack_signature(uid)
		if signature.is_empty():
			slots.append([uid])
			continue
		if by_signature.has(signature):
			(by_signature[signature] as Array).append(uid)
			continue
		var slot: Array = [uid]
		by_signature[signature] = slot
		slots.append(slot)
	return slots


## What makes two tokens "identical" for stacking; "" for a card that never stacks.
func _stack_signature(uid: int) -> String:
	var card: CardInstance = game.find_card(uid)
	if card == null or card.data == null or not card.is_token() or uid == drag_uid:
		return ""
	if attacking.has(uid) or blockers.has(uid) or blockers.values().has(uid):
		return ""
	var keywords: PackedStringArray = []
	for keyword: CardEnums.Keyword in card.granted_keywords + card.temp_keywords:
		keywords.append(str(int(keyword)))
	keywords.sort()
	return "%s|%d|%d|%d|%d|%d|%d|%d|%d|%d|%s" % [card.data.id, card.attack_bonus + card.temp_attack + card.lingering_attack(), card.defense_bonus + card.temp_defense + card.lingering_defense(),
		card.damage, 1 if card.exhausted else 0, 1 if card.just_arrived else 0, card.set_attack, card.set_defense, card.buffs, card.overgrowth_stacks, ",".join(keywords)]


## The "x3" over a stack of identical tokens on the battlefield (one Label per stack, reused between layouts).
func _stack_badge(owner_index: int, stack_index: int) -> Label:
	var node_name: String = "FieldStack%d_%d" % [owner_index, stack_index]
	var existing: Node = get_node_or_null(node_name)
	if existing is Label:
		return existing as Label
	var badge: Label = Label.new()
	badge.name = node_name
	badge.add_theme_font_size_override("font_size", 22)
	badge.add_theme_color_override("font_color", Color("fff3d6"))
	badge.add_theme_color_override("font_outline_color", Color("1b1020"))
	badge.add_theme_constant_override("outline_size", 7)
	badge.add_theme_stylebox_override("normal", UIStyle.box(Color(0.12, 0.07, 0.16, 0.92), UIStyle.GOLD, 2, 10))
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.custom_minimum_size = Vector2(46, 30)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.z_index = 95
	add_child(badge)
	return badge


func _hide_stack_badges(owner_index: int, from_index: int) -> void:
	var index: int = from_index
	while get_node_or_null("FieldStack%d_%d" % [owner_index, index]) != null:
		(get_node("FieldStack%d_%d" % [owner_index, index]) as Label).visible = false
		index += 1


## The battlefield stacks as the player sees them: [{"id", "count", "uids"}] per owner - for tests and the pad.
func field_stacks_of(owner_index: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for slot: Variant in _field_stacks(_cards_in(owner_index, Zone.FIELD), Zone.FIELD):
		var members: Array = slot as Array
		var first: int = int(members[0])
		result.append({"id": card_data[first].id if card_data.has(first) else "?", "count": members.size(), "uids": members})
	return result


## Blockers step up next to the unit they block.
func _place_blockers() -> void:
	for blocker_uid: int in blockers.keys():
		var attacker_uid: int = int(blockers[blocker_uid])
		if not _targets.has(blocker_uid) or not _targets.has(attacker_uid):
			continue
		var blocker_target: Dictionary = _targets[blocker_uid] as Dictionary
		var attacker_pos: Vector2 = (_targets[attacker_uid] as Dictionary)["pos"] as Vector2
		var dy: float = 150.0 if owner_of(blocker_uid) == human else -150.0
		blocker_target["pos"] = attacker_pos + Vector2(38.0, dy)
		blocker_target["z"] = 40


## Set traps (Oct 19): face-down cards in a small fan beside their owner's infrastructure row (the player's near the player, the enemy's near
## the enemy), so the count reads at a glance; no slot boxes. The cap (`PlayerState.max_traps`) is unchanged.
const TRAP_FAN_STEP: float = 34.0


func _layout_traps(owner_index: int) -> void:
	var cards: Array[int] = _cards_in(owner_index, Zone.TRAPS)
	var y: float = PLAYER_INFRASTRUCTURE_Y if owner_index == human else ENEMY_INFRASTRUCTURE_Y
	var count: int = cards.size()
	for index: int in range(count):
		var spread: float = float(index) - float(count - 1) * 0.5
		var lift: float = absf(spread) * 4.0
		_targets[cards[index]] = {"pos": Vector2(TRAP_X - float(count - 1 - index) * TRAP_FAN_STEP, y + lift * (1.0 if owner_index == human else -1.0)), "rot": spread * 7.0, "scale": SCALE_TRAP, "z": 4 + index}


## The four resources sit in a fixed tray: one slot per kind (Iron, Red Tape, Ingredient, Garbage), each with a faint icon, a
## count and a tooltip. Coins of a kind stack inside their slot with a small offset.
func _layout_resources(owner_index: int) -> void:
	var cards: Array[int] = _cards_in(owner_index, Zone.RESOURCES)
	var counts: Dictionary = {}
	var kinds: Array[ResourceKind.Kind] = ResourceKind.all()
	for uid: int in cards:
		var kind: int = card_data[uid].resource_kind if card_data.has(uid) else 0
		var slot: int = kinds.find(kind as ResourceKind.Kind)
		var stacked: int = int(counts.get(kind, 0))
		counts[kind] = stacked + 1
		var stack_offset: Vector2 = Vector2(minf(float(stacked), 5.0) * 2.5, -minf(float(stacked), 5.0) * 1.5)
		var pos: Vector2 = _socket_center(owner_index, maxi(slot, 0)) + stack_offset + (Vector2.ZERO if _art_resources() else Vector2(-6.0, -4.0))
		_targets[uid] = {"pos": pos, "rot": 0.0, "scale": SCALE_RESOURCE_ART if _art_resources() else SCALE_RESOURCE, "z": 30 + stacked}
	var tray: Control = _tray(owner_index)
	for slot_index: int in range(kinds.size()):
		var count: int = int(counts.get(int(kinds[slot_index]), 0))
		var label: Label = tray.get_node("Count%d" % slot_index) as Label
		var text: String = "x%d" % count
		if label.text != text and label.has_meta(&"shown"):
			_pop_count(label, ResourceKind.COLORS[kinds[slot_index]] as Color)
		label.set_meta(&"shown", true)
		label.text = text
		(tray.get_node("Icon%d" % slot_index) as TextureRect).modulate.a = 0.55 if count == 0 else 0.0


## Dec 9 night (Part C): a resource counter whose number changes pops (a quick grow and settle) in its resource's colour. With Reduce
## motion only the colour flashes.
var count_pops: int = 0


func _pop_count(label: Label, color: Color) -> void:
	count_pops += 1
	var previous: Variant = label.get_meta(&"pop") if label.has_meta(&"pop") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	label.pivot_offset = label.size * 0.5
	var tween: Tween = label.create_tween().set_parallel(true)
	label.modulate = color.lightened(0.45)
	tween.tween_property(label, "modulate", Color.WHITE, 0.35)
	if not Settings.reduce_motion:
		label.scale = Vector2.ONE * 1.6
		tween.tween_property(label, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		label.scale = Vector2.ONE
	label.set_meta(&"pop", tween)


## Dec 9 night (Part C): a card that cannot be played or used shakes its head (a short sideways shake and a red tint), so the refusal is
## seen on the card and not only read in the toast. With Reduce motion only the tint shows.
var refused_uid: int = -1
var refuse_count: int = 0


func refuse_shake(uid: int) -> void:
	var view: CardView = view_for(uid)
	if view == null:
		return
	refused_uid = uid
	refuse_count += 1
	var old: Node = view.get_node_or_null("RefuseTint")
	if old != null:
		old.free()
	var tint: Panel = Panel.new()
	tint.name = "RefuseTint"
	tint.position = Vector2(3, 3)
	tint.size = CardView.SIZE - Vector2(6, 6)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tint.add_theme_stylebox_override("panel", UIStyle.box(Color(0.95, 0.18, 0.14, 0.42), Color(1.0, 0.35, 0.3, 0.9), 4, 14))
	view.add_child(tint)
	var fade: Tween = tint.create_tween()
	fade.tween_interval(0.12)
	fade.tween_property(tint, "modulate:a", 0.0, 0.25)
	fade.tween_callback(tint.queue_free)
	if Settings.reduce_motion or not _targets.has(uid):
		return
	var previous: Variant = view.get_meta("tween") if view.has_meta("tween") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	var rest: float = ((_targets[uid] as Dictionary)["pos"] as Vector2).x - CardView.SIZE.x * 0.5
	var tween: Tween = create_tween()
	for offset: float in [12.0, -10.0, 7.0, -4.0, 0.0]:
		tween.tween_property(view, "position:x", rest + offset, 0.045)
	view.set_meta("tween", tween)


func _art_resources() -> bool:
	return UiArt.has("UI-HUD-RESOURCES")


## The centre of resource socket `slot` of a player's tray (the old row of slots without the art).
func _socket_center(owner_index: int, slot: int) -> Vector2:
	if not _art_resources():
		return RESOURCE_ORIGIN[owner_index] + Vector2(float(slot) * RESOURCE_SLOT_PITCH, 0.0)
	var top: float = RESOURCE_ORIGIN[owner_index].y - ART_TRAY_SIZE.y * 0.5
	return Vector2(ART_TRAY_X + ART_TRAY_SIZE.x * ART_TRAY_SOCKETS[slot], top + ART_TRAY_SIZE.y * 0.5)


## Dec 30 (Part A): a player's resource tray in canvas units (tips never cover it).
func tray_rect(owner_index: int) -> Rect2:
	var top_left: Vector2 = Vector2(ART_TRAY_X, RESOURCE_ORIGIN[owner_index].y - ART_TRAY_SIZE.y * 0.5)
	return Rect2(global_position + top_left, ART_TRAY_SIZE)


func _tray(owner_index: int) -> Control:
	var node_name: String = "ResourceTray%d" % owner_index
	var existing: Node = get_node_or_null(node_name)
	if existing is Control:
		return existing as Control
	var tray: Control = Control.new()
	tray.name = node_name
	tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tray.z_index = 20
	add_child(tray)
	var kinds: Array[ResourceKind.Kind] = ResourceKind.all()
	if _art_resources():
		var frame: TextureRect = TextureRect.new()
		frame.name = "TrayArt"
		frame.texture = UiSkin.rotated_texture("UI-HUD-RESOURCES", ART_TRAY_SIZE)
		frame.position = Vector2(ART_TRAY_X, RESOURCE_ORIGIN[owner_index].y - ART_TRAY_SIZE.y * 0.5)
		frame.size = ART_TRAY_SIZE
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tray.add_child(frame)
	for slot_index: int in range(kinds.size()):
		var kind: ResourceKind.Kind = kinds[slot_index]
		var center: Vector2 = _socket_center(owner_index, slot_index)
		var slot: Panel = Panel.new()
		slot.name = "Slot%d" % slot_index
		slot.position = center - Vector2(RESOURCE_SLOT_PITCH * 0.5 - 3.0, 32.0)
		slot.size = Vector2(RESOURCE_SLOT_PITCH - 6.0, 84.0)
		if _art_resources():
			slot.position = center - Vector2(24.0, 24.0)
			slot.size = Vector2(48.0, 48.0)
			slot.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			slot.add_theme_stylebox_override("panel", UIStyle.box(Color(0.05, 0.03, 0.09, 0.55), Color(ResourceKind.COLORS[kind] as Color, 0.55), 2, 10))
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		HoverTip.attach(slot, "%s (resource)" % ResourceKind.display_name(kind), str(ResourceKind.DESCRIPTIONS[kind]), ResourceKind.COLORS[kind] as Color, IconArt.resource_id(kind))
		tray.add_child(slot)
		var icon: TextureRect = IconArt.glyph_or(IconArt.resource_id(kind), CardIcons.named(str(CardIcons.RESOURCE_ICONS[ResourceKind.Kind.keys()[kind]])), ResourceKind.COLORS[kind] as Color, 34.0)
		icon.name = "Icon%d" % slot_index
		icon.position = center - (Vector2(15, 15) if _art_resources() else Vector2(17, 21))
		icon.size = Vector2(30, 30) if _art_resources() else Vector2(34, 34)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tray.add_child(icon)
		var count: Label = Label.new()
		count.name = "Count%d" % slot_index
		count.position = center + (Vector2(-RESOURCE_SLOT_PITCH * 0.5 + 3.0, 14.0) if _art_resources() else Vector2(-RESOURCE_SLOT_PITCH * 0.5 + 3.0, 28.0))
		count.z_index = 45
		count.size = Vector2(RESOURCE_SLOT_PITCH - 6.0, 22.0)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count.add_theme_font_size_override("font_size", 15)
		count.add_theme_color_override("font_color", Color("f1e6c8"))
		count.add_theme_color_override("font_outline_color", Color("1b1020"))
		count.add_theme_constant_override("outline_size", 6)
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tray.add_child(count)
	return tray


## Tokens on the board as cards (Oct 19): the non-unit tokens a player holds (Contracts, Clauses...) lie as small cards in the right-hand
## column, one stack per token type with a count badge ("x3") when there are several; their art shows when it exists (the card style
## otherwise). Using or destroying one removes its card with the usual fade. Unit tokens stay on the field; resources keep their tray.
const TOKEN_CARD_ORIGIN: Array[Vector2] = [Vector2(1650, 764), Vector2(1650, 70)]  # Dec 31 (Part C): clear of the resource counters (they touched them by 5 to 7 px)
const TOKEN_STACK_PITCH: float = 86.0
const SCALE_TOKEN_CARD: float = 0.24
const TOKEN_STACK_STEP: Vector2 = Vector2(3.0, -2.5)
## Nov 18 day (Part 2.2): a token stack fans downward so the name bar of every card underneath shows (it was offset 2.5 px): the card
## underneath sits highest, each next one `TOKEN_PEEK` of a card lower, at most `STACK_SHOWN` fanned (the "x5" badge counts the rest).
const TOKEN_PEEK: float = 0.22


func _layout_tokens(owner_index: int) -> void:
	var cards: Array[int] = _cards_in(owner_index, Zone.TOKENS)
	cards.sort()
	var stacks: Array[String] = []
	var members: Dictionary = {}
	for uid: int in cards:
		var key: String = card_data[uid].id if card_data.has(uid) else "?"
		if not members.has(key):
			stacks.append(key)
			members[key] = [] as Array[int]
		(members[key] as Array[int]).append(uid)
	for stack_index: int in range(stacks.size()):
		var uids: Array[int] = members[stacks[stack_index]] as Array[int]
		var base: Vector2 = TOKEN_CARD_ORIGIN[owner_index] + Vector2(float(stack_index) * TOKEN_STACK_PITCH, 0.0)
		for depth: int in range(uids.size()):
			_targets[uids[depth]] = {"pos": base + token_offset(depth), "rot": 0.0, "scale": SCALE_TOKEN_CARD, "z": 30 + depth}
		var badge: Label = _token_count_badge(owner_index, stack_index)
		badge.visible = uids.size() > 1
		badge.text = "x%d" % uids.size()
		badge.position = base + Vector2(CardView.SIZE.x * SCALE_TOKEN_CARD * 0.5 - 20.0, -CardView.SIZE.y * SCALE_TOKEN_CARD * 0.5 - 8.0)
	# Badges of stacks that are gone.
	var index: int = stacks.size()
	while get_node_or_null("TokenCount%d_%d" % [owner_index, index]) != null:
		(get_node("TokenCount%d_%d" % [owner_index, index]) as Label).visible = false
		index += 1


## Where card `depth` of a token stack sits from the stack's place: each one `TOKEN_PEEK` of a card lower than the one under it.
static func token_offset(depth: int) -> Vector2:
	var row: int = mini(depth, STACK_SHOWN - 1)
	return Vector2(3.0 * float(row), CardView.SIZE.y * SCALE_TOKEN_CARD * TOKEN_PEEK * float(row))


## The "x3" on top of a token stack.
func _token_count_badge(owner_index: int, stack_index: int) -> Label:
	var node_name: String = "TokenCount%d_%d" % [owner_index, stack_index]
	var existing: Node = get_node_or_null(node_name)
	if existing is Label:
		return existing as Label
	var badge: Label = Label.new()
	badge.name = node_name
	badge.add_theme_font_size_override("font_size", 18)
	badge.add_theme_color_override("font_color", Color("fff3d6"))
	badge.add_theme_color_override("font_outline_color", Color("1b1020"))
	badge.add_theme_constant_override("outline_size", 7)
	badge.add_theme_stylebox_override("normal", UIStyle.box(Color(0.12, 0.07, 0.16, 0.9), UIStyle.GOLD, 2, 10))
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.custom_minimum_size = Vector2(38, 24)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.z_index = 60
	add_child(badge)
	return badge


func _apply_target(uid: int, target: Dictionary, animated: bool) -> void:
	var view: CardView = view_for(uid)
	if view == null:
		return
	var pos: Vector2 = (target["pos"] as Vector2) - CardView.SIZE * 0.5
	var rot: float = float(target["rot"])
	var card_scale: float = float(target["scale"])
	view.z_index = int(target["z"])
	var previous: Variant = view.get_meta("tween") if view.has_meta("tween") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	if not animated or bool(target.get("instant", false)):
		view.position = pos
		view.rotation_degrees = rot
		view.scale = Vector2.ONE * card_scale
		view.modulate.a = 1.0
		return
	var tween: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var duration: float = 0.32 / speed
	tween.tween_property(view, "position", pos, duration)
	tween.tween_property(view, "rotation_degrees", rot, duration)
	tween.tween_property(view, "scale", Vector2.ONE * card_scale, duration)
	tween.tween_property(view, "modulate:a", 1.0, duration * 0.6)
	view.set_meta("tween", tween)


func center_of(uid: int) -> Vector2:
	var view: CardView = view_for(uid)
	if view == null:
		return CENTER_POINT
	return view.position + CardView.SIZE * 0.5


# ---- Reconcile with the real game state -------------------------------------------------


## Makes the views match the rules state exactly (creates missing views, drops stale ones).
func sync_state(animated: bool = true) -> void:
	_flush_center_instant()
	var alive: Dictionary = {}
	for player: PlayerState in game.players:
		_sync_zone(player.hand, player.index, Zone.HAND, alive)
		_sync_zone(player.field, player.index, Zone.FIELD, alive)
		_sync_zone(player.infrastructure, player.index, Zone.INFRASTRUCTURE, alive)
		_sync_zone(player.traps, player.index, Zone.TRAPS, alive)
		_sync_zone(player.resources, player.index, Zone.RESOURCES, alive)
		_sync_zone(player.tokens, player.index, Zone.TOKENS, alive)
	# Fable pass Nov 10 (Part 3): every card keeps the numbers the rules give it NOW - a hand card under Primm's 3/3, a cost change, an aura
	# that arrived after the card was drawn - so each sync re-applies the instance to every live view (a view was asked once, when it was made).
	for uid: int in alive.keys():
		_refresh_view(uid)
	_enforce_field_look()
	for uid: int in views.keys():
		if not alive.has(uid):
			var view: CardView = views[uid] as CardView
			var was_token: bool = zones.get(uid) == Zone.TOKENS
			views.erase(uid)
			zones.erase(uid)
			order.erase(uid)
			if hover_uid == uid:
				hover_uid = 0
			if was_token and animated and is_inside_tree():
				_vanish_token(view)
			elif animated and is_inside_tree() and _refuse_owner(uid) >= 0:
				_fly_to_pile(view, _refuse_owner(uid))
			else:
				view.queue_free()
	if game.phase != GameState.Phase.COMBAT:
		attacking.clear()
		blockers.clear()
	refresh_all()
	layout(animated)


## Nov 18 day (Part 2.3): every unit and token on the field (and every infrastructure) shows its field look, whatever left it in another.
func _enforce_field_look() -> void:
	for uid: int in views.keys():
		var zone: Variant = zones.get(uid)
		if zone != Zone.FIELD and zone != Zone.INFRASTRUCTURE:
			continue
		var view: CardView = views[uid] as CardView
		if view == null or bool(view.get_meta("hidden", false)):
			continue
		var wanted: CardView.Mode = _mode_for(zone as Zone, int(view.get_meta("owner", 0)))
		if view.mode != wanted:
			view.set_mode(wanted)


## The Refuse Pile a card now lies in (-1 = none).
func _refuse_owner(uid: int) -> int:
	for player: PlayerState in game.players:
		for card: CardInstance in player.refuse_pile:
			if card.uid == uid:
				return player.index
	return -1


## Oct 19 (Refuse Pile rework): a spent spell, a tossed card or a destroyed unit shrinks and slides onto its owner's Refuse Pile beside the deck, then goes.
func _fly_to_pile(view: CardView, owner_index: int) -> void:
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.z_index = 80
	var pile_scale: float = RefusePileWidget.CARD_SCALE
	var tween: Tween = view.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(view, "global_position", grave_anchor[owner_index] - CardView.SIZE * 0.5 * pile_scale, 0.42 / maxf(speed, 0.1))
	tween.tween_property(view, "scale", Vector2.ONE * pile_scale, 0.42 / maxf(speed, 0.1))
	tween.tween_property(view, "rotation_degrees", 0.0, 0.42 / maxf(speed, 0.1))
	tween.chain().tween_property(view, "modulate:a", 0.0, 0.12 / maxf(speed, 0.1))
	tween.chain().tween_callback(view.queue_free)


## A used or destroyed token card lifts, swells a little and fades (Oct 19, tokens as cards).
func _vanish_token(view: CardView) -> void:
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.pivot_offset = CardView.SIZE * 0.5
	var tween: Tween = view.create_tween().set_parallel(true)
	tween.tween_property(view, "modulate:a", 0.0, 0.28 / maxf(speed, 0.1))
	tween.tween_property(view, "scale", view.scale * 1.35, 0.28 / maxf(speed, 0.1))
	tween.tween_property(view, "position:y", view.position.y - 18.0, 0.28 / maxf(speed, 0.1))
	tween.chain().tween_callback(view.queue_free)


func _sync_zone(cards: Array[CardInstance], owner_index: int, zone: Zone, alive: Dictionary) -> void:
	for card: CardInstance in cards:
		alive[card.uid] = true
		card_data[card.uid] = card.data
		if not views.has(card.uid):
			var view: CardView = ensure_view(card.uid, zone, owner_index)
			if view != null:
				view.modulate.a = 1.0
		else:
			if _owner_of_view(card.uid) != owner_index:
				set_controller(card.uid, owner_index)
			if zones.get(card.uid) != zone:
				set_zone(card.uid, zone)


## Nov 18 day (Part 1.1): a stolen card changes sides. The view kept the owner it was made with, so a unit taken by Unconscionable
## Contract stayed in the enemy's row and could not be picked to attack: the view now follows the card's controller (row, card back,
## hover and input all read the "owner" meta).
func set_controller(uid: int, owner_index: int) -> void:
	var view: CardView = view_for(uid)
	if view == null or _owner_of_view(uid) == owner_index:
		return
	view.set_meta("owner", owner_index)
	view.set_meta("opponent_back", owner_index != human)
	view.set_meta("player_sleeve", owner_index == human)
	var zone: Zone = zones.get(uid, Zone.FIELD) as Zone
	var hidden: bool = _is_hidden(owner_index, zone)
	view.set_meta("hidden", hidden)
	_mark_trap(view, zone, hidden)
	view.set_mode(CardView.Mode.BACK if hidden else _mode_for(zone, owner_index))
	order.erase(uid)
	order.append(uid)
	_refresh_view(uid)


## Dissolves every card still on the table (hand, field, infrastructure, traps) away. Used when a
## battle ends, so the result/reward panel never overlaps a frozen board. Fire-and-forget per
## card (matches `_on_died`'s pattern); the caller awaits a fixed settle time.
func clear_board() -> void:
	var uids: Array[int] = order.duplicate()
	for uid: int in uids:
		var view: CardView = views.get(uid) as CardView
		if view == null:
			continue
		views.erase(uid)
		zones.erase(uid)
		order.erase(uid)
		var color: Color = UIStyle.affinity_color(view.data.color) if view.data != null else Color.WHITE
		fx.dissolve(view, color, 0.4)
	hover_uid = 0
	drag_uid = 0
	attacking.clear()
	blockers.clear()
	if not uids.is_empty():
		await _wait(0.55)


func _flush_center_instant() -> void:
	for uid: int in views.keys():
		if zones.get(uid) == Zone.CENTER:
			var card: CardInstance = game.find_card(uid)
			# A card left in the center that is no longer on any live zone is finished.
			if card == null or not (game.players[card.owner].field.has(card) or game.players[card.owner].traps.has(card) or game.players[card.owner].hand.has(card) or game.players[card.owner].infrastructure.has(card)):
				var view: CardView = views[uid] as CardView
				views.erase(uid)
				zones.erase(uid)
				order.erase(uid)
				view.queue_free()


# ---- Event presentation -----------------------------------------------------------------


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds / speed, false).timeout


## Overnight Nov 19 (Part 1.3): how an opponent's spell or sprung trap waits in the middle of the table: 0 = it does not (bots,
## screenshots, tests), 1 = until the player clicks or presses Space, 2 = for Settings.OPPONENT_CARD_SECONDS. Set by the battle screen.
var hold_reads: int = 0
signal read_done
var _reading: bool = false
var _read_catcher: Control = null
var _read_hint: Label = null


## Holds the card in the middle of the table (above the rows, clear of the hand) until it has been read.
func hold_for_reading(uid: int) -> void:
	if hold_reads == 0 or not views.has(uid):
		return
	var view: CardView = view_for(uid)
	if view == null:
		return
	if _read_catcher == null:
		_read_catcher = Control.new()
		_read_catcher.name = "ReadCatcher"
		_read_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
		_read_catcher.position = Vector2.ZERO
		_read_catcher.size = Vector2(1920, 1080)
		_read_catcher.z_index = 900
		_read_catcher.gui_input.connect(_on_read_input)
		add_child(_read_catcher)
		_read_hint = UIKit.label("", &"", 24, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_read_hint.name = "ReadHint"
		_read_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		_read_hint.add_theme_constant_override("outline_size", 8)
		_read_hint.size = Vector2(700, 34)
		_read_hint.z_index = 901
		add_child(_read_hint)
	_read_hint.text = "Click or press %s to continue" % Keybinds.first_key(&"battle_advance") if hold_reads == 1 else ""
	_read_hint.position = Vector2(CENTER_POINT.x - 350.0, CENTER_POINT.y + CardView.SIZE.y * SCALE_CENTER * 0.5 + 6.0)
	_read_catcher.visible = hold_reads == 1
	_read_hint.visible = hold_reads == 1
	view.z_index = 850
	_reading = true
	if hold_reads == 2:
		await get_tree().create_timer(Settings.OPPONENT_CARD_SECONDS, false).timeout
		_reading = false
	else:
		await read_done
	if is_instance_valid(view):
		view.z_index = 0
	_read_catcher.visible = false
	_read_hint.visible = false


func is_holding_read() -> bool:
	return _reading


## Lets a held card go (a click anywhere, Space, Enter or the pad's A).
func release_read() -> void:
	if not _reading:
		return
	_reading = false
	read_done.emit()


func _on_read_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		release_read()


func _unhandled_input(event: InputEvent) -> void:
	if _reading and hold_reads == 1 and (event.is_action_pressed(&"battle_advance") or event.is_action_pressed(&"ui_accept")):
		get_viewport().set_input_as_handled()
		release_read()


func flush_center() -> void:
	if _center_uid == 0:
		return
	var uid: int = _center_uid
	_center_uid = 0
	if zones.get(uid) != Zone.CENTER or not views.has(uid):
		return
	var view: CardView = view_for(uid)
	views.erase(uid)
	zones.erase(uid)
	order.erase(uid)
	fx.dissolve(view, UIStyle.affinity_color(view.data.color) if view.data != null else Color.WHITE, 0.55)
	await _wait(0.2)


func present(event: GameEvent) -> void:
	register_uid(event.card)
	if event.other > 0:
		register_uid(event.other)
	# Bug fix (Part A): TRAP_SET must NOT flush the center - it always follows the CARD_CAST for
	# the very same card and only re-homes that same view into the trap row (see _on_trap_set,
	# which already clears _center_uid itself once it does). Flushing here used to dissolve the
	# trap's view out of existence before _on_trap_set could move it, so a set trap never actually
	# appeared in the trap row at all - it just vanished after the play animation.
	var flush_types: Array[GameEvent.Type] = [
		GameEvent.Type.CARD_PLAYED, GameEvent.Type.INFRASTRUCTURE_PLAYED, GameEvent.Type.TURN_STARTED,
		GameEvent.Type.ATTACKERS_DECLARED, GameEvent.Type.PHASE_CHANGED,
	]
	if flush_types.has(event.type):
		await flush_center()
	match event.type:
		GameEvent.Type.CARD_DRAWN:
			await _on_drawn(event)
		GameEvent.Type.MULLIGAN_TAKEN:
			_on_mulligan(event)
		GameEvent.Type.INFRASTRUCTURE_PLAYED:
			await _on_infrastructure_played(event)
		GameEvent.Type.ENERGY_SPENT:
			_refresh_view(event.card)
			_energy_ticks(event.amount)
			layout()
		GameEvent.Type.ENERGY_ADDED:
			_sfx(&"energy_gain")
		GameEvent.Type.CONTROL_CHANGED:
			if views.has(event.card):
				set_controller(event.card, event.player)
				_shimmer(event.card, Color("b58cff"))
				layout()
				await _wait(0.35)
		GameEvent.Type.UNIT_ATTACHED:
			_sfx(&"tool_attach")
			_pulse(event.other)
		GameEvent.Type.CARD_SHREDDED:
			_sfx(&"card_shred")
		GameEvent.Type.COIN_FLIPPED:
			_sfx(&"coin_flip")
			# Dec 17 (Part A): the side that came up, in words, over the card that flipped (it was a sound only)
			if view_for(event.card) != null:
				_pulse(event.card)
				fx.floating_text(center_of(event.card) + Vector2(0, -40), coin_words(event.amount), coin_color(event.amount), 44)
				await _wait(0.45)
		GameEvent.Type.CARD_PLAYED:
			await _on_cast(event)
		GameEvent.Type.PERMANENT_ENTERED:
			await _on_entered(event)
		GameEvent.Type.TRAP_SET:
			await _on_trap_set(event)
		GameEvent.Type.TRAP_TRIGGERED:
			await _on_trap_triggered(event)
		GameEvent.Type.TOKEN_CREATED:
			await _on_token(event)
		GameEvent.Type.ATTACKERS_DECLARED:
			attacking[event.card] = true
			_sfx(&"attack_declare")
			layout()
			await _wait(0.16)
		GameEvent.Type.BLOCKER_ASSIGNED:
			blockers[event.card] = event.other
			_sfx(&"block")
			layout()
			await _wait(0.3)
		GameEvent.Type.DAMAGE_DEALT:
			await _on_damage(event)
		GameEvent.Type.HP_CHANGED:
			_on_hp(event)
		GameEvent.Type.UNIT_DIED:
			await _on_died(event)
		GameEvent.Type.CARD_SENT_BACK:
			await _on_returned(event)
		GameEvent.Type.CARD_TOSSED:
			await _on_discarded(event)
		GameEvent.Type.EFFECT_TRIGGERED, GameEvent.Type.ABILITY_ACTIVATED:
			_pulse(event.card)
			await _wait(0.16)
		GameEvent.Type.STATS_CHANGED:
			_refresh_view(event.card)
			# Dec 4 (Part C7): an event with no numbers is only a redraw (a rule switched on or off, a lingering change that ended):
			# no "+0/+0" over the unit, no sound, no pause. A stat pop-up is shown only when a stat actually changed.
			if event.amount == 0 and event.value == 0:
				return
			if event.amount > 0 or event.value > 0:
				_sfx(&"buff")
				fx.burst(center_of(event.card), Color("9be49f"), 10, 120.0)
				_pop(event.card, Color("9be49f"))
				_shimmer(event.card, Color("9be49f"))
			else:
				_sfx(&"debuff")
			var buffed: CardView = view_for(event.card)
			var buff_color: Color = UIStyle.affinity_color(buffed.data.color).lightened(0.35) if buffed != null and buffed.data != null and (event.amount > 0 or event.value > 0) else (Color("9be49f") if event.amount > 0 or event.value > 0 else Color("c9a0ff"))
			fx.floating_text(center_of(event.card), "%+d/%+d" % [event.amount, event.value], buff_color, 36)
			await _wait(0.25)
		GameEvent.Type.KEYWORD_GRANTED:
			_refresh_view(event.card)
			_sfx(&"keyword_gain")
			fx.floating_text(center_of(event.card), KeywordInfo.grant_readout(event), UIStyle.GOLD, 34)
			await _wait(0.25)
		GameEvent.Type.DAMAGE_HEALED:
			_refresh_view(event.card)
			_sfx(&"heal")
			fx.floating_text(center_of(event.card), "+%d" % event.amount, Color("7be08a"), 40)
			await _wait(0.25)
		GameEvent.Type.RESOURCE_CREATED:
			_on_resource(event, true)
		GameEvent.Type.RESOURCE_USED:
			_on_resource(event, false)
		GameEvent.Type.DAMAGE_CLEARED:
			_refresh_view(event.card)
		GameEvent.Type.PHASE_CHANGED:
			if event.value != int(GameState.Phase.COMBAT):
				attacking.clear()
				blockers.clear()
				layout()
		GameEvent.Type.TURN_STARTED:
			attacking.clear()
			blockers.clear()
			layout()
			# Oct 19: the Red Tape badge counts turns left from the active player, so every unit re-reads its badge.
			for each_player: PlayerState in game.players:
				for unit: CardInstance in each_player.field:
					if not unit.lingering.is_empty():
						_refresh_view(unit.uid)
			# Overnight Oct 17, Part 8: a ribbon marks every turn change.
			if event.player == 0:
				fx.turn_banner("YOUR TURN", UIStyle.GOLD, 0.62 / speed, "Turn %d" % BattleHud.round_of(event.value))  # Import Nov 8 (C4c F11): the event's turn, as the HUD label (game.turn runs ahead of the playback)
			else:
				fx.turn_banner("ENEMY TURN", Color("ff8a7a"), 0.62 / speed, "Turn %d" % BattleHud.round_of(event.value))
		_:
			pass


## Overnight Nov 9, Part 2: a buffed unit glows in `color` and pops (a quick grow and settle).
## Fable Nov 12 (Part 3): a buff shimmer - one band of light crosses the card when its numbers go up (ui/shaders/card_shimmer.gdshader),
## 0.4 s, hurried with the battle speed, not under Reduce motion.
## Dec 17 (Part A): what a flipped coin reads on the board ("HEADS!" gold, "TAILS!" a cold blue).
static func coin_words(side: int) -> String:
	return "HEADS!" if side == 1 else "TAILS!"


static func coin_color(side: int) -> Color:
	return UIStyle.GOLD if side == 1 else Color("a9c4e8")


func _shimmer(uid: int, color: Color) -> void:
	var view: CardView = view_for(uid)
	if view == null or zones.get(uid) != Zone.FIELD or Settings.reduce_motion:
		return
	var sweep: ColorRect = ColorRect.new()
	sweep.name = "BuffShimmer"
	sweep.position = Vector2(4, 4)
	sweep.size = CardView.SIZE - Vector2(8, 8)
	sweep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load("res://ui/shaders/card_shimmer.gdshader") as Shader
	material.set_shader_parameter("tint", color)
	sweep.material = material
	view.add_child(sweep)
	var tween: Tween = sweep.create_tween()
	tween.tween_method(func(value: float) -> void: material.set_shader_parameter("progress", value), 0.0, 1.0, 0.4 / maxf(speed, 0.1))
	tween.tween_callback(sweep.queue_free)


func _pop(uid: int, color: Color) -> void:
	var view: CardView = view_for(uid)
	if view == null or zones.get(uid) != Zone.FIELD:
		return
	fx.flash_ring(center_of(uid), color, 64.0)
	var rest: Vector2 = view.scale
	view.pivot_offset = CardView.SIZE * 0.5
	var tween: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(view, "scale", rest * (1.0 + 0.12 * Settings.motion_scale()), 0.07 / speed)
	tween.tween_property(view, "scale", rest, 0.14 / speed)


func _pulse(uid: int) -> void:
	var view: CardView = view_for(uid)
	if view == null:
		return
	var color: Color = UIStyle.affinity_color(view.data.color) if view.data != null else Color.WHITE
	fx.flash_ring(center_of(uid), color, 70.0)
	_refresh_view(uid)


func _on_drawn(event: GameEvent) -> void:
	var view: CardView = ensure_view(event.card, Zone.HAND, event.player)
	if view == null:
		return
	var opening: bool = event.detail == "opening"
	_sfx(&"card_draw", -6.0 if opening else (-2.0 if event.player == human else -5.0))
	layout()
	await _wait(0.1 if opening else 0.3)


func _on_mulligan(event: GameEvent) -> void:
	for uid: int in _cards_in(event.player, Zone.HAND):
		var view: CardView = view_for(uid)
		views.erase(uid)
		zones.erase(uid)
		order.erase(uid)
		view.queue_free()
	_sfx(&"card_shuffle")


## Sound pass, Part B: a battle sound on this board's beat; its layer delays shrink with the board's speed so it stays on the animation.
func _sfx(sound: StringName, volume_db: float = 0.0) -> void:
	Audio.play(sound, {"volume": volume_db, "speed": speed})


var _preview_signature: String = ""
var _energy_burst: int = 0
var _energy_burst_at: int = -1000


## One glassy tick per energy point paid, a little apart and rising, so a 4-cost card reads as four ticks (several infrastructure tapped for one card
## arrive as separate events within a frame; they join one run).
func _energy_ticks(points: int) -> void:
	var now: int = Time.get_ticks_msec()
	if now - _energy_burst_at > 300:
		_energy_burst = 0
	_energy_burst_at = now
	for i: int in range(clampi(points, 1, 8)):
		var step: int = mini(_energy_burst, 8)
		_energy_burst += 1
		var delay: float = 0.07 * float(step) / maxf(speed, 0.1)
		var pitch: float = 1.0 + 0.045 * float(step)
		if delay <= 0.0:
			Audio.play(&"energy_tick", {"pitch_scale": pitch})
		else:
			get_tree().create_timer(delay).timeout.connect(func() -> void: Audio.play(&"energy_tick", {"pitch_scale": pitch}))


func _reveal(uid: int) -> void:
	var view: CardView = view_for(uid)
	if view == null:
		return
	if bool(view.get_meta("hidden", false)):
		view.set_meta("hidden", false)
		view.set_mode(CardView.Mode.FULL)
		_refresh_view(uid)


func _on_infrastructure_played(event: GameEvent) -> void:
	if not views.has(event.card):
		ensure_view(event.card, Zone.HAND, event.player, Vector2(CENTER_X, ENEMY_HAND_Y), SCALE_ENEMY_HAND)
	_reveal(event.card)
	set_zone(event.card, Zone.INFRASTRUCTURE)
	_sfx(&"land_play")
	layout()
	await _wait(0.35)


func _on_cast(event: GameEvent) -> void:
	if not views.has(event.card):
		ensure_view(event.card, Zone.HAND, event.player, Vector2(CENTER_X, ENEMY_HAND_Y), SCALE_ENEMY_HAND)
	var data: CardData = card_data.get(event.card) as CardData
	# Bug fix (Part A): setting a trap is still a CARD_CAST event before the TRAP_SET event that
	# actually moves it into the (hidden) trap row. An opponent's trap must never hit the
	# face-up center reveal in between - it goes straight from a hidden hand card to a hidden
	# trap slot. The player's own traps are unaffected: playing them is meant to be visible to
	# the player who is setting them.
	if data != null and data.type == CardEnums.CardType.TRAP and event.player != human:
		layout()
		_sfx(&"card_play_cheap", -2.0)
		await _wait(0.2)
		return
	_reveal(event.card)
	var view: CardView = view_for(event.card)
	if view == null:
		return
	if _lift(view):
		await _wait(0.08)
	zones[event.card] = Zone.CENTER
	view.set_mode(CardView.Mode.FULL)
	_center_uid = event.card
	_sfx(BattleSounds.play(view.data))
	layout()
	_arc_to_target(event.card)
	_thump_on_arrival(event.card)
	await _wait(0.55)
	if event.player != human and data != null and data.type == CardEnums.CardType.SPELL:
		await hold_for_reading(event.card)


func _on_entered(event: GameEvent) -> void:
	if not views.has(event.card):
		ensure_view(event.card, Zone.FIELD, event.player, CENTER_POINT, SCALE_CENTER)
	if _center_uid == event.card:
		_center_uid = 0
	_reveal(event.card)
	set_zone(event.card, Zone.FIELD)
	layout()
	var view: CardView = view_for(event.card)
	if view != null:
		await _wait(0.24)
		_land(view, SCALE_BF)
		fx.flash_ring(center_of(event.card), UIStyle.affinity_color(view.data.color), 60.0)
		if view.data != null and view.data.rarity == CardEnums.Rarity.LEGENDARY:
			await _legendary_flourish(event.card, view)
	await _wait(0.16)


## Overnight Oct 17 (Phase 2 cycle 8, combat feel): a played card flies to the middle on a curve - bowed out to the side it came from, a
## small turn on the way and a slight overshoot in size as it arrives - instead of a straight slide. Same length as the slide (pacing unchanged).
func _arc_to_target(uid: int) -> void:
	var view: CardView = view_for(uid)
	if view == null or not _targets.has(uid):
		return
	var target: Dictionary = _targets[uid] as Dictionary
	var start: Vector2 = view.position
	var end: Vector2 = (target["pos"] as Vector2) - CardView.SIZE * 0.5
	var distance: float = start.distance_to(end)
	if distance < 40.0:
		return
	var previous: Variant = view.get_meta("tween") if view.has_meta("tween") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	var direction: Vector2 = (end - start) / distance
	var side: Vector2 = Vector2(-direction.y, direction.x)
	# bow outward: away from the middle of the screen on the side the card started
	if side.x * (start.x - end.x) < 0.0:
		side = -side
	var control: Vector2 = (start + end) * 0.5 + side * clampf(distance * 0.28, 40.0, 150.0)
	var duration: float = 0.36 / speed
	var end_scale: float = float(target["scale"])
	var end_rot: float = float(target["rot"])
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_method(func(t: float) -> void:
		if is_instance_valid(view):
			var u: float = 1.0 - t
			view.position = start * u * u + control * 2.0 * u * t + end * t * t, 0.0, 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var turn: float = 7.0 if side.x > 0.0 else -7.0
	var turn_tween: Tween = create_tween()
	turn_tween.tween_property(view, "rotation_degrees", end_rot + turn, duration * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	turn_tween.tween_property(view, "rotation_degrees", end_rot, duration * 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var size_tween: Tween = create_tween()
	size_tween.tween_property(view, "scale", Vector2.ONE * end_scale * 1.06, duration * 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	size_tween.tween_property(view, "scale", Vector2.ONE * end_scale, duration * 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	view.modulate.a = 1.0
	view.set_meta("tween", tween)


## Overnight Oct 28-29 (battle feel, Part 4): a played card lands in the middle with a soft thump and a puff of dust as its arc ends (the
## arc itself is 0.36 s; nothing waits on this).
func _thump_on_arrival(uid: int) -> void:
	get_tree().create_timer(0.34 / speed, false).timeout.connect(func() -> void:
		var view: CardView = view_for(uid)
		if view == null or zones.get(uid) != Zone.CENTER:
			return
		var foot: Vector2 = view.position + Vector2(CardView.SIZE.x * 0.5, CardView.SIZE.y) * view.scale.y
		fx.burst(foot, Color("d8c8a8"), 8, 90.0)
		_sfx(&"land_play", -9.0))


## Overnight Oct 28-29 (battle feel, Part 4): a Legendary unit makes an entrance - a gold double ring, a shower of sparks, its Path colour
## behind it, a light shake and the pack-reveal chime. Adds 0.15 s (at 1x) to its arrival.
func _legendary_flourish(uid: int, view: CardView) -> void:
	var at: Vector2 = center_of(uid)
	var path_color: Color = UIStyle.affinity_color(view.data.color)
	fx.flash_ring(at, UIStyle.GOLD, 120.0)
	fx.burst(at, UIStyle.GOLD, 26, 300.0)
	fx.floating_text(at + Vector2(0, -140), "LEGENDARY", UIStyle.GOLD, 34)
	fx.shake(4.0, 0.18)
	_sfx(&"pack_reveal_legend", -8.0)
	if not Settings.reduce_flashing:
		var glow: Tween = create_tween()
		glow.tween_property(view, "modulate", Color(1.45, 1.3, 0.95), 0.06 / speed)
		glow.tween_property(view, "modulate", Color.WHITE, 0.25 / speed)
	await _wait(0.09)
	fx.flash_ring(at, path_color, 190.0)
	await _wait(0.06)


## Battle feel, Part C: a card about to fly to the middle lifts off first (hand cards only; an enemy card is already up top).
func _lift(view: CardView) -> bool:
	if zones.get(view.instance_uid) != Zone.HAND or int(view.get_meta("owner", 0)) != human:
		return false
	var previous: Variant = view.get_meta("tween") if view.has_meta("tween") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	var tween: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(view, "position:y", view.position.y - 46.0, 0.07 / speed)
	tween.tween_property(view, "scale", view.scale * 1.08, 0.07 / speed)
	tween.tween_property(view, "rotation_degrees", 0.0, 0.07 / speed)
	return true


## Battle feel, Part C: a unit lands on the field: a quick squash and settle, a puff of dust and a thud.
func _land(view: CardView, rest_scale: float) -> void:
	if not is_instance_valid(view):
		return
	var previous: Variant = view.get_meta("tween") if view.has_meta("tween") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	var tween: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(view, "scale", Vector2(rest_scale * 1.1, rest_scale * 0.94), 0.05 / speed)
	tween.tween_property(view, "scale", Vector2.ONE * rest_scale, 0.12 / speed)
	view.set_meta("tween", tween)
	_sfx(BattleSounds.summon(view.data))
	var foot: Vector2 = view.position + Vector2(CardView.SIZE.x * 0.5, CardView.SIZE.y) * rest_scale
	fx.burst(foot, Color("d8c8a8"), 10, 110.0)


## Battle feel, Part C: a resource coin is gained (a gold pop and coins) or spent (a ring and a click) at its tray socket.
func _on_resource(event: GameEvent, gained: bool) -> void:
	var kinds: Array[ResourceKind.Kind] = ResourceKind.all()
	var slot: int = kinds.find(event.value as ResourceKind.Kind)
	var owner_index: int = clampi(event.player, 0, 1)
	# A token kind (a Contract) has no tray socket: its effects play at the token card stacks.
	var spot: Vector2 = _socket_center(owner_index, maxi(slot, 0)) if slot >= 0 and ResourceKind.is_resource(event.value as ResourceKind.Kind) else TOKEN_CARD_ORIGIN[owner_index]
	var color: Color = ResourceKind.COLORS[event.value] as Color if ResourceKind.COLORS.has(event.value) else UIStyle.GOLD
	# Overnight Oct 28-29 (battle feel, Part 4): a made resource flies from the card that made it to its counter and pops there; a spent
	# one flies off its counter toward the middle of the board. Neither is waited on.
	if gained:
		_sfx(BattleSounds.resource(event.value, true))
		var amount: int = maxi(event.amount, 1)
		var pop: Callable = func() -> void:
			fx.burst(spot, color, 10, 140.0)
			fx.floating_text(spot + Vector2(0, -30), "+%d" % amount, color.lightened(0.3), 28)
		if event.other > 0 and views.has(event.other) and center_of(event.other).distance_to(spot) > 60.0:
			fx.fly_mote(center_of(event.other), spot, color, pop)
		else:
			pop.call()
	else:
		_sfx(BattleSounds.resource(event.value, false))
		fx.flash_ring(spot, color, 44.0)
		fx.fly_mote(spot, spot.lerp(CENTER_POINT, 0.45), color, Callable(), 0.24)


func _on_trap_set(event: GameEvent) -> void:
	if _center_uid == event.card:
		_center_uid = 0
	set_zone(event.card, Zone.TRAPS)
	_sfx(&"trap_set")
	layout()
	await _wait(0.3)


func _on_trap_triggered(event: GameEvent) -> void:
	_reveal(event.card)
	var view: CardView = view_for(event.card)
	if view == null:
		return
	zones[event.card] = Zone.CENTER
	view.set_meta("face_down_trap", false)
	view.set_meta("trap_peek", false)
	view.set_mode(CardView.Mode.FULL)
	_center_uid = event.card
	# Battle feel, Part C: the trap flips up dramatically: it swings up edge-on from its slot and turns face-up in the middle.
	view.pivot_offset = CardView.SIZE * 0.5
	view.rotation_degrees = -28.0
	view.scale = Vector2(0.04, SCALE_TRAP)
	_sfx(&"trap_spring")
	layout()
	fx.flash_ring(CENTER_POINT, UIStyle.GOLD, 160.0)
	await _wait(0.12)
	fx.flash_ring(CENTER_POINT, Color("ff9c4a"), 230.0)
	fx.floating_text(CENTER_POINT + Vector2(0, -230), "TRAP!", UIStyle.GOLD, 64)
	fx.shake(6.0, 0.22)
	await _wait(0.68)
	if event.player != human:
		await hold_for_reading(event.card)


func _on_token(event: GameEvent) -> void:
	var view: CardView = ensure_view(event.card, Zone.FIELD, event.player, CENTER_POINT, 0.3)
	if view == null:
		return
	set_zone(event.card, Zone.FIELD)
	_sfx(&"token_create")
	layout()
	fx.burst(center_of(event.card), UIStyle.affinity_color(view.data.color), 14, 160.0)
	await _wait(0.3)


## Overnight Oct 28-29: the hit-stop on impact, 40 ms for a 1 to 80 ms for a 5 or more (real time; the battle speed does not shorten it).
static func hit_stop_seconds(amount: int) -> float:
	return clampf(0.03 + 0.01 * float(maxi(amount, 1)), 0.04, 0.08)


## The damage number: mostly red (it must read as a blow), a third the attacker's Path colour.
static func damage_number_color(path_color: Color) -> Color:
	return Color("ff6a5a").lerp(path_color, 0.33).lightened(0.08)


static func damage_text_size(amount: int) -> int:
	return 40 + mini(maxi(amount, 1), 8) * 4


func _on_damage(event: GameEvent) -> void:
	_last_damage_seq = event.sequence
	var attacker_view: CardView = view_for(event.card)
	var target_center: Vector2 = Vector2.ZERO
	var on_player: bool = event.other < 0
	if on_player:
		target_center = portrait_anchor[Targets.player_index(event.other)]
	else:
		target_center = center_of(event.other)
	# The attacking unit lunges at its target before the hit lands.
	if attacker_view != null and attacking.has(event.card) and zones.get(event.card) == Zone.FIELD:
		var origin: Vector2 = attacker_view.position
		var lunge: Vector2 = (target_center - center_of(event.card)).limit_length(120.0) * Settings.motion_scale()
		# Overnight Oct 17 (Phase 2 cycle 19, combat feel): a short wind-up (pull back, lean away), the strike leaning into the target, then
		# a settle - the same length as the old in-and-out.
		var base_rot: float = attacker_view.rotation_degrees
		var lean: float = clampf(lunge.x * 0.07, -9.0, 9.0)
		var wind: Vector2 = -lunge.normalized() * 16.0
		var tween: Tween = create_tween().set_trans(Tween.TRANS_QUAD)
		tween.tween_property(attacker_view, "position", origin + wind, 0.06 / speed).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(attacker_view, "rotation_degrees", base_rot - lean * 0.5, 0.06 / speed)
		tween.tween_callback(func() -> void: _sfx(&"attack_lunge"))
		tween.tween_property(attacker_view, "position", origin + lunge, 0.08 / speed).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(attacker_view, "rotation_degrees", base_rot + lean, 0.08 / speed)
		tween.tween_property(attacker_view, "position", origin, 0.12 / speed).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(attacker_view, "rotation_degrees", base_rot, 0.12 / speed).set_trans(Tween.TRANS_BACK)
		await tween.finished
	elif attacker_view != null and zones.get(event.card) == Zone.CENTER:
		fx.flash_ring(target_center, UIStyle.affinity_color(attacker_view.data.color), 90.0)
	# A blow that does nothing (all of it prevented) clanks like a block.
	_sfx(BattleSounds.hit(event.amount, on_player) if event.amount > 0 else &"block")
	if event.amount > 0:
		# the number grows with the blow: 1 -> 44 px, 3 -> 52, 5 -> 60, 8 or more -> 72
		# Overnight Oct 28-29: the number is the blow's red with a share of the attacker's Path colour; the sparks are the Path's.
		var source_color: Color = UIStyle.affinity_color(attacker_view.data.color) if attacker_view != null and attacker_view.data != null else Color("ff8a5a")
		fx.floating_text(target_center, "-%d" % event.amount, damage_number_color(source_color), damage_text_size(event.amount))
		fx.burst(target_center, Color("ff8a5a").lerp(source_color, 0.5), 12 + event.amount * 3, 240.0)
	else:
		# Overnight Oct 17, Part 8: a blow that does nothing says so.
		fx.floating_text(target_center, "BLOCKED", Color("a9c4e8"), 34)
	# Overnight Oct 17, Part 8: shake scaled to the damage (every hit on the hero, bigger blows on units), a hit pause on impact,
	# the struck card recoils, and the blow that ends the duel plays in slow motion.
	# Overnight Oct 28-29: a light shake (big blows and every blow on a hero), capped at 12 px; reduced-shake turns it off (BattleFX.shake).
	if event.amount >= 3 or (on_player and event.amount >= 1):
		fx.shake(minf(3.0 + float(event.amount) * 1.4, 12.0), 0.22)
	var attacker_at: Vector2 = center_of(event.card) if attacker_view != null else target_center + Vector2(0, -200)
	var final_blow: bool = on_player and event.amount > 0 and event.value <= 0  # value = the hero's HP after the blow
	if final_blow:
		fx.flash_ring(target_center, Color("ffd27a"), 260.0)
		fx.slow_motion(0.6 / maxf(1.0, speed * 0.5))
	elif event.amount > 0:
		fx.hit_pause(hit_stop_seconds(event.amount) / maxf(1.0, speed * 0.5))
	if not on_player:
		var target_view: CardView = view_for(event.other)
		if target_view != null and event.amount > 0:
			fx.recoil(target_view, attacker_at, minf(10.0 + float(event.amount) * 3.0, 26.0))
		if target_view != null:
			if not Settings.reduce_flashing:
				var flash: Tween = create_tween()
				flash.tween_property(target_view, "modulate", Color(1.6, 0.6, 0.6), 0.06)
				flash.tween_property(target_view, "modulate", Color.WHITE, 0.2)
		_refresh_view(event.other)
	await _wait(0.28)


func _on_hp(event: GameEvent) -> void:
	if event.amount > 0:
		_sfx(&"heal")
		# Fix pass Nov 7 (item 14, C5 F5): a heal says what it is ("+2 HP (Nourish)") and the healing unit pulses.
		var text: String = "+%d HP" % event.amount + ((" (%s)" % event.detail) if event.detail != "" and event.detail != "shield" else "")
		fx.floating_text(portrait_anchor[event.player], text, Color("7be08a"), 48)
		if event.card > 0:
			_pulse(event.card)
		fx.burst(portrait_anchor[event.player], Color("7be08a"), 14, 200.0)
		fx.flash_ring(portrait_anchor[event.player], Color("7be08a"), 120.0)  # Overnight Nov 9, Part 2: a green glow on the healed portrait
	elif event.sequence != _last_damage_seq + 1 and event.amount < 0:
		# Fresh eyes round 2 (Oct 31): the number rises from above the plate, not over its name ("-3" sat on "YOU", `c3_14_boss__06_boss_d`).
		fx.floating_text(portrait_anchor[event.player] + Vector2(70.0, -95.0 if event.player == 0 else 95.0), "%d" % event.amount, Color("ff6a5a"), 48)
		_sfx(&"hit_player", -3.0)


func _on_died(event: GameEvent) -> void:
	var view: CardView = view_for(event.card)
	if view == null:
		return
	views.erase(event.card)
	zones.erase(event.card)
	order.erase(event.card)
	# Dec 27 (Part B): a unit that dies in combat and is Reinstated at once comes back out of the fight (it was drawn in its
	# attack or block place until the combat ended)
	attacking.erase(event.card)
	blockers.erase(event.card)
	_sfx(BattleSounds.death(view.data))
	var color: Color = UIStyle.affinity_color(view.data.color) if view.data != null else Color.WHITE
	var pile_owner: int = int(view.get_meta("owner", 0))
	var dead: CardInstance = game.find_card(event.card)
	if dead != null:
		pile_owner = dead.real_owner
	var to_pile: bool = view.data != null and not view.data.is_token
	var crack: Tween = create_tween()
	view.pivot_offset = CardView.SIZE * 0.5
	crack.tween_property(view, "rotation_degrees", view.rotation_degrees + 5.0, 0.04 / speed)
	crack.parallel().tween_property(view, "modulate", Color(1.7, 0.55, 0.5, view.modulate.a), 0.04 / speed)
	crack.tween_property(view, "rotation_degrees", view.rotation_degrees - 5.0, 0.05 / speed)
	crack.tween_property(view, "rotation_degrees", view.rotation_degrees, 0.04 / speed)
	await crack.finished
	fx.burst(center_of(event.card), color.lightened(0.2), 20, 230.0)  # Overnight Nov 9, Part 2: the death burst in the Path colour
	fx.dissolve(view, color, 0.55 / speed)
	if to_pile:
		var slide: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		var pile_scale: float = RefusePileWidget.CARD_SCALE
		slide.tween_property(view, "global_position", grave_anchor[pile_owner] - CardView.SIZE * 0.5 * pile_scale, 0.45 / speed)
		slide.tween_property(view, "scale", Vector2.ONE * pile_scale, 0.45 / speed)
		slide.tween_property(view, "rotation_degrees", 0.0, 0.45 / speed)
		_sfx(&"card_discard", -7.0)
	layout()
	await _wait(0.4)


func _on_returned(event: GameEvent) -> void:
	if not views.has(event.card):
		ensure_view(event.card, Zone.FIELD, event.player)
	set_zone(event.card, Zone.HAND)
	_sfx(&"card_return")
	layout()
	await _wait(0.3)


func _on_discarded(event: GameEvent) -> void:
	var view: CardView = view_for(event.card)
	if view == null:
		return
	_reveal(event.card)
	views.erase(event.card)
	zones.erase(event.card)
	order.erase(event.card)
	_sfx(&"card_discard")
	var owner_index: int = _refuse_owner(event.card)
	if owner_index >= 0:
		_fly_to_pile(view, owner_index)
	else:
		fx.dissolve(view, UIStyle.affinity_color(view.data.color) if view.data != null else Color.WHITE, 0.45)
	layout()
	await _wait(0.25)


# ---- Highlights -------------------------------------------------------------------------


## `glows` maps card uid -> CardView.Glow. Cards not listed lose their glow.
func set_glows(glows: Dictionary) -> void:
	for uid: int in views.keys():
		var view: CardView = views[uid] as CardView
		view.set_glow(int(glows.get(uid, CardView.Glow.NONE)) as CardView.Glow)


## Battle feel, Part A: cards in `dims` (uid -> true) are shown slightly darker (unplayable hand cards, cards that are not a
## legal target). Only the colour changes; the alpha the layout tweens is kept.
const DIM_COLOR: Color = Color(0.55, 0.53, 0.6)


func set_dims(dims: Dictionary) -> void:
	for uid: int in views.keys():
		var view: CardView = views[uid] as CardView
		var wanted: Color = DIM_COLOR if dims.has(uid) else Color.WHITE
		view.modulate = Color(wanted.r, wanted.g, wanted.b, view.modulate.a)
		view.set_meta("dimmed", dims.has(uid))


## Battle feel, Part A: the combat preview from CombatPreview.predict - a badge on every unit that would take damage (a skull when
## it would die) and, by each player's plate, how much damage reaches that player. `note` is the line under the player number
## ("if unblocked" while attackers are chosen). An empty or invalid preview clears everything.
func show_combat_preview(preview: Dictionary, note: String = "") -> void:
	var units: Dictionary = preview.get("units", {}) as Dictionary
	var valid: bool = bool(preview.get("valid", false))
	for uid: int in views.keys():
		var view: CardView = views[uid] as CardView
		var badge: Control = view.get_node_or_null("PreviewBadge") as Control
		var entry: Dictionary = units.get(uid, {}) as Dictionary
		if not valid or entry.is_empty() or zones.get(uid) != Zone.FIELD:
			if badge != null:
				badge.queue_free()
			continue
		if badge != null:
			badge.free()
		view.add_child(_preview_badge(int(entry["damage"]), bool(entry["dies"]), entry))
	var players: Array = preview.get("players", [0, 0]) as Array
	# Sound pass, Part B: a soft paper tick when a new preview appears, a low knock and a heartbeat when it shows a lethal blow.
	var signature: String = ""
	var any_lethal: bool = false
	if valid:
		for uid: Variant in units.keys():
			signature += "%s:%s;" % [uid, str(units[uid])]
		signature += str(players)
		for index: int in range(2):
			any_lethal = any_lethal or (int(players[index]) > 0 and int(players[index]) >= game.players[index].hp)
	if signature != _preview_signature:
		_preview_signature = signature
		if not signature.is_empty():
			_sfx(&"preview_lethal" if any_lethal else &"preview_tick")
	for index: int in range(2):
		var plate: Label = _player_preview_label(index)
		var amount: int = int(players[index]) if valid else 0
		plate.visible = amount > 0
		if amount > 0:
			var lethal: bool = amount >= game.players[index].hp
			plate.text = "-%d HP%s%s" % [amount, " " + note if not note.is_empty() else "", "  LETHAL!" if lethal else ""]
			plate.add_theme_font_size_override("font_size", 28 if plate.text.length() < 18 else 19)
			plate.add_theme_color_override("font_color", Color("ff4a3a") if lethal else Color("ff8a6a"))
		# Overnight Oct 30-31, Part 4: a heal aimed at a player shows what it gives back.
		var heal: int = int((preview.get("heals", [0, 0]) as Array)[index]) if valid else 0
		if amount <= 0 and heal > 0:
			plate.visible = true
			plate.text = "+%d HP (%d)" % [heal, game.players[index].hp + heal]
			plate.add_theme_font_size_override("font_size", 28)
			plate.add_theme_color_override("font_color", Color("7ee08a"))


func clear_combat_preview() -> void:
	show_combat_preview({})


## Overnight Oct 30-31, Part 4: `entry` (CombatPreview.unit_change) adds the HP left under a hit and the new stats of a buff or debuff
## ("+2/+1 -> 4/3"): a hit stays red / amber, a buff is green, a debuff violet.
func _preview_badge(damage: int, dies: bool, entry: Dictionary = {}) -> Control:
	var badge: PanelContainer = PanelContainer.new()
	badge.name = "PreviewBadge"
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stats_only: bool = damage <= 0 and not dies and entry.has("attack")
	var gain: bool = stats_only and int(entry["attack"]) + int(entry["defense"]) >= int(entry["attack_before"]) + int(entry["defense_before"])
	var edge: Color = Color("ff5a4a") if dies else Color("f1b04a")
	if stats_only:
		edge = Color("6ee07a") if gain else Color("b07aff")
	badge.add_theme_stylebox_override("panel", UIStyle.box(Color(0.12, 0.02, 0.03, 0.92) if not stats_only else Color(0.03, 0.08, 0.05, 0.92), edge, 4, 22))
	badge.z_index = 30
	var row: HBoxContainer = UIKit.hbox(6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	badge.add_child(row)
	if dies:
		var skull: TextureRect = CardIcons.glyph(load(CardIcons.BASE + "lorc/skull-crossed-bones.svg") as Texture2D, Color("ffd9cf"), Vector2(54, 54))
		skull.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(skull)
	var text: String = "-%d" % damage
	var detail: String = ""
	if not dies and entry.has("hp_left"):
		var full: String = CombatPreview.badge_text(entry)
		text = full.get_slice("  ", 0) if damage > 0 else full
		if damage > 0:
			text = "-%d" % damage
			detail = "%d left" % int(entry["hp_left"])
		if full.contains("->") and damage > 0:
			detail += "  " + full.get_slice("  ", 1)
	var label: Label = UIKit.label(text, &"", 52 if not stats_only else 34, Color("ffd9cf") if dies else (Color("ffcf7a") if not stats_only else edge.lightened(0.4)), HORIZONTAL_ALIGNMENT_CENTER)
	label.add_theme_font_override("font", UIStyle.font_title())
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	if detail != "":
		var small: Label = UIKit.label(detail, &"", 24, Color("ffe9c9"), HORIZONTAL_ALIGNMENT_CENTER)
		small.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(small)
	badge.reset_size()
	badge.custom_minimum_size = Vector2(150, 72) if dies else Vector2(110 if detail == "" and not stats_only else 200, 72)
	badge.size = badge.custom_minimum_size
	badge.position = Vector2((CardView.SIZE.x - badge.size.x) * 0.5, -36.0)
	return badge


## The damage line over a player's HP bar (the HP it would lose sits on the bar it comes off).
func _player_preview_label(index: int) -> Label:
	var node_name: String = "PreviewHit%d" % index
	var existing: Label = get_node_or_null(node_name) as Label
	if existing != null:
		return existing
	var label: Label = UIKit.label("", &"", 28, Color("ff8a6a"), HORIZONTAL_ALIGNMENT_CENTER)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_stylebox_override("normal", UIStyle.box(Color(0.1, 0.02, 0.03, 0.88), Color("ff5a4a"), 3, 12))
	label.name = node_name
	label.add_theme_font_override("font", UIStyle.font_title())
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	label.add_theme_constant_override("outline_size", 10)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 160
	label.size = Vector2(330, 46)
	label.position = portrait_anchor[index] + Vector2(-165.0, 26.0)
	label.visible = false
	add_child(label)
	return label
