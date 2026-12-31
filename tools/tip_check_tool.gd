extends RefCounted
## Dec 30 (Part A5): the tip check. Shows every tutorial tip of the game on a staged table or screen and FAILS when a tip's
## rectangle touches its target or any protected element (a unit on the board, the hand, the turn and phase panel, To Combat and
## End Turn, the resource trays and the plates with the energy orbs, the rules list), is partly off the screen, or has nothing to
## point at. It saves a picture of every tip (`_screenshots/tip_check/<size>/`), from which `tools/run_tip_check.sh` makes the
## contact sheet.
##   battle tips: every step of TutorialLayer.STEPS on two tables - the critic's first duel (Cave Scavenger, a small board) and a
##                busy table (the Hollow Warden with its rules list, five units a side and a nine-card hand);
##   screen tips: every flag of TipCatalogue.SCREEN_TIPS on its own screen (the dungeon map, the Deck Station, Sable's cards,
##                Bertram's equipment, Tilly's items, the pack table, the sleeve picker, the Capital's services chip).
## A tip listed in neither place fails the check (a new tip must be added to it). Saving is off; run under the save guard.
##   TIP_CHECK=battle,screens picks parts.   TIP_TAG=<name> names the output folder (default: the window's size).

const OUT_ROOT: String = "res://_screenshots/tip_check/"
const SCREEN: Rect2 = Rect2(0, 0, 1920, 1080)

var tree: SceneTree
var root: Window
var out: String = ""
var failures: PackedStringArray = []
var lines: PackedStringArray = []
var shots: PackedStringArray = []
var checked: Dictionary = {}


func run(scene_tree: SceneTree) -> bool:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	SceneManager.show_loading_screens = false
	Settings.tutorial_tips = true
	Settings.tips_centre_first = true
	Settings.battle_speed = 2
	var tag: String = OS.get_environment("TIP_TAG")
	if tag.is_empty():
		tag = "%dx%d" % [root.size.x, root.size.y]
	out = OUT_ROOT + tag + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var wanted: String = OS.get_environment("TIP_CHECK")
	var parts: PackedStringArray = wanted.split(",", false) if not wanted.is_empty() else PackedStringArray(["battle", "screens"])
	if parts.has("battle"):
		await _battle("duel", 1, false)
		await _battle("busy", 5, true)
	if parts.has("screens"):
		await _screens()
	if parts.has("battle") and parts.has("screens"):
		for step: Dictionary in TutorialLayer.STEPS:
			for table: String in ["duel", "busy"]:
				if not checked.has("%s_%s" % [table, step["id"]]):
					_fail("%s on the %s table was never checked" % [step["id"], table])
		for tip: Array in TipCatalogue.SCREEN_TIPS:
			if not checked.has(str(tip[0])):
				_fail("%s was never checked" % tip[0])
	var report: FileAccess = FileAccess.open(out + "report.txt", FileAccess.WRITE)
	for line: String in lines:
		report.store_line(line)
	report.store_line("shots: " + " ".join(shots))
	report.close()
	print("tip_check: %d tips checked, %d failure(s)" % [checked.size(), failures.size()])
	for failure: String in failures:
		print("tip_check: FAILED - %s" % failure)
	print("tip_check: %s" % ("PASSED" if failures.is_empty() else "FAILED"))
	return failures.is_empty()


func _fail(what: String) -> void:
	failures.append(what)
	lines.append("FAILED: " + what)


func _frames(count: int) -> void:
	for i: int in count:
		Session.toasts.visible = false
		for layer: Node in root.find_children("*", "QuestNoticeLayer", true, false):
			(layer as CanvasLayer).visible = false
		await tree.process_frame


