class_name FightCap
extends RefCounted
## Dec 16 night (Part C, the draft smoke's one unexplained hang): a turn and action cap for every fight the smokes and sims play
## themselves, with a dump of the fight when it is passed, and a stall watchdog for the one case a cap cannot see (a single
## action that never returns).
##   var cap: FightCap = FightCap.begin(game, "draft smoke: gourmand fight 2")
##   while not game.is_over():
##       if not cap.step(action.describe()): break    # false = over the cap: the dump is written, the fight is a failure
##   cap.finish()
## A dump holds the seed, the turn, both seats (HP, hand, field, traps, resources, deck and Refuse Pile sizes), the last 50
## actions and the rules in force: `_logs/hang/hang_<label>_<n>.txt` (`dump_dir`).
## The watchdog (`watch_stalls`) is one thread for the process: when the fight in hand has not finished an action for
## `STALL_SECONDS`, it writes the dump from the last turn's snapshot (the stuck thread cannot be asked) and ends the process with
## exit code 3, so a hang costs three minutes and names its fight instead of forty minutes and nothing.

const MAX_TURNS: int = 60
const MAX_ACTIONS: int = 5000
const KEEP_ACTIONS: int = 50
const STALL_SECONDS: float = 180.0
const SLOW_ACTION_SECONDS: float = 20.0
const MAX_DUMPS: int = 20

static var dump_dir: String = "res://_logs/hang"
static var dumps_written: int = 0
## Every dump written by this process (paths), for the smoke's summary.
static var dump_paths: Array[String] = []
## Fights that went over a cap, and single actions slower than SLOW_ACTION_SECONDS (label -> seconds).
static var capped: Array[String] = []
static var slow_actions: Array[String] = []
## Called with the game at a slow step (a tool's own measurements); unset in the game.
static var on_slow: Callable = Callable()

static var _mutex: Mutex = Mutex.new()
static var _thread: Thread = null
static var _stop: bool = false
static var _beat_msec: int = 0
static var _beat_label: String = ""
static var _beat_snapshot: String = ""
static var _beat_actions: PackedStringArray = []
static var _beat_now: String = ""

var game: GameState
var label: String = ""
var actions: int = 0
var over: bool = false
var why: String = ""
var _recent: PackedStringArray = []
var _turn_seen: int = -1
var _step_started: int = 0


static func begin(game_state: GameState, fight_label: String) -> FightCap:
	var cap: FightCap = FightCap.new()
	cap.game = game_state
	cap.label = fight_label
	cap._beat("the fight begins", true)
	return cap


## Counts one action about to be applied. False when the fight is over a cap (dumped; the caller ends it as a failure).
func step(what: String) -> bool:
	var now: int = Time.get_ticks_msec()
	if _step_started > 0 and float(now - _step_started) / 1000.0 >= SLOW_ACTION_SECONDS:
		slow_actions.append("%s: %.0f s for '%s' (turn %d)" % [label, float(now - _step_started) / 1000.0, _recent[_recent.size() - 1] if not _recent.is_empty() else "?", game.turn])
		# the board as it stands now, with what was done last: a slow step is where a hang would begin
		if on_slow.is_valid():
			on_slow.call(game)
		write_dump("a slow step: %.0f s between two actions (the last action and the thinking after it), now about to do '%s'" % [float(now - _step_started) / 1000.0, what])
	_step_started = now
	actions += 1
	_recent.append("t%d seat %d: %s" % [game.turn, game.awaiting_player(), what])
	if _recent.size() > KEEP_ACTIONS:
		_recent.remove_at(0)
	_beat(what, game.turn != _turn_seen)
	_turn_seen = game.turn
	if actions > MAX_ACTIONS:
		_fail("more than %d actions" % MAX_ACTIONS)
	elif game.turn > MAX_TURNS:
		_fail("more than %d turns" % MAX_TURNS)
	elif game.chain_cuts > 0 and not has_meta(&"cut_seen"):
		# the game's own loop limit stopped a chain of triggers: play goes on, but the fight is written down
		set_meta(&"cut_seen", true)
		write_dump("a chain of triggers was cut by the loop limit (%d)" % AbilityRunner.MAX_CHAIN)
	return not over


## After the fight's loop: a fight that did not end, or that only ended at the turn limit, is written down as a failure too.
func finish() -> void:
	if not over:
		if not game.is_over():
			_fail("the fight did not end within %d actions" % actions)
		elif game.winner < 0 and game.turn >= MAX_TURNS:
			_fail("the fight ran to the turn limit (turn %d) with no winner" % game.turn)
	end()


func end() -> void:
	_mutex.lock()
	if _beat_label == label:
		_beat_label = ""
		_beat_msec = 0
	_mutex.unlock()


func _fail(reason: String) -> void:
	over = true
	why = reason
	capped.append("%s: %s" % [label, reason])
	write_dump(reason)
	end()


