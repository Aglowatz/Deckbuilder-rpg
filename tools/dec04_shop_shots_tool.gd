extends RefCounted
## Dec 4 (Part D4, the shot): Tilly Tonic's shop with the "how many?" pop-up at 3 Healing Salves. Nothing is saved (saving is off;
## the launcher runs under the save guard). Loaded by tools/dec04_shop_shots.gd.

const OUT: String = "res://docs/overnight_shots/dec04/"


func run(tree: SceneTree) -> void:
	var root: Window = tree.root
	var tag: String = "%dx%d" % [root.size.x, root.size.y]
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.GOURMAND)
	Session.gold = 400
	Session.toasts.visible = false
	var screen: ItemVendorScreen = ItemVendorScreen.new()
	root.add_child(screen)
	for _frame: int in range(60):
		await tree.process_frame
	var item: ItemData = Session.content.item("healing_salve")
	screen._ask_to_buy(item, Session.effective_price(screen.stock.price_for(item.id)))
	for _frame: int in range(10):
		await tree.process_frame
	if screen.quantity_picker != null:
		screen.quantity_picker.set_amount(3)
	await tree.create_timer(0.8).timeout
	root.get_texture().get_image().save_jpg(OUT + "d4_tilly_how_many_%s.jpg" % tag, 0.9)
	print("dec04_shop_shots: d4_tilly_how_many_%s.jpg" % tag)
