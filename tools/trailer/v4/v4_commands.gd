extends RefCounted
## Trailer V4 (Dec 31): the director's commands for filming a LEGAL fight (docs/trailer/v4_package/01_Direction.md, "Real combat
## rule"). A V4 take starts the game's own encounter from a campaign save with a fixed seed; the lead-in turns are played by
## `V4TakeBot` (the game's Elite AI in the player's seat, the foe's own AI opposite), exactly as the headless take finder played them;
## then the mouse takes over for the filmed turn. No card, unit, energy or HP is ever set by hand.
##   rngseed <n>                         the session's random seed, right before `dev encounter <id>` (the duel's own seed follows from it)
##   takebot <turn> [hold,ids|-] [signature]   the bot plays (fast) until the player's turn with that half-turn number begins; the cards
##                                       named are kept in hand; with a signature, the take stops if the table is not the one the finder saw
##   sign                                prints the table to the log
##   battlespeed <0..3>                  the battle speed, applied to the running battle at once
##   await_over [seconds]                waits for the duel's result panel
##   encounter <spec id>                 starts the game's own encounter (DevActions.make_encounter_battle) on the board the real fight
##                                       is fought on: the Dev Menu's "freed:<zone>" and "zone:final" groups have no board of their own (a
##                                       dev-tool gap), the real fights use the zone's board (GameSession._zone_board_key)
##   bossfight <zone key>                a zone's own boss fight with its real rules (the dungeon's boss room)
##   nomusic                             the game's music bus is muted for this take (the trailer has its own score; effects stay)
##   waitbutton <text> [seconds]         waits until that button can be pressed, then the mouse clicks it
##   endturn                             the mouse clicks the End Turn button (and "End Turn" in the game's own "are you sure" box)
##   handcard <id> [hover seconds]       the mouse goes to a card in the hand, rests on it, and clicks the same spot (the director's
##                                       overcard + clickcard aims a second time at the raised card and can miss the first card of a fan)

const COMMANDS: PackedStringArray = ["rngseed", "takebot", "sign", "battlespeed", "await_over", "endturn", "handcard", "encounter", "nomusic", "waitbutton", "bossfight"]
const V4Ctx: GDScript = preload("res://tools/trailer/v4/v4_ctx.gd")
const V4TakeBot: GDScript = preload("res://tools/trailer/v4/v4_take_bot.gd")


static func handles(command: String) -> bool:
	return COMMANDS.has(command)


static func _set_speed(battle: BattleScreen, speed: int) -> void:
	Settings.battle_speed = clampi(speed, 0, Settings.BATTLE_SPEEDS.size() - 1)
	if battle != null:
		battle.board.speed = Settings.battle_speed_scale()
		battle.hud.set_speed_label()


