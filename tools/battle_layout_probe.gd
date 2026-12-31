class_name BattleLayoutProbe
extends RefCounted
## Dec 31 (Part C): the battle-layout check's working parts. Fills the rows of a live battle screen to a given size (units, Infrastructure,
## traps, tokens and hands of both sides, every card a different one so nothing shares a slot), then measures where every card is
## drawn and reports each one that lies under the fixed interface (`BattleScreen.protected_rects`) or off the screen, and each card
## tooltip that covers To Combat, End Turn, the turn and phase panel or the player's hand. Used by tests/ui/test_dec31_battle_layout.gd
## (headless) and tools/battle_layout_check_tool.gd (windowed, with pictures).

const SCREEN: Rect2 = Rect2(0, 0, 1920, 1080)
## What a full table holds. Units have no cap in the rules; 14 different units a side is more than any fight of the sims reached
## (identical tokens share a slot). Infrastructure comes one a turn: 16 is a twenty-turn game. Traps: the cap plus the boots.
const FULL: Dictionary = {"field": 14, "infra": 16, "traps": 4, "hand": 12, "foe_hand": 12, "tokens": 4}
const ZONE_NAMES: Dictionary = {
	BattleBoard.Zone.FIELD: "unit", BattleBoard.Zone.INFRASTRUCTURE: "Infrastructure", BattleBoard.Zone.TRAPS: "trap",
	BattleBoard.Zone.HAND: "hand card", BattleBoard.Zone.TOKENS: "token card",
}
## How far a card may reach into a protected rectangle before it counts (the art of the frames has soft edges).
const TOLERANCE: float = 2.0
## The interface a card tooltip must never cover (the player's hand is added to these).
const TIP_KEEP_OFF: Array[String] = ["the turn and phase panel", "To Combat", "End Turn", "Select All Attackers"]


static func _cards(test: Callable, count: int) -> Array[CardData]:
	var result: Array[CardData] = []
	var ids: Array = Session.content.cards.keys()
	ids.sort()
	for id: Variant in ids:
		var card: CardData = Session.content.card(str(id))
		if card != null and bool(test.call(card)):
			result.append(card)
			if result.size() >= count:
				break
	return result


## Puts `spec` on the table of `screen` (keys of FULL; "field_foe", "infra_foe", "traps_foe" override the enemy's side; "attack" sends
## the enemy's units at the player; "exhaust" turns every second unit). Cards already there are removed first.
static func stage(screen: BattleScreen, spec: Dictionary) -> void:
	var game: GameState = screen.game
	var units: Array[CardData] = _cards(func(card: CardData) -> bool: return card.is_unit() and not card.is_token, 60)
	var infra: Array[CardData] = _cards(func(card: CardData) -> bool: return card.is_infrastructure(), 8)
	var traps: Array[CardData] = _cards(func(card: CardData) -> bool: return card.type == CardEnums.CardType.TRAP, 8)
	var spells: Array[CardData] = _cards(func(card: CardData) -> bool: return not card.is_unit() and not card.is_infrastructure() and not card.is_token and card.type != CardEnums.CardType.TRAP, 12)
	var tokens: Array[CardData] = []
	for number: int in range(1, 26):
		var token_path: String = "res://data/tokens/T-%02d.tres" % number
		var token: CardData = load(token_path) as CardData if ResourceLoader.exists(token_path) else null
		if token != null and token.is_table_token():
			tokens.append(token)
	for seat: int in range(2):
		var player: PlayerState = game.players[seat]
		player.field.clear()
		player.infrastructure.clear()
		player.traps.clear()
		player.hand.clear()
		player.tokens.clear()
		var suffix: String = "" if seat == 0 else "_foe"
		var field_count: int = int(spec.get("field" + suffix, spec.get("field", 0)))
		for index: int in range(field_count):
			var unit: CardInstance = game.create_instance(units[(index + seat * 17) % units.size()], seat)
			unit.just_arrived = false
			unit.exhausted = bool(spec.get("exhaust", false)) and index % 2 == 1
			player.field.append(unit)
		for index: int in range(int(spec.get("infra" + suffix, spec.get("infra", 0)))):
			var land: CardInstance = game.create_instance(infra[index % infra.size()], seat)
			land.exhausted = index % 3 == 0
			player.infrastructure.append(land)
		for index: int in range(int(spec.get("traps" + suffix, spec.get("traps", 0)))):
			player.traps.append(game.create_instance(traps[index % traps.size()], seat))
		var hand_count: int = int(spec.get("hand", 0)) if seat == 0 else int(spec.get("foe_hand", 0))
		for index: int in range(hand_count):
			var pool: Array[CardData] = units if index % 2 == 0 else spells
			player.hand.append(game.create_instance(pool[(index + 3) % pool.size()], seat))
		for index: int in range(mini(int(spec.get("tokens", 0)), tokens.size())):
			player.tokens.append(game.create_instance(tokens[index], seat))
	var attackers: Array[int] = []
	if bool(spec.get("attack", false)):
		for card: CardInstance in game.players[1].field:
			attackers.append(card.uid)
	game.attackers = attackers
	screen.board.attacking.clear()
	for uid: int in attackers:
		screen.board.attacking[uid] = true
	screen.board.register_all()
	screen.board.sync_state(false)
	screen.board.layout(false)
	screen.hud.refresh_all()
	screen._refresh_piles()


