extends GutTest
## Overnight Oct 30-31, Part 6: the dialogue presentation - any key completes the line then advances (Esc, F keys and lone modifiers keep
## their jobs), the previous speaker of a back-and-forth stays on the other side dimmed while the next one speaks, a lone line sends the
## listener away. No line text changes.

var box: DialogueBox


func before_each() -> void:
	NpcRegistry.reset()
	Portraits.reset()
	var host: Control = Control.new()
	host.size = Vector2(1920, 1080)
	add_child_autofree(host)
	box = DialogueBox.new()
	host.add_child(box)


func _key(code: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	return event


func test_any_key_advances_but_not_escape_f_keys_or_shift() -> void:
	assert_true(DialogueBox.is_advance_key(_key(KEY_W)), "a letter")
	assert_true(DialogueBox.is_advance_key(_key(KEY_ENTER)))
	assert_false(DialogueBox.is_advance_key(_key(KEY_ESCAPE)), "Esc keeps the pause menu")
	assert_false(DialogueBox.is_advance_key(_key(KEY_F8)), "F8 keeps the report dialog")
	assert_false(DialogueBox.is_advance_key(_key(KEY_SHIFT)), "Shift (sprint) alone does nothing")
	var echo: InputEventKey = _key(KEY_W)
	echo.echo = true
	assert_false(DialogueBox.is_advance_key(echo), "a held key does not run through the lines")


func test_a_key_completes_the_line_then_closes() -> void:
	box.start("Elder Maren", ["A line long enough to still be typing when the key comes."] as Array[String])
	await wait_frames(2)
	box._unhandled_input(_key(KEY_K))
	assert_true(box.active, "the first press completes the line")
	box._unhandled_input(_key(KEY_K))
	assert_false(box.active, "the second closes it")


func test_the_last_speaker_listens_dimmed_on_the_other_side() -> void:
	box.start("Elder Maren", ["Welcome."] as Array[String])
	await wait_frames(2)
	box.press()
	box.press()
	assert_false(box.active)
	box.start("", ["I should find the way out."] as Array[String], NpcRegistry.PLAYER_ID)
	await wait_frames(2)
	var listener: PortraitView = box.listener_view()
	assert_true(listener.shown, "Maren stays up while the hero answers")
	assert_true(listener.listening)
	await wait_seconds(0.6)
	assert_lt(float(listener.get("_brightness")), PortraitView.IDLE_BRIGHTNESS, "dimmed")


func test_a_lone_conversation_has_no_listener() -> void:
	box.start("Elder Maren", ["Welcome."] as Array[String])
	await wait_frames(2)
	assert_false(box.listener_view().shown)
	box.press()
	box.press()
	await wait_seconds(0.9)
	box.start("Elder Maren", ["Again."] as Array[String])
	await wait_frames(2)
	assert_false(box.listener_view().shown, "the same speaker, or a long pause, is not a back-and-forth")


## Dec 18 (trailer v2, "the dialogue portraits overlap"): in a back-and-forth nobody changes sides and nobody fades out and in again.
func test_speakers_keep_their_sides_through_a_back_and_forth() -> void:
	box.start("Elder Maren", ["Welcome."] as Array[String])
	await wait_seconds(0.5)
	var maren_view: PortraitView = box.get("_portrait") as PortraitView
	var maren_right: bool = maren_view.on_right()
	box.press()
	box.press()
	box.start("", ["I should find the way out."] as Array[String], NpcRegistry.PLAYER_ID)
	await wait_frames(2)
	var hero_view: PortraitView = box.get("_portrait") as PortraitView
	assert_ne(hero_view, maren_view, "the hero has the other portrait")
	assert_eq(box.listener_view(), maren_view, "Maren's portrait is the one that listens: the same node, not a new one")
	assert_eq(maren_view.on_right(), maren_right, "Maren stays on her side")
	assert_ne(hero_view.on_right(), maren_right, "the hero takes the free side")
	assert_true(maren_view.shown and maren_view.visible)
	assert_gt(maren_view.modulate.a, 0.8, "she never faded out (the old swap went through nothing)")
	await wait_seconds(0.5)
	box.press()
	box.press()
	box.start("Elder Maren", ["Then go north."] as Array[String])
	await wait_frames(2)
	assert_eq(box.get("_portrait"), maren_view, "Maren speaks again from where she stands")
	assert_eq(box.listener_view(), hero_view, "and the hero listens from where he stands")
	assert_eq(maren_view.on_right(), maren_right)
	assert_false(maren_view.listening)
	assert_true(hero_view.listening)
	assert_gt(hero_view.modulate.a, 0.8)
	assert_gt(maren_view.modulate.a, 0.8)


func test_the_same_speaker_going_on_keeps_the_portrait_up() -> void:
	box.start("Elder Maren", ["Welcome."] as Array[String])
	await wait_seconds(0.5)
	var view: PortraitView = box.get("_portrait") as PortraitView
	box.press()
	box.press()
	box.start("Elder Maren", ["One more thing."] as Array[String])
	await wait_frames(2)
	assert_eq(box.get("_portrait"), view)
	assert_gt(view.modulate.a, 0.5, "no fade from nothing between two boxes of one speaker")
	assert_false(box.listener_view().shown, "nobody else was in the exchange")


## The exchange is timed on the game's clock, not the wall clock: a film made frame by frame (or a slow frame) changes nothing.
func test_an_exchange_is_timed_in_game_time() -> void:
	box.start("Elder Maren", ["Welcome."] as Array[String])
	await wait_frames(2)
	box.press()
	box.press()
	OS.delay_msec(900)  # a long wall-clock stall with no game time passing
	box.start("", ["I should find the way out."] as Array[String], NpcRegistry.PLAYER_ID)
	await wait_frames(2)
	assert_true(box.listener_view().shown, "still one exchange: no game time went by")