static func run(director: Node, command: String, parts: PackedStringArray, _rest: String) -> void:
	var tree: SceneTree = director.get_tree()
	match command:
		"rngseed":
			Session.rng.seed = int(parts[1]) if parts.size() > 1 else 1
		"nomusic":
			var bus: int = AudioServer.get_bus_index(Settings.BUS_MUSIC)
			if bus >= 0:
				AudioServer.set_bus_mute(bus, true)
		"bossfight":
			# Dec 31 (store screenshots): a zone's own boss fight, started the way the dungeon starts it (the zone run, the dungeon's
			# map, the boss room), so the fight carries its real rules. `bossfight <zone key>`
			var zone_key: String = parts[1] if parts.size() > 1 else ""
			Session.ensure_game()
			Session.zone_run = ZoneRun.enter(zone_key, Session.profile, Session.deck)
			Session.dungeon_key = zone_key
			Session.dungeon_map = MainDungeons.build_map(zone_key)
			Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
			Session.main_dungeon_active = true
			var boss_context: BattleContext = Session.make_dungeon_battle(Session.dungeon_map.boss())
			Session.start_battle(boss_context)
			director.call("_say", "  bossfight %s: %s on board %s" % [zone_key, boss_context.enemy_name, boss_context.board_key])
			for i: int in range(180):
				if tree.current_scene is BattleScreen:
					break
				await tree.process_frame
		"encounter":
			var spec_id: String = parts[1] if parts.size() > 1 else ""
			Session.ensure_game()
			var context: BattleContext = DevActions.make_encounter_battle(spec_id)
			if context == null:
				director.call("_warn", "encounter %s: no such encounter" % spec_id)
				director.set("_stop", true)
				return
			if context.board_key.is_empty():
				if spec_id.begins_with("freed:"):
					context.board_key = "zone:%s" % spec_id.get_slice(":", 1)
				elif spec_id.begins_with("zone:final:"):
					context.board_key = str(Session.call("_zone_board_key", CapitalZone.ID, spec_id.get_slice(":", 2)))
			Session.start_battle(context)
			director.call("_say", "  encounter %s: %s on board %s" % [spec_id, context.enemy_name, context.board_key])
			for i: int in range(180):
				await tree.process_frame
		"waitbutton":
			var seconds_text: String = parts[parts.size() - 1] if parts.size() > 2 and parts[parts.size() - 1].is_valid_float() else ""
			var label: String = _rest.trim_suffix(seconds_text).strip_edges()
			var wait_pointer: UiDriver = director.get("mouse") as UiDriver
			var tries: int = int((float(seconds_text) if not seconds_text.is_empty() else 6.0) * 60.0)
			var found: Button = null
			while tries > 0 and found == null:
				tries -= 1
				found = wait_pointer.find_button(label)
				if found == null:
					await tree.process_frame
			if found == null:
				director.call("_warn", "waitbutton %s: never appeared" % label)
			else:
				await wait_pointer.click(wait_pointer.button_center(found))
				await wait_pointer.frames(4)
		"endturn":
			var end_battle: BattleScreen = director.call("_find_battle") as BattleScreen
			var pointer: UiDriver = director.get("mouse") as UiDriver
			if end_battle == null or not end_battle.hud.end_turn_button.is_visible_in_tree():
				director.call("_warn", "endturn: no End Turn button to click")
				return
			await pointer.click(end_battle.hud.end_turn_button.get_global_rect().get_center())
			for i: int in range(20):
				await tree.process_frame
			var box: Node = tree.root.find_child("EndTurnConfirm", true, false)
			if box != null:
				var yes: Button = pointer.find_button("End Turn", box)
				if yes != null:
					await pointer.click(pointer.button_center(yes))
		"handcard":
			var uid: int = int(director.call("_card_uid", parts[1] if parts.size() > 1 else ""))
			if uid == 0:
				director.call("_warn", "handcard %s: not in the hand" % _rest)
				return
			var spot: Vector2 = director.call("_card_center", uid)
			var hand_pointer: UiDriver = director.get("mouse") as UiDriver
			await hand_pointer.call("glide", spot)
			await hand_pointer.seconds(float(parts[2]) if parts.size() > 2 else 0.4)
			await hand_pointer.press(spot)
			await hand_pointer.release(spot)
			await hand_pointer.frames(4)
		"battlespeed":
			_set_speed(director.call("_find_battle") as BattleScreen, int(parts[1]) if parts.size() > 1 else 0)
		"sign":
			var sign_battle: BattleScreen = director.call("_find_battle") as BattleScreen
			if sign_battle != null:
				var sign_ctx: RefCounted = V4Ctx.new(sign_battle.game, sign_battle.ai, null)
				director.call("_say", "  table: %s\n  signature %s" % [str(sign_ctx.call("board_text")), str(V4Ctx.call("signature", sign_battle.game))])
		"await_over":
			var left: int = int((float(parts[1]) if parts.size() > 1 else 30.0) * 60.0)
			while left > 0:
				left -= 1
				var over_battle: BattleScreen = director.call("_find_battle") as BattleScreen
				if over_battle == null or over_battle.mode == BattleScreen.Mode.OVER:
					break
				await tree.process_frame
		"takebot":
			var until: int = int(parts[1]) if parts.size() > 1 else 1
			var held: PackedStringArray = PackedStringArray()
			if parts.size() > 2 and parts[2] != "-":
				held = parts[2].split(",", false)
			var wait: int = 60 * 60
			var battle: BattleScreen = null
			while wait > 0 and battle == null:
				wait -= 1
				battle = director.call("_find_battle") as BattleScreen
				if battle != null and battle.game == null:
					battle = null
				await tree.process_frame
			if battle == null:
				director.call("_warn", "takebot: no battle")
				director.set("_stop", true)
				return
			battle.ai.deterministic = true  # the foe's own AI without its wall-clock cut-off: the same decisions as in the finder
			var bot: AIPlayer = V4TakeBot.call("make", held) as AIPlayer
			var speed_before: int = Settings.battle_speed
			_set_speed(battle, 3)
			battle.set_bot(bot, until)
			var game: GameState = battle.game
			var frames: int = 60 * 900
			while frames > 0 and not game.is_over():
				frames -= 1
				if game.turn >= until and not battle.busy and battle.mode == BattleScreen.Mode.MAIN and game.active == 0:
					break
				if battle.busy and battle.script_banner != null and battle.script_banner.is_waiting():
					await BattlePilot.answer_event(director.get("driver") as UiDriver, battle)
				await tree.process_frame
			battle.human_bot = null
			_set_speed(battle, speed_before)
			var ctx: RefCounted = V4Ctx.new(game, battle.ai, bot)
			var signature: String = str(V4Ctx.call("signature", game))
			director.call("_say", "  takebot: handed over at half-turn %d; signature %s\n  table: %s" % [game.turn, signature, str(ctx.call("board_text"))])
			if game.is_over() or frames <= 0:
				director.call("_warn", "takebot: the duel ended or ran out of time before half-turn %d" % until)
				director.set("_stop", true)
			elif parts.size() > 3 and parts[3] != signature:
				director.call("_warn", "takebot: the table is not the one the finder saw (signature %s, expected %s): this take is not filmed" % [signature, parts[3]])
				director.set("_stop", true)
			await tree.process_frame
