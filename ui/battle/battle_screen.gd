class_name BattleScreen
extends Control
## The duel screen. Owns the GameState, turns the player's clicks into GameActions, lets the AI
## take the opponent's turns, and plays every resulting event through the board and HUD.
## All rules live in core/; this class only decides what to show and which action to submit.

signal finished(won: bool)

enum Mode { WAITING, MAIN, TARGETING, ATTACK, BLOCK, TOSS, MULLIGAN, OVER, PEEK, CHOICE }

const DRAG_START_DISTANCE: float = 16.0
const PLAY_LINE_Y: float = 720.0
## Modes where the primary button is "the end-step button for the current phase" - Space
## triggers it in exactly these (targeting/discard/mulligan are different decisions, not a
## phase/step advance).
const _SPACE_ADVANCE_MODES: Array[Mode] = [Mode.MAIN, Mode.ATTACK, Mode.BLOCK]

var context: BattleContext
## The `Audio.push_music` token of the battle's song (0 once handed back).
var _music_token: int = 0
var game: GameState
var ai: AIPlayer
var board: BattleBoard
var fx: BattleFX
var hud: BattleHud
var mode: Mode = Mode.WAITING
var busy: bool = false
## When set, this AI plays the human seat (screenshots, end-to-end tests).
var human_bot: AIPlayer
var bot_until_turn: int = 0
var tutorial: TutorialLayer
## How many turns the auto-end-turn option ended (smokes read it).
var auto_ended_turns: int = 0

var _board_root: Control
var _event_cursor: int = 0
var _fast_end_turn: bool = false
var _screenshot_args: Dictionary = {}
var _overlay_layer: Control
var _mulligan_panel: Control
## Fix pass Nov 4: the open Peek choice (null when none).
var peek_panel: PeekPanel
var _result_panel: Control
## Fable pass Nov 1 (Part 7): the result shows once (two paths used to reach it after a boss).
var _result_shown: bool = false
var _press_uid: int = 0
var _press_pos: Vector2 = Vector2.ZERO
var _dragging: bool = false
var _target_source: int = 0
var _target_options: Array[int] = []
var _target_action: GameAction.Type = GameAction.Type.PLAY
var _target_ability: int = 0
## New brief, Part F: set instead of _target_action/_target_ability while targeting an equipped
## item's effect (items are not cards - no GameAction involved).
var _pending_item: ItemData = null
var item_bar: ItemBar
var _selected_attackers: Array[int] = []
var _block_assign: Dictionary = {}
var _block_pick: int = 0
var _discard_selection: Array[int] = []
var _hovered_view: CardView
## Overnight Oct 30-31, Part 4: the target the aim preview was computed for (0 none, AIM_STALE = recompute; -1 / -2 are the players).
var _aim_ref: int = AIM_STALE
const AIM_STALE: int = -999
## Brief 14: the decision chain for playing a card or activating an ability (targets, cost picks, X), one step at a time.
var _chain_steps: Array[Dictionary] = []
var _chain_pos: int = 0
var _chain_active: bool = false
var _chain_source: int = 0
var _chain_done: Callable = Callable()
var _toast_label: Label
## Fresh eyes round 2 (Oct 31): what the defeat recap reads - damage to the player by source name {name: [total, hits]}, the player's turns,
## and the turns on which they played no Infrastructure. Presentation only: the rules never read these.
var _recap_damage: Dictionary = {}
var _recap_player_turns: int = 0
var _recap_turns_without_infra: int = 0
var _recap_infra_this_turn: bool = true
## Dec 31 (Part E): how often the hero attacked, how often they were attacked, and how many of those attackers they blocked.
var _recap_attacks_made: int = 0
var _recap_attacks_taken: int = 0
var _recap_blocks_made: int = 0
var refuse_widgets: Array[RefusePileWidget] = []
var refuse_viewer: RefusePileViewer
var battle_log: BattleLog
var pad: BattlePad


func screenshot_prepare(args: Dictionary) -> void:
	_screenshot_args = args
	# Dec 3 sleeves: `--sleeve=flex` puts that card sleeve on the battle deck for the shot (its unlock flags are set for the shot only:
	# shots never save)
	if args.has("sleeve") and Sleeves.exists(str(args["sleeve"])):
		Session.ensure_game()
		for flag_name: String in Sleeves.unlock_flags(str(args["sleeve"])):
			Session.flags[flag_name] = true
		Session.sleeves_known.append(str(args["sleeve"]))
		if Session.deck_box.active_deck() != null:
			Session.deck_box.active_deck().sleeve = str(args["sleeve"])
	# Fresh eyes round 2 (Oct 31): `--hand_style=classic|compact|fan` photographs a hand layout (BattleBoard.HAND_STYLES).
	if BattleBoard.HAND_STYLES.has(str(args.get("hand_style", ""))):
		BattleBoard.hand_style = str(args["hand_style"])


## Screenshot/dev helper: `--keep=true` keeps the opening hand; `--hover=hand:2` (also field:N, efield:N, token:N, etoken:N, resource:N,
## eresource:N) hovers that card after the board settles, as the mouse would (the preview opens, a hand card lifts).
func _screenshot_hover(spec: String) -> void:
	await get_tree().create_timer(1.5).timeout
	if _flag("keep") and _mulligan_panel != null:
		_mulligan_choice(true)
		await get_tree().create_timer(2.0).timeout
	if spec.is_empty():
		return
	var parts: PackedStringArray = spec.split(":")
	var zone_names: Dictionary = {"hand": BattleBoard.Zone.HAND, "field": BattleBoard.Zone.FIELD, "token": BattleBoard.Zone.TOKENS, "resource": BattleBoard.Zone.RESOURCES, "trap": BattleBoard.Zone.TRAPS}
	var word: String = parts[0]
	var enemy: bool = word.begins_with("e")
	if enemy:
		word = word.substr(1)
	if not zone_names.has(word):
		return
	var owner_index: int = 1 if enemy else 0
	var uids: Array[int] = board._cards_in(owner_index, int(zone_names[word]) as BattleBoard.Zone)
	var at: int = int(parts[1]) if parts.size() > 1 else 0
	if at >= uids.size():
		print("hover: no %s card %d (have %d)" % [parts[0], at, uids.size()])
		return
	var view: CardView = board.view_for(uids[at])
	board._on_hover(view)


## Screenshot/dev helper: `--give=iron:2,redtape:2,ingredient:3,garbage:2,contract:2` puts that many of each on the human's table.
## Screenshot helper (Oct 19): `--result=win|lose` ends the duel after the board settles and shows the result panel.
func _screenshot_result(spec: String) -> void:
	if spec.is_empty():
		return
	await get_tree().create_timer(3.0).timeout
	if _mulligan_panel != null:
		_mulligan_choice(true)
		await get_tree().create_timer(1.0).timeout
	game._end_game(0 if spec == "win" else 1, false)
	busy = false
	await _show_result()


## Oct 20 Dev Menu: ends the duel now (`won` = the hero wins); the normal result panel and completion follow through `_drive`.
func dev_end(won: bool) -> void:
	if game == null or game.is_over():
		return
	if _mulligan_panel != null:
		_mulligan_choice(true)
	game._end_game(0 if won else 1, false)
	if not busy:
		_drive()


## Dec 9 night (Part B1): Concede, from the pause menu (Esc in a duel). True while this duel can be given up: it is running, and it is
## not the tutorial's scripted first fight (its teaching steps wait for plays that a concede would skip, so there it is not offered).
func can_concede() -> bool:
	return game != null and not game.is_over() and context != null and not context.tutorial


## Gives the duel up: the opponent wins it, and everything after that is the ordinary lost fight (the defeat banner, the run's end
## in a dungeon or a draft, the walk back), because it goes through the same result as a loss on the board.
func concede() -> void:
	if not can_concede():
		return
	GameLog.info("battle", "conceded against %s" % context.enemy_name)
	conceded = true
	if _mulligan_panel != null:
		_mulligan_choice(true)
	game.end_by_script(1)
	if not busy:
		_drive()


## True once the player conceded this duel (the log and the tests read it; the result is an ordinary loss).
var conceded: bool = false


## Oct 20 Dev Menu: redraws the board, hand, piles and HUD after the menu changed the game state (cards drawn, energy, resources...).
func dev_refresh() -> void:
	if game == null:
		return
	board.register_all()
	board.sync_state(false)
	board.layout(false)
	hud.refresh_all()
	_refresh_piles()
	_refresh_ui()


func _screenshot_give(spec: String) -> void:
	if spec.is_empty():
		return
	for part: String in spec.split(","):
		var pieces: PackedStringArray = part.split(":")
		var kind: int = ResourceKind.from_word(pieces[0])
		if kind != ResourceKind.NONE:
			ResourceRules.create(game, 0, kind as ResourceKind.Kind, int(pieces[1]) if pieces.size() > 1 else 1)
	board.sync_state(false)
	board.layout(false)


## Screenshot/dev helper: `--bury=0:N-07,N-07;1:C-25` fills Refuse Piles, `--hand=N-17,N-28` adds cards to your hand, `--energy=1` gives
## you every basic infrastructure, `--play=N-17` plays that hand card as the mouse would (opening the targeting viewer),
## `--pick=0` then chooses the Nth legal pile card, `--viewer=0|1` opens the browse viewer on that pile. Runs once the board has settled.
## Screenshot helper (Oct 23): `--script_key=<encounter key>` shows that encounter's rule row and its first scripted event's banner (and the
## warning line) a moment after the board settles.
func _screenshot_script_banner() -> void:
	var key: String = str(_screenshot_args.get("script_key", ""))
	if key.is_empty():
		return
	if hud.rule_row == null:
		hud.set_rule_badges(RuleBadges.for_encounter(EncounterModifiers.rules(key)))
	await get_tree().create_timer(2.0).timeout
	var triggers: Array[EncounterScripts.Trigger] = EncounterScripts.triggers(key)
	if triggers.is_empty():
		return
	var index: int = clampi(int(_screenshot_args.get("script_index", 0)), 0, triggers.size() - 1)
	if hud.rule_row != null:
		hud.rule_row.mark_fired(triggers[0].name, 3)
	for each: EncounterScripts.Trigger in triggers:
		if not each.warn.is_empty():
			script_banner.warn(each.warn)
			break
	script_banner.show_event(triggers[index], context.enemy_name, 0.05)


func _screenshot_scenario() -> void:
	_screenshot_script_banner()
	var keys: Array[String] = ["bury", "hand", "energy", "play", "pick", "aim", "viewer", "field", "mark", "efield", "combat", "endturn", "traps", "tape", "etape", "res", "act", "amount"]
	var wanted: bool = false
	for key: String in keys:
		wanted = wanted or _screenshot_args.has(key)
	if not wanted:
		return
	await get_tree().create_timer(2.5).timeout
	if _mulligan_panel != null:
		_mulligan_choice(true)
		await get_tree().create_timer(2.5).timeout
	for part: String in str(_screenshot_args.get("bury", "")).split(";", false):
		var halves: PackedStringArray = part.split(":")
		for id: String in halves[1].split(",", false):
			var card: CardData = load("res://data/cards/%s.tres" % id) as CardData
			game.players[int(halves[0])].refuse_pile.append(game.create_instance(card, int(halves[0])))
	## `--traps=0:R-14,R-14;1:R-14` sets traps face down for you (0) and the enemy (1).
	for part: String in str(_screenshot_args.get("traps", "")).split(";", false):
		var sides: PackedStringArray = part.split(":")
		for id: String in sides[1].split(",", false):
			var trap: CardData = load("res://data/cards/%s.tres" % id) as CardData
			game.players[int(sides[0])].traps.append(game.create_instance(trap, int(sides[0])))
	for id: String in str(_screenshot_args.get("hand", "")).split(",", false):
		# Fable Nov 9: any kind by id (resources are tokens, data/tokens/RES-IRON.tres), falling back to the cards folder.
		var card: CardData = Session.content.card(id)
		if card == null:
			card = load("res://data/cards/%s.tres" % id) as CardData
		if card != null:
			game.players[0].hand.append(game.create_instance(card, 0))
	# Oct 22: a T- id is a token (data/tokens), so token art can be photographed on the field too.
	for id: String in str(_screenshot_args.get("field", "")).split(",", false):
		var unit: CardData = load("res://data/%s/%s.tres" % ["tokens" if id.begins_with("T-") else "cards", id]) as CardData
		game.players[0].field.append(game.create_instance(unit, 0))
	for id: String in str(_screenshot_args.get("efield", "")).split(",", false):
		var enemy_unit: CardData = load("res://data/%s/%s.tres" % ["tokens" if id.begins_with("T-") else "cards", id]) as CardData
		game.players[1].field.append(game.create_instance(enemy_unit, 1))
	## `--mark=exhaust:0,buff:1:3` exhausts your field unit 0 and gives field unit 1 three buffs (screenshots of the exhausted and buff badges).
	for part: String in str(_screenshot_args.get("mark", "")).split(",", false):
		var bits: PackedStringArray = part.split(":")
		var target_index: int = int(bits[1]) if bits.size() > 1 else 0
		if target_index < game.players[0].field.size():
			if bits[0] == "exhaust":
				game.players[0].field[target_index].exhausted = true
			elif bits[0] == "buff":
				game.players[0].field[target_index].buffs = int(bits[2]) if bits.size() > 2 else 1
	## Oct 19: `--tape=0` = your Red Tape on enemy field unit 0 (ends at the start of YOUR next turn); `--etape=1` = the enemy's Red Tape
	## on your field unit 1 (ends at the start of the enemy's next turn). Both show the debuff badge with its turns left.
	for index_text: String in str(_screenshot_args.get("tape", "")).split(",", false):
		if int(index_text) < game.players[1].field.size():
			game.change_stats_until_turn_of(game.players[1].field[int(index_text)], -ResourceRules.red_tape_amount(game, 0), 0, 0)
	for index_text: String in str(_screenshot_args.get("etape", "")).split(",", false):
		if int(index_text) < game.players[0].field.size():
			game.change_stats_until_turn_of(game.players[0].field[int(index_text)], -ResourceRules.red_tape_amount(game, 1), 0, 1)
	## Dec 3 (Part A2): `--res=ingredient:5,garbage:4` gives you resources (for the "how many?" pop-up).
	for part: String in str(_screenshot_args.get("res", "")).split(",", false):
		var res_kind: int = ResourceKind.from_word(part.get_slice(":", 0))
		if res_kind != ResourceKind.NONE:
			ResourceRules.create(game, 0, res_kind as ResourceKind.Kind, int(part.get_slice(":", 1)))
	## Dec 3 sleeves: `--gear=dealers_visor` wears a piece of equipment for the shot (the Visor's face-up top card).
	for id: String in str(_screenshot_args.get("gear", "")).split(",", false):
		var piece: EquipmentData = load("res://data/equipment/zone/%s.tres" % id) as EquipmentData
		if piece != null:
			game.players[0].modifiers.add_source(piece)
	if _screenshot_args.has("energy"):
		for number: int in range(1, 12):
			var infra: CardData = load("res://data/cards/INF-%02d.tres" % number) as CardData
			if infra != null:
				game.players[0].infrastructure.append(game.create_instance(infra, 0))
	board.register_all()
	board.sync_state(false)
	board.layout(false)
	hud.refresh_all()
	_refresh_piles()
	_refresh_ui()
	await get_tree().create_timer(0.6).timeout
	if _screenshot_args.has("play"):
		for card: CardInstance in game.players[0].hand:
			if card.data.id == str(_screenshot_args["play"]):
				_try_play(card.uid)
				break
		await get_tree().create_timer(0.6).timeout
	## Dec 3 (Part A2): `--act=G-33` uses the first usable ability of that card on your field (its X pop-up opens); `--amount=N` sets
	## the open "how many?" pop-up to N.
	if _screenshot_args.has("act"):
		for card: CardInstance in game.players[0].field:
			if card.data.id == str(_screenshot_args["act"]) and not _usable_abilities(card).is_empty():
				_begin_ability(card, _usable_abilities(card)[0])
				break
		await get_tree().create_timer(0.6).timeout
	if _screenshot_args.has("amount") and amount_picker != null:
		amount_picker.set_amount(int(_screenshot_args["amount"]))
		await get_tree().create_timer(0.3).timeout
	## Overnight Oct 30-31, Part 4: `--aim=N` (after `--play` of a targeted card) aims at target option N as the mouse would (the aim preview).
	if _screenshot_args.has("aim") and mode == Mode.TARGETING:
		var nth_aim: int = int(_screenshot_args["aim"])
		if nth_aim >= 0 and nth_aim < _target_options.size() and board.views.has(_target_options[nth_aim]):
			_hovered_view = board.views[_target_options[nth_aim]] as CardView
		await get_tree().create_timer(0.8).timeout
	if _screenshot_args.has("pick") and refuse_viewer.targeting:
		var nth: int = int(_screenshot_args["pick"])
		if nth >= 0 and nth < _target_options.size():
			_finish_targeting(_target_options[nth])
		await get_tree().create_timer(1.5).timeout
	# Dec 4 (screenshots): `--jam=<n>` answers the waiting choice with option n (the Protocol Elowen jams)
	if _screenshot_args.has("jam") and not game.choice_requests.is_empty():
		_answer_choice(int(_screenshot_args["jam"]))
		await get_tree().create_timer(1.0).timeout
	if _screenshot_args.has("endturn"):
		_on_end_turn()
	## `--combat=all` goes to combat and selects every attacker (the combat preview); `--combat=1` selects only the first.
	if _screenshot_args.has("combat") and mode == Mode.MAIN:
		_on_primary()
		await get_tree().create_timer(1.2).timeout
		if mode == Mode.ATTACK:
			if str(_screenshot_args["combat"]) == "all":
				_on_attack_all()
			elif not game.possible_attackers(0).is_empty():
				_toggle_attacker(game.possible_attackers(0)[0].uid)
	if _screenshot_args.has("viewer"):
		var piles: Array[int] = [int(_screenshot_args["viewer"])]
		refuse_viewer.open_browse(piles)


