extends GutTest
## Dec 4, Part D4: buying several of the same thing at once. Tilly Tonic's item shop asks "how many?" with the same pop-up as a
## card that uses any number of a resource (- and +, the most the purse pays for, the total price, Confirm and Cancel; mouse,
## keyboard and controller); the pack shops ask too when the purse pays for more than one.

var _cover_before: bool = true


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	_cover_before = WorldCover.enabled
	WorldCover.enabled = false


func after_each() -> void:
	WorldCover.enabled = _cover_before
	InputDevice.set_kind(InputDevice.Kind.KEYBOARD)


func _tilly() -> ItemVendorScreen:
	var screen: ItemVendorScreen = ItemVendorScreen.new()
	add_child_autofree(screen)
	await wait_frames(3)
	return screen


func _action(name: StringName) -> InputEventAction:
	var event: InputEventAction = InputEventAction.new()
	event.action = name
	event.pressed = true
	return event


func _uses(item: ItemData) -> int:
	return Session.profile.item_uses_left(item) if Session.profile.owns_item(item) else 0


func test_the_most_is_what_the_purse_pays_for_or_the_stock_limit() -> void:
	assert_eq(QuantityAsk.most(349, 70), 4)
	assert_eq(QuantityAsk.most(350, 70), 5)
	assert_eq(QuantityAsk.most(69, 70), 0)
	assert_eq(QuantityAsk.most(100000, 70), QuantityAsk.MOST_AT_ONCE, "never an endless slider")
	assert_eq(QuantityAsk.most(100000, 70, 3), 3, "a stock limit counts")
	assert_eq(QuantityAsk.most(100, 70, 3), 1)
	assert_eq(QuantityAsk.total_text(3, 70, 500), "210 gold in all. You will have 290 gold left.")


func test_tilly_asks_how_many_and_sells_that_many() -> void:
	var screen: ItemVendorScreen = await _tilly()
	var item: ItemData = Session.content.item("healing_salve")
	var price: int = Session.effective_price(screen.stock.price_for(item.id))
	Session.gold = price * 4 + 10
	var before: int = _uses(item)
	screen._ask_to_buy(item, price)
	await wait_frames(2)
	var picker: AmountPicker = screen.quantity_picker
	assert_not_null(picker, "the \"how many?\" pop-up")
	assert_eq([picker.low, picker.high, picker.value], [1, 4, 1], "from 1 to the most the purse pays for, starting at 1")
	assert_true(picker.can_cancel)
	assert_not_null(picker.find_child("Minus", true, false))
	assert_not_null(picker.find_child("Plus", true, false))
	assert_not_null(picker.find_child("Confirm", true, false))
	assert_not_null(picker.find_child("Cancel", true, false))
	assert_true((picker.find_child("Prompt", true, false) as Label).text.contains("%d gold each" % price))
	assert_eq(picker.preview_text(), QuantityAsk.total_text(1, price, Session.gold))
	# the mouse: + twice
	(picker.find_child("Plus", true, false) as Button).pressed.emit()
	(picker.find_child("Plus", true, false) as Button).pressed.emit()
	assert_eq(picker.value, 3)
	assert_eq((picker.find_child("Preview", true, false) as Label).text, "%d gold in all. You will have %d gold left." % [price * 3, price + 10], "the total is shown as it changes")
	(picker.find_child("Confirm", true, false) as Button).pressed.emit()
	await wait_frames(3)
	assert_eq(Session.gold, price + 10)
	assert_eq(_uses(item), before + 3, "three more uses")
	assert_null(screen.quantity_picker, "the pop-up is gone")
	assert_true(screen._toast.text.contains("Bought 3 x %s" % item.display_name), screen._toast.text)


func test_cancel_buys_nothing() -> void:
	var screen: ItemVendorScreen = await _tilly()
	var item: ItemData = Session.content.item("healing_salve")
	var price: int = Session.effective_price(screen.stock.price_for(item.id))
	Session.gold = price * 3
	var before: int = _uses(item)
	screen._ask_to_buy(item, price)
	await wait_frames(2)
	screen.quantity_picker.step(1)
	(screen.quantity_picker.find_child("Cancel", true, false) as Button).pressed.emit()
	await wait_frames(3)
	assert_eq(Session.gold, price * 3)
	assert_eq(_uses(item), before)
	assert_null(screen.quantity_picker)


