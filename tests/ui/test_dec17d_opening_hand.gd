extends GutTest
## Dec 17 day, Part B: the Opening-hand box (Keep Hand / Mulligan) is on top of everything on the table. Elowen, who starts the
## Dr. Siphon fight on the player's field, was drawn over its buttons: the box was a plain child of the overlay at z 0, and a
## card on the field is lifted above that. The box now has its own canvas layer (BattleHud.MODAL_LAYER); `OpeningHandGuard`
## lists whatever draws over it, and the smoke (tools/opening_hand_check.gd) asks it in every ally and start-of-fight display fight.

const CHECK: String = "res://tools/opening_hand_check.gd"

var _screen: BattleScreen
var _bot: RefCounted


func before_each() -> void:
	Session.save_enabled = false
	_bot = (load(CHECK) as GDScript).new() as RefCounted
	OpeningHandGuard.old_fault = false


func after_each() -> void:
	OpeningHandGuard.old_fault = false
	if _screen != null and is_instance_valid(_screen):
		_screen.queue_free()
	_screen = null
	Session.pending_battle = null
	_bot.call("_leave")
	await get_tree().process_frame


func _until(condition: Callable, limit: float) -> bool:
	var waited: float = 0.0
	while waited < limit:
		if bool(condition.call()):
			return true
		await get_tree().process_frame
		waited += get_process_delta_time()
	return bool(condition.call())


## Dr. Siphon's fight with Elowen rescued, at its opening hand.
func _siphon_with_elowen() -> void:
	Session.pending_battle = _bot.call("_lab", true) as BattleContext
	_screen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	_screen.screenshot_prepare({"no_tutorial": "true", "no_intro": "true", "fast": "true"})
	add_child(_screen)
	await _until(func() -> bool: return _screen.mode == BattleScreen.Mode.MULLIGAN and not _screen.mulligan_rect().size.is_zero_approx(), 10.0)
	for i: int in range(40):
		await get_tree().process_frame  # her card settles into the row


func test_the_box_has_its_own_layer_at_the_height_of_the_other_modals() -> void:
	await _siphon_with_elowen()
	var layer: CanvasLayer = _screen._mulligan_panel.get_parent() as CanvasLayer
	assert_not_null(layer, "the Opening-hand box lives on a canvas layer of its own")
	if layer == null:
		return
	assert_eq(layer.layer, BattleHud.MODAL_LAYER)
	for other: int in [BattleHud.TIP_LAYER, BattleHud.TOAST_LAYER, BattleHud.BANNER_LAYER, BattleHud.PROMPT_LAYER]:
		assert_gt(layer.layer, other, "above the tips, toasts, banners and prompts")
	assert_gt(_screen.mulligan_rect().size.x, 300.0, "the tutorial still knows where the box is")


func test_elowen_is_on_the_field_and_under_the_box() -> void:
	await _siphon_with_elowen()
	assert_true(ProtocolJam.has_ally(_screen.game, 0), "she starts on the player's field")
	var ally: CardInstance = _screen.game.players[0].field[0]
	var view: CardView = _screen.board.view_for(ally.uid)
	assert_not_null(view)
	var card: Rect2 = view.get_global_transform() * Rect2(Vector2.ZERO, view.size)
	assert_true(card.intersects(_screen.mulligan_rect()), "her card stands where the box is (the owner's report)")
	assert_eq(OpeningHandGuard.covering(_screen), PackedStringArray(), "and nothing is over the box")


func test_the_guard_catches_the_old_layering() -> void:
	OpeningHandGuard.old_fault = true
	await _siphon_with_elowen()
	assert_null(_screen._mulligan_panel.get_parent() as CanvasLayer, "the old place: a plain child of the overlay")
	var over: PackedStringArray = OpeningHandGuard.covering(_screen)
	assert_eq(over.size(), 1, "her card is over the box: %s" % "; ".join(over))


func test_the_guard_catches_anything_put_over_the_box() -> void:
	await _siphon_with_elowen()
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = BattleHud.MODAL_LAYER + 5
	_screen.add_child(layer)
	var note: Label = Label.new()
	note.name = "AnAnnouncement"
	note.text = "A Defector joins you"
	note.position = _screen.mulligan_rect().get_center() - Vector2(40, 10)
	note.size = Vector2(240, 30)
	layer.add_child(note)
	await get_tree().process_frame
	assert_string_contains(OpeningHandGuard.describe(_screen), "AnAnnouncement")
	note.modulate.a = 0.0
	assert_eq(OpeningHandGuard.describe(_screen), "", "a faded-out thing covers nothing")
	note.modulate.a = 1.0
	note.position = Vector2(20, 20)
	assert_eq(OpeningHandGuard.describe(_screen), "", "nor one that is somewhere else")
	layer.layer = BattleHud.MODAL_LAYER - 5
	note.position = _screen.mulligan_rect().get_center()
	assert_eq(OpeningHandGuard.describe(_screen), "", "nor one that is under the box")
	layer.queue_free()


func test_the_mouse_reaches_keep_hand_first_and_space_keeps_the_hand() -> void:
	await _siphon_with_elowen()
	assert_true(await _bot.call("run_case", get_tree(), "siphon with Elowen", Callable(_bot, "_lab").bind(true), "mouse"), "the mouse: %s" % str(_bot.get("failures")))
	assert_true(await _bot.call("run_case", get_tree(), "siphon with Elowen", Callable(_bot, "_lab").bind(true), "space"), "Space: %s" % str(_bot.get("failures")))


func test_no_box_no_complaint_and_the_smoke_covers_every_kind_of_fight() -> void:
	assert_eq(OpeningHandGuard.covering(null), PackedStringArray())
	var names: Array[String] = []
	for plan: Array in _bot.call("plans") as Array[Array]:
		names.append(str(plan[0]))
	var all: String = "\n".join(names)
	for wanted: String in ["with Elowen", "Siphon alone", "with Flex", "Primm phase 1", "Primm phase 2", "Primm phase 3", "trial", "draft", "practice"]:
		assert_string_contains(all, wanted)
	assert_eq(names.size(), 12)
	assert_string_contains(FileAccess.get_file_as_string("res://tools/soak_bot.gd"), "OVER_OPENING_HAND", "the soak bot asks at every step")