func _ready() -> void:
	SceneManager.pause_allowed = true
	context = Session.pending_battle
	if context == null:
		if str(_screenshot_args.get("ninja", "false")) == "true":
			context = Session.make_ninja_battle()
		elif str(_screenshot_args.get("vault", "false")) == "true":
			context = Session.make_vault_battle()
		elif _screenshot_args.has("arena"):
			# Overnight Nov 19 (screenshots): `--arena=<encounter id>` is that Arena bout.
			Session.ensure_game()
			context = Session.make_arena_battle(str(_screenshot_args["arena"]))
		elif _screenshot_args.has("zone_fight"):
			# Fable Nov 15 (Part 4, screenshots): `--zone_fight=final:officer[:rift]` is that zone roamer's real fight (beside an open rift)
			var fight: PackedStringArray = str(_screenshot_args["zone_fight"]).split(":")
			Session.ensure_game()
			Session.begin_zone_visit(fight[0])
			Session.zone_empower_next = fight.size() > 2 and fight[2] == "rift"
			context = Session.make_zone_battle(fight[1], "shot")
		elif _screenshot_args.has("lab_fight"):
			# Dec 4 (screenshots): `--lab_fight=16:elowen` is that room's real fight in the Path-ology Lab (":elowen" = she was rescued)
			var lab: PackedStringArray = str(_screenshot_args["lab_fight"]).split(":")
			Session.ensure_game()
			Session.dungeon_key = PathologyLab.DUNGEON_ID
			Session.dungeon_map = MainDungeons.build_map(PathologyLab.DUNGEON_ID)
			Session.mini_active = true
			Session.town_side_active = true
			var lab_sources: Array[ModifierSource] = []
			if DungeonRules.player_source(PathologyLab.DUNGEON_ID) != null:
				lab_sources.append(DungeonRules.player_source(PathologyLab.DUNGEON_ID))
			if lab.size() > 1 and lab[1] == "elowen":
				lab_sources.append(PathologyLab.rescuer_boon())
			Session.run = DungeonRun.enter(Session.profile, Session.deck, lab_sources)
			for lab_node: DungeonMap.MapNode in Session.dungeon_map.nodes:
				if lab_node.number == int(lab[0]):
					context = Session.make_dungeon_battle(lab_node)
		else:
			context = Session.make_practice_battle(str(_screenshot_args.get("enemy", "Cave Scavenger")))
			context.zone_id = str(_screenshot_args.get("zone", ""))
			# Oct 23 (screenshots): `--as=<name>` shows the practice foe under another name (a boss's entrance, its banner lines).
			if _screenshot_args.has("as"):
				context.enemy_name = str(_screenshot_args["as"])
			# Fix pass Nov 4 (screenshots): `--dye=N` dresses the hero in the Plain Cloak dyed N, `--hat=<id>` puts a hat on (the plate's bust).
			if _screenshot_args.has("dye"):
				Session.cosmetics.grant_dye(int(_screenshot_args["dye"]))
				Session.cosmetics.cloak_dye = int(_screenshot_args["dye"])
			if _screenshot_args.has("hat"):
				Session.cosmetics.grant(str(_screenshot_args["hat"]))
				Session.cosmetics.hat_id = str(_screenshot_args["hat"])
	Session.pending_battle = null
	_music_token = Audio.push_music(StringName(MusicDirector.for_battle(context, Session.flags)), 0.6, false)
	# Sound pass: the place's ambience gives way to the table, and the cards are riffled as the battle begins.
	Audio.set_ambience("none", 0.6)
	Audio.sfx(&"battle_start")
	game = context.game
	ai = context.ai
	# Fix pass Nov 4 (Part 1.1): your Peeks wait for your Top/Bottom choice (a bot playing your seat answers them itself).
	game.interactive_peek[0] = true
	# Overnight Nov 19 (Part 1.1): edicts, trigger targets, picks, choose-one and may wait for your own choice too.
	game.interactive_choices[0] = true
	_build_scene()
	_screenshot_give(str(_screenshot_args.get("give", "")))
	_screenshot_hover(str(_screenshot_args.get("hover", "")))
	_screenshot_scenario()
	_screenshot_result(str(_screenshot_args.get("result", "")))
	if _screenshot_args.has("lights"):
		_screenshot_lights()
	game.event_emitted.connect(_on_game_event)
	var bot_turns: int = int(_screenshot_args.get("bot", 0))
	if bot_turns > 0:
		human_bot = AIPlayer.new(AIPersonality.balanced())
		bot_until_turn = bot_turns
	board.speed = Settings.battle_speed_scale()
	if _screenshot_args.has("speed"):
		Settings.battle_speed = clampi(int(_screenshot_args["speed"]), 0, Settings.BATTLE_SPEEDS.size() - 1)
		board.speed = Settings.battle_speed_scale()
		hud.set_speed_label()
	if _flag("fast"):
		board.speed = 8.0
	if _flag("force_tutorial"):
		context.tutorial = true
	# Fixes Oct 25, Part 5: the Dev Menu's auto-win (debug builds only) wins every battle at once through the real result; no intro, no tips
	# (they stay unseen for a real battle later).
	if DevActions.auto_win_enabled():
		dev_end.call_deferred(true)
		return
	# Battle feel, Part D: tips show in a new player's battles until each has been seen once (or they are skipped), so the
	# later topics (traps, Tools, the Refuse Pile) appear in whichever early battle first has them. Dev practice duels only when forced.
	# Fresh eyes round 2 (Oct 31): never in a boss fight - the mid-game critic met "Your first duel" on a level-8 boss (a profile that had skipped the cave).
	if not _flag("no_tutorial") and (_flag("force_tutorial") or (not context.practice and TutorialLayer.wanted(context.is_boss and not context.tutorial))):  # Dec 30 (Part B): a boss fight gets the later topics only
		tutorial = TutorialLayer.new()
		add_child(tutorial)
		tutorial.setup(self)
	# Overnight Oct 23, Part 3: a boss's, lieutenant's or gatekeeper's entrance first (skippable), then the battle.
	if BossIntro.wanted(context.enemy_name) and not _flag("no_intro") and not _flag("fast") and (not context.practice or _screenshot_args.has("intro")):
		boss_intro = BossIntro.new()
		add_child(boss_intro)
		boss_intro.play(context.enemy_name, Bestiary.art(context.enemy_name), context.enemy_icon, Bestiary.cutout(context.enemy_name, context.boss_phase))
		if str(_screenshot_args.get("intro", "")) == "hold":
			boss_intro.hold.call_deferred()
			return
		boss_intro.finished.connect(_drive, CONNECT_ONE_SHOT | CONNECT_DEFERRED)
		return
	_drive.call_deferred()


## "The Gainlands" etc. for the zone-effects panel (the zone's own display name).
func _zone_title(zone_id: String) -> String:
	if zone_id.is_empty() or not ZoneDefs.has_def(zone_id):
		return ""
	return ZoneDefs.get_def(zone_id).display_name

## Graphics Tier 1, Part 3: the effect lights of this duel (BattleLights).
var lights: BattleLights


## Screenshot helper (Tier 1): `--lights=true` holds three effect lights on the table after the board settles (a hit on each portrait, a spell in the middle).
func _screenshot_lights() -> void:
	await get_tree().create_timer(2.5).timeout
	if lights == null:
		return
	lights.pulse(BattleBoard.CENTER_POINT, Color("ff9c4a"), 320.0, 1.1, 60.0)
	lights.pulse(hud.portrait_center(0), Color("7be08a"), 260.0, 0.9, 60.0)
	lights.pulse(hud.portrait_center(1), Color("ff5a5a"), 260.0, 1.0, 60.0)


## Fable Nov 12 (Part 4.2, the Primm build-up): the castle's fights close in. Every fight on the castle's boards wears a rift-violet
## vignette (ui/shaders/finale_vignette.gdshader) that deepens with the rooms cleared; Primm's own phases each have their look - gold
## and still (Standardization), cold silver (Reflection), violet, pulsing, cracked with light (Unraveling). Null for any other fight.
## Under the cards and the HUD; no pulse under Reduce motion or the Low-end preset.
const FINALE_BOARDS: Array[String] = ["BB-PC", "BB-PC-BOSS"]


static func finale_values(boss_phase: int, cleared_share: float) -> Dictionary:
	if boss_phase >= 2:
		return {"tint": Color(0.5, 0.18, 0.78), "strength": 0.62, "pulse": 1.0, "cracks": 0.8}
	if boss_phase == 1:
		return {"tint": Color(0.5, 0.6, 0.82), "strength": 0.5, "pulse": 0.5, "cracks": 0.3}
	if boss_phase == 0:
		return {"tint": Color(0.82, 0.62, 0.2), "strength": 0.42, "pulse": 0.3, "cracks": 0.0}
	return {"tint": Color(0.42, 0.2, 0.7), "strength": lerpf(0.12, 0.4, clampf(cleared_share, 0.0, 1.0)), "pulse": 0.0, "cracks": 0.0}


static func finale_overlay(battle: BattleContext, map: DungeonMap) -> ColorRect:
	if battle == null:
		return null
	var board_id: String = Battleboards.board_for(battle.board_key)
	if board_id.is_empty():
		board_id = battle.board_key
	if not FINALE_BOARDS.has(board_id):
		return null
	var share: float = 0.0
	if map != null and not map.nodes.is_empty():
		var cleared: int = 0
		for node: DungeonMap.MapNode in map.nodes:
			if map.is_cleared(node.id):
				cleared += 1
		share = float(cleared) / float(map.nodes.size()) * 2.0  # the main line is about half the castle's rooms
	var values: Dictionary = finale_values(battle.boss_phase, share)
	var overlay: ColorRect = ColorRect.new()
	overlay.name = "FinaleVignette"
	UIKit.full_rect(overlay)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load("res://ui/shaders/finale_vignette.gdshader") as Shader
	material.set_shader_parameter("tint", values["tint"])
	material.set_shader_parameter("strength", values["strength"])
	var still: bool = Settings.reduce_motion or Settings.low_end
	material.set_shader_parameter("pulse", 0.0 if still else float(values["pulse"]))
	material.set_shader_parameter("cracks", float(values["cracks"]) * (0.5 if still else 1.0))
	overlay.material = material
	return overlay


func _build_scene() -> void:
	# Screenshot/dev helpers: --ctx=<context key> (e.g. zone:beefcake, capital:in) or --board=<Battleboard ID> picks the board without playing to it.
	if _screenshot_args.has("ctx"):
		context.board_key = str(_screenshot_args["ctx"])
	var backdrop: TextureRect = TextureRect.new()
	backdrop.name = "Battleboard"
	backdrop.texture = Battleboards.texture_for(str(_screenshot_args.get("board", context.board_key)))
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	UIKit.full_rect(backdrop)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Graphics Tier 1, Part 3: the board's own grade per area and the effect lights (the board and the cards are lit, the HUD is not).
	backdrop.material = BattleGrade.material_for(context.zone_id)
	BattleLights.mark_lit(backdrop)
	add_child(backdrop)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.07, 0.2)
	UIKit.full_rect(dim)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	add_child(UIKit.vignette(0.8))
	var finale: ColorRect = finale_overlay(context, Session.dungeon_map if Session != null else null)
	if finale != null:
		add_child(finale)
	_board_root = Control.new()
	UIKit.full_rect(_board_root)
	_board_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_board_root)
	fx = BattleFX.new()
	board = BattleBoard.new()
	hud = BattleHud.new()
	_board_root.add_child(hud)
	_board_root.add_child(board)
	add_child(fx)
	fx.shake_target = _board_root
	lights = BattleLights.new()
	lights.name = "BattleLights"
	lights.setup(Settings.graphics_quality)
	_board_root.add_child(lights)
	fx.lights = lights
	# Fable Nov 12 (Part 4.2): in Primm's Reflection the foe's cards are copies of yours - they shine silver so the two sides never look alike
	if context != null and context.boss_phase >= 0 and PrimmBoss.phase(context.boss_phase).mirror:
		board.mirror_owner = 1
	board.setup(game, fx)
	hud.setup(game, plate_name(context), context.enemy_icon)
	# Playtest v0.4.0 Part F: one icon row for every rule of the fight (the old text panels are gone); Primm's phase rule keeps its own panel.
	hud.rules_zone_title = _zone_title(context.zone_id)
	hud.set_rule_badges(context.rule_badges)
	if context.zone_id == CapitalZone.ID and not context.rules_text.is_empty():
		hud.set_capital_panels(Session.flags, context.rules_text)  # Oct 31 - Nov 1 (late-game critic #4): {} read as "every service broken" (4 of 4 in battle, 0 of 4 outside)
	if not context.arena_id.is_empty():
		hud.set_arena_banner(context.arena_id)
	board.portrait_anchor = [hud.portrait_center(0), hud.portrait_center(1)]
	var deck_spots: Array[Vector2] = [hud.deck_center(0), hud.deck_center(1)]
	board.deck_anchor = deck_spots
	board.card_hovered.connect(_on_card_hovered)
	hud.hand_rect_source = board.player_hand_rect  # Dec 31 (Part C): card tooltips keep off the hand
	board.card_unhovered.connect(_on_card_unhovered)
	board.card_input.connect(_on_card_input)
	hud.primary_pressed.connect(_on_primary)
	hud.end_turn_pressed.connect(_on_end_turn)
	hud.attack_all_pressed.connect(_on_attack_all)
	hud.speed_pressed.connect(_on_speed_pressed)
	# New brief, Part F: the equipped-items row, next to the player's own portrait.
	if Session.profile != null and Session.profile.item_slots > 0:
		item_bar = ItemBar.new()
		item_bar.position = Vector2(24, 700)
		_board_root.add_child(item_bar)
		item_bar.setup(game, Session.profile)
		item_bar.item_pressed.connect(_on_item_pressed)
		# Dec 31 (Part C): the player's rows start right of the item slots (four slots reach past the rules list's edge)
		board.player_row_left = maxf(BattleBoard.ROW_LEFT, item_bar.position.x + float(Session.profile.item_slots) * (ItemBar.SLOT_SIZE.x + ItemBar.SPACING) + 8.0)
	_build_refuse_piles()
	battle_log = BattleLog.new()
	_board_root.add_child(battle_log)
	battle_log.setup(game, plate_name(context), board.card_data)
	battle_log.position = Vector2(24, 646)
	battle_log.z_index = 50
	# Dec 4 (Part C7): Elowen's Protocol line sits beside the log's button and follows it when the log opens
	hud.jam_anchor = battle_log
	battle_log.moved.connect(hud.refresh_jam)
	hud.refresh_jam()
	if _flag("log"):
		battle_log.toggle()
	_overlay_layer = Control.new()
	UIKit.full_rect(_overlay_layer)
	_overlay_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay_layer)
	_toast_label = UIKit.label("", &"", 30, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	_toast_label.add_theme_font_override("font", UIStyle.font_bold())
	_toast_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_toast_label.add_theme_constant_override("outline_size", 8)
	# Fresh eyes round 2 (Oct 31): y 585 (was 676) - above the top of a lifted hand card and of the tooltip that is top-aligned with it (~640), so the
	# sentence never shares pixels with the hover box of the card just clicked.
	_toast_label.position = Vector2(585, 585)
	_toast_label.size = Vector2(800, 40)
	_toast_label.modulate.a = 0.0
	_toast_label.z_index = 500
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Fresh eyes round 2 (Oct 31): the toast ("Needs 3 energy; you have 1") lives in its own layer above the card tooltips (BattleHud.TIP_LAYER), so
	# the hover box of the card just clicked can no longer hide the sentence that explains the click (the second critic's finding 4).
	var toast_layer: CanvasLayer = CanvasLayer.new()
	toast_layer.name = "ToastLayer"
	toast_layer.layer = BattleHud.TOAST_LAYER
	add_child(toast_layer)
	toast_layer.add_child(_toast_label)
	# Dec 30 (Part D): a short banner each time a rule of the fight acts (never blocks; on the toast layer, under the pop-ups)
	rule_banner = RuleBanner.new()
	toast_layer.add_child(rule_banner)
	# Overnight Oct 23, Part 1: scripted boss/elite events and the warning the turn before a timed one.
	script_banner = ScriptEventBanner.new()
	# Overnight Nov 19 (Part 1.2): on the modal layer, so its pop-up covers the hand and the HUD and takes the click.
	var script_layer: CanvasLayer = CanvasLayer.new()
	script_layer.name = "ScriptEventLayer"
	script_layer.layer = BattleHud.MODAL_LAYER - 1  # under the Peek and choice panels, over the hand and HUD
	add_child(script_layer)
	script_layer.add_child(script_banner)
	# Controller support (Oct 26): the pad's card cursor
	pad = BattlePad.install(self)


const _SEEN_EVENT_TYPES: Array[GameEvent.Type] = [
	GameEvent.Type.CARD_PLAYED, GameEvent.Type.PERMANENT_ENTERED, GameEvent.Type.TRAP_SET,
]


func _on_game_event(event: GameEvent) -> void:
	board.register_uid(event.card)
	if event.type == GameEvent.Type.PHASE_CHANGED or event.type == GameEvent.Type.TURN_STARTED:
		# Overnight Nov 7-8, Part 0 (critic CF #5): an error toast never outlives its phase ("Needs 1 energy" into the enemy turn).
		_clear_toast()
	if event.other > 0:
		board.register_uid(event.other)
	_track_for_recap(event)
	if event.type == GameEvent.Type.TURN_STARTED:
		# "End Turn" fast-forwards through the rest of THAT turn only (skipping the attack
		# step with no attackers declared). It must never leak into a later turn, or the
		# human's next turn gets auto-passed with no chance to act.
		_fast_end_turn = false
	# Codex: any card either side actually plays face-up is "seen" from here on. A trap is only
	# recorded for its own controller while it is still face-down (TRAP_SET) - the opponent
	# should not learn a hidden trap's identity from the Codex before it actually springs.
	if event.card > 0 and event.type in _SEEN_EVENT_TYPES:
		if event.type != GameEvent.Type.TRAP_SET or event.player == 0:
			var card: CardInstance = game.find_card(event.card)
			if card != null:
				Session.record_seen(card.data.id)


# ---- Main loop --------------------------------------------------------------------------


func _drive() -> void:
	if busy:
		return
	busy = true
	while true:
		await _play_new_events()
		board.sync_state()
		hud.refresh_all()
		_refresh_piles()
		if item_bar != null:
			item_bar.refresh()
		_refresh_resource_tokens()
		if game.is_over():
			busy = false
			await _show_result()
			return
		var who: int = game.awaiting_player()
		if who == 1:
			mode = Mode.WAITING
			_refresh_ui()
			await _ai_step()
			continue
		if human_bot != null and _bot_active():
			mode = Mode.WAITING
			_refresh_ui()
			if not game.choice_requests.is_empty():
				game.apply_action(_choose_action(game.auto_choice_answer()))
				continue
			if not game.peek_requests.is_empty():
				var auto: Array = game.auto_peek_choice()
				game.apply_action(GameAction.peek(0, auto[0], auto[1]))
				continue
			await _bot_step()
			continue
		if _auto_pass_if_pointless():
			continue
		busy = false
		_enter_human_mode()
		return


func _bot_active() -> bool:
	return game.turn < bot_until_turn or game.stage == GameState.Stage.MULLIGAN and bot_until_turn > 0


func _play_new_events() -> void:
	# Overnight Nov 19 (Part 1.3): an opponent's spell or trap waits to be read (a bot at the table, screenshots and headless runs skip it).
	board.hold_reads = 0 if (human_bot != null and _bot_active()) or _flag("shot_mode") or DisplayServer.get_name() == "headless" else (1 if Settings.opponent_cards == 0 else 2)
	while _event_cursor < game.events.size():
		var event: GameEvent = game.events[_event_cursor]
		_event_cursor += 1
		# Import Nov 8 (C4b F12): a card that leaves the hand drops its hover box - it flew to the infrastructure row or the field under the
		# still cursor and the box re-anchored to it, covering the hand until the mouse moved well away.
		if (event.type == GameEvent.Type.CARD_PLAYED or event.type == GameEvent.Type.INFRASTRUCTURE_PLAYED) and event.player == 0:
			_hover_quiet_uid = event.card
			if _hovered_view != null and is_instance_valid(_hovered_view) and _hovered_view.instance_uid == event.card:
				_hovered_view = null
				hud.hide_preview()
		hud.on_event(event)
		battle_log.add_event(event)
		_refresh_piles()
		if event.type == GameEvent.Type.RULE_FIRED:
			_show_rule_fired(event)
		if event.type == GameEvent.Type.SCRIPT_TRIGGERED:
			await _show_script_event(event)
		elif event.type == GameEvent.Type.SCRIPT_WARNING and script_banner != null:
			script_banner.warn(event.detail)
		if event.type == GameEvent.Type.COMBAT_FOGGED:
			# Dec 9 night (Part B2): said on the banner, so nobody wonders why the attack did nothing
			hud.show_banner("No combat damage this turn", UIStyle.PARCHMENT, 0.9)
		if event.type == GameEvent.Type.HAND_REVEALED and event.player == 0:
			# Fable Nov 24 (Part 5, Signal Reader): the opponent's hand as the actual cards, enlarged over the middle of the screen,
			# closed with a click (it was a list of names on the banner; the battle log still keeps the names)
			_show_hand_reveal(game.last_revealed_hand)
		await board.present(event)
		if tutorial != null:
			tutorial.on_battle_event(event)
	await board.flush_center()


func _ai_step() -> void:
	await get_tree().create_timer(0.35 / board.speed, false).timeout
	# Battle AI upgrade, Part 4: a decision that takes a while (a boss planning a full board) is named before the search runs, so
	# the screen never just stalls; the search itself is time-boxed (AIPersonality.time_budget_ms).
	if ai.last_think_ms > 150.0 and game.in_main_phase():
		hud.announce("%s is thinking..." % context.enemy_name, 0.6 / board.speed)
		await get_tree().process_frame
	var action: GameAction = ai.choose_action(game)
	# Nov 18 day (Part 2.1): no banner in the middle of the board when the computer acts (the owner: "Cave Scavenger plays Feastforge").
	# The card's own fly-in shows what was played and the battle log keeps the record; combat declarations keep a short beat so the
	# attackers and blocks can be seen before damage lands.
	if action.type == GameAction.Type.DECLARE_ATTACKERS or action.type == GameAction.Type.DECLARE_BLOCKERS:
		await get_tree().create_timer(0.3 / board.speed, false).timeout
	# Fable Nov 12d: the duel can end while the line is held (auto-win, a concede); a finished game takes no action.
	if game.is_over():
		return
	if not game.apply_action(action):
		if not game.apply_action(GameAction.pass_phase(1)):
			push_error("BattleScreen: AI produced no legal action")
			game.advance_phase()


func _bot_step() -> void:
	await get_tree().create_timer(0.12 / board.speed, false).timeout
	var action: GameAction = human_bot.choose_action(game)
	if not game.apply_action(action):
		game.apply_action(GameAction.pass_phase(0))


## Skips decisions that have no choices (no possible attackers, no possible blockers).
func _auto_pass_if_pointless() -> bool:
	if game.stage != GameState.Stage.PLAYING or game.pending_toss > 0 or not game.peek_requests.is_empty() or not game.choice_requests.is_empty():
		return false
	if game.phase != GameState.Phase.COMBAT:
		if _fast_end_turn and game.active == 0 and game.phase != GameState.Phase.END:
			game.apply_action(GameAction.pass_phase(0))
			return true
		if should_auto_end_turn():
			# Dec 5 night (Part D4): never at once - a short visible countdown with a Cancel; the turn stays yours until it runs out
			_start_auto_end_countdown()
		else:
			_stop_auto_end_countdown()
		return false
	if game.combat_step == GameState.CombatStep.DECLARE_ATTACKERS and game.active == 0:
		if game.possible_attackers(0).is_empty() or _fast_end_turn:
			game.apply_action(GameAction.pass_phase(0))
			return true
	if game.combat_step == GameState.CombatStep.DECLARE_BLOCKERS and game.awaiting_player() == 0:
		if not _any_block_possible():
			game.apply_action(GameAction.pass_phase(0))
			return true
	return false


## Overnight Oct 18, Part 7 (Settings > Battle > Auto-end turn, off by default): in your main phase with no card, ability or attack left,
## the turn ends by itself. Items never hold it open (an item is always "usable"). Never during the guided first battles or for bots.
func should_auto_end_turn() -> bool:
	if not Settings.auto_end_turn or human_bot != null or game.active != 0 or game.awaiting_player() != 0 or not game.in_main_phase():
		return false
	if tutorial != null and tutorial.blocks_turn_end():
		return false
	if game.phase == GameState.Phase.MAIN1 and not game.possible_attackers(0).is_empty():
		return false
	var moves: Vector2i = _moves_left(true)
	return moves.x + moves.y == 0


## Dec 5 night (Part D4): the auto-end countdown. Shown above the End Turn button: "Nothing left to play - ending your turn in 3",
## with Cancel. Anything that gives the player a move again stops it; Cancel keeps the turn open until the next turn.
const AUTO_END_SECONDS: int = 3
var _auto_end_panel: PanelContainer
var _auto_end_label: Label
var _auto_end_left: int = 0
var _auto_end_running: bool = false
## The turn the player cancelled the countdown on (no second countdown that turn).
var _auto_end_cancelled_turn: int = -1


func _start_auto_end_countdown() -> void:
	if _auto_end_running or _auto_end_cancelled_turn == game.turn:
		return
	_auto_end_running = true
	_auto_end_left = AUTO_END_SECONDS
	if _auto_end_panel == null:
		_auto_end_panel = PanelContainer.new()
		_auto_end_panel.name = "AutoEndCountdown"
		_auto_end_panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.05, 0.03, 0.08, 0.92), UIStyle.GOLD, 2, 10))
		var row: HBoxContainer = UIKit.hbox(14)
		_auto_end_panel.add_child(row)
		_auto_end_label = UIKit.label("", &"", 22, UIStyle.PARCHMENT)
		_auto_end_label.name = "AutoEndText"
		row.add_child(_auto_end_label)
		var cancel: FancyButton = FancyButton.make("Cancel", &"", Vector2(130, 44))
		cancel.name = "AutoEndCancel"
		cancel.pressed.connect(cancel_auto_end)
		row.add_child(cancel)
		_overlay_layer.add_child(_auto_end_panel)
		_auto_end_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		_auto_end_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		_auto_end_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_auto_end_panel.offset_right = -40
		_auto_end_panel.offset_bottom = -170
	_auto_end_panel.visible = true
	_tick_auto_end()