## The rectangle a card is drawn in (its rotated corners' bounding box), canvas units.
static func drawn_rect(view: CardView) -> Rect2:
	var transform: Transform2D = view.get_global_transform()
	var rect: Rect2 = Rect2(transform * Vector2.ZERO, Vector2.ZERO)
	for corner: Vector2 in [Vector2(CardView.SIZE.x, 0.0), CardView.SIZE, Vector2(0.0, CardView.SIZE.y)]:
		rect = rect.expand(transform * corner)
	return rect


## Every card on the table: [{"uid", "zone", "owner", "rect", "name", "scale"}] (resources lie in their tray and are left out).
static func cards(screen: BattleScreen) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for uid: Variant in screen.board.zones.keys():
		var zone: int = int(screen.board.zones[uid])
		if not ZONE_NAMES.has(zone):
			continue
		var view: CardView = screen.board.view_for(int(uid))
		if view == null:
			continue
		result.append({"uid": int(uid), "zone": zone, "owner": int(view.get_meta("owner", 0)), "rect": drawn_rect(view),
			"name": view.data.display_name if view.data != null else "?", "scale": view.scale.x})
	return result


## The player's hand as drawn (the part on the screen).
static func hand_rect(screen: BattleScreen) -> Rect2:
	var result: Rect2 = Rect2()
	for entry: Dictionary in cards(screen):
		if int(entry["zone"]) == BattleBoard.Zone.HAND and int(entry["owner"]) == 0:
			result = (entry["rect"] as Rect2) if not result.has_area() else result.merge(entry["rect"] as Rect2)
	return result.intersection(SCREEN)


static func _reach(a: Rect2, b: Rect2) -> Vector2:
	var cut: Rect2 = a.intersection(b)
	return cut.size if cut.has_area() else Vector2.ZERO


## Every card under the fixed interface or off the screen, in words. The player's hand may run off the bottom edge (it rises on hover).
static func card_problems(screen: BattleScreen) -> PackedStringArray:
	var problems: PackedStringArray = []
	var protected: Dictionary = screen.protected_rects()
	for entry: Dictionary in cards(screen):
		var rect: Rect2 = entry["rect"] as Rect2
		var who: String = "%s %s '%s' (uid %d) at %s" % ["your" if int(entry["owner"]) == 0 else "the enemy's", ZONE_NAMES[int(entry["zone"])], entry["name"], int(entry["uid"]), _short(rect)]
		for key: Variant in protected.keys():
			var over: Vector2 = _reach(rect, protected[key] as Rect2)
			if over.x > TOLERANCE and over.y > TOLERANCE:
				problems.append("%s lies under %s %s by %d x %d px" % [who, key, _short(protected[key] as Rect2), int(over.x), int(over.y)])
		var mine_in_hand: bool = int(entry["zone"]) == BattleBoard.Zone.HAND and int(entry["owner"]) == 0
		var foe_in_hand: bool = int(entry["zone"]) == BattleBoard.Zone.HAND and int(entry["owner"]) == 1
		var allowed: Rect2 = SCREEN.grow_individual(0.0, 200.0 if foe_in_hand else 0.0, 0.0, 400.0 if mine_in_hand else 0.0)
		if not allowed.grow(TOLERANCE).encloses(rect):
			problems.append("%s is partly off the screen" % who)
	return problems


