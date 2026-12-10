class_name ArenaScreen
extends OverlayScreen
## The Grand Clashatorium's UI (Part G): every encounter in three tiers with its kind (battle / puzzle), its rules, its
## first-clear prize and whether it has been cleared, and a Fight button. After a fight the town reopens this screen with a
## banner saying what happened (and what was won). Text: story file `arena.*`; data: `ArenaDefs`.

signal fight_chosen(encounter_id: String)

## Set by the town after a fight: the `Session.pending_arena_result` to announce at the top.
var result: Dictionary = {}
var _rows: Dictionary = {}


func _ready() -> void:
	screen_title = StoryText.shared().text("town.arena.name")
	title_icon_id = "ICON-MAP-ARENA"
	vendor_screen_id = "VS-BELLOWS"
	vendor_inset = 500.0
	super._ready()
	Audio.sting(&"STG-ARENA")


func _build() -> void:
	var story: StoryText = StoryText.shared()
	var cleared: int = Session.arena_cleared_count()
	header_extra.add_child(UIKit.label("%d of %d cleared" % [cleared, ArenaDefs.all().size()], &"", 28, UIStyle.GOLD))
	if not result.is_empty():
		body.add_child(_result_banner(story))
		_show_result_popups.call_deferred()
	if stage != null:
		body.add_child(_podium())
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var list: VBoxContainer = UIKit.vbox(10)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for tier: int in range(1, ArenaDefs.TIER_COUNT + 1):
		var open: bool = Session.arena_tier_open(tier)
		var head: HBoxContainer = UIKit.hbox(14)
		list.add_child(head)
		var tier_label: Label = UIKit.label(story.text("arena.tier.%d" % tier), &"HeadingLabel", 32)
		tier_label.name = "Tier%d" % tier
		if not open:
			tier_label.modulate = Color(0.6, 0.6, 0.65)
		head.add_child(tier_label)
		var tier_blurb: Label = UIKit.label(story.text("arena.tier.%d.blurb" % tier) if open else "Locked: beat every bout of %s first." % story.text("arena.tier.%d" % (tier - 1)), &"MutedLabel", 20)
		tier_blurb.size_flags_vertical = Control.SIZE_SHRINK_END
		head.add_child(tier_blurb)
		for encounter: ArenaEncounter in ArenaDefs.in_tier(tier):
			var row: Control = _row(encounter, story)
			if not open:
				row.modulate = Color(0.55, 0.55, 0.6, 0.85)
				var fight: Button = row.find_child("Fight_%s" % encounter.id, true, false) as Button
				if fight != null:
					fight.disabled = true
					fight.text = "Locked"
			list.add_child(row)


func _result_banner(story: StoryText) -> Control:
	var panel: PanelContainer = UIKit.panel()
	panel.name = "ArenaResultBanner"
	var column: VBoxContainer = UIKit.vbox(4)
	panel.add_child(column)
	var encounter: ArenaEncounter = ArenaDefs.find(str(result.get("id", "")))
	var won: bool = bool(result.get("won", false))
	var headline: String
	if won:
		headline = story.text("arena.puzzle.won") if encounter != null and encounter.is_puzzle() else story.text("arena.won.first" if bool(result.get("first_clear", false)) else "arena.won.replay")
	else:
		headline = story.text("arena.puzzle.lost") if encounter != null and encounter.is_puzzle() else story.text("arena.lost")
	var head: Label = UIKit.label(headline, &"HeadingLabel", 26, UIStyle.GOOD if won else Color("e8625a"))
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.custom_minimum_size = Vector2(1500.0 - _narrow(), 0)
	column.add_child(head)
	if bool(result.get("first_clear", false)):
		# Dec 9 night (Part B7): the prize with its pictures (the line of words stays for a reader and the tests)
		var prize_row: HBoxContainer = UIKit.hbox(14)
		var prize: Label = UIKit.label("Prize:", &"", 24, UIStyle.GOLD)
		prize.name = "ArenaPrizeLine"
		prize.set_meta("full_text", "Prize: %s" % reward_text(result.get("reward", {}) as Dictionary))
		prize_row.add_child(prize)
		var prize_chips: HFlowContainer = RewardChips.row(result.get("reward", {}) as Dictionary, 34.0, 24)
		prize_chips.alignment = FlowContainer.ALIGNMENT_BEGIN
		prize_chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prize_row.add_child(prize_chips)
		column.add_child(prize_row)
	elif won and int(result.get("replay_gold", 0)) > 0:
		column.add_child(RewardChips.row({"gold": int(result["replay_gold"])}, 30.0, 22))
	return panel