func _tick_auto_end() -> void:
	while _auto_end_running and _auto_end_left > 0:
		_auto_end_label.text = "Nothing left to play - ending your turn in %d" % _auto_end_left
		await get_tree().create_timer(1.0, false).timeout
		if not _auto_end_running:
			return
		_auto_end_left -= 1
	if not _auto_end_running:
		return
	_stop_auto_end_countdown()
	# the board may have changed meanwhile (an item, a hover that played nothing): end only if there is still nothing to do
	if busy or not (mode == Mode.MAIN or mode == Mode.ATTACK) or not should_auto_end_turn():
		return
	_fast_end_turn = true
	auto_ended_turns += 1
	Audio.sfx(&"turn_end")
	_clear_selection_state()
	_submit(GameAction.pass_phase(0))


func _stop_auto_end_countdown() -> void:
	_auto_end_running = false
	if _auto_end_panel != null:
		_auto_end_panel.visible = false


## The countdown's Cancel: the turn stays open, and no second countdown starts this turn.
func cancel_auto_end() -> void:
	_auto_end_cancelled_turn = game.turn
	_stop_auto_end_countdown()


## True while the countdown is showing (tests).
func auto_end_counting() -> bool:
	return _auto_end_running


func _any_block_possible() -> bool:
	for attacker_uid: int in game.attackers:
		var attacker: CardInstance = game.find_permanent(attacker_uid)
		for blocker: CardInstance in game.possible_blockers(0):
			if attacker != null and CombatResolver.can_block(game, attacker, blocker):
				return true
	return false


func _submit(action: GameAction) -> void:
	if busy:
		return
	_close_hand_reveal()  # a seat played by a bot never clicks: the revealed hand goes away with the next action
	if not game.apply_action(action):
		Audio.sfx(&"ui_error")
		_toast("That is not allowed right now")
		return
	_clear_selection_state()
	_drive()


func _clear_selection_state() -> void:
	_selected_attackers.clear()
	_block_assign.clear()
	_block_pick = 0
	_discard_selection.clear()
	_target_source = 0
	_target_options.clear()
	board.attacking.clear()
	board.blockers.clear()
	board.drag_uid = 0
	_dragging = false
	fx.clear_arrows()
	hud.set_portrait_targets(false, false)
	_sync_pile_viewer()


# ---- Human decision modes ---------------------------------------------------------------


func _enter_human_mode() -> void:
	if game.active != 0 or game.phase == GameState.Phase.COMBAT and game.combat_step == GameState.CombatStep.DECLARE_BLOCKERS:
		# Blocking on the opponent's turn is a real decision; don't fast-forward past it.
		_fast_end_turn = false
	if game.stage == GameState.Stage.MULLIGAN:
		mode = Mode.MULLIGAN
		_show_mulligan()
	elif not game.choice_requests.is_empty():
		mode = Mode.CHOICE
		_fast_end_turn = false
		_show_choice()
	elif not game.peek_requests.is_empty():
		mode = Mode.PEEK
		_fast_end_turn = false
		_show_peek()
	elif game.pending_toss > 0:
		mode = Mode.TOSS
		_fast_end_turn = false
	elif game.phase == GameState.Phase.COMBAT and game.combat_step == GameState.CombatStep.DECLARE_ATTACKERS:
		mode = Mode.ATTACK
	elif game.phase == GameState.Phase.COMBAT and game.combat_step == GameState.CombatStep.DECLARE_BLOCKERS:
		mode = Mode.BLOCK
	else:
		mode = Mode.MAIN
	_refresh_ui()
	if tutorial != null:
		tutorial.on_mode_changed(mode)
	if _flag("shot_mode"):
		pass


func _refresh_ui() -> void:
	_show_toss_banner(mode == Mode.TOSS and game != null and game.pending_toss > 0)
	var glows: Dictionary = {}
	var primary: String = ""
	var primary_enabled: bool = true
	var end_visible: bool = false
	var prompt: String = ""
	match mode:
		Mode.WAITING:
			primary = "Enemy turn" if game.active == 1 else "..."
			primary_enabled = false
			prompt = "[color=#a89bb5]The opponent is thinking...[/color]" if game.active == 1 else ""
		Mode.MAIN:
			var hand: Array[CardInstance] = game.players[0].hand
			for card: CardInstance in hand:
				if _is_playable(card):
					glows[card.uid] = CardView.Glow.PLAYABLE
			for card: CardInstance in game.players[0].field + game.players[0].infrastructure:
				if _usable_ability(card) >= 0 or not _usable_abilities(card).is_empty():
					glows[card.uid] = CardView.Glow.PLAYABLE
			primary = "To Combat" if game.phase == GameState.Phase.MAIN1 else "End Turn"
			end_visible = game.phase == GameState.Phase.MAIN1
			prompt = "[b]Your main phase[/b]\nPlay an infrastructure, then units and spells. " + _how("Click a card, or drag it onto the table.", "Pick a card with {confirm}.")
			if game.phase == GameState.Phase.MAIN2:
				prompt = "[b]Second main phase[/b]\nPlay anything you held back, then end your turn."
		Mode.ATTACK:
			for card: CardInstance in game.possible_attackers(0):
				glows[card.uid] = CardView.Glow.PLAYABLE
			for uid: int in _selected_attackers:
				glows[uid] = CardView.Glow.SELECTED
			var count: int = _selected_attackers.size()
			primary = "Attack with %d" % count if count > 0 else "No Attack"
			end_visible = true
			prompt = "[b]Choose attackers[/b]\n" + _how("Click your units to send them into battle.", "Pick your units with {confirm} to send them into battle.")
		Mode.BLOCK:
			for attacker_uid: int in game.attackers:
				glows[attacker_uid] = CardView.Glow.ATTACK
			for blocker: CardInstance in game.possible_blockers(0):
				glows[blocker.uid] = CardView.Glow.PLAYABLE
			for blocker_uid: Variant in _block_assign.values():
				glows[int(blocker_uid)] = CardView.Glow.BLOCK
			if _block_pick != 0:
				glows[_block_pick] = CardView.Glow.SELECTED
			var blocks: int = _block_assign.size()
			primary = "Confirm Blocks (%d)" % blocks if blocks > 0 else "No Blocks"
			prompt = "[b]Block![/b]\n" + _how("Click one of your units, then the attacker it should block.", "Pick one of your units with {confirm}, then the attacker it should block.")
		Mode.TOSS:
			for card: CardInstance in game.players[0].hand:
				glows[card.uid] = CardView.Glow.TARGET if _discard_selection.has(card.uid) else CardView.Glow.PLAYABLE
			primary = "Toss (%d/%d)" % [_discard_selection.size(), game.pending_toss]
			primary_enabled = _discard_selection.size() == game.pending_toss
			prompt = "[b]Too many cards[/b]\nChoose %d card%s to toss." % [game.pending_toss, "" if game.pending_toss == 1 else "s"]
		Mode.TARGETING:
			for uid: int in _target_options:
				if uid > 0:
					glows[uid] = CardView.Glow.TARGET
			glows[_target_source] = CardView.Glow.SELECTED
			primary = "Cancel"
			prompt = "[b]Choose a target[/b]\n" + _how("Click a highlighted target. Right-click to cancel.", "Pick a highlighted target with {confirm}. {back} cancels.")
			if _chain_active and _chain_pos < _chain_steps.size():
				var step: Dictionary = _chain_steps[_chain_pos]
				prompt = str(step["prompt"])
				for picked_uid: int in step["picked"] as Array[int]:
					glows[picked_uid] = CardView.Glow.SELECTED
				if str(step["kind"]) == "multi":
					primary = "Done (%d/%d)" % [(step["picked"] as Array[int]).size(), int(step["max"])]
		Mode.MULLIGAN:
			primary = "..."
			primary_enabled = false
			prompt = "[b]Opening hand[/b]\nKeep it, or take your free mulligan."
		Mode.PEEK:
			primary = "..."
			primary_enabled = false
			prompt = "[b]Peek[/b]\nTop or Bottom for each card, then Done."
		Mode.CHOICE:
			primary = "..."
			primary_enabled = false
			if not game.choice_requests.is_empty():
				var request: Dictionary = game.choice_requests[0]
				for uid: int in request["options"] as Array[int]:
					if board.views.has(uid):
						glows[uid] = CardView.Glow.TARGET
				if int(request.get("source", 0)) != 0 and board.views.has(int(request["source"])):
					glows[int(request["source"])] = CardView.Glow.SELECTED
				prompt = "[b]Your choice[/b]\n" + str(request.get("prompt", ""))
		Mode.OVER:
			primary = "..."
			primary_enabled = false
	board.set_glows(glows)
	board.set_dims(_dims())
	_refresh_combat_preview()
	if _hovered_view != null and is_instance_valid(_hovered_view):
		hud.refresh_preview_note(_hover_note(_hovered_view))
	if primary_enabled and _SPACE_ADVANCE_MODES.has(mode):
		primary += "  [%s]" % Keybinds.first_key(&"battle_advance")
	hud.primary_button.text = primary
	hud.fit_primary()
	hud.primary_button.disabled = not primary_enabled
	# Fresh eyes round 2 (Oct 31): a gold button reading "..." (the mulligan, the end of the fight) read as broken; it is hidden while it has nothing to say.
	hud.primary_button.visible = primary != "..."
	hud.end_turn_button.visible = end_visible
	hud.attack_all_button.visible = mode == Mode.ATTACK
	hud.set_prompt(prompt)
	UiSkin.set_targeting(mode == Mode.TARGETING)
	_sync_pile_viewer()
	_update_arrows()


## Controller support (Oct 26): the instruction in mouse words, or in controller words while a pad is in use.
static func _how(mouse_words: String, pad_words: String) -> String:
	return PromptText.render(pad_words) if InputDevice.using_pad() else mouse_words


func _is_playable(card: CardInstance) -> bool:
	if card.data.is_infrastructure():
		return game.can_play_infrastructure(0, card.uid)
	return game.can_play_card(0, card.uid)


## Battle feel, Part A: which cards are shown dimmed. Your hand cards you can't play right now (in every mode but the
## mulligan and the toss), and while choosing a target every card that is not a legal target.
func _dims() -> Dictionary:
	var dims: Dictionary = {}
	if mode == Mode.TARGETING:
		for uid: int in board.views.keys():
			if not _target_options.has(uid) and uid != _target_source:
				dims[uid] = true
		return dims
	if mode in [Mode.MAIN, Mode.ATTACK, Mode.BLOCK, Mode.WAITING]:
		for card: CardInstance in game.players[0].hand:
			if mode != Mode.MAIN or not _is_playable(card):
				dims[card.uid] = true
	elif mode != Mode.OVER:
		# Dec 13 (Part B): a card the Path trial bars stays dimmed in every other mode too (the mulligan, the toss at the hand limit, a peek)
		for card: CardInstance in game.players[0].hand:
			if game.path_barred(0, card.data):
				dims[card.uid] = true
	return dims


## Battle feel, Part A: the live combat preview while you choose attackers (assuming no blocks) or blockers.
func _refresh_combat_preview() -> void:
	if mode == Mode.ATTACK and not _selected_attackers.is_empty():
		board.show_combat_preview(CombatPreview.predict(game, 0, _selected_attackers, {}), "if unblocked")
	elif mode == Mode.BLOCK:
		board.show_combat_preview(CombatPreview.predict(game, 0, [] as Array[int], _block_assign))
	elif mode == Mode.TARGETING:
		_aim_ref = AIM_STALE  # recomputed next frame for whatever is under the aim
	else:
		board.clear_combat_preview()


## The play a hand card's decision chain would submit if `ref` were its last pick (null when the chain is not on its last single-target step
## or is not playing a hand card: an ability's chain, a multi-pick, an X still to choose).
func _chain_preview_action(ref: int) -> GameAction:
	if _chain_pos != _chain_steps.size() - 1 or game.players[0].find_hand(_chain_source) == null:
		return null
	var step: Dictionary = _chain_steps[_chain_pos]
	if str(step.get("role", "")) != "target" or str(step.get("kind", "")) == "multi":
		return null
	var targets: Array[int] = []
	var picks: Array[int] = []
	var amount: int = -1
	for index: int in range(_chain_pos):
		var earlier: Dictionary = _chain_steps[index]
		match str(earlier.get("role", "")):
			"target":
				targets.append_array(earlier["picked"] as Array[int])
			"pick":
				picks.append_array(earlier["picked"] as Array[int])
			"x":
				if not bool(earlier.get("amount", false)):
					return null
				amount = int(earlier["value"])  # Dec 3 (Part A2): the aim preview counts the amount just picked
	targets.append(ref)
	var action: GameAction = GameAction.play_card(0, _chain_source, targets[0])
	action.targets = targets
	action.picks = picks
	action.amount = amount
	return action


