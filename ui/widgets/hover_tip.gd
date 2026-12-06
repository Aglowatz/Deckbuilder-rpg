class_name HoverTip
extends RefCounted
## A reliable hover tooltip for HUD widgets (zone effects, broken services): a styled panel that appears beside the hovered control while the mouse is over it and
## is freed when it leaves. Independent of the engine tooltip delay and of the mouse filters of the containers around it. Works in the town/zone HUD, the dungeon map
## and the battle HUD alike.

const WIDTH: float = 460.0


## `title` is bold, `body` explains exactly what the effect does. The control must be able to receive the mouse (STOP/PASS).
static func attach(target: Control, title: String, body: String, accent: Color = UIStyle.GOLD, icon_id: String = "") -> void:
	if target.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		target.mouse_filter = Control.MOUSE_FILTER_PASS
	var holder: Array = [null]
	target.mouse_entered.connect(func() -> void:
		_hide(holder)
		holder[0] = _show(target, title, body, accent, icon_id))
	target.mouse_exited.connect(func() -> void: _hide(holder))
	target.tree_exiting.connect(func() -> void: _hide(holder))


## Like `attach`, but the body is built when the tip opens (`body_fn` returns a String), for numbers that change (battle plates).
static func attach_dynamic(target: Control, title: String, body_fn: Callable, accent: Color = UIStyle.GOLD, icon_id: String = "") -> void:
	if target.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		target.mouse_filter = Control.MOUSE_FILTER_PASS
	var holder: Array = [null]
	target.mouse_entered.connect(func() -> void:
		_hide(holder)
		holder[0] = _show(target, title, str(body_fn.call()), accent, icon_id))
	target.mouse_exited.connect(func() -> void: _hide(holder))
	target.tree_exiting.connect(func() -> void: _hide(holder))


static func _hide(holder: Array) -> void:
	var tip: Variant = holder[0]
	if tip != null and is_instance_valid(tip):
		(tip as Node).queue_free()
	holder[0] = null


static func _show(target: Control, title: String, body: String, accent: Color, icon_id: String = "") -> Control:
	# Nov 11 (late critic): a hand card re-laid out under the mouse can fire mouse_entered while out of the tree ("!is_inside_tree()" in
	# get_viewport_rect); no tip then.
	if not is_instance_valid(target) or not target.is_inside_tree():
		return null
	if UiCover.is_covered(target):
		return null  # Dec 6 (Part A): a dialog or pop-up is open over it
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "HoverTip"
	panel.theme_type_variation = &"DarkPanel"
	if GlassTheme.available():
		# Fable Nov 20 day (Part 2): the near-black glass panel with the hairline gold border
		panel.theme = GlassTheme.theme()
		panel.theme_type_variation = &"GlassTooltip"
	panel.top_level = true
	panel.z_index = 400
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size = Vector2(WIDTH, 0)
	var column: VBoxContainer = UIKit.vbox(6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(column)
	var heading: Label = UIKit.label(title, &"HeadingLabel", Settings.tooltip_font(24), accent)
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon: TextureRect = IconArt.rect(icon_id, 36.0) if icon_id != "" else null
	if icon != null:
		var head_row: HBoxContainer = UIKit.hbox(8)
		head_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head_row.add_child(icon)
		head_row.add_child(heading)
		column.add_child(head_row)
	else:
		column.add_child(heading)
	var text: Label = UIKit.label(body, &"", Settings.tooltip_font(20), UIStyle.PARCHMENT)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(WIDTH - 40.0, 0)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(text)
	target.add_child(panel)
	var rect: Rect2 = target.get_global_rect()
	var view: Vector2 = target.get_viewport_rect().size
	var x: float = rect.end.x + 14.0
	if x + WIDTH + 30.0 > view.x:
		x = maxf(8.0, rect.position.x - WIDTH - 44.0)
	panel.global_position = Vector2(x, clampf(rect.position.y, 8.0, view.y - 260.0))
	return panel
