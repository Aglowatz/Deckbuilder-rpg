class_name OverlayScreen
extends Control
## Base for full-screen town/dungeon menus (deck station, vendor, rewards...): a dark backdrop,
## a title bar with a close button, and a `body` container for the content. Esc closes.

signal closed

## The gap between the screen edge and the content.
const SCREEN_MARGIN: int = 34

var body: VBoxContainer
var header_extra: HBoxContainer
var screen_title: String = ""
var close_text: String = "Close"
## An icon (ICON-UI-*) shown before the title; "" for none (or when the icon is missing).
var title_icon_id: String = ""
## A UI art kit background (UI-BG-...) drawn behind the screen; "" keeps the plain dark backdrop.
var background_id: String = ""
## A Vendor Screen ID (VS-SABLE): the shop background, the vendor's portrait on the left, a dark panel behind the content on the right and a speech bubble (`VendorStage`). "" = the plain screen.
var vendor_screen_id: String = ""
## Pixels reserved on the left for the vendor (the portrait and the speech bubble).
var vendor_inset: float = VendorStage.INSET
var stage: VendorStage
## The header's title (screens that paint something over the header's middle shrink or hide it).
var title_label: Label
var _panel: PanelContainer
var _close_button: FancyButton
var _music_token: int = 0
## Daytime Oct 19 (first-open stutter): built once, nearly invisible, by `UiArtWarmup` so its glyphs, shaders and pictures are ready
## before the player opens it - no music, no focus, no vendor greeting, no fade.
var warming: bool = false
## Performance pass Oct 25: the screen hides the whole 3D world (a painting or a 94% shade), so the world pauses its rendering behind it
## (WorldCover). A screen that shows the live world through itself sets this false before it is added.
var covers_world: bool = true
## Fable Nov 20 day (Part 2): an INFORMATION screen (the quest log, the map, the Collection Book) is a stained-glass page - the night-blue
## page in its leaded gold frame over a dimmed backdrop, the strip of Path panes along its top - and everything in it reads GlassTheme.
## The shops, the Deck Station and the other gold-framed screens leave this false.
var glass: bool = false
## The gap between the screen edge and the glass page, and between the page's frame and its content.
const GLASS_GAP: int = 18
const GLASS_PAD: int = 46


func is_glass() -> bool:
	return glass and stage == null and GlassTheme.available()


func _ready() -> void:
	opened_msec = Time.get_ticks_msec()
	if not warming:
		GameLog.modal_opened(_log_name())
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UiScale.fit(self)
	if not vendor_screen_id.is_empty() and KeyArt.has(VendorStage.backdrop_for(vendor_screen_id)):
		stage = VendorStage.make(vendor_screen_id, vendor_inset)
		add_child(stage)
	var backdrop: Control = UiSkin.screen_background(background_id) if stage == null and not is_glass() else null
	if is_glass():
		GlassTheme.apply(self)
		var night: ColorRect = ColorRect.new()
		night.name = "GlassDim"
		night.color = Color(0.02, 0.015, 0.06, 0.9)
		UIKit.full_rect(night)
		night.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(night)
		var page: Panel = Panel.new()
		page.name = "GlassPage"
		page.theme_type_variation = &"GlassPage"
		page.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, GLASS_GAP)
		add_child(page)
	elif backdrop != null:
		add_child(backdrop)
	elif stage == null:
		var shade: ColorRect = ColorRect.new()
		shade.color = Color(0.03, 0.02, 0.06, 0.94)
		UIKit.full_rect(shade)
		add_child(shade)
		var glow: ColorRect = UIKit.gradient_background()
		glow.modulate.a = 0.35
		add_child(glow)
	var margin: MarginContainer = UIKit.margin(VBoxContainer.new(), SCREEN_MARGIN if not is_glass() else GLASS_GAP + GLASS_PAD)
	if stage != null:
		margin.add_theme_constant_override("margin_left", SCREEN_MARGIN + int(vendor_inset))
	UIKit.full_rect(margin)
	add_child(margin)
	var root: VBoxContainer = margin.get_child(0) as VBoxContainer
	root.add_theme_constant_override("separation", 14)
	if is_glass():
		root.add_child(GlassTheme.strip())
	var header: HBoxContainer = UIKit.hbox(16)
	root.add_child(header)

	var title_icon: TextureRect = IconArt.rect(title_icon_id, 56.0) if title_icon_id != "" else null
	if title_icon != null:
		header.add_child(title_icon)
	title_label = UIKit.label(screen_title, &"TitleLabel", _title_size())
	header.add_child(title_label)
	header.add_child(UIKit.filler())
	header_extra = UIKit.hbox(14)
	header.add_child(header_extra)
	_close_button = UiSkin.close_button(close_text) if UiArt.has("UI-BTN-CLOSE") else FancyButton.make(close_text, &"", Vector2(170, 52))
	_close_button.pressed.connect(request_close)
	# Controller support (Oct 26): "Close (Esc)" reads "Close (B)" while a pad is in use
	PromptText.bind(_close_button, close_text, &"tooltip_text" if _close_button.icon != null else &"text")
	# A little air between the header's extras (gold, progress) and the round close button, which otherwise ran under it (Phase 2 cycle 6).
	header.add_child(UIKit.spacer(0, 14))
	header.add_child(_close_button)
	body = UIKit.vbox(12)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	_build()
	if stage != null:
		stage.attach_overlay(self)
		if not warming:
			stage.say("open")
	# Overnight Oct 17, Part 13: every screen opens the same way (a short fade), every button is reachable with the keyboard / a pad,
	# and the first thing in the body has focus unless the screen focused something itself.
	UiInput.make_focusable(self)
	if warming:
		modulate.a = 0.01
		return
	PadFocus.register(self)
	_focus_default.call_deferred()
	modulate.a = 0.0
	# Performance pass Oct 25: once the screen has faded in, the world behind it is a still picture and the 3D rendering pauses (WorldCover).
	if covers_world:
		WorldCover.prepare(self)
	var fade: Tween = create_tween()
	fade.tween_property(self, "modulate:a", 1.0, OPEN_FADE)
	if covers_world:
		fade.finished.connect(WorldCover.cover_now.bind(self))
	# A vendor's theme (or the deck station's...) lies over the area's music while the screen is open and hands back when it closes. It is pushed once
	# per screen, never per purchase; a short overlay with no cue of its own keeps the current music.
	var cue: String = music_cue()
	if not cue.is_empty():
		_music_token = Audio.push_music(StringName(cue), 1.2, false)


