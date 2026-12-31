class_name BattleHud
extends Control
## Everything around the card table: player portraits with HP and energy orbs, the turn and
## phase tracker, deck/graveyard counters, the prompt line, the action buttons, the card zoom
## preview with keyword tooltips, and the "your turn" banner.

signal primary_pressed
signal end_turn_pressed
signal attack_all_pressed
signal speed_pressed

const PHASE_NAMES: Array[String] = ["Start", "Main", "Combat", "Main 2", "End"]


## Overnight Nov 4-5, Part 8 (fresh critic #8): the game counts each side's turn, so the player's second turn was "Turn 3". Fable pass
## Nov 10 (Part 2): the screen counts TURNS where one turn is both players' turns (GameState.turn_number_of): game turn 1-2 is Turn 1,
## 3-4 Turn 2, with "Your turn" / "Enemy's turn" beneath. (The old name stays for the callers.)
static func round_of(turn: int) -> int:
	return GameState.turn_number_of(turn)
## Where the two deck piles stand (player, opponent): left of the phase buttons and of the opponent hand column, clear of the hand, the board rows and the card preview.
const END_TURN_SIZE: float = 112.0
const DECK_PILE_POSITIONS: Array[Vector2] = [Vector2(1488, 884), Vector2(1488, 8)]

var game: GameState
var primary_button: FancyButton
var end_turn_button: FancyButton
var attack_all_button: FancyButton
var speed_button: FancyButton
var _announce: Label
var _portraits: Array[Portrait] = []
var _phase_pills: Array[Label] = []
var _turn_label: Label
var _turn_sub: Label
var _prompt: RichTextLabel
var _prompt_panel: PanelContainer
var _counts: Array[Label] = []
var _deck_piles: Array[DeckPile] = []
var _preview_root: Control
var _preview_card: CardView
## Overnight Oct 19 (Part 2): the card's ability and keyword box lives on its own CanvasLayer above the whole table (never behind a card) and stands beside the
## hovered card, following it while it moves; _tip_anchor is that card.
var _tip_layer: CanvasLayer
var _tip_anchor: CardView
const TIP_LAYER: int = 25
## Fresh eyes round 2 (Oct 31): the turn / result banner's layer, above the tooltips (and the battle screen's toast at TOAST_LAYER).
const TOAST_LAYER: int = 26
const BANNER_LAYER: int = 27
## Overnight Nov 7-8, Part 1.1: a choice the player must answer (the Peek) sits above everything on the table, tips and banners included.
const MODAL_LAYER: int = 29
## Fable Nov 21 castle (Part 1.1): the battle's own choice prompts (ability menu, Choose X, the Path question): above the banner, under the modals.
const PROMPT_LAYER: int = 28
var _banner_layer: CanvasLayer
const TIP_WIDTH: float = 330.0
const TIP_GAP: float = 14.0
const TIP_MARGIN: float = 10.0
var _tooltip: PanelContainer
var _tooltip_box: VBoxContainer
var _banner: Label
var _phase_index: int = 0
var _processing_row: HBoxContainer
var _side_panel: PanelContainer
var _processing_label: Label
## Oct 21: Elowen's Protocol line (Siphon's fight, when she was rescued). Dec 4 (Part C7): the player chooses the Protocol in a pop-up
## at the start of each of their turns (`ProtocolJam`, a waiting choice); this line only says which one is jammed, beside the battle
## log's button (`jam_anchor`), where it overlaps neither the log nor the rules.
var _jam_row: PanelContainer
var _jam_label: Label
var jam_anchor: Control


func setup(game_state: GameState, enemy_name: String, enemy_icon: String) -> void:
	game = game_state
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_portraits(enemy_name, enemy_icon)
	_build_side_panel()
	_build_jam_row()
	_build_buttons()
	_build_preview()
	_build_banner()
	refresh_all()
	UiScale.corner(self, [_portraits[0], _portraits[1], _side_panel, primary_button, attack_all_button, end_turn_button] as Array[Control], 0.35)