func _beat(what: String, new_turn: bool) -> void:
	var snapshot: String = describe(game) if new_turn else ""
	_mutex.lock()
	_beat_msec = Time.get_ticks_msec()
	_beat_label = label
	_beat_now = what
	_beat_actions = _recent.duplicate()
	if new_turn:
		_beat_snapshot = snapshot
	_mutex.unlock()


func write_dump(reason: String) -> String:
	return _write(label, reason, describe(game), _recent)


static func _write(fight_label: String, reason: String, state_text: String, recent: PackedStringArray) -> String:
	if dumps_written >= MAX_DUMPS:
		return ""
	dumps_written += 1
	var dir: String = ProjectSettings.globalize_path(dump_dir)
	DirAccess.make_dir_recursive_absolute(dir)
	var safe: String = fight_label.validate_filename().replace(" ", "_").left(60)
	var path: String = "%s/hang_%s_%d_%d.txt" % [dir, safe, OS.get_process_id(), dumps_written]
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return ""
	file.store_string("FIGHT STOPPED: %s\nfight: %s\nwhen: %s\n\n%s\n\nthe last %d actions (oldest first):\n%s\n" % [reason, fight_label,
		Time.get_datetime_string_from_system(), state_text, recent.size(), "\n".join(recent)])
	file.close()
	dump_paths.append(path)
	return path


## The fight as text: seed, turn, each seat's HP, hand, field, traps, resources, pile sizes, and the rules in force.
static func describe(state: GameState) -> String:
	if state == null:
		return "(no game)"
	var lines: PackedStringArray = []
	lines.append("seed %d, turn %d, active seat %d, stage %d, phase %d, winner %d, chain cuts %d" % [state.options.rng_seed if state.options != null else 0,
		state.turn, state.active, int(state.stage), int(state.phase), state.winner, state.chain_cuts])
	for player: PlayerState in state.players:
		lines.append("")
		lines.append("seat %d '%s': HP %d/%d, deck %d, Refuse Pile %d, infrastructure %d, resources %d, table tokens %d" % [player.index, player.player_name, player.hp,
			player.max_hp, player.deck.size(), player.refuse_pile.size(), player.infrastructure.size(), player.resources.size(), player.tokens.size()])
		lines.append("  hand (%d): %s" % [player.hand.size(), _names(player.hand)])
		var field: PackedStringArray = []
		for card: CardInstance in player.field:
			if card.data.is_unit():
				field.append("%s %d/%d%s" % [card.data.display_name, state.get_attack(card), state.get_defense(card), " (exhausted)" if card.exhausted else ""])
			else:
				field.append(card.data.display_name)
		lines.append("  field (%d): %s" % [player.field.size(), ", ".join(field)])
		lines.append("  traps (%d): %s" % [player.traps.size(), _names(player.traps)])
		var rules: PackedStringArray = []
		for origin: Dictionary in player.modifiers.origins:
			rules.append(str(origin.get("name", "?")))
		var kinds: PackedStringArray = []
		for modifier: Modifier in player.modifiers.modifiers:
			kinds.append("%s=%d" % [str(Modifier.Kind.keys()[int(modifier.kind)]), modifier.value])
		lines.append("  rules: %s" % ", ".join(rules))
		lines.append("  modifiers: %s" % ", ".join(kinds))
	return "\n".join(lines)


static func _names(cards: Array[CardInstance]) -> String:
	var counts: Dictionary = {}
	for card: CardInstance in cards:
		counts[card.data.display_name] = int(counts.get(card.data.display_name, 0)) + 1
	var parts: PackedStringArray = []
	for key: Variant in counts.keys():
		parts.append(str(key) if int(counts[key]) == 1 else "%s x%d" % [str(key), int(counts[key])])
	return ", ".join(parts)


## Starts the stall watchdog (once a process; a smoke or sim calls it first thing).
static func watch_stalls() -> void:
	if _thread != null:
		return
	_stop = false
	_thread = Thread.new()
	_thread.start(_watch)


static func stop_watching() -> void:
	if _thread == null:
		return
	_stop = true
	_thread.wait_to_finish()
	_thread = null


static func _watch() -> void:
	while not _stop:
		OS.delay_msec(2000)
		_mutex.lock()
		var since: float = float(Time.get_ticks_msec() - _beat_msec) / 1000.0 if _beat_msec > 0 else 0.0
		var fight_label: String = _beat_label
		var snapshot: String = _beat_snapshot
		var recent: PackedStringArray = _beat_actions.duplicate()
		var now: String = _beat_now
		_mutex.unlock()
		if fight_label.is_empty() or since < STALL_SECONDS:
			continue
		var path: String = _write(fight_label, "STALLED: no action finished for %.0f s; the action in hand: '%s' (the state below is from the start of that turn)" % [since, now], snapshot, recent)
		printerr("FightCap: %s stalled for %.0f s in '%s'. Dump: %s" % [fight_label, since, now, path])
		OS.kill(OS.get_process_id())
		return