func _row(encounter: ArenaEncounter, story: StoryText) -> Control:
	var cleared: bool = Session.is_arena_cleared(encounter.id)
	var panel: PanelContainer = UIKit.panel(&"DarkPanel")
	panel.name = "ArenaRow_%s" % encounter.id
	panel.custom_minimum_size = Vector2(1620.0 - _narrow(), 0)
	var line: HBoxContainer = UIKit.hbox(18)
	panel.add_child(line)
	var icon_key: String = "lorc/crystal-ball" if encounter.is_puzzle() else "lorc/crossed-swords"
	line.add_child(CardIcons.glyph(CardIcons.named(icon_key) if encounter.is_puzzle() else CardIcons.ui("attack"), UIStyle.GOLD if not cleared else UIStyle.GOOD, Vector2(64, 64)))
	var info: VBoxContainer = UIKit.vbox(3)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(info)
	var title_row: HBoxContainer = UIKit.hbox(12)
	info.add_child(title_row)
	title_row.add_child(UIKit.label(encounter.title(), &"HeadingLabel", 28))
	var kind_tag: Label = UIKit.label(story.text("arena.screen.puzzle" if encounter.is_puzzle() else "arena.screen.battle"), &"", 18, Color("9cc8ff") if encounter.is_puzzle() else Color("ffb08a"))
	title_row.add_child(kind_tag)
	var status: Label = UIKit.label(story.text("arena.screen.cleared" if cleared else "arena.screen.new"), &"", 18, UIStyle.GOOD if cleared else UIStyle.GOLD)
	status.name = "Status"
	title_row.add_child(status)
	var blurb: Label = UIKit.label(encounter.blurb(), &"", 20, UIStyle.PARCHMENT)
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.custom_minimum_size = Vector2(1040.0 - _narrow(), 0)
	info.add_child(blurb)
	var rules: Label = UIKit.label(encounter.rules(), &"MutedLabel", 19)
	rules.name = "Rules"
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules.custom_minimum_size = Vector2(1040.0 - _narrow(), 0)
	info.add_child(rules)
	var prize_box: VBoxContainer = UIKit.vbox(2)
	prize_box.custom_minimum_size = Vector2(330.0 - _narrow() * 0.2, 0)
	line.add_child(prize_box)
	prize_box.add_child(UIKit.label("Each win pays", &"MutedLabel", 17))
	var prize: Label = UIKit.label(reward_text(ArenaScenario.resolve_reward(encounter, Session.profile.primary_affinity)), &"", 21, UIStyle.GOLD)
	prize.name = "PrizeText"
	prize.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prize.custom_minimum_size = Vector2(320.0 - _narrow() * 0.2, 0)
	var piece: EquipmentData = Session.content.equipment_piece(str(encounter.reward.get("equipment", "")))
	if piece != null:
		prize.tooltip_text = piece.tooltip_text()
		prize.mouse_filter = Control.MOUSE_FILTER_STOP
	prize_box.add_child(prize)
	# Dec 9 night (Part B7): the bout's prize as pictures with names (the words alone before)
	var row_chips: HFlowContainer = RewardChips.row(ArenaScenario.resolve_reward(encounter, Session.profile.primary_affinity), 30.0, 20)
	if row_chips.get_child_count() > 0:
		row_chips.name = "PrizeChips"
		row_chips.alignment = FlowContainer.ALIGNMENT_BEGIN
		row_chips.add_theme_constant_override("h_separation", 14)
		row_chips.custom_minimum_size = Vector2(320.0 - _narrow() * 0.2, 0)
		if piece != null:
			row_chips.tooltip_text = piece.tooltip_text()
			row_chips.mouse_filter = Control.MOUSE_FILTER_STOP
		prize_box.add_child(row_chips)
		prize.visible = false
	else:
		row_chips.free()
	var button: FancyButton = FancyButton.make(story.text("arena.screen.replay" if cleared else "arena.screen.fight"), &"" if cleared else &"PrimaryButton", Vector2(220.0 - _narrow() * 0.1, 60))
	button.name = "Fight_%s" % encounter.id
	button.pressed.connect(func() -> void: fight_chosen.emit(encounter.id))
	line.add_child(button)
	_rows[encounter.id] = panel
	return panel