## Part G: a banner at the top of an Arena duel: the fight's name and its rules/goal (a puzzle's goal is the whole point).
func set_arena_banner(encounter_id: String) -> void:
	var encounter: ArenaEncounter = ArenaDefs.find(encounter_id)
	# Overnight Nov 19 (Part 1.4): no banner - the bout's name and rules are the first line of "Rules of this fight".
	if encounter == null or true:
		return
	var story: StoryText = StoryText.shared()
	var panel: PanelContainer = UIKit.panel(&"DarkPanel")
	panel.name = "ArenaBanner"
	panel.position = Vector2(500, 8)
	panel.custom_minimum_size = Vector2(920, 0)
	add_child(panel)
	var column: VBoxContainer = UIKit.vbox(2)
	panel.add_child(column)
	var title: Label = UIKit.label("%s  -  %s" % [story.text("town.arena.name"), encounter.title()], &"HeadingLabel", 24, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(title)
	var rules: Label = UIKit.label(encounter.rules(), &"", 19, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules.custom_minimum_size = Vector2(880, 0)
	column.add_child(rules)

## Part C: the zone's buff and debuff, under the enemy portrait. Both apply to both players; the
## tooltips explain each (and the rivalry behind it).
func set_zone_effects(effect: ZoneEffects.Effect, zone_title: String) -> void:
	if effect == null:
		return
	var panel: ZoneEffectsPanel = ZoneEffectsPanel.make(effect, zone_title)
	panel.position = Vector2(24, _side_y)
	add_child(panel)
	_side_y += 150.0


## Playtest v0.4.0 Part F: the fight's rules as one persistent icon row under the enemy portrait (zone effects, dungeon rules, boons, the
## Capital's broken services and the one-sided encounter rules in one style); hover an icon for its text, click for the whole list. This
## replaces the stacked text panels (`set_zone_effects`, `set_encounter_rules`, the services panel). The enemy's intent is never shown.
var rule_row: RuleIconRow
## Dec 30 (Part D): the zone's own name for the one line its effects fold into ("The Gainlands' effects (2)").
var rules_zone_title: String = ""


func set_rule_badges(badges: Array[RuleBadges.Badge]) -> void:
	if badges.is_empty():
		return
	_shown_badges = badges
	# Fix pass Nov 7 (Part 5, C2 F14 / C4c F9): a second call replaces the row (it was drawn twice, one over the other)
	var at_y: float = _side_y
	var old_height: float = -1.0
	if rule_row != null and is_instance_valid(rule_row):
		at_y = rule_row.position.y
		old_height = rule_row.custom_minimum_size.y + 24.0
		rule_row.queue_free()
	# Overnight Nov 19 (Part 1.4): one readable line per rule (icon with its hover, name and text) under the opponent's plate - the
	# Arena's and the dungeons' rules too (the Arena's banner across the top, behind the opponent's hand, is gone).
	# Fable Nov 21 castle (Part 5.1): the fight's rules in a panel that never grows over the battle log, the items or the player's plate
	# (the list scrolls inside it), and everything the run brought folded into one "Run effects" line.
	rule_row = RuleIconRow.make_battle(badges, RULES_BOTTOM - at_y, "Rules of this fight", rules_zone_title)
	rule_row.position = Vector2(24, at_y)
	add_child(rule_row)
	var height: float = rule_row.custom_minimum_size.y + 24.0
	_side_y += height - (old_height if old_height >= 0.0 else 0.0)
	_refresh_setup_note()
	_refresh_jam()


## The lowest line the rules panel may reach: the battle log's button is at y 646, the item bar at 700, the player's plate at 884.
const RULES_BOTTOM: float = 628.0


## Fable Nov 15b (Part 1): the badges in the rule row, so a rule already shown there is not written out a second time.
var _shown_badges: Array[RuleBadges.Badge] = []


func _has_badge_kind(kind: String) -> bool:
	for badge: RuleBadges.Badge in _shown_badges:
		if badge != null and badge.kind == kind:
			return true
	return false


## True when a shown badge already carries this rule line (Primm's phase badges do, since Fable Nov 15).
func rule_text_is_shown(text: String) -> bool:
	for badge: RuleBadges.Badge in _shown_badges:
		if badge != null and not badge.hidden and badge.text == text:
			return true
	return false


## Where the next panel under the enemy portrait goes (zone effects, encounter rules, the Capital's panels stack down the left side).
var _side_y: float = 190.0


## Rebalance Part E: the fight's one-sided rules (icon + tooltip each), under the zone effects.
func set_encounter_rules(rules: Array[EncounterModifiers.Rule]) -> void:
	if rules.is_empty():
		return
	var panel: EncounterRulesPanel = EncounterRulesPanel.make(rules)
	panel.position = Vector2(24, _side_y)
	add_child(panel)
	var names: Dictionary = {}
	for rule: EncounterModifiers.Rule in rules:
		names[rule.name] = true
	_side_y += 60.0 + 44.0 * float(names.size())



## Brief 10: in the Capital's duels the broken services (the debuffs that apply to this duel) and, in a boss phase, the phase's rule.
func set_capital_panels(flags: Dictionary, rules_text: String) -> void:
	var y: float = _side_y
	# Fable Nov 21 castle (Part 5.1): the broken services are rule lines in the panel already (`RuleBadges.for_capital`); a second panel
	# under it could reach the items.
	if not CapitalDebuffs.active(flags).is_empty() and not _has_badge_kind("capital"):
		var services: ServiceDebuffsPanel = ServiceDebuffsPanel.make(flags)
		services.position = Vector2(24, y)
		add_child(services)
		y += 40.0 + 30.0 * float(CapitalDebuffs.all().size())
	# Fable Nov 15b (Part 1): Primm's phase has its own rule badge now, so the gold panel would say the same line twice; it only
	# shows for a phase rule with no badge.
	if not rules_text.is_empty() and not rule_text_is_shown(rules_text):
		var panel: PanelContainer = UIKit.panel(&"DarkPanel")
		panel.name = "PhaseRulePanel"
		panel.position = Vector2(24, y)
		panel.custom_minimum_size = Vector2(300, 0)
		var column: VBoxContainer = UIKit.vbox(4)
		panel.add_child(column)
		column.add_child(UIKit.label("Primm's rule", &"HeadingLabel", 21))
		var body: Label = UIKit.label(rules_text, &"", 18, Color("ffcf70"))
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.custom_minimum_size = Vector2(270, 0)
		column.add_child(body)
		add_child(panel)
# ---- Construction -----------------------------------------------------------------------


func _build_portraits(enemy_name: String, enemy_icon: String) -> void:
	var player_panel: Portrait = Portrait.new()
	player_panel.title = "You"
	player_panel.icon_key = "lorc/pointy-hat"
	# Fix pass Nov 4 (Part 3.3): your plate shows the hero as dressed (hat, cloak, dye), not a pointy-hat glyph.
	if Session.profile != null and SpriteLibrary.has_character("PLAYER"):
		var bust: HeroBust = HeroBust.new()
		bust.name = "HeroBust"
		add_child(bust)
		player_panel.picture = bust.texture()
	player_panel.accent = UIStyle.GOLD
	player_panel.position = Vector2(24, 884.0 - (10.0 if UiArt.has("UI-HUD-PLAYERPLATE") else 0.0))
	add_child(player_panel)
	var enemy_panel: Portrait = Portrait.new()
	enemy_panel.title = enemy_name
	enemy_panel.icon_key = enemy_icon
	enemy_panel.picture = Bestiary.art(ShatteredGallery.original_of(enemy_name))
	if enemy_panel.picture == null and not DraftRivals.portrait_id(enemy_name).is_empty():
		enemy_panel.picture = PortraitFace.texture(DraftRivals.portrait_id(enemy_name))  # Draft mode: a rival drafter is an NPC, not a Bestiary foe (Nov 29: framed on the face)
	# Overnight Nov 4-5, Part 5: an Echo wears its original's picture, The Perfect Copy the hero's own, both behind cold silver glass
	if ShatteredGallery.is_mirror_foe(enemy_name):
		enemy_panel.mirrored = true
		if enemy_name == ShatteredGallery.BOSS_NAME and player_panel.picture != null:
			enemy_panel.picture = player_panel.picture
	enemy_panel.accent = Color("d9534f")
	enemy_panel.position = Vector2(24, 6 if UiArt.has("UI-HUD-PLAYERPLATE") else 20)
	add_child(enemy_panel)
	_portraits = [player_panel, enemy_panel]
	for index: int in range(2):
		var seat: int = index
		HoverTip.attach_dynamic(_portraits[index], "You" if index == 0 else enemy_name, func() -> String: return plate_summary(seat), UIStyle.GOLD if index == 0 else Color("e06a5a"))
	for index: int in range(2):
		_portraits[index].max_hp = game.players[index].max_hp
		_portraits[index].hp = game.players[index].hp


func _build_side_panel() -> void:
	var panel: PanelContainer = UIKit.panel(&"DarkPanel")
	_side_panel = panel
	panel.position = Vector2(1640, 226)
	panel.size = Vector2(250, 406)
	add_child(panel)
	var column: VBoxContainer = UIKit.vbox(5)
	panel.add_child(column)
	_turn_label = UIKit.label("Turn 1", &"HeadingLabel", 30, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(_turn_label)
	_turn_sub = UIKit.label("", &"MutedLabel", 20, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	_turn_sub.clip_text = true  # Fable Nov 12: this line can never widen the panel again (see _fit_turn_sub)
	column.add_child(_turn_sub)
	# Battle feel, Part B: the battle speed toggle (the same setting as in Settings, remembered between sessions).
	speed_button = FancyButton.make("", &"GhostButton", Vector2(0, 34))
	speed_button.name = "SpeedToggle"
	speed_button.add_theme_font_size_override("font_size", 17)
	speed_button.pressed.connect(func() -> void: speed_pressed.emit())
	column.add_child(speed_button)
	set_speed_label()
	for phase_name: String in PHASE_NAMES:
		var pill: Label = UIKit.label(phase_name, &"", 21, UIStyle.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		pill.custom_minimum_size = Vector2(0, 27)
		pill.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pill.add_theme_stylebox_override("normal", UIStyle.box(Color(1, 1, 1, 0.04), Color(0, 0, 0, 0), 0, 8))
		column.add_child(pill)
		_phase_pills.append(pill)
	column.add_child(UIKit.spacer(4))
	_build_processing_tracker(column)
	_prompt_panel = UIKit.panel()
	_prompt_panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.0, 0.0, 0.0, 0.35), Color(UIStyle.GOLD, 0.35), 1, 10))
	_prompt_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_prompt_panel)
	_prompt = UIKit.rich("", 20, false)
	_prompt.fit_content = false
	_prompt.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_prompt.custom_minimum_size = Vector2(0, 96)
	_prompt_panel.add_child(_prompt)
	# Deck counters: the deck pile art (UI-HUD-DECK) when it exists, the plain chip otherwise.
	for index: int in range(2):
		if DeckPile.available():
			var pile: DeckPile = DeckPile.new()
			add_child(pile)
			pile.setup(index)
			pile.position = DECK_PILE_POSITIONS[index]
			_deck_piles.append(pile)
			if index == 0:
				# Dec 3 sleeves (Part 0, the Dealer's Visor): the human's pile shows its top card face up while the piece is worn
				pile.top_hovered.connect(func(view: CardView) -> void: show_preview(view, "The top card of your deck (Dealer's Visor)."))
				pile.top_unhovered.connect(hide_preview)
			_counts.append(pile.count_label)
			continue
		var counter: PanelContainer = UIKit.panel(&"DarkPanel")
		counter.size = Vector2(250, 60)
		counter.position = Vector2(1640, 20) if index == 1 else Vector2(1640, 826)
		add_child(counter)
		var row: HBoxContainer = UIKit.hbox(8)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		counter.add_child(row)
		var label: Label = UIKit.label("Deck 0", &"", 22, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
		row.add_child(label)
		_counts.append(label)


## The delayed-effect tracker (Processing X): the hourglass and how many delayed effects wait, hidden while none do.
func _build_processing_tracker(column: VBoxContainer) -> void:
	_processing_row = HBoxContainer.new()
	_processing_row.name = "ProcessingTracker"
	_processing_row.add_theme_constant_override("separation", 8)
	_processing_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_processing_row.mouse_filter = Control.MOUSE_FILTER_PASS
	_processing_row.visible = false
	var hourglass: TextureRect = IconArt.rect("ICON-MECH-PROCESSING", 32.0)
	if hourglass != null:
		_processing_row.add_child(hourglass)
	_processing_label = UIKit.label("", &"", 20, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_processing_row.add_child(_processing_label)
	column.add_child(_processing_row)


## Elowen jams one of Siphon's Protocols each of your turns (ProtocolJam): she picks the worst one; click another to switch.
func _build_jam_row() -> void:
	if game == null or not ProtocolJam.has_ally(game, 0) or ProtocolJam.available(game).is_empty():
		return
	_jam_row = UIKit.panel(&"DarkPanel")
	_jam_row.name = "ProtocolJam"
	add_child(_jam_row)
	_jam_row.mouse_filter = Control.MOUSE_FILTER_STOP
	_jam_label = UIKit.label("", &"", 17, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_jam_label.name = "JamLabel"
	_jam_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jam_row.add_child(_jam_label)
	_refresh_jam()


## The line's words: the choice still to make, the Protocol that is jammed, or that Elowen is gone.
func jam_text() -> String:
	if game == null:
		return ""
	if ProtocolJam.waiting(game, 0):
		return "Elowen: choose a Protocol to jam"
	if not game.jammed_label.is_empty():
		return "Elowen jams: %s" % game.jammed_label
	return "Elowen jams: nothing" if ProtocolJam.has_ally(game, 0) else "Elowen is down: nothing is jammed"


func refresh_jam() -> void:
	_refresh_jam()


func _refresh_jam() -> void:
	if _jam_row == null:
		return
	_jam_label.text = jam_text()
	var about: String = "Inside Knowledge: at the start of each of your turns you choose one of the Chief Path-ologist's Protocols, and Elowen switches it off until your next turn."
	if not game.jammed_label.is_empty():
		about = "%s is switched off until your next turn.\n%s: %s\n\n%s" % [game.jammed_label, game.jammed_label, ProtocolJam.describe(game.jammed_label), about]
	_jam_row.tooltip_text = about
	_jam_row.reset_size()
	# Beside the battle log's button, on its line (the log's button is 150 wide at x 24; it moves up when the log opens).
	var at: Vector2 = Vector2(24.0 + BattleLog.TOGGLE_WIDTH + 12.0, 646.0)
	if jam_anchor != null and is_instance_valid(jam_anchor):
		at = Vector2(jam_anchor.position.x + BattleLog.TOGGLE_WIDTH + 12.0, jam_anchor.position.y + (BattleLog.PANEL_SIZE.y + 4.0 if jam_anchor.get("expanded") else 0.0))
	_jam_row.position = at


## The line's rectangle (tests: it overlaps neither the battle log nor the rules).
func jam_rect() -> Rect2:
	return Rect2(_jam_row.position, _jam_row.size) if _jam_row != null else Rect2()


func _refresh_processing() -> void:
	if _processing_row == null:
		return
	var yours: int = 0
	var theirs: int = 0
	for entry: Dictionary in game.delayed:
		if int(entry["player"]) == 0:
			yours += 1
		else:
			theirs += 1
	_processing_row.visible = yours + theirs > 0
	_processing_label.text = "Processing  %d / %d" % [yours, theirs]
	_processing_row.tooltip_text = "Processing: %d delayed effect(s) of yours and %d of the enemy's wait.\n%s" % [yours, theirs, str(KeywordInfo.GLOSSARY["Processing"])]


func _build_buttons() -> void:
	attack_all_button = FancyButton.make("Select All Attackers", &"GhostButton", Vector2(250, 50))
	attack_all_button.position = Vector2(1640, 822.0 if UiArt.has("UI-BTN-ENDTURN") else 768.0)
	attack_all_button.size = Vector2(250, 50)
	attack_all_button.visible = false
	attack_all_button.pressed.connect(func() -> void: attack_all_pressed.emit())
	add_child(attack_all_button)
	primary_button = FancyButton.make("Combat", &"PrimaryButton", Vector2(250, 66))
	primary_button.position = Vector2(1640, 904)
	primary_button.size = Vector2(250, 66)
	primary_button.pressed.connect(func() -> void: primary_pressed.emit())
	add_child(primary_button)
	if UiArt.has("UI-BTN-ENDTURN"):
		end_turn_button = UiSkin.round_button("UI-BTN-ENDTURN", END_TURN_SIZE, "End\nTurn")
		end_turn_button.position = Vector2(1700, 1076.0 - END_TURN_SIZE)
		primary_button.position = Vector2(1640, 900)
		primary_button.size = Vector2(250, 60)
	else:
		end_turn_button = FancyButton.make("End Turn", &"", Vector2(250, 56))
		end_turn_button.position = Vector2(1640, 982)
		end_turn_button.size = Vector2(250, 56)
	end_turn_button.pressed.connect(func() -> void: end_turn_pressed.emit())
	add_child(end_turn_button)


func _build_preview() -> void:
	_preview_root = Control.new()
	_preview_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_root.z_index = 300
	_preview_root.visible = false
	add_child(_preview_root)
	_tip_layer = CanvasLayer.new()
	_tip_layer.name = "CardTipLayer"
	_tip_layer.layer = TIP_LAYER  # above the board and the HUD, under the tutorial bubbles (30) and the menus
	add_child(_tip_layer)
	_tooltip = UIKit.panel(&"DarkPanel")
	_tooltip.name = "CardTip"
	_tooltip.custom_minimum_size = Vector2(TIP_WIDTH, 0)
	_tooltip.size = Vector2(TIP_WIDTH, 10)
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip.visible = false
	_tip_layer.add_child(_tooltip)
	_tooltip_box = UIKit.vbox(6)
	_tooltip.add_child(_tooltip_box)


func _build_banner() -> void:
	# Fresh eyes round 2 (Oct 31): the banner and the announce line live in their own layer above the card tooltips (TIP_LAYER) and the board, so
	# VICTORY! is never drawn under a hover box or the enemy's units in its first frames (the second critic's `critic2_11_20_victory_banner`).
	_banner_layer = CanvasLayer.new()
	_banner_layer.name = "BannerLayer"
	_banner_layer.layer = BANNER_LAYER
	add_child(_banner_layer)
	_announce = UIKit.label("", &"", 26, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
	_announce.name = "Announce"
	_announce.add_theme_font_override("font", UIStyle.font_bold())
	_announce.add_theme_stylebox_override("normal", UIStyle.box(Color(0.08, 0.03, 0.05, 0.9), Color("e06a5a"), 3, 14))
	_announce.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_announce.position = Vector2(345, 470)
	_announce.size = Vector2(500, 60)
	_announce.modulate.a = 0.0
	_announce.z_index = 390
	_announce.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_layer.add_child(_announce)
	_banner = UIKit.label("", &"TitleLabel", 92, Color(0, 0, 0, 0), HORIZONTAL_ALIGNMENT_CENTER)
	# Fresh eyes Oct 30: top-left anchors like every other HUD piece. With centre anchors the position was turned into offsets while the HUD
	# still had no size, so once laid out the banner sat at (960 + 385, 540 + 440): "VICT" / "DEF" clipped at the bottom right of every duel.
	_banner.custom_minimum_size = Vector2(1200, 120)
	_banner.position = Vector2(360, 440)
	_banner.size = Vector2(1200, 120)
	_banner.modulate.a = 0.0
	_banner.z_index = 400
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_layer.add_child(_banner)


# ---- Updates ----------------------------------------------------------------------------


## Overnight Nov 3-4 (critic): floating energy (an Energy Draught, an "add (R)" ability) showed nowhere until it was spent - a line by your
## portrait now reads "+1 Beefcake energy this turn" while the pool holds any.
var _pool_label: Label


static func pool_text(pool: Array[int]) -> String:
	if pool.is_empty():
		return ""
	var counts: Dictionary = {}
	for entry: int in pool:
		counts[entry] = int(counts.get(entry, 0)) + 1
	var parts: PackedStringArray = []
	for entry: Variant in counts.keys():
		var path_name: String = "any-Path" if int(entry) == PlayerState.POOL_ANY else Affinity.display_name(int(entry) as Affinity.Type)
		parts.append("+%d %s" % [int(counts[entry]), path_name])
	return "%s energy this turn" % ", ".join(parts)


func _refresh_pool() -> void:
	if _pool_label == null:
		_pool_label = UIKit.label("", &"", 22, UIStyle.GOLD)
		_pool_label.name = "FloatingEnergy"
		_pool_label.add_theme_font_override("font", UIStyle.font_bold())
		_pool_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		_pool_label.add_theme_constant_override("outline_size", 6)
		_pool_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_pool_label)
	_pool_label.position = _portraits[0].position + Vector2(8.0, -40.0)
	_pool_label.size = Vector2(520, 32)
	_pool_label.text = pool_text(game.players[0].pool)
	_pool_label.visible = not _pool_label.text.is_empty()


## The turn and the player whose turn it is as last played back on the board (0 = none yet): see `refresh_all`.
var _played_turn: int = 0
var _played_active: int = 0


func refresh_all() -> void:
	_refresh_pool()
	if not _deck_piles.is_empty() and _deck_piles[0]._game != game:
		_deck_piles[0].watch(game)
	for index: int in range(2):
		var player: PlayerState = game.players[index]
		_portraits[index].set_hp(player.hp, false)
		_portraits[index].set_infrastructure(player.infrastructure)
		_counts[index].text = "Deck %d" % player.deck.size()
	# Fable Nov 12 (Part 4.2, the late critic's turn-ribbon lag): the panel shows the turn the BOARD has played back to (the last
	# TURN_STARTED event shown), not the rules engine's - the engine runs ahead of the playback, so a refresh in the middle of the foe's
	# attacks used to flip the panel to "Turn N+1 / Your turn" while the ribbon and the table were still in his turn. Before any turn has
	# been played back (the opening, a battle resumed from a save) it reads the engine as before.
	var shown_turn: int = _played_turn if _played_turn > 0 else game.turn
	var shown_active: int = _played_active if _played_turn > 0 else game.active
	_turn_label.text = "Turn %d" % round_of(shown_turn)
	_set_phase(int(game.phase) if game.stage == GameState.Stage.PLAYING else -1)
	_turn_sub.text = ""
	if game.stage == GameState.Stage.PLAYING:
		_turn_sub.text = "Your turn" if shown_active == 0 else "Enemy's turn"
		# Overnight Nov 10-11 (Part 1.5): every refresh keeps the Setting Up countdown (a sync after the turn label wiped it)
		var setup_line: String = BossTempo.countdown_text(game.setup_turns_left_shown(1, shown_turn))
		if not setup_line.is_empty():
			_turn_sub.text += " - " + setup_line
	_fit_turn_sub()
	_refresh_setup_note()
	_refresh_processing()
	_refresh_jam()


## Fable Nov 12 (Part 4.4, the RC5 critic's #4): "Your turn  -  Setting Up: 2 turns left" was wider than the turn panel and pushed the
## whole panel off the screen's right edge. With the countdown the line is set smaller so it fits; the panel's size never changes.
const TURN_SUB_SIZE: int = 20
const TURN_SUB_SIZE_LONG: int = 14


func _fit_turn_sub() -> void:
	_turn_sub.add_theme_font_size_override("font_size", TURN_SUB_SIZE_LONG if _turn_sub.text.contains(" - ") else TURN_SUB_SIZE)


## Overnight Nov 10-11 (Part 1.5, the exported-build critic's #5): words beside the Setting Up hourglass in the rule row during the fight
## ("Setting Up - attacks start Turn 3"), gone once the window is over. The icon and its tooltip are unchanged.
func _refresh_setup_note() -> void:
	if rule_row == null or not is_instance_valid(rule_row) or game == null:
		return
	var window: int = game.players[1].modifiers.sum(Modifier.Kind.SETUP_TURNS) if game.players.size() > 1 else 0
	var note: String = ""
	if window > 0 and game.setup_turns_left(1) > 0:
		note = "%s - attacks start Turn %d" % [BossTempo.RULE_NAME, window + 1]
	rule_row.set_note(BossTempo.RULE_NAME, note)


## Battle feel, Part A: what hovering a player's HP plate tells you.
func plate_summary(player_index: int) -> String:
	var player: PlayerState = game.players[player_index]
	var cards: Callable = func(count: int) -> String: return "%d card%s" % [count, "" if count == 1 else "s"]
	var summary: String = "HP %d / %d\nDeck: %s\nRefuse Pile: %s\nTraps set: %d of %d" % [player.hp, player.max_hp, cards.call(player.deck.size()), cards.call(player.refuse_pile.size()), player.traps.size(), player.max_traps]
	# Overnight Oct 23: a scripted shield (Shiro's log, the Automaton's recalibration).
	if player.shield > 0:
		summary += "\nShield: the next %d damage is absorbed" % player.shield
	return summary


func set_portrait_targets(player_ok: bool, enemy_ok: bool) -> void:
	_portraits[0].set_targetable(player_ok)
	_portraits[1].set_targetable(enemy_ok)


## Where cards fly to and from the deck of `player_index`.
func deck_center(player_index: int) -> Vector2:
	if player_index < _deck_piles.size():
		return _deck_piles[player_index].center()
	return Vector2(1720, 858) if player_index == 0 else Vector2(1765, 84)


## Dec 31 (Part C): a player's deck pile as drawn (the card backs and the plinth with its count), in canvas units.
func deck_pile_rect(player_index: int) -> Rect2:
	if player_index < _deck_piles.size():
		var pile: DeckPile = _deck_piles[player_index]
		return Rect2(pile.global_position + Vector2((DeckPile.PILE_SIZE.x - DeckPile.BACK_SIZE.x) * 0.5 - 4.0, 0.0), Vector2(DeckPile.BACK_SIZE.x + 12.0, DeckPile.PILE_SIZE.y))
	return Rect2(deck_center(player_index) - Vector2(60, 30), Vector2(120, 60))


func portrait_rect(player_index: int) -> Rect2:
	# Fable Nov 21: the plate as drawn (its UI-scale shrink included), so the click area is the picture
	return _portraits[player_index].get_global_rect()


func refresh_infrastructure() -> void:
	for index: int in range(2):
		_portraits[index].set_infrastructure(game.players[index].infrastructure)


func portrait_center(player_index: int) -> Vector2:
	return _portraits[player_index].get_global_rect().get_center()


var _low_hp_warned: bool = false


## Sound pass, Part B: a heartbeat the moment the hero drops to a third of their HP or below (once until they climb back above it).
func _check_low_hp(hp: int) -> void:
	var low: bool = hp > 0 and float(hp) <= float(game.players[0].max_hp) / 3.0
	if low and not _low_hp_warned:
		Audio.sfx(&"low_hp")
	_low_hp_warned = low


func on_event(event: GameEvent) -> void:
	match event.type:
		GameEvent.Type.HP_CHANGED:
			_portraits[event.player].set_hp(event.value, true)
			if event.player == 0:
				_check_low_hp(event.value)
		GameEvent.Type.TURN_STARTED:
			_played_turn = event.value
			_played_active = event.player
			_turn_label.text = "Turn %d" % round_of(event.value)
			_turn_sub.text = "Your turn" if event.player == 0 else "Enemy's turn"
			# Fix pass Nov 7 (item 10): the foe's setup window counts down in the same turns
			var setup_line: String = BossTempo.countdown_text(game.setup_turns_left_shown(1, event.value) if game != null else 0)
			if not setup_line.is_empty():
				_turn_sub.text += " - " + setup_line
			_fit_turn_sub()
			_refresh_setup_note()
			# Import Nov 8 (C4b F11): no second "YOUR TURN / ENEMY TURN" here - the board's ribbon (BattleFX.turn_banner) already says it, and
			# the band-less copy sat over the opponent's action line.
			_refresh_jam()
			Audio.sfx(&"turn_start_player" if event.player == 0 else &"turn_start_enemy")
		GameEvent.Type.PHASE_CHANGED:
			_set_phase(event.value)
		GameEvent.Type.ENERGY_SPENT, GameEvent.Type.INFRASTRUCTURE_PLAYED:
			refresh_infrastructure()
		GameEvent.Type.CARD_DRAWN, GameEvent.Type.CARD_TOSSED, GameEvent.Type.UNIT_DIED, GameEvent.Type.CARD_BURIED:
			for index: int in range(2):
				var player: PlayerState = game.players[index]
				_counts[index].text = "Deck %d" % player.deck.size()


func _set_phase(index: int) -> void:
	_phase_index = index
	for i: int in range(_phase_pills.size()):
		var pill: Label = _phase_pills[i]
		var active: bool = i == index
		pill.add_theme_color_override("font_color", UIStyle.INK if active else UIStyle.MUTED)
		pill.add_theme_stylebox_override("normal", UIStyle.box(UIStyle.GOLD if active else Color(1, 1, 1, 0.04), Color(0, 0, 0, 0), 0, 8))


func set_prompt(text: String) -> void:
	_prompt.text = text


## Nov 27 day (the soak bot): the right edge every width of the gold primary button keeps ("Confirm Blocks (1)  [Space]" grew 84 px
## past the screen's right edge at x 1640 + 334), the banner's box and its largest and smallest font size.
const PRIMARY_RIGHT: float = 1890.0
const BANNER_WIDTH: float = 1200.0
const BANNER_FONT: int = 92
const BANNER_FONT_MIN: int = 40


## The gold primary button's width for its text, growing to the left so its right edge stays at PRIMARY_RIGHT.
func fit_primary() -> void:
	var width: float = maxf(250.0, primary_button.get_combined_minimum_size().x)
	primary_button.size = Vector2(width, primary_button.size.y)
	primary_button.position.x = PRIMARY_RIGHT - width


## Nov 27 day (the soak bot): the font size that fits `text` in the banner's box. A rule banner with a long card name ("MIRRORS COPIED
## COURIER PIGEON") ran off both sides of the screen at 92 px; it now shrinks (to 40 px at most) to stay inside the 1200 px box.
func banner_font_size(text: String) -> int:
	var font: Font = _banner.get_theme_font("font")
	var size_px: int = BANNER_FONT
	while size_px > BANNER_FONT_MIN and font != null and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x + 28.0 > BANNER_WIDTH:
		size_px -= 4
	return size_px


func show_banner(text: String, color: Color, hold: float = 0.5) -> void:
	_banner.text = text.to_upper()
	_banner.add_theme_font_size_override("font_size", banner_font_size(_banner.text))
	_banner.size = Vector2(BANNER_WIDTH, 120)
	_banner.position = Vector2(360, 440)
	_banner.add_theme_color_override("font_color", color)
	_banner.pivot_offset = _banner.size * 0.5
	_banner.scale = Vector2(0.7, 0.7)
	var tween: Tween = create_tween()
	tween.tween_property(_banner, "modulate:a", 1.0, 0.15)
	tween.parallel().tween_property(_banner, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Fable Nov 12 (Part 3, art critic #23: "plain VICTORY! text with no treatment"): the word wears a dark outline and a soft shadow, sits on
	# a band of its own colour that fades at both ends, and swells once after it lands.
	_banner.add_theme_constant_override("outline_size", 14)
	_banner.add_theme_color_override("font_outline_color", Color(0.09, 0.05, 0.12, 0.95))
	_banner.add_theme_constant_override("shadow_offset_y", 6)
	_banner.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	_show_banner_band(color, hold + 0.4)
	if not Settings.reduce_motion:
		tween.tween_property(_banner, "scale", Vector2(1.06, 1.06), 0.16).set_trans(Tween.TRANS_SINE)
		tween.tween_property(_banner, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(hold)
	tween.tween_property(_banner, "modulate:a", 0.0, 0.3)


## Overnight Nov 17 (the late critic's #4: "DEFEAT drawn over its own explanation"): the result panel takes the screen - the word and its
## band fade out at once, whatever was left of their hold.
func clear_banner() -> void:
	var fade: Tween = _banner.create_tween()
	fade.tween_property(_banner, "modulate:a", 0.0, 0.12)
	for child: Node in _banner.get_parent().get_children():
		if child.name.begins_with("BannerBand") and child is CanvasItem:
			(child as CanvasItem).queue_free()


## The band behind the result word: the word's colour, clear at both ends, drawn under it for `seconds`, then gone.
func _show_banner_band(color: Color, seconds: float) -> void:
	var gradient: Gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	gradient.colors = PackedColorArray([Color(color.r, color.g, color.b, 0.0), Color(color.r * 0.25, color.g * 0.2, color.b * 0.3, 0.72), Color(color.r * 0.25, color.g * 0.2, color.b * 0.3, 0.72), Color(color.r, color.g, color.b, 0.0)])
	var texture: GradientTexture1D = GradientTexture1D.new()
	texture.gradient = gradient
	var band: TextureRect = TextureRect.new()
	band.name = "BannerBand"
	band.texture = texture
	band.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	band.stretch_mode = TextureRect.STRETCH_SCALE
	band.position = _banner.position + Vector2(-160.0, -14.0)
	band.size = _banner.size + Vector2(320.0, 28.0)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.z_index = _banner.z_index - 1
	band.modulate.a = 0.0
	_banner.get_parent().add_child(band)
	var tween: Tween = band.create_tween()
	tween.tween_property(band, "modulate:a", 1.0, 0.18)
	tween.tween_interval(seconds)
	tween.tween_property(band, "modulate:a", 0.0, 0.3)
	tween.tween_callback(band.queue_free)


## Battle feel, Part C: the losing player's plate is knocked out at the end of a battle (a jolt, then it greys and sinks).
func knock_out(player_index: int) -> void:
	var plate: Portrait = _portraits[player_index]
	var home: Vector2 = plate.position
	var tween: Tween = create_tween()
	for step: int in range(4):
		var jolt: float = (10.0 - float(step) * 2.0) * (1.0 if step % 2 == 0 else -1.0)
		tween.tween_property(plate, "position", home + Vector2(jolt, 0.0), 0.04)
	tween.tween_property(plate, "position", home + Vector2(0.0, 6.0), 0.12)
	tween.parallel().tween_property(plate, "modulate", Color(0.45, 0.42, 0.48, 0.9), 0.35)


func set_speed_label() -> void:
	speed_button.text = "Speed: %s" % Settings.BATTLE_SPEED_NAMES[clampi(Settings.battle_speed, 0, Settings.BATTLE_SPEEDS.size() - 1)]


## Battle feel, Part B: names what the opponent is about to do, for `seconds`, before it resolves (AI turns stay readable at any speed).
func announce(text: String, seconds: float) -> void:
	_announce.text = text
	_announce.add_theme_font_size_override("font_size", 26 if text.length() < 34 else 21)
	var previous: Variant = _announce.get_meta("tween") if _announce.has_meta("tween") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	var tween: Tween = create_tween()
	tween.tween_property(_announce, "modulate:a", 1.0, 0.08)
	tween.tween_interval(maxf(seconds, 0.2))
	tween.tween_property(_announce, "modulate:a", 0.0, 0.2)
	_announce.set_meta("tween", tween)


func set_hp_display(player_index: int, hp: int, max_hp: int) -> void:
	_portraits[player_index].max_hp = max_hp
	_portraits[player_index].set_hp(hp, false)


# ---- Card preview -----------------------------------------------------------------------


## "In this fight: 3/3 (printed 7/4); costs 2 (printed 3)" - only the parts that differ from the print; "" when nothing does. Pure.
static func now_line(card: CardInstance, state: GameState) -> String:
	if card == null or state == null or card.data == null:
		return ""
	var parts: PackedStringArray = []
	if card.data.is_unit():
		var attack: int = state.get_attack(card)
		var defense: int = state.get_defense(card) - card.damage
		if attack != card.data.attack or defense != card.data.defense:
			parts.append("%d/%d (printed %d/%d)" % [attack, defense, card.data.attack, card.data.defense])
	if not card.data.is_infrastructure() and card.owner >= 0 and card.owner < state.players.size():
		var cost: int = state.generic_cost_for(card.owner, card.data, card) + state.pips_for(card.owner, card.data, card).size()
		if cost != card.data.energy_value():
			parts.append("costs %d (printed %d)" % [cost, card.data.energy_value()])
	if parts.is_empty():
		return ""
	return "In this fight: " + "; ".join(parts) + "."


func show_preview(view: CardView, note: String = "") -> void:
	if view != null and bool(view.get_meta("face_down_trap", false)) and not bool(view.get_meta("trap_peek", false)):
		_show_face_down_trap(view)
		return
	var peek: bool = view != null and bool(view.get_meta("trap_peek", false))
	if view == null or view.data == null or bool(view.get_meta("hidden", false)) or (view.mode == CardView.Mode.BACK and not peek):
		hide_preview()
		return
	if _preview_card != null:
		_preview_card.queue_free()
	_preview_card = CardView.create(view.data, CardView.Mode.FULL)
	_preview_card.position = Vector2(22, 200)
	_preview_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_root.add_child(_preview_card)
	var card: CardInstance = game.find_card(view.instance_uid)
	if card != null:
		_preview_card.apply_instance(card, game)
	_preview_root.visible = true
	for child: Node in _tooltip_box.get_children():
		child.queue_free()
	var rules: String = KeywordInfo.plain_rules(view.data.rules_text.strip_edges())
	if _only_keywords(rules, KeywordInfo.entries_for(view.data)):
		rules = ""  # "Hustle." alone: the keyword's own entry below says it better
	if not rules.is_empty():
		_tooltip_box.add_child(KeywordInfo.title_row(view.data.display_name, "", Settings.tooltip_font(22)))
		var ability: Label = UIKit.label(rules, &"", Settings.tooltip_font(19), UIStyle.PARCHMENT)
		ability.name = "Ability"
		ability.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ability.custom_minimum_size = Vector2(TIP_WIDTH - 32.0, 0)
		_tooltip_box.add_child(ability)
	# Fable pass Nov 10 (Part 3): what the card's numbers are in THIS fight when a rule, an aura or a cost change moved them off the print.
	var now: String = now_line(card, game) if card != null else ""
	if not now.is_empty():
		var now_label: Label = UIKit.label(now, &"", Settings.tooltip_font(20), UIStyle.GOLD)
		now_label.name = "NowLine"
		now_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		now_label.custom_minimum_size = Vector2(TIP_WIDTH - 32.0, 0)
		_tooltip_box.add_child(now_label)
	if not note.is_empty():
		var why: Label = UIKit.label(note, &"", Settings.tooltip_font(21), UIStyle.PARCHMENT if peek else Color("ff9a8a"))
		why.name = "WhyNot"
		why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		why.custom_minimum_size = Vector2(TIP_WIDTH - 32.0, 0)
		_tooltip_box.add_child(why)
	var entries: Array[Array] = KeywordInfo.entries_for(view.data)
	if card != null and card.just_arrived and card.data.is_unit() and game.players[card.owner].field.has(card):
		entries.append(["Just Arrived", str(KeywordInfo.GLOSSARY["Just Arrived"])])
	# Overnight Oct 23, Part 5: what is happening to this card right now (exhausted, Red Tape with turns left, pumps, buffs, rules, Tools).
	if card != null:
		entries.append_array(StatusInfo.entries(game, card))
	_tooltip.visible = not entries.is_empty() or not note.is_empty() or not rules.is_empty()
	for entry: Array in entries:
		if not rules.is_empty() and str(entry[1]).strip_edges() == rules:
			continue  # a token's glossary entry is its own ability text, already shown above
		_tooltip_box.add_child(KeywordInfo.title_row(str(entry[0]), str(entry[2]) if entry.size() > 2 else "", Settings.tooltip_font(22)))
		var body: Label = UIKit.label(str(entry[1]), &"", Settings.tooltip_font(19), UIStyle.PARCHMENT)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.custom_minimum_size = Vector2(TIP_WIDTH - 32.0, 0)
		_tooltip_box.add_child(body)
	_anchor_tip(view)


## Overnight Oct 30-31 (mid-game critic #13): the hover box's "why not" line follows the game while the mouse stays on the card ("Needs 4
## energy" no longer outlives the turn that made it true): an empty note removes it.
func refresh_preview_note(note: String) -> void:
	if not _tooltip.visible:
		return
	var why: Label = _tooltip_box.get_node_or_null("WhyNot") as Label
	if why == null:
		return
	if note.is_empty():
		why.queue_free()
	else:
		why.text = note


## Dec 5 night (Part D4): the reason a hovered hand card can't be played, in a small dark label just above the hand, centred on the
## card. An empty text hides it. It never takes the mouse and sits on top of the board (the layout does not move).
var _reason: PanelContainer
var _reason_label: Label
var _reason_view: Control


func show_reason(text: String, view: Control) -> void:
	if text.is_empty() or view == null:
		hide_reason()
		return
	if _reason == null:
		_reason = PanelContainer.new()
		_reason.name = "WhyNotTip"
		_reason.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_reason.z_index = 60
		_reason.add_theme_stylebox_override("panel", UIStyle.box(Color(0.05, 0.03, 0.08, 0.92), UIStyle.GOLD_DIM, 2, 8))
		_reason_label = UIKit.label("", &"", 21, UIStyle.PARCHMENT, HORIZONTAL_ALIGNMENT_CENTER)
		_reason_label.name = "WhyNotText"
		_reason_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_reason_label.custom_minimum_size = Vector2(380, 0)
		_reason_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_reason.add_child(_reason_label)
		add_child(_reason)
	_reason_label.text = text
	_reason_view = view
	_reason.visible = true
	_reason.reset_size()
	_place_reason()


## Above the card as it is drawn now (a hand card grows and rises on hover: its scaled, lifted rectangle, followed every frame).
func _place_reason() -> void:
	if _reason_view == null or not is_instance_valid(_reason_view) or not _reason_view.is_inside_tree():
		hide_reason()
		return
	var xf: Transform2D = _reason_view.get_global_transform()
	var a: Vector2 = xf * Vector2.ZERO
	var b: Vector2 = xf * _reason_view.size
	var card_rect: Rect2 = Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), (b - a).abs())
	var host_rect: Rect2 = get_global_rect()
	var size_now: Vector2 = _reason.get_combined_minimum_size()
	var at: Vector2 = Vector2(card_rect.get_center().x - size_now.x / 2.0, card_rect.position.y - size_now.y - 10.0)
	at.x = clampf(at.x, host_rect.position.x + 8.0, host_rect.end.x - size_now.x - 8.0)
	at.y = maxf(at.y, host_rect.position.y + 8.0)
	_reason.global_position = at


func hide_reason() -> void:
	_reason_view = null
	if _reason != null:
		_reason.visible = false


## The reason shown now ("" when none), for tests.
func reason_text() -> String:
	return _reason_label.text if _reason != null and _reason.visible else ""


func hide_preview() -> void:
	_preview_root.visible = false
	_tooltip.visible = false
	_tip_anchor = null


## Fresh eyes round 2 (Oct 31): where the enlarged card preview is drawn while it is up (canvas units), so the tutorial bubbles can keep off it.
func preview_rect() -> Rect2:
	if _preview_root == null or not _preview_root.visible or _preview_card == null or not is_instance_valid(_preview_card):
		return Rect2()
	return Rect2(_preview_card.position, CardView.SIZE * _preview_card.scale)


## Dec 30 (Part A): the turn and phase panel in canvas units (tips never cover it).
func turn_panel_rect() -> Rect2:
	return _side_panel.get_global_rect() if _side_panel != null and is_instance_valid(_side_panel) else Rect2()


## A player's HP plate (portrait, name, HP bar and energy orbs) in canvas units; empty before the HUD is built.
func plate_rect(player_index: int) -> Rect2:
	if player_index < 0 or player_index >= _portraits.size() or _portraits[player_index] == null:
		return Rect2()
	return _portraits[player_index].get_global_rect()


## True when the rules text is nothing but the names of keywords the box explains anyway ("Hustle." or "Bulldoze. Swat.").
static func _only_keywords(rules: String, entries: Array[Array]) -> bool:
	if rules.is_empty():
		return false
	var names: Dictionary = {}
	for entry: Array in entries:
		names[str(entry[0]).to_lower()] = true
	for part: String in rules.replace(",", ".").replace("\n", ".").split(".", false):
		if not names.has(part.strip_edges().to_lower()):
			return false
	return true


## Puts the box beside view now and keeps it there while the card moves (hover lift, layout tweens).
func _anchor_tip(view: CardView) -> void:
	_tip_anchor = view
	_tooltip.size = Vector2(TIP_WIDTH, 10)
	_place_tip()


func _process(_delta: float) -> void:
	if _tooltip != null and _tooltip.visible:
		_place_tip()
	if _reason != null and _reason.visible:
		_place_reason()


func _place_tip() -> void:
	if _tip_anchor == null or not is_instance_valid(_tip_anchor) or not _tip_anchor.is_inside_tree():
		return
	# Fresh eyes round 2 (Oct 31): the box is re-fitted to its text every frame. Its wrapping labels report a huge height on the frame they are
	# added (no width yet), and a Control never shrinks by itself, so the box kept that first height: a dark column down to the bottom of the
	# screen that covered the hand and the "cannot play" toast (the second critic's `critic2_11_14_t2_click2`).
	_tooltip.size = Vector2(TIP_WIDTH, 0)
	# Dec 31 (Part C): the box as drawn (its frame makes it 16 px wider than TIP_WIDTH: placed on a card's left it lay 2 px on the card)
	var box: Vector2 = Vector2(maxf(TIP_WIDTH, _tooltip.get_combined_minimum_size().x), maxf(_tooltip.get_combined_minimum_size().y, _tooltip.size.y))
	_tooltip.position = tip_position_clear(drawn_rect(_tip_anchor), box, get_viewport().get_visible_rect().size, tip_keep_off())


## Dec 31 (Part C): the rectangle a control is drawn in, turned ones included (a tilted Infrastructure is wider than its upright box).
static func drawn_rect(control: Control) -> Rect2:
	var transform: Transform2D = control.get_global_transform()
	var rect: Rect2 = Rect2(transform * Vector2.ZERO, Vector2.ZERO)
	for corner: Vector2 in [Vector2(control.size.x, 0.0), control.size, Vector2(0.0, control.size.y)]:
		rect = rect.expand(transform * corner)
	return rect


## Dec 31 (Part C): what a card's tooltip never covers: the turn and phase panel, To Combat, End Turn, Select All Attackers (while
## shown) and the player's hand (`hand_rect_source`, set by the battle screen).
var hand_rect_source: Callable = Callable()


func tip_keep_off() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	if _side_panel != null and is_instance_valid(_side_panel):
		rects.append(_side_panel.get_global_rect())
	for button: Control in [primary_button, end_turn_button, attack_all_button]:
		if button != null and is_instance_valid(button) and button.is_visible_in_tree():
			rects.append(button.get_global_rect())
	if hand_rect_source.is_valid():
		var hand: Rect2 = hand_rect_source.call() as Rect2
		if hand.has_area():
			rects.append(hand)
	return rects


## Like `tip_position`, but the box also keeps off every rectangle of `avoid`: beside the card on its right, else on its left (it
## moves to the other side instead of covering something), slid up or down along the card when that clears what is in the way;
## above or below the card when neither side is free. Falls back to `tip_position` when no free place exists.
static func tip_position_clear(anchor: Rect2, box: Vector2, screen: Vector2, avoid: Array[Rect2], gap: float = TIP_GAP, margin: float = TIP_MARGIN) -> Vector2:
	var plain: Vector2 = tip_position(anchor, box, screen, gap, margin)
	if avoid.is_empty():
		return plain
	var free: Callable = func(at: Vector2) -> bool:
		var rect: Rect2 = Rect2(at, box)
		if at.x < margin - 0.5 or at.y < margin - 0.5 or rect.end.x > screen.x - margin + 0.5 or rect.end.y > screen.y - margin + 0.5:
			return false
		if rect.grow(-1.0).intersects(anchor):
			return false
		for other: Rect2 in avoid:
			if rect.grow(-1.0).intersects(other):
				return false
		return true
	if bool(free.call(plain)):
		return plain
	var top: float = clampf(anchor.position.y, margin, maxf(margin, screen.y - margin - box.y))
	var heights: Array[float] = [top]
	for other: Rect2 in avoid:
		heights.append(other.position.y - gap - box.y)
		heights.append(other.end.y + gap)
	var best: Vector2 = Vector2.INF
	var best_cost: float = INF
	var sides: Array[float] = [anchor.end.x + gap, anchor.position.x - gap - box.x]
	for side: int in range(sides.size()):
		for y: float in heights:
			var at: Vector2 = Vector2(sides[side], y)
			# a little cost for the far side, more for sliding away from the card's top, much more for leaving the card's height
			var cost: float = absf(y - top) + float(side) * 40.0 + (600.0 if y > anchor.end.y or y + box.y < anchor.position.y else 0.0)
			if cost < best_cost and bool(free.call(at)):
				best = at
				best_cost = cost
	if best != Vector2.INF:
		return best
	var xs: Array[float] = [clampf(anchor.position.x + (anchor.size.x - box.x) * 0.5, margin, maxf(margin, screen.x - margin - box.x))]
	for other: Rect2 in avoid:
		xs.append(other.position.x - gap - box.x)
	for x: float in xs:
		for y: float in [anchor.position.y - gap - box.y, anchor.end.y + gap]:
			if bool(free.call(Vector2(x, y))):
				return Vector2(x, y)
	return plain


## Where the ability box stands for a card at anchor (screen rect): right of the card, or left of it near the right edge, top-aligned with the card and kept
## on screen; above (or below) the card only when neither side has room. The box never overlaps the card.
static func tip_position(anchor: Rect2, box: Vector2, screen: Vector2, gap: float = TIP_GAP, margin: float = TIP_MARGIN) -> Vector2:
	var y: float = clampf(anchor.position.y, margin, maxf(margin, screen.y - margin - box.y))
	var right: float = anchor.end.x + gap
	if right + box.x <= screen.x - margin:
		return Vector2(right, y)
	var left: float = anchor.position.x - gap - box.x
	if left >= margin:
		return Vector2(left, y)
	var x: float = clampf(anchor.position.x + (anchor.size.x - box.x) * 0.5, margin, maxf(margin, screen.x - margin - box.x))
	var above: float = anchor.position.y - gap - box.y
	return Vector2(x, above if above >= margin else anchor.end.y + gap)


## An enemy's set trap: no card, just what it is (Oct 19, traps as face-down cards).
func _show_face_down_trap(view: CardView) -> void:
	if _preview_card != null:
		_preview_card.queue_free()
		_preview_card = null
	for child: Node in _tooltip_box.get_children():
		child.queue_free()
	_tooltip_box.add_child(KeywordInfo.title_row("Face-down Trap", "", Settings.tooltip_font(22)))
	var body: Label = UIKit.label("The enemy set this trap. It springs by itself when its condition is met, then goes to their Refuse Pile.", &"", Settings.tooltip_font(19), UIStyle.PARCHMENT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(TIP_WIDTH - 32.0, 0)
	_tooltip_box.add_child(body)
	_tooltip.visible = true
	_preview_root.visible = true
	_anchor_tip(view)


# ---- Portrait ---------------------------------------------------------------------------


class Portrait:
	extends PanelContainer
	var title: String = ""
	var icon_key: String = "lorc/imp"
	## The enemy's Bestiary picture when one has been made (round, in place of the icon).
	var picture: Texture2D = null
	## Overnight Nov 4-5: the picture is drawn through the silver mirror shader (The Shattered Gallery's Echoes and Perfect Copy).
	var mirrored: bool = false
	var accent: Color = UIStyle.GOLD
	var hp: int = 10
	var max_hp: int = 10
	var _hp_label: Label
	var _bar: ProgressBar
	var _orbs: OrbRow
	var _shown_hp: float = 10.0
	var _tween: Tween
	## UI art kit (UI-HUD-PLAYERPLATE): the plate with its round portrait socket and name/HP band, the HP bar frame under it and the energy orbs under that.
	const PLATE_SIZE: Vector2 = Vector2(330, 126)
	const STAGE_SIZE: Vector2 = Vector2(330, 202)
	## The name's box on the plate's band: from the portrait socket to just short of the heart (x 226).
	const NAME_BOX: Rect2 = Rect2(128, 38, 92, 46)  # Fable Nov 12d (critic 9): 6 px clear of the portrait ring (the first letters touched it)
	var _art: bool = false
	var _ring: Panel

	## The boss phase's caption, above the band in the plate art's empty top edge (right of the portrait socket).
	const CAPTION_BOX: Rect2 = Rect2(124, 4, 196, 30)

	## "Primm - Phase Standardization" -> ["Primm", "Phase Standardization"] (name, boss phase); other names -> [name].
	static func plate_title_parts(text: String) -> PackedStringArray:
		var at: int = text.find(" - ")
		if at <= 0:
			return PackedStringArray([text])
		return PackedStringArray([text.substr(0, at), text.substr(at + 3)])

	## The largest font size (max_size down to min_size) at which every word of `text` fits `box` whole and the wrapped lines fit its
	## height; `one_line` asks for the whole text on one line.
	static func plate_title_size(font: Font, text: String, box: Vector2, max_size: int, min_size: int, one_line: bool = false) -> int:
		for font_size: int in range(max_size, min_size - 1, -1):
			if one_line:
				if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= box.x:
					return font_size
				continue
			var widest: float = 0.0
			for word: String in text.split(" ", false):
				widest = maxf(widest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
			if widest > box.x:
				continue
			var height: float = font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, box.x, font_size, -1,
				TextServer.BREAK_WORD_BOUND | TextServer.BREAK_MANDATORY).y
			if height <= box.y - 2.0:
				return font_size
		return min_size

	func _picture_rect(px: float) -> TextureRect:
		var rect: TextureRect = TextureRect.new()
		rect.texture = picture
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		rect.custom_minimum_size = Vector2(px, px)
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mask: ShaderMaterial = ShaderMaterial.new()
		mask.shader = load("res://assets/shaders/mirror_tint.gdshader" if mirrored else "res://assets/shaders/circle_mask.gdshader") as Shader
		rect.material = mask
		return rect

	func _ready() -> void:
		_art = UiArt.has("UI-HUD-PLAYERPLATE")
		if _art:
			_build_art()
			return
		custom_minimum_size = Vector2(300, 172)
		size = Vector2(300, 172)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_theme_stylebox_override("panel", _frame(accent.darkened(0.2), 3, 12))
		var row: HBoxContainer = UIKit.hbox(12)
		add_child(row)
		var avatar: PanelContainer = PanelContainer.new()
		avatar.custom_minimum_size = Vector2(84, 84)
		avatar.add_theme_stylebox_override("panel", UIStyle.box(accent.darkened(0.6), accent, 3, 42))
		avatar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var glyph: TextureRect = _picture_rect(76.0) if picture != null else CardIcons.glyph(load(CardIcons.BASE + icon_key + ".svg") as Texture2D, Color("fdf3dc"), Vector2(60, 60))
		glyph.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		glyph.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		avatar.add_child(glyph)
		row.add_child(avatar)
		var column: VBoxContainer = UIKit.vbox(2)
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(column)
		column.add_child(UIKit.label(title, &"HeadingLabel", 22))
		var hp_row: HBoxContainer = UIKit.hbox(6)
		var heart: HeartIcon = HeartIcon.new()
		heart.custom_minimum_size = Vector2(34, 34)
		heart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hp_row.add_child(heart)
		_hp_label = UIKit.label(str(hp), &"", 40, UIStyle.PARCHMENT)
		_hp_label.add_theme_font_override("font", UIStyle.font_title())
		hp_row.add_child(_hp_label)
		column.add_child(hp_row)
		_bar = ProgressBar.new()
		_bar.custom_minimum_size = Vector2(0, 14)
		_bar.show_percentage = false
		_bar.max_value = max_hp
		_bar.value = hp
		column.add_child(_bar)
		_orbs = OrbRow.new()
		_orbs.custom_minimum_size = Vector2(0, 26)
		column.add_child(_orbs)
		_shown_hp = float(hp)
		_apply_hp(_shown_hp)

	func _build_art() -> void:
		custom_minimum_size = STAGE_SIZE
		size = STAGE_SIZE
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var stage: Control = Control.new()
		stage.custom_minimum_size = STAGE_SIZE
		stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(stage)
		var plate: TextureRect = TextureRect.new()
		plate.texture = UiArt.texture("UI-HUD-PLAYERPLATE")
		plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		plate.stretch_mode = TextureRect.STRETCH_SCALE
		plate.size = PLATE_SIZE
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(plate)
		# The red ring that marks the plate as a legal target (the round portrait socket, the whole plate outline).
		_ring = Panel.new()
		_ring.size = PLATE_SIZE
		_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ring.add_theme_stylebox_override("panel", UIStyle.box(Color(1, 0.2, 0.2, 0.12), Color("ff5a5a"), 5, 22, 14))
		_ring.visible = false
		stage.add_child(_ring)
		var glyph: TextureRect = _picture_rect(62.0) if picture != null else CardIcons.glyph(load(CardIcons.BASE + icon_key + ".svg") as Texture2D, accent.darkened(0.55), Vector2(50, 50))
		var glyph_px: float = 62.0 if picture != null else 50.0
		glyph.position = Vector2(66, 62) - Vector2(glyph_px, glyph_px) * 0.5
		glyph.size = Vector2(glyph_px, glyph_px)
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(glyph)
		# Overnight Oct 31 - Nov 1 (the boss plate wrap): the name sits in a clipping box the size of the band (the label alone grew past
		# its set size and ran under the heart, so no font fit showed), at the largest size where every word fits whole. A boss phase
		# ("Primm - Phase Standardization") goes on a gold caption above the band; the band keeps the name.
		var parts: PackedStringArray = plate_title_parts(title)
		var box: Control = Control.new()
		box.name = "NameBox"
		box.position = NAME_BOX.position
		box.size = NAME_BOX.size
		box.clip_contents = true
		box.mouse_filter = Control.MOUSE_FILTER_PASS
		box.tooltip_text = title
		stage.add_child(box)
		var name_label: Label = UIKit.label(parts[0], &"", 21, Color("2b2233"), HORIZONTAL_ALIGNMENT_LEFT)
		name_label.name = "NameLabel"
		name_label.add_theme_font_override("font", UIStyle.font_title())
		name_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		name_label.add_theme_constant_override("line_spacing", -3)
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD
		name_label.add_theme_font_size_override("font_size", plate_title_size(UIStyle.font_title(), parts[0], NAME_BOX.size, 22, 10))
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(name_label)
		name_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if parts.size() > 1:
			var caption: Label = UIKit.label(parts[1], &"", 17, UIStyle.GOLD, HORIZONTAL_ALIGNMENT_LEFT)
			caption.name = "PhaseCaption"
			caption.add_theme_font_override("font", UIStyle.font_title())
			caption.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.1))
			caption.add_theme_constant_override("outline_size", 5)
			caption.add_theme_font_size_override("font_size", plate_title_size(UIStyle.font_title(), parts[1], Vector2(CAPTION_BOX.size.x, 999.0), 18, 11, true))
			caption.position = CAPTION_BOX.position
			caption.size = CAPTION_BOX.size
			caption.clip_text = true
			caption.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stage.add_child(caption)
		var heart: HeartIcon = HeartIcon.new()
		heart.custom_minimum_size = Vector2(34, 34)
		heart.size = Vector2(34, 34)
		heart.position = Vector2(226, 46)
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(heart)
		_hp_label = UIKit.label(str(hp), &"", 34, Color("8f1f1f"))
		_hp_label.add_theme_font_override("font", UIStyle.font_title())
		_hp_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		_hp_label.position = Vector2(262, 40)
		_hp_label.size = Vector2(46, 46)
		_hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		stage.add_child(_hp_label)
		_bar = ProgressBar.new()
		_bar.show_percentage = false
		_bar.max_value = max_hp
		_bar.value = hp
		_bar.position = Vector2(8, 130)
		_bar.size = Vector2(PLATE_SIZE.x - 16.0, 40)
		UiSkin.skin_bar(_bar, "hp", 40.0, Color("6fbf73"))
		stage.add_child(_bar)
		_orbs = OrbRow.new()
		_orbs.position = Vector2(14, 172)
		_orbs.size = Vector2(PLATE_SIZE.x - 28.0, 26)
		stage.add_child(_orbs)
		_shown_hp = float(hp)
		_apply_hp(_shown_hp)

	func _frame(border: Color, width: int, shadow: int) -> StyleBoxFlat:
		var style: StyleBoxFlat = UIStyle.box(Color(0.06, 0.04, 0.1, 0.9), border, width, 16, shadow)
		style.set_content_margin_all(14)
		return style

	func set_targetable(active: bool) -> void:
		if _art:
			if _ring != null:
				_ring.visible = active
			return
		var color: Color = Color("ff5a5a") if active else accent.darkened(0.2)
		add_theme_stylebox_override("panel", _frame(color, 5 if active else 3, 18 if active else 12))

	func set_hp(value: int, animate: bool) -> void:
		hp = value
		if _hp_label == null:
			return
		_bar.max_value = max_hp
		if not animate:
			_apply_hp(float(value))
			return
		if _tween != null and _tween.is_valid():
			_tween.kill()
		var hurt: bool = float(value) < _shown_hp
		_tween = create_tween()
		_tween.tween_method(_apply_hp, _shown_hp, float(value), HURT_DROP_SECONDS if hurt and _bar is ArtBar else 0.5)
		if hurt:
			_start_trail(float(value))
		else:
			_set_trail(-1.0)
		_flash_bar(hurt)

	## Dec 9 night (Part C): the HP bar drops at once and the part just lost stays pale for a moment, then drains after it, so the size
	## of a hit reads at a glance. A second hit during the hold keeps the older, longer segment.
	const HURT_DROP_SECONDS: float = 0.12
	const TRAIL_HOLD_SECONDS: float = 0.35
	const TRAIL_DRAIN_SECONDS: float = 0.4
	var trail_from: float = -1.0
	var _trail_tween: Tween

	func _start_trail(to_value: float) -> void:
		if not (_bar is ArtBar):
			return
		var bar: ArtBar = _bar as ArtBar
		trail_from = maxf(_shown_hp, bar.trail_value)
		bar.trail_value = trail_from
		if _trail_tween != null and _trail_tween.is_valid():
			_trail_tween.kill()
		_trail_tween = create_tween()
		_trail_tween.tween_interval(TRAIL_HOLD_SECONDS)
		_trail_tween.tween_method(_set_trail, trail_from, to_value, TRAIL_DRAIN_SECONDS)
		_trail_tween.tween_callback(_set_trail.bind(-1.0))

	func _set_trail(value: float) -> void:
		if _bar is ArtBar:
			(_bar as ArtBar).trail_value = value

	## Battle feel, Part C: a red flash on the HP bar when hit, a green shimmer when healed (softer with Reduce flashing).
	func _flash_bar(hurt: bool) -> void:
		if _bar == null:
			return
		var strength: float = 0.35 if Settings.reduce_flashing else 1.0
		var peak: Color = Color(1.0 + 0.9 * strength, 1.0 - 0.5 * strength, 1.0 - 0.5 * strength) if hurt else Color(1.0 - 0.3 * strength, 1.0 + 0.6 * strength, 1.0 - 0.1 * strength)
		var flash: Tween = create_tween()
		var pulses: int = 1 if hurt else 2
		for pulse: int in range(pulses):
			flash.tween_property(_bar, "modulate", peak, 0.06 if hurt else 0.14)
			flash.tween_property(_bar, "modulate", Color.WHITE, 0.22 if hurt else 0.18)
		if hurt and _hp_label != null:
			_hp_label.pivot_offset = _hp_label.size * 0.5
			var bump: Tween = create_tween()
			bump.tween_property(_hp_label, "scale", Vector2(1.3, 1.3), 0.06)
			bump.tween_property(_hp_label, "scale", Vector2.ONE, 0.18)

	func _apply_hp(value: float) -> void:
		_shown_hp = value
		_hp_label.text = str(maxi(0, roundi(value)))
		_bar.value = value
		var ratio: float = value / maxf(float(max_hp), 1.0)
		UiSkin.set_bar_fill(_bar, Color("6fbf73") if ratio > 0.6 else (Color("e0b03a") if ratio > 0.3 else UIStyle.HP_RED))

	func set_infrastructure(infrastructure: Array[CardInstance]) -> void:
		if _orbs != null:
			_orbs.infrastructure = infrastructure.duplicate()
			_orbs.queue_redraw()
			_orbs.mouse_filter = Control.MOUSE_FILTER_PASS
			_orbs.tooltip_text = _infrastructure_tooltip(infrastructure)


	## Which energy is ready right now, per Path (activating infrastructure pays for cards).
	func _infrastructure_tooltip(infrastructure: Array[CardInstance]) -> String:
		var ready_by_path: Dictionary = {}
		var ready_count: int = 0
		for infra: CardInstance in infrastructure:
			if not infra.exhausted:
				ready_count += 1
				ready_by_path[infra.data.color] = int(ready_by_path.get(infra.data.color, 0)) + 1
		var parts: PackedStringArray = []
		for path: Variant in ready_by_path.keys():
			parts.append("%d %s" % [int(ready_by_path[path]), UIStyle.affinity_name(path as Affinity.Type)])
		var available: String = ", ".join(parts) if not parts.is_empty() else "none"
		return "Infrastructure: %d of %d ready (filled orbs).
Activating an infrastructure gives 1 energy of its Path; playing a card activates the infrastructure that pays for it, and they all ready again next turn.
Energy empties at the end of each turn: it never carries over. Path Resources stay on the tray until you use them.
Energy available: %s." % [ready_count, infrastructure.size(), available]

class HeartIcon:
	extends Control

	func _draw() -> void:
		var icon: Texture2D = IconArt.texture("ICON-STAT-HP", 34.0)
		if icon != null:
			draw_texture_rect(icon, Rect2(Vector2.ZERO, Vector2(34, 34)), false)
			return
		var points: PackedVector2Array = PackedVector2Array()
		for step: int in range(40):
			var a: float = TAU * float(step) / 40.0
			var x: float = 16.0 * pow(sin(a), 3.0)
			var y: float = -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))
			points.append(Vector2(17.0 + x, 16.0 + y) * 0.98)
		draw_colored_polygon(points, UIStyle.HP_RED.darkened(0.35))
		var inner: PackedVector2Array = PackedVector2Array()
		for point: Vector2 in points:
			inner.append((point - Vector2(17, 16)) * 0.82 + Vector2(17, 16))
		draw_colored_polygon(inner, UIStyle.HP_RED)
		draw_circle(Vector2(10.0, 9.0), 3.0, Color(1, 1, 1, 0.45))


class OrbRow:
	extends Control
	var infrastructure: Array[CardInstance] = []

	func _draw() -> void:
		var x: float = 11.0
		for infra: CardInstance in infrastructure:
			var color: Color = UIStyle.affinity_color(infra.data.color)
			var orb: Texture2D = IconArt.texture("ICON-ENERGY-GENERIC" if infra.data.produces_any else IconArt.energy_id(infra.data.color), 24.0)
			if orb != null:
				draw_texture_rect(orb, Rect2(Vector2(x - 11.0, 2.0), Vector2(22, 22)), false, Color(0.35, 0.35, 0.4, 0.55) if infra.exhausted else Color.WHITE)
				x += 22.0
				continue
			if infra.exhausted:
				draw_arc(Vector2(x, 13.0), 8.0, 0.0, TAU, 20, color.darkened(0.3), 2.5, true)
			else:
				draw_circle(Vector2(x, 13.0), 10.0, color.darkened(0.5))
				draw_circle(Vector2(x, 13.0), 8.0, color)
				draw_circle(Vector2(x - 2.5, 10.0), 2.6, Color(1, 1, 1, 0.5))
			x += 22.0