## Overnight Oct 30-31, Part 4: while aiming a card, an ability or a Resource, the result of THAT action on the target under the aim
## (CombatPreview.predict_action: damage and HP left, a skull, new stats, -N HP and LETHAL on a plate). Only the player's own action.
func _refresh_aim_preview(ref: int) -> void:
	if ref == _aim_ref:
		return
	_aim_ref = ref
	var action: GameAction = null
	if ref != 0 and _chain_active:
		action = _chain_preview_action(ref)
	elif ref != 0 and _pending_item == null:
		match _target_action:
			GameAction.Type.PLAY:
				action = GameAction.play_card(0, _target_source, ref)
			GameAction.Type.ACTIVATE:
				action = GameAction.activate(0, _target_source, _target_ability, ref)
			GameAction.Type.USE_RESOURCE:
				action = GameAction.use_resource(0, _target_ability as ResourceKind.Kind, ref)
	if action == null:
		board.clear_combat_preview()
		return
	board.show_combat_preview(CombatPreview.predict_action(game, 0, action))


## The short line on the hover preview of your hand card that can't be played now ("" when it can, or is not yours).
func _hover_note(view: CardView) -> String:
	if bool(view.get_meta("trap_peek", false)):
		return "Set face down - only you can read it."
	var card: CardInstance = game.players[0].find_hand(view.instance_uid)
	if card == null or mode == Mode.OVER:
		return ""
	if mode == Mode.MULLIGAN or mode == Mode.TOSS or mode == Mode.PEEK:
		# Dec 13 (Part B): a Path trial's bar is said in the mulligan and the toss too (it tells which cards to let go)
		return GameState.path_barred_text(game.only_path(0)) if game.path_barred(0, card.data) else ""
	return game.why_not_playable(0, card.uid)  # Dec 5 night (Part D4): every reason, from the rules engine itself


## Index of the first activated ability the player can use on this permanent, or -1.
func _usable_ability(card: CardInstance) -> int:
	for index: int in range(card.data.effects.size()):
		if card.data.effects[index].trigger == CardEnums.Trigger.ACTIVATED and game.can_activate(0, card.uid, index):
			return index
	return -1


func _update_arrows() -> void:
	var arrows: Array[Dictionary] = []
	if mode == Mode.ATTACK:
		for uid: int in _selected_attackers:
			var to: Vector2 = hud.portrait_center(1)
			arrows.append({"from": board.center_of(uid), "to": to, "color": Color("ff9c4a")})
	elif mode == Mode.BLOCK:
		for attacker_uid: Variant in _block_assign.keys():
			arrows.append({"from": board.center_of(int(_block_assign[attacker_uid])), "to": board.center_of(int(attacker_uid)), "color": Color("6ab8ff")})
	fx.set_arrows(arrows)


func _process(_delta: float) -> void:
	_update_hurry()
	if _hovered_view != null and is_instance_valid(_hovered_view) and mode != Mode.TARGETING and UiCover.is_covered(_hovered_view):
		board._on_unhover(_hovered_view)  # Dec 6 (Part A): a dialog opened over the hovered card: its hover box and raise go
	if mode == Mode.TARGETING:
		# The line runs from the card (or your plate, for items and resources) and snaps onto a legal target under the mouse.
		var aim: Vector2 = get_global_mouse_position()
		var on_target: bool = false
		var pad_aim: Variant = pad.aim_point() if pad != null else null
		if pad_aim != null:
			aim = pad_aim as Vector2
		if _hovered_view != null and _target_options.has(_hovered_view.instance_uid):
			aim = board.center_of(_hovered_view.instance_uid)
			on_target = true
		for index: int in range(2):
			if hud.portrait_rect(index).has_point(aim) and _target_options.has(Targets.player(index)):
				aim = hud.portrait_center(index)
				on_target = true
		var aimed: int = 0
		if _hovered_view != null and _target_options.has(_hovered_view.instance_uid):
			aimed = _hovered_view.instance_uid
		for index: int in range(2):
			if hud.portrait_rect(index).has_point(aim) and _target_options.has(Targets.player(index)):
				aimed = Targets.player(index)
		_refresh_aim_preview(aimed)
		var from: Vector2 = board.center_of(_target_source) if _target_source != 0 else hud.portrait_center(0)
		var arrows: Array[Dictionary] = [{"from": from, "to": aim, "color": Color("ff3a3a") if on_target else Color("ff8a7a")}]
		fx.set_arrows(arrows)
	if _dragging and board.drag_uid != 0:
		board.drag_center = get_global_mouse_position()
		board.layout(false)


# ---- Button handlers --------------------------------------------------------------------


func _on_primary() -> void:
	if busy or _confirm_open:
		return
	match mode:
		Mode.MAIN:
			if _tutorial_holds_turn():
				return
			if game.phase == GameState.Phase.MAIN2:
				_confirm_end_turn(func() -> void: _submit(GameAction.pass_phase(0)))
			else:
				_submit(GameAction.pass_phase(0))
		Mode.ATTACK:
			var action: GameAction = GameAction.make(GameAction.Type.DECLARE_ATTACKERS, 0)
			for uid: int in _selected_attackers:
				action.uids.append(uid)
			_submit(action)
		Mode.BLOCK:
			var action: GameAction = GameAction.make(GameAction.Type.DECLARE_BLOCKERS, 0)
			action.blocks = _block_assign.duplicate()
			_submit(action)
		Mode.TOSS:
			var action: GameAction = GameAction.make(GameAction.Type.TOSS, 0)
			for uid: int in _discard_selection:
				action.uids.append(uid)
			_submit(action)
		Mode.TARGETING:
			if _chain_active and _chain_pos < _chain_steps.size() and str(_chain_steps[_chain_pos]["kind"]) == "multi":
				_chain_advance()
			else:
				_cancel_targeting()


func _on_end_turn() -> void:
	if busy or not (mode == Mode.MAIN or mode == Mode.ATTACK) or _confirm_open:
		return
	if _tutorial_holds_turn():
		return
	_confirm_end_turn(func() -> void:
		Audio.sfx(&"turn_end")
		_fast_end_turn = true
		_clear_selection_state()
		_submit(GameAction.pass_phase(0))
	)


var _confirm_open: bool = false


## Overnight Oct 17, Part 9: the first-battle guide asks the player to spend their Resource before moving on (only while it can be).
func _tutorial_holds_turn() -> bool:
	if tutorial == null or not tutorial.blocks_turn_end():
		return false
	_reject("Spend your Resource first: the guide is waiting for it.")
	return true


## Battle feel, Part B: ending the turn while cards could still be played (in this main phase, or the second one when you end
## it from combat) or abilities used asks first, with "don't ask again" (Settings.confirm_end_turn). Bots never ask.
func _confirm_end_turn(end: Callable) -> void:
	if not Settings.confirm_end_turn or human_bot != null:
		end.call()
		return
	# Overnight Nov 9-10 (RC1 critic #6): with attackers picked, the question is about the attack, not the cards left in hand.
	var picked: int = _selected_attackers.size() if mode == Mode.ATTACK else 0
	var title: String = "End your turn?"
	var message: String = ""
	if picked > 0:
		title = "End the turn without attacking?"
		message = "You have %d attacker%s selected. Ending the turn now cancels the attack. To attack, press \"Attack with %d\" instead." % [picked, "" if picked == 1 else "s", picked]
	else:
		var moves: Vector2i = _moves_left()
		if moves.x + moves.y == 0:
			end.call()
			return
		var parts: PackedStringArray = []
		if moves.x > 0:
			parts.append("play %d card%s" % [moves.x, "" if moves.x == 1 else "s"])
		if moves.y > 0:
			parts.append("use %d abilit%s" % [moves.y, "y" if moves.y == 1 else "ies"])
		# Fable pass Nov 10 (Part 2.4, late critic #5): the same energy count the hand's tooltips use (GameState.energy_available), and when the
		# only card left to play is an Infrastructure, say so (it costs nothing) instead of counting it as "1 card".
		var energy: int = game.energy_available(0)
		if moves.x == 1 and _only_infrastructure_playable():
			parts[0] = "play your Infrastructure (it costs no energy)"
		message = ("You have %d energy left and can still %s this turn." % [energy, " and ".join(parts)]) if energy > 0 else "You can still %s this turn." % " and ".join(parts)
	_confirm_open = true
	var dialog: ConfirmDialog = ConfirmDialog.ask(_overlay_layer, title, message, "End Turn", "Keep playing", false, "Don't ask again")
	dialog.name = "EndTurnConfirm"
	var remember: Callable = func() -> void:
		_confirm_open = false
		if dialog.check != null and dialog.check.button_pressed:
			Settings.confirm_end_turn = false
			Settings.save_settings()
	dialog.confirmed.connect(func() -> void:
		remember.call()
		end.call()
	)
	dialog.cancelled.connect(remember)


## How many hand cards could still be played this turn (on a clone that skips ahead to the second main phase when you are in
## combat) and the abilities you could use now, as (cards, abilities). One infrastructure counts at most once.
## True when the one card that can still be played is an Infrastructure (free) and no other card in hand is castable.
func _only_infrastructure_playable() -> bool:
	if game.active != 0:
		return false
	var trial: GameState = game.clone(false, 1)
	var guard: int = 0
	while not trial.in_main_phase() and trial.active == 0 and guard < 3 and not trial.is_over():
		trial.apply_action(GameAction.pass_phase(0))
		guard += 1
	if not trial.in_main_phase():
		return false
	var infrastructure: bool = false
	for card: CardInstance in trial.players[0].hand:
		if card.data.is_infrastructure():
			infrastructure = infrastructure or trial.can_play_infrastructure(0, card.uid)
		elif trial.can_play_card(0, card.uid):
			return false
	return infrastructure


func _moves_left(any_mode: bool = false) -> Vector2i:
	if game.active != 0 or game.stage != GameState.Stage.PLAYING:
		return Vector2i.ZERO
	var trial: GameState = game.clone(false, 1)
	var guard: int = 0
	while not trial.in_main_phase() and trial.active == 0 and guard < 3 and not trial.is_over():
		trial.apply_action(GameAction.pass_phase(0))
		guard += 1
	if not trial.in_main_phase() or trial.active != 0:
		return Vector2i.ZERO
	var count: int = 0
	var infrastructure: int = 0
	var abilities: int = 0
	for card: CardInstance in trial.players[0].hand:
		if card.data.is_infrastructure():
			infrastructure = 1 if trial.can_play_infrastructure(0, card.uid) else infrastructure
		elif trial.can_play_card(0, card.uid):
			count += 1
	if mode == Mode.MAIN or any_mode:
		for card: CardInstance in game.players[0].field + game.players[0].infrastructure:
			if _usable_ability(card) >= 0 or not _usable_abilities(card).is_empty():
				abilities += 1
	return Vector2i(count + infrastructure, abilities)


## Battle feel (overnight Oct 28-29, Part 4): holding Space / the advance button while the board is busy (animations, the enemy's turn)
## runs every effect HURRY_FACTOR times faster; letting go returns to the chosen speed. Skips nothing the rules do, only the waiting.
const HURRY_FACTOR: float = 3.0
var _hurrying: bool = false


func _update_hurry() -> void:
	if _flag("fast") or board == null:
		return
	var want: bool = busy and Input.is_action_pressed(&"battle_advance")
	if want == _hurrying:
		return
	_hurrying = want
	board.speed = Settings.battle_speed_scale() * (HURRY_FACTOR if want else 1.0)


func _on_speed_pressed() -> void:
	Settings.battle_speed = (Settings.battle_speed + 1) % Settings.BATTLE_SPEEDS.size()
	Settings.save_settings()
	if not _flag("fast"):
		board.speed = Settings.battle_speed_scale()
	hud.set_speed_label()
	Audio.sfx(&"ui_tick")


## The opponent's move in words ("" for passes and other bookkeeping). Nov 18 day: no longer shown as a banner; kept for tools and tests.
func _describe_ai_action(action: GameAction) -> String:
	var who: String = context.enemy_name
	match action.type:
		GameAction.Type.PLAY:
			var card: CardInstance = game.find_card(action.card_uid)
			if card == null:
				return ""
			if card.data.type == CardEnums.CardType.TRAP:
				return "%s sets a trap" % who
			var target: String = ""
			if action.target != 0:
				target = " on %s" % _ref_name(action.target)
			return "%s plays %s%s" % [who, card.data.display_name, target]
		GameAction.Type.PLAY_INFRASTRUCTURE:
			var infra: CardInstance = game.find_card(action.card_uid)
			return "%s plays %s" % [who, infra.data.display_name] if infra != null else ""
		GameAction.Type.ACTIVATE, GameAction.Type.ACTIVATE_ABILITY:
			var source: CardInstance = game.find_card(action.card_uid)
			return "%s uses %s" % [who, source.data.display_name] if source != null else ""
		GameAction.Type.USE_RESOURCE:
			return "%s uses a %s on %s" % [who, ResourceKind.display_name(action.effect_index as ResourceKind.Kind), _ref_name(action.target)]
		GameAction.Type.DECLARE_ATTACKERS:
			if action.uids.is_empty():
				return ""
			var first: CardInstance = game.find_card(action.uids[0])
			var lead: String = first.data.display_name if first != null else "a unit"
			return "%s attacks with %s%s" % [who, lead, "" if action.uids.size() == 1 else " and %d more" % (action.uids.size() - 1)]
		GameAction.Type.DECLARE_BLOCKERS:
			if action.blocks.is_empty():
				return ""
			return "%s blocks with %d unit%s" % [who, action.blocks.size(), "" if action.blocks.size() == 1 else "s"]
	return ""


func _ref_name(ref: int) -> String:
	if Targets.is_player(ref):
		return "you" if Targets.player_index(ref) == 0 else "itself"
	var card: CardInstance = game.find_card(ref)
	return card.data.display_name if card != null else "a card"


# ---- Card interaction -------------------------------------------------------------------


func _on_card_hovered(view: CardView) -> void:
	if UiCover.is_covered(view):
		return  # Dec 6 (Part A): a dialog or pop-up is open over the board: the cards under it stay quiet
	_hovered_view = view
	# Fix pass Nov 7 (item 12, C7 F2): a hand card is read on the raised card itself (shown whole on hover) - no second copy in the left
	# preview (it covered the Battle log and the item slots at 720p). A right-click still opens it there.
	var hand_card: bool = view.get_meta("owner", 0) == 0 and board.zones.get(view.instance_uid) == BattleBoard.Zone.HAND
	if not hand_card:
		if view.instance_uid == _hover_quiet_uid:
			return  # Import Nov 8: the card just played under the cursor stays quiet until the cursor leaves it
		hud.show_preview(view, _hover_note(view))
	else:
		hud.hide_preview()
		Audio.sfx(&"card_hover", -3.0)
		# Dec 5 night (Part D4): "Why can't I play this?" - a hand card that can't be played says why, just above the hand
		hud.show_reason(_hover_note(view), view)


## Import Nov 8 (C4b F12): the card just played from under the cursor: no hover box for it until the cursor has left it once.
var _hover_quiet_uid: int = 0


func _on_card_unhovered(view: CardView) -> void:
	if view.instance_uid == _hover_quiet_uid:
		_hover_quiet_uid = 0
	if _hovered_view == view:
		_hovered_view = null
		hud.hide_preview()
		hud.hide_reason()


func _on_card_input(view: CardView, event: InputEvent) -> void:
	if busy:
		return
	var button_event: InputEventMouseButton = event as InputEventMouseButton
	if button_event == null:
		return
	var uid: int = view.instance_uid
	if button_event.button_index == MOUSE_BUTTON_RIGHT and button_event.pressed:
		if mode == Mode.TARGETING:
			_cancel_targeting()
		elif view.data != null:
			# Fable pass Nov 1 (first hour): a right-click inspects any card (a left click plays a hand card); hover inspects too.
			_hovered_view = view
			hud.show_preview(view, _hover_note(view))
		return
	if button_event.button_index != MOUSE_BUTTON_LEFT:
		return
	var zone: int = int(board.zones.get(uid, -1))
	var mine: bool = int(view.get_meta("owner", 0)) == 0
	# Oct 19: a click on a set trap reads it (yours) or names it (the enemy's "Face-down Trap"), like a hover.
	if zone == BattleBoard.Zone.TRAPS and button_event.pressed and mode != Mode.TARGETING:
		_hovered_view = view
		hud.show_preview(view, _hover_note(view))
		return
	match mode:
		Mode.MAIN:
			if zone == BattleBoard.Zone.HAND and mine and button_event.pressed:
				# Fix pass Nov 7 (item 12, C7 F17): a drag starts on the raised card - the fan re-flows on hover, and the press could land on
				# the neighbour that slid under the cursor.
				_press_uid = board.hover_uid if board.hover_uid != 0 and int(board.zones.get(board.hover_uid, -1)) == BattleBoard.Zone.HAND else uid
				_press_pos = get_global_mouse_position()
			elif (zone == BattleBoard.Zone.FIELD or zone == BattleBoard.Zone.INFRASTRUCTURE) and mine and button_event.pressed:
				_try_activate(uid)
			elif (zone == BattleBoard.Zone.RESOURCES or zone == BattleBoard.Zone.TOKENS) and mine and button_event.pressed and view.data != null:
				_on_resource_pressed(view.data.resource_kind as ResourceKind.Kind)
		Mode.ATTACK:
			if button_event.pressed and zone == BattleBoard.Zone.FIELD and mine:
				hud.hide_preview()
				_hovered_view = null
				_toggle_attacker(uid)
		Mode.BLOCK:
			if button_event.pressed and zone == BattleBoard.Zone.FIELD:
				hud.hide_preview()
				_hovered_view = null
				_block_click(uid, mine)
		Mode.TOSS:
			if button_event.pressed and zone == BattleBoard.Zone.HAND and mine:
				_toggle_discard(uid)
		Mode.CHOICE:
			if button_event.pressed and not game.choice_requests.is_empty() and (game.choice_requests[0]["options"] as Array[int]).has(uid):
				_answer_choice(uid)
		Mode.TARGETING:
			if button_event.pressed and _target_options.has(uid):
				_finish_targeting(uid)
			elif button_event.pressed and zone == BattleBoard.Zone.HAND and mine:
				# Overnight Oct 31 - Nov 1 (second-look critic): clicking another card in hand drops the pending target choice and picks
				# that card up instead (only a right-click cancelled, and the player was "trapped in Choose a target").
				_cancel_targeting()
				if mode == Mode.MAIN:
					_press_uid = uid
					_press_pos = get_global_mouse_position()