## The rows are this much narrower next to the announcer's booth (the vendor stage takes the left side).
func _narrow() -> float:
	return 0.0 if stage == null else 380.0


## Overnight Nov 19 (Part 6.2): the prize podium shows the current tier's prize (paid once every bout of the tier is beaten); later tiers'
## prizes are greyed out and locked until reached.
func _podium() -> Control:
	var panel: PanelContainer = UIKit.panel()
	panel.name = "PrizePodium"
	var line: HBoxContainer = UIKit.hbox(18)
	panel.add_child(line)
	line.add_child(UIKit.label("Prize podium", &"HeadingLabel", 26, UIStyle.GOLD))
	var story: StoryText = StoryText.shared()
	var current: int = ArenaDefs.current_tier(Session.flags)
	if current > ArenaDefs.TIER_COUNT:
		line.add_child(UIKit.label("Every prize is yours, champion.", &"", 22, UIStyle.GOOD))
		return panel
	for tier: int in range(current, ArenaDefs.TIER_COUNT + 1):
		var box: VBoxContainer = UIKit.vbox(2)
		box.name = "PodiumTier%d" % tier
		var locked: bool = tier != current
		box.add_child(UIKit.label(story.text("arena.tier.%d" % tier) + (" (locked)" if locked else ": the prize for beating every bout"), &"MutedLabel", 17))
		var prize: Label = UIKit.label(reward_text(ArenaDefs.TIER_PRIZES.get(tier, {}) as Dictionary) if not locked else "???", &"", 20, UIStyle.GOLD if not locked else UIStyle.MUTED)
		prize.name = "PodiumPrize"
		prize.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		prize.custom_minimum_size = Vector2(300 if not locked else 120, 0)
		box.add_child(prize)
		if not locked:
			var tier_chips: HFlowContainer = RewardChips.row(ArenaDefs.TIER_PRIZES.get(tier, {}) as Dictionary, 30.0, 20)
			if tier_chips.get_child_count() > 0:
				tier_chips.name = "PodiumChips"
				tier_chips.alignment = FlowContainer.ALIGNMENT_BEGIN
				tier_chips.add_theme_constant_override("h_separation", 14)
				tier_chips.custom_minimum_size = Vector2(300, 0)
				box.add_child(tier_chips)
				prize.visible = false
			else:
				tier_chips.free()
		if locked:
			box.modulate = Color(0.6, 0.6, 0.65, 0.8)
		line.add_child(box)
	return panel


## Overnight Nov 19 (Part 6.6): after a win, "Victory!" with what was won; when a tier is complete, a second pop-up with the tier's prize and
## the next tier opening. Each waits for a click or Space.
## Screenshots only: skip straight to the tier-complete pop-up.
static var skip_victory_for_shot: bool = false