func _save(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_jpg(out + name + ".jpg", 0.88)
	shots.append(name)


# ---- Battle tips ---------------------------------------------------------------------------------------------------------------

func _first_card(test: Callable) -> CardData:
	var ids: Array = Session.content.cards.keys()
	ids.sort()
	for id: Variant in ids:
		var card: CardData = Session.content.card(str(id))
		if card != null and bool(test.call(card)):
			return card
	return null


func _battle(table: String, node_id: int, busy: bool) -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	var map: DungeonMap = TrialOfTheHollow.build_map()
	var node: DungeonMap.MapNode = map.node(node_id)
	var options: GameOptions = GameOptions.new()
	options.first_player = 0
	options.rng_seed = 4100 + node_id
	var game: GameState = GameState.new(options)
	game.add_player(PlayerSetup.create(Session.deck, Session.profile, [] as Array[ModifierSource], "You"))
	game.add_player(TrialOfTheHollow.enemy_setup(Session.content, node))
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.new(TrialOfTheHollow.personality(Session.content, node.ai_name))
	context.enemy_name = node.enemy_name
	context.tutorial = true
	context.encounter_rules = EncounterModifiers.rules(node.enemy_name)
	context.rule_badges = RuleBadges.for_encounter(context.encounter_rules)
	Session.pending_battle = context
	var screen: BattleScreen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	context.board_key = "dungeon:hollow"
	root.add_child(screen)
	await _frames(40)
	if is_instance_valid(screen.boss_intro):
		screen.boss_intro._finish()
		await _frames(40)
	for wait: int in range(60):
		if screen.mode == BattleScreen.Mode.MULLIGAN and not screen.busy:
			break
		await _frames(10)
	if screen.tutorial == null:
		_fail("%s table: the battle has no tutorial layer" % table)
		screen.queue_free()
		return
	var layer: TutorialLayer = screen.tutorial
	layer.held_for_check = true
	# The first tip, over the Opening-hand panel.
	await _tip(screen, table, "intro")
	for attempt: int in range(40):
		if screen.mode != BattleScreen.Mode.MULLIGAN:
			break
		if not screen.busy:
			screen._mulligan_choice(true)
		await _frames(10)
	await _frames(90)
	_stage(screen, busy)
	await _frames(50)
	lines.append("%s table: turn %d, active %d, phase %d, mode %d, busy %s" % [table, screen.game.turn, screen.game.active, screen.game.phase, screen.mode, str(screen.busy)])
	for step: Dictionary in TutorialLayer.STEPS:
		var id: String = str(step["id"])
		if id == "intro":
			continue
		if (id == "rules" or id == "scripted") and (screen.hud.rule_row == null or not is_instance_valid(screen.hud.rule_row)):
			# The critic's first duel has no rules: these two are checked on the busy table (the Hollow Warden's rules list).
			checked["%s_%s" % [table, id]] = "no rules list in this fight"
			lines.append("%s %s: not in this fight (no rules list)" % [table, id])
			continue
		await _tip(screen, table, id)
	layer.held_for_check = false
	screen.queue_free()
	await _frames(10)


## The table as a new player meets it. Small: the critic's shots (one or two units a side, an Iron on the tray, a Tool and a trap in
## hand, a card in the Refuse Pile). Busy: five units a side, a nine-card hand, traps on both sides.
func _stage(screen: BattleScreen, busy: bool) -> void:
	var game: GameState = screen.game
	var me: PlayerState = game.players[0]
	var foe: PlayerState = game.players[1]
	var unit: CardData = _first_card(func(card: CardData) -> bool: return card.is_unit() and card.keywords.is_empty() and card.generic_cost <= 1 and card.color == Affinity.Type.NEUTRAL)
	var flyer: CardData = _first_card(func(card: CardData) -> bool: return card.is_unit() and not card.keywords.is_empty())
	var infra: CardData = _first_card(func(card: CardData) -> bool: return card.is_infrastructure() and card.color == Affinity.Type.BEEFCAKE)
	var trap: CardData = _first_card(func(card: CardData) -> bool: return card.type == CardEnums.CardType.TRAP and card.color == Affinity.Type.NEUTRAL)
	var tool_card: CardData = _first_card(func(card: CardData) -> bool: return card.is_tool() and card.color == Affinity.Type.NEUTRAL)
	var token: CardData = load("res://data/tokens/T-01.tres") as CardData
	me.hand.clear()
	for card: CardData in [infra, unit, trap, tool_card]:
		if card != null:
			me.hand.append(game.create_instance(card, 0))
	# A card of the player's for each mechanic hint (Exhaust, Eat garbage, Plate, Reinstate, any number).
	for word: String in ["Exhaust:", "eat garbage", "Plate", "Reinstate", "any number"]:
		var with_word: CardData = _first_card(func(card: CardData) -> bool: return card.rules_text.to_lower().contains(word.to_lower()) and not card.is_infrastructure())
		if with_word != null:
			me.hand.append(game.create_instance(with_word, 0))
	for index: int in range(3):
		me.infrastructure.append(game.create_instance(infra, 0))
	# A card on the table that spends the Path's Resource (the "this card spends Iron" tip points at it).
	var spender: CardData = _first_card(func(card: CardData) -> bool: return card.is_unit() and TutorialLayer._spends(card))
	if spender != null:
		var working: CardInstance = game.create_instance(spender, 0)
		working.just_arrived = false
		me.field.append(working)
	var own_units: int = 5 if busy else 2
	var foe_units: int = 5 if busy else 1
	for index: int in range(own_units):
		var mine: CardInstance = game.create_instance(flyer if index == 0 else unit, 0)
		mine.just_arrived = false
		me.field.append(mine)
	for index: int in range(foe_units):
		# Dec 31: the enemy's first unit has a keyword (the "enemy_keyword" tip points at it)
		foe.field.append(game.create_instance(flyer if index == 0 and flyer != null else unit, 1))
	if token != null:
		var made: CardInstance = game.create_instance(token, 0)
		me.field.append(made)
		screen.tutorial._flags["token"] = made.uid
	me.traps.append(game.create_instance(trap, 0))
	foe.traps.append(game.create_instance(trap, 1))
	if busy:
		foe.traps.append(game.create_instance(trap, 1))
	me.refuse_pile.append(game.create_instance(unit, 0))
	ResourceRules.create(game, 0, ResourceKind.Kind.IRON, 2)
	screen.tutorial._flags["trap_set"] = true
	screen.tutorial._flags["refuse"] = true
	screen.board.register_all()
	screen.board.sync_state(false)
	screen.board.layout(false)
	screen.hud.refresh_all()
	screen._refresh_piles()
	screen._refresh_ui()


func _resync(screen: BattleScreen) -> void:
	screen.board.register_all()
	screen.board.sync_state(false)
	screen.board.layout(false)
	screen._refresh_ui()


## Shows one tip, lets it settle, checks it and takes its picture.
func _tip(screen: BattleScreen, table: String, id: String) -> void:
	var layer: TutorialLayer = screen.tutorial
	var game: GameState = screen.game
	var restore: Callable = Callable()
	match id:
		"block":
			# The enemy's units come at the player (what the Block tip points at).
			var attackers: Array[int] = []
			for card: CardInstance in game.players[1].field:
				attackers.append(card.uid)
			game.attackers = attackers
			restore = func() -> void: game.attackers = [] as Array[int]
		"enemy_trap":
			layer._flags["enemy_trap"] = game.players[1].traps[0].uid if not game.players[1].traps.is_empty() else 0
		"peek", "buff", "shred", "send_back", "brawl", "processing", "wonder":
			# Dec 31: one more card for the tip to point at - a card in hand that uses the word, or a Wonder on the player's side.
			# It is taken away again after the picture (a hand with a card for every word of the game is no real hand).
			var word: String = str(TutorialLayer.MECHANIC_WORDS.get(id, ""))
			var wanted: CardData = _first_card(func(card: CardData) -> bool:
				if id == "wonder":
					return card.is_wonder() and card.color == Affinity.Type.NEUTRAL
				return KeywordInfo.mentions(card.rules_text, word) and not card.is_infrastructure() and not card.is_wonder())
			if wanted == null and id == "wonder":
				wanted = _first_card(func(card: CardData) -> bool: return card.is_wonder())
			if wanted != null:
				var extra: CardInstance = game.create_instance(wanted, 0)
				var zone: Array[CardInstance] = game.players[0].field if id == "wonder" else game.players[0].hand
				zone.append(extra)
				_resync(screen)
				await _frames(6)
				restore = func() -> void:
					zone.erase(extra)
					_resync(screen)
		"sacrifice":
			# A card of the player's own asks for one of their units as its cost (the pick step of a play).
			var options: Array[int] = []
			for card: CardInstance in game.players[0].field:
				options.append(card.uid)
			screen._chain_steps = [{"role": "pick", "kind": "ref", "options": options, "max": 1, "prompt": "", "picked": [] as Array[int]}] as Array[Dictionary]
			screen._chain_pos = 0
			screen._chain_active = true
			restore = func() -> void:
				screen._chain_active = false
				screen._chain_steps = [] as Array[Dictionary]
	if not layer.show_step(id):
		_fail("%s: no such tip" % id)
		return
	await _frames(24)
	layer.place_now()
	await _frames(3)
	var key: String = "%s_%s" % [table, id]
	var bubble: Rect2 = layer.bubble_rect()
	var target: Rect2 = layer._target_rect(id)
	var problems: PackedStringArray = []
	if not bubble.has_area():
		problems.append("the tip is not on screen")
	if id != "intro" and not target.has_area():
		problems.append("it has nothing to point at on this table")
	if bubble.has_area() and not SCREEN.encloses(bubble):
		problems.append("it is partly off the screen %s" % str(bubble))
	if target.has_area() and bubble.intersects(target):
		problems.append("it covers its own target %s" % str(target))
	var protected: Array[Rect2] = layer.protected_rects(id)
	var hit: Rect2 = TipPlacer.first_overlap(bubble, protected)
	if hit.has_area():
		problems.append("it covers a protected element at %s (tip %s)" % [str(hit), str(bubble)])
	if target.has_area() and layer._overlay.arrow_from == Vector2.ZERO:
		problems.append("it has no arrow to its target")
	checked[key] = layer.placement_mode
	lines.append("%s: %s, tip %s, target %s, %d protected" % [key, layer.placement_mode, str(bubble), str(target), protected.size()])
	for problem: String in problems:
		_fail("%s: %s" % [key, problem])
	await _save(key)
	layer.end_step()
	if restore.is_valid():
		restore.call()
	await _frames(3)


# ---- Screen tips ---------------------------------------------------------------------------------------------------------------

func _fresh() -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.profile.intro_dungeon_cleared = true
	Session.add_gold(500)
	for tip: Array in TipCatalogue.SCREEN_TIPS:
		Session.flags.erase(str(tip[0]))


func _tips_under(node: Node) -> Array[TipPanel]:
	var result: Array[TipPanel] = []
	for child: Node in node.find_children("*", "PanelContainer", true, false):
		if child is TipPanel:
			result.append(child as TipPanel)
	return result


## Opens a screen, waits for its first-visit tip to reach its spot, checks it and takes its picture.
func _screen_tip(flag: StringName, holder: Node, wait_frames: int = 70) -> void:
	await _frames(wait_frames)
	var tips: Array[TipPanel] = _tips_under(holder)
	if tips.is_empty():
		_fail("%s: the screen showed no tip" % flag)
		await _save(str(flag))
		return
	var tip: TipPanel = tips[0]
	# A tip that opened in the centre is sent to its spot, as the first click or key does.
	if tip.phase() == TipPanel.Phase.CENTRE:
		await _save(str(flag) + "_centre_first")
		tip.settle()
	await _frames(60)
	var problems: PackedStringArray = []
	var box: Rect2 = tip.screen_rect()
	var target: Rect2 = tip.target_rect()
	if not target.has_area():
		problems.append("it has nothing to point at")
	elif box.intersects(target):
		problems.append("it covers its own target %s (tip %s)" % [str(target), str(box)])
	if not SCREEN.encloses(box):
		problems.append("it is partly off the screen %s" % str(box))
	var hit: Rect2 = TipPlacer.first_overlap(box, tip.protected_rects())
	if hit.has_area():
		problems.append("it covers a protected element at %s (tip %s)" % [str(hit), str(box)])
	var arrow: Control = tip.get_node_or_null("TipArrow") as Control
	if target.has_area() and (arrow == null or not arrow.visible):
		problems.append("it has no arrow to its target (phase %d, folded %s)" % [tip.phase(), str(tip.is_collapsed())])
	checked[str(flag)] = tip.placement_mode
	lines.append("%s: %s, tip %s, target %s" % [flag, tip.placement_mode, str(box), str(target)])
	for problem: String in problems:
		_fail("%s: %s" % [flag, problem])
	await _save(str(flag))


func _screens() -> void:
	# Sable's card stall, Tilly's items, Bertram's equipment, the pack table, the Deck Station and its sleeve picker.
	var makers: Dictionary = {
		&"tip_vendor": func() -> Control: return TownScene._new_card_vendor_screen(),
		&"tip_item_vendor": func() -> Control: return ItemVendorScreen.new(),
		&"tip_equipment_vendor": func() -> Control: return EquipmentVendorScreen.new(),
		&"tip_packs": func() -> Control:
			Session.add_pack(QuestDefinitions.FIRST_PACK_ID)
			return PacksScreen.new(),
		&"tip_deck": func() -> Control: return DeckbuilderScreen.new(),
	}
	for flag: Variant in makers.keys():
		_fresh()
		var screen: Control = (makers[flag] as Callable).call() as Control
		root.add_child(screen)
		if flag == &"tip_vendor":
			await _frames(30)
			(screen as VendorScreen)._show_cards()  # Sable asks "Cards or Card Packs?" first; the tip belongs to the cards
		await _screen_tip(flag as StringName, screen)
		if flag == &"tip_deck":
			for tip: TipPanel in _tips_under(screen):
				tip.dismiss()
			await _frames(20)
			Session.flags.erase("tip_sleeves")
			var picker: Node = (screen as DeckbuilderScreen).call(&"_open_sleeve_picker") if screen.has_method(&"_open_sleeve_picker") else null
			if picker == null:
				picker = SleevePicker.open(screen, "Wanderer's Deck", "", Session.flags)
			await _screen_tip(&"tip_sleeves", picker)
		screen.queue_free()
		await _frames(6)
	# The dungeon map (the cave's, as a new player first sees it).
	_fresh()
	Session.profile.intro_dungeon_cleared = false
	Session.dungeon_map = TrialOfTheHollow.build_map()
	var map_screen: Node = (load("res://scenes/dungeon_map.tscn") as PackedScene).instantiate()
	root.add_child(map_screen)
	await _screen_tip(&"tip_map", map_screen, 120)
	map_screen.queue_free()
	await _frames(6)
	# The Capital's broken-services chip.
	_fresh()
	var hud_host: Control = Control.new()
	hud_host.size = Vector2(1920, 1080)
	root.add_child(hud_host)
	var chip: PanelContainer = UIKit.panel(&"DarkPanel")
	chip.position = Vector2(24, 250)
	chip.custom_minimum_size = Vector2(250, 44)
	chip.add_child(UIKit.label("Broken services: 4", &"", 20, UIStyle.GOLD))
	hud_host.add_child(chip)
	await _frames(4)
	var rect: Rect2 = chip.get_global_rect()
	TipPanel.show_once(hud_host, CapitalScene.DEBUFF_TUTORIAL_FLAG, "The Capital's broken services", CapitalDebuffs.tutorial_text(Session.flags), Vector2(rect.end.x + 46.0, maxf(rect.position.y - 10.0, 20.0)), chip)
	await _screen_tip(CapitalScene.DEBUFF_TUTORIAL_FLAG, hud_host)
	hud_host.queue_free()
	await _frames(6)