const OPEN_FADE: float = 0.14


func _focus_default() -> void:
	if not is_inside_tree():
		return
	var owner_now: Control = get_viewport().gui_get_focus_owner()
	if owner_now != null and is_ancestor_of(owner_now):
		return
	if UiInput.focus_first(body) == null and _close_button != null:
		_close_button.grab_focus()


## The music this screen sets over the area's: a vendor's browsing theme by its Vendor Screen ID; "" (the default for a plain screen) keeps what plays.
func music_cue() -> String:
	return MusicDirector.shop(vendor_screen_id, Session.profile != null and Session.profile.postgame_unlocked)


## The game log's name for this screen (its class, plus the vendor screen id).
func _log_name() -> String:
	var script: Script = get_script() as Script
	var class_text: String = script.get_global_name() if script != null else ""
	if class_text.is_empty():
		class_text = str(name)
	return class_text if vendor_screen_id.is_empty() else "%s %s" % [class_text, vendor_screen_id]


func _exit_tree() -> void:
	WorldCover.release(self)
	if not warming:
		GameLog.modal_closed(_log_name())
	if _music_token != 0:
		Audio.pop_music(_music_token, 1.2)
		_music_token = 0


## Subclasses fill `body` here.
func _build() -> void:
	pass


## Changes what the close button says ("Back (Esc)" inside a sub-page): the text of a plain button, the tooltip of the round art one (text drawn
## over its icon was unreadable).
func set_close_label(text: String) -> void:
	if _close_button == null:
		return
	PromptText.bind(_close_button, text, &"tooltip_text" if _close_button.icon != null else &"text")


func request_close() -> void:
	closed.emit()


## Overnight Nov 16 (critic S1, finding 12): the key that opens a page closes it again (C on the Character page did nothing; J already
## toggled the quest log). Screen class -> its opening action.
const TOGGLE_ACTIONS: Dictionary = {"CharacterScreen": &"open_character", "DeckbuilderScreen": &"open_deck", "PacksScreen": &"open_packs", "WardrobeScreen": &"open_wardrobe"}


## The action that opened this screen ("" when it has no key of its own).
func toggle_action() -> StringName:
	var script: Script = get_script() as Script
	return TOGGLE_ACTIONS.get(str(script.get_global_name()) if script != null else "", &"") as StringName


## Dec 30 (Part E): E, Enter and Space work on every page that can be closed. A confirm key that nothing on the page took (a
## focused button takes Enter and Space itself; a pop-up or a question over the page takes its own) closes the page, by the same
## road as Esc (`request_close`, so the Deck Station still asks about unsaved changes and a shop steps back to its categories
## first). Not during the first CONFIRM_CLOSE_GUARD_MSEC: the E that talked a vendor's greeting through must not shut the shop
## it opened. Keyboard only (the pad's A always sits on a focused control; its B closes). A page where leaving is a decision of
## its own (a draft, a card game in play) answers false to `confirm_closes`.
const CONFIRM_CLOSE_GUARD_MSEC: int = 1000
var opened_msec: int = Time.get_ticks_msec()


func confirm_closes() -> bool:
	return true


## True when `event` is a keyboard confirm that should close this page now.
func is_confirm_close(event: InputEvent) -> bool:
	if not (event is InputEventKey) or not UiInput.is_confirm(event) or not confirm_closes() or warming:
		return false
	if Time.get_ticks_msec() - opened_msec < CONFIRM_CLOSE_GUARD_MSEC:
		return false
	var top: Control = PadFocus.top_root(get_tree())
	return top == null or top == self


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var toggle: StringName = toggle_action()
	if UiInput.is_back(event) or (toggle != &"" and InputMap.has_action(toggle) and event.is_action_pressed(toggle) and UiInput.is_fresh_press(event)):
		get_viewport().set_input_as_handled()
		request_close()
	elif is_confirm_close(event):
		get_viewport().set_input_as_handled()
		request_close()


## The vendor of a vendor screen reacts to `moment` ("buy", "poor", "sold_out") with a speech line and a flourish; does nothing on a plain screen.
func vendor_react(moment: String) -> void:
	if stage != null:
		stage.react(moment)


## The header font size: a long vendor title is set smaller next to the vendor stage so the gold counter and the close button stay on screen.
func _title_size() -> int:
	if stage == null or screen_title.length() <= 30:
		return 48
	return 36 if screen_title.length() <= 44 else 30