func _show_result_popups() -> void:
	if not bool(result.get("won", false)) or not is_inside_tree():
		return
	if skip_victory_for_shot:
		skip_victory_for_shot = false
		await _tier_popup()
		return
	# Dec 9 night (Part B7): the prize as pictures with names (it was one line of words)
	var lines: Array[String] = []
	var prize: Dictionary = {}
	if bool(result.get("first_clear", false)):
		prize = (result.get("reward", {}) as Dictionary).duplicate()
	elif int(result.get("replay_gold", 0)) > 0:
		prize = {"gold": int(result["replay_gold"])}
	# Fable Nov 20 (Part 7): a solved puzzle repeats its "What you just did" line with the prize
	var solved: ArenaEncounter = ArenaDefs.find(str(result.get("id", "")))
	var body: String = "You won on the sand. Here is what you take home:"
	if solved != null and solved.is_puzzle() and not solved.lesson.is_empty():
		body = "What you just did: %s" % solved.lesson
	var victory: AnnouncementScreen = AnnouncementScreen.make("Puzzle solved!" if solved != null and solved.is_puzzle() else "Victory!", body, lines)
	victory.name = "ArenaVictory"
	victory.reward = prize
	add_child(victory)
	await victory.finished
	victory.queue_free()
	await _tier_popup()


func _tier_popup() -> void:
	if result.has("tier_complete"):
		var tier: int = int(result["tier_complete"])
		var story: StoryText = StoryText.shared()
		var body_text: String = "Every bout of %s is beaten." % story.text("arena.tier.%d" % tier)
		if result.has("next_tier"):
			body_text += " %s is open!" % story.text("arena.tier.%d" % int(result["next_tier"]))
		else:
			body_text += " You have beaten the whole Undercroft. More copies of Announcer Grand Bellows are sold at Sable's stall."
		var done: AnnouncementScreen = AnnouncementScreen.make("Tier complete!", body_text, ["Tier prize:"] as Array[String])
		done.name = "ArenaTierComplete"
		done.reward = (result.get("tier_prize", {}) as Dictionary).duplicate()  # Dec 9 night (Part B7): with pictures
		add_child(done)
		await done.finished
		done.queue_free()

## "90 gold, 40 XP, 5 Beefcake essence" / "Champion's Laurels (Helm)" - the prize of a (resolved) reward.
static func reward_text(reward: Dictionary) -> String:
	var parts: PackedStringArray = []
	if reward.has("equipment"):
		var piece: EquipmentData = Session.content.equipment_piece(str(reward["equipment"]))
		if piece != null:
			parts.append("%s (%s)" % [piece.source_name, EquipmentData.slot_name(piece.slot)])
	if reward.has("item"):
		var item: ItemData = Session.content.item(str(reward["item"]))
		if item != null:
			parts.append(item.display_name)
	if reward.has("card"):
		var card: CardData = Session.card_by_id(str(reward["card"]))
		if card != null:
			parts.append(card.display_name)
	if reward.has("pack"):
		var pack: PackData = PackCatalog.find(str(reward["pack"]))
		if pack != null:
			parts.append("a %s" % pack.display_name)
	if reward.has("gold"):
		parts.append("%d gold" % int(reward["gold"]))
	if reward.has("xp"):
		parts.append("%d XP" % int(reward["xp"]))
	if reward.has("essence"):
		var essence: Dictionary = reward["essence"] as Dictionary
		var by_amount: Dictionary = {}
		for path: Variant in essence.keys():
			by_amount[int(essence[path])] = by_amount.get(int(essence[path]), []) as Array
			(by_amount[int(essence[path])] as Array).append(Affinity.display_name(int(path) as Affinity.Type))
		for amount: Variant in by_amount.keys():
			parts.append("%d %s essence" % [int(amount), "/".join(PackedStringArray(by_amount[amount] as Array))])
	return ", ".join(parts)