func _key(code: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	return event


func _pad(button: JoyButton) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	return event


func test_the_keyboard_and_the_controller_change_the_amount_and_confirm() -> void:
	var screen: ItemVendorScreen = await _tilly()
	var item: ItemData = Session.content.item("healing_salve")
	var price: int = Session.effective_price(screen.stock.price_for(item.id))
	Session.gold = price * 5
	var before: int = _uses(item)
	# the keyboard: arrows change it, End is the most, Enter confirms
	screen._ask_to_buy(item, price)
	await wait_frames(2)
	var picker: AmountPicker = screen.quantity_picker
	assert_true(picker.is_in_group(PadFocus.GROUP), "the controller's focus goes into the pop-up")
	get_viewport().push_input(_key(KEY_RIGHT))
	get_viewport().push_input(_key(KEY_RIGHT))
	get_viewport().push_input(_key(KEY_LEFT))
	assert_eq(picker.value, 2, "the arrow keys")
	get_viewport().push_input(_key(KEY_END))
	assert_eq(picker.value, 5, "End: the most")
	get_viewport().push_input(_key(KEY_LEFT))
	get_viewport().push_input(_key(KEY_LEFT))
	get_viewport().push_input(_key(KEY_ENTER))
	await wait_frames(3)
	assert_eq(_uses(item), before + 3, "Enter confirms")
	assert_eq(Session.gold, price * 2)
	# Escape cancels
	screen._ask_to_buy(item, price)
	await wait_frames(2)
	get_viewport().push_input(_key(KEY_ESCAPE))
	await wait_frames(3)
	assert_null(screen.quantity_picker, "Escape closes the pop-up")
	assert_eq(Session.gold, price * 2)
	assert_true(is_instance_valid(screen) and not screen.is_queued_for_deletion(), "and not the shop")
	# the controller: the D-pad changes it, A confirms, B cancels
	InputDevice.set_kind(InputDevice.Kind.PAD)
	screen._ask_to_buy(item, price)
	await wait_frames(2)
	get_viewport().push_input(_pad(JOY_BUTTON_DPAD_RIGHT))
	assert_eq(screen.quantity_picker.value, 2, "the D-pad")
	get_viewport().push_input(_pad(JOY_BUTTON_A))
	await wait_frames(3)
	assert_eq(_uses(item), before + 5, "A confirms")
	assert_eq(Session.gold, 0)
	Session.gold = price
	screen._ask_to_buy(item, price)
	await wait_frames(2)
	get_viewport().push_input(_pad(JOY_BUTTON_B))
	await wait_frames(3)
	assert_null(screen.quantity_picker, "B cancels")
	assert_eq(Session.gold, price)


func test_too_little_gold_is_refused_before_any_pop_up() -> void:
	var screen: ItemVendorScreen = await _tilly()
	var item: ItemData = Session.content.item("healing_salve")
	var price: int = Session.effective_price(screen.stock.price_for(item.id))
	Session.gold = price - 1
	screen._ask_to_buy(item, price)
	await wait_frames(2)
	assert_null(screen.quantity_picker)
	assert_true(screen._toast.text.begins_with("Not enough gold"))
	# and the session sells all or nothing
	Session.gold = price * 2
	assert_eq(Session.buy_items(item, price, 3), 0)
	assert_eq(Session.gold, price * 2)
	assert_eq(Session.buy_items(item, price, 2), 2)
	assert_eq(Session.gold, 0)


func test_a_pack_shop_asks_how_many_when_the_purse_pays_for_more_than_one() -> void:
	var screen: PackShopScreen = PackShopScreen.make(PackData.VENDOR_PACK, "town.pack_vendor")
	add_child_autofree(screen)
	await wait_frames(3)
	var pack: PackData = PackCatalog.find(PackRules.GENERAL_1_ID)
	var price: int = PackShop.price_for(pack, Session.profile)
	var owned: int = Session.pack_count(pack.id)
	# gold for exactly one: bought at once, as before
	Session.gold = price
	screen._buy(pack, false)
	await wait_frames(2)
	assert_null(screen.quantity_picker)
	assert_eq(Session.pack_count(pack.id), owned + 1)
	# gold for three: the pop-up, and two are bought
	Session.gold = price * 3
	screen._buy(pack, false)
	await wait_frames(2)
	var picker: AmountPicker = screen.quantity_picker
	assert_not_null(picker)
	assert_eq(picker.high, 3)
	picker.set_amount(2)
	picker.confirm()
	await wait_frames(3)
	assert_eq(Session.pack_count(pack.id), owned + 3)
	assert_eq(Session.gold, price)
	assert_eq(Session.buy_packs(pack, 2), 0, "all or nothing")