static func _short(rect: Rect2) -> String:
	return "[%d,%d %dx%d]" % [int(rect.position.x), int(rect.position.y), int(rect.size.x), int(rect.size.y)]


## The smallest scale a card of `zone` (of either side) is drawn at: units must stay readable.
static func smallest_scale(screen: BattleScreen, zone: int) -> float:
	var smallest: float = 9.0
	for entry: Dictionary in cards(screen):
		if int(entry["zone"]) == zone:
			smallest = minf(smallest, float(entry["scale"]))
	return smallest


## How much of each unit's width shows beside its right-hand neighbour in a row (1.0 = nothing covers it): the smallest share.
static func narrowest_strip(screen: BattleScreen, owner_index: int, zone: int = BattleBoard.Zone.FIELD) -> float:
	var row: Array[Dictionary] = []
	for entry: Dictionary in cards(screen):
		if int(entry["zone"]) == zone and int(entry["owner"]) == owner_index:
			row.append(entry)
	row.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a["rect"] as Rect2).position.x < (b["rect"] as Rect2).position.x)
	var share: float = 1.0
	for index: int in range(row.size() - 1):
		var here: Rect2 = row[index]["rect"] as Rect2
		var next: Rect2 = row[index + 1]["rect"] as Rect2
		if here.size.x > 0.0:
			share = minf(share, clampf((next.position.x - here.position.x) / here.size.x, 0.0, 1.0))
	return share


## Where the tooltip of the card `uid` would stand (its box as it is now, after `frames` of settling by the caller), and what it covers.
static func tip_problems(screen: BattleScreen, uid: int) -> PackedStringArray:
	var problems: PackedStringArray = []
	var tip: Control = screen.hud.get("_tooltip") as Control
	if tip == null or not tip.visible:
		return problems
	var box: Rect2 = tip.get_global_rect()
	var view: CardView = screen.board.view_for(uid)
	var who: String = "the tooltip %s of '%s' (uid %d)" % [_short(box), view.data.display_name if view != null and view.data != null else "?", uid]
	var protected: Dictionary = screen.protected_rects()
	for key: String in TIP_KEEP_OFF:
		if not protected.has(key):
			continue
		var control_visible: bool = key != "Select All Attackers" or screen.hud.attack_all_button.is_visible_in_tree()
		var over: Vector2 = _reach(box, protected[key] as Rect2)
		if control_visible and over.x > TOLERANCE and over.y > TOLERANCE:
			problems.append("%s covers %s %s" % [who, key, _short(protected[key] as Rect2)])
	# the hand without the hovered card itself (a raised hand card's own box stands beside it)
	for entry: Dictionary in cards(screen):
		if int(entry["zone"]) != BattleBoard.Zone.HAND or int(entry["owner"]) != 0 or int(entry["uid"]) == uid:
			continue
		var over_hand: Vector2 = _reach(box, (entry["rect"] as Rect2).intersection(SCREEN))
		if over_hand.x > TOLERANCE and over_hand.y > TOLERANCE:
			problems.append("%s covers the hand card '%s'" % [who, entry["name"]])
			break
	if view != null:
		var over_card: Vector2 = _reach(box, drawn_rect(view))
		if over_card.x > TOLERANCE and over_card.y > TOLERANCE:
			problems.append("%s covers its own card" % who)
	if not SCREEN.grow(TOLERANCE).encloses(box):
		problems.append("%s is partly off the screen" % who)
	return problems