## Controller support (Oct 26): what a left click on `view` does, for the pad's A (`BattlePad`) - except that a card in hand plays at once
## (no drag): the same rules checks and target choices as a click-and-release.
func pad_click_card(view: CardView) -> void:
	if busy or view == null:
		return
	var uid: int = view.instance_uid
	var zone: int = int(board.zones.get(uid, -1))
	var mine: bool = int(view.get_meta("owner", 0)) == 0
	if zone == BattleBoard.Zone.TRAPS and mode != Mode.TARGETING:
		_hovered_view = view
		hud.show_preview(view, _hover_note(view))
		return
	match mode:
		Mode.MAIN:
			if zone == BattleBoard.Zone.HAND and mine:
				_try_play(uid)
			elif (zone == BattleBoard.Zone.FIELD or zone == BattleBoard.Zone.INFRASTRUCTURE) and mine:
				_try_activate(uid)
			elif (zone == BattleBoard.Zone.RESOURCES or zone == BattleBoard.Zone.TOKENS) and mine and view.data != null:
				_on_resource_pressed(view.data.resource_kind as ResourceKind.Kind)
		Mode.ATTACK:
			if zone == BattleBoard.Zone.FIELD and mine:
				_toggle_attacker(uid)
		Mode.BLOCK:
			if zone == BattleBoard.Zone.FIELD:
				_block_click(uid, mine)
		Mode.TOSS:
			if zone == BattleBoard.Zone.HAND and mine:
				_toggle_discard(uid)
		Mode.CHOICE:
			if not game.choice_requests.is_empty() and (game.choice_requests[0]["options"] as Array[int]).has(uid):
				_answer_choice(uid)
		Mode.TARGETING:
			if _target_options.has(uid):
				_finish_targeting(uid)


func _input(event: InputEvent) -> void:
	# Nov 28 (Part C.1): Escape backs out of a target choice, as the Cancel button and a right click do, and that press is used up, so the
	# pause menu does not open with it (SceneManager opens it from `_unhandled_input`). The controller's B does the same (`BattlePad.back`).
	if event.is_action_pressed(&"pause") and escape_cancels_targeting():
		get_viewport().set_input_as_handled()
		_cancel_targeting()
		return
	# Fable pass Nov 1 (late critic #1): Space, E and Enter also keep the opening hand and press Continue on the result panel (a keyboard
	# player was stuck on both: they were mouse-only).
	if event.is_action_pressed(&"battle_advance") or (UiInput.is_confirm(event) and (mode == Mode.MULLIGAN or mode == Mode.OVER)):
		if busy or _confirm_open:
			return
		if mode == Mode.MULLIGAN and _mulligan_panel != null:
			get_viewport().set_input_as_handled()
			_mulligan_choice(true)
			return
		# Fix pass Nov 7 (item 10, C4b F1): Space tosses the lowest-value cards when the hand is full.
		if mode == Mode.TOSS and event.is_action_pressed(&"battle_advance"):
			get_viewport().set_input_as_handled()
			_auto_toss()
			return
		if mode == Mode.OVER and _result_panel != null:
			get_viewport().set_input_as_handled()
			# Overnight Nov 16 (critic S4, finding 1): on Primm's defeat panel the key presses the button that is lit - "Fight Primm
			# again" unless the player moved to "Leave the castle". It always left, and the castle started over.
			if Session.can_retry_primm(context):
				var leave: Control = _result_panel.find_child("LeaveCastle", true, false) as Control
				if leave != null and leave.has_focus():
					_continue()
				else:
					_retry_primm()
				return
			# Dec 31 (Part E): the same on the first duel's defeat panel - the key presses the lit button ("Try again" at first)
			if Session.can_retry_first_duel(context):
				var leave_cave: Control = _result_panel.find_child("LeaveCave", true, false) as Control
				if leave_cave != null and leave_cave.has_focus():
					_continue()
				else:
					_retry_first_duel()
				return
			_continue()
			return
		if _SPACE_ADVANCE_MODES.has(mode) and not hud.primary_button.disabled and event.is_action_pressed(&"battle_advance"):
			_on_primary()
		return
	if event.is_action_pressed(&"battle_end_turn"):
		_on_end_turn()
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion != null and _press_uid != 0 and mode == Mode.MAIN and not _dragging:
		if (get_global_mouse_position() - _press_pos).length() > DRAG_START_DISTANCE:
			_dragging = true
			Audio.sfx(&"card_pickup")
			board.drag_uid = _press_uid
			board.hover_uid = 0
			hud.hide_preview()
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null:
		return
	if button.button_index == MOUSE_BUTTON_LEFT and not button.pressed and _press_uid != 0:
		var uid: int = _press_uid
		var was_dragging: bool = _dragging
		var drop_y: float = get_global_mouse_position().y
		_press_uid = 0
		_dragging = false
		board.drag_uid = 0
		board.layout()
		if mode == Mode.MAIN and (not was_dragging or drop_y < PLAY_LINE_Y):
			_try_play(uid)
	elif button.button_index == MOUSE_BUTTON_LEFT and button.pressed and mode == Mode.TARGETING and not busy:
		# Fable Nov 21 (Part 2.1): the click's own position (not the cursor's, which can differ for injected or touch input), and a click
		# that chose a portrait is used up, so it cannot also land on whatever lies under the portrait
		var local_click: InputEventMouseButton = make_input_local(button) as InputEventMouseButton
		if _click_portrait_target(get_global_transform() * local_click.position):
			get_viewport().set_input_as_handled()
	elif button.button_index == MOUSE_BUTTON_RIGHT and button.pressed and mode == Mode.TARGETING:
		_cancel_targeting()


func _try_play(uid: int) -> void:
	var card: CardInstance = game.players[0].find_hand(uid)
	if card == null:
		return
	if card.data.is_infrastructure():
		if game.can_play_infrastructure(0, uid):
			_submit(GameAction.play_infrastructure(0, uid))
		else:
			board.refuse_shake(uid)
			_reject(game.why_not_playable(0, uid))  # Dec 5 night (Part D4): the one reason text, shared with the hover
		return
	if not game.can_play_card(0, uid):
		board.refuse_shake(uid)
		_reject(game.why_not_playable(0, uid))
		return
	var steps: Array[Dictionary] = _play_steps(card)
	if steps.is_empty():
		var effect: EffectData = _target_effect(card.data)
		if effect != null:
			var options: Array[int] = game.legal_targets(0, effect, uid)
			if not options.is_empty():
				_begin_targeting(uid, options, GameAction.Type.PLAY, 0)
				return
		_submit(GameAction.play_card(0, uid))
		return
	_start_chain(uid, steps, func(result: Dictionary) -> void:
		var chosen: Array[int] = result["targets"] as Array[int]
		var action: GameAction = GameAction.play_card(0, uid, chosen[0] if not chosen.is_empty() else 0)
		action.targets = chosen
		action.picks = result["picks"] as Array[int]
		action.amount = int(result.get("amount", -1))  # Dec 3 (Part A2): the amount picked for "use any number of ..."
		_submit(action)
	)


## The choices the player makes when playing a card. Fable Nov 21 (Part 2.1): the units it destroys or the tokens it uses as an additional
## cost come FIRST, then its declared targets. (Dead Weight asked "Choose a target" first: the player clicked the unit they meant to
## sacrifice, which made that unit the target of the damage, and never got to aim at the opponent.) A unit destroyed as the cost is not
## offered as a target afterwards.
func _play_steps(card: CardInstance) -> Array[Dictionary]:
	var steps: Array[Dictionary] = []
	var ctx: AbilityContext = game.play_context(0, card)
	var forced: Array[int] = []
	for cost: CardAbility.Cost in game.play_costs_of(card.data):
		var pick_step: Dictionary = _cost_pick_step(ctx, cost)
		if not pick_step.is_empty():
			steps.append(pick_step)
		else:
			forced.append_array(_forced_cost_picks(ctx, cost))
	var amount_step: Dictionary = _amount_step(card)
	if not amount_step.is_empty():
		steps.append(amount_step)
	var ability: CardAbility = game.play_ability_of(card.data)
	if ability != null:
		for index: int in range(ability.targets.size()):
			var decl: CardAbility.TargetDecl = ability.targets[index]
			var options: Array[int] = _without(game.legal_play_targets(0, card.uid, index), forced)
			if options.is_empty():
				continue
			steps.append(_target_step(decl, options))
	return steps


## Dec 3 (Part A2): a card that enters and "uses any number of" a resource (Sir Loin, Mount Trashmore) asks how many BEFORE it is
## played, so Cancel takes the whole play back. No step when the player has none of that resource (the amount can only be 0).
func _amount_step(card: CardInstance) -> Dictionary:
	if card.data.type == CardEnums.CardType.SPELL:
		return {}
	var found: Dictionary = AmountPolicy.spec(card.data)
	if found.is_empty() or bool(found["x"]):
		return {}
	var ability: CardAbility = card.data.abilities()[int(found["ability"])]
	if ability.kind != CardAbility.Kind.ENTER:
		return {}
	var kind: ResourceKind.Kind = int(found["kind"]) as ResourceKind.Kind
	var most: int = AmountPolicy.available(game, 0, kind)
	if most <= 0:
		return {}
	return {"role": "x", "kind": "x", "amount": true, "min": 0, "max": most, "value": most, "picked": [] as Array[int],
		"title": card.data.display_name, "resource": int(kind), "ability": ability}


## The units a "destroy a unit you control" cost takes with no choice left to the player (as many candidates as the cost needs, or fewer).
func _forced_cost_picks(ctx: AbilityContext, cost: CardAbility.Cost) -> Array[int]:
	var result: Array[int] = []
	if cost.kind != "destroy":
		return result
	var options: Array[CardInstance] = AbilityRunner.destroy_cost_options(ctx, cost)
	if options.size() <= cost.count:
		for card: CardInstance in options:
			result.append(card.uid)
	return result


static func _without(options: Array[int], taken: Array[int]) -> Array[int]:
	var result: Array[int] = []
	for ref: int in options:
		if not taken.has(ref):
			result.append(ref)
	return result


func _target_step(decl: CardAbility.TargetDecl, options: Array[int]) -> Dictionary:
	var many: bool = decl.max_count > 1
	var text: String = "Choose up to %d targets" % decl.max_count if many else "Choose a target"
	# Fable Nov 21 (Part 2.1): the prompt says what is being chosen - one of your own units, or a unit / the opponent
	var own_only: bool = decl.spec != null and decl.spec.side == "mine" and not decl.spec.includes_players()
	var opponent_too: bool = options.has(Targets.player(1))
	if not many and own_only:
		text = "Choose one of your units"
	elif not many and opponent_too:
		text = "Choose a target: a unit or the opponent"
	var mouse_words: String = "Click a highlighted target. Right-click to cancel."
	var pad_words: String = "Pick a highlighted target with {confirm}. {back} cancels."
	if opponent_too:
		mouse_words = "Click a unit or the opponent's portrait. Right-click cancels."
		pad_words = "Pick a unit or the opponent's portrait with {confirm}. {back} cancels."
	return {"role": "target", "kind": "multi" if many else "ref", "options": options, "max": decl.max_count, "prompt": ("[b]%s[/b]\n" % text) + _how(mouse_words, pad_words), "picked": [] as Array[int]}


## A "destroy a unit you control" / "use a token" cost: the player chooses which.
func _cost_pick_step(ctx: AbilityContext, cost: CardAbility.Cost) -> Dictionary:
	var options: Array[int] = []
	if cost.kind == "destroy":
		for card: CardInstance in AbilityRunner.destroy_cost_options(ctx, cost):
			options.append(card.uid)
	elif cost.kind == "use_token":
		for card: CardInstance in AbilityRunner.token_cost_options(ctx):
			if not card.data.is_resource() and not card.data.is_table_token():
				options.append(card.uid)
	if options.is_empty() or (options.size() <= cost.count and cost.kind == "destroy"):
		return {}
	var wording: String = "Choose the unit to destroy" if cost.kind == "destroy" else "Choose the token to use"
	if cost.kind == "destroy" and cost.count > 1:
		wording = "Choose %d units to destroy" % cost.count
	return {"role": "pick", "kind": "multi" if cost.count > 1 else "ref", "options": options, "max": cost.count, "prompt": ("[b]%s[/b]\nThis is the cost, paid first. " % wording) + _how("Right-click to cancel.", "{back} cancels."), "picked": [] as Array[int]}


func _target_effect(data: CardData) -> EffectData:
	for effect: EffectData in data.effects:
		if effect.trigger == CardEnums.Trigger.ON_ENTER and effect.needs_chosen_target():
			return effect
	return null


# ---- Decision chains (Brief 14) --------------------------------------------------------------


## Walks the player through `steps` (targets, cost picks, X) and then calls `done` with {"targets", "picks", "x"}.
func _start_chain(source_uid: int, steps: Array[Dictionary], done: Callable) -> void:
	_chain_steps = steps
	_chain_pos = 0
	_chain_active = true
	_chain_source = source_uid
	_chain_done = done
	_chain_enter_step()


func _chain_enter_step() -> void:
	var step: Dictionary = _chain_steps[_chain_pos]
	if str(step["kind"]) == "x":
		_show_x_dialog(step)
		return
	var options: Array[int] = step["options"] as Array[int]
	if str(step["role"]) == "target":
		# Fable Nov 21 (Part 2.1): whatever an earlier step chose to destroy as the cost is no target any more
		var taken: Array[int] = []
		for earlier: int in range(_chain_pos):
			if str(_chain_steps[earlier]["role"]) == "pick":
				taken.append_array(_chain_steps[earlier]["picked"] as Array[int])
		options = _without(options, taken)
		if options.is_empty():
			_chain_advance()
			return
	_begin_targeting(_chain_source, options, GameAction.Type.PLAY, 0)
	_chain_active = true


func _chain_pick(ref: int) -> void:
	var step: Dictionary = _chain_steps[_chain_pos]
	var picked: Array[int] = step["picked"] as Array[int]
	if str(step["kind"]) == "multi":
		if picked.has(ref):
			picked.erase(ref)
		elif picked.size() < int(step["max"]):
			picked.append(ref)
		if picked.size() >= int(step["max"]):
			_chain_advance()
		else:
			_refresh_ui()
		return
	picked.append(ref)
	_chain_advance()


func _chain_advance() -> void:
	_chain_pos += 1
	if _chain_pos < _chain_steps.size():
		_chain_enter_step()
		return
	var result: Dictionary = {"targets": [] as Array[int], "picks": [] as Array[int], "x": 0}
	for step: Dictionary in _chain_steps:
		match str(step["role"]):
			"target":
				(result["targets"] as Array[int]).append_array(step["picked"] as Array[int])
			"pick":
				(result["picks"] as Array[int]).append_array(step["picked"] as Array[int])
			"x":
				if bool(step.get("amount", false)):
					result["amount"] = int(step["value"])
				else:
					result["x"] = int(step["value"])
	var done: Callable = _chain_done
	_chain_reset()
	_clear_selection_state()
	mode = Mode.MAIN
	done.call(result)


func _chain_reset() -> void:
	_chain_steps = []
	_chain_pos = 0
	_chain_active = false
	_chain_done = Callable()


## The open "how many?" pop-up (Dec 3, Part A2), or null.
var amount_picker: AmountPicker = null


## "Use X Ingredients" and "use any number of ...": the player picks the amount (`AmountPicker`: - and +, a slider, the effect in
## words). X runs from 1, "any number" from 0, both up to what the player has. Cancel backs out of the whole play or ability:
## nothing was paid yet, so nothing needs refunding.
func _show_x_dialog(step: Dictionary) -> void:
	var kind: ResourceKind.Kind = int(step.get("resource", int(ResourceKind.Kind.INGREDIENT))) as ResourceKind.Kind
	var ability: CardAbility = step.get("ability") as CardAbility
	var low: int = int(step.get("min", 1))
	var high: int = int(step["max"])
	var plural: String = str(ResourceKind.PLURALS[kind])
	var question: String = "How many %s? You have %d." % [plural, AmountPolicy.available(game, 0, kind)]
	if low > 0:
		question = "How many %s? At least %d; you have %d." % [plural, low, AmountPolicy.available(game, 0, kind)]
	var effect: Callable = func(amount: int) -> String:
		return AmountPolicy.preview(ability, kind, amount) if ability != null else "Use %d %s" % [amount, plural]
	_close_amount_picker()
	amount_picker = AmountPicker.make(str(step.get("title", "Choose X")), question, low, high, int(step["value"]), effect, true)
	amount_picker.confirmed.connect(func(amount: int) -> void:
		step["value"] = amount
		_close_amount_picker()
		_chain_advance()
	)
	amount_picker.cancelled.connect(func() -> void:
		_close_amount_picker()
		_cancel_chain()
	)
	prompt_layer().add_child(amount_picker)


func _close_amount_picker() -> void:
	if amount_picker != null and is_instance_valid(amount_picker):
		amount_picker.queue_free()
	amount_picker = null


## Backs out of a chain of choices whatever the mode (the pop-up of a first step opens before any target is asked for).
func _cancel_chain() -> void:
	_pending_item = null
	_chain_reset()
	_clear_selection_state()
	mode = Mode.MAIN
	Audio.sfx(&"ui_back")
	_refresh_ui()


## Resources and Contract tokens sit on the table (BattleBoard Zone.RESOURCES and TOKENS). Your Iron, Red Tape and Contract glow when you can use one now.
func _refresh_resource_tokens() -> void:
	for uid: int in board.views.keys():
		if not [BattleBoard.Zone.RESOURCES, BattleBoard.Zone.TOKENS].has(int(board.zones.get(uid, -1))):
			continue
		var view: CardView = board.view_for(uid)
		if view == null or view.data == null or int(view.get_meta("owner", 0)) != 0:
			continue
		var kind: ResourceKind.Kind = view.data.resource_kind as ResourceKind.Kind
		var usable: bool = mode == Mode.MAIN and not busy and ResourceKind.has_use_ability(kind) and game.in_main_phase() and game.active == 0 and game.can_pay_energy(0, 1, [] as Array[Affinity.Type]) and not ResourceRules.use_targets(game, 0, kind).is_empty()
		view.set_glow(CardView.Glow.PLAYABLE if usable else CardView.Glow.NONE)


## Brief 14: clicking an Iron, Red Tape or Contract coin picks a target unit (the same targeting flow cards use).
func _on_resource_pressed(kind: ResourceKind.Kind) -> void:
	if busy or mode != Mode.MAIN:
		return
	var options: Array[int] = []
	for target_uid: int in ResourceRules.use_targets(game, 0, kind):
		if game.can_use_resource(0, kind, target_uid):
			options.append(target_uid)
	if options.is_empty():
		_reject("You need a %s, 1 energy and a unit to use it on" % ResourceKind.display_name(kind))
		return
	_begin_targeting(0, options, GameAction.Type.USE_RESOURCE, int(kind))


func _try_activate(uid: int) -> void:
	var card: CardInstance = game.players[0].find_field(uid)
	if card == null:
		card = game.players[0].find_infrastructure(uid)
	if card == null:
		return
	var usable: Array[int] = _usable_abilities(card)
	if not usable.is_empty():
		if usable.size() == 1:
			_begin_ability(card, usable[0])
		else:
			_show_ability_menu(card, usable)
		return
	var index: int = _usable_ability(card)
	if index < 0:
		for ability: CardAbility in card.data.abilities():
			if ability.is_activated():
				_reject("That ability can't be used right now")
				return
		return
	var effect: EffectData = card.data.effects[index]
	if effect.needs_chosen_target():
		var options: Array[int] = game.legal_targets(0, effect, uid)
		if options.is_empty():
			_reject("There is no legal target")
			return
		_begin_targeting(uid, options, GameAction.Type.ACTIVATE, index)
		return
	_submit(GameAction.activate(0, uid, index))


## Indices of the scripted activated abilities of a permanent that can be used right now.
func _usable_abilities(card: CardInstance) -> Array[int]:
	var result: Array[int] = []
	var abilities: Array[CardAbility] = card.data.abilities()
	for index: int in range(abilities.size()):
		if abilities[index].is_activated() and _ability_available(card, index):
			result.append(index)
	return result


## An ability is usable if it has legal targets and costs, for some choice of X.
func _ability_available(card: CardInstance, index: int) -> bool:
	var ability: CardAbility = card.data.abilities()[index]
	var uses_x: bool = false
	for cost: CardAbility.Cost in ability.costs:
		uses_x = uses_x or cost.x_count
	return game.can_activate_ability(0, card.uid, index, [] as Array[int], 1 if uses_x else 0)


func _begin_ability(card: CardInstance, index: int) -> void:
	var ability: CardAbility = card.data.abilities()[index]
	var ctx: AbilityContext = game.activation_context(0, card, ability)
	var steps: Array[Dictionary] = []
	# Fable Nov 21 (Part 2.1): the cost (what is destroyed or used) first, then the targets, as when a card is played
	var forced: Array[int] = []
	for cost: CardAbility.Cost in ability.costs:
		if cost.x_count:
			var most: int = 1
			for kind: ResourceKind.Kind in cost.resource_kinds:
				most = maxi(most, game.players[0].count_resource(kind))
			if most > 1:
				steps.append({"role": "x", "kind": "x", "min": 1, "max": most, "value": 1, "picked": [] as Array[int],
					"title": card.data.display_name, "resource": int(cost.resource_kinds[0]) if not cost.resource_kinds.is_empty() else int(ResourceKind.Kind.INGREDIENT), "ability": ability})
		else:
			var pick_step: Dictionary = _cost_pick_step(ctx, cost)
			if not pick_step.is_empty():
				steps.append(pick_step)
			else:
				forced.append_array(_forced_cost_picks(ctx, cost))
	for decl: CardAbility.TargetDecl in ability.targets:
		var options: Array[int] = _without(TargetResolver.legal_targets(decl, ctx), forced)
		if not options.is_empty():
			steps.append(_target_step(decl, options))
	var finish: Callable = func(result: Dictionary) -> void:
		var chosen: Array[int] = result["targets"] as Array[int]
		var x_value: int = int(result["x"]) if int(result["x"]) > 0 else _default_x(ability)
		var action: GameAction = GameAction.activate_ability(0, card.uid, index, chosen, x_value)
		action.picks = result["picks"] as Array[int]
		_submit(action)
	if steps.is_empty():
		finish.call({"targets": [] as Array[int], "picks": [] as Array[int], "x": 0})
		return
	_start_chain(card.uid, steps, finish)


func _default_x(ability: CardAbility) -> int:
	for cost: CardAbility.Cost in ability.costs:
		if cost.x_count:
			return 1
	return 0


## Several abilities can be used: a small menu of them next to the card.
func _show_ability_menu(card: CardInstance, usable: Array[int]) -> void:
	var panel: PanelContainer = UIKit.panel(&"DarkPanel")
	panel.name = "AbilityMenu"
	prompt_layer().add_child(panel)
	var column: VBoxContainer = UIKit.vbox(8)
	panel.add_child(column)
	column.add_child(UIKit.label(card.data.display_name, &"HeadingLabel", 22, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	for index: int in usable:
		var ability: CardAbility = card.data.abilities()[index]
		var button: FancyButton = FancyButton.make(AbilityDescriber.describe(ability), &"", Vector2(360, 50))
		var chosen: int = index
		button.pressed.connect(func() -> void:
			panel.queue_free()
			_begin_ability(card, chosen)
		)
		column.add_child(button)
	var close: FancyButton = FancyButton.make("Never mind", &"GhostButton", Vector2(160, 44))
	close.pressed.connect(func() -> void: panel.queue_free())
	column.add_child(close)
	panel.set_meta(BattlePad.META_CANCEL, close)
	panel.reset_size()
	panel.position = prompt_spot(board.center_of(card.uid), panel.get_combined_minimum_size())
	PadFocus.register(panel)


## Fable Nov 21 castle (Part 1.1): every choice prompt of a battle (a card's ability menu with its "Never mind", "Choose X", the Energy
## Draught's Path question) is drawn in its own canvas layer above the board, the played cards, the hand and the tooltips; the engine's
## own choices (`ChoicePanel`) and Peek already sit one layer higher. Before, the ability menu was a child of the overlay layer at z 0 and
## a card on the table (z up to 80) covered its buttons.
var _prompt_layer: CanvasLayer = null


func prompt_layer() -> CanvasLayer:
	if _prompt_layer == null or not is_instance_valid(_prompt_layer):
		_prompt_layer = CanvasLayer.new()
		_prompt_layer.name = "PromptLayer"
		_prompt_layer.layer = BattleHud.PROMPT_LAYER
		add_child(_prompt_layer)
	return _prompt_layer


## Where a prompt of `size` goes for the card at `center`: beside the card (right, or left when there is no room), never over it and
## never off the 1920 x 1080 screen.
static func prompt_spot(center: Vector2, size: Vector2) -> Vector2:
	var gap: float = CardView.SIZE.x * 0.28 + 16.0  # half a card on the table (scale 0.56) and a margin
	var x: float = center.x + gap
	if x + size.x > 1900.0:
		x = center.x - gap - size.x
	return Vector2(clampf(x, 20.0, maxf(20.0, 1900.0 - size.x)), clampf(center.y - size.y * 0.5, 20.0, maxf(20.0, 1060.0 - size.y)))


## New brief, Part F: using an equipped item from the item bar. Items are not cards - no energy, no
## hand/field involvement - but they reuse the exact same TARGETING flow when their effect
## needs a chosen target (_pending_item, checked first in _finish_targeting).
func _on_item_pressed(item: ItemData) -> void:
	if busy or mode == Mode.TARGETING:
		return
	if not game.can_use_item(0, item):
		_reject(_why_not_usable(item))
		return
	if item.effect.needs_chosen_target():
		var options: Array[int] = game.legal_targets(0, item.effect, 0)
		if options.is_empty():
			_reject("There is no legal target")
			return
		_pending_item = item
		_begin_targeting(0, options, GameAction.Type.PLAY, 0)
		return
	if item.effect.op == CardEnums.EffectOp.ADD_ENERGY:
		_choose_energy_path(item)
		return
	_use_item(item, 0)


## Nov 3-4, Part B4: the Energy Draught asks which Path to give energy of - only the Paths in the deck you brought (one Path: no question).
var path_chooser: Control


func _choose_energy_path(item: ItemData) -> void:
	var choices: Array[Affinity.Type] = game.item_path_choices(0)
	if choices.size() == 1:
		_use_energy_item(item, choices[0])
		return
	if path_chooser != null and is_instance_valid(path_chooser):
		path_chooser.queue_free()
	path_chooser = Control.new()
	path_chooser.name = "PathChooser"
	UIKit.full_rect(path_chooser)
	path_chooser.mouse_filter = Control.MOUSE_FILTER_STOP
	prompt_layer().add_child(path_chooser)
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.02, 0.01, 0.05, 0.6)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(shade)
	path_chooser.add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	UIKit.full_rect(center)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	path_chooser.add_child(center)
	var panel: PanelContainer = UIKit.panel()
	center.add_child(panel)
	var column: VBoxContainer = UIKit.vbox(16)
	panel.add_child(column)
	column.add_child(UIKit.label(item.display_name, &"", 34, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	column.add_child(UIKit.label("Choose a Path: +1 energy of it this turn.", &"", 22, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER))
	var row: HBoxContainer = UIKit.hbox(14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	for path: Affinity.Type in choices:
		var button: FancyButton = FancyButton.make(Affinity.display_name(path), &"", Vector2(210, 64))
		button.name = "Path%d" % int(path)
		button.add_theme_color_override("font_color", UIStyle.affinity_color(path).lightened(0.35))
		var icon_id: String = IconArt.energy_id(path)
		if UiArt.has(icon_id):
			button.icon = IconArt.texture(icon_id, 36.0)
		var chosen: Affinity.Type = path
		button.pressed.connect(func() -> void: _use_energy_item(item, chosen))
		row.add_child(button)
	var cancel: FancyButton = FancyButton.make("Cancel", &"GhostButton", Vector2(170, 52))
	cancel.pressed.connect(_close_path_chooser)
	var cancel_row: HBoxContainer = UIKit.hbox(0)
	cancel_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cancel_row.add_child(cancel)
	column.add_child(cancel_row)
	PadFocus.register(path_chooser)


func _close_path_chooser() -> void:
	if path_chooser != null and is_instance_valid(path_chooser):
		path_chooser.queue_free()
	path_chooser = null


func _use_energy_item(item: ItemData, path: Affinity.Type) -> void:
	_close_path_chooser()
	var before: int = game.item_uses_this_battle(0, item)
	_use_item(item, int(path))
	if game.item_uses_this_battle(0, item) > before and not game.last_item_backfired:  # Nov 26 day: with the Extra Pocket an item is not "used" after one go
		_toast("+1 %s energy this turn." % Affinity.display_name(path))


## The toast when an item backfires (item name, damage).
const BACKFIRE_TEXT: String = "The %s backfires! You take %d damage instead."


func _use_item(item: ItemData, target: int) -> void:
	if not Session.use_equipped_item(game, 0, item, target):
		_reject("Cannot use that right now")
		return
	if game.last_item_backfired:
		# Overnight Nov 2-3, Part 2: the reckless tonic went wrong - its damage is already on the board (the floating number); say so out loud
		Audio.sfx(&"hit_light")
		_toast(BACKFIRE_TEXT % [item.display_name, item.backfire_damage])
		_clear_selection_state()
		_drive()
		return
	Audio.sfx(&"ui_confirm")
	_clear_selection_state()
	_drive()


## Nov 26 day (Part B): why an item cannot be used again this fight (once, or twice with the Extra Pocket).
static func why_item_spent(per_fight: int) -> String:
	if per_fight <= 1:
		return "Each item works once per battle"
	return "Each item works %s per battle (Extra Pocket): this one is used up for this fight" % ("twice" if per_fight == 2 else "%d times" % per_fight)


func _why_not_usable(item: ItemData) -> String:
	if not game.in_main_phase() or game.active != 0:
		return "You can only use items in your main phase"
	if game.item_used(0, item):
		return why_item_spent(game.players[0].item_uses_per_battle)
	return "There is no legal target"


## Overnight Oct 23, Part 1: the banner of a scripted event; its rule icon is marked as done.
var script_banner: ScriptEventBanner
## Dec 30 (Part D): the banner of a rule that just acted (`_show_rule_fired`).
var rule_banner: RuleBanner


## The badge of the rule behind a RULE_FIRED event (its modifier's signature, on the side it belongs to), or null: gear,
## a hidden trait and a rule with no badge make no banner.
func rule_badge_for(event: GameEvent) -> RuleBadges.Badge:
	if context == null or event == null or event.detail.is_empty():
		return null
	var fallback: RuleBadges.Badge = null
	for badge: RuleBadges.Badge in context.rule_badges:
		if badge.hidden or not badge.covers.has(event.detail):
			continue
		if badge.side == RuleBadges.SIDE_BOTH or (badge.side == RuleBadges.SIDE_ENEMY) == (event.player == 1):
			return badge
		if fallback == null:
			fallback = badge
	return fallback


func _show_rule_fired(event: GameEvent) -> void:
	var badge: RuleBadges.Badge = rule_badge_for(event)
	if badge == null or rule_banner == null:
		return
	rule_banner.push(badge.name, badge.text.get_slice("\n", 0), badge.color(), board.speed if board != null else 1.0)
	if hud != null and hud.rule_row != null and is_instance_valid(hud.rule_row):
		hud.rule_row.flash(badge.name)
## Overnight Oct 23, Part 3: the entrance before a boss battle (null once it has finished).
var boss_intro: BossIntro


## Nov 3-4, Part B7: the scripted events that fired in this duel (badge name -> turn), re-marked when the row is rebuilt by a reveal.
var _fired_badges: Dictionary = {}


func _show_script_event(event: GameEvent) -> void:
	var trigger: EncounterScripts.Trigger = EncounterScripts.trigger_for_event(event.detail)
	if trigger == null:
		return
	# Nov 3-4, Part B7: a trigger seen once is known for the rest of this save; its hidden chip becomes the real badge now.
	var first_time: bool = Session.note_trigger_seen(event.detail)
	if first_time and hud.rule_row != null:
		var revealed: Array[RuleBadges.Badge] = RuleBadges.reveal(context.rule_badges, event.detail, trigger)
		if revealed != context.rule_badges:
			context.rule_badges = revealed
			hud.set_rule_badges(revealed)
			for fired_name: Variant in _fired_badges.keys():
				hud.rule_row.mark_fired(str(fired_name), int(_fired_badges[fired_name]))
	if script_banner == null:
		return
	_fired_badges[trigger.name] = game.turn
	if hud.rule_row != null:
		hud.rule_row.mark_fired(trigger.name, game.turn)
	if lights != null:
		lights.pulse(hud.portrait_center(event.player), ScriptEventBanner.AMBER, 300.0, 1.0, 60.0)
	# Overnight Nov 19 (Part 1.2): the player closes the pop-up (a bot at the table, or screenshot mode, lets it go by itself).
	var by_hand: bool = not (human_bot != null and _bot_active()) and not _flag("shot_mode") and not DisplayServer.get_name() == "headless"
	await script_banner.show_event(trigger, context.enemy_name, board.speed, by_hand)


## Fresh eyes round 2 (Oct 31): the defeat recap's bookkeeping (see `defeat_recap_lines`).
func _track_for_recap(event: GameEvent) -> void:
	# Fix pass Nov 7 (item 10): Mirrors says what it copied, in big text.
	if event.type == GameEvent.Type.CARD_DRAWN and event.detail == "mirror":
		var copied: CardInstance = game.find_card(event.card)
		if copied != null and copied.data != null:
			hud.show_banner("Mirrors copied %s" % copied.data.display_name, Color("c9d8ff"), 2.0)
	match event.type:
		GameEvent.Type.TURN_STARTED:
			if event.player == 0:
				if _recap_player_turns > 0 and not _recap_infra_this_turn:
					_recap_turns_without_infra += 1
				_recap_player_turns += 1
				_recap_infra_this_turn = false
		GameEvent.Type.INFRASTRUCTURE_PLAYED:
			if event.player == 0:
				_recap_infra_this_turn = true
		GameEvent.Type.ATTACKERS_DECLARED:
			if event.player == 0:
				_recap_attacks_made += 1
			else:
				_recap_attacks_taken += 1
		GameEvent.Type.BLOCKER_ASSIGNED:
			if event.player == 0:
				_recap_blocks_made += 1
		GameEvent.Type.DAMAGE_DEALT:
			if event.player == 0 and event.other == Targets.player(0) and event.amount > 0:
				var source: CardInstance = game.find_card(event.card)
				var source_name: String = source.data.display_name if source != null and source.data != null else "an effect"
				var entry: Array = _recap_damage.get(source_name, [0, 0]) as Array
				entry[0] = int(entry[0]) + event.amount
				entry[1] = int(entry[1]) + 1
				_recap_damage[source_name] = entry


## What beat you, in one or two lines, plus one tip read from the fight: the biggest damage source by name and share, then the first of -
## missed Infrastructure drops, a hand left unplayed, units kept out of the way of a big attacker, or the Path's Resource left unspent.
func defeat_recap_lines() -> Array[String]:
	var lines: Array[String] = []
	var total: int = 0
	var top_name: String = ""
	var top_total: int = 0
	var top_hits: int = 0
	for source_name: Variant in _recap_damage.keys():
		var entry: Array = _recap_damage[source_name] as Array
		total += int(entry[0])
		if int(entry[0]) > top_total:
			top_name = str(source_name)
			top_total = int(entry[0])
			top_hits = int(entry[1])
	if top_total > 0:
		var hits: String = "1 hit" if top_hits == 1 else "%d hits" % top_hits
		if total > top_total:
			lines.append("%s dealt %d of the %d damage you took (%s)." % [top_name, top_total, total, hits])
		else:
			lines.append("%s dealt all %d damage you took (%s)." % [top_name, total, hits])
	else:
		var recap_rounds: int = BattleHud.round_of(game.turn)
		lines.append("%s outlasted you over %d turn%s." % [context.enemy_name, recap_rounds, "" if recap_rounds == 1 else "s"])
	var me: PlayerState = game.players[0]
	var tip: String = ""
	# Dec 31 (Part E): the two ways a new player loses the first fights come first - never attacking, never blocking
	if _recap_attacks_made == 0 and _recap_player_turns >= 3:
		tip = "You never attacked. Your units only hurt the enemy when they attack: press To Combat, click your units, then Attack."
	elif _recap_blocks_made == 0 and _recap_attacks_taken >= 3:
		tip = "You blocked none of the %d attacking units. When the enemy attacks, click your unit, then the attacker it blocks, then Confirm Blocks: a blocked attacker does not hit you." % _recap_attacks_taken
	elif _recap_turns_without_infra >= 2 and me.infrastructure.size() < 4:
		tip = "You played no Infrastructure on %d of your %d turns. Keep an opening hand with 2 or 3 (mulligan one with fewer), and play one every turn you can." % [_recap_turns_without_infra, _recap_player_turns]
	elif me.hand.size() >= 4:
		tip = "You ended with %d cards still in hand. Spend your energy every turn: cheap units first, so you have blockers when their attack comes." % me.hand.size()
	elif top_hits >= 3 and not top_name.is_empty():
		tip = "%s hit you %d times. Block it with a unit you can afford to lose, or trade with it early, before it adds up." % [top_name, top_hits]
	elif not me.resources.is_empty() and ResourceKind.from_card_id(me.resources[0].data.id) >= 0:
		tip = "You still had %s on your tray. Resources stay until you use them, but they only help once they are used: look for a moment to spend them." % ResourceKind.display_name(ResourceKind.from_card_id(me.resources[0].data.id) as ResourceKind.Kind)
	else:
		tip = "Rest at a shrine or heal in town before the next hard fight, and bring units that block well: unblocked attackers hit you."
	lines.append("Tip: " + tip)
	return lines


func _reject(message: String) -> void:
	Audio.sfx(&"ui_error")
	_toast(message)


var _toast_tween: Tween


func _clear_toast() -> void:
	if _toast_label == null:
		return
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_label.modulate.a = 0.0


func _toast(message: String) -> void:
	_toast_label.text = message
	_toast_label.modulate.a = 1.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()  # an older toast's fade no longer cuts a newer message short
	var tween: Tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)  # Nov 11 (late critic #6): the fade runs under a pause too (a toast froze over Victory)
	_toast_tween = tween
	tween.tween_interval(1.8)  # Fresh eyes round 2: a whole sentence needs longer than the old 1.0 s
	tween.tween_property(_toast_label, "modulate:a", 0.0, 0.4)



# ---- Refuse Piles (viewer and pile targeting) ------------------------------------------------


func _build_refuse_piles() -> void:
	# Oct 19: each Refuse Pile stands right beside its owner's deck (above the player's, below the opponent's), in the deck's column.
	var spots: Array[Vector2] = [
		BattleHud.DECK_PILE_POSITIONS[0] + Vector2(-6, -RefusePileWidget.WIDGET_SIZE.y - 2),
		BattleHud.DECK_PILE_POSITIONS[1] + Vector2(-6, DeckPile.PILE_SIZE.y - 6),
	]
	for index: int in range(2):
		var widget: RefusePileWidget = RefusePileWidget.new()
		_board_root.add_child(widget)
		widget.setup(index)
		widget.position = spots[index]
		widget.pressed.connect(_on_pile_pressed)
		refuse_widgets.append(widget)
		board.grave_anchor[index] = spots[index] + RefusePileWidget.STACK_TOP + CardView.SIZE * RefusePileWidget.CARD_SCALE * 0.5
	refuse_viewer = RefusePileViewer.new()
	add_child(refuse_viewer)
	refuse_viewer.setup(game)
	refuse_viewer.card_chosen.connect(func(uid: int) -> void:
		if mode == Mode.TARGETING and not busy:
			_finish_targeting(uid)
	)
	refuse_viewer.done_pressed.connect(_on_primary)
	refuse_viewer.cancel_pressed.connect(_cancel_targeting)
	_refresh_piles()


func _refresh_piles() -> void:
	for index: int in range(refuse_widgets.size()):
		refuse_widgets[index].show_pile(game.players[index].refuse_pile)


func _on_pile_pressed(player_index: int) -> void:
	if mode == Mode.TARGETING and _options_in_refuse_piles():
		_sync_pile_viewer()
		return
	var piles: Array[int] = [player_index]
	refuse_viewer.open_browse(piles)


func _in_refuse_pile(uid: int) -> bool:
	for player: PlayerState in game.players:
		for card: CardInstance in player.refuse_pile:
			if card.uid == uid:
				return true
	return false


func _options_in_refuse_piles() -> bool:
	for uid: int in _target_options:
		if uid > 0 and _in_refuse_pile(uid):
			return true
	return false


## While an effect needs cards from a Refuse Pile the viewer shows it in targeting mode (legal cards glow); in every other
## state a targeting viewer closes.
func _sync_pile_viewer() -> void:
	if refuse_viewer == null:
		return
	var wants: bool = mode == Mode.TARGETING and _options_in_refuse_piles()
	for index: int in range(refuse_widgets.size()):
		var holds: bool = false
		if wants:
			for card: CardInstance in game.players[index].refuse_pile:
				if _target_options.has(card.uid):
					holds = true
		refuse_widgets[index].set_targetable(holds)
	if not wants:
		if refuse_viewer.targeting:
			refuse_viewer.targeting = false
			refuse_viewer.close()
		return
	var picked: Array[int] = [] as Array[int]
	var max_count: int = 1
	var prompt: String = "[b]Choose a card in the Refuse Pile[/b]  " + _how("Click a highlighted card.", "Pick a highlighted card with {confirm}.")
	if _chain_active and _chain_pos < _chain_steps.size():
		var step: Dictionary = _chain_steps[_chain_pos]
		picked = step["picked"] as Array[int]
		max_count = int(step["max"])
		if max_count > 1:
			prompt = ("[b]Choose up to %d cards in the Refuse Pile[/b]  " % max_count) + _how("Click highlighted cards, then Done.", "Pick highlighted cards with {confirm}, then Done.")
	refuse_viewer.open_targeting(_target_options, picked, max_count, prompt, true)


# ---- Targeting --------------------------------------------------------------------------


func _begin_targeting(source: int, options: Array[int], action_type: GameAction.Type, ability: int) -> void:
	mode = Mode.TARGETING
	_target_source = source
	_target_options = options
	_target_action = action_type
	_target_ability = ability
	var opponent_target: bool = options.has(Targets.player(1))
	var self_target: bool = options.has(Targets.player(0))
	hud.set_portrait_targets(self_target, opponent_target)
	_refresh_ui()


## True when Escape should cancel a target choice now (choosing a target, no confirm dialog over it).
func escape_cancels_targeting() -> bool:
	return mode == Mode.TARGETING and not _confirm_open


func _cancel_targeting() -> void:
	if mode != Mode.TARGETING:
		return
	_pending_item = null
	_chain_reset()
	_clear_selection_state()
	mode = Mode.MAIN
	_refresh_ui()


## True when the click chose a player's portrait as the target.
func _click_portrait_target(pos: Vector2) -> bool:
	for index: int in range(2):
		if hud.portrait_rect(index).has_point(pos) and _target_options.has(Targets.player(index)):
			_finish_targeting(Targets.player(index))
			return true
	return false


func _finish_targeting(ref: int) -> void:
	if _chain_active:
		_chain_pick(ref)
		return
	if _pending_item != null:
		var item: ItemData = _pending_item
		_pending_item = null
		_use_item(item, ref)
		return
	var source: int = _target_source
	var action_type: GameAction.Type = _target_action
	var ability: int = _target_ability
	if action_type == GameAction.Type.USE_RESOURCE:
		_submit(GameAction.use_resource(0, ability as ResourceKind.Kind, ref))
		return
	if action_type == GameAction.Type.PLAY:
		_submit(GameAction.play_card(0, source, ref))
	else:
		_submit(GameAction.activate(0, source, ability, ref))


# ---- Combat selection -------------------------------------------------------------------


## Selects every unit able to attack (the player can still deselect before confirming).
func _on_attack_all() -> void:
	if busy or mode != Mode.ATTACK:
		return
	for card: CardInstance in game.possible_attackers(0):
		if not _selected_attackers.has(card.uid):
			_selected_attackers.append(card.uid)
			board.attacking[card.uid] = true
	Audio.sfx(&"card_hover")
	board.layout()
	_refresh_ui()
	if tutorial != null:
		tutorial.on_attackers_changed(_selected_attackers.size())


func _toggle_attacker(uid: int) -> void:
	var available: Array[CardInstance] = game.possible_attackers(0)
	if PlayerState.find_in(available, uid) == null:
		var unit: CardInstance = game.find_permanent(uid)
		var fresh: bool = unit != null and unit.just_arrived and not unit.exhausted and not unit.has_keyword(CardEnums.Keyword.HUSTLE)
		board.refuse_shake(uid)
		_reject(KeywordInfo.JUST_ARRIVED_REMINDER if fresh else "That unit cannot attack")
		return
	if _selected_attackers.has(uid):
		_selected_attackers.erase(uid)
		board.attacking.erase(uid)
	else:
		_selected_attackers.append(uid)
		board.attacking[uid] = true
		Audio.sfx(&"card_hover")
	board.layout()
	_refresh_ui()
	if tutorial != null:
		tutorial.on_attackers_changed(_selected_attackers.size())


func _block_click(uid: int, mine: bool) -> void:
	if mine:
		var blocker: CardInstance = game.players[0].find_field(uid)
		if blocker == null or blocker.exhausted:
			board.refuse_shake(uid)
			_reject("That unit cannot block")
			return
		# Clicking an assigned blocker removes its block.
		for attacker_uid: Variant in _block_assign.keys():
			if int(_block_assign[attacker_uid]) == uid:
				_block_assign.erase(attacker_uid)
				board.blockers.erase(uid)
				_block_pick = 0
				board.layout()
				_refresh_ui()
				return
		_block_pick = uid
		Audio.sfx(&"card_hover")
	else:
		if not game.attackers.has(uid):
			return
		if _block_pick == 0:
			_toast("Pick one of your units first")
			return
		var attacker: CardInstance = game.find_permanent(uid)
		var blocker: CardInstance = game.players[0].find_field(_block_pick)
		if attacker == null or blocker == null or not CombatResolver.can_block(game, attacker, blocker):
			_reject("That unit cannot block this attacker")
			return
		_block_assign.erase(uid)
		_block_assign[uid] = _block_pick
		board.blockers[_block_pick] = uid
		_block_pick = 0
		Audio.sfx(&"card_play", -4.0)
		board.layout()
	_refresh_ui()


## Fix pass Nov 7 (item 10, C4b F1): the end-of-turn "hand full" step was announced only in the side panel - a big prompt over the hand now
## says what to do, and Space picks the lowest-value cards and tosses them.
var _toss_banner: Label


func _show_toss_banner(on: bool) -> void:
	if not on:
		if _toss_banner != null:
			_toss_banner.visible = false
		return
	if _toss_banner == null:
		_toss_banner = UIKit.label("", &"", 40, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_toss_banner.name = "TossBanner"
		_toss_banner.add_theme_font_override("font", UIStyle.font_title())
		_toss_banner.add_theme_constant_override("outline_size", 12)
		_toss_banner.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
		_toss_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_toss_banner.size = Vector2(1400, 120)
		_toss_banner.position = Vector2(260, 640)
		_overlay_layer.add_child(_toss_banner)
	var left: int = game.pending_toss - _discard_selection.size()
	_toss_banner.text = toss_banner_text(game.pending_toss, left)
	_toss_banner.visible = true


static func toss_banner_text(pending: int, left: int) -> String:
	if left <= 0:
		return "Ready: press Toss (or Space)"
	return "Hand full: click %s to toss\n(Space tosses the lowest-value card%s)" % ["a card" if left == 1 else "%d cards" % left, "" if pending == 1 else "s"]


func _auto_toss() -> void:
	if mode != Mode.TOSS:
		return
	var infra_out: int = game.players[0].infrastructure.size()
	var hand: Array[CardInstance] = game.players[0].hand.duplicate()
	hand.sort_custom(func(a: CardInstance, b: CardInstance) -> bool: return toss_value(a, infra_out) < toss_value(b, infra_out))
	for card: CardInstance in hand:
		if _discard_selection.size() >= game.pending_toss:
			break
		if not _discard_selection.has(card.uid):
			_discard_selection.append(card.uid)
	_refresh_ui()
	if _discard_selection.size() == game.pending_toss:
		_on_primary()


## The keep-value of a hand card (the lowest goes first): Infrastructure while the board is short of it, else the costliest cards.
static func toss_value(card: CardInstance, infra_out: int) -> float:
	if card.data.is_infrastructure():
		return 4.0 if infra_out < 5 else 0.5
	return float(card.data.energy_value()) + 1.5


func _toggle_discard(uid: int) -> void:
	if _discard_selection.has(uid):
		_discard_selection.erase(uid)
	elif _discard_selection.size() < game.pending_toss:
		_discard_selection.append(uid)
	Audio.sfx(&"ui_tick")
	_refresh_ui()


# ---- Mulligan and result ----------------------------------------------------------------


## Overnight Nov 4-5, Part 1: the Opening-hand panel's box in canvas units (empty when it is not up), so the first-duel tip stays clear of it.
## Dec 31 (Part C): the fixed interface around the table, by name, in canvas units: no card of any row may lie under one of these
## and no card tooltip may cover the first four. The battle-layout check (`BattleLayoutProbe`) and its tests read this list.
func protected_rects() -> Dictionary:
	var rects: Dictionary = {}
	if hud != null:
		rects["the turn and phase panel"] = hud.turn_panel_rect()
		for button: Control in [hud.primary_button, hud.end_turn_button, hud.attack_all_button]:
			if button != null and is_instance_valid(button):
				rects["To Combat" if button == hud.primary_button else ("End Turn" if button == hud.end_turn_button else "Select All Attackers")] = button.get_global_rect()
		for index: int in range(2):
			var whose: String = "your" if index == 0 else "the enemy's"
			rects["%s plate" % whose] = hud.plate_rect(index)
			rects["%s deck" % whose] = hud.deck_pile_rect(index)
		if hud.rule_row != null and is_instance_valid(hud.rule_row):
			rects["the rules list"] = hud.rule_row.get_global_rect()
	if board != null:
		for index: int in range(2):
			rects["%s resource counters" % ("your" if index == 0 else "the enemy's")] = board.tray_rect(index)
	for index: int in range(refuse_widgets.size()):
		var widget: RefusePileWidget = refuse_widgets[index]
		rects["%s Refuse Pile" % ("your" if index == 0 else "the enemy's")] = Rect2(widget.global_position + RefusePileWidget.STACK_TOP - Vector2(6, 20), CardView.SIZE * RefusePileWidget.CARD_SCALE + Vector2(12, 26))
	if item_bar != null and is_instance_valid(item_bar) and item_bar.is_visible_in_tree():
		rects["the items"] = item_bar.get_global_rect()
	if battle_log != null and is_instance_valid(battle_log):
		var toggle: Control = battle_log.find_child("LogToggle", true, false) as Control
		if toggle != null:
			rects["the battle log button"] = toggle.get_global_rect()
	return rects


func mulligan_rect() -> Rect2:
	if _mulligan_panel == null or not is_instance_valid(_mulligan_panel) or _mulligan_panel.get_child_count() == 0:
		return Rect2()
	var panel: Control = _mulligan_panel.get_child(0) as Control
	return Rect2(panel.position + _mulligan_panel.position, panel.size)


## Dec 17 day (Part B): the Opening-hand box has a canvas layer of its own, at the height of the Peek and the choice panels
## (BattleHud.MODAL_LAYER). It was a plain child of the overlay (z 0), and a card on the field is lifted above that: Elowen, who
## starts the Dr. Siphon fight in the middle of the player's row, was drawn over Keep Hand and Mulligan. On its own layer the box is
## above every card, tray, banner and announcement of the table, and its buttons take the mouse first. `OpeningHandGuard` checks it.
var _mulligan_layer: CanvasLayer = null


func _show_mulligan() -> void:
	if _mulligan_panel != null:
		_mulligan_panel.queue_free()
	# a layer per box, gone with it: once the hand is kept nothing of it is left at the modals' height
	_mulligan_layer = CanvasLayer.new()
	_mulligan_layer.name = "OpeningHandLayer"
	_mulligan_layer.layer = BattleHud.MODAL_LAYER
	add_child(_mulligan_layer)
	var center: CenterContainer = CenterContainer.new()
	UIKit.full_rect(center)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.position = Vector2(0, -60)
	center.name = "OpeningHand"
	_mulligan_panel = center
	if OpeningHandGuard.old_fault:
		_overlay_layer.add_child(center)  # the game as it was before Dec 17 day (the smoke's proof that it catches the fault)
	else:
		_mulligan_layer.add_child(center)
	center.tree_exited.connect(_mulligan_layer.queue_free)
	var panel: PanelContainer = UIKit.panel()
	center.add_child(panel)
	var column: VBoxContainer = UIKit.vbox(12)
	panel.add_child(column)
	column.add_child(UIKit.label("Opening hand", &"HeadingLabel", 34, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	var infrastructure: int = 0
	for card: CardInstance in game.players[0].hand:
		if card.data.is_infrastructure():
			infrastructure += 1
	var info: Label = UIKit.label("%d infrastructure, %d other cards (units and spells) in your %d." % [infrastructure, game.players[0].hand.size() - infrastructure, game.players[0].hand.size()], &"", 22, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(info)
	var row: HBoxContainer = UIKit.hbox(14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	var keep: FancyButton = FancyButton.make("Keep Hand", &"PrimaryButton", Vector2(200, 56))
	keep.pressed.connect(func() -> void: _mulligan_choice(true))
	row.add_child(keep)
	var redraw: FancyButton = FancyButton.make("Mulligan (free)", &"", Vector2(220, 56))
	redraw.disabled = game.players[0].mulligan_used or not game.options.free_mulligan
	redraw.pressed.connect(func() -> void: _mulligan_choice(false))
	row.add_child(redraw)
	UIKit.pop_in(panel)
	PadFocus.register(center)


## Overnight Nov 7-8, Part 1.1: the Peek is a true modal - its own CanvasLayer above the board, the hand, the tooltips and the banners
## (BattleHud.MODAL_LAYER), with the table dimmed behind it, so the peeked card and its Top / Bottom buttons are never covered.
var _peek_layer: CanvasLayer = null


func _show_peek() -> void:
	if peek_panel != null:
		peek_panel.queue_free()
	if _peek_layer != null:
		_peek_layer.queue_free()
	_peek_layer = CanvasLayer.new()
	_peek_layer.name = "PeekLayer"
	_peek_layer.layer = BattleHud.MODAL_LAYER
	add_child(_peek_layer)
	var dim: ColorRect = ColorRect.new()
	dim.name = "PeekDim"
	dim.color = Color(0.02, 0.01, 0.04, 0.62)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	UIKit.full_rect(dim)
	_peek_layer.add_child(dim)
	peek_panel = PeekPanel.make(game.peek_cards())
	peek_panel.lift = 40.0
	peek_panel.chosen.connect(_peek_choice)
	_peek_layer.add_child(peek_panel)


## Fable Nov 24 (Part 5): Signal Reader's look at the opponent's hand - the cards themselves in a modal layer of their own (above
## the board, the hand and the banners, the table dimmed behind them), until the player clicks. The game does not wait for it.
var _reveal_layer: CanvasLayer = null
var hand_reveal: HandRevealPanel = null


func _show_hand_reveal(cards: Array[CardData]) -> void:
	_close_hand_reveal()
	_reveal_layer = CanvasLayer.new()
	_reveal_layer.name = "HandRevealLayer"
	_reveal_layer.layer = BattleHud.MODAL_LAYER
	add_child(_reveal_layer)
	var dim: ColorRect = ColorRect.new()
	dim.name = "HandRevealDim"
	dim.color = Color(0.02, 0.01, 0.04, 0.7)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(dim)
	_reveal_layer.add_child(dim)
	hand_reveal = HandRevealPanel.make(cards, context.enemy_name if context != null else "")
	hand_reveal.closed.connect(_close_hand_reveal)
	_reveal_layer.add_child(hand_reveal)
	Audio.sfx(&"ui_open")


func _close_hand_reveal() -> void:
	if _reveal_layer != null and is_instance_valid(_reveal_layer):
		_reveal_layer.queue_free()
	_reveal_layer = null
	hand_reveal = null


## Overnight Nov 19 (Part 1.1): the waiting choice's panel (units on the table can also be clicked; see the CHOICE mode).
var _choice_layer: CanvasLayer = null


func _show_choice() -> void:
	_close_choice()
	if game.choice_requests.is_empty():
		return
	var request: Dictionary = game.choice_requests[0]
	var options: Array[int] = request["options"]
	if str(request["kind"]) == "amount":
		_show_amount_choice(request)
		return
	var labels: Array[String] = []
	if request.has("labels"):
		labels = request["labels"]
	var option_cards: Dictionary = {}
	var on_board: bool = labels.is_empty()
	if labels.is_empty():
		for uid: int in options:
			var card: CardInstance = game.find_card(uid)
			if card != null:
				option_cards[uid] = card.data
			if game.find_permanent(uid) == null:
				on_board = false
	_choice_layer = CanvasLayer.new()
	_choice_layer.name = "ChoiceLayer"
	_choice_layer.layer = BattleHud.MODAL_LAYER
	add_child(_choice_layer)
	var panel: ChoicePanel = ChoicePanel.make(str(request.get("prompt", "")), options, labels, option_cards, on_board)
	# Dec 4 (Part C7): a choice may say what each option does (the Protocol Elowen jams) and carry its own heading
	if request.get("hints") is Array:
		for hint: Variant in request["hints"] as Array:
			panel.hints.append(str(hint))
	panel.heading = str(request.get("heading", panel.heading))
	panel.chosen.connect(_answer_choice)
	_choice_layer.add_child(panel)


## Dec 3 (Part A2): "how many?" asked in the middle of an effect (a unit that uses any number of a resource came back from the
## Refuse Pile or was put onto the field). The same pop-up as when the card is played, without Cancel: 0 declines.
func _show_amount_choice(request: Dictionary) -> void:
	var kind: ResourceKind.Kind = int(request.get("resource", 0)) as ResourceKind.Kind
	var ctx: AbilityContext = request.get("ctx") as AbilityContext
	var source: CardInstance = game.find_card(int(request.get("source", 0)))
	var plural: String = str(ResourceKind.PLURALS[kind])
	var effect: Callable = func(amount: int) -> String:
		return AmountPolicy.preview(ctx.ability, kind, amount) if ctx != null and ctx.ability != null else "Use %d %s" % [amount, plural]
	_choice_layer = CanvasLayer.new()
	_choice_layer.name = "ChoiceLayer"
	_choice_layer.layer = BattleHud.MODAL_LAYER
	add_child(_choice_layer)
	_close_amount_picker()
	amount_picker = AmountPicker.make(source.data.display_name if source != null else "How many?", "How many %s? You have %d." % [plural, int(request.get("max", 0))],
		int(request.get("min", 0)), int(request.get("max", 0)), int(request.get("max", 0)), effect, false)
	amount_picker.confirmed.connect(_answer_choice)
	_choice_layer.add_child(amount_picker)


func _close_choice() -> void:
	if _choice_layer != null:
		if amount_picker != null and is_instance_valid(amount_picker) and _choice_layer.is_ancestor_of(amount_picker):
			amount_picker = null
		_choice_layer.queue_free()
		_choice_layer = null


## Dec 30 (Part B): what the player is being asked to give up right now, for the first-time sacrifice tip. {"uids": the choices on
## the table, "cost": true when it is the cost of a card of their own (cancel takes the card back), false when an effect makes
## them choose}. Empty when nothing of the kind is being asked.
func sacrifice_ask() -> Dictionary:
	if game == null:
		return {}
	if _chain_active and _chain_pos < _chain_steps.size():
		var step: Dictionary = _chain_steps[_chain_pos]
		if str(step.get("role", "")) == "pick" and step.has("options"):
			return {"uids": (step["options"] as Array[int]).duplicate(), "cost": true}
	if mode == Mode.CHOICE and not game.choice_requests.is_empty():
		var request: Dictionary = game.choice_requests[0]
		if int(request.get("player", -1)) != 0 or not str(request.get("prompt", "")).to_lower().contains("destroy"):
			return {}
		var mine: Dictionary = {}
		for card: CardInstance in game.players[0].field + game.players[0].infrastructure:
			mine[card.uid] = true
		var uids: Array[int] = []
		for uid: int in request["options"] as Array[int]:
			if not mine.has(uid):
				return {}
			uids.append(uid)
		return {"uids": uids, "cost": false} if not uids.is_empty() else {}
	return {}


## The open choice panel's frame in canvas units (tips keep off it); empty when none is open.
func choice_rect() -> Rect2:
	if _choice_layer == null or not is_instance_valid(_choice_layer):
		return Rect2()
	var frame: Control = _choice_layer.find_child("ChoiceFrame", true, false) as Control
	return frame.get_global_rect() if frame != null else Rect2()


func _answer_choice(answer: int) -> void:
	if busy:
		return
	_close_choice()
	Audio.sfx(&"ui_select")
	_submit(_choose_action(answer))


static func _choose_action(answer: int) -> GameAction:
	var action: GameAction = GameAction.make(GameAction.Type.CHOOSE, 0)
	action.target = answer
	return action


func _peek_choice(top_uids: Array[int], bottom_uids: Array[int]) -> void:
	if peek_panel != null:
		peek_panel.queue_free()
		peek_panel = null
	if _peek_layer != null:
		_peek_layer.queue_free()
		_peek_layer = null
	_submit(GameAction.peek(0, top_uids, bottom_uids))


func _mulligan_choice(keep: bool) -> void:
	if _mulligan_panel != null:
		_mulligan_panel.queue_free()
		_mulligan_panel = null
	if keep:
		_submit(GameAction.make(GameAction.Type.KEEP_HAND, 0))
	else:
		_submit(GameAction.make(GameAction.Type.MULLIGAN, 0))


## The boss-victory sting of this battle's song ("STG-WIN-BEEF-BOSS" for MUS-BEEF-BOSS), "" when the song is not a boss track or has none.
func boss_victory_sting() -> String:
	var song: String = MusicDirector.for_battle(context, Session.flags)
	if not song.ends_with("-BOSS"):
		return ""
	var id: String = "STG-WIN-%s" % song.trim_prefix("MUS-")
	return id if AudioRegistry.has_id(id) else ""


## Fix pass Nov 7 (item 10, C4b F2): Primm's plate and the log say "Primm" (the phase stays in the intro and the rules card).
static func plate_name(battle: BattleContext) -> String:
	return Villain.display_name() if battle.boss_phase >= 0 else battle.enemy_name


## Fix pass Nov 7 (item 10): true when a won fight only breaks one of Primm's phases (the next follows) - a phase-break card, not "Victory!".
func _is_phase_break(won: bool) -> bool:
	return won and context.boss_phase >= 0 and context.boss_phase < PrimmBoss.PHASES - 1


func _show_result() -> void:
	if _result_shown:
		return
	_result_shown = true
	if script_banner != null:
		script_banner.clear_warning()  # no "Next turn: ..." over Victory
	_clear_toast()  # Nov 11 (late critic #6): no "Needs 2 energy" over Victory
	mode = Mode.OVER
	_refresh_ui()
	var won: bool = game.winner == 0
	if not context.arena_id.is_empty():
		won = ArenaDefs.find(context.arena_id).player_won(game)
	context.won = won
	# The fight is over: the battle song gives way to the area's music, with the result sting over it.
	_release_battle_music(0.5)
	# Overnight Oct 17, Part 12: a boss falls to its own track's climax (a sting cut from it), every other win to the victory sting.
	var boss_sting: String = boss_victory_sting()
	if won and not boss_sting.is_empty() and Audio.music != null and Audio.music.sting(boss_sting):
		Audio.sfx(&"victory_layer")
	else:
		Audio.sfx(&"victory" if won else &"defeat")
	# Battle feel, Part C: a short end sequence before the result panel: the banner, the losing plate knocked out, and a
	# gold shower on a win. Fast and Very Fast shorten it.
	hud.hide_preview()  # critic 12 #13: no card tooltip over the result
	_hovered_view = null
	hud.show_banner(("Phase broken!" if _is_phase_break(won) else "Victory!") if won else ("Draw" if game.is_draw else "Defeat"), UIStyle.GOLD if won else Color("e06a5a"), 1.4 / maxf(board.speed, 1.0))  # critic 12 #6: solid until the panel
	if not game.is_draw and game.winner >= 0:
		hud.knock_out(1 - game.winner)
		fx.burst(hud.portrait_center(1 - game.winner), Color("ff8a5a"), 30, 320.0)
		fx.shake(10.0, 0.3)
	if won:
		for i: int in range(3):
			fx.burst(Vector2(600 + i * 380, 380), UIStyle.GOLD, 22, 340.0)
	await get_tree().create_timer(1.2 / maxf(board.speed, 1.0), false).timeout
	if tutorial != null:
		tutorial.queue_free()
		tutorial = null
	await board.clear_board()
	hud.clear_banner()  # Overnight Nov 17: the result word never sits over the panel's text
	var center: CenterContainer = CenterContainer.new()
	UIKit.full_rect(center)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_result_panel = center
	_overlay_layer.add_child(center)
	# Oct 19: the fight's own board fades in blurred behind the result panel (covering the HUD), the same backdrop the rewards use.
	_overlay_layer.z_index = 200  # above the board's trays (z 20-60) and the battle log (z 50)
	var backdrop: PostBattleBackdrop = PostBattleBackdrop.for_board(str(_screenshot_args.get("board", context.board_key)))
	_overlay_layer.add_child(backdrop)
	_overlay_layer.move_child(backdrop, 0)
	var panel: PanelContainer = UIKit.panel()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)
	var column: VBoxContainer = UIKit.vbox(14)
	panel.add_child(column)
	var title: String = "Victory!" if won else ("Draw" if game.is_draw else "Defeat")
	var title_label: Label = UIKit.label(title, &"TitleLabel", 84, UIStyle.GOLD if won else Color("e06a5a"), HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(title_label)
	var rounds: int = BattleHud.round_of(game.turn)
	var rounds_text: String = "%d turn%s" % [rounds, "" if rounds == 1 else "s"]  # Fix pass Nov 7 (Part 5): "in 1 turn"; Fable pass Nov 10: turns, not rounds
	var detail: String = "You defeated %s in %s." % [context.enemy_name, rounds_text] if won else "%s wins after %s." % [plate_name(context), rounds_text]
	if game.is_draw:
		detail = "Neither side could finish the game."
	if _is_phase_break(won):
		var next_phase: PrimmBoss.Phase = PrimmBoss.phase(context.boss_phase + 1)
		title_label.text = "Phase %d Broken" % (context.boss_phase + 1)
		detail = "%s is not finished. He straightens his cuffs and begins again: %s." % [Villain.display_name(), next_phase.title()]
	if not context.arena_id.is_empty():
		var arena_encounter: ArenaEncounter = ArenaDefs.find(context.arena_id)
		var arena_story: StoryText = StoryText.shared()
		if arena_encounter.is_puzzle():
			title_label.text = "Puzzle Solved!" if won else "Puzzle Failed"
			detail = arena_story.text("arena.puzzle.won" if won else "arena.puzzle.lost")
		elif arena_encounter.deck_puzzle:
			# Nov 26 night (Part A2): Octavia's deck-building puzzles
			title_label.text = "Puzzle Solved!" if won else "Not This Time"
			detail = DeckPuzzles.result_line(arena_encounter.id, won, DeckPuzzles.is_won(arena_encounter.id, Session.flags))
		else:
			detail = arena_story.text("arena.won.first" if won and not Session.is_arena_cleared(context.arena_id) else ("arena.won.replay" if won else "arena.lost"))
	column.add_child(UIKit.label(detail, &"", 24, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER))
	if conceded and not won:
		# Dec 9 night (Part B1): the defeat panel says it was a concede (everything else on it is the ordinary loss)
		var gave_up: Label = UIKit.label("You conceded this duel.", &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
		gave_up.name = "ConcededNote"
		column.add_child(gave_up)
	# Fable Nov 20 (Part 7): a solved puzzle says what the player just did (the synergy, in a sentence or two)
	if won and not context.arena_id.is_empty() and ArenaDefs.find(context.arena_id) != null and not ArenaDefs.find(context.arena_id).lesson.is_empty():
		var lesson: Label = UIKit.label("What you just did: %s" % ArenaDefs.find(context.arena_id).lesson, &"", 21, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		lesson.name = "PuzzleLesson"
		lesson.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lesson.custom_minimum_size = Vector2(980, 0)
		column.add_child(lesson)
	if context.zone_battle:
		var zone_note: String = "Your HP stays as it is - there is no healing after a battle in the zone. Heal at the hub." if won else "Declared Deceased. You will wake at the hub with full HP; the cards and gold you have won are yours to keep."  # Fable pass Nov 10 (Part 4.1): no "losing costs nothing"
		column.add_child(UIKit.label(zone_note, &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	elif not won and not context.practice and context.town_npc_id.is_empty():
		# Oct 31 - Nov 1 (late-game critic #15): "the dungeon" only when there is one (a fight outside a run said it too).
		# Fix pass Nov 7 (owner decisions D1, D2): no penalty; a dungeon starts over.
		# Fable pass Nov 10 (Part 4.1): plain words - a dungeon starts over from its first room; what was won stays won. No "losing costs nothing".
		var where: String = "You come to, a little bruised."
		if Session.run != null:
			# Dec 8 (Part B4): the place by name ("the respawn point" before)
			var wake_place: String = Session.loss_wake_place()
			where = "You are carried out to %s at full HP. The dungeon starts over from its first room." % (wake_place if not wake_place.is_empty() else "the Shuffle House")
		var kept: String = "The cards and gold you already won are kept."
		if Session.can_retry_primm(context):
			where = primm_defeat_text()  # Fable Nov 12c (A9): two choices, in plain words
		if Session.can_retry_first_duel(context):
			where = first_duel_defeat_text()  # Dec 31 (Part E): the first duel can be fought again at once
		var note: Label = UIKit.label("%s %s" % [where, kept], &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
		note.name = "DefeatNote"
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # A9: the two-choice text is three sentences (it ran off both edges)
		note.custom_minimum_size = Vector2(640, 0)
		column.add_child(note)
	# Fresh eyes round 2 (Oct 31): a short recap after a loss - what beat you (the biggest damage source, in numbers) and one tip read from
	# how the fight went. The first critic lost twice and could not say why.
	if not won and not game.is_draw:
		var recap: PanelContainer = UIKit.panel(&"DarkPanel")
		recap.name = "DefeatRecap"
		var recap_box: VBoxContainer = UIKit.vbox(6)
		recap.add_child(recap_box)
		recap_box.add_child(UIKit.label("What beat you", &"HeadingLabel", 24, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
		for line: String in defeat_recap_lines():
			var text: Label = UIKit.label(line, &"", 21, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
			text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			text.custom_minimum_size = Vector2(500, 0)
			recap_box.add_child(text)
		column.add_child(recap)
	elif not won and not context.town_npc_id.is_empty():
		column.add_child(UIKit.label("You can challenge them again anytime.", &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER))
	if Session.can_retry_primm(context):
		# Fable Nov 12c (A9): a loss to the final boss in any phase - fight him again from Phase 1, or leave the castle
		var row: HBoxContainer = UIKit.hbox(18)
		row.name = "PrimmDefeatChoices"
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		var again: FancyButton = FancyButton.make(primm_retry_label(), &"PrimaryButton", Vector2(300, 60))
		again.name = "FightAgain"
		again.pressed.connect(_retry_primm)
		row.add_child(again)
		var leave: FancyButton = FancyButton.make(PRIMM_LEAVE_LABEL, &"", Vector2(260, 60))
		leave.name = "LeaveCastle"
		leave.pressed.connect(_continue)
		row.add_child(leave)
		column.add_child(row)
		# Dec 31: a FancyButton turns its focus off as it enters the tree, so the two are made focusable after that (set before, the
		# grab below did nothing but warn, and "Leave the castle" could never be the lit button)
		again.focus_mode = Control.FOCUS_ALL
		leave.focus_mode = Control.FOCUS_ALL
		again.call_deferred(&"grab_focus")
	elif Session.can_retry_first_duel(context):
		# Dec 31 (Part E): a lost first duel - try it again at once, or leave the cave (the Nov 7 rule: the clearing, the cave over)
		var duel_row: HBoxContainer = UIKit.hbox(18)
		duel_row.name = "FirstDuelChoices"
		duel_row.alignment = BoxContainer.ALIGNMENT_CENTER
		var try_again: FancyButton = FancyButton.make(FIRST_DUEL_RETRY_LABEL, &"PrimaryButton", Vector2(260, 60))
		try_again.name = "TryAgain"
		try_again.pressed.connect(_retry_first_duel)
		duel_row.add_child(try_again)
		var leave_cave: FancyButton = FancyButton.make(FIRST_DUEL_LEAVE_LABEL, &"", Vector2(260, 60))
		leave_cave.name = "LeaveCave"
		leave_cave.pressed.connect(_continue)
		duel_row.add_child(leave_cave)
		column.add_child(duel_row)
		try_again.focus_mode = Control.FOCUS_ALL  # after entering the tree (see Primm's buttons above)
		leave_cave.focus_mode = Control.FOCUS_ALL
		try_again.call_deferred(&"grab_focus")
	else:
		var button: FancyButton = FancyButton.make("Continue", &"PrimaryButton", Vector2(240, 60))
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		button.pressed.connect(_continue)
		column.add_child(button)
	UIKit.pop_in(panel)
	PadFocus.register(center)
	if won:
		for i: int in range(5):
			fx.burst(Vector2(400 + i * 280, 300), UIStyle.GOLD, 26, 380.0)


const PRIMM_LEAVE_LABEL: String = "Leave the castle"
const FIRST_DUEL_RETRY_LABEL: String = "Try again"
const FIRST_DUEL_LEAVE_LABEL: String = "Leave the cave"


## The defeat screen's words after a lost first duel.
static func first_duel_defeat_text() -> String:
	return "%s: the same duel from its first turn, with your HP full.
%s: you wake in the forest clearing at full HP, and the cave starts over from its first room." % [FIRST_DUEL_RETRY_LABEL, FIRST_DUEL_LEAVE_LABEL]


func _retry_first_duel() -> void:
	if _retrying:
		return
	_retrying = true
	finished.emit(false)
	Session.retry_first_duel(context)


static func primm_retry_label() -> String:
	return "Fight %s again" % Villain.display_name()


## The defeat screen's words after a loss to the final boss (any phase).
static func primm_defeat_text() -> String:
	return "%s: back to the beginning of Phase 1, with your HP full and the freed leaders' boons. The castle's earlier rooms are not replayed.
%s: you are carried out to the respawn point, and the castle starts over from its first room." % [primm_retry_label(), PRIMM_LEAVE_LABEL]


var _retrying: bool = false


func _retry_primm() -> void:
	if _retrying:
		return
	_retrying = true
	finished.emit(false)
	Session.retry_primm_fight(context)


func _continue() -> void:
	finished.emit(context.won)
	if context.practice:
		Session.end_item_battle()  # Nov 26 day (Part B): an item kept for a second use goes with the fight
		SceneManager.go_to_town()
	else:
		Session.complete_battle(context)


func _flag(key: String) -> bool:
	return str(_screenshot_args.get(key, "false")) in ["true", "1"]


func screenshot_ready() -> bool:
	if _flag("wait_result"):
		return mode == Mode.OVER and _result_panel != null
	return true


## Lets an AI play the human seat (tests, screenshots) and wakes the loop if it is waiting.
func set_bot(bot: AIPlayer, until_turn: int = 100000) -> void:
	human_bot = bot
	bot_until_turn = until_turn
	if _mulligan_panel != null:
		_mulligan_panel.queue_free()
		_mulligan_panel = null
	if not busy and mode != Mode.OVER:
		_drive()


func _exit_tree() -> void:
	UiSkin.set_targeting(false)
	_release_battle_music(0.8)


## The battle's song is an override over the area track: handing it back resumes the area's music where it left off.
func _release_battle_music(fade: float) -> void:
	if _music_token != 0:
		Audio.pop_music(_music_token, fade)
		_music_token = 0
