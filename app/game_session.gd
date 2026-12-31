extends Node
## Nov 25 night (Part C): preloaded (a new class is not in the class cache until the next import).
const OPPONENT_HANDS = preload("res://core/game/opponent_hands.gd")
## The running game's shared state: content, the player's profile/collection/deck, gold, story
## flags, and the current dungeon run. Everything here is plain data that SaveSystem stores.

const STARTING_GOLD: int = 120
const DECK_NAME: String = "Wanderer's Deck"

## Set to false by tools and tests so they never touch the player's real save file.
var save_enabled: bool = true
## Where the campaign is saved (tests use their own file).
var save_path: String = SaveSystem.PATH
## Brief 16: seconds played (saved with the campaign, shown in the save slot list), the last place the hero was saved in and when the autosave thumbnail was last taken.
var playtime_seconds: float = 0.0
var last_location: String = "Crosspath"
var _last_autosave_thumb_msec: int = -100000
## Which slot the game was last loaded from or saved to (0 = the autosave).
var active_slot: int = 0

var content: ContentSet
## The global notification layer (essence conversions, toasts) - see `ToastLayer`.
var toasts: ToastLayer
var profile: PlayerProfile
var gold: int = 0
## The ACTIVE deck: what battles and dungeons use. It always mirrors the active slot of `deck_box` (assigning it writes the cards into that slot).
var deck: Deck:
	set(value):
		deck = value
		_sync_active_deck()
## Brief 16: the saved decks (names + card ids). See DeckBox.
var deck_box: DeckBox = DeckBox.new()
## Dec 10 (Part F): the Character page's saved sets of equipment (up to five; a save from before has five empty ones).
var gear_loadouts: GearLoadouts = GearLoadouts.new()
## Dec 3 sleeves: the unlockable sleeves this save has already been told about (a notice is shown once per sleeve), and the sleeve the
## player chose last, on any deck (a new draft deck starts with it).
var sleeves_known: Array[String] = []
var last_sleeve: String = ""
var _sleeve_notice_queue: Array[String] = []
var _deck_sync_paused: bool = false
var flags: Dictionary = {}
var run: DungeonRun
var dungeon_map: DungeonMap
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

## Everything a Condition (core/data/condition.gd) can check, beyond flags: see unlock_state().
## Lifetime gold spent (never decreases, unlike `gold`) - used by Condition.GOLD_SPENT.
var gold_spent_total: int = 0
## Dungeon names fully cleared - used by Condition.DUNGEON_CLEARED.
var cleared_dungeons: Array[String] = []
## Overnight Oct 28, Part 3: the feats earned by this campaign (saved under "feats") and the live-battle watcher (core/feats).
var feats: FeatTracker = FeatTracker.new()
var _feats_busy: bool = false
## Feat rewards (gold, essence) are paid only in a real, saving game; tests (saving off) opt in with this.
var pay_feat_rewards: bool = false
## Feat toasts held back while a battle is on screen (the boss entrance, the board, the result), shown when it ends.
var _feat_toast_queue: Array[String] = []
## The feat icon of each queued toast (art import Oct 29), same order as `_feat_toast_queue`.
var _feat_toast_icons: Array[String] = []
var _feat_hint_shown: bool = false
## card id -> true for every card owned, bought or faced in battle - the Codex (core/dungeon/
## card_codex.gd) shows these normally and everything else as a silhouette.
var seen_cards: Dictionary = {}
## Cards Oct 27, Part 2: card id -> true for every REWARD-LOCKED card the player has earned from its source (`CardAvailability`); the
## shelves, packs and picks may offer it from then on even if every copy was converted. `grandfathered_cards`: ENEMY-ONLY cards an
## older save already owned (kept, shown as grandfathered in the Collection Book) and cards the Dev Menu's override added.
var earned_cards: Dictionary = {}
var grandfathered_cards: Dictionary = {}
## Cards Oct 27, Part 3: card id -> true for cards that joined the collection since the Deck Station was last closed (its "New" badge).
var new_cards: Dictionary = {}
## Secret ids found (chests, hidden vendors...) - used by Condition.SECRET_FOUND.
var found_secrets: Array[String] = []
## Nov 28 (Part A.2): what each NPC has said to the player (`TalkMemory`): npc key -> {"lines": [line hashes], "stamp": progress stamp}.
var talk_heard: Dictionary = {}
## Part B: quest state (active/completed + counter baselines) and named progress counters
## (zone enemies beaten, minigames won...) that Condition.COUNTER reads.
var quest_log: QuestLog = QuestLog.new()
var counters: Dictionary = {}
## Hats, cloaks and dyes (purely visual; saved with the campaign).
var cosmetics: CosmeticState = CosmeticState.new()
## Level-ups earned outside a battle (quest rewards...) that the current scene still has to show.
var pending_level_ups: Array[LevelData] = []
## Polish round: reward boxes waiting to be shown (a finished quest's "Quest Complete" box). The world scenes show them one by one before any level-up popup.
var pending_popups: Array[RewardSummary] = []
var completed_quests: Array[String]:
	get:
		return quest_log.completed

## Part E: how many equipment-slot choices (levels 5/10/15/20/25) are waiting to be made. A
## counter, not a flag, so a single large XP grant that crosses more than one such level never
## silently loses a choice. The character screen/level-up screen show a choice while this is > 0.
var pending_equipment_choices: int = 0
## Overnight Oct 17, Part 6: level-ups pay the reward track's gold, packs and cosmetics (tests that count gold exactly turn it off;
## new_game turns it back on).
var level_track_grants: bool = true


## Overnight Nov 3-4, Part B7: the scripted battle triggers seen in this save ("key|id" -> true; EncounterScripts.seen is this Dictionary).
var seen_triggers: Dictionary = {}
## Part B8: the dungeon fog of this save: dungeon key -> {"entered": bool, "seen": [node ids], "all": bool (a migrated cleared dungeon)}.
var dungeon_fog: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EncounterScripts.hide_unseen = true
	EncounterScripts.seen = seen_triggers
	# The project name is the window title too; the save folder keeps its old name through config/custom_user_dir_name.
	DisplayServer.window_set_title("The Wayward Path")
	rng.randomize()
	content = ContentLibrary.load_all()
	toasts = ToastLayer.new()
	toasts.name = "ToastLayer"
	add_child(toasts)
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--no-save":
			save_enabled = false
	# Fable Nov 12d: a GUT run never writes the player's real autosave. Twelve test files switch saving back on at the default path,
	# and a full run rewrote campaign 1's autosave.json with test state. Under GUT the default path is a scratch file.
	# Overnight Nov 16 (Part 3.1): the real protection is SaveGuard, under every file call of the save system; this keeps the old scratch path.
	if SaveGuard.test_mode() and save_path == SaveSystem.PATH:
		save_path = "user://gut_temp_directory/session_autosave.json"
	if save_enabled and save_path == SaveSystem.PATH:
		SaveSlots.migrate_legacy()



func _process(delta: float) -> void:
	if profile != null and not get_tree().paused:
		playtime_seconds += delta

# ---- Campaign lifecycle -----------------------------------------------------------------


## Version of the campaign save layout. Bump it whenever a change makes old saves unreadable (ids
## renamed, systems added); `discard_incompatible_save` then resets the old save gracefully.
const SAVE_FORMAT: int = 3

## Set when an old save was reset; the title screen shows it once and clears it.
var save_reset_message: String = ""


func has_save() -> bool:
	return SaveSystem.exists(save_path)


## True when the file at `save_path` was written by this save format.
func save_is_compatible() -> bool:
	return int(SaveSystem.read(save_path).get("save_format", 1)) == SAVE_FORMAT


## Resets a save from an older format (proof-of-concept policy: no migration). The old file is kept
## next to the new one as `<name>.old`, and `save_reset_message` explains what happened. Returns
## true when a save was discarded.
func discard_incompatible_save() -> bool:
	if not has_save() or save_is_compatible():
		return false
	var real_path: String = SaveGuard.safe(save_path)
	var backup: String = real_path + ".old"
	if FileAccess.file_exists(backup):
		DirAccess.remove_absolute(backup)
	DirAccess.rename_absolute(real_path, backup)
	save_reset_message = "Your old save came from an earlier version of the game (the new card set, Resources and renamed terms) and could not be loaded. It was reset - please start a new game. (The old file was kept as save.json.old.)"
	return true


## Starts a fresh campaign. The profile is created when the Wellspring is chosen.
func new_game() -> void:
	profile = null
	_steps_seen = {}
	deck_box = DeckBox.new()
	gear_loadouts = GearLoadouts.new()
	sleeves_known = []
	last_sleeve = ""
	_sleeve_notice_queue = []
	deck = Deck.new()
	deck.deck_name = DECK_NAME
	gold = STARTING_GOLD
	flags = {}
	feats.reset()
	playtime_seconds = 0.0
	active_slot = 0
	_sync_freed_stories()
	sync_path_limit()
	sync_story_tokens()
	run = null
	dungeon_map = null
	gold_spent_total = 0
	cleared_dungeons = []
	locked_multi_path_grants = [] as Array[String]
	seen_cards = {}
	earned_cards = {}
	grandfathered_cards = {}
	new_cards = {}
	found_secrets = []
	talk_heard = {}
	quest_log.reset()
	counters = {}
	draft = null
	pending_draft_result = {}
	cosmetics = CosmeticState.new()
	zone_log = []
	map_fog = {}
	_fog_live = {}
	seen_triggers = {}
	EncounterScripts.seen = seen_triggers
	dungeon_fog = {}
	SpoilerFree.sync_dungeons(dungeon_fog)
	zone_run = null
	pending_level_ups = []
	pending_popups = []
	pending_equipment_choices = 0
	level_track_grants = true
	rng.randomize()


## Makes sure a complete, post-tutorial game exists (used when a scene - town, the vendor, the
## deck station... - is launched directly for testing/screenshots, skipping the starting area
## and the tutorial dungeon).
func ensure_game(color: Affinity.Type = Affinity.Type.BEEFCAKE) -> void:
	if profile == null:
		new_game()
		profile = CampaignStart.new_profile(content, color)
		# Stand in for the 3 tutorial reward picks (Part C), so the fast-forwarded state is a
		# real, legal 45-card deck exactly like finishing the trial for real would leave it.
		# Nov 27 day (the soak bot): only the picks the copy caps allow, as the real rewards give them (`add_cards`). The starter already
		# holds three copies of some of the sample cards (Beefcake's B-05, three Refusemancer cards), so the fourth copy made an
		# illegal state that the first load trimmed (to_dict -> from_dict -> to_dict lost a card from the deck and the collection).
		var picks: Array[CardData] = []
		deck = CampaignStart.starter_deck(content, color)
		for card: CardData in ElementChoice.offer_for(content, color).sample_cards:
			var in_deck: int = deck.cards.filter(func(other: CardData) -> bool: return other.id == card.id).size()
			if card.is_unlimited() or (profile.owned_copies(card.id) < copy_cap(card) and in_deck < deck_cap(card)):
				picks.append(card)
				profile.owned_cards.append(card)
		profile.intro_dungeon_cleared = true
		deck.cards.append_array(picks)
		deck.deck_name = DECK_NAME
		cleared_dungeons.append(TrialOfTheHollow.DUNGEON_NAME)
		set_flag(&"trial_cleared")
		# Oct 20: a fast-forwarded game is past Maren's early-game chain too, so the story's main quests are on offer at once (a real new
		# game never comes through here; tests of the chain build theirs with `choose_starting_path`).
		set_flag(StringName(QuestDefinitions.LEGACY_FLAG))


## Story v2 (Part C): the Rescuer's conversation in the forest asks which Path resonates the strongest within the Wanderer. Creates the profile and that Path's 45-card starting deck (Rebalance Part D) right away, so the
## cave gate afterwards just walks into the dungeon. Does nothing once a profile exists.
func choose_starting_path(color: Affinity.Type) -> void:
	if profile != null or not CampaignStart.is_valid_choice(color):
		return
	profile = CampaignStart.new_profile(content, color)
	deck = CampaignStart.starter_deck(content, color)
	deck.deck_name = DECK_NAME
	set_flag(&"rescuer_met")
	claim_own_path()
	save_game()


## Fix pass Nov 7 (owner decision D3): the starting Path only decides the deck, but its zone is the easiest first road - its main line (the
## gatekeeper) is given now and tracked, and the HUD tracker keeps a standing "Your Path" line (`PathDirection.tracker_line`).
## Old saves get the flag on load (no quest is started from here then: town entry offers it). True when the quest was started now.
func claim_own_path(start_now: bool = true) -> bool:
	if profile == null:
		return false
	var zone_id: String = PathDirection.zone_of(profile.primary_affinity)
	if zone_id.is_empty():
		return false
	flags[QuestDefinitions.own_path_flag(zone_id)] = true
	quest_log.preferred = QuestDefinitions.zone_main_id(zone_id)
	# Overnight Nov 7-8, Part 1.2: the gatekeeper quest itself waits until Maren sends the hero out after the intro line.
	if not start_now or not PathDirection.sent_out(flags):
		return false
	var own: String = QuestDefinitions.zone_main_id(zone_id)
	if not start_quest(own):
		return false
	quest_log.track(own)
	EventBus.quest_changed.emit()
	return true


## Set by the dungeon's last screen: the next starting-area visit is the scene at the cave mouth where Elder Maren waits (not saved).
var cave_exit_pending: bool = false

## New brief (third), Part D: the hidden tunnel in the starting area's bottom-left corner - the
## player still picks their element (the same `ElementChoiceScreen`), then gets a real, legal
## 48-card deck (the 45-card starting deck + 3 *random* on-element cards, `CampaignStart.
## random_element_cards` - unlike the normal tutorial's 3 curated reward picks), the same total
## XP/gold the tutorial's battles/boss would have paid (`TrialOfTheHollow.
## total_tutorial_rewards`), and the same tutorial-complete flags a real clear leaves, so the town
## opens normally. Only usable before a profile exists (a first-ever run), like the tunnel itself.
const SECRET_TUNNEL_ID: String = "starting_area_tunnel"


func skip_tutorial_via_secret_tunnel(color: Affinity.Type) -> void:
	if profile != null and profile.intro_dungeon_cleared:
		return
	if profile == null:
		profile = CampaignStart.new_profile(content, color)
	else:
		# Story v2: the Path was already chosen in the Rescuer's conversation; the tunnel keeps that choice.
		color = profile.primary_affinity
	var picks: Array[CardData] = CampaignStart.random_element_cards(content, color, 3, rng)
	profile.owned_cards.append_array(picks)
	profile.intro_dungeon_cleared = true
	deck = CampaignStart.starter_deck(content, color)
	deck.cards.append_array(picks)
	deck.deck_name = DECK_NAME
	cleared_dungeons.append(TrialOfTheHollow.DUNGEON_NAME)
	set_flag(&"trial_cleared")
	claim_own_path()
	discover_secret(SECRET_TUNNEL_ID)
	var totals: Dictionary = TrialOfTheHollow.total_tutorial_rewards()
	add_gold(int(totals.get("gold", 0)))
	add_xp(int(totals.get("xp", 0)))
	save_game()


func has_profile() -> bool:
	return profile != null


# ---- Gold, flags, collection ------------------------------------------------------------


func add_gold(amount: int) -> void:
	gold = maxi(0, gold + amount)
	if amount > 0 and counts_for_clear_bonus():
		run.gold_earned += amount
	EventBus.gold_changed.emit(gold)


## Overnight Nov 4-5, Part 2.2: gold paid inside a dungeon run counts toward its clear bonus (not the tutorial cave's).
func counts_for_clear_bonus() -> bool:
	return run != null and (main_dungeon_active or mini_active) and not _paying_clear_bonus


var _paying_clear_bonus: bool = false


## The clear bonus a boss win would pay now: everything the run has paid (`extra`: gold about to be paid, the boss fight's own).
func clear_bonus_preview(extra: int = 0) -> int:
	# Overnight Nov 7-8, Part 2.4: half the run's gold once more (was all of it).
	return roundi(float(run.gold_earned + extra) * Economy.CLEAR_BONUS_SHARE / 5.0) * 5 if run != null and (main_dungeon_active or mini_active) else 0


## Pays the clear bonus (once, when the boss falls) and records it in `result` ("clear_bonus") for the screens. Returns it.
func pay_clear_bonus(result: Dictionary) -> int:
	var bonus: int = clear_bonus_preview()
	if bonus <= 0:
		return 0
	_paying_clear_bonus = true
	add_gold(bonus)
	_paying_clear_bonus = false
	result["clear_bonus"] = bonus
	return bonus


## New brief, Part D: the price actually shown/charged after the profile's vendor_discount_percent
## reward(s) - the one place every vendor screen (cards, items, equipment) should read a price
## through, so a discount can never apply in some shops and not others.
func effective_price(base_price: int) -> int:
	return profile.discounted_price(base_price) if profile != null else base_price


func spend_gold(amount: int) -> bool:
	if amount > gold:
		return false
	gold -= amount
	gold_spent_total += amount
	EventBus.gold_changed.emit(gold)
	return true


## ---- Zone completion (Part D) -------------------------------------------------------------


func is_zone_completed(zone_id: String) -> bool:
	return ZoneCompletion.is_completed(flags, zone_id)


## Dec 17 (Part C): true inside a run of `zone_id`'s main dungeon, whichever way it was entered (the story, a replay, a dungeon
## draft). `Portraits.default_expression` asks, for a portrait that changes on stage in that dungeon (Grandmaster Flex).
func in_zone_main_dungeon_run(zone_id: String) -> bool:
	if run == null or dungeon_map == null or not (main_dungeon_active or mini_active or draft_dungeon_active):
		return false
	var plan: DungeonCatalog.Blueprint = MainDungeons.blueprint(zone_id) if MainDungeons.has_def(zone_id) else null
	return dungeon_key == zone_id or (plan != null and dungeon_key == plan.id)


## Dec 17 (Part C): whether this run's on-stage reveal has happened. "boss_with_flex": Grandmaster Flex was freed in this run and
## its boss room is cleared (the throne room's scene, where he tears off his robes, plays as that room is entered; nobody shows
## his portrait between that scene and the end of the fight).
func run_reveal_shown(what: String) -> bool:
	if run == null or dungeon_map == null:
		return false
	match what:
		"boss_with_flex":
			var boss: DungeonMap.MapNode = dungeon_map.boss()
			return HouseOfGainsDungeon.rescued(run) and boss != null and dungeon_map.is_cleared(boss.id)
	return false


func completed_zone_count() -> int:
	return ZoneCompletion.count(flags)


func arena_unlocked() -> bool:
	return ZoneCompletion.arena_unlocked(flags)


func alchemist_unlocked() -> bool:
	return ZoneCompletion.alchemist_unlocked(flags)


## Frees a zone (its dungeon boss was defeated): sets the saved flag once, switches the zone's story
## to its freed text, fires `EventBus.zone_completed` (the Arena and the Alchemist unlock from it)
## and saves. Returns true only the first time.
func complete_zone(zone_id: String) -> bool:
	if not ZoneDefs.has_def(zone_id) or is_zone_completed(zone_id):
		return false
	var alchemist_before: bool = alchemist_unlocked()
	var arena_before: bool = arena_unlocked()
	flags[str(ZoneCompletion.flag_name(zone_id))] = true
	# Overnight Nov 19 (Part 2.8): what opened is marked "new" on the map until the player looks.
	if alchemist_unlocked() and not alchemist_before:
		mark_vendor_new("alchemist")
	if arena_unlocked() and not arena_before:
		mark_vendor_new("arena")
	if not ExpansionGear.zone_vendor_stock(zone_id).entries.is_empty():
		mark_vendor_new("zone_" + zone_id)
	_sync_freed_stories()
	sync_path_limit()
	open_shuffle_house_if_due()  # Fable big pass Nov 23: the third freed zone opens the Shuffle House (if the zone drafts have not)
	refresh_quests()
	EventBus.zone_completed.emit(zone_id)
	check_feats()
	save_game()
	return true


## Dec 8 (Part D2): opens Crosspath's hidden vault - one random Epic card of the hero's starting Path joins the collection (`HiddenVault`).
## Once: null when it was opened before (an old save that took the old reward is not paid again). The caller shows the reward box.
func open_hidden_vault() -> CardData:
	if flag(HiddenVault.FLAG_OPENED) or profile == null or content == null:
		return null
	var owned: Dictionary = {}
	for card: CardData in HiddenVault.epic_pool(content, profile.primary_affinity):
		owned[card.id] = owned_count(card.id)
	var reward: CardData = HiddenVault.pick(content, profile.primary_affinity, rng, owned)
	set_flag(HiddenVault.FLAG_OPENED)
	if reward != null:
		add_cards([reward] as Array[CardData])
		flags["vault_card_" + reward.id] = true  # which card it was (bug reports, tests)
	save_game()
	return reward


## Dec 8 (Part A): freeing the FIRST zone puts Primm on alert (Caught Unprepared ends, `ZoneOrderEase`). True once, right after that
## freeing, for the notice the zone shows; a save that already had a zone free never gets it (nothing changes for it at that moment).
const PRIMM_ALERT_FLAG: StringName = &"primm_alert_shown"


func take_primm_alert() -> bool:
	if flag(PRIMM_ALERT_FLAG) or completed_zone_count() != 1 or flag(&"primm_defeated"):
		return false
	set_flag(PRIMM_ALERT_FLAG)
	return true


## Dec 12 (Part C): freeing the THIRD zone puts the last one on High Alert (`HighAlert`). True once per save, for the notice: right
## after that freeing, or (a save that already had three zones free) the next time the hero walks into a zone. The rule itself
## needs no flag: it is read from the zones freed.
func take_high_alert() -> bool:
	if flag(HighAlert.NOTICE_FLAG) or flag(&"primm_defeated") or HighAlert.zone_on_alert(flags).is_empty():
		return false
	set_flag(HighAlert.NOTICE_FLAG)
	return true


## Makes every zone story agree with the completion flags (after a load, a new game or a completion).
func _sync_freed_stories() -> void:
	for zone_id: String in ZoneDefs.all_ids():
		ZoneStoryText.set_zone_freed(zone_id, is_zone_completed(zone_id))


func flag(name: StringName) -> bool:
	return bool(flags.get(str(name), false))


func set_flag(name: StringName, value: bool = true) -> void:
	flags[str(name)] = value
	sync_path_limit()
	sync_story_tokens()
	refresh_quests()
	check_feats()
	EventBus.flag_set.emit(name)


## Keeps `PlayerProfile.zones_freed` equal to the number of freed zones (it decides how many Paths a deck may use).
func sync_path_limit() -> void:
	if profile != null:
		profile.zones_freed = ZoneCompletion.count(flags)


## How many memory fragments the Wanderer has recovered (Story v2 Part E).
func memories_recovered() -> int:
	return int(counters.get(MemoryDefs.COUNTER, 0))


## The fragment waiting to be played with Elder Maren (1..4), or 0.
func pending_memory() -> int:
	return MemoryDefs.pending(completed_zone_count(), memories_recovered())


## Records fragment `number` as recovered. The fourth one reveals who the Wanderer is.
func recover_memory(number: int) -> void:
	if number != memories_recovered() + 1 or number > MemoryDefs.COUNT:
		return
	counters[MemoryDefs.COUNTER] = number
	set_flag(MemoryDefs.flag_name(number))
	if number == MemoryDefs.COUNT:
		set_flag(MemoryDefs.FLAG_REVEALED)
	save_game()

## Story tokens that depend on the story flags: the capital's name (Primm's Perfection / Pathordia) and how the player is addressed (Wanderer / the prince).
func sync_story_tokens() -> void:
	RoyalFamily.set_capital_liberated(bool(flags.get("primm_defeated", false)))
	RoyalFamily.set_identity_revealed(bool(flags.get("prince_revealed", false)))
	RoyalFamily.set_rescuer_named(bool(flags.get("rescuer_named", false)))
	SpoilerFree.sync(flags)


## Any card (spell, token or basic infrastructure) by its id.
func card_by_id(id: String) -> CardData:
	var found: CardData = content.card(id)
	if found != null:
		return found
	for infra: Variant in content.infrastructure.values():
		if (infra as CardData).id == id:
			return infra as CardData
	return null


## Dec 17 (Part D): the player's own collection and level, also while a draft's stand-in is the profile in play (a draft fight, a
## dungeon draft): the "You own 1/3" line under a prize card counts the real collection (`OwnedCaption`).
func collection_profile() -> PlayerProfile:
	return _draft_real_profile if _draft_real_profile != null else profile


func collection_count(id: String) -> int:
	var owner: PlayerProfile = collection_profile()
	return owner.owned_copies(id) if owner != null else 0


func collection_level() -> int:
	var owner: PlayerProfile = collection_profile()
	return owner.level if owner != null else 1


func owned_count(id: String) -> int:
	if profile == null:
		return 0
	var count: int = 0
	for card: CardData in profile.owned_cards:
		if card.id == id:
			count += 1
	return count


## Marks a card seen for the Codex (owned/bought already imply this; call for cards faced in
## battle - see BattleScreen._on_game_event).
func record_seen(id: String) -> void:
	if not seen_cards.has(id):
		seen_cards[id] = true
		EventBus.collection_changed.emit()


func has_seen(id: String) -> bool:
	return owned_count(id) > 0 or bool(seen_cards.get(id, false))


## Cards Oct 27, Part 2: what the player has earned - every card owned plus every REWARD-LOCKED card earned once (card id -> true).
## The generators (`PackRoller`, `VendorStocks`, `RewardPicks`, `RewardGenerator`, `Alchemy`) take this to decide what they may offer.
func earned_cards_map() -> Dictionary:
	var result: Dictionary = earned_cards.duplicate()
	if profile != null:
		for card: CardData in profile.owned_cards:
			result[card.id] = true
	# Fable Nov 21 (Part 3): three- and four-Path cards are sealed until Primm is defeated (`MultiPathLock`, read by `CardAvailability`)
	if flag(MultiPathLock.FLAG_UNLOCKED):
		result[MultiPathLock.UNLOCK_KEY] = true
	return result


## Fable Nov 21 (Part 3): the ids of sealed three- and four-Path cards that reached the collection before Primm's defeat. No source
## should produce one; the tests open every pack type and read this (never saved).
var locked_multi_path_grants: Array[String] = []


## The "three- and four-Path cards are open" notice: true exactly once, the first time it is asked after Primm's defeat.
func take_multi_path_notice() -> bool:
	if not flag(MultiPathLock.FLAG_UNLOCKED) or flag(MultiPathLock.FLAG_NOTICE_SHOWN):
		return false
	set_flag(MultiPathLock.FLAG_NOTICE_SHOWN)
	return true


## The Deck Station's once-ever explanation of the seal: true the first time it is asked while a sealed card is in the collection.
func take_multi_path_tip() -> bool:
	if profile == null or flag(MultiPathLock.FLAG_UNLOCKED) or flag(&"tip_multi_path_locked"):
		return false
	for card: CardData in profile.owned_cards:
		if MultiPathLock.is_multi(card):
			set_flag(&"tip_multi_path_locked")
			return true
	return false


## Fable Nov 21 (Part 5.5): a reward that was already handed over outside a chest or a quest (a boss's first win, the vault's card, a
## gift, a prize chest's gear) goes into the same reward box, which waits for a click. `names` are the display names or ids of the cards,
## items and pieces of equipment that were given (`RewardLookup.find`); the box is queued for the world scene that is open.
func queue_reward_box(title: String, subtitle: String, gold_amount: int = 0, xp_amount: int = 0, names: Array[String] = [] as Array[String], header: String = "REWARD") -> RewardSummary:
	var summary: RewardSummary = RewardSummary.new()
	summary.kind = RewardSummary.Kind.CHEST
	summary.header = header
	summary.title = title
	summary.subtitle = subtitle
	summary.gold = maxi(gold_amount, 0)
	summary.xp = maxi(xp_amount, 0)
	for entry: String in names:
		var thing: Variant = RewardLookup.find(content, entry)
		if thing is EquipmentData:
			summary.equipment.append(thing as EquipmentData)
		elif thing is ItemData:
			summary.items.append(thing as ItemData)
		elif thing is CardData:
			summary.cards.append(thing as CardData)
		elif PackCatalog.find(entry) != null:
			summary.add_pack(entry, PackCatalog.find(entry).display_name)
	pending_popups.append(summary)
	return summary


## Whether a card is available to this player right now (`CardAvailability.allowed`): GENERAL always, REWARD-LOCKED once earned,
## ENEMY-ONLY never (except as a grandfathered copy already in the collection).
func card_available(card: CardData) -> bool:
	return CardAvailability.allowed(card, earned_cards_map())


## Cards Oct 27, Part 3: a card won, picked or found inside a dungeon joins the RUN's deck only in the Forgotten Cave's first run (the
## tutorial, whose picks build the starting deck). Everywhere else it goes to the collection alone, for the Deck Station.
func rewards_go_to_deck() -> bool:
	return run != null and profile != null and not profile.intro_dungeon_cleared


## The one-time tip after the first card that went to the collection instead of the deck (true exactly once per campaign, never in
## the tutorial): the reward boxes point the player to the Deck Station.
func take_collection_tip() -> bool:
	if profile == null or not profile.intro_dungeon_cleared or flag(&"tip_collection_deck"):
		return false
	set_flag(&"tip_collection_deck")
	return true


## The Deck Station was closed: every card has been seen, the "New" badges go.
func mark_new_cards_viewed() -> void:
	if new_cards.is_empty():
		return
	new_cards = {}
	save_game()


## An old save that already owned an ENEMY-ONLY card keeps it, marked grandfathered (run on load and after the Dev Menu override).
func _grandfather_owned_cards() -> void:
	if profile == null:
		return
	for card: CardData in profile.owned_cards:
		if CardAvailability.is_enemy_only(card) and not grandfathered_cards.has(card.id):
			grandfathered_cards[card.id] = true


## Nov 28 (Part A.2): the story progress talks are remembered against (`TalkMemory.stamp`).
func talk_stamp() -> int:
	return TalkMemory.stamp(profile.zones_freed if profile != null else 0, flag(&"primm_defeated"))


## Nov 28 (Part A.2): `key` (an NPC's talk key) just said `lines` ([] when the scene cannot list them) - saved with the game.
func record_talk(key: String, lines: Array[String]) -> void:
	TalkMemory.record(talk_heard, key, lines, talk_stamp())


func talk_state(key: String, preview: Array[String]) -> TalkMemory.State:
	return TalkMemory.state(talk_heard, key, preview, talk_stamp())


func found_secret(id: String) -> bool:
	return found_secrets.has(id)


func discover_secret(id: String) -> void:
	if not found_secrets.has(id):
		found_secrets.append(id)
		Audio.sting(&"STG-SECRET")
		refresh_quests()
		save_game()


## A plain-data snapshot for Condition.met() - see core/data/unlock_state.gd.
func unlock_state() -> UnlockState:
	var state: UnlockState = UnlockState.new()
	state.flags = flags
	state.cleared_dungeons = cleared_dungeons
	state.found_secrets = found_secrets
	state.gold_spent = gold_spent_total
	state.player_level = profile.level if profile != null else 0
	state.completed_quests = completed_quests
	state.counters = counters
	state.zones_completed = ZoneCompletion.count(flags)
	state.postgame = profile != null and profile.postgame_unlocked
	state.first_zone = PathDirection.zone_of(profile.primary_affinity) if profile != null else ""  # Dec 5 night (Part D3)
	if profile != null:
		for card: CardData in profile.owned_cards:
			state.owned_cards[card.id] = int(state.owned_cards.get(card.id, 0)) + 1
	state.earned_cards = earned_cards_map()
	return state


## Fix pass Nov 4 (B), Part 4.2: the first visit to Auntie Alembic's while "A Pinch of Everything" is active completes its first step and pays
## Alchemy.MIN_ESSENCE_PER_PATH essence of every Path (one brew's worth of any two). True when it paid (once ever).
func visit_alchemist() -> bool:
	if profile == null or flag(StringName(QuestDefinitions.FLAG_ALEMBIC_VISITED)) or not quest_log.active.has(QuestDefinitions.ALEMBIC):
		return false
	for path: Affinity.Type in Affinity.colored_types():
		profile.add_essence(path, Alchemy.MIN_ESSENCE_PER_PATH)
	set_flag(StringName(QuestDefinitions.FLAG_ALEMBIC_VISITED))
	refresh_quests()
	save_game()
	return true


## The Alchemist (Part F): trades essence of two Paths (what the brew needs) plus gold for a random dual-Path card of those Paths
## (`Alchemy.craft`). On success the gold is paid and the card joins the collection (an extra copy converts like any
## other). The result says why a trade could not be made.
func craft_dual_card(first: Affinity.Type, second: Affinity.Type) -> Alchemy.Result:
	if profile == null:
		return Alchemy.Result.new()
	var result: Alchemy.Result = Alchemy.craft(content, profile, gold, first, second, rng)
	if result.ok:
		spend_gold(result.gold_spent)
		add_cards([result.card] as Array[CardData])
		bump_counter("cards_crafted")
		save_game()
	return result


## Postgame: the three-Path brew (`Alchemy.craft_tri`), paid and saved like `craft_dual_card`.
func craft_tri_card(paths: Array[Affinity.Type]) -> Alchemy.Result:
	if profile == null:
		return Alchemy.Result.new()
	var result: Alchemy.Result = Alchemy.craft_tri(content, profile, gold, paths, rng)
	if result.ok:
		spend_gold(result.gold_spent)
		add_cards([result.card] as Array[CardData])
		bump_counter("cards_crafted")
		save_game()
	return result

## How many copies of a card the player may OWN (Nov 18 evening, the owner's rule: 3 of every card at all times; basic infrastructure
## unlimited). Packs, rewards and shops give real copies up to it; a 4th copy converts. The DECK limit is `deck_cap`.
func copy_cap(card: CardData) -> int:
	return CopyCaps.own_cap(card)


## How many copies of a card may go in a deck at the player's level (`CopyCaps.for_card`: fewer for rarer cards until level-ups raise it).
func deck_cap(card: CardData) -> int:
	return CopyCaps.for_card(card, profile.level if profile != null else 1)


## True when one more copy of `card` would go over its copy cap (it would convert instead of joining the collection).
func at_copy_cap(card: CardData) -> bool:
	return card != null and not card.is_unlimited() and owned_count(card.id) >= copy_cap(card)


## Adds cards to the collection. A player may own at most the card's copy cap (`copy_cap`, 3 at most):
## an extra copy is NOT kept but converts into Path essence of its Path (more for higher rarity), or into gold
## for a neutral card (`Essence`); each conversion fires `EventBus.essence_converted` (the toast layer shows
## it). Infrastructure is unlimited. Returns the conversion messages (empty when nothing converted).
func add_cards(cards: Array[CardData]) -> Array[String]:
	var notices: Array[String] = []
	if profile == null:
		return notices
	for card: CardData in cards:
		if MultiPathLock.is_multi(card) and not flag(MultiPathLock.FLAG_UNLOCKED) and not profile.postgame_unlocked:
			locked_multi_path_grants.append(card.id)  # Fable Nov 21 (Part 3): it is kept (never taken away), and counted for the tests
		if CardAvailability.is_reward_locked(card):
			earned_cards[card.id] = true  # Cards Oct 27: earned from its source - the shelves and packs may offer it from now on
		if card.is_unlimited() or profile.owned_copies(card.id) < copy_cap(card):
			profile.owned_cards.append(card)
			if profile.intro_dungeon_cleared and not card.is_unlimited():
				new_cards[card.id] = true  # Cards Oct 27, Part 3: the Deck Station's "New" badge until the station is next closed
			continue
		var conversion: Dictionary = Essence.conversion(card)
		var essence_by_path: Dictionary = conversion["essence"] as Dictionary
		var full_paths: Array[String] = []
		for path: Variant in essence_by_path.keys():
			var before: int = profile.essence_of(int(path) as Affinity.Type)
			profile.add_essence(int(path) as Affinity.Type, int(essence_by_path[path]))
			if profile.essence_of(int(path) as Affinity.Type) - before < int(essence_by_path[path]):
				full_paths.append(Affinity.display_name(int(path) as Affinity.Type))
		var gold_amount: int = int(conversion["gold"])
		if gold_amount > 0:
			add_gold(gold_amount)
		var text: String = Essence.message(card, conversion)
		# Overnight Nov 19 (Part 3.5): a full jar (35 since Dec 10) keeps nothing more - the note says so.
		if not full_paths.is_empty():
			text = Essence.full_message(card, full_paths)
		notices.append(text)
		EventBus.essence_converted.emit(text, essence_by_path, gold_amount)
	EventBus.collection_changed.emit()
	refresh_quests()
	return notices


# ---- Card packs -----------------------------------------------------------------------------


func pack_count(pack_id: String) -> int:
	return profile.pack_count(pack_id) if profile != null else 0


## Puts unopened packs into the inventory. False for an unknown pack id.
func add_pack(pack_id: String, amount: int = 1) -> bool:
	if profile == null or PackCatalog.find(pack_id) == null or amount <= 0:
		return false
	profile.add_pack(pack_id, amount)
	EventBus.packs_changed.emit()
	return true


## Buys one pack from a vendor: pays the price (with the vendor discount) and adds it to the inventory.
func buy_pack(pack: PackData) -> bool:
	if profile == null or pack == null:
		return false
	if not spend_gold(PackShop.price_for(pack, profile)):
		return false
	add_pack(pack.id)
	bump_counter("packs_bought")
	save_game()
	return true


## Opens one pack from the inventory (a seeded `rng` can be passed for tests): rolls its cards, adds them to the collection (an
## extra copy beyond its copy cap converts into essence/gold, exactly like any other card) and returns what came out. Null if there is no
## such pack in the inventory.
func open_pack(pack_id: String, pack_rng: RandomNumberGenerator = null) -> PackOpening:
	var pack: PackData = PackCatalog.find(pack_id)
	if profile == null or pack == null or not profile.take_pack(pack_id):
		return null
	var opening: PackOpening = PackOpening.new()
	opening.pack = pack
	for card: CardData in PackRoller.roll(pack, content, pack_rng if pack_rng != null else rng, earned_cards_map()):
		var entry: PackOpening.Entry = PackOpening.Entry.new()
		entry.card = card
		entry.is_new = owned_count(card.id) == 0 and not card.is_unlimited()
		if at_copy_cap(card):
			var conversion: Dictionary = Essence.conversion(card)
			entry.converted = true
			entry.essence = (conversion["essence"] as Dictionary).duplicate()
			entry.gold = int(conversion["gold"])
			entry.notice = Essence.message(card, conversion)
		add_cards([card] as Array[CardData])
		opening.entries.append(entry)
	bump_counter("packs_opened")
	if not flag(StringName(QuestDefinitions.FIRST_PACK_FLAG)):
		set_flag(StringName(QuestDefinitions.FIRST_PACK_FLAG))  # Fixes Oct 25, Part 6: Make It Yours' first step
		refresh_quests()
	EventBus.packs_changed.emit()
	save_game()
	return opening


## "Beefcake Pack" / "2x Gilded Necrocrat Pack" for reward text.
func pack_label(pack_id: String, amount: int = 1) -> String:
	var pack: PackData = PackCatalog.find(pack_id)
	var title: String = pack.display_name if pack != null else pack_id
	return title if amount == 1 else "%dx %s" % [amount, title]


## New brief, Part D: grants one consumable item (chests, and the item vendor in Part F). Owning
## an item id at all means one inventory entry with a shared uses-remaining count (see
## PlayerProfile.item_uses_remaining, keyed by id) - granting an already-owned item tops up its
## uses instead of appending a second, indistinguishable entry.
## Nov 3-4, Part B1: items are single-use - each grant (a purchase, a chest, a quest) adds `charges` charges (one by default).
func add_item(item: ItemData, charges: int = 1) -> void:
	if profile == null or item == null or charges <= 0:
		return
	if profile.owns_item(item):
		profile.item_uses_remaining[item.id] = profile.item_uses_left(item) + charges
	else:
		profile.owned_items.append(item)
		profile.item_uses_remaining[item.id] = charges
	EventBus.collection_changed.emit()


## New brief, Part F: uses an equipped item mid-duel (the battle screen's item bar). Applies the
## effect against the live duel (GameState.use_item), then spends the charge in the profile -
## kept as two steps, not one, so a rejected use (wrong phase, no legal target) never spends a
## charge.
func use_equipped_item(game: GameState, player_index: int, item: ItemData, target: int = 0) -> bool:
	if profile == null or not profile.is_item_equipped(item):
		return false
	var before: int = game.item_uses_this_battle(player_index, item)
	if not game.use_item(player_index, item, target):
		return false
	# Nov 26 day (Part B): with the Extra Pocket (two uses of each item per fight) the first use of an item in a fight spends a copy and
	# the second is the Pocket's, free - so it works whether the player owns one copy or several. A last copy stays in its slot until
	# its second use or the end of the fight.
	var per_fight: int = game.players[player_index].item_uses_per_battle
	if before == 0:
		profile.spend_item_charge(item, per_fight > 1)
	if before + 1 >= per_fight:
		profile.release_held_items(item)
	save_game()
	return true


## Nov 26 day (Part B): a fight is over - items kept in their slots for a second use go now (their last copy was spent).
func end_item_battle() -> void:
	if profile != null:
		profile.release_held_items()
	if _draft_real_profile != null:
		_draft_real_profile.release_held_items()


## New brief, Part F: buys one unit of `item` from a vendor (spends gold, grants the item via
## add_item's top-up-or-add logic above).
func buy_item(item: ItemData, price: int) -> bool:
	if item == null or not spend_gold(price):
		return false
	add_item(item)
	save_game()
	return true


## Dec 4 (Part D4): buys `count` of the same item at `price` each in one go. All or nothing: with too little gold for all of them
## nothing is bought. Returns how many were bought (0 or `count`).
func buy_items(item: ItemData, price: int, count: int) -> int:
	if item == null or count <= 0 or price < 0 or gold < price * count:
		return 0
	if not spend_gold(price * count):
		return 0
	for _copy: int in range(count):
		add_item(item)
	save_game()
	return count


## Dec 4 (Part D4): buys `count` of the same pack in one go, all or nothing. Returns how many were bought.
func buy_packs(pack: PackData, count: int) -> int:
	if profile == null or pack == null or count <= 0:
		return 0
	var price: int = PackShop.price_for(pack, profile)
	if gold < price * count or not spend_gold(price * count):
		return 0
	for _copy: int in range(count):
		add_pack(pack.id)
		bump_counter("packs_bought")
	save_game()
	return count


# ---- Progression (Part E) ----------------------------------------------------------------


## Awards XP and applies every level gained (in order), including each level's reward. Returns
## the LevelData for every level gained (empty if the player did not level up).
func add_xp(amount: int) -> Array[LevelData]:
	if profile == null or amount <= 0:
		return []
	# Oct 16: the Participation Trophy (XP_BONUS_PERCENT) adds to every XP gain.
	var bonus: int = ExpansionGear.equipped_total(profile, Modifier.Kind.XP_BONUS_PERCENT)
	if bonus > 0:
		amount += maxi(1, amount * bonus / 100)
	var old_level: int = profile.level
	profile.xp += amount
	var new_level: int = ProgressionTable.level_for_xp(profile.xp)
	var gained: Array[LevelData] = []
	for level: int in range(old_level + 1, new_level + 1):
		var row: LevelData = ProgressionTable.row(level)
		profile.apply_level(row)
		_apply_level_rewards(row)
		gained.append(row)
	if not gained.is_empty():
		EventBus.collection_changed.emit()
		save_game()
	return gained


## New brief (third), Part E: the town's Dev Shrine - each interaction grants exactly one level
## (up to MAX_LEVEL), running the real level-up flow (LevelUpScreen, rewards, equipment choices)
## exactly like a real battle's XP would - by handing `add_xp` exactly the XP needed to cross one
## more level threshold, no more, no less. Returns the granted LevelData in an array (empty if
## already at max level, matching `add_xp`'s own "empty means nothing happened" convention) - see
## DevTools.shrine_enabled() for whether the shrine exists at all.
func grant_dev_level() -> Array[LevelData]:
	if profile == null or profile.level >= ProgressionTable.MAX_LEVEL:
		return []
	var needed: int = ProgressionTable.xp_to_reach(profile.level + 1) - profile.xp
	return add_xp(maxi(needed, 1))


## Overnight Nov 19 (Part 2.8): a vendor has something new (its map and minimap icon carries a gold NEW tag until its screen is opened).
## Town spot ids ("equipment_vendor", "item_vendor", "vendor", "pack_vendor", "alchemist", "arena") or "zone_<zone id>" for a zone's shop.
func mark_vendor_new(spot_id: String) -> void:
	flags["vendor_new_" + spot_id] = true


func clear_vendor_new(spot_id: String) -> void:
	flags.erase("vendor_new_" + spot_id)


func vendor_is_new(spot_id: String) -> bool:
	return bool(flags.get("vendor_new_" + spot_id, false))


func _apply_level_rewards(row: LevelData) -> void:
	if row.reward_equipment_vendor_unlock:
		mark_vendor_new("equipment_vendor")
	if row.reward_item_vendor_advanced_unlock:
		mark_vendor_new("item_vendor")
	if not row.reward_vendor_unlock.is_empty():
		mark_vendor_new("vendor")
	# Overnight Oct 17, Part 6: the reward track's gold, packs and cosmetics for this level.
	if level_track_grants:
		for grant: Dictionary in row.grants:
			_pay_track_grant(grant)
	if row.reward_vendor_discount_percent > 0:
		profile.vendor_discount_percent += row.reward_vendor_discount_percent
	# row.reward_equipment_vendor_unlock / reward_item_vendor_advanced_unlock need no action here:
	# EquipmentVendorScreen/ItemVendorScreen already gate their advanced stock on
	# Condition.player_level(...) read live against the profile, which apply_level() (above, in
	# add_xp) already updated before this runs. These two fields exist purely so the level-up
	# popup can announce the unlock (LevelUpScreen._bonuses_for).


## Pays one reward-track grant (Part 6): gold, a pack ("path"/"gilded" = the player's own Path) or a cosmetic (owned, not equipped).
func _pay_track_grant(grant: Dictionary) -> void:
	match str(grant.get("kind", "")):
		"gold":
			add_gold(int(grant.get("amount", 0)))
		"pack":
			add_pack(ProgressionTable.pack_id(grant, profile.primary_affinity), int(grant.get("count", 1)))
		"cosmetic":
			cosmetics.grant(str(grant.get("id", "")))


## New brief, Part C: buys one piece of equipment from the equipment vendor. Unlike items,
## equipment isn't consumable - buying a piece already owned is refused rather than doing
## anything (there is nothing sensible to "top up").
func buy_equipment(piece: EquipmentData, price: int) -> bool:
	if profile == null or piece == null or profile.owned_equipment.has(piece):
		return false
	if not spend_gold(price):
		return false
	profile.owned_equipment.append(piece)
	EventBus.collection_changed.emit()
	save_game()
	return true


## New brief, Part E: grants one piece of equipment for free (a hidden chest). Same "already
## owned means no-op" rule as buy_equipment, just without the gold cost, and no save_game() of
## its own - matching add_cards/add_item, callers that grant several rewards at once save once.
func grant_equipment(piece: EquipmentData) -> bool:
	if profile == null or piece == null or profile.owned_equipment.has(piece):
		return false
	profile.owned_equipment.append(piece)
	EventBus.collection_changed.emit()
	return true


# ---- The armory (Overnight Oct 17, Part 5) ------------------------------------------------------------------------


## Where the hero stands with the armory: 0 closed (Elder Maren has not sent them yet: Beetsworth sends them away), 1 the quest wants a
## first report, 2 waiting for the one won fight, 3 ready to collect the gear, 4 done (the shop and all equipment slots are open).
## Oct 20, Part 4: the quest comes from Maren after the store room (`QuestDefinitions.GHOSTS`), never from a level.
func armory_stage() -> int:
	if profile == null:
		return 0
	if flag(&"armory_unlocked") or quest_log.is_completed(QuestDefinitions.ARMORY):
		return 4
	if not quest_log.is_active(QuestDefinitions.ARMORY):
		return 0
	if not flag(&"armory_reported"):
		return 1
	var quest: QuestData = QuestCatalog.find(QuestDefinitions.ARMORY)
	return 3 if quest != null and quest_log.objective_met(quest, 1, unlock_state()) else 2


## True once the armory quest is done: equipment slots, gear shops and the equipment screen are open.
func gear_unlocked() -> bool:
	return armory_stage() == 4


## Talking to Beetsworth moves the armory quest on: the first report, then collecting the gear. Returns the new stage.
## Nov 3-4, Part B6: collecting opens every equipment slot and hands over the Starter Blade (not worn yet); the quest's last step is to equip it.
func armory_talk() -> int:
	var stage: int = armory_stage()
	if stage == 1:
		set_flag(&"armory_reported")
	elif stage == 3:
		set_flag(&"armory_collected")
		_open_the_armory(false)
	refresh_quests()
	return stage


# ---- Tutorials: Tilly's item, Bertram's gear (Overnight Nov 3-4, Parts B5 + B6) ---------------------------------------------------

const FLAG_TILLY_GIFT: StringName = &"tilly_item_given"
const FLAG_TILLY_EQUIPPED: StringName = &"tilly_item_equipped"
const FLAG_ARMORY_EQUIPPED: StringName = &"armory_gear_equipped"
## The free item Tilly hands over on the first visit (the Field Bandage of the old sheets is Power Wraps since Nov 2).
const TILLY_GIFT_ITEM: String = "power_wraps"


## True while Tilly's gift step is open: the item is given, not yet equipped, and Meet the Merchants is still running.
func item_tutorial_open() -> bool:
	return profile != null and flag(FLAG_TILLY_GIFT) and not flag(FLAG_TILLY_EQUIPPED) and quest_log.is_active(QuestDefinitions.MERCHANTS)


## True while Bertram's equip step is open (the gear is collected, nothing equipped since).
func equipment_tutorial_open() -> bool:
	return profile != null and flag(&"armory_collected") and not flag(FLAG_ARMORY_EQUIPPED) and quest_log.is_active(QuestDefinitions.ARMORY)


## Tilly's gift: one Power Wraps charge, once. True when it was given now.
func give_tilly_gift() -> bool:
	if profile == null or flag(FLAG_TILLY_GIFT):
		return false
	var item: ItemData = content.item(TILLY_GIFT_ITEM)
	if item == null:
		return false
	add_item(item, 1)
	set_flag(FLAG_TILLY_GIFT)
	return true


## What the tutorial highlights should point at: "items" (Tilly's step), "equipment" (Bertram's), "" for none.
func tutorial_target() -> String:
	if item_tutorial_open():
		return "items"
	if equipment_tutorial_open():
		return "equipment"
	return ""


## The character page equipped an item into a slot (any item counts for Tilly's step).
func note_item_equipped(_item: ItemData) -> void:
	if item_tutorial_open():
		set_flag(FLAG_TILLY_EQUIPPED)
		save_game()


## A piece of equipment went on (any piece counts for Bertram's step).
func note_equipment_equipped(_piece: EquipmentData) -> void:
	if equipment_tutorial_open():
		set_flag(FLAG_ARMORY_EQUIPPED)
		save_game()


# ---- Hidden battle triggers (Part B7) -------------------------------------------------------------------------------------------

## A scripted trigger ("key|id") fired in one of the player's duels. True the first time in this save.
func note_trigger_seen(ref: String) -> bool:
	if ref.is_empty() or seen_triggers.has(ref):
		return false
	seen_triggers[ref] = true
	return true


# ---- Dungeon fog (Part B8) -----------------------------------------------------------------------------------------------------

func _fog(key: String) -> Dictionary:
	if not dungeon_fog.has(key):
		dungeon_fog[key] = {"entered": false, "seen": [], "all": false}
	return dungeon_fog[key] as Dictionary


func dungeon_entered(key: String) -> bool:
	return dungeon_fog.has(key) and bool((dungeon_fog[key] as Dictionary).get("entered", false))


func note_dungeon_entered(key: String) -> void:
	if key.is_empty():
		return
	_fog(key)["entered"] = true
	SpoilerFree.sync_dungeons(dungeon_fog)


## True once the player has stepped on node `node_id` of dungeon `key` in this save (its real icon shows on every later run).
func node_revealed(key: String, node_id: int) -> bool:
	if not dungeon_fog.has(key):
		return false
	var fog: Dictionary = dungeon_fog[key] as Dictionary
	return bool(fog.get("all", false)) or (fog.get("seen", []) as Array).has(node_id)


func note_node_seen(key: String, node_id: int) -> void:
	if key.is_empty():
		return
	var seen: Array = _fog(key)["seen"] as Array
	if not seen.has(node_id):
		seen.append(node_id)


## A save from before the fog: a dungeon it cleared counts as entered with every node known (the save keeps no per-node record); the rest
## start hidden. An unfinished run's cleared nodes are known too.
func _migrate_dungeon_fog() -> void:
	for plan: DungeonCatalog.Blueprint in DungeonCatalog.all():
		if cleared_dungeons.has(plan.dungeon_name):
			dungeon_fog[plan.id] = {"entered": true, "seen": [], "all": true}
	if dungeon_map != null and not dungeon_key.is_empty():
		_fog(dungeon_key)["entered"] = true
		for node: DungeonMap.MapNode in dungeon_map.nodes:
			if dungeon_map.is_cleared(node.id):
				note_node_seen(dungeon_key, node.id)


## Every equipment slot opens and the Starter Blade is handed over. Nov 3-4, Part B6: at "Collect your gear" it is NOT worn yet - the
## quest's last step teaches equipping it (`wear_blade` true only for old paths that skipped that step).
func _open_the_armory(wear_blade: bool = true) -> void:
	if profile == null:
		return
	flags["armory_unlocked"] = true
	for slot: Variant in EquipmentData.Slot.values():
		profile.unlock_equipment_slot(slot as EquipmentData.Slot)
	pending_equipment_choices = 0
	var blade: EquipmentData = content.equipment_piece(EquipmentRarity.STARTER_BLADE)
	if blade == null:
		return
	if not profile.owned_equipment.has(blade):
		grant_equipment(blade)
	if wear_blade and profile.equipped_in(EquipmentData.Slot.WEAPON) == null and not flag(FLAG_ARMORY_EQUIPPED):
		if quest_log.is_completed(QuestDefinitions.ARMORY) and not flag(&"armory_collected"):
			profile.equip(blade)


# ---- The Bestiary and the Collection Book (Overnight Oct 17, Part 10) -------------------------------------------------

## Collection milestones (percent of all cards found): paid once each (flag "collection_<percent>").
const COLLECTION_MILESTONES: Array[Dictionary] = [
	{"percent": 25, "pack": "general_2"},  # Nov 29 (the owner): Path-neutral (they were the player's own Path Pack and Gilded Pack)
	{"percent": 50, "gold": 200},
	{"percent": 75, "pack": "gilded_general"},
	{"percent": 100, "pack": "prismatic"},
]


## The newest Bestiary entry met (for tests and the note).
var last_new_bestiary: String = ""


## The hero met an enemy (a battle started, or a roamer that never fights touched them). Unknown names are ignored.
func bestiary_meet(enemy_name: String) -> void:
	if Bestiary.find(enemy_name) == null:
		return
	var was_known: bool = Bestiary.is_known(counters, enemy_name)
	bump_counter(Bestiary.MET_PREFIX + Bestiary.canonical(enemy_name))
	# Overnight Nov 19 (Part 1.5): a first meeting (a fight, or a roamer that hurts on touch) says so.
	if not was_known:
		last_new_bestiary = Bestiary.canonical(enemy_name)
		EventBus.toast_requested.emit("New Bestiary entry: %s" % Bestiary.canonical(enemy_name))
	pay_completion_milestones()


func bestiary_defeat(enemy_name: String) -> void:
	if Bestiary.find(enemy_name) == null:
		return
	bump_counter(Bestiary.WON_PREFIX + Bestiary.canonical(enemy_name))


## Percent of all (non-token) cards found (owned or seen). Cards Oct 27: ENEMY-ONLY cards (the bosses' own) sit outside the 100%.
func collection_percent() -> int:
	var total: int = 0
	var found: int = 0
	for card: CardData in content.cards.values():
		if card.is_token or CardAvailability.is_enemy_only(card):
			continue
		total += 1
		if has_seen(card.id):
			found += 1
	return 0 if total == 0 else int(floor(100.0 * float(found) / float(total)))


## Pays the Bestiary's and the Collection Book's discovery milestones that were reached (each once), with a toast.
func pay_completion_milestones() -> void:
	if profile == null:
		return
	for milestone: Dictionary in Bestiary.due_milestones(counters, flags):
		_pay_milestone_reward("bestiary_%d" % int(milestone["percent"]), milestone, "Bestiary %d%% complete" % int(milestone["percent"]))
	var found: int = collection_percent()
	for milestone: Dictionary in COLLECTION_MILESTONES:
		var flag_name: String = "collection_%d" % int(milestone["percent"])
		if found >= int(milestone["percent"]) and not flag(StringName(flag_name)):
			_pay_milestone_reward(flag_name, milestone, "Collection %d%% found" % int(milestone["percent"]))


func _pay_milestone_reward(flag_name: String, milestone: Dictionary, title: String) -> void:
	flags[flag_name] = true
	var reward: String = ""
	if milestone.has("gold"):
		add_gold(int(milestone["gold"]))
		reward = "+%d gold" % int(milestone["gold"])
	elif milestone.has("pack"):
		var pack_id: String = ProgressionTable.pack_id({"pack": str(milestone["pack"])}, profile.primary_affinity)
		if add_pack(pack_id):
			reward = pack_label(pack_id)
	EventBus.quest_notice.emit("%s: %s" % [title, reward], false)


## A fight was won anywhere (a Crosspath outskirts enemy, a zone roamer, a gatekeeper, a dungeon battle, the arena, a town boss): the armory
## quest counts it. Zone and dungeon wins call this from their own completion paths; the rest from `complete_battle`.
func note_duel_won() -> void:
	bump_counter("duels_won")


## Save migration (Part 5): a save from before the armory quest that already had equipment slots (the old level-5 slot choice)
## gets every slot and the quest marked done, so nobody loses gear they could wear.
func _migrate_armory() -> String:
	if profile == null:
		return ""
	if not flag(&"armory_unlocked") and not profile.equipment_slots.is_empty():
		flags["armory_unlocked"] = true
		if not quest_log.is_completed(QuestDefinitions.ARMORY):
			quest_log.active.erase(QuestDefinitions.ARMORY)
			quest_log.completed.append(QuestDefinitions.ARMORY)
		for slot: Variant in EquipmentData.Slot.values():
			profile.unlock_equipment_slot(slot as EquipmentData.Slot)
	pending_equipment_choices = 0
	return ""


## Why `piece` cannot be worn right now ("" = it can): the armory is still closed. Any rarity may be worn (Nov 4: the level caps are gone).
func why_not_equip(piece: EquipmentData) -> String:
	if profile == null or piece == null:
		return "Nothing to equip."
	if not gear_unlocked():
		return "Equipment slots open with Bertram Beetsworth's armory quest (Elder Maren will send you)."
	return ""


## Equips an owned piece, unequipping whatever was in that slot. Saves on success.
func equip_item(item: EquipmentData) -> bool:
	if profile == null or not profile.equip(item):
		return false
	note_equipment_equipped(item)  # Nov 3-4, Part B6
	save_game()
	return true


# ---- Gear Loadouts (Dec 10, Part F) -----------------------------------------------------------------------------------------------

## Saves what is worn now into set `index` (overwriting it).
func save_gear_loadout(index: int) -> bool:
	if profile == null or not gear_unlocked() or not gear_loadouts.save_current(index, profile):
		return false
	save_game()
	return true


## Puts set `index` on: every saved piece still owned is worn, a slot saved empty is emptied, and a saved piece that is gone
## is left out (`Outcome.missing` names it; that slot keeps what it wears).
func equip_gear_loadout(index: int) -> GearLoadouts.Outcome:
	if profile == null or not gear_unlocked():
		return GearLoadouts.Outcome.new()
	var outcome: GearLoadouts.Outcome = gear_loadouts.apply(index, profile, func(id: String) -> EquipmentData: return content.equipment_piece(id))
	if outcome.ok:
		for piece: EquipmentData in outcome.equipped:
			note_equipment_equipped(piece)
		save_game()
	return outcome


func rename_gear_loadout(index: int, new_name: String) -> bool:
	if not gear_loadouts.rename(index, new_name):
		return false
	save_game()
	return true


func clear_gear_loadout(index: int) -> bool:
	if not gear_loadouts.clear(index):
		return false
	save_game()
	return true


func unequip_slot(slot: EquipmentData.Slot) -> void:
	if profile == null or profile.unequip(slot) == null:
		return
	save_game()


## Part E: resolves one of the level-5/10/15/20/25 equipment-slot choices.
func choose_equipment_slot(slot: EquipmentData.Slot) -> bool:
	if profile == null or pending_equipment_choices <= 0 or not profile.unlock_equipment_slot(slot):
		return false
	pending_equipment_choices -= 1
	save_game()
	return true


## The Capital's Famine debuff: while the Gourmand zone is not free, healing consumables (the kingdom's food and provisions) do
## nothing in the Capital and its castle. Used by `use_item` and the character screen.
func healing_blocked_for(item: ItemData) -> bool:
	if item == null or item.effect == null or item.effect.op != CardEnums.EffectOp.GAIN_HP:
		return false
	if zone_run == null or zone_run.zone_id != CapitalZone.ID:
		return false
	return CapitalDebuffs.food_healing_blocked(flags)


## Uses one charge of an owned item against the current dungeon run (if any).
func use_item(item: ItemData) -> bool:
	if healing_blocked_for(item):
		return false
	if profile == null or not profile.use_item(item, hp_run()):
		return false
	save_game()
	return true


func deck_issues() -> Array[DeckValidator.Issue]:
	return DeckValidator.validate(deck, profile, null, true)


func deck_is_valid() -> bool:
	return profile != null and deck_issues().is_empty()


## True when at least one saved deck is legal (the player can then pick it before a dungeon or an arena fight).
func any_deck_valid() -> bool:
	if profile == null:
		return false
	for index: int in range(deck_box.size()):
		var candidate: Deck = deck_box.build(index, deck_lookup())
		if DeckValidator.validate(candidate, profile, null, true).is_empty():
			return true
	return deck_is_valid()


## Picks a legal starter-based deck automatically (used when the saved deck is missing/corrupt,
## e.g. an old save). CampaignStart.starter_deck is only 42 cards (Part C, meant to be topped up
## by tutorial rewards); pad it with a few more basic infrastructure of the same color so this fallback is
## always a legal 45+ card deck outside the dungeon, where there is no size waiver.
func rebuild_starter_deck() -> void:
	deck = CampaignStart.starter_deck(content, profile.primary_affinity)
	var infra: CardData = content.infrastructure[int(profile.primary_affinity)] as CardData
	while deck.size() < DeckValidator.MIN_DECK_SIZE:
		deck.cards.append(infra)
	deck.deck_name = DECK_NAME


# ---- Save / load ------------------------------------------------------------------------


func to_dict() -> Dictionary:
	_sync_active_deck()  # code that appended cards to `deck` in place is picked up here
	var owned: Array[String] = []
	for card: CardData in profile.owned_cards:
		owned.append(card.id)
	var deck_ids: Array[String] = []
	for card: CardData in deck.cards:
		deck_ids.append(card.id)
	var owned_equipment_ids: Array[String] = []
	for piece: EquipmentData in profile.owned_equipment:
		owned_equipment_ids.append(piece.id)
	var equipped_ids: Array[String] = []
	for piece: ModifierSource in profile.equipment:
		equipped_ids.append((piece as EquipmentData).id)
	var item_saves: Array[Dictionary] = []
	for owned_item: ItemData in profile.owned_items:
		item_saves.append({"id": owned_item.id, "uses_left": profile.item_uses_left(owned_item)})
	return {
		"gold": gold,
		"save_format": SAVE_FORMAT,
		"primary": int(profile.primary_affinity),
		"intro_cleared": profile.intro_dungeon_cleared,
		"postgame": profile.postgame_unlocked,
		"owned": owned,
		"deck": deck_ids,
		"decks": deck_box.to_array(),
		"gear_loadouts": gear_loadouts.to_array(),
		"active_deck": deck_box.active,
		"sleeves": {"known": sleeves_known.duplicate(), "last": last_sleeve},
		"flags": flags,
		"gold_spent_total": gold_spent_total,
		"cleared_dungeons": cleared_dungeons,
		"seen_cards": seen_cards.keys(),
		"earned_cards": earned_cards.keys(),
		"grandfathered_cards": grandfathered_cards.keys(),
		"new_cards": new_cards.keys(),
		"found_secrets": found_secrets,
		"talk_heard": talk_heard,
		"seen_triggers": seen_triggers.keys(),
		"dungeon_fog": dungeon_fog,
		"completed_quests": completed_quests,
		"quests": quest_log.to_dict(),
		"counters": counters,
		"draft": draft.to_dict() if draft != null else {},  # Draft mode, Phase 1: a draft in progress resumes after quitting
		"zone_log": zone_log,
		"map_fog": _fog_to_dict(),
		"level": profile.level,
		"xp": profile.xp,
		"equipment_slots": profile.equipment_slots,
		"owned_equipment": owned_equipment_ids,
		"equipped": equipped_ids,
		"owned_items": item_saves,
		"equipped_items": profile.equipped_item_ids,
		"spent_item_slots": profile.spent_item_slots.duplicate(),
		"pending_equipment_choices": pending_equipment_choices,
		"vendor_discount_percent": profile.vendor_discount_percent,
		"essence": _essence_to_dict(),
		"packs": profile.packs.duplicate(),
		"cosmetics": cosmetics.to_dict(),
		"feats": feats.state.to_dict(),
		"playtime": playtime_seconds,
		"meta": slot_meta(),
	}


func from_dict(data: Dictionary) -> bool:
	if int(data.get("save_format", 1)) != SAVE_FORMAT:
		return false
	if not data.has("primary"):
		return false
	# The element is chosen before the profile is even created now (Part C), so a saved profile
	# always has a real color; NEUTRAL would only appear from a very old save predating that.
	var color: Affinity.Type = int(data["primary"]) as Affinity.Type
	var loaded: PlayerProfile = PlayerProfile.new()
	loaded.primary_affinity = color
	for id: Variant in data.get("owned", []) as Array:
		var card: CardData = card_by_id(str(id))
		if card != null:
			loaded.owned_cards.append(card)
	loaded.intro_dungeon_cleared = bool(data.get("intro_cleared", false))
	loaded.postgame_unlocked = bool(data.get("postgame", false))
	loaded.level = int(data.get("level", 1))
	var level_row: LevelData = ProgressionTable.row(loaded.level)
	if level_row != null:
		loaded.apply_level(level_row)  # max HP, hand sizes, item and deck slots follow the level (a loaded game used to start from level-1 stats)
	loaded.xp = int(data.get("xp", 0))
	for slot: Variant in data.get("equipment_slots", []) as Array:
		loaded.equipment_slots.append(int(slot) as EquipmentData.Slot)
	for id: Variant in data.get("owned_equipment", []) as Array:
		var piece: EquipmentData = content.equipment_piece(str(id))
		if piece != null:
			loaded.owned_equipment.append(piece)
	for id: Variant in data.get("equipped", []) as Array:
		var piece: EquipmentData = content.equipment_piece(str(id))
		if piece != null:
			loaded.equipment.append(piece)
	for entry: Variant in data.get("owned_items", []) as Array:
		var entry_dict: Dictionary = entry as Dictionary
		var owned_item: ItemData = content.item(str(entry_dict.get("id", "")))
		if owned_item != null and int(entry_dict.get("uses_left", owned_item.uses)) > 0:  # Nov 26 day: a last copy saved mid-fight is spent
			loaded.owned_items.append(owned_item)
			loaded.item_uses_remaining[owned_item.id] = int(entry_dict.get("uses_left", owned_item.uses))
	for id: Variant in data.get("equipped_items", []) as Array:
		loaded.equipped_item_ids.append(ContentSet.current_item_id(str(id)))  # a renamed item (Field Bandage -> Power Wraps) keeps its slot
	for slot_key: Variant in (data.get("spent_item_slots", {}) as Dictionary).keys():
		loaded.spent_item_slots[str(slot_key)] = ContentSet.current_item_id(str((data["spent_item_slots"] as Dictionary)[slot_key]))
	loaded.normalize_item_slots()  # Nov 3-4, Part B2: four positional slots (2 + L6 + L12); every equipped item that fits stays
	loaded.vendor_discount_percent = int(data.get("vendor_discount_percent", 0))
	for pack_key: Variant in (data.get("packs", {}) as Dictionary).keys():
		loaded.packs[str(pack_key)] = int((data["packs"] as Dictionary)[pack_key])
	for path_key: Variant in (data.get("essence", {}) as Dictionary).keys():
		loaded.essence[int(str(path_key))] = int((data["essence"] as Dictionary)[path_key])
	profile = loaded
	_deck_sync_paused = true
	deck = Deck.new()
	deck.deck_name = DECK_NAME
	for id: Variant in data.get("deck", []) as Array:
		var card: CardData = card_by_id(str(id))
		if card != null:
			deck.cards.append(card)
	gear_loadouts = GearLoadouts.from_array(data.get("gear_loadouts", []) as Array)
	if data.has("decks"):
		deck_box = DeckBox.from_array(data["decks"] as Array, int(data.get("active_deck", 0)))
	else:
		deck_box = DeckBox.new()
		deck_box.create(DECK_NAME, DeckBox.ids_of(deck), ProgressionTable.EXPANDED_DECK_SLOTS)
	if deck_box.size() == 0:
		deck_box.create(DECK_NAME, DeckBox.ids_of(deck), ProgressionTable.EXPANDED_DECK_SLOTS)
	gold = int(data.get("gold", 0))
	var infra_notice: String = migrate_infrastructure_caps()
	migrate_essence_cap()
	var cap_notice: String = enforce_copy_caps()
	if not infra_notice.is_empty():
		cap_notice = infra_notice if cap_notice.is_empty() else infra_notice + " " + cap_notice
	_deck_sync_paused = false
	deck = deck_box.build(deck_box.active, deck_lookup())
	if not cap_notice.is_empty():
		_top_up_active_deck()
	flags = (data.get("flags", {}) as Dictionary).duplicate()
	StoryBeats.migrate(flags)  # Oct 21: saves past the castle gate get the capture (and her name) as having happened
	playtime_seconds = float(data.get("playtime", 0.0))
	_sync_freed_stories()
	sync_path_limit()
	sync_story_tokens()
	# Part A rename (Grave -> Necrocrat): old saves used the "grave" zone id.
	if flags.has("grave_zone_unlocked") and not flags.has("necrocrat_zone_unlocked"):
		flags["necrocrat_zone_unlocked"] = flags["grave_zone_unlocked"]
	run = null
	dungeon_map = null
	gold_spent_total = int(data.get("gold_spent_total", 0))
	cleared_dungeons.assign(data.get("cleared_dungeons", []) as Array)
	# Fable Nov 21 (Part 7.1): the Buffet's side dungeon was renamed; a save that cleared it under its old name keeps the clear
	if cleared_dungeons.has("Omakase"):
		cleared_dungeons.erase("Omakase")
		if not cleared_dungeons.has("The Raw Deal"):
			cleared_dungeons.append("The Raw Deal")
	seen_cards = {}
	for id: Variant in data.get("seen_cards", []) as Array:
		seen_cards[str(id)] = true
	earned_cards = {}
	for id: Variant in data.get("earned_cards", []) as Array:
		earned_cards[str(id)] = true
	grandfathered_cards = {}
	for id: Variant in data.get("grandfathered_cards", []) as Array:
		grandfathered_cards[str(id)] = true
	_grandfather_owned_cards()
	new_cards = {}
	for id: Variant in data.get("new_cards", []) as Array:
		new_cards[str(id)] = true
	found_secrets.assign(data.get("found_secrets", []) as Array)
	talk_heard = TalkMemory.from_save(data.get("talk_heard", {}))
	seen_triggers = {}
	for ref: Variant in data.get("seen_triggers", []) as Array:
		seen_triggers[str(ref)] = true
	EncounterScripts.seen = seen_triggers
	dungeon_fog = (data.get("dungeon_fog", {}) as Dictionary).duplicate(true)
	if not data.has("dungeon_fog"):
		_migrate_dungeon_fog()
	SpoilerFree.sync_dungeons(dungeon_fog)
	quest_log.from_dict(data.get("quests", {"completed": data.get("completed_quests", [])}) as Dictionary)
	quest_migration_pending = quest_log.version < QuestLog.VERSION
	counters = (data.get("counters", {}) as Dictionary).duplicate()
	draft = DraftState.from_dict(data.get("draft", {}) as Dictionary)  # absent in old saves: no draft
	# Dec 3 sleeves: a save from before sleeves has no record; every sleeve it already earned is simply there (no notice per sleeve)
	var saved_sleeves: Dictionary = data.get("sleeves", {}) as Dictionary
	sleeves_known = []
	for id: Variant in saved_sleeves.get("known", []) as Array:
		sleeves_known.append(str(id))
	last_sleeve = str(saved_sleeves.get("last", ""))
	sync_sleeves(false)
	dress_decks()  # Dec 4 (Part A1): a deck on "Your Path's back" gets the matching Path sleeve
	if draft != null and draft.sleeve == Sleeves.DEFAULT:
		draft.sleeve = shown_sleeve(last_sleeve)
	pending_draft_result = {}
	cosmetics = CosmeticState.new()
	if data.has("cosmetics"):
		cosmetics.from_dict(data["cosmetics"] as Dictionary)
		if cosmetics.legacy_refund > 0:
			# An old save from the 3D wardrobe: the default look again, and what was bought comes back as gold.
			gold += cosmetics.legacy_refund
			town_notice = "The wardrobe was redone in paint: your old purchases were refunded (%d gold)." % cosmetics.legacy_refund
			cosmetics.legacy_refund = 0
	if not cap_notice.is_empty():
		town_notice = cap_notice if town_notice.is_empty() else town_notice + " " + cap_notice
	var deck_notice: String = enforce_deck_minimum()  # Dec 10 (Part A)
	if not deck_notice.is_empty():
		town_notice = deck_notice if town_notice.is_empty() else town_notice + " " + deck_notice
	zone_log.assign(data.get("zone_log", []) as Array)
	map_fog = (data.get("map_fog", {}) as Dictionary).duplicate(true)
	_fog_live = {}
	zone_run = null
	pending_level_ups = []
	pending_popups = []
	pending_equipment_choices = int(data.get("pending_equipment_choices", 0))
	var armory_notice: String = _migrate_armory()
	claim_own_path(false)  # Fix pass Nov 7 (D3): older saves learn their own Path zone (its line is offered on town entry)
	_migrate_gatekeepers_given()
	# Part 9: a save from before the first-deck-edit quest that is clearly past the opening never gets it. Oct 20: older saves only - a new
	# hero is level 3 straight out of the cave, and Make It Yours is Maren's second errand now.
	if quest_migration_pending and quest_log.version < 3 and profile.level >= 3 and not quest_log.is_active(QuestDefinitions.FIRST_DECK_EDIT) and not quest_log.is_completed(QuestDefinitions.FIRST_DECK_EDIT):
		quest_log.completed.append(QuestDefinitions.FIRST_DECK_EDIT)
		flags["deck_edited"] = true
	if not armory_notice.is_empty():
		town_notice = armory_notice if town_notice.is_empty() else town_notice + " " + armory_notice
	if quest_migration_pending:
		QuestMigration.migrate(quest_log, QuestCatalog.all(), flags, unlock_state())
		quest_migration_pending = false
	if deck.size() == 0 and CampaignStart.is_valid_choice(color):
		rebuild_starter_deck()
	feats.load(data.get("feats", {}) as Dictionary)
	# Overnight Oct 31 - Nov 1: feats this slot earned while saving was off (bot and play-script runs) never reached the account record the
	# Feats page reads; credit them now (no reward: the slot had it). Then the state feats re-check from the flags (zones freed etc).
	for id: Variant in feats.state.unlocked.keys():
		FeatAccount.record(str(id), save_enabled)
	check_feats(false)  # retroactive: an old save earns the state feats it already satisfies (one quiet toast)
	return true


## Nov 18 day (Part 1.3, save migration): non-basic Infrastructure used to be unlimited ("Own 9999"): a deck could hold any number without
## owning one. Now it is capped and collected like any card. A save keeps, for each non-basic Infrastructure card, the copies it owns or the
## most any of its saved decks holds, whichever is more, up to the card's cap at the player's level (`enforce_copy_caps` then trims decks
## and converts owned copies past the cap as usual). The starting decks hold basic Infrastructure only, so they need nothing. Idempotent:
## after it ran, every deck holds no more than is owned. Returns a short town notice ("" when nothing changed).
## Overnight Nov 19 (Part 3.5): a Path holds at most Alchemy.ESSENCE_CAP_PER_PATH (35 since Dec 10; 18 before); an older save's jars above it are clamped.
## Returns how much essence was trimmed in all.
func migrate_essence_cap() -> int:
	if profile == null:
		return 0
	var trimmed: int = 0
	for path: Affinity.Type in Affinity.colored_types():
		var have: int = profile.essence_of(path)
		if have > Alchemy.ESSENCE_CAP_PER_PATH:
			trimmed += have - Alchemy.ESSENCE_CAP_PER_PATH
			profile.set_essence(path, Alchemy.ESSENCE_CAP_PER_PATH)
	return trimmed


func migrate_infrastructure_caps() -> String:
	if profile == null or deck_box == null:
		return ""
	var most_in_a_deck: Dictionary = {}
	for index: int in range(deck_box.size()):
		var counts: Dictionary = {}
		for id: String in deck_box.decks[index].card_ids:
			counts[id] = int(counts.get(id, 0)) + 1
		for id: Variant in counts.keys():
			most_in_a_deck[id] = maxi(int(most_in_a_deck.get(id, 0)), int(counts[id]))
	var granted: int = 0
	for id: Variant in most_in_a_deck.keys():
		var card: CardData = card_by_id(str(id))
		if card == null or not card.is_infrastructure() or card.is_unlimited():
			continue
		var keep: int = mini(int(most_in_a_deck[id]), CopyCaps.own_cap(card))
		while profile.owned_copies(card.id) < keep:
			profile.owned_cards.append(card)
			granted += 1
	if granted == 0:
		return ""
	return "Special Infrastructure is now collected like other cards: you keep the %d cop%s your decks use." % [granted, "y" if granted == 1 else "ies"]


## Overnight Oct 17, Part 1 (save migration): copies owned beyond a card's copy cap (`CopyCaps`, an old save could hold 4)
## convert into essence or gold like any extra copy, and every saved deck drops the copies beyond the cap. Returns a short
## notice for the town (empty when nothing changed). Runs on every load, so it is a no-op once a save is clean.
func enforce_copy_caps() -> String:
	if profile == null:
		return ""
	var extras: Array[CardData] = CopyCaps.excess(profile.owned_cards, profile.level)
	for card: CardData in extras:
		var index: int = -1
		for position: int in range(profile.owned_cards.size() - 1, -1, -1):
			if profile.owned_cards[position].id == card.id:
				index = position
				break
		if index >= 0:
			profile.owned_cards.remove_at(index)
		var conversion: Dictionary = Essence.conversion(card)
		var essence_by_path: Dictionary = conversion["essence"] as Dictionary
		for path: Variant in essence_by_path.keys():
			profile.add_essence(int(path) as Affinity.Type, int(essence_by_path[path]))
		gold += int(conversion["gold"])
	var trimmed_decks: int = 0
	for index: int in range(deck_box.size()):
		var ids: Array[String] = deck_box.decks[index].card_ids
		var kept: Array[String] = CopyCaps.trim_ids(ids, deck_lookup(), profile.level)
		if kept.size() != ids.size():
			deck_box.set_cards(index, kept)
			trimmed_decks += 1
	if extras.is_empty() and trimmed_decks == 0:
		return ""
	var text: String = "Copy caps arrived: rarer cards now allow fewer copies until you level up."
	if not extras.is_empty():
		text += " %d extra cop%s became essence." % [extras.size(), "y" if extras.size() == 1 else "ies"]
	if trimmed_decks > 0:
		text += " %d saved deck%s trimmed." % [trimmed_decks, "" if trimmed_decks == 1 else "s"]
	return text


## After the copy-cap migration trimmed the active deck: top it back up to the minimum with basic infrastructure of its
## Paths, so battles keep working (the player can rebuild it properly in the Deck Station).
func _top_up_active_deck() -> void:
	if profile == null or deck == null or deck.size() >= DeckValidator.MIN_DECK_SIZE:
		return
	var basics: Array[CardData] = []
	for infra: Variant in content.infrastructure.values():
		if infra is CardData:
			basics.append(infra as CardData)
	var editor: DeckEditor = DeckEditor.from(profile, deck, basics)
	if editor.autofill_infrastructure() > 0:
		deck.cards = editor.deck.cards
		deck_box.set_cards(deck_box.active, DeckBox.ids_of(deck))


func _essence_to_dict() -> Dictionary:
	var result: Dictionary = {}
	for path: Variant in profile.essence.keys():
		result[str(int(path))] = int(profile.essence[path])
	return result


func save_game() -> void:
	dress_decks()  # Dec 4 (Part A1): no deck is ever saved without a sleeve
	if not save_enabled or profile == null:
		return
	if _draft_real_profile != null:
		return  # Draft mode: during a draft fight `profile` is the draft's stand-in; never write that one to disk
	last_location = location_name()
	var now: int = Time.get_ticks_msec()
	if save_path != SaveSystem.PATH:
		if not SaveSystem.write(to_dict(), save_path):
			_autosave_failed(now)
		return
	# The autosave also keeps a small screenshot, refreshed at most every 20 seconds (grabbing the frame is not free).
	var thumbnail: Image = null
	if now - _last_autosave_thumb_msec > 20000:
		thumbnail = capture_thumbnail()
		if thumbnail != null:
			_last_autosave_thumb_msec = now
	# Dec 26 (Part F.2): an autosave shows no "Game saved" toast (it happens every few minutes; the small corner indicator is its sign).
	# One that fails says so, at most once a minute.
	if not SaveSlots.write(SaveSlots.AUTOSAVE, to_dict(), thumbnail):
		_autosave_failed(now)
		return
	EventBus.game_saved.emit()


## Loads the saved campaign. Returns false when there is none (a game that has not yet reached
## the starting area's cave mouth has no profile and is not saved).
func load_game() -> bool:
	var data: Dictionary = SaveSystem.read(save_path)
	if data.is_empty():
		return false
	_steps_seen = {}
	return from_dict(data)


# ---- Saved decks (brief 16, Group E) -----------------------------------------------------------------


func _sync_active_deck() -> void:
	if _deck_sync_paused or deck == null:
		return
	if deck_box.size() == 0:
		deck_box.create(deck.deck_name if not deck.deck_name.is_empty() else DECK_NAME, DeckBox.ids_of(deck), ProgressionTable.EXPANDED_DECK_SLOTS)
		deck_box.active = 0
		dress_decks()  # Dec 4 (Part A1): a new game's first deck starts in the sleeve of the Path the player chose
		return
	deck_box.set_cards(deck_box.active, DeckBox.ids_of(deck))
	dress_decks()  # the first deck may exist before the Path is chosen: it is dressed as soon as there is a hero


func deck_lookup() -> Callable:
	return func(id: String) -> CardData: return card_by_id(id)


## How many Deck Station slots are open (4, then 6, 8 and 10 at levels 7, 14 and 21 - `DeckSlots`).
func deck_capacity() -> int:
	if flag(DevActions.DEV_DECK_SLOTS):
		return DeckSlots.SLOT_COUNT  # the Dev Menu's "unlock all deck slots"
	return DeckSlots.unlocked_at(profile.level) if profile != null else DeckSlots.START_SLOTS


## True when slot `slot` can be used: it is open at the player's level, or it already holds a deck (an old save's deck in a
## slot that is locked now stays usable).
func slot_open(slot: int) -> bool:
	return slot < deck_capacity() or deck_box.index_in_slot(slot) >= 0


## Saves `edited` into Deck Station slot `slot` (overwriting what is there) with `cover` as its cover card; returns the
## saved deck's index (-1 for a locked slot). The battle deck follows when that slot holds it.
func save_deck_to_slot(slot: int, edited: Deck, deck_name: String, cover: String = "") -> int:
	if not slot_open(slot) or DeckValidator.too_small(edited.size()):
		return -1  # Dec 10 (Part A): a deck under 45 cards is never saved
	var index: int = deck_box.save_to_slot(slot, deck_name, DeckBox.ids_of(edited), cover)
	if index >= 0 and deck_box.decks[index].sleeve == Sleeves.DEFAULT:
		deck_box.decks[index].sleeve = new_deck_sleeve(deck_box.decks[index].card_ids)  # Dec 4 (Part A1): a new deck's first sleeve
	if index >= 0 and not flag(&"deck_edited"):
		set_flag(&"deck_edited")  # Part 9: the first deck edit (quest "Make It Yours")
		refresh_quests()
	if index == deck_box.active:
		_deck_sync_paused = true
		deck = deck_box.build(index, deck_lookup())
		_deck_sync_paused = false
	save_game()
	return index


## Makes saved deck `index` the active one (what battles and dungeons play).
func use_deck(index: int) -> bool:
	if deck_needs_cards(index) or not deck_box.set_active(index):
		return false  # Dec 10 (Part A): a deck under 45 cards cannot be the battle deck
	_deck_sync_paused = true
	deck = deck_box.build(index, deck_lookup())
	_deck_sync_paused = false
	save_game()
	return true


## Dec 10 (Part A): true when saved deck `index` holds fewer cards than a deck needs (45 with its Infrastructure). Such a deck
## is kept (an older save may hold one) and marked "Needs 45 cards"; it cannot be made the battle deck until it is fixed.
func deck_needs_cards(index: int) -> bool:
	return deck_box.is_valid_index(index) and DeckValidator.too_small(deck_box.build(index, deck_lookup()).size())


## Dec 10 (Part A), for a loaded save: when the battle deck is under 45 cards it stays in its slot, and the first saved deck
## that is legal (else the first with 45 cards, else a new copy of the starting deck) becomes the battle deck. Returns the
## line that tells the player ("" when nothing changed).
const STARTER_DECK_NAME: String = "Starter Deck"


func enforce_deck_minimum() -> String:
	if profile == null or not deck_needs_cards(deck_box.active):
		return ""
	var short_deck: DeckBox.SavedDeck = deck_box.decks[deck_box.active]
	var short_size: int = deck_box.build(deck_box.active, deck_lookup()).size()
	var pick: int = -1
	for index: int in range(deck_box.size()):
		if DeckValidator.validate(deck_box.build(index, deck_lookup()), profile, null, true).is_empty():
			pick = index
			break
	if pick < 0:
		for index: int in range(deck_box.size()):
			if not deck_needs_cards(index):
				pick = index
				break
	if pick < 0:
		var starter: Deck = CampaignStart.starter_deck(content, profile.primary_affinity)
		var infra: CardData = content.infrastructure[int(profile.primary_affinity)] as CardData
		while DeckValidator.too_small(starter.size()):
			starter.cards.append(infra)
		pick = deck_box.create(STARTER_DECK_NAME, DeckBox.ids_of(starter), DeckSlots.SLOT_COUNT)
		if pick < 0:
			pick = deck_box._add(STARTER_DECK_NAME, DeckBox.ids_of(starter), -1)  # all ten slots hold short decks: it lives outside the racks
		deck_box.decks[pick].sleeve = new_deck_sleeve(deck_box.decks[pick].card_ids)
	deck_box.set_active(pick)
	_deck_sync_paused = true
	deck = deck_box.build(pick, deck_lookup())
	_deck_sync_paused = false
	return "\"%s\" has %d cards and a deck needs %d, so \"%s\" is your battle deck for now. Finish \"%s\" at the Deck Station to use it again." % [short_deck.name, short_size, DeckValidator.MIN_DECK_SIZE, deck_box.decks[pick].name, short_deck.name]


## Stores the cards of `edited` in saved deck `index` (and refreshes the active deck when that is the one).
func store_deck(index: int, edited: Deck) -> bool:
	if not deck_box.set_cards(index, DeckBox.ids_of(edited)):
		return false
	if index == deck_box.active:
		_deck_sync_paused = true
		deck = deck_box.build(index, deck_lookup())
		_deck_sync_paused = false
	save_game()
	return true


func new_saved_deck(deck_name: String = DeckBox.DEFAULT_NAME, ids: Array[String] = [] as Array[String]) -> int:
	var index: int = deck_box.create(deck_name, ids, deck_capacity())
	if index >= 0:
		deck_box.decks[index].sleeve = new_deck_sleeve(ids)  # Dec 4 (Part A1): its main Path's sleeve, or the last one picked
		save_game()
	return index


func duplicate_saved_deck(index: int) -> int:
	var created: int = deck_box.duplicate_deck(index, deck_capacity())
	if created >= 0:
		save_game()
	return created


func delete_saved_deck(index: int) -> bool:
	var was_active: bool = index == deck_box.active
	if not deck_box.delete(index):
		return false
	if was_active:
		use_deck(deck_box.active)
	else:
		_sync_active_deck()
		save_game()
	return true


# ---- Dec 3 sleeves ------------------------------------------------------------------------------------------------------------


## Brings `sleeves_known` up to date with the flags and returns the sleeves that unlocked with this call. With `announce` each one
## gets its notice ("New card sleeve unlocked: ..."); a loading save takes them quietly.
func sync_sleeves(announce: bool = true) -> Array[String]:
	var fresh: Array[String] = Sleeves.newly_unlocked(flags, sleeves_known)
	for id: String in fresh:
		sleeves_known.append(id)
		if announce:
			_sleeve_notice_queue.append(id)
	flush_sleeve_notices()
	return fresh


## Dec 4 (Part A1): the sleeve of the Path the player chose at the start (Pathless for a hero on no Path). There is no "Your Path's
## back" any more: this is what a deck with no sleeve of its own shows, and what a new game's first deck starts in.
func hero_path_sleeve() -> String:
	return Sleeves.path_sleeve(profile.primary_affinity if profile != null else Affinity.Type.NEUTRAL)


## Dec 4 (the owner's rule: the starting Path decides only the starting deck): the main Path of the deck being played - the Path most
## of its cards are on - or no Path (NEUTRAL) when it has no clear one. What follows "your Path" after the start reads this, never
## `profile.primary_affinity`: the warning in a zone that works against your Path, the tint of the hero's outline behind walls, the
## colour the old well answers in.
func deck_main_path() -> Affinity.Type:
	if deck == null:
		return Affinity.Type.NEUTRAL
	var path: int = Sleeves.main_path(deck.cards)
	return Affinity.Type.NEUTRAL if path < 0 else path as Affinity.Type


## What a deck with sleeve `chosen` shows: `chosen` when it is set and unlocked, else the hero's Path sleeve.
func shown_sleeve(chosen: String) -> String:
	var worn: String = Sleeves.effective(chosen, flags)
	return worn if worn != Sleeves.DEFAULT else hero_path_sleeve()


## The sleeve a NEW deck made of `ids` starts in: its main Path's (the most cards), or the sleeve picked last when it has no clear
## main Path (an empty deck, two Paths level), or the hero's Path sleeve when no sleeve was ever picked.
func new_deck_sleeve(ids: Array[String]) -> String:
	var cards: Array[CardData] = []
	for id: String in ids:
		cards.append(card_by_id(id))
	var main: String = Sleeves.main_path_sleeve(cards)
	if not main.is_empty():
		return main
	return shown_sleeve(last_sleeve)


## Every saved deck with no sleeve gets the hero's Path sleeve: a new game's first deck, and the decks of a save from before Dec 4
## that wore "Your Path's back" (they look exactly as they did). Nothing happens before the hero has a profile.
func dress_decks() -> void:
	if profile == null or deck_box == null:
		return
	for saved: DeckBox.SavedDeck in deck_box.decks:
		if saved.sleeve == Sleeves.DEFAULT:
			saved.sleeve = hero_path_sleeve()


## Shows the waiting "New card sleeve unlocked" notices unless a battle is pending (a zone is freed by its boss fight: the notice
## comes when the fight is over, with the feats, never across the battle). `flush_feat_toasts` calls it too.
func flush_sleeve_notices() -> void:
	if _sleeve_notice_queue.is_empty() or pending_battle != null or toasts == null:
		return
	# Dec 4: one notice for the sleeves that unlocked together (a medallion sleeve and its Full Art; Primm's three)
	for words: String in Sleeves.unlock_notices(_sleeve_notice_queue):
		toasts.show_toast(words, UIStyle.GOLD, CardIcons.ui("card-pick"))
	_sleeve_notice_queue = []


func sleeve_unlocked(id: String) -> bool:
	return Sleeves.is_unlocked(id, flags)


## Puts sleeve `id` on saved deck `index` ("" = back to the Path's own back). A locked or unknown sleeve is refused.
func set_deck_sleeve(index: int, id: String) -> bool:
	if not deck_box.is_valid_index(index) or not Sleeves.is_unlocked(id, flags):
		return false
	deck_box.decks[index].sleeve = id
	last_sleeve = id
	save_game()
	return true


## Puts sleeve `id` on the draft deck. A locked or unknown sleeve is refused.
func set_draft_sleeve(id: String) -> bool:
	if draft == null or not Sleeves.is_unlocked(id, flags):
		return false
	draft.sleeve = id
	last_sleeve = id
	save_game()
	return true


## The sleeve the player's cards wear in the fight that is on (or would start now): the draft deck's during a draft fight or a draft
## dungeon, else the battle deck's. "" = no sleeve: the back of the hero's Path. A sleeve that is not unlocked is never worn.
func player_sleeve() -> String:
	var chosen: String = ""
	if draft != null and (_draft_real_profile != null or draft_dungeon_active):
		chosen = draft.sleeve
	elif deck_box != null and deck_box.active_deck() != null:
		chosen = deck_box.active_deck().sleeve
	return shown_sleeve(chosen)  # Dec 4: never "no sleeve" - the hero's Path sleeve stands in


## The UI art id of `player_sleeve` ("" = none: the caller shows the Path back).
func player_sleeve_art() -> String:
	return Sleeves.art_id(player_sleeve())


## Sets saved deck `index`'s cover card (Part 4); "" goes back to the default (its rarest card).
func set_deck_cover(index: int, card_id: String) -> bool:
	if not deck_box.is_valid_index(index):
		return false
	deck_box.decks[index].cover_id = card_id
	save_game()
	return true


func rename_saved_deck(index: int, new_name: String) -> bool:
	var done: bool = deck_box.rename(index, new_name)
	if done:
		if index == deck_box.active and deck != null:
			deck.deck_name = deck_box.decks[index].name
		save_game()
	return done


## Plain-language warnings about a saved deck: cards it uses that are no longer owned or no longer exist (the deck still loads; those cards are simply skipped).
func deck_warnings(index: int) -> Array[String]:
	var warnings: Array[String] = []
	if not deck_box.is_valid_index(index):
		return warnings
	for id: String in deck_box.unknown_ids(index, deck_lookup()):
		warnings.append("Unknown card %s was removed from this deck." % id)
	var missing: Dictionary = deck_box.missing_cards(index, profile, deck_lookup())
	for id: Variant in missing.keys():
		var card: CardData = card_by_id(str(id))
		warnings.append("You no longer own %d x %s." % [int(missing[id]), card.display_name if card != null else str(id)])
	return warnings



# ---- Save slots (brief 16, Group E) ---------------------------------------------------------------


## What the slot list shows about this moment: name (set by the caller), date, playtime, level, location, gold.
func slot_meta(save_name: String = "") -> Dictionary:
	return {
		"name": save_name,
		"saved_at": int(Time.get_unix_time_from_system()),
		"playtime": playtime_seconds,
		"level": profile.level if profile != null else 1,
		"location": last_location,
		"scene": scene_kind(),
		"gold": gold,
	}


## The place the hero is in, for the slot list ("Crosspath", "The Gainlands"...).
func location_name() -> String:
	var tree: SceneTree = get_tree()
	var scene: Node = tree.current_scene if tree != null else null
	if scene is ZoneScene and (scene as ZoneScene).def != null:
		return (scene as ZoneScene).def.display_name
	if scene is TownScene:
		return "Crosspath"
	if scene is StartingAreaScene:
		return "The Forest Clearing"
	return last_location


## "town", "start" or "zone:<zone id>": where loading that save puts the hero back.
func scene_kind() -> String:
	var tree: SceneTree = get_tree()
	var scene: Node = tree.current_scene if tree != null else null
	if scene is ZoneScene and (scene as ZoneScene).def != null:
		return "zone:%s" % (scene as ZoneScene).def.id
	if scene is StartingAreaScene or not flag(&"trial_cleared"):
		return "start"
	# Overnight Nov 8-9 (Part 1.3): a save taken on a dungeon map, a battle or a reward screen during a zone visit (the autosave after a
	# roamer fight or a dungeon node) resumes in that zone - it used to put the hero back in Crosspath. The dungeon run itself is never
	# saved, so a dungeon quit midway starts again from its entrance.
	if zone_run != null and ZoneDefs.has_def(zone_run.zone_id) and not town_side_active:
		return "zone:%s" % zone_run.zone_id
	return "town"


## Manual saves are allowed in the town, the zones and the starting area; never mid-battle, in a dungeon map, a reward screen or the ending.
func can_save_now() -> bool:
	if profile == null or in_dungeon() or pending_battle != null:
		return false
	var tree: SceneTree = get_tree()
	var scene: Node = tree.current_scene if tree != null else null
	if scene == null:
		return true
	return scene is TownScene or scene is ZoneScene or scene is StartingAreaScene or scene is ZonePlaceholderScene


## A screenshot of the game for the slot list (null in a headless run).
## Overnight Oct 20 (playtest stability): reading the frame back is a full GPU sync on the main thread. It is skipped in Safe Mode and
## while a scene change runs (the picture is the cover anyway), and logged as a step, so a driver that hangs in it shows in the game log.
func capture_thumbnail() -> Image:
	if DisplayServer.get_name() == "headless" or get_viewport() == null:
		return null
	if Settings.safe_mode or SceneManager.busy:
		return null
	var texture: ViewportTexture = get_viewport().get_texture()
	GameLog.step("gpu", "screenshot readback")
	var started: int = Time.get_ticks_usec()
	var image: Image = texture.get_image() if texture != null else null
	var spent: float = float(Time.get_ticks_usec() - started) / 1000.0
	if spent > 50.0:
		GameLog.info("gpu", "screenshot readback took %.0f ms" % spent)
	if image == null or image.is_empty():
		return null
	return image


## Saves the campaign into manual slot `slot` (1..5) under `save_name`. `thumbnail` is the screenshot taken when the pause menu opened.
func save_to_slot(slot: int, save_name: String, thumbnail: Image = null) -> bool:
	if profile == null or slot < 1 or slot > SaveSlots.SLOT_COUNT:
		SaveSystem.last_error = "there is no game to save" if profile == null else "there is no save slot %d" % slot
		notify_save_failed()
		return false
	last_location = location_name()
	var data: Dictionary = to_dict()
	data["meta"] = slot_meta(save_name)
	if not SaveSlots.write(slot, data, thumbnail):
		notify_save_failed()
		return false
	active_slot = slot
	notify_saved()
	return true


## Dec 26 (Part F.2): the notice for a save the player made by hand (a new slot or an overwrite): "Game saved", a small toast at the
## top of the screen for about two seconds. Autosaves show none (the corner indicator is theirs).
const SAVED_TEXT: String = "Game saved"
const SAVED_SECONDS: float = 2.0
const SAVE_FAILED_SECONDS: float = 5.0
var _last_save_failed_msec: int = 0
## The last "Save failed" line that went to the log and the toast ("" when no save has failed).
var last_save_failure: String = ""


func _autosave_failed(now: int) -> void:
	if _last_save_failed_msec == 0 or now - _last_save_failed_msec > 60000:
		_last_save_failed_msec = maxi(now, 1)
		notify_save_failed()


func notify_saved() -> void:
	if toasts != null:
		toasts.show_toast(SAVED_TEXT, Color("9fe0a0"), CardIcons.ui("fountain"), SAVED_SECONDS)


## "Save failed: <why>" as a toast (it stays longer: it has to be read) and in the log; returns the line.
func notify_save_failed() -> String:
	var reason: String = SaveSystem.last_error if not SaveSystem.last_error.is_empty() else "the file could not be written"
	var line: String = "Save failed: %s." % reason
	last_save_failure = line
	GameLog.warn("save", line)
	if toasts != null:
		toasts.show_toast(line, Color("ff8a7a"), null, SAVE_FAILED_SECONDS)
	return line


## Loads a slot (0 = the autosave). False for an empty, unreadable or older-format slot. The caller changes scene (`resume_scene_path`).
func load_from_slot(slot: int) -> bool:
	var data: Dictionary = SaveSlots.load_data(slot)
	# Dec 5 night (Part D5): a slot whose file was damaged loads its newest good backup instead of failing, and the player is told
	var fallback: Dictionary = SaveSystem.last_fallback.duplicate()
	if data.is_empty() or not from_dict(data):
		return false
	active_slot = slot
	loaded_from_backup = {}
	if not fallback.is_empty():
		loaded_from_backup = {"slot": slot, "backup": int(fallback.get("backup", 1)), "saved_at": int(fallback.get("saved_at", 0))}
		GameLog.info("save", "%s was damaged: loaded its backup %d (%s)" % [SaveSlots.slot_label(slot), int(fallback.get("backup", 1)), SaveSlots.format_date(int(fallback.get("saved_at", 0)))])
		if toasts != null:
			toasts.show_toast(backup_notice(), Color("ffcf7a"), CardIcons.ui("fountain"))
	var meta: Dictionary = data.get("meta", {}) as Dictionary
	last_location = str(meta.get("location", last_location))
	pending_resume_scene = str(meta.get("scene", "start" if not flag(&"trial_cleared") else "town"))
	return true


## Dec 5 night (Part D5): set by the last `load_from_slot` when it had to use a backup ({} otherwise): {slot, backup, saved_at}.
var loaded_from_backup: Dictionary = {}


## The line the player reads when a damaged save was replaced by its backup ("" when the last load was clean).
func backup_notice() -> String:
	if loaded_from_backup.is_empty():
		return ""
	return "That save file was damaged, so its newest backup was loaded instead: %s." % SaveSlots.format_date(int(loaded_from_backup.get("saved_at", 0)))


## "town", "start" or "zone:<id>" from the last `load_from_slot` (read once by `resume_loaded_game`).
var pending_resume_scene: String = "town"


## Goes to the place a loaded save was made in (the zone's hub for a zone: the visit starts fresh), the starting area before the trial is cleared, otherwise town.
## A save made inside one of the removed sub-area scenes ("sub:<area>/<sub>", docs/design/subarea_removal.md) loads into that area's main scene at the spot
## where its gate stood (`LegacySubAreas`).
func resume_loaded_game() -> void:
	var kind: String = pending_resume_scene
	pending_resume_scene = "town"
	pending_zone_id = ""
	var legacy: Dictionary = LegacySubAreas.resolve(kind)
	if not legacy.is_empty():
		kind = str(legacy["kind"])
	if not flag(&"trial_cleared"):
		SceneManager.go_to_start_area()
	elif kind.begins_with("zone:") and ZoneDefs.has_def(kind.trim_prefix("zone:")):
		enter_zone(kind.trim_prefix("zone:"))
		if legacy.has("position") and zone_run != null:
			zone_run.return_position = legacy["position"] as Vector3
			zone_run.has_return_position = true
	elif kind == "start":
		if legacy.has("position"):
			start_return_position = legacy["position"] as Vector3
			has_start_return_position = true
		SceneManager.go_to_start_area()
	else:
		if legacy.has("position"):
			town_return_position = legacy["position"] as Vector3
			has_town_return_position = true
		elif welcome_unfinished():
			# Overnight Oct 20: a save made in Crosspath before Maren's welcome ended (v0.4.0's arrival freeze left testers there) plays
			# the arrival again, beside her door.
			cave_exit_pending = true
			GameLog.info("save", "Continue: Maren's welcome never finished in this save; it plays again")
		SceneManager.go_to_town()


## The Forgotten Cave is cleared but Maren's welcome never reached its end (`maren_met`), in a game still fresh out of the cave (no zone
## freed, a handful of duels): the v0.4.0 saves stuck at the arrival freeze. (Those load with QuestMigration's legacy flag, so it is not a
## test; an old save far into the game from before `maren_met` existed is not fresh and is left alone.)
const WELCOME_REPLAY_MAX_DUELS: int = 15


func welcome_unfinished() -> bool:
	return flag(&"trial_cleared") and not flag(&"maren_met") and ZoneCompletion.count(flags) == 0 and counter("duels_won") <= WELCOME_REPLAY_MAX_DUELS

# ---- Battles ----------------------------------------------------------------------------

## The battle the battle scene should run next (set before changing to res://scenes/battle.tscn).
var pending_battle: BattleContext


## A standalone match against a dungeon enemy (used by screenshots and for testing).
func make_practice_battle(enemy_name: String = "Cave Scavenger", first_player: int = 0) -> BattleContext:
	ensure_game()
	var map: DungeonMap = TrialOfTheHollow.build_map()
	var node: DungeonMap.MapNode = null
	for candidate: DungeonMap.MapNode in map.nodes:
		if candidate.enemy_name == enemy_name:
			node = candidate
	if node == null:
		node = map.node(1)
	var options: GameOptions = GameOptions.new()
	options.first_player = first_player
	options.foe_opening_infrastructure_floor = 0  # Fable Nov 21 (Part 2.6): a Forgotten Cave foe (the tutorial exception)
	var game: GameState = GameState.new(options)
	var player: PlayerSetup = PlayerSetup.create(deck, profile, [] as Array[ModifierSource], "You")
	game.add_player(player)
	game.add_player(TrialOfTheHollow.enemy_setup(content, node))
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(ZoneDecks.personality(content, node.ai_name) if mini_active else TrialOfTheHollow.personality(content, node.ai_name), _skill_for_node(node), node.enemy_name)
	context.enemy_name = node.enemy_name
	context.practice = true
	context.board_key = "dungeon:hollow"
	return context


# ---- Dungeon flow -----------------------------------------------------------------------


## The Forgotten Cave is the tutorial dungeon: no main or side dungeon is active while it runs, so its battles keep the cave battleboard (BB-TUT)
## and the cave's enemies, never those of a dungeon left over from an earlier visit.
func _clear_dungeon_mode() -> void:
	draft_dungeon_active = false
	main_dungeon_active = false
	mini_active = false
	town_side_active = false
	dungeon_key = ""


## Enters the Forgotten Cave with the current deck (the player is fully healed). Used to
## replay it from town once it has already been cleared; the very first run is
## `begin_intro_trial(color)` instead.
func begin_trial() -> void:
	_clear_dungeon_mode()
	dungeon_map = TrialOfTheHollow.build_map()
	run = DungeonRun.enter(profile, deck, [] as Array[ModifierSource])
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")


## Enters the Forgotten Cave for the very first time, from the starting area, right after
## the player has chosen their element (`ElementChoiceScreen`, Part C): a fresh profile owning
## only the 23 neutral starter spells, and a 42-card starter deck (those spells plus 19 basic
## infrastructure of `color`) - short of the normal 45-card minimum until the 3 tutorial reward picks fill
## it out (`deck_size_waiver()`). Retrying after an abandoned first attempt reuses the same
## profile/color (still no real deck exists until this trial is actually cleared).
func begin_intro_trial(color: Affinity.Type) -> void:
	_clear_dungeon_mode()
	if profile == null:
		profile = CampaignStart.new_profile(content, color)
	dungeon_map = TrialOfTheHollow.build_map()
	deck = CampaignStart.starter_deck(content, profile.primary_affinity)
	deck.deck_name = DECK_NAME
	run = DungeonRun.enter(profile, deck, [TrialOfTheHollow.deck_size_waiver()] as Array[ModifierSource])
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")


## Set when the player is carried out of the dungeon or finishes it; the town shows it once.
var town_notice: String = ""
## Fix pass Nov 7 (item 7): the place picked in the map's "Where to?" list - {"area", "pos", "label"} - an edge-of-screen arrow points at it
## after the map closes until the hero gets there or leaves the area (`QuestMarkerLayer`). {} = none. Not saved.
var where_to_target: Dictionary = {}
var pending_reward: RewardOffer
## True after the boss fell: the rewards screen then runs the trial-complete step.
var trial_finished: bool = false

const ENEMY_ICONS: Dictionary = {
	"Cave Scavenger": "lorc/bat-wing",
	"Hollow Stalker": "lorc/wolf-head",
	"Hollow Warden": "delapouite/skull-staff",
}


func in_dungeon() -> bool:
	return run != null and dungeon_map != null


## Builds the duel for a battle or boss node. HP carries over from the run.
## Fable pass Nov 1: true when the run already carries the dungeon's player-side rules (the Lab: on the run since entry).
func _run_carries_rules(key: String, node_number: int) -> bool:
	var rules: ModifierSource = DungeonRules.player_source(key, node_number)
	if rules == null or run == null:
		return false
	for source: ModifierSource in run.dungeon_sources:
		if source != null and source.source_name == rules.source_name:
			return true
	return false


func make_dungeon_battle(node: DungeonMap.MapNode) -> BattleContext:
	var options: GameOptions = GameOptions.new()
	options.first_player = 0 if node.tutorial else -1
	if node.tutorial:
		FirstDuel.apply(options, deck)  # Fable pass Nov 1: the first duel deals its teaching hand
	options.rng_seed = rng.randi() % 1000000 + 1
	var enemy: PlayerSetup
	var player_rules: ModifierSource = null
	var phase: PrimmBoss.Phase = null
	var capital: bool = main_dungeon_active and zone_def().id == CapitalZone.ID
	# Fable Nov 24: the Shuffled Halls' fights are the dungeon's own (hand-made, static); `draft.rivals` holds room rivals only
	# in a draft saved by the build of Nov 23
	var draft_rival: Dictionary = DraftRivals.for_room(draft, node.number) if (draft_dungeon_active and draft != null) else {}
	if not draft_rival.is_empty():
		enemy = DraftRun.enemy_setup(content, draft_rival)
	elif mini_active and dungeon_key == ShatteredGallery.DUNGEON_ID and node.kind == DungeonMap.Kind.BOSS:
		# Overnight Nov 4-5, Part 5: The Perfect Copy plays the run's own deck (lost cards stay lost), with more HP and an extra draw.
		enemy = ShatteredGallery.perfect_copy_setup(run.current_deck(), run.max_hp())
	elif capital and node.kind == DungeonMap.Kind.BOSS:
		# The final boss: a duel per phase (see `PrimmBoss`); phase `boss_phase` is the one being fought.
		phase = PrimmBoss.phase(boss_phase)
		enemy = PrimmBoss.enemy_setup(content, boss_phase, run.current_deck(), CastleAllies.earned(run))
		player_rules = EncounterModifiers.merge_player_rules(PrimmBoss.player_rules(boss_phase), PrimmBoss.rules_key(boss_phase))
		player_rules = CastleAllies.with_help(player_rules, run)  # Fable Nov 21 castle (Part 3): the leaders won over in this run
		EncounterModifiers.apply_to_enemy(enemy, PrimmBoss.rules_key(boss_phase))
	elif main_dungeon_active or mini_active:
		enemy = MainDungeons.enemy_setup(content, node, dungeon_key)
		# Severing the Heart Roots (D-ROT) weakens the Rotheart.
		if node.kind == DungeonMap.Kind.BOSS and dungeon_key == RotheartDungeon.ZONE_ID and RotheartDungeon.severed(run):
			enemy.starting_hp = maxi(enemy.starting_hp - RotheartDungeon.SEVERED_HP_LOSS, 5)
	else:
		enemy = TrialOfTheHollow.enemy_setup(content, node)
		FirstDuel.apply_flood_guard(options)  # Overnight Nov 9-10 (RC1 critic #2): no infrastructure floods in the cave
	var effect_zone: String = zone_def().id if ((mini_active or main_dungeon_active) and zone_run != null and not draft_dungeon_active) else ""
	if draft_dungeon_active and draft_rival.is_empty():
		# a dungeon played as a draft: its foes' HP by the rebalance table (data/draft/draft_rules.json, dungeon.foe_hp_percent)
		var percent: int = DraftRules.foe_hp_percent(dungeon_key)
		if percent != 100:
			enemy.starting_hp = maxi(1, int(round(float(enemy.starting_hp) * float(percent) / 100.0)))
			if enemy.profile != null:
				enemy.profile.max_hp = maxi(enemy.starting_hp, 1)
	# Dec 8 (Part A): Caught Unprepared - a zone's MAIN dungeon is eased until the player frees their first zone (ZoneOrderEase); a side
	# dungeon never is
	var eased_zone: String = effect_zone if (main_dungeon_active and not mini_active) else ""
	if not eased_zone.is_empty():
		ZoneOrderEase.ease_seat(enemy, eased_zone, completed_zone_count(), is_zone_completed(eased_zone))
		# Dec 9 night (Part A3): the Test Kitchen keeps -1 attack until two zones are freed
		ZoneOrderEase.ease_kitchen_seat(enemy, eased_zone, completed_zone_count(), is_zone_completed(eased_zone))
		# Dec 12 (Part C): High Alert - the last zone's main dungeon once three zones are free: enemy units +1/+1
		HighAlert.alert_seat(enemy, eased_zone, completed_zone_count(), is_zone_completed(eased_zone))
	if capital:
		var rules: ModifierSource = CapitalDebuffs.enemy_source(flags, content)
		if rules != null:
			enemy.modifiers.add_source(rules)
	var zone_source: ModifierSource = ZoneEffects.source_for(effect_zone)
	if main_dungeon_active or mini_active:
		# The dungeon list's own buffs and debuffs, on top of the zone effects (`DungeonRules`).
		zone_source = DungeonRules.with_shared(zone_source, dungeon_key, node.number)
		if player_rules == null and not _run_carries_rules(dungeon_key, node.number):
			player_rules = DungeonRules.player_source(dungeon_key, node.number)
		var enemy_rules: ModifierSource = DungeonRules.enemy_source(dungeon_key, node.number)
		if enemy_rules != null:
			enemy.modifiers.add_source(enemy_rules)
	# Rebalance Part E: the foe's one-sided encounter rules - the enemy side is already on its seat (`enemy_setup`), the player side goes here.
	if phase == null:
		player_rules = EncounterModifiers.merge_player_rules(player_rules, node.enemy_name)
	# Nov 25 night (Part C): a foe of a postgame dungeon or a dungeon draft opens with a full hand (a boss one more) of a sensible mix
	if draft_dungeon_active or ((mini_active or main_dungeon_active) and OPPONENT_HANDS.is_postgame_dungeon(dungeon_key)):
		OPPONENT_HANDS.apply(enemy, node.kind == DungeonMap.Kind.BOSS)
		OPPONENT_HANDS.apply_options(options)
	var game: GameState = run.start_encounter(enemy, zone_source, options, player_rules)
	# Grandmaster Flex, the Unbroken fights beside you in the House of Gains boss duel if you rescued him in this run.
	var allies: Array[RuleBadges.Badge] = []
	if main_dungeon_active and node.kind == DungeonMap.Kind.BOSS and dungeon_key == HouseOfGainsDungeon.ZONE_ID and HouseOfGainsDungeon.rescued(run):
		HouseOfGainsDungeon.place_ally(game)
		allies.append(_helper_badge("An Old Champion", "Grandmaster Flex, whom you freed in this run, starts the fight on your side of the field.", "lorc/muscle-up"))
	# Oct 21: Elowen Vey, Defector (T-24) fights beside you against Siphon if you freed her from Cell 4 in this run.
	if mini_active and node.kind == DungeonMap.Kind.BOSS and dungeon_key == PathologyLab.DUNGEON_ID and PathologyLab.rescued(run):
		PathologyLab.place_ally(game)
		allies.append(_helper_badge("A Defector", "Elowen Vey, whom you freed from Cell 4 in this run, starts the fight on your side of the field.", "lorc/bubbling-flask"))
	if (main_dungeon_active or mini_active) and node.kind == DungeonMap.Kind.BOSS and dungeon_key == RotheartDungeon.ZONE_ID and RotheartDungeon.severed(run):
		allies.append(_helper_badge("Severed Roots", "You cut the Heart Roots in this run: the Rotheart starts with %d less HP." % RotheartDungeon.SEVERED_HP_LOSS, "lorc/sprout"))
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.zone_id = effect_zone
	if phase != null:
		context.board_key = "boss:final"
	elif main_dungeon_active or mini_active:
		# The dungeon list names each dungeon's battleboard (`DungeonCatalog.Blueprint.battleboard_id`).
		var plan: DungeonCatalog.Blueprint = MainDungeons.blueprint(dungeon_key)
		context.board_key = plan.battleboard_id if plan != null else ("dungeon:%s" % dungeon_key)
		if dungeon_key == ShatteredGallery.DUNGEON_ID:
			context.board_key = ShatteredGallery.board_for(node.kind == DungeonMap.Kind.BOSS, context.board_key)
	else:
		context.board_key = "dungeon:hollow"
	if phase != null:
		context.boss_phase = phase.index
		context.rules_text = phase.rule_text()
		context.music = phase.music
		context.encounter_rules = EncounterModifiers.rules(PrimmBoss.rules_key(phase.index))
	else:
		context.encounter_rules = EncounterModifiers.rules(node.enemy_name)
	# Playtest v0.4.0 Part F: the fight's rule badges - zone, dungeon rules at this node, boons, the Capital's services, then the one-sided rules.
	context.rule_badges = RuleBadges.for_run(effect_zone, dungeon_key if (main_dungeon_active or mini_active) else "", run.dungeon_sources, node.number)
	if capital:
		context.rule_badges.append_array(RuleBadges.for_capital(flags))
	context.rule_badges.append_array(RuleBadges.for_encounter(context.encounter_rules))
	context.rule_badges.append_array(allies)  # Fable Nov 15 (Part 4): what the run earned for this fight (an ally, the severed roots)
	if phase != null:
		# in his fight each leader's badge is the help itself (it covers the rules added to your seat), not the run's marker
		var kept: Array[RuleBadges.Badge] = []
		for badge: RuleBadges.Badge in context.rule_badges:
			if not (badge.kind == "ally" and badge.name.begins_with(CastleAllies.MARKER_PREFIX)):
				kept.append(badge)
		context.rule_badges = kept
		context.rule_badges.append_array(CastleAllies.help_badges(run))
		if not CastleAllies.earned(run).is_empty():
			# Dec 16: a typed list either way (with a leader whose help Primm's plan does not answer, the untyped empty one stopped the fight)
			var plan_covers: Array[Modifier] = []
			var plan_rules: ModifierSource = PrimmBoss.plan_source(CastleAllies.earned(run))
			if plan_rules != null:
				plan_covers.append_array(plan_rules.modifiers)
			var plan: RuleBadges.Badge = RuleBadges.special(PrimmBoss.PLAN_RULE_NAME, PrimmBoss.plan_text(CastleAllies.earned(run)), "delapouite/checklist", plan_covers)
			plan.side = RuleBadges.SIDE_ENEMY
			context.rule_badges.append(plan)
	# Fable Nov 15 (Part 4): the rules applied in code are shown too - Primm's phase rules and Caught Unprepared
	if phase != null and PrimmBoss.phase_badge(phase.index) != null:
		context.rule_badges.append(PrimmBoss.phase_badge(phase.index))
	if not eased_zone.is_empty():
		_append_badge(context, ZoneOrderEase.badge(eased_zone, completed_zone_count(), is_zone_completed(eased_zone)))
		_append_badge(context, ZoneOrderEase.kitchen_badge(eased_zone, completed_zone_count(), is_zone_completed(eased_zone)))
		_append_badge(context, HighAlert.badge(eased_zone, completed_zone_count(), is_zone_completed(eased_zone)))  # Dec 12 (Part C)
	context.ai = AIPlayer.for_foe(ZoneDecks.personality(content, node.ai_name) if (mini_active or main_dungeon_active) else TrialOfTheHollow.personality(content, node.ai_name), _skill_for_node(node), node.enemy_name)
	context.enemy_name = node.enemy_name if phase == null else "%s - %s" % [Villain.display_name(), phase.title()]
	context.enemy_icon = MainDungeons.enemy_icon(dungeon_key, node.enemy_name) if (main_dungeon_active or mini_active) else str(ENEMY_ICONS.get(node.enemy_name, "lorc/imp"))
	context.node_id = node.id
	context.tutorial = node.tutorial
	context.is_boss = node.kind == DungeonMap.Kind.BOSS
	context.gold_reward = node.gold_reward
	context.xp_reward = EncounterRewards.xp_for(node.difficulty)
	if main_dungeon_active or mini_active:
		# Overnight Nov 7-8, Part 2.5: late dungeons scale with the level. Fable pass Nov 10 (Part 4.2): every dungeon fight (normal, elite,
		# boss) pays 50 % more gold and XP (the tutorial cave is not a dungeon run; its pay is tuned for level 5 at Maren's).
		context.gold_reward = Economy.dungeon_fight_gold_bonus(Economy.late_gold(node.gold_reward, ProgressionModel.level_for(dungeon_key, 1)))
		context.xp_reward = Economy.dungeon_fight_xp_bonus(context.xp_reward)
	context.card_choices = node.card_choices
	if draft_dungeon_active:
		# a draft dungeon keeps its own books: no gold, XP or reward pick per fight (the pick of three is the draft's), and a rival's
		# equipment shows as battle effects under their name
		context.draft = true
		context.draft_profile = profile
		context.gold_reward = 0
		context.xp_reward = 0
		context.card_choices = 0
		if not draft_rival.is_empty():
			context.rule_badges.append_array(DraftRun.rival_badges(content, draft_rival))
			context.enemy_icon = "lorc/card-pick"
			context.ai = AIPlayer.for_foe(ZoneDecks.personality(content, str(draft_rival.get("ai", "Balanced"))), DraftRivals.skill_of(draft_rival), node.enemy_name)
		else:
			# a hand-made dealer's fixed equipment shows as battle effects under their name
			context.rule_badges.append_array(MainDungeons.equipment_badges(content, dungeon_key, node.enemy_name))
	return context


## Where the hero stood in town when a duel started (an NPC challenge, the Graveyard, the Arena), so town puts them back there.
var town_return_position: Vector3 = Vector3.ZERO
var has_town_return_position: bool = false
## The same for the starting forest: where a sub-area puts the hero back (read once by `StartingAreaScene`).
var start_return_position: Vector3 = Vector3.ZERO
var has_start_return_position: bool = false


## Overnight Nov 2-3, Part 3: town fights whose return resumes the parked town: the arena and the graveyard (nothing in the town's build
## depends on their outcome; their results show through the resume hook).
static func parks_town_scene(context: BattleContext) -> bool:
	return not context.arena_id.is_empty() or context.is_graveyard_boss


## Fable Nov 15 (Part 4): a badge for something that helps the player in this fight and is not a modifier (an ally on the field, a foe's
## lost HP): green, on the player's side.
static func _helper_badge(name: String, text: String, icon: String) -> RuleBadges.Badge:
	var badge: RuleBadges.Badge = RuleBadges.special(name, text, icon, [] as Array[Modifier], true)
	badge.side = RuleBadges.SIDE_PLAYER
	return badge


## Fable Nov 15 (Part 4): adds a badge when there is one (the makers' code-applied rules return null when they are not in effect).
static func _append_badge(context: BattleContext, badge: RuleBadges.Badge) -> void:
	if context != null and badge != null:
		context.rule_badges.append(badge)


func start_battle(context: BattleContext) -> void:
	end_item_battle()  # Nov 26 day (Part B): nothing held over from an earlier fight
	if context.game != null and not context.practice:
		feats.watch(context.game)
	pending_battle = context
	bestiary_meet(context.enemy_name)
	if context.rule_badges.is_empty():
		context.rule_badges = RuleBadges.for_encounter(context.encounter_rules)
	var scene: Node = get_tree().current_scene if get_tree() != null else null
	if scene is TownScene and (scene as TownScene).player != null:
		town_return_position = (scene as TownScene).player.position
		has_town_return_position = true
	# Nov 2 pass, Part 3: a roamer fight in a zone or the town keeps its scene alive for the return (SceneManager parks it). Overnight Nov 2-3,
	# Part 3: the arena and the graveyard too (the town comes back with their results, `TownScene.resume_after_battle`). A gatekeeper or a
	# corrupted NPC's duel changes the town (a freed NPC, a gate), the vault / ninja / Old Well bosses change their places, and a dungeon fight
	# goes on to the rewards scene: those rebuild as before (docs/perf/loading_nov3.md).
	# Size pass Nov 3 (Part 6): the Low-end preset never parks (the parked area is 600-900 MB kept through the fight; a rebuild costs 1-5 s instead).
	SceneManager.park_next = GraphicsQuality.parks_scene() and scene != null and scene.has_method(&"resume_after_battle") and not context.practice and not context.dev_battle and (context.zone_battle or not context.town_roamer_id.is_empty() or parks_town_scene(context))
	SceneManager.change_scene("res://scenes/battle.tscn")


# ---- Corrupted NPCs (new brief, Part E) --------------------------------------------------

## Set by _complete_npc_challenge, read once by TownScene._ready() to show the right post-fight
## dialogue (and, on a first win, the reward toast), then cleared. {} when there is nothing to
## show (e.g. town was reached some other way).
var pending_npc_result: Dictionary = {}


## A duel against one of the 4 corrupted NPCs, using the player's real current deck/profile (not
## a "typical" reference deck - that only exists for balance simulation, see
## core/dungeon/corrupted_npcs.gd). Full HP, like a fresh duel - not carried over from anywhere.
func make_npc_challenge_battle(id: String) -> BattleContext:
	ensure_game()
	var options: GameOptions = GameOptions.new()
	options.first_player = -1
	options.rng_seed = rng.randi() % 1000000 + 1
	var game: GameState = GameState.new(options)
	# Daytime Oct 19: the gatekeeper's player-side rules too (the enemy side is applied in enemy_setup), and the rule icons below.
	var npc_key: String = "town:npc:%s" % id
	var player_side: Array[ModifierSource] = [] as Array[ModifierSource]
	if EncounterModifiers.player_source(npc_key) != null:
		player_side.append(EncounterModifiers.player_source(npc_key))
	game.add_player(PlayerSetup.create(deck, profile, player_side, "You"))
	var gatekeeper: PlayerSetup = CorruptedNpcs.enemy_setup(content, id)
	ZoneOrderEase.ease_seat(gatekeeper, id, completed_zone_count())  # Dec 8 (Part A): Caught Unprepared until the first zone is freed
	HighAlert.alert_seat(gatekeeper, id, completed_zone_count(), is_zone_completed(id))  # Dec 12 (Part C): the last zone's gatekeeper
	game.add_player(gatekeeper)
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(CorruptedNpcs.personality(content, id), AIPlayer.Skill.ELITE, CorruptedNpcs.display_name(id))
	context.enemy_name = CorruptedNpcs.display_name(id)
	context.town_npc_id = id
	context.board_key = Gatekeepers.board_key(id)
	context.encounter_rules = EncounterModifiers.rules(npc_key)
	context.rule_badges = RuleBadges.for_encounter(context.encounter_rules)
	_append_badge(context, ZoneOrderEase.badge(id, completed_zone_count()))  # Fable Nov 15 (Part 4): the ease is shown
	_append_badge(context, HighAlert.badge(id, completed_zone_count(), is_zone_completed(id)))  # Dec 12 (Part C)
	return context


func challenge_corrupted_npc(id: String) -> void:
	start_battle(make_npc_challenge_battle(id))


## Winning the first time grants a one-time reward (gold, XP, an item) and unlocks that element's
## zone entrance (D66's contract). Rematches (win or lose) are always allowed but never pay out
## again - see docs/design/open_questions.md D68 for why repeatable-but-unrewarded was chosen
## over "they no longer fight".
func _complete_npc_challenge(context: BattleContext) -> void:
	var id: String = context.town_npc_id
	var already_defeated: bool = flag(CorruptedNpcs.unlock_flag(id))
	var first_win: bool = context.won and not already_defeated
	pending_npc_result = {"id": id, "won": context.won, "first_win": first_win}
	if first_win:
		set_flag(CorruptedNpcs.unlock_flag(id))
		add_gold(CorruptedNpcs.reward_gold())
		var gained: Array[LevelData] = add_xp(CorruptedNpcs.reward_xp())
		pending_npc_result["levels_gained"] = gained
		var item: ItemData = CorruptedNpcs.reward_item(content, id)
		if item != null:
			add_item(item)
			pending_npc_result["item_name"] = item.display_name
	save_game()
	SceneManager.go_to_town()


# ---- The Graveyard (fourth brief, Part F) -------------------------------------------------

## Set by _complete_graveyard_challenge, read once by TownScene._ready() to show the right
## post-fight dialogue (and, on a first win, the reward toast), then cleared. {} when there is
## nothing to show. Mirrors pending_npc_result above.
var pending_graveyard_result: Dictionary = {}


## The Graveyard's scripted battle, using the player's real current deck/profile (not a
## reference deck) at full HP - a real, standalone fight, not carried over from a dungeon run.
func make_graveyard_battle() -> BattleContext:
	ensure_game()
	var options: GameOptions = GameOptions.new()
	options.first_player = -1
	options.rng_seed = rng.randi() % 1000000 + 1
	var game: GameState = GameState.new(options)
	game.add_player(PlayerSetup.create(deck, profile, [] as Array[ModifierSource], "You"))
	game.add_player(GraveyardBoss.enemy_setup(content))
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(GraveyardBoss.personality(content), AIPlayer.Skill.BOSS, GraveyardBoss.DISPLAY_NAME)
	context.enemy_name = GraveyardBoss.DISPLAY_NAME
	context.is_boss = true
	context.is_graveyard_boss = true
	context.board_key = "graveyard"
	context.encounter_rules = EncounterModifiers.rules(GraveyardBoss.RULES_KEY)
	context.rule_badges = RuleBadges.for_encounter(context.encounter_rules)
	context.rule_badges.push_front(GraveyardBoss.rule_badge())  # Fable Nov 15 (Part 4): the rising dead are a shown rule
	return context


func challenge_graveyard_boss() -> void:
	start_battle(make_graveyard_battle())


## Winning the first time grants a one-time reward (gold, XP, a piece of equipment no vendor
## sells yet) - see GraveyardBoss.REWARD_*. Losing (or a rematch after already winning) pays
## nothing, but the fight can always be tried again - same "repeatable but unrewarded past the
## first win" choice as the corrupted NPCs (D68), for the same reason.
func _complete_graveyard_challenge(context: BattleContext) -> void:
	var already_won: bool = flag(&"graveyard_boss_defeated")
	var first_win: bool = context.won and not already_won
	pending_graveyard_result = {"won": context.won, "first_win": first_win}
	if first_win:
		set_flag(&"graveyard_boss_defeated")
		add_gold(GraveyardBoss.REWARD_GOLD)
		var gained: Array[LevelData] = add_xp(GraveyardBoss.REWARD_XP)
		pending_graveyard_result["levels_gained"] = gained
		var piece: EquipmentData = GraveyardBoss.reward_equipment(content)
		if piece != null and grant_equipment(piece):
			pending_graveyard_result["equipment_name"] = piece.source_name
	save_game()
	SceneManager.go_to_town()


# ---- Shiro Swindle and the giant chests (brief 16, Group B) ---------------------------------

## Set by _complete_ninja_challenge, read once by TownScene._ready() to show the right post-fight dialogue and the reward toast, then cleared.
var pending_ninja_result: Dictionary = {}


func ninja_chest_opened(chest_id: String) -> bool:
	return found_secret(NinjaBoss.secret_id(chest_id))


func ninja_chests_opened() -> int:
	return NinjaBoss.opened_count(found_secrets)


func ninja_defeated() -> bool:
	return flag(NinjaBoss.FLAG_DEFEATED)


## All five chests are open and he has not been beaten yet: the original chest closes again and glows.
func ninja_ready() -> bool:
	return NinjaBoss.all_opened(found_secrets) and not ninja_defeated()


## The player opens a giant chest for the first time: starts the questline, takes the gold (50, or all of it), records the chest and counts it.
## Returns {"chest", "stolen", "count", "is_fifth", "first"}; {} when the chest was already opened.
func open_giant_chest(chest_id: String) -> Dictionary:
	if not NinjaBoss.is_chest_id(chest_id) or ninja_chest_opened(chest_id):
		return {}
	var first: bool = ninja_chests_opened() == 0
	if first:
		start_quest(NinjaBoss.QUEST_ID)
	var stolen: int = NinjaBoss.steal_amount(gold)
	if stolen > 0:
		gold -= stolen
		EventBus.gold_changed.emit(gold)
	counters[NinjaBoss.COUNTER_STOLEN] = int(counters.get(NinjaBoss.COUNTER_STOLEN, 0)) + stolen
	discover_secret(NinjaBoss.secret_id(chest_id))
	bump_counter(NinjaBoss.COUNTER_OPENED)
	var count: int = ninja_chests_opened()
	return {"chest": chest_id, "stolen": stolen, "count": count, "is_fifth": count == NinjaBoss.CHEST_IDS.size(), "first": first}


## The duel against Shiro Swindle on the town battleboard, using the player's real deck at full HP.
func make_ninja_battle() -> BattleContext:
	ensure_game()
	var options: GameOptions = GameOptions.new()
	options.first_player = -1
	options.rng_seed = rng.randi() % 1000000 + 1
	var game: GameState = GameState.new(options)
	# Daytime Oct 19: Shiro's one-sided rules ("town:ninja") were only in the sim; the duel now applies and shows them.
	var player_side: Array[ModifierSource] = [] as Array[ModifierSource]
	if EncounterModifiers.player_source(NinjaBoss.RULES_KEY) != null:
		player_side.append(EncounterModifiers.player_source(NinjaBoss.RULES_KEY))
	game.add_player(PlayerSetup.create(deck, profile, player_side, "You"))
	var shiro: PlayerSetup = NinjaBoss.enemy_setup(content)
	EncounterModifiers.apply_to_enemy(shiro, NinjaBoss.RULES_KEY)
	game.add_player(shiro)
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(NinjaBoss.personality(content), AIPlayer.Skill.BOSS, NinjaBoss.DISPLAY_NAME)
	context.enemy_name = NinjaBoss.DISPLAY_NAME
	context.is_boss = true
	context.is_ninja_boss = true
	context.board_key = "town"
	context.encounter_rules = EncounterModifiers.rules(NinjaBoss.RULES_KEY)
	context.rule_badges = RuleBadges.for_encounter(context.encounter_rules)
	return context


func challenge_ninja() -> void:
	start_battle(make_ninja_battle())


## Winning returns every coin he took and pays 3 Gilded Packs (one random Path each), ends the questline and leaves the chest open for good.
## Losing changes nothing: the chest stays closed and glowing so the fight can be retried.
func _complete_ninja_challenge(context: BattleContext) -> void:
	pending_ninja_result = {"won": context.won, "first_win": false}
	if context.won and not ninja_defeated():
		pending_ninja_result = apply_ninja_win()
	save_game()
	SceneManager.go_to_town()


## The first win over Shiro Swindle: every stolen coin comes back, 3 Gilded Packs (one random Path each) are paid and the questline ends.
func apply_ninja_win() -> Dictionary:
	var returned: int = int(counters.get(NinjaBoss.COUNTER_STOLEN, 0))
	counters[NinjaBoss.COUNTER_STOLEN] = 0
	if returned > 0:
		add_gold(returned)
	var packs: Array[String] = []
	for path: Affinity.Type in NinjaBoss.reward_paths(rng):
		var pack_id: String = PackRules.gilded_pack_id(path)
		if add_pack(pack_id):
			packs.append(pack_id)
	set_flag(NinjaBoss.FLAG_DEFEATED)
	refresh_quests()
	return {"won": true, "first_win": true, "gold_returned": returned, "packs": packs}


# ---- The Four-Seal Vault (brief 16, Group G) --------------------------------------------------

## Set by _complete_vault_challenge, read once by TownScene._ready() to show the post-fight dialogue and the rewards, then cleared.
var pending_vault_result: Dictionary = {}


func vault_levers_pulled() -> int:
	return VaultGuardian.levers_pulled(flags)


func vault_lever_pulled(zone_id: String) -> bool:
	return flag(VaultGuardian.flag_for(zone_id))


func vault_unlocked() -> bool:
	return VaultGuardian.all_pulled(flags)


func vault_defeated() -> bool:
	return flag(VaultGuardian.FLAG_DEFEATED)


## Pulls the lever hidden in zone `zone_id`: records it, adds the hidden quest on the first one and counts it. Returns {"zone", "count", "all", "first"}; {} when it was already pulled.
func pull_vault_lever(zone_id: String) -> Dictionary:
	if not VaultGuardian.is_lever_zone(zone_id) or vault_lever_pulled(zone_id):
		return {}
	var first: bool = vault_levers_pulled() == 0
	if first:
		start_quest(VaultGuardian.QUEST_ID)
	set_flag(VaultGuardian.flag_for(zone_id))
	bump_counter(VaultGuardian.COUNTER_LEVERS)
	save_game()
	var count: int = vault_levers_pulled()
	return {"zone": zone_id, "count": count, "all": count == VaultGuardian.ZONE_IDS.size(), "first": first}


## Dec 13 (Part B): the Warden is four Path trials (`VaultTrials`): how many are passed, and whether this one is.
func vault_trials_won() -> int:
	return VaultTrials.won_count(flags)


func vault_trial_won(path: Affinity.Type) -> bool:
	return VaultTrials.is_won(flags, path)


## One of the Warden's Path trials on the town battleboard, using the player's real deck at full HP. Only cards of the trial's Path
## may be played, by either side. `path` 0 = the first trial not yet passed (the screenshots, the audits and old callers).
func make_vault_battle(path: int = 0) -> BattleContext:
	ensure_game()
	var trial: Affinity.Type = path as Affinity.Type
	if not VaultTrials.PATHS.has(trial):
		trial = VaultTrials.next_open(flags)
	if not VaultTrials.PATHS.has(trial):
		trial = VaultTrials.PATHS[0]
	var options: GameOptions = GameOptions.new()
	options.first_player = -1
	options.rng_seed = rng.randi() % 1000000 + 1
	OPPONENT_HANDS.apply_options(options)  # Nov 25 night (Part C): the vault's Warden is a postgame boss too
	var game: GameState = GameState.new(options)
	game.add_player(PlayerSetup.create(deck, profile, [VaultTrials.path_source(trial)] as Array[ModifierSource], "You"))
	var warden: PlayerSetup = VaultTrials.enemy_setup(content, trial)
	OPPONENT_HANDS.apply(warden, true)
	game.add_player(warden)
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(VaultGuardian.personality(content), AIPlayer.Skill.BOSS, VaultGuardian.DISPLAY_NAME)
	context.enemy_name = VaultGuardian.DISPLAY_NAME
	context.is_boss = true
	context.is_vault_boss = true
	context.vault_trial = int(trial)
	context.board_key = "town"
	context.encounter_rules = EncounterModifiers.rules(VaultTrials.rules_key(trial))
	context.rule_badges = VaultTrials.badges(trial)  # the trial's rule and the seal's guardians first, then the trial's other rules
	return context


func challenge_vault_guardian(path: int = 0) -> void:
	start_battle(make_vault_battle(path))


## After a trial: a win is saved; the vault's reward is paid once, when the fourth trial is won. A loss loses only that trial.
## `pending_vault_result`: {"won", "first_win" (the vault was just opened), "path", "left" (trials still to pass)} plus the reward's keys.
func _complete_vault_challenge(context: BattleContext) -> void:
	var trial: Affinity.Type = context.vault_trial as Affinity.Type
	var result: Dictionary = {"won": context.won, "first_win": false, "path": int(trial)}
	if context.won and VaultTrials.PATHS.has(trial) and not vault_defeated():
		set_flag(VaultTrials.flag_for(trial))
		if VaultTrials.won_count(flags) >= VaultTrials.PATHS.size():
			result = apply_vault_win()
			result["path"] = int(trial)
	result["left"] = VaultTrials.remaining(flags)
	pending_vault_result = result
	save_game()
	SceneManager.go_to_town()


## The first win over the Warden: 4 Gilded Packs (one per Path), 40 essence of every Path, the exclusive Four-Seal Signet, the Cloak of the Four Seals and a big XP bonus.
func apply_vault_win() -> Dictionary:
	var packs: Array[String] = []
	for path: Affinity.Type in Affinity.colored_types():
		var pack_id: String = PackRules.gilded_pack_id(path)
		if add_pack(pack_id, VaultGuardian.REWARD_PACKS_PER_PATH):
			packs.append(pack_id)
		profile.add_essence(path, VaultGuardian.REWARD_ESSENCE_PER_PATH)
	var result: Dictionary = {"won": true, "first_win": true, "packs": packs, "essence_each": VaultGuardian.REWARD_ESSENCE_PER_PATH, "xp": VaultGuardian.REWARD_XP}
	var summary: RewardSummary = RewardSummary.new()
	summary.title = "The Four-Seal Vault"
	summary.subtitle = "Every trial is passed. Everything the Warden kept is yours."
	for pack_id: String in packs:
		var pack: PackData = PackCatalog.find(pack_id)
		summary.add_pack(pack_id, pack.display_name if pack != null else pack_id)
	summary.unlocks.append("+%d essence of every Path" % VaultGuardian.REWARD_ESSENCE_PER_PATH)
	var signet: EquipmentData = VaultGuardian.reward_equipment(content)
	if signet != null and grant_equipment(signet):
		result["equipment"] = signet.source_name
		summary.equipment.append(signet)
	if grant_cosmetic(VaultGuardian.REWARD_COSMETIC_ID):
		result["cosmetic"] = CosmeticCatalog.find(VaultGuardian.REWARD_COSMETIC_ID).display_name
		summary.cosmetics.append(str(result["cosmetic"]))
	var gained: Array[LevelData] = add_xp(VaultGuardian.REWARD_XP)
	pending_level_ups.append_array(gained)
	result["levels_gained"] = gained
	summary.xp = VaultGuardian.REWARD_XP
	for row: LevelData in gained:
		summary.levels_reached.append(row.level)
	result["summary"] = summary
	for path: Affinity.Type in VaultTrials.PATHS:
		set_flag(VaultTrials.flag_for(path))
	set_flag(VaultGuardian.FLAG_DEFEATED)
	refresh_quests()
	EventBus.collection_changed.emit()
	return result


# ---- The Old Well secret quest (overnight Oct 19-20, Part 6) ------------------------------------------------------------------
# The rules are `OldWellQuest`; the world side is `TownScene._use_well` and `OldWellSpot` (the Dump's and the Buffet's hums).

## Set by _complete_old_well_challenge, read once by TownScene._ready() to play the Echo's lines (a win: the final vision, then the quest's reward
## box), then cleared. {} when there is nothing to show.
var pending_old_well_result: Dictionary = {}


func old_well_stage() -> OldWellQuest.Stage:
	return OldWellQuest.stage(quest_log.is_active(OldWellQuest.QUEST_ID), quest_log.is_completed(OldWellQuest.QUEST_ID), flags)


## True when touching the well would start the quest (not started yet, and a Path zone is free).
func old_well_can_begin() -> bool:
	var quest: QuestData = QuestCatalog.find(OldWellQuest.QUEST_ID)
	return quest != null and profile != null and OldWellQuest.can_begin(quest_log.can_start(quest, unlock_state()), flags)


## The well's vision starts the hidden quest. False when it cannot start (already started or done, or no zone free yet).
func begin_old_well_quest() -> bool:
	if not old_well_can_begin():
		return false
	return start_quest(OldWellQuest.QUEST_ID)


## True while `zone_id`'s hum waits to be found (the zone scenes build the spot only then).
func old_well_task_open(zone_id: String) -> bool:
	return OldWellQuest.task_open(zone_id, quest_log.is_active(OldWellQuest.QUEST_ID), flags)


## The hero found `zone_id`'s hum: sets its flag (the quest step) once. Returns false when there was nothing to find there.
func find_old_well_hum(zone_id: String) -> bool:
	if not old_well_task_open(zone_id):
		return false
	set_flag(OldWellQuest.flag_for(zone_id))
	save_game()
	return true


## The duel against the Wellspring's Echo with the player's real deck at full HP; its one-sided rule ("town:old_well") is on its seat and listed
## for the Before-the-fight card and the battle HUD (the sim reads the same key, `EncounterCatalog`).
func make_old_well_battle() -> BattleContext:
	ensure_game()
	var options: GameOptions = GameOptions.new()
	options.first_player = -1
	options.rng_seed = rng.randi() % 1000000 + 1
	var game: GameState = GameState.new(options)
	var player_side: Array[ModifierSource] = [] as Array[ModifierSource]
	if EncounterModifiers.player_source(OldWellQuest.RULES_KEY) != null:
		player_side.append(EncounterModifiers.player_source(OldWellQuest.RULES_KEY))
	game.add_player(PlayerSetup.create(deck, profile, player_side, "You"))
	var echo: PlayerSetup = OldWellQuest.enemy_setup(content)
	EncounterModifiers.apply_to_enemy(echo, OldWellQuest.RULES_KEY)
	game.add_player(echo)
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(OldWellQuest.personality(content), AIPlayer.Skill.BOSS, OldWellQuest.DISPLAY_NAME)
	context.enemy_name = OldWellQuest.DISPLAY_NAME
	context.is_boss = true
	context.is_old_well_boss = true
	context.board_key = "town"
	context.encounter_rules = EncounterModifiers.rules(OldWellQuest.RULES_KEY)
	context.rule_badges = RuleBadges.for_encounter(context.encounter_rules)
	return context


func challenge_old_well() -> void:
	start_battle(make_old_well_battle())


func _complete_old_well_challenge(context: BattleContext) -> void:
	pending_old_well_result = apply_old_well_result(context.won)
	save_game()
	SceneManager.go_to_town()


## The duel's outcome. The first win sets the Echo's flag, which completes the quest (its relic, gold and XP are paid once by the quest system,
## with the Quest Complete box); a loss or a later win changes nothing. Returns {"won", "first_win"}.
func apply_old_well_result(won: bool) -> Dictionary:
	var first_win: bool = won and not flag(OldWellQuest.FLAG_DEFEATED) and quest_log.is_active(OldWellQuest.QUEST_ID)
	if first_win:
		set_flag(OldWellQuest.FLAG_DEFEATED)
		refresh_quests()
		EventBus.collection_changed.emit()
	return {"won": won, "first_win": first_win}


# ---- Quests (brief 5, Part B) -------------------------------------------------------------

var _refreshing_quests: bool = false
## Set by `from_dict` when the save's quest log predates Oct 16 (`QuestMigration` runs once everything else is loaded).
var quest_migration_pending: bool = false


## Adds `amount` to a named progress counter (Condition.COUNTER) and re-checks active quests.
func bump_counter(key: String, amount: int = 1) -> void:
	_bump_counter_raw(key, amount)
	check_feats()


func _bump_counter_raw(key: String, amount: int = 1) -> void:
	counters[key] = int(counters.get(key, 0)) + amount
	refresh_quests()


func counter(key: String) -> int:
	return int(counters.get(key, 0))


## Starts a quest if it exists, is not active/completed and its prerequisite is met.
func start_quest(quest_id: String, announce: bool = true) -> bool:
	var quest: QuestData = QuestCatalog.find(quest_id)
	if quest == null or not quest_log.start(quest, unlock_state()):
		return false
	if quest_id == QuestDefinitions.FIRST_DECK_EDIT:
		grant_first_pack()
	_steps_seen[quest_id] = _step_mark(quest)
	if announce:
		EventBus.quest_notice.emit("New quest: %s" % quest.title, true)
		EventBus.quest_update.emit("start", quest_id, "")
	EventBus.quest_changed.emit()
	save_game()
	refresh_quests()
	return true


## Fixes Oct 25, Part 6: Make It Yours starts with "Open a pack" - a player who has no pack and has never opened one gets a General Pack
## (Maren's line says so). True when one was given.
func grant_first_pack() -> bool:
	if profile == null or flag(StringName(QuestDefinitions.FIRST_PACK_FLAG)) or profile.total_packs() > 0:
		return false
	return add_pack(QuestDefinitions.FIRST_PACK_ID)


## True while the tracked or any active Make It Yours waits on its first step (the HUD lights the Menu and its Packs entry).
func pack_step_open() -> bool:
	if profile == null or not quest_log.is_active(QuestDefinitions.FIRST_DECK_EDIT):
		return false
	return not flag(StringName(QuestDefinitions.FIRST_PACK_FLAG))


## Fixes Nov 8 (owner): a gatekeeper can be fought right away, at any time; only the quests, the tracker and the map pins wait for Maren's
## send-off. Kept for the callers and tests: always true.
func gatekeeper_can_fight(_zone_id: String) -> bool:
	return true


## Overnight Nov 7-8, Part 1.2: a save that already has a gatekeeper quest (started, finished, or a gatekeeper beaten) counts as sent out,
## so it never loses its lines when the quests begin to wait for Maren.
func _migrate_gatekeepers_given() -> void:
	if profile == null or flag(StringName(PathDirection.FLAG)):
		return
	for zone_id: String in Gatekeepers.IDS:
		var main_id: String = QuestDefinitions.zone_main_id(zone_id)
		if quest_log.is_active(main_id) or quest_log.is_completed(main_id):  # Fixes Nov 8: a gatekeeper beaten early is not a send-off
			set_flag(StringName(PathDirection.FLAG))
			return


## Fixes Oct 25, Part 8: Maren has sent the hero to their own Path's zone - remember it, and track that zone's main line.
func take_path_direction() -> void:
	if profile == null:
		return
	set_flag(StringName(PathDirection.FLAG))
	# Overnight Nov 7-8, Part 1.2: this is the moment the four gatekeeper quests are given; the player's own Path's is tracked.
	offer_auto_quests()
	var own: String = PathDirection.own_main_quest(profile.primary_affinity)
	if quest_log.is_active(own):
		quest_log.track(own)
	EventBus.quest_changed.emit()
	save_game()


## Starts every auto-given quest whose prerequisite is met (town entry calls this).
func offer_auto_quests() -> void:
	if profile == null:
		return
	if profile.postgame_unlocked:
		close_zone_lines()  # a save from before Nov 5 that beat Primm with a zone line still open
	var tracked_before: String = quest_log.tracked_id()
	var started: Array[String] = []
	for quest: QuestData in QuestCatalog.all():
		if quest.auto_give and start_quest(quest.id, false):
			started.append(quest.id)
	# Overnight Nov 17 (the full playthrough and the late critic's #1): "Free the Four Zones" carries the castle's marker but only Brannoch
	# gives it; a hero who freed a zone without ever talking to him had no main quest at all with four lands free ("Nothing here right
	# now"). Once a zone is free the quest starts by itself (his lines still play when he is met).
	if completed_zone_count() > 0 and not flag(&"primm_defeated") and not quest_log.is_active(QuestDefinitions.FREE_ZONES) 			and not quest_log.is_completed(QuestDefinitions.FREE_ZONES) and start_quest(QuestDefinitions.FREE_ZONES, false):
		started.append(QuestDefinitions.FREE_ZONES)
		var was_tracked: QuestData = QuestCatalog.find(tracked_before)
		if was_tracked == null or not was_tracked.is_main() or not quest_log.is_active(tracked_before):
			tracked_before = QuestDefinitions.FREE_ZONES
	# A batch of new quests (the first time in town) tracks the first of them by order (the first zone line), not the last one started;
	# a quest the player was already following stays tracked.
	if started.size() == 1:
		EventBus.quest_notice.emit("New quest: %s" % QuestCatalog.find(started[0]).title, true)
	elif started.size() > 1:
		EventBus.quest_notice.emit("%d new quests in your Quest Log (%s)" % [started.size(), Keybinds.first_key(&"open_quests")], true)
	if not started.is_empty():
		var pick: String = started[0]
		for quest_id: String in started:
			if QuestCatalog.find(quest_id).is_main():
				pick = quest_id
				break
		# Fixes Oct 25, Part 8: the story opens on the player's own Path zone - its main line (the gatekeeper) is the one tracked
		# (Maren's first errand still leads when it starts in the same batch)
		var own: String = PathDirection.own_main_quest(profile.primary_affinity)
		if started.has(own):  # Fix pass Nov 7 (D3): the Path line leads; Maren's errands run beside it
			pick = own
			if tracked_before == QuestDefinitions.ARMORY or not quest_log.is_active(tracked_before):
				tracked_before = own
		quest_log.track(tracked_before if quest_log.is_active(tracked_before) else pick)
		# Overnight Nov 4-5, Part 1: the postgame's main line takes the tracker when it arrives (an old save reaching town after Primm).
		if started.has(QuestDefinitions.UNDER_THE_FOREST):
			quest_log.track(QuestDefinitions.UNDER_THE_FOREST)
		# Fable Nov 21 (Part 7.3): a quest that starts on its own (the follow-up "Under the Old Well" after Maren takes the key) becomes
		# the tracked quest, with a short toast: the tracker used to stay on whatever was tracked, which read as "nothing happened".
		if started.size() == 1 and started[0] != QuestDefinitions.FREE_ZONES and quest_log.is_active(started[0]) and quest_log.tracked_id() != started[0]:
			quest_log.track(started[0])
			EventBus.quest_notice.emit("Now tracking: %s" % QuestCatalog.find(started[0]).title, true)
		EventBus.quest_changed.emit()
		# Fixes Oct 25, Part 7: one banner for the batch - the tracked quest, and how many more joined the log
		var more: String = "" if started.size() == 1 else "+%d more in your Quest Log (%s)" % [started.size() - 1, Keybinds.first_key(&"open_quests")]
		var shown: String = quest_log.tracked_id() if started.has(quest_log.tracked_id()) else pick
		EventBus.quest_update.emit("start", shown, more)


## Completes any active quest whose objectives are all met and that needs no turn-in, and tells
## the HUD to redraw. Cheap; called whenever a flag, secret, counter, card or XP value changes.
func refresh_quests() -> void:
	if _refreshing_quests or profile == null:
		return
	_refreshing_quests = true
	var step_moved: bool = false
	# A finished quest can complete a step of another (a zone line's favour step), so settle until nothing moves (a few rounds at most).
	for _round: int in range(4):
		var state: UnlockState = unlock_state()
		for due: Array in quest_log.take_due_milestones(QuestCatalog.all(), state):
			_pay_milestone(due[0] as QuestData, int(due[1]))
		var updated: Array[String] = quest_log.take_updates(QuestCatalog.all(), state)
		if not updated.is_empty():
			# The tracker follows the quest that moved forward last (Oct 16: "defaults to the most recently updated quest"); Fix pass Nov 7:
			# a side quest's step never takes it from a main quest (`QuestLog.follow`).
			for updated_id: String in updated:
				quest_log.follow(updated_id)
			step_moved = true
		var finished: Array[String] = quest_log.auto_completable(QuestCatalog.all(), state)
		for quest_id: String in finished:
			complete_quest(quest_id)
		if finished.is_empty() and updated.is_empty():
			break
	_refreshing_quests = false
	if step_moved:
		save_game()  # Overnight Oct 18, Part 3: autosave after a quest step
	_note_step_moves()
	EventBus.quest_changed.emit()


## Fixes Oct 25, Part 7: the step each active quest stood at when last looked at (session only; a loaded save starts from where it is, so
## nothing is announced on load). A quest whose step moved on gets a "Quest updated" banner.
var _steps_seen: Dictionary = {}


## The quest's current step index, or the objective count once every step is met (ready to hand in).
func _step_mark(quest: QuestData) -> int:
	var state: UnlockState = unlock_state()
	return quest.objectives.size() if quest_log.all_objectives_met(quest, state) else quest_log.current_index(quest, state)


func _note_step_moves() -> void:
	for quest_id: String in quest_log.active.duplicate():
		var quest: QuestData = QuestCatalog.find(quest_id)
		if quest == null:
			continue
		var mark: int = _step_mark(quest)
		var parts: Array[String] = _part_labels(quest)
		if _steps_seen.has(quest_id) and mark > int(_steps_seen[quest_id]):
			EventBus.quest_update.emit("step", quest_id, "")
		elif _steps_seen.has(quest_id) and mark == int(_steps_seen[quest_id]) and _parts_seen.has(quest_id):
			# Overnight Nov 10-11 (Part 2.2, the wayfinding critic): a part of the step done (the bean planted, the bridge grown, one giver's
			# favour finished) is announced too - the critic planted the bean and grew the bridge and "nothing in the tracker changed"
			var done: Array[String] = []
			for label: String in _parts_seen[quest_id] as Array[String]:
				if not parts.has(label):
					done.append(label)
			if not done.is_empty() and parts.size() < (_parts_seen[quest_id] as Array[String]).size():
				EventBus.quest_update.emit("step", quest_id, "Done: %s" % " / ".join(done))
		_steps_seen[quest_id] = mark
		_parts_seen[quest_id] = parts


## The labels of the current step's parts still to do (session only, like `_steps_seen`); [] for a step without parts.
var _parts_seen: Dictionary = {}


func _part_labels(quest: QuestData) -> Array[String]:
	var result: Array[String] = []
	var state: UnlockState = unlock_state()
	var objective: QuestObjective = quest_log.current_objective(quest, state)
	if objective == null or objective.parts.is_empty():
		return result
	for target: Dictionary in objective.targets(state):
		var label: String = str(target.get("label", ""))
		if not label.is_empty():
			result.append(label)
	return result


## Completes an active quest and pays its rewards. Returns false if it was not active. A "Quest Complete" box (`RewardSummary`) is queued in
## `pending_popups` for the world scenes to show before any level-up popup the XP caused.
func complete_quest(quest_id: String) -> bool:
	var quest: QuestData = QuestCatalog.find(quest_id)
	if quest == null or not quest_log.is_active(quest_id):
		return false
	var before: UnlockDigest = UnlockDigest.capture(flags, profile.level if profile != null else 1, _startable_quests())
	if not quest_log.complete(quest_id):
		return false
	var summary: RewardSummary = RewardSummary.new()
	summary.kind = RewardSummary.Kind.QUEST
	summary.title = quest.title
	summary.subtitle = Villain.fill(quest.summary)
	if quest.reward_gold > 0:
		add_gold(quest.reward_gold)
		summary.gold = quest.reward_gold
	for item_id: String in quest.reward_item_ids:
		var item: ItemData = content.item(item_id)
		add_item(item)
		if item != null:
			summary.items.append(item)
	var cards: Array[CardData] = []
	for card_id: String in quest.reward_card_ids:
		var card: CardData = card_by_id(card_id)
		if card != null:
			cards.append(card)
	if not cards.is_empty():
		add_cards(cards)
		summary.cards.append_array(cards)
	for pack_id: String in quest.reward_pack_ids:
		if add_pack(pack_id):
			var pack: PackData = PackCatalog.find(pack_id)
			summary.add_pack(pack_id, pack.display_name if pack != null else pack_id)
	for equipment_id: String in quest.reward_equipment_ids:
		var piece: EquipmentData = content.equipment_piece(equipment_id)
		grant_equipment(piece)
		if piece != null:
			summary.equipment.append(piece)
	for flag_name: String in quest.reward_unlock_flags:
		flags[flag_name] = true
		if flag_name.begins_with("capital_insight_"):
			summary.unlocks.append("Insight into %s" % Villain.display_name())
	if quest_id == QuestDefinitions.ARMORY:
		_open_the_armory()  # Dec 8 (Part B3): no "All five equipment slots" line on the quest pop-up any more (the owner's cut)
	if quest.reward_xp > 0:
		summary.xp = quest.reward_xp
		var gained: Array[LevelData] = add_xp(quest.reward_xp)
		pending_level_ups.append_array(gained)
		for row: LevelData in gained:
			summary.levels_reached.append(row.level)
	summary.unlocks.append_array(UnlockDigest.capture(flags, profile.level if profile != null else 1, _startable_quests()).lines_since(before))
	pending_popups.append(summary)
	var rewards: String = quest.reward_summary()
	var suffix: String = ("  (" + rewards + ")") if not rewards.is_empty() else ""
	EventBus.quest_notice.emit("Quest complete: %s%s" % [quest.title, suffix], false)
	_steps_seen.erase(quest_id)
	EventBus.quest_update.emit("complete", quest_id, rewards)
	EventBus.quest_changed.emit()
	save_game()
	# A quest handed in may finish a step of another quest (the zone lines' "finish a favour" step): settle at once.
	refresh_quests()
	if quest_id == QuestDefinitions.ARMORY:
		offer_auto_quests()  # Oct 20, Part 4: the story's main quests appear the moment the armory quest is done
	return true


## Pays one objective's milestone reward (a quest line's gatekeeper pack, its midpoint gear) with a toast and a reward box.
func _pay_milestone(quest: QuestData, index: int) -> void:
	var reward: QuestReward = quest.objectives[index].milestone
	if reward == null or reward.is_empty():
		return
	var summary: RewardSummary = RewardSummary.new()
	summary.kind = RewardSummary.Kind.QUEST_STEP
	summary.title = quest.title
	summary.subtitle = "Step done: %s" % quest.objectives[index].text
	pay_quest_reward(reward, summary)
	pending_popups.append(summary)
	EventBus.quest_notice.emit("%s: %s" % [quest.title, reward.summary()], false)
	save_game()


## Pays a reward bundle into the save and records it on `summary` (null = no box). Shared by quest milestones and anything else that pays a QuestReward.
func pay_quest_reward(reward: QuestReward, summary: RewardSummary = null) -> void:
	if reward.gold > 0:
		add_gold(reward.gold)
		if summary != null:
			summary.gold += reward.gold
	for item_id: String in reward.item_ids:
		var item: ItemData = content.item(item_id)
		add_item(item)
		if item != null and summary != null:
			summary.items.append(item)
	var cards: Array[CardData] = []
	for card_id: String in reward.card_ids:
		var card: CardData = card_by_id(card_id)
		if card != null:
			cards.append(card)
	if not cards.is_empty():
		add_cards(cards)
		if summary != null:
			summary.cards.append_array(cards)
	for pack_id: String in reward.pack_ids:
		if add_pack(pack_id) and summary != null:
			var pack: PackData = PackCatalog.find(pack_id)
			summary.add_pack(pack_id, pack.display_name if pack != null else pack_id)
	for equipment_id: String in reward.equipment_ids:
		var piece: EquipmentData = content.equipment_piece(equipment_id)
		grant_equipment(piece)
		if piece != null and summary != null:
			summary.equipment.append(piece)
	for flag_name: String in reward.unlock_flags:
		flags[flag_name] = true
	if reward.xp > 0:
		var gained: Array[LevelData] = add_xp(reward.xp)
		pending_level_ups.append_array(gained)
		if summary != null:
			summary.xp += reward.xp
			for row: LevelData in gained:
				summary.levels_reached.append(row.level)


## Quest id -> title for every quest that could be started right now (the "what this opened up" diff of a finished quest).
func _startable_quests() -> Dictionary:
	var result: Dictionary = {}
	if profile == null:
		return result
	var state: UnlockState = unlock_state()
	for quest: QuestData in QuestCatalog.all():
		if quest_log.can_start(quest, state):
			result[quest.id] = quest.title
	return result


## Turn-in at an NPC: completes the quest if it is ready. Returns true on success.
func turn_in_quest(quest_id: String) -> bool:
	var quest: QuestData = QuestCatalog.find(quest_id)
	if quest == null or not quest_log.is_ready_to_turn_in(quest, unlock_state()):
		return false
	return complete_quest(quest_id)


## Quests this NPC (display name) can currently offer, and quests ready to be handed in to them.
func quests_offered_by(npc_name: String) -> Array[QuestData]:
	var result: Array[QuestData] = []
	var state: UnlockState = unlock_state()
	for quest: QuestData in QuestCatalog.all():
		if quest.giver_npc == npc_name and quest_log.can_start(quest, state):
			result.append(quest)
	return result


func quests_ready_for(npc_name: String) -> Array[QuestData]:
	var result: Array[QuestData] = []
	var state: UnlockState = unlock_state()
	for quest: QuestData in QuestCatalog.all():
		if quest.turn_in_npc == npc_name and quest_log.is_ready_to_turn_in(quest, state):
			result.append(quest)
	return result


## Overnight Nov 4-5, Part 1: the active quests this NPC gave or takes back, NEWEST first - an NPC speaks to the step of
## the quest the player picked up last (Old Man Mountain's shake errand, not the old "Spot Gary" one).
func quests_active_for(npc_name: String) -> Array[QuestData]:
	var result: Array[QuestData] = []
	for i: int in range(quest_log.active.size() - 1, -1, -1):
		var quest: QuestData = QuestCatalog.find(str(quest_log.active[i]))
		if quest != null and (quest.giver_npc == npc_name or quest.turn_in_npc == npc_name):
			result.append(quest)
	return result

# ---- Map fog of war (brief 6, Part C) ----------------------------------------------------

## Saved fog per area id (zone ids, plus "town" and "start"): `FogOfWar.to_dict()` each.
var map_fog: Dictionary = {}
## The live `FogOfWar` objects of areas visited this session (written back into `map_fog` on save).
var _fog_live: Dictionary = {}


## The fog of war of an area, restored from the save the first time it is asked for.
func fog_for(area_id: String, bounds: Rect2) -> FogOfWar:
	if not _fog_live.has(area_id):
		_fog_live[area_id] = FogOfWar.from_dict(map_fog.get(area_id, {}) as Dictionary, bounds)
	return _fog_live[area_id] as FogOfWar


func _fog_to_dict() -> Dictionary:
	for area_id: Variant in _fog_live.keys():
		map_fog[str(area_id)] = (_fog_live[area_id] as FogOfWar).to_dict()
	return map_fog


# ---- Zones (brief 5: the D.N.A.) ----------------------------------------------------------

const DNA_SCENE: String = "res://scenes/dna_zone.tscn"  # kept for older callers; the zone scene comes from ZoneDef.scene_path
const ZONE_LOG_LIMIT: int = 40

## The current zone visit (null in town). Holds the HP that persists across the whole visit.
var zone_run: ZoneRun
## Set when the zone scene (re)loads after a battle/minigame, read once by it: {} when nothing.
var pending_zone_result: Dictionary = {}
## Every paperwork fee ever charged ("log it") - newest last, saved with the campaign.
var zone_log: Array[String] = []
## Pack rewards from beating Primm, announced once when the hero is back in the Capital after the ending.
var pending_ending_packs: Array[String] = []
## Fable Nov 21 (Part 5.5): the same packs by id (one entry per pack), for the reward box the Capital shows after the ending.
var pending_ending_pack_ids: Array[String] = []


func in_zone() -> bool:
	return zone_run != null


## The run that item use and healing apply to: the dungeon run, else the zone visit's HP.
func hp_run() -> DungeonRun:
	if in_dungeon():
		return run
	return zone_run.run if zone_run != null else null


## Entering from town: a brand-new visit, always at full HP (town heals fully).
func enter_dna() -> void:
	enter_zone(DnaZone.ID)


## Entering any zone (`ZoneDefs`) from town: a brand-new visit, always at full HP.
func enter_zone(zone_id: String) -> void:
	begin_zone_visit(zone_id)
	# Walking back out puts the hero at this zone's entrance in town (read once by TownScene).
	pending_zone_id = zone_id
	pending_zone_result = {}
	SceneManager.change_scene(ZoneDefs.get_def(zone_id).scene_path)


# ---- The Beefcake Rift Express (brief 10b) ----------------------------------------------------------------------------

## Set just before a rift trip: the next scene puts the hero at that scene's Rift Station instead of its usual spawn (read once).
var arrive_at_station: bool = false
## Nov 25 night (Part A.2): set when a Shuffle House draft sends the player back to Crosspath (a fight of a table draft, the end of a
## dungeon draft, a cash-out, a loss): the town puts the hero on the house's doorstep, facing out (read once by TownScene).
var arrive_at_shuffle_house: bool = false


## Nov 25 night (Part D.2): the seed of the Shattered Gallery's Silver Reserve offer for this run (the run object lives for one walk
## through the dungeon, and a dungeon run is never saved, so the three boons stay the same however often the map reopens).
func silver_seed() -> int:
	return int(run.get_instance_id() & 0x7fffffff) if run != null else 0


## A Shuffle House draft (not one of Trey's zone drafts) is about to go back to Crosspath: arrive at its door.
func _back_to_shuffle_house(challenge_id: String) -> void:
	if not DraftChallenges.is_zone(challenge_id):
		arrive_at_shuffle_house = true


func fast_travel_unlocked(station_id: String) -> bool:
	return FastTravel.is_unlocked(flags, station_id)


## Reaching a zone's town unlocks its station. Returns true the first time (the caller toasts it).
func unlock_fast_travel(station_id: String) -> bool:
	if not FastTravel.unlock(flags, station_id):
		return false
	save_game()
	return true


## Rips the hero to another station: to the town, or into a fresh visit of a zone (full HP, the visit's enemies are back, like walking
## in from town). Does nothing for a station that is not unlocked.
func fast_travel_to(destination: String) -> bool:
	if not FastTravel.is_unlocked(flags, destination):
		return false
	arrive_at_station = true
	pending_zone_result = {}
	if destination == FastTravel.TOWN:
		zone_run = null
		pending_zone_id = ""
		save_game()
		SceneManager.go_to_town()
		return true
	if destination == FastTravel.FOREST:
		zone_run = null
		save_game()
		SceneManager.go_to_start_area()
		return true
	begin_zone_visit(destination)
	save_game()
	SceneManager.change_scene(ZoneDefs.get_def(destination).scene_path)
	return true


## Starts a visit to `zone_id` (full HP). The Capital's broken-service debuffs (`CapitalDebuffs`) join the visit's modifiers
## here, so they apply to every duel and to the zone HP (Famine lowers max HP).
func begin_zone_visit(zone_id: String) -> ZoneRun:
	zone_run = ZoneRun.enter(zone_id, profile, deck)
	if Gatekeepers.has(zone_id) and not flag(Gatekeepers.entered_flag(zone_id)):
		set_flag(Gatekeepers.entered_flag(zone_id))
	# Overnight Oct 30-31 (mid-game critic #6): inside a zone the tracker and the goal pointer follow that zone's own main line (while it is
	# open), not a town errand pointing back at the exit ("Go to Crosspath" in every zone).
	var zone_main: String = QuestDefinitions.zone_main_id(zone_id)
	if zone_main != "" and quest_log.is_active(zone_main) and quest_log.tracked_id() != zone_main and quest_log.track(zone_main):
		EventBus.quest_changed.emit()
	if zone_id == CapitalZone.ID:
		var debuffs: ModifierSource = CapitalDebuffs.player_source(flags, content)
		if debuffs != null:
			zone_run.run.dungeon_sources.append(debuffs)
			zone_run.run.hp = zone_run.run.max_hp()
	return zone_run


## Overnight Oct 31 - Nov 1 (wish list, "three HP numbers"): the banner shown on arriving in a zone whose max HP is not the hero's usual
## (the Capital's Famine...), naming the rules that change it; "" when the pool is the usual one or the banner was shown this visit.
var _hp_notice_run: ZoneRun = null


## The hero's max HP outside any zone rule: the level's base plus their gear and items (those go everywhere). Only a zone's own rules
## make "here" different (the HUD said "-7 here" for the postgame critic's Glass Jaw Gauntlets and Crown of Mild Hubris).
func usual_max_hp() -> int:
	if profile == null:
		return 1
	return maxi(1, profile.base_max_hp() + ModifierPipeline.build(profile, null, [] as Array[ModifierSource]).sum(Modifier.Kind.MAX_HP))


func hp_pool_notice() -> String:
	if zone_run == null or profile == null or zone_run == _hp_notice_run:
		return ""
	var usual: int = usual_max_hp()
	if zone_run.max_hp() == usual:
		return ""
	_hp_notice_run = zone_run  # once per visit (the zone scene reloads after each battle)
	var reasons: Array[String] = []
	for source: ModifierSource in zone_run.run.dungeon_sources:
		for modifier: Modifier in source.modifiers:
			if modifier.kind == Modifier.Kind.MAX_HP and modifier.value != 0:
				reasons.append("%+d %s" % [modifier.value, modifier.label if modifier.label != "" else source.source_name])
	return "Max HP here: %d (your usual %d%s)" % [zone_run.max_hp(), usual, "; " + ", ".join(reasons) if not reasons.is_empty() else ""]


## Overnight Oct 31 - Nov 1 (mid-game critic #7: "freeing a zone changes nothing you can see"): the banner on arriving in a zone you
## freed, once per visit; "" otherwise.
var _freed_notice_run: ZoneRun = null


func freed_zone_notice() -> String:
	if zone_run == null or zone_run == _freed_notice_run or not is_zone_completed(zone_run.zone_id) or zone_run.zone_id == CapitalZone.ID:
		return ""
	_freed_notice_run = zone_run
	var def: ZoneDef = ZoneDefs.get_def(zone_run.zone_id)
	return "%s is free. Its people have new things to say - and the dungeons still pay gold and XP." % (def.display_name if def != null else "This zone")


## The def of the zone the player is visiting (the D.N.A. when not in a zone).
func zone_def() -> ZoneDef:
	return ZoneDefs.current()


## Brief 11: the central town is always a full heal. The town has no HP of its own, so arriving ends any zone visit (the next visit starts at
## full HP) and tops up any run that is somehow still open. Called by the town scene whenever the hero is in town, however they got there
## (walking out of a zone, the Rift Express, waking up after a loss).
func arrive_in_town() -> void:
	zone_run = null
	if run != null:
		run.hp = run.max_hp()


## Walking back out to town. Town is a full heal, so the visit simply ends.
func leave_zone() -> void:
	zone_run = null
	pending_zone_result = {}
	SceneManager.go_to_town()


## Anything worth logging in a zone (falls, fees...): newest last, saved with the campaign.
func log_zone_event(line: String) -> void:
	log_paperwork_fee(line)


func log_paperwork_fee(line: String) -> void:
	zone_log.append(line)
	while zone_log.size() > ZONE_LOG_LIMIT:
		zone_log.remove_at(0)


## Carried to the hub at 0 HP: full HP again, pay the paperwork fee, log it. Returns the fee.
func zone_wake_at_hub(cause: String) -> int:
	if zone_run == null:
		return 0
	var fee: int = zone_run.wake_at_hub(gold, cause)
	if fee > 0:
		spend_gold(fee)
	log_paperwork_fee("%s waived - %s" % [zone_def().fee_label, cause])  # Fix pass Nov 7 (D1): no fee
	counters["paperwork_fees_paid"] = int(counters.get("paperwork_fees_paid", 0)) + fee
	zone_run.has_return_position = false
	save_game()
	return fee


## A duel against a roaming zone enemy: the player's real deck at the zone's persistent HP.
func make_zone_battle(enemy_type: String, enemy_instance_id: String) -> BattleContext:
	ensure_game()
	var zone_id: String = zone_def().id
	var data: ZoneEnemyInfo = ZoneEnemies.info(zone_id, enemy_type)
	var options: GameOptions = GameOptions.new()
	options.first_player = -1
	options.rng_seed = rng.randi() % 1000000 + 1
	var game: GameState = GameState.new(options)
	var buffs: Array[ModifierSource] = []
	if zone_run != null:
		buffs = zone_run.run.dungeon_sources
	var zone_source: ModifierSource = ZoneEffects.source_for(zone_id)
	if zone_source != null:
		buffs = buffs.duplicate()
		buffs.append(zone_source)
	# Rebalance Part E: the roamer's player-side encounter rules (the enemy side is on its seat already).
	var encounter_key: String = EncounterModifiers.zone_key(zone_id, enemy_type)
	var player_side_rules: ModifierSource = EncounterModifiers.player_source(encounter_key)
	if player_side_rules != null:
		buffs = buffs.duplicate()
		buffs.append(player_side_rules)
	var player: PlayerSetup = PlayerSetup.create(deck, profile, buffs, "You")
	if zone_run != null:
		player.starting_hp = zone_run.hp
	game.add_player(player)
	var zone_enemy: PlayerSetup = ZoneEnemies.enemy_setup(content, zone_id, enemy_type, is_zone_completed(zone_id))  # Oct 23: freed zones spar with two Paths
	# Dec 9 night (Part A1): a zone's roaming enemies are Caught Unprepared too, until the first zone is freed (Dec 8 had them at full strength)
	ZoneOrderEase.ease_seat(zone_enemy, zone_id, completed_zone_count(), is_zone_completed(zone_id))
	if zone_source != null:
		zone_enemy.modifiers.add_source(zone_source)
	var empowered: bool = zone_id == CapitalZone.ID and zone_empower_next
	if zone_id == CapitalZone.ID:
		_add_capital_enemy_rules(zone_enemy, zone_empower_next)
	zone_empower_next = false
	game.add_player(zone_enemy)
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(ZoneEnemies.personality(content, zone_id, enemy_type), AIPlayer.Skill.ELITE if EncounterCatalog.ZONE_ELITES.has(enemy_type) else AIPlayer.Skill.NORMAL, data.display_name)
	context.enemy_name = data.display_name
	context.zone_id = zone_id
	context.zone_battle = true
	context.board_key = _zone_board_key(zone_id, enemy_type)
	context.zone_enemy_id = enemy_instance_id
	context.zone_enemy_type = enemy_type
	context.encounter_rules = EncounterModifiers.rules(encounter_key)
	context.rule_badges = RuleBadges.for_zone(zone_id)
	if zone_run != null:
		context.rule_badges.append_array(RuleBadges.for_boons(zone_run.run.dungeon_sources))
	if zone_id == CapitalZone.ID:
		context.rule_badges.append_array(RuleBadges.for_capital(flags))
	context.rule_badges.append_array(RuleBadges.for_encounter(context.encounter_rules))
	_append_badge(context, ZoneOrderEase.badge(zone_id, completed_zone_count(), is_zone_completed(zone_id)))  # Dec 9 night (Part A1)
	if is_zone_completed(zone_id) and not ZoneEnemies.freed_recipe(zone_id, enemy_type).is_empty():
		# a freed zone's friendly rematch: a two-Path deck and more HP (it had only the zone's toast)
		var rematch: RuleBadges.Badge = RuleBadges.special("Friendly Rematch", "The zone is free and this is sparring: your opponent plays a two-Path deck and has %d more HP." % ZoneEnemies.FREED_HP_BONUS, "lorc/crossed-swords", [] as Array[Modifier])
		context.rule_badges.append(rematch)
	# Fable Nov 15 (Part 4): the rules applied in code are shown too - a rift's empowering
	if empowered:
		context.rule_badges.append(CapitalRifts.empower_badge())
		context.rift_empowered = true
	context.gold_reward = data.gold_reward
	context.xp_reward = data.xp_reward
	return context


## Oct 21: Vivienne Quota's rematch by the Transit Yards' energy wheels (she fled the Gainlands; Rollo's quest done). A zone duel in every
## way (the Capital's broken services, HP carried, waking in the Crease on a loss) against her own deck and rules (Lieutenants).
func start_quota_yards_battle() -> void:
	start_battle(make_quota_yards_battle())


func make_quota_yards_battle() -> BattleContext:
	ensure_game()
	var options: GameOptions = GameOptions.new()
	options.first_player = -1
	options.rng_seed = rng.randi() % 1000000 + 1
	var game: GameState = GameState.new(options)
	var buffs: Array[ModifierSource] = []
	if zone_run != null:
		buffs = zone_run.run.dungeon_sources.duplicate()
	var player_side_rules: ModifierSource = EncounterModifiers.player_source(Lieutenants.YARDS_RULES_KEY)
	if player_side_rules != null:
		buffs.append(player_side_rules)
	var player: PlayerSetup = PlayerSetup.create(deck, profile, buffs, "You")
	if zone_run != null:
		player.starting_hp = zone_run.hp
	game.add_player(player)
	var enemy: PlayerSetup = Lieutenants.yards_setup(content)
	_add_capital_enemy_rules(enemy, false)
	game.add_player(enemy)
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(ZoneDecks.personality(content, Lieutenants.YARDS_AI), AIPlayer.Skill.ELITE, Lieutenants.foe_name(Lieutenants.QUOTA))
	context.enemy_name = Lieutenants.foe_name(Lieutenants.QUOTA)
	context.zone_id = CapitalZone.ID
	context.zone_battle = true
	context.board_key = "lieutenant:quota"  # Batch 11 (Nov 2): her own board, the Transit Yards (BB-LIEUTENANT-QUOTA)
	context.zone_enemy_id = Lieutenants.YARDS_SPOT
	context.zone_enemy_type = Lieutenants.YARDS_SPOT
	context.encounter_rules = EncounterModifiers.rules(Lieutenants.YARDS_RULES_KEY)
	context.rule_badges = RuleBadges.for_capital(flags)
	if zone_run != null:
		context.rule_badges.append_array(RuleBadges.for_boons(zone_run.run.dungeon_sources))  # Fable Nov 15 (Part 4)
	context.rule_badges.append_array(RuleBadges.for_encounter(context.encounter_rules))
	context.gold_reward = Lieutenants.YARDS_GOLD
	context.xp_reward = Lieutenants.YARDS_XP
	return context


## The battleboard key of an overworld duel: the zone's board, or in the Capital the one outside the walls (Captain Spotless's exam, or before the
## hero has gone through the gate) and the one inside.
func _zone_board_key(zone_id: String, enemy_type: String) -> String:
	if zone_id == CapitalZone.ID:
		# Fix pass Nov 7 (Part 5, C4 F11): the gate exam is fought at the white-and-gold gate - the gilded board, not the outskirts' wasteland
		return "capital:in" if flag(CapitalZone.FLAG_INSIDE) or enemy_type == CapitalEnemies.SPOTLESS else "capital:out"
	return "zone:%s" % zone_id


func start_zone_battle(enemy_type: String, enemy_instance_id: String) -> void:
	start_battle(make_zone_battle(enemy_type, enemy_instance_id))


## Set by the Capital scene just before a battle: the enemy stood near an unsealed rift, so it fights empowered
## (`CapitalRifts.EMPOWER_HP` more HP and +1/+1 on its units). Read and cleared by `make_zone_battle`.
var zone_empower_next: bool = false


## The Capital's rules for the enemy's side: the Necrocrat debuff (its units may return from the graveyard) and a rift's empowering.
func _add_capital_enemy_rules(enemy: PlayerSetup, empowered: bool) -> void:
	var rules: ModifierSource = CapitalDebuffs.enemy_source(flags, content)
	if rules != null:
		enemy.modifiers.add_source(rules)
	if empowered:
		enemy.modifiers.add_source(CardBuilder.modifier_source(CapitalRifts.EMPOWER_NAME, ModifierSource.SourceKind.ZONE, [CapitalRifts.empower_modifier()] as Array[Modifier]))
		enemy.starting_hp += CapitalRifts.EMPOWER_HP


## Captain Spotless's entry examination: the CHALLENGING card battle that opens the Capital's gate.
func start_gate_battle() -> void:
	start_zone_battle(CapitalEnemies.SPOTLESS, CapitalEnemies.SPOTLESS)


## After a zone duel: HP carries over (no post-battle heal). A win removes that enemy for the rest
## of the visit and pays a small reward; a loss (0 HP) wakes the player at the hub, minus the fee.
func _complete_zone_battle(context: BattleContext) -> void:
	resolve_zone_battle(context)
	SceneManager.change_scene(zone_def().scene_path)


# ---- Crosspath outskirts roamers (Playtest v0.4.0, Part D) ----------------------------------------------------------------------

## Set by `_complete_town_battle`, read once by `TownScene` to show the toast (and a level-up); {} otherwise.
var pending_town_result: Dictionary = {}


## The game clock (`counters`, so it saves with the rest) of the moment a roamer was beaten: it is back after `TownEnemies.RESPAWN_SECONDS`.
func town_roamer_is_down(instance_id: String) -> bool:
	var beaten: int = counter("town_roamer_beaten:%s" % instance_id)
	return beaten > 0 and Time.get_unix_time_from_system() - beaten < TownEnemies.RESPAWN_SECONDS


func start_town_battle(enemy_type: String, instance_id: String) -> void:
	start_battle(make_town_battle(enemy_type, instance_id))


## A duel against a Crosspath outskirts roamer: the real deck and profile at full HP (the town has no HP pool of its own).
func make_town_battle(enemy_type: String, instance_id: String) -> BattleContext:
	ensure_game()
	var data: ZoneEnemyInfo = TownEnemies.info(enemy_type)
	var options: GameOptions = GameOptions.new()
	options.first_player = -1
	options.rng_seed = rng.randi() % 1000000 + 1
	var game: GameState = GameState.new(options)
	var encounter_key: String = EncounterModifiers.zone_key(TownEnemies.ZONE_KEY, enemy_type)
	var buffs: Array[ModifierSource] = []
	var player_side_rules: ModifierSource = EncounterModifiers.player_source(encounter_key)
	if player_side_rules != null:
		buffs.append(player_side_rules)
	game.add_player(PlayerSetup.create(deck, profile, buffs, "You"))
	game.add_player(TownEnemies.enemy_setup(content, enemy_type))
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(TownEnemies.personality(content, enemy_type), AIPlayer.Skill.NORMAL)
	context.enemy_name = data.display_name
	context.enemy_icon = "lorc/wolf-head" if enemy_type == TownEnemies.HOUND else ("delapouite/paper-clip" if enemy_type == TownEnemies.CLERK else "delapouite/trash-can")
	context.board_key = "town"
	context.town_roamer_id = instance_id
	context.town_roamer_type = enemy_type
	context.encounter_rules = EncounterModifiers.rules(encounter_key)
	context.rule_badges = RuleBadges.for_encounter(context.encounter_rules)
	context.gold_reward = data.gold_reward
	context.xp_reward = data.xp_reward
	return context


## The state changes of a finished outskirts duel (no scene change, so tests can run it): a win pays gold and XP, counts for the
## armory quest and puts the roamer down for a while; a loss costs nothing but the walk back (the town is a full heal).
## Nov 18 evening (Part 3.2): a win over one of the area's ordinary roamers moves its "defeat three" quest, only while that quest is active
## (so it starts at 0/3 when taken, whatever was beaten before).
func note_defeat_three(zone_id: String, enemy_type: String, instance_id: String) -> void:
	var spec: Dictionary = ZoneQuestDefinitions.defeat_three_for(zone_id)
	if spec.is_empty() or not quest_log.is_active(str(spec["id"])):
		return
	if ZoneQuestDefinitions.is_ordinary(zone_id, enemy_type, instance_id):
		bump_counter(ZoneQuestDefinitions.defeat_three_counter(zone_id))


func resolve_town_battle(context: BattleContext) -> Dictionary:
	var result: Dictionary = {"kind": "roamer", "won": context.won, "enemy": context.enemy_name}
	if context.won:
		var repeat: bool = counters.has("town_roamer_beaten:%s" % context.town_roamer_id)  # Nov 3-4, Part B9: beaten before
		counters["town_roamer_beaten:%s" % context.town_roamer_id] = int(Time.get_unix_time_from_system())
		var gold: int = Economy.fight_gold(context.gold_reward, repeat)
		add_gold(gold)
		result["gold"] = gold
		result["levels_gained"] = add_xp(context.xp_reward)
		result["xp"] = context.xp_reward
		bump_counter("town_roamers_defeated")
		note_defeat_three("town", context.town_roamer_type, context.town_roamer_id)
		note_duel_won()
	pending_town_result = result
	save_game()
	return result


# ---- The store room ghosts (Oct 20, Part 4) -----------------------------------------------------------------------

## Read once by the town after the store room fight: {won, gold, xp, levels_gained} ({} when nothing).
var pending_storeroom_result: Dictionary = {}


func start_storeroom_battle() -> void:
	start_battle(make_storeroom_battle())


## The duel at the store room door beside Tilly Tonic's shop: the real deck at full HP on the town board against the three ghosts, whose
## one-sided rule ("Haunted Inventory") adds a 1/1 Ghost token at the start of each of their turns.
func make_storeroom_battle() -> BattleContext:
	ensure_game()
	var options: GameOptions = GameOptions.new()
	options.first_player = -1
	options.rng_seed = rng.randi() % 1000000 + 1
	var game: GameState = GameState.new(options)
	var buffs: Array[ModifierSource] = []
	var player_side_rules: ModifierSource = EncounterModifiers.player_source(StoreroomGhosts.RULES_KEY)
	if player_side_rules != null:
		buffs.append(player_side_rules)
	game.add_player(PlayerSetup.create(deck, profile, buffs, "You"))
	game.add_player(StoreroomGhosts.enemy_setup(content))
	game.start()
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(ZoneDecks.personality(content, StoreroomGhosts.AI_NAME), AIPlayer.Skill.NORMAL, StoreroomGhosts.ENEMY_NAME)
	context.enemy_name = StoreroomGhosts.ENEMY_NAME
	context.enemy_icon = "lorc/ghost"
	context.board_key = StoreroomGhosts.BOARD_KEY
	context.storeroom_battle = true
	context.encounter_rules = EncounterModifiers.rules(StoreroomGhosts.RULES_KEY)
	context.rule_badges = RuleBadges.for_encounter(context.encounter_rules)
	context.gold_reward = StoreroomGhosts.GOLD
	context.xp_reward = StoreroomGhosts.XP
	return context


## A finished store room fight (no scene change, so tests can run it): a win clears the room for good (the quest step), pays its gold
## and XP and counts as a won fight; a loss changes nothing - the ghosts are still there, the door still rattles.
func resolve_storeroom_battle(context: BattleContext) -> Dictionary:
	var result: Dictionary = {"kind": "storeroom", "won": context.won}
	if context.won:
		var first: bool = not flag(StoreroomGhosts.FLAG_CLEARED)
		set_flag(StoreroomGhosts.FLAG_CLEARED)
		if first:
			add_gold(context.gold_reward)
			result["gold"] = context.gold_reward
			result["levels_gained"] = add_xp(context.xp_reward)
			result["xp"] = context.xp_reward
		note_duel_won()
		refresh_quests()
	pending_storeroom_result = result
	save_game()
	return result


func _complete_town_battle(context: BattleContext) -> void:
	resolve_town_battle(context)
	SceneManager.go_to_town()


## The state changes of a finished zone duel (no scene change, so tests can run it).
func resolve_zone_battle(context: BattleContext) -> Dictionary:
	var result: Dictionary = {"kind": "battle", "won": context.won, "enemy": context.enemy_name}
	if zone_run == null:
		zone_run = ZoneRun.enter(DnaZone.ID, profile, deck)
	zone_run.finish_battle(context.game)
	if context.won:
		zone_run.mark_defeated(context.zone_enemy_id)
		# Fable Nov 12 (Part 2.7): the roamer placed by a zone's entrance is beaten once per save, not on every entry (the others return each visit).
		if context.zone_enemy_id == "exit_roamer":
			set_flag(StringName("exit_roamer_beaten_%s" % zone_run.zone_id))
		# Fix pass Nov 4 (Part 1.6): a foe that blocks the way sets its flag now; the scene moves it aside from the flag.
		var blocker_flag: StringName = BossBlockers.flag_for(zone_run.zone_id, str(context.zone_enemy_id))
		if blocker_flag != &"" and not flag(blocker_flag):
			set_flag(blocker_flag)
		# Overnight Nov 3-4, Part B9: a spot beaten before pays the repeat rate (grinding buys cards at a reasonable pace)
		var won_key: String = "roamer_won:%s:%s" % [zone_run.zone_id, str(context.zone_enemy_id)]
		var gold: int = Economy.fight_gold(context.gold_reward, counter(won_key) > 0, ProgressionModel.level_for("zone:%s" % zone_run.zone_id, 1))
		bump_counter(won_key)
		add_gold(gold)
		result["gold"] = gold
		result["repeat"] = counter(won_key) > 1
		result["levels_gained"] = add_xp(context.xp_reward)
		result["xp"] = context.xp_reward
		bump_counter("zone_enemies_defeated")
		if zone_run.zone_id == DnaZone.ID and DnaZone.is_west_wing(str(context.zone_enemy_id)):
			bump_counter(DnaZone.COUNTER_WEST_WING)  # Nov 18 day (Part 4.4): Kyle's "Hall Monitor"
		note_defeat_three(zone_run.zone_id, str(context.zone_enemy_type), str(context.zone_enemy_id))
		note_duel_won()
		if zone_def().counter_enemies != "zone_enemies_defeated":
			bump_counter(zone_def().counter_enemies)
		if zone_def().id == CapitalZone.ID and context.zone_enemy_type == CapitalEnemies.SPOTLESS:
			set_flag(CapitalZone.FLAG_GATE_OPEN)
			set_flag(CapitalZone.FLAG_INSIDE)
			result["gate_opened"] = true
		if context.zone_enemy_type == Lieutenants.YARDS_SPOT:
			set_flag(&"quota_beaten")
			result["quota_yards"] = true
	if zone_run.is_down() or not context.won:
		var fee: int = zone_wake_at_hub("beaten by a %s" % context.enemy_name)
		result["woke_at_hub"] = true
		result["fee"] = fee
	pending_zone_result = result
	save_game()
	return result


# ---- Mini dungeon (brief 5, Part E) -------------------------------------------------------

## True while a run on `MiniDungeon`'s map is going (so the shared dungeon screens know to return
## to the zone instead of town).
var mini_active: bool = false
## True while inside a zone's main (final) dungeon (the Test Kitchen, the House of Gains, ...). Part E.
var main_dungeon_active: bool = false
## The dungeon being run, as a `MainDungeons` key: the zone id of a final dungeon ("beefcake"), the dungeon ID of a side dungeon ("S-BEEF"). "" in the Forgotten Cave.
var dungeon_key: String = ""
## True while the town's side dungeon (the Forgotten Vault) is running: no zone visit, full HP, and the party is carried back to the town.
var town_side_active: bool = false
## Node ids whose "after" story has been shown in the current dungeon run (so it plays once).
var dungeon_story_seen: Array[int] = []
## Playtest v0.4.0 Part F: the rules brief shown once when a dungeon run starts (the node map resets it with the run).
var dungeon_rules_intro_seen: bool = false
## Brief 10: the phase of the final boss being fought (0-2), whether the next phase is waiting to start (the map plays the scene
## between phases, then starts it) and whether the freed leaders' boons have been given for this run.
var boss_phase: int = 0
var boss_phase_pending: bool = false
var boss_boons_given: bool = false


## Entering the final boss's chamber: who stands with you (the leaders whose castle rooms this run has won: `CastleAllies`). Fable Nov 21
## castle: nothing is handed out here any more (the freed leaders' passive boons are gone).
func begin_primm_fight() -> Array[String]:
	boss_boons_given = true
	return PrimmBoss.leader_lines(run)


## Fable Nov 12c (A9): a loss to the final boss, in any phase, may be fought again on the spot. True for a lost duel of his in a live
## castle run.
func can_retry_primm(context: BattleContext) -> bool:
	return context != null and not context.won and context.boss_phase >= 0 and not context.practice and not context.dev_battle and run != null and main_dungeon_active and dungeon_map != null and dungeon_map.boss() != null


## "Fight Primm again": the run goes back to the moment the hero walked into his room - Phase 1, full HP, the freed leaders' boons (given
## once per run, so they are neither lost nor doubled). The castle's earlier rooms stay cleared. False when there is nothing to retry.
func prepare_primm_retry(context: BattleContext) -> bool:
	if not can_retry_primm(context):
		return false
	pending_battle = null
	feats.watcher.detach()
	flush_feat_toasts()
	run.failed = false
	boss_phase = 0
	boss_phase_pending = false
	begin_primm_fight()
	run.hp = run.max_hp()
	save_game()
	return true


func retry_primm_fight(context: BattleContext) -> void:
	end_item_battle()
	if prepare_primm_retry(context):
		start_battle(make_dungeon_battle(dungeon_map.boss()))


const FIRST_BOSS_PRIZE_TITLE: String = "First boss prize"
const FIRST_BOSS_PRIZE_NOTE: String = "A boss pays better: every card here is Uncommon or better, and one is Epic."


## Dec 31 (Part E, the first hour): a lost first duel (the Scavenger's Den, the tutorial fight) can be fought again on the spot.
## True for that duel, lost, in a live cave run. Every other cave fight keeps the Nov 7 rule (the cave starts over).
func can_retry_first_duel(context: BattleContext) -> bool:
	return context != null and not context.won and context.tutorial and not context.practice and not context.dev_battle and not context.is_boss \
		and run != null and dungeon_map != null and not main_dungeon_active and not mini_active and dungeon_map.node(context.node_id) != null


## "Try again": the same duel from its first turn, the hero at full HP, the teaching hand dealt again. Nothing was won or lost
## in between. False when there is nothing to retry.
func prepare_first_duel_retry(context: BattleContext) -> bool:
	if not can_retry_first_duel(context):
		return false
	pending_battle = null
	feats.watcher.detach()
	flush_feat_toasts()
	run.failed = false
	run.hp = run.max_hp()
	bump_counter(FIRST_DUEL_RETRIES)
	return true


const FIRST_DUEL_RETRIES: String = "first_duel_retries"


func retry_first_duel(context: BattleContext) -> void:
	end_item_battle()
	var node: DungeonMap.MapNode = dungeon_map.node(context.node_id) if context != null and dungeon_map != null else null
	if prepare_first_duel_retry(context):
		start_battle(make_dungeon_battle(node))


## From the zone's elevator: a run that starts at the zone's current HP (no healing).
## Fix pass Nov 4 (B): `dungeon_id` picks one of the zone's other side dungeons (Mount Swolympus, S-BEEF, beside the Gainlands' Iron Cave); empty = the
## zone's own entrance (DungeonCatalog.side_for_zone).
func enter_mini_dungeon(dungeon_id: String = "") -> void:
	if zone_run == null:
		return
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.side_for_zone(zone_run.zone_id) if dungeon_id.is_empty() else DungeonCatalog.find(dungeon_id)
	if plan == null:
		return
	dungeon_key = plan.id
	dungeon_map = MiniDungeon.build_map(zone_run.zone_id) if dungeon_id.is_empty() else MainDungeons.build_map(plan.id)
	run = DungeonRun.enter(profile, deck, zone_run.run.dungeon_sources)
	run.hp = clampi(zone_run.hp, 1, run.max_hp())
	if plan.id == ShatteredGallery.DUNGEON_ID:
		# Overnight Nov 4-5, Part 5: the Gallery starts at full HP, then nothing heals. Nov 25 night (Part D.2): its Silver Reserve is a
		# choice now (1 of 3 boons), made at the Cracked Frame when the map opens (`DungeonMapScreen`, `ShatteredGallery.silver_event`)
		run.hp = run.max_hp()
	AudioMix.set_mirror_music(plan.id == ShatteredGallery.DUNGEON_ID)  # Overnight Nov 4-5: the Gallery hears the castle's music in a mirror
	mini_active = true
	town_side_active = false
	trial_finished = false
	pending_reward = null
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")


## Oct 21: from the shuttered stall in the Hungry Quarter: the Paste Works (S-PASTE), the Capital's second side dungeon. Run like the zone's own
## side dungeon (the zone's HP, back to the Capital after).
func enter_paste_works() -> void:
	if zone_run == null:
		return
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.find(PasteWorks.DUNGEON_ID)
	if plan == null:
		return
	set_flag(PasteWorks.FLAG_FOUND)
	dungeon_key = plan.id
	dungeon_map = MainDungeons.build_map(plan.id)
	run = DungeonRun.enter(profile, deck, zone_run.run.dungeon_sources)
	run.hp = clampi(zone_run.hp, 1, run.max_hp())
	mini_active = true
	town_side_active = false
	main_dungeon_active = false
	dungeon_story_seen = []
	dungeon_rules_intro_seen = false
	trial_finished = false
	pending_reward = null
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")


## Leaves the side dungeon back to the zone (or the town). The HP left goes back to the zone; clearing it the
## first time grants the unique card, repeat clears pay gold and a pack. `failed` (0 HP) wakes the player at the hub with the fee.
func finish_mini_dungeon(cleared: bool, failed: bool = false) -> void:
	var was_town: bool = town_side_active
	var was_lab: bool = dungeon_key == PathologyLab.DUNGEON_ID
	resolve_mini_dungeon(cleared, failed)
	if was_lab:
		arrive_at_station = false
		SceneManager.go_to_start_area()
		return
	if was_town:
		SceneManager.go_to_town()
		return
	SceneManager.change_scene(zone_def().scene_path)


## The flag a side dungeon sets on its first clear (zones keep theirs in their `ZoneDef`; the Forgotten Vault under the town has its own).
## Where a signature card is sold after its dungeon's first clear ("the D.N.A.'s shop", "the Capital's Black Market", "Sable's stall in Crosspath").
func signature_shop_name(card_id: String) -> String:
	var dungeon_id: String = SignatureCards.dungeon_of(card_id)
	var shop: String = str((SignatureCards.TABLE.get(dungeon_id, ["", ""]) as Array)[1])
	match shop:
		"town":
			return "Sable's stall in Crosspath"
		"final":
			return "the Capital's Black Market"
	if ZoneDefs.has_def(shop):
		var def: ZoneDef = ZoneDefs.get_def(shop)
		return "%s's shop (%s)" % [def.display_name, def.vendor_name]
	return "its zone's shop"


func side_cleared_flag(plan: DungeonCatalog.Blueprint) -> StringName:
	# Overnight Nov 19 (Part 4): one rule with the signature shops (a zone's second side dungeon keeps a flag of its own).
	if plan != null:
		return SignatureCards.cleared_flag(plan.id)
	if plan != null and plan.id == PathologyLab.DUNGEON_ID:
		return PathologyLab.FLAG_CLEARED
	if plan != null and plan.id == PasteWorks.DUNGEON_ID:
		return PasteWorks.FLAG_CLEARED
	if plan != null and ZoneDefs.has_def(plan.zone_id) and not ZoneDefs.get_def(plan.zone_id).flag_mini_cleared.is_empty():
		return ZoneDefs.get_def(plan.zone_id).flag_mini_cleared
	return &"town_vault_cleared"


## The flag a side dungeon's quest sets when it is done: the dungeon's entrance only opens once it is set.
static func side_unlock_flag(dungeon_id: String) -> StringName:
	return DungeonCatalog.side_unlock_flag(dungeon_id)


func side_unlocked(dungeon_id: String) -> bool:
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.find(dungeon_id)
	if (plan != null and plan.always_open) or ZoneQuestDefinitions.ALWAYS_OPEN.has(dungeon_id):
		return true  # open from the start (the Iron Cave, Gainlands v2; Dec 16: the Old Service Tunnels)
	# Nov 18 evening (Part 1.6): "Take a Number" asks the player to clear the Waiting Room, so taking the quest unseals its door
	var opener: String = str(ZoneQuestDefinitions.OPEN_ON_ACCEPT.get(dungeon_id, ""))
	if opener != "" and quest_log != null and (quest_log.is_active(opener) or quest_log.is_completed(opener)):
		return true
	return flag(side_unlock_flag(dungeon_id))


## The state changes of leaving the side dungeon (no scene change, so tests can run it).
func resolve_mini_dungeon(cleared: bool, failed: bool = false) -> Dictionary:
	var result: Dictionary = {"kind": "mini", "cleared": cleared, "failed": failed, "dungeon": dungeon_key}
	if zone_run != null and run != null:
		zone_run.hp = run.hp
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.find(dungeon_key)
	var dungeon: MainDungeonDef = MainDungeons.def(dungeon_key)
	if cleared and plan != null:
		pay_clear_bonus(result)
		if dungeon != null and not cleared_dungeons.has(dungeon.dungeon_name):
			cleared_dungeons.append(dungeon.dungeon_name)
		if plan.id == "S-CAP":
			# The Old Service Tunnels double as the secret way into the Capital: the party comes up inside the walls, in the Crease.
			set_flag(CapitalZone.FLAG_TUNNEL_FOUND)
			set_flag(CapitalZone.FLAG_HUB_KNOWN)
			set_flag(CapitalZone.FLAG_INSIDE)
			result["secret_way"] = true
		if plan.id == PasteWorks.DUNGEON_ID:
			result["paste_works"] = true
		if plan.id == PathologyLab.DUNGEON_ID and PathologyLab.rescued(run):
			set_flag(PathologyLab.FLAG_RESCUER_FREED)
			result["rescuer_freed"] = true
		var cleared_flag: StringName = side_cleared_flag(plan)
		if not flag(cleared_flag):
			set_flag(cleared_flag)
			var card: CardData = card_by_id(plan.reward_card_id())
			if card != null:
				add_cards([card] as Array[CardData])
				result["card"] = card.display_name
				# Overnight Nov 19 (Part 4.1): the clear screen shows the signature card as a card, and says where more copies are sold.
				var summary: RewardSummary = RewardSummary.new()
				summary.title = "%s cleared!" % plan.dungeon_name
				summary.subtitle = "Signature card: %s" % card.display_name
				summary.cards = [card] as Array[CardData]
				if SignatureCards.is_signature(card.id):
					summary.unlocks = ["More copies are now sold in %s (never in packs)" % signature_shop_name(card.id)] as Array[String]
				pending_popups.append(summary)
			result["first_clear"] = true
			# Fable pass Nov 1 (Part 3): a side dungeon's first clear pays XP scaled with its tier (DungeonClearBonus; it paid none).
			var clear_xp: int = DungeonClearBonus.side_xp(plan.id)
			if clear_xp > 0:
				pending_level_ups.append_array(add_xp(clear_xp))
				result["xp"] = clear_xp
			if plan.id == PathologyLab.DUNGEON_ID:
				_grant_lab_first_clear(result)
			if plan.id == ShatteredGallery.DUNGEON_ID:
				_grant_gallery_first_clear(result)
			_grant_dungeon_gear(plan.id, result)
			# Fable Nov 21 (Part 5.5): the first clear's gear in a reward box of its own (it was only named in a line that faded)
			if result.has("equipment"):
				queue_reward_box(plan.dungeon_name, "Cleared for the first time.", 0, 0, [str(result["equipment"])] as Array[String], "NEW GEAR!")
		else:
			var gold_reward: int = DungeonBuilder.SIDE_REPEAT_GOLD
			add_gold(gold_reward)
			result["gold"] = gold_reward
			var pack_id: String = plan.repeat_pack_id()
			if not pack_id.is_empty() and PackCatalog.find(pack_id) != null:
				add_pack(pack_id, 1)
				result["packs"] = [PackRewards.entry(pack_id, 1)]
	run = null
	dungeon_map = null
	mini_active = false
	AudioMix.set_mirror_music(false)
	town_side_active = false
	trial_finished = false
	pending_reward = null
	if zone_run != null and (failed or zone_run.is_down()):
		result["fee"] = zone_wake_at_hub("sent home from %s" % (plan.dungeon_name if plan != null else "the dungeon"))
		result["woke_at_hub"] = true
	pending_zone_result = result
	save_game()
	return result


## From the forest's hidden hatch (postgame): the Path-ology Lab. A normal dungeon run at full HP, run like the town's side dungeon; losing carries the party back
## to the forest.
func enter_lab() -> void:
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.find(PathologyLab.DUNGEON_ID)
	if plan == null or profile == null:
		return
	dungeon_key = plan.id
	dungeon_map = MainDungeons.build_map(plan.id)
	# Fable pass Nov 1 (Part 7): Specimen Conditions (-5 max life) rides the run, so the map HUD shows it; battles do not add it again.
	var lab_rules: ModifierSource = DungeonRules.player_source(plan.id)
	var lab_sources: Array[ModifierSource] = []
	if lab_rules != null:
		lab_sources.append(lab_rules)
	run = DungeonRun.enter(profile, deck, lab_sources)
	mini_active = true
	town_side_active = true
	main_dungeon_active = false
	dungeon_story_seen = []
	dungeon_rules_intro_seen = false
	trial_finished = false
	pending_reward = null
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")


## Overnight Nov 4-5, Part 5: The Shattered Gallery's first clear - big gold, essence of every Path and the Mirrored card finish (the feat
## Through the Glass follows from the cleared dungeon).
func _grant_gallery_first_clear(result: Dictionary) -> void:
	add_gold(ShatteredGallery.FIRST_CLEAR_GOLD)
	for path: Affinity.Type in Affinity.colored_types():
		profile.add_essence(path, ShatteredGallery.FIRST_CLEAR_ESSENCE)
	cosmetics.mirrored_unlocked = true
	set_flag(ShatteredGallery.FLAG_CLEARED)
	result["gallery_gold"] = ShatteredGallery.FIRST_CLEAR_GOLD
	result["gallery_essence"] = ShatteredGallery.FIRST_CLEAR_ESSENCE
	result["mirrored_finish"] = true


## The Lab's first clear: Siphon's Lens (equipment), gold and XP on top of the unique card.
func _grant_lab_first_clear(result: Dictionary) -> void:
	# Dec 4 (Part C8): cleared with Elowen, the Lens and the bonus wait for the talk with her outside (`lab_hand_in`)
	if PathologyLab.rescued(run):
		set_flag(PathologyLab.FLAG_REWARD_WAITING)
		result["lab_reward_waiting"] = true
		return
	_pay_lab_first_clear(result)


## Dec 4 (Part C8): talking to Elowen outside the hatch. Hands in "Under the Forest" when it is ready, and gives the Lab's first-clear
## rewards that waited for her. An old save that cleared the Lab and holds no Siphon's Lens gets the Lens here too. Everything given
## is queued as reward boxes (`pending_popups`). Returns true when something was given.
func lab_hand_in() -> bool:
	if profile == null:
		return false
	var gave: bool = false
	for quest: QuestData in quests_ready_for(PathologyLab.TURN_IN_NPC):
		if turn_in_quest(quest.id):
			gave = true
	var piece: EquipmentData = content.equipment_piece(PathologyLab.REWARD_EQUIPMENT_ID)
	var waiting: bool = flag(PathologyLab.FLAG_REWARD_WAITING)
	var missing: bool = flag(PathologyLab.FLAG_CLEARED) and piece != null and not profile.owned_equipment.has(piece)
	if waiting or missing:
		var result: Dictionary = {}
		if waiting:
			_pay_lab_first_clear(result)
			set_flag(PathologyLab.FLAG_REWARD_WAITING, false)
		elif grant_equipment(piece):
			result["equipment"] = piece.source_name
		var names: Array[String] = []
		if result.has("equipment"):
			names.append(str(result["equipment"]))
		queue_reward_box("The Path-ology Lab", "From Elowen, for shutting the Lab down.", int(result.get("gold", 0)), int(result.get("xp", 0)), names, "NEW GEAR!" if not names.is_empty() else "REWARD")
		gave = true
	if gave:
		save_game()
	return gave


func _pay_lab_first_clear(result: Dictionary) -> void:
	var piece: EquipmentData = content.equipment_piece(PathologyLab.REWARD_EQUIPMENT_ID)
	if piece != null and grant_equipment(piece):
		result["equipment"] = piece.source_name
	add_gold(PathologyLab.REWARD_GOLD)
	pending_level_ups.append_array(add_xp(PathologyLab.REWARD_XP))
	result["gold"] = PathologyLab.REWARD_GOLD
	result["xp"] = PathologyLab.REWARD_XP


## From the town: the Forgotten Vault under the old well (S-TOWN). A normal dungeon run at full HP; losing carries the party back to the town.
func enter_town_side_dungeon() -> void:
	var plan: DungeonCatalog.Blueprint = DungeonCatalog.side_for_zone("town")
	if plan == null or profile == null:
		return
	dungeon_key = plan.id
	dungeon_map = MainDungeons.build_map(plan.id)
	run = DungeonRun.enter(profile, deck, [] as Array[ModifierSource])
	mini_active = true
	town_side_active = true
	trial_finished = false
	pending_reward = null
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")


# ---- The zone's final dungeon (brief 9, Part E) -------------------------------------------


## From the zone's dungeon entrance: a run that starts at the zone's current HP (no healing, zone HP
## rules). The map is the zone's final dungeon (`MainDungeons`).
func enter_main_dungeon() -> void:
	if zone_run == null or not MainDungeons.has_def(zone_run.zone_id):
		return
	dungeon_key = zone_run.zone_id
	dungeon_map = MainDungeons.build_map(zone_run.zone_id)
	run = DungeonRun.enter(profile, deck, zone_run.run.dungeon_sources)
	run.hp = clampi(zone_run.hp, 1, run.max_hp())
	mini_active = false
	main_dungeon_active = true
	boss_phase = 0
	boss_phase_pending = false
	boss_boons_given = false
	dungeon_story_seen = []
	dungeon_rules_intro_seen = false
	trial_finished = false
	pending_reward = null
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")


## Leaves the final dungeon back to the zone (retreat, a loss or the boss falling).
func finish_main_dungeon(cleared: bool, failed: bool = false) -> void:
	var result: Dictionary = resolve_main_dungeon(cleared, failed)
	if str(result.get("kind", "")) == "primm_defeated":
		SceneManager.change_scene(ENDING_SCENE)
		return
	SceneManager.change_scene(zone_def().scene_path)


## The state changes of leaving the final dungeon (no scene change, so tests can run it). Beating the
## boss the first time completes the zone: the unique card, gold and XP, then `complete_zone` (which
## fires the completion event and saves). Returns what the zone scene should announce.
func resolve_main_dungeon(cleared: bool, failed: bool = false) -> Dictionary:
	var zone_id: String = zone_def().id
	var dungeon: MainDungeonDef = MainDungeons.def(zone_id)
	var result: Dictionary = {"kind": "main", "cleared": cleared, "failed": failed}
	if zone_run != null and run != null:
		zone_run.hp = run.hp
	if cleared and dungeon != null:
		pay_clear_bonus(result)
		if not cleared_dungeons.has(dungeon.dungeon_name):
			cleared_dungeons.append(dungeon.dungeon_name)
		var first_clear: bool = not is_zone_completed(zone_id)
		_grant_dungeon_packs(zone_id, first_clear, result)
		if not first_clear:
			# Repeat clears of a main dungeon pay its Path Pack (above) and gold.
			add_gold(DungeonBuilder.MAIN_REPEAT_GOLD)
			result["repeat_gold"] = DungeonBuilder.MAIN_REPEAT_GOLD
		if not is_zone_completed(zone_id):
			var arena_before: bool = arena_unlocked()
			var alchemist_before: bool = alchemist_unlocked()
			var card: CardData = card_by_id(dungeon.reward_card_id)
			if card != null:
				add_cards([card] as Array[CardData])
				result["card"] = card.display_name
			add_gold(dungeon.reward_gold)
			pending_level_ups.append_array(add_xp(dungeon.reward_xp))
			_grant_dungeon_gear(zone_id, result)
			complete_zone(zone_id)
			result["kind"] = "zone_freed"
			result["first_clear"] = true
			result["gold"] = dungeon.reward_gold
			result["xp"] = dungeon.reward_xp
			result["arena_opened"] = arena_unlocked() and not arena_before
			result["alchemist_opened"] = alchemist_unlocked() and not alchemist_before
			if zone_id == CapitalZone.ID:
				# Primm is down: the ending plays, the postgame unlocks (decks of 3+ Paths, the Alchemist's tri-Path hook).
				result["kind"] = "primm_defeated"
				result["postgame_unlocked"] = unlock_postgame()
	run = null
	dungeon_map = null
	boss_phase = 0
	boss_phase_pending = false
	main_dungeon_active = false
	trial_finished = false
	pending_reward = null
	if zone_run != null and (failed or zone_run.is_down()):
		result["fee"] = zone_wake_at_hub("sent home from %s" % (dungeon.dungeon_name if dungeon != null else "the final dungeon"))
		result["woke_at_hub"] = true
	pending_zone_result = result
	save_game()
	return result



## Brief 11: every clear of a zone's main dungeon awards that Path's Path Pack; the FIRST clear also grants a Gilded Pack, bonus gold and XP
## (`PackConfig`) and unlocks the Path Pack at the Pack Vendor (the zone-completed flag it checks is set by the caller). Primm's fall
## (the Capital) awards Prismatic Packs the first time. Fills `result` ("packs", "bonus_packs", "bonus_gold", "bonus_xp", "vendor_unlock").
func _grant_dungeon_packs(zone_id: String, first_clear: bool, result: Dictionary) -> void:
	var config: PackConfig = PackCatalog.config()
	var path: Affinity.Type = PackRules.path_for_zone(zone_id)
	if path == Affinity.Type.NEUTRAL:
		if zone_id == CapitalZone.ID and first_clear:
			grant_cosmetic("cloak_royal", true)  # the Royal Mantle: the one thing Primm left behind that is worth wearing
		if zone_id == CapitalZone.ID and not first_clear and profile != null and profile.postgame_unlocked:
			add_pack(PackRules.PRISMATIC_ID, 1)
			result["packs"] = [PackRewards.entry(PackRules.PRISMATIC_ID, 1)]
		if zone_id == CapitalZone.ID and first_clear and config.primm_prismatic_packs > 0:
			add_pack(PackRules.PRISMATIC_ID, config.primm_prismatic_packs)
			result["packs"] = [PackRewards.entry(PackRules.PRISMATIC_ID, config.primm_prismatic_packs)]
			pending_ending_packs = [PackRewards.labels(result["packs"] as Array)]
			pending_ending_pack_ids.clear()
			for pack_entry: Variant in result["packs"] as Array:
				for copy: int in range(int((pack_entry as Dictionary).get("count", 1))):
					pending_ending_pack_ids.append(str((pack_entry as Dictionary).get("id", "")))
		return
	var path_pack: PackData = PackCatalog.path_pack(path)
	if path_pack == null:
		return
	add_pack(path_pack.id, config.dungeon_pack_count)
	result["packs"] = [PackRewards.entry(path_pack.id, config.dungeon_pack_count)]
	if not first_clear:
		return
	var bonus: Array = []
	if config.first_clear_gilded_packs > 0 and PackCatalog.gilded_pack(path) != null:
		add_pack(PackRules.gilded_pack_id(path), config.first_clear_gilded_packs)
		bonus.append(PackRewards.entry(PackRules.gilded_pack_id(path), config.first_clear_gilded_packs))
	result["bonus_packs"] = bonus
	if config.first_clear_bonus_gold > 0:
		add_gold(config.first_clear_bonus_gold)
		result["bonus_gold"] = config.first_clear_bonus_gold
	if config.first_clear_bonus_xp > 0:
		pending_level_ups.append_array(add_xp(config.first_clear_bonus_xp))
		result["bonus_xp"] = config.first_clear_bonus_xp
	result["vendor_unlock"] = path_pack.display_name
	mark_vendor_new("pack_vendor")  # Overnight Nov 19 (Part 2.8): Foil Fenwick stocks it; his map icon says NEW

const ENDING_SCENE: String = "res://scenes/ending.tscn"


## Beating Primm: sets `postgame_unlocked` (3+ Path decks, the tri-Path crafting hook) and the `primm_defeated` flag. Returns true the
## first time.
func unlock_postgame() -> bool:
	set_flag(&"primm_defeated")
	# His fall frees the four Paths too (their rulers answered to him): the factions reunite.
	for zone_id: String in ZoneDefs.ids():
		if not is_zone_completed(zone_id):
			complete_zone(zone_id)
	if profile == null or profile.postgame_unlocked:
		return false
	profile.postgame_unlocked = true
	settle_postgame_quests()
	if save_enabled:
		TitleMeta.mark_postgame()
	EventBus.collection_changed.emit()
	save_game()
	return true


## Overnight Nov 4-5, Part 1: with Primm gone the zone lines are over - an unfinished one (a zone his fall freed, "0/4") is closed quietly
## instead of lingering in the Main tab, and "Under the Forest" starts at once and is tracked (it no longer waits for a talk with Rip).
func settle_postgame_quests() -> void:
	close_zone_lines()
	start_quest(QuestDefinitions.UNDER_THE_FOREST, false)
	# Overnight Nov 17: the tracker follows the ending first ("The City Gathers": the ending, then the gathering in Grave Row); once the
	# funeral has played, "After the Fall" (the Lab and the Gallery) - `track_postgame_goal`
	track_postgame_goal()
	EventBus.quest_changed.emit()


## Overnight Nov 17: after Primm the tracked quest is the next postgame goal: The City Gathers until the funeral, then After the Fall
## (started here if the auto-offer has not run yet). A quest the player chose to track by hand after the funeral is left alone.
func track_postgame_goal() -> void:
	if profile == null:
		return
	if not flag(&"primm_defeated"):
		quest_log.track(QuestDefinitions.UNDER_THE_FOREST)  # a postgame unlocked some other way (the Dev Menu): as before
		return
	if not flag(StringName(QuestDefinitions.FLAG_FUNERAL_SEEN)):
		start_quest(QuestDefinitions.CITY_GATHERS, false)
		quest_log.track(QuestDefinitions.CITY_GATHERS)
		return
	if not quest_log.is_completed(QuestDefinitions.AFTER_THE_FALL):
		var fresh: bool = start_quest(QuestDefinitions.AFTER_THE_FALL, false)
		quest_log.preferred = QuestDefinitions.AFTER_THE_FALL  # the tracker comes back here when a quest it followed (Under the Forest) ends
		var tracked: String = quest_log.tracked_id()
		if fresh or tracked == "" or tracked == QuestDefinitions.CITY_GATHERS or quest_log.is_completed(tracked):
			quest_log.track(QuestDefinitions.AFTER_THE_FALL)


func close_zone_lines() -> void:
	for zone_id: String in Gatekeepers.IDS:
		var main_id: String = QuestDefinitions.zone_main_id(zone_id)
		if quest_log.is_active(main_id):
			quest_log.complete(main_id)


## After the ending sequence (and its postgame announcement): back to the Capital, which has changed (a fresh visit at full HP).
func return_from_ending() -> void:
	set_flag(StringName(QuestDefinitions.FLAG_ENDING_SEEN))  # Overnight Nov 17: "The City Gathers" step 1
	refresh_quests()
	begin_zone_visit(CapitalZone.ID)
	pending_zone_result = {"kind": "ending_return", "postgame_unlocked": bool(profile.postgame_unlocked) if profile != null else false}
	save_game()
	SceneManager.change_scene(ZoneDefs.get_def(CapitalZone.ID).scene_path)


## Applies a TREASURE node's loot (gold, XP, a heal, an item, a card, a piece of equipment) and returns what was
## granted, for the treasure screen to show.
func apply_treasure(node: DungeonMap.MapNode) -> Dictionary:
	var loot: Dictionary = node.treasure
	if draft_dungeon_active:
		# Fable big pass Nov 23: in a dungeon played as a draft a chest holds gold and a rest only (the hero there is the draft's
		# stand-in: XP, items, cards and gear would be given to nobody)
		loot = {"gold": int(loot.get("gold", 0)), "heal": int(loot.get("heal", 0)), "rolled": true}
	var granted: Dictionary = {}
	# Overnight Nov 4-5: treasure gold is a dungeon node's too (half, doubled back by the clear bonus); not in the tutorial cave
	var gold_amount: int = EncounterRewards.dungeon_share(int(loot.get("gold", 0))) if counts_for_clear_bonus() else int(loot.get("gold", 0))
	if gold_amount > 0:
		add_gold(gold_amount)
		granted["gold"] = gold_amount
	var xp_amount: int = int(loot.get("xp", 0))
	if xp_amount > 0:
		pending_level_ups.append_array(add_xp(xp_amount))
		granted["xp"] = xp_amount
	var heal_amount: int = int(loot.get("heal", 0))
	if heal_amount > 0 and run != null:
		run.heal(heal_amount)
		granted["heal"] = heal_amount
	var item: ItemData = content.item(str(loot.get("item", "")))
	if item != null:
		add_item(item)
		granted["item"] = item.display_name
	var card: CardData = content.card(str(loot.get("card", "")))
	if card != null:
		add_cards([card] as Array[CardData])
		if rewards_go_to_deck():  # Cards Oct 27, Part 3: the collection, not the deck (the tutorial cave excepted)
			run.gain_card(card)
		granted["card"] = card.display_name
	var piece: EquipmentData = content.equipment_piece(str(loot.get("equipment", "")))
	if piece != null and grant_equipment(piece):
		granted["equipment"] = piece.source_name
	# Oct 16: a treasure chest may also roll a piece of gear or a pack (`ChestLoot`), by the dungeon's tier.
	if not loot.has("equipment") and not loot.has("rolled"):
		node.treasure["rolled"] = true
		var extra: Dictionary = ChestLoot.roll(_treasure_tier(), _treasure_area(), owned_equipment_ids(), rng)
		var rolled_piece: EquipmentData = content.equipment_piece(str(extra.get("equipment", "")))
		if rolled_piece != null and grant_equipment(rolled_piece):
			granted["equipment"] = rolled_piece.source_name
		if extra.has("pack") and add_pack(str(extra["pack"])):
			var rolled_pack: PackData = PackCatalog.find(str(extra["pack"]))
			granted["pack"] = rolled_pack.display_name if rolled_pack != null else str(extra["pack"])
	save_game()
	return granted


## Oct 16: the first clear of a dungeon pays its piece of the new gear (`ExpansionGear.DUNGEON_GEAR`); result["equipment"] names it.
func _grant_dungeon_gear(key: String, result: Dictionary) -> void:
	var piece: EquipmentData = content.equipment_piece(str(ExpansionGear.DUNGEON_GEAR.get(key, "")))
	if piece != null and grant_equipment(piece):
		result["equipment"] = piece.source_name


func owned_equipment_ids() -> Array[String]:
	var ids: Array[String] = []
	if profile != null:
		for piece: EquipmentData in profile.owned_equipment:
			if piece != null:
				ids.append(piece.id)
	return ids


## The running dungeon's chest tier: side dungeons 1, main dungeons 2, the castle and the Lab 3.
func _treasure_tier() -> int:
	if dungeon_key == PathologyLab.DUNGEON_ID or dungeon_key == CapitalZone.ID or dungeon_key == "D-PC":
		return 3
	return 2 if main_dungeon_active else 1


func _treasure_area() -> String:
	return zone_run.zone_id if zone_run != null else "town"


## Resolves one choice of a story event for the current dungeon run: HP/boons/cards go to the run, gold
## to the player. Returns the `EventResolver.Result` (ok = false when the choice could not be taken).
func resolve_dungeon_event(event: DungeonEvent, choice_index: int) -> EventResolver.Result:
	var result: EventResolver.Result = EventResolver.resolve(event, choice_index, run, content, gold, rewards_go_to_deck() or draft_dungeon_active, rng)
	if result.ok:
		if result.gold_delta > 0:
			add_gold(result.gold_delta)
		elif result.gold_delta < 0:
			spend_gold(-result.gold_delta)
		if not result.cards.is_empty() and not draft_dungeon_active:
			add_cards(result.cards)  # in a draft dungeon a card joins the drafted deck for the run, never the collection
		if draft_dungeon_active and draft != null:
			_draft_room_offer(event, choice_index)
		save_game()
	return result


## Fable big pass Nov 23: the first choice of a draft room puts its offer on the table (`draft_rooms` in the dungeon's content:
## room number -> "trade" for the Trade Counter, "vault" for a prize of the top two rarities). The map opens the pick.
func _draft_room_offer(event: DungeonEvent, choice_index: int) -> void:
	if choice_index != 0 or dungeon_map == null:
		return
	var rooms: Dictionary = {}
	if DungeonCatalog.content_for(dungeon_key).get("draft_rooms", {}) is Dictionary:
		rooms = DungeonCatalog.content_for(dungeon_key).get("draft_rooms", {}) as Dictionary
	for node: DungeonMap.MapNode in dungeon_map.nodes:
		if node.event_id != event.id or not rooms.has(str(node.number)):
			continue
		match str(rooms[str(node.number)]):
			"trade":
				DraftEngine.make_trade_offer(content, draft, node.number)
			"cashout":
				draft_cash_out_pending = true  # Fable Nov 24: the Counting Halls - the map ends the run when the room closes
			_:
				DraftEngine.make_dungeon_offer(content, draft, node.number, true)
		return


# ---- The Arena (brief 9, Part G) ----------------------------------------------------------

## Set by `_complete_arena_battle`, read once by the town (which reopens the Arena screen with the outcome): {id, won,
## first_clear, reward (resolved), replay_gold}. {} when there is nothing to show.
var pending_arena_result: Dictionary = {}


func is_arena_cleared(encounter_id: String) -> bool:
	return flag(ArenaDefs.flag_name(encounter_id))


func arena_cleared_count() -> int:
	var count: int = 0
	for encounter: ArenaEncounter in ArenaDefs.all():
		if is_arena_cleared(encounter.id):
			count += 1
	return count


## Battle AI upgrade, Part 4: the AI skill a dungeon node calls for - bosses play well, elites are competent, normals make human mistakes.
func _skill_for_node(node: DungeonMap.MapNode) -> AIPlayer.Skill:
	var by_room: AIPlayer.Skill = AIPlayer.Skill.NORMAL
	if node.kind == DungeonMap.Kind.BOSS:
		by_room = AIPlayer.Skill.BOSS
	elif node.kind == DungeonMap.Kind.ELITE:
		by_room = AIPlayer.Skill.ELITE
	# Fable Nov 24: a foe's block may say how well it plays (the Shuffled Halls' dealers)
	if (main_dungeon_active or mini_active) and MainDungeons.has_def(dungeon_key):
		return MainDungeons.skill_of(dungeon_key, node.enemy_name, by_room)
	return by_room


## The duel of one arena encounter, using the player's real deck/profile (or the encounter's restricted deck).
func make_arena_battle(encounter_id: String) -> BattleContext:
	ensure_game()
	var encounter: ArenaEncounter = ArenaDefs.find(encounter_id)
	var game: GameState = ArenaScenario.build_game(content, encounter, profile, deck, rng.randi() % 1000000 + 1)
	var context: BattleContext = BattleContext.new()
	context.game = game
	context.ai = AIPlayer.for_foe(ZoneDecks.personality(content, encounter.enemy_ai), AIPlayer.Skill.BOSS if encounter.tier >= 3 else (AIPlayer.Skill.ELITE if encounter.tier == 2 else AIPlayer.Skill.NORMAL), encounter.enemy_name)
	context.enemy_name = encounter.enemy_name
	context.enemy_icon = "lorc/muscle-up" if encounter.tier < 3 else "delapouite/strong-man"
	context.is_boss = encounter.tier >= 3 and not encounter.is_puzzle()
	context.arena_id = encounter_id
	context.board_key = "arena"
	context.encounter_rules = EncounterModifiers.rules(ArenaScenario.rules_key(encounter))
	context.rule_badges = ArenaScenario.player_rule_badges(encounter)  # Fable Nov 15 (Part 4): the bout's own rules first
	context.rule_badges.append_array(RuleBadges.for_encounter(context.encounter_rules))
	if encounter.deck_puzzle:
		# Nov 26 night (Part A2): Octavia's deck-building puzzle: the opponent plays the same way every time (no wall-clock cut-off in its
		# search, no mistakes), on the Shuffle House's board
		context.ai = AIPlayer.for_foe(ZoneDecks.personality(content, encounter.enemy_ai), AIPlayer.Skill.BOSS, encounter.enemy_name)
		context.ai.deterministic = true
		context.enemy_icon = "faithtoken/card-pick"
		context.is_boss = false
		context.board_key = "draft"
		context.rule_badges = DeckPuzzles.rule_badges(encounter)
	return context


func start_arena_battle(encounter_id: String) -> void:
	var encounter: ArenaEncounter = ArenaDefs.find(encounter_id)
	if encounter == null:
		return
	if encounter.deck_puzzle:
		if DeckPuzzles.is_open(encounter_id, flags):
			start_battle(make_arena_battle(encounter_id))
		return
	if not arena_tier_open(encounter.tier):
		return  # Overnight Nov 19: a locked tier cannot be fought
	start_battle(make_arena_battle(encounter_id))


## After an arena duel: the first clear of an encounter pays its prize (gold, XP, essence of Paths, equipment, an item, a
## card); replays only pay a small flat gold amount. Losing pays nothing and can always be retried.
func _complete_arena_battle(context: BattleContext) -> void:
	resolve_arena_battle(context)
	SceneManager.go_to_town()


## The state changes of a finished arena duel (no scene change, so tests can run it). Returns the result dictionary.
func resolve_arena_battle(context: BattleContext) -> Dictionary:
	var encounter: ArenaEncounter = ArenaDefs.find(context.arena_id)
	if encounter.deck_puzzle:
		return resolve_deck_puzzle(context, encounter)
	var won: bool = encounter.player_won(context.game)
	context.won = won
	var result: Dictionary = {"id": encounter.id, "won": won, "first_clear": false, "reward": {}, "replay_gold": 0}
	if won:
		if not is_arena_cleared(encounter.id):
			set_flag(ArenaDefs.flag_name(encounter.id))
			result["first_clear"] = true
			var reward: Dictionary = ArenaScenario.resolve_reward(encounter, profile.primary_affinity, profile.level)
			result["reward"] = reward
			_grant_arena_reward(reward)
			# Overnight Nov 19 (Part 6.4): the tier's prize once every bout of it is beaten; the next tier opens.
			if ArenaDefs.tier_complete(encounter.tier, flags) and not flag(ArenaDefs.tier_flag(encounter.tier)):
				set_flag(ArenaDefs.tier_flag(encounter.tier))
				var prize: Dictionary = (ArenaDefs.TIER_PRIZES.get(encounter.tier, {}) as Dictionary).duplicate()
				_grant_arena_reward(prize)
				result["tier_complete"] = encounter.tier
				result["tier_prize"] = prize
				if encounter.tier < ArenaDefs.TIER_COUNT:
					result["next_tier"] = encounter.tier + 1
					mark_vendor_new("arena")
		else:
			result["replay_gold"] = encounter.replay_gold
			add_gold(encounter.replay_gold)
	pending_arena_result = result
	EventBus.arena_fight_finished.emit(encounter.id, won)
	save_game()
	return result


## Nov 26 night (Part A2): after one of Octavia's deck-building puzzles. The first win sets its flag (its arena quest step, and the next
## table opens) and pays its prize; a replay or a loss pays nothing and can be tried again at once. The town reopens the Shuffle House on
## the result (`pending_arena_result["deck_puzzle"]`).
func resolve_deck_puzzle(context: BattleContext, encounter: ArenaEncounter) -> Dictionary:
	var won: bool = encounter.player_won(context.game)
	context.won = won
	var result: Dictionary = {"id": encounter.id, "won": won, "first_clear": false, "reward": {}, "replay_gold": 0, "deck_puzzle": true}
	if won and not DeckPuzzles.is_won(encounter.id, flags):
		set_flag(DeckPuzzles.won_flag(encounter.id))
		result["first_clear"] = true
		var reward: Dictionary = ArenaScenario.resolve_reward(encounter, profile.primary_affinity, 0)
		# a Prismatic Pack before Primm is paid as a Gilded one (the draft rule); the last table opens only after Primm anyway
		if not flag(MultiPathLock.FLAG_UNLOCKED):
			if str(reward.get("pack", "")) == PackRules.PRISMATIC_ID:
				reward["pack"] = "gilded_general"
			if reward.get("packs") is Array:
				var paid: Array = []
				for pack: Variant in reward["packs"] as Array:
					paid.append("gilded_general" if str(pack) == PackRules.PRISMATIC_ID else str(pack))
				reward["packs"] = paid
		result["reward"] = reward
		_grant_arena_reward(reward)
		refresh_quests()
	pending_arena_result = result
	EventBus.arena_fight_finished.emit(encounter.id, won)
	save_game()
	return result


## Dec 5 (Part A6): the equipment of a Puzzle Table's prize for a save that won the table before the piece was in it (the Tea
## Garden's Snapback Sneakers). Gives each such piece once and returns their names.
func deck_puzzle_late_prizes() -> PackedStringArray:
	var given: PackedStringArray = []
	if profile == null or content == null:
		return given
	for id: String in DeckPuzzles.ids():
		var piece: EquipmentData = content.equipment_piece(str((DeckPuzzles.row(id).get("reward", {}) as Dictionary).get("equipment", "")))
		if piece != null and DeckPuzzles.is_won(id, flags) and grant_equipment(piece):
			given.append(piece.source_name)
	if not given.is_empty():
		save_game()
	return given


func _grant_arena_reward(reward: Dictionary) -> void:
	if reward.has("gold"):
		add_gold(int(reward["gold"]))
	if reward.has("xp"):
		pending_level_ups.append_array(add_xp(int(reward["xp"])))
	if reward.has("essence"):
		for path: Variant in (reward["essence"] as Dictionary).keys():
			profile.add_essence(int(path) as Affinity.Type, int((reward["essence"] as Dictionary)[path]))
	if reward.has("equipment"):
		var piece: EquipmentData = content.equipment_piece(str(reward["equipment"]))
		if piece != null:
			grant_equipment(piece)
	if reward.has("item"):
		var item: ItemData = content.item(str(reward["item"]))
		if item != null:
			add_item(item)
	if reward.has("card"):
		var card: CardData = card_by_id(str(reward["card"]))
		if card != null:
			add_cards([card] as Array[CardData])
	if reward.has("pack"):
		add_pack(str(reward["pack"]), 1)
	# Nov 29 (Part B.1): a prize of several packs (Octavia's tables: "one pack of each Path")
	if reward.get("packs") is Array:
		for pack: Variant in reward["packs"] as Array:
			if PackCatalog.find(str(pack)) != null:
				add_pack(str(pack), 1)


## Overnight Nov 19 (Part 6.1): whether an Arena tier is open (the first always; the next once every bout of the one before is beaten).
func arena_tier_open(tier: int) -> bool:
	return ArenaDefs.tier_open(tier, flags)



# ---- Draft mode (docs/design/draft_mode.md; Phase 1 of Nov 23, the owner's feedback and the Shuffle House of the big pass) ---------

## The draft in progress (null when there is none): saved with the game, so it resumes after quitting.
var draft: DraftState = null
## Set by a finished draft fight or dungeon, read once by the scene the player comes back to (it reopens the draft screen); {} otherwise.
var pending_draft_result: Dictionary = {}
## The real profile while a draft fight or a draft dungeon is on (they run with `DraftRun.player_profile`); null otherwise.
var _draft_real_profile: PlayerProfile = null
## Fable big pass Nov 23: a dungeon is being walked with the drafted deck (`start_draft_dungeon` to `resolve_draft_dungeon`). The
## real profile and deck wait in `_draft_real_profile` / `_draft_real_deck`; nothing is saved meanwhile (`save_game` skips).
var draft_dungeon_active: bool = false
var _draft_real_deck: Deck = null
## Fable Nov 24: the player chose to cash out at the Counting Halls (`_draft_room_offer`); the dungeon map ends the run with
## `finish_draft_cash_out` when the room's screen closes.
var draft_cash_out_pending: bool = false


## What the next attempt at `challenge_id` costs (0: every draft is free since Nov 23).
func draft_fee(challenge_id: String) -> int:
	return DraftChallenges.fee(challenge_id, counters)


## The Dungeon Draft's list (Fable Nov 24), as `MainDungeons` keys: the LARGE dungeons the player has cleared once in the main
## game (a draft never spends a first clear) - the main dungeon of every freed Path zone, Primm's Castle once Primm is defeated,
## the cleared postgame dungeons (the Path-ology Lab, the Shattered Gallery), the dungeons the rules name on top (`dungeon.
## large_extra`: Mount Swolympus, the owner's list) - and the Shuffled Halls after their first clear. The mini dungeons (three
## encounters) are Mystery Mini's.
func draft_dungeon_keys() -> Array[String]:
	var keys: Array[String] = []
	for slot: Dictionary in draft_dungeon_slots():
		if bool(slot["unlocked"]):
			keys.append(str(slot["key"]))
	return keys


## Dec 10 (Part D1): every dungeon the Dungeon Draft can ever list, in the list's order, unlocked or not:
## [{"key", "name", "unlocked": bool, "how": what opens it ("Clear the Test Kitchen once")}]. The four zones' main dungeons,
## the Capital's, every large side and postgame dungeon, then the Shuffled Halls.
func draft_dungeon_slots() -> Array[Dictionary]:
	var slots: Array[Dictionary] = []
	var zone_ids: Array[String] = []
	zone_ids.assign(DraftChallenges.ZONES)
	zone_ids.append(CapitalZone.ID)
	for zone_id: String in zone_ids:
		if MainDungeons.has_def(zone_id):
			slots.append(_draft_dungeon_slot(zone_id, is_zone_completed(zone_id)))
	var extra: Array = DraftRules.dungeon().get("large_extra", []) as Array
	for plan: DungeonCatalog.Blueprint in DungeonCatalog.all():
		if not (plan.is_side() or plan.is_postgame()):
			continue
		if not DraftArena.is_mini(plan) or extra.has(plan.id):
			slots.append(_draft_dungeon_slot(plan.id, flag(side_cleared_flag(plan))))
	slots.append(_draft_dungeon_slot(DraftArena.HALLS_DUNGEON, flag(StringName(DraftChallenges.won_flag(DraftArena.HALLS_ID)))))
	return slots


func _draft_dungeon_slot(key: String, unlocked: bool) -> Dictionary:
	var plan: DungeonCatalog.Blueprint = MainDungeons.blueprint(key)
	var dungeon_name: String = plan.dungeon_name if plan != null else key
	var in_words: String = "the " + dungeon_name.substr(4) if dungeon_name.begins_with("The ") else dungeon_name
	var how: String = "Clear %s once" % in_words
	return {"key": key, "name": dungeon_name, "unlocked": unlocked, "how": how}


## A random dungeon of the Dungeon Draft's list ("" when the list is empty): the menu's Random option.
func draft_random_dungeon() -> String:
	var keys: Array[String] = draft_dungeon_keys()
	return keys[rng.randi() % keys.size()] if not keys.is_empty() else ""


## The mini dungeons Mystery Mini's wheel can land on (Fable Nov 24: "any dungeon with three encounters"): the ones the player
## has cleared, and the ones of every freed Path zone (their zone is behind the player, so nothing is spoiled). While that is
## still nobody - the house can open on four zone drafts alone - the four Path zones' own minis.
func draft_mystery_pool() -> Array[String]:
	var keys: Array[String] = []
	var fallback: Array[String] = []
	for plan: DungeonCatalog.Blueprint in DungeonCatalog.all():
		if not plan.is_side() or not DraftArena.is_mini(plan) or not MainDungeons.has_def(plan.id):
			continue
		var in_path_zone: bool = DraftChallenges.ZONES.has(plan.zone_id)
		if flag(side_cleared_flag(plan)) or (in_path_zone and is_zone_completed(plan.zone_id)):
			keys.append(plan.id)
		elif in_path_zone and not plan.zone_side:
			fallback.append(plan.id)
	return keys if not keys.is_empty() else fallback


## Why a draft can't start with these Paths ("" when it can): the rules of `DraftChallenges.start_problem`, plus what only the
## save knows (another draft on the table, a dungeon not cleared yet, no mini dungeon for the wheel).
func draft_start_problem(challenge_id: String, paths: Array[int]) -> String:
	if draft != null:
		return "Another draft is still on the table."
	var fixed: Array[int] = DraftChallenges.fixed_paths(challenge_id)
	var problem: String = DraftChallenges.start_problem(challenge_id, fixed if not fixed.is_empty() else paths, flags)
	if not problem.is_empty():
		return problem
	match DraftArena.kind_of(challenge_id):
		DraftArena.KIND_MYSTERY:
			if draft_mystery_pool().is_empty():
				return "The wheel has no mini dungeon to land on yet."
		DraftArena.KIND_DUNGEON:
			if not draft_dungeon_keys().has(DraftArena.dungeon_key_of(challenge_id)):
				return "Clear this dungeon with your own deck first."
	if draft_fee(challenge_id) > gold:
		return "The entry fee is %d gold, and you have %d." % [draft_fee(challenge_id), gold]
	return ""


## Starts a draft: counts the attempt and puts the first offer on the table. False when `draft_start_problem` names a reason.
func start_draft(challenge_id: String, paths: Array[int]) -> bool:
	ensure_game()
	if not draft_start_problem(challenge_id, paths).is_empty():
		return false
	var fixed: Array[int] = DraftChallenges.fixed_paths(challenge_id)
	var chosen: Array[int] = fixed if not fixed.is_empty() else paths.duplicate()
	var daily: bool = DraftArena.kind_of(challenge_id) == DraftArena.KIND_DAILY
	if daily:
		chosen = DraftArena.daily_paths(challenge_id, DraftArena.max_paths(flags))  # the date's Paths, the same for everybody today
	var fee: int = draft_fee(challenge_id)
	if fee > 0 and not spend_gold(fee):
		return false
	bump_counter(DraftChallenges.attempts_counter(challenge_id))
	# two-Path cards once a zone is freed (a set two-Path challenge can only be started then); three- and four-Path cards after Primm
	var two_ok: bool = chosen.size() >= 2 and DraftArena.max_paths(flags) >= 2
	var multi_ok: bool = chosen.size() >= 3 and flag(MultiPathLock.FLAG_UNLOCKED)
	draft = DraftEngine.start(content, challenge_id, chosen, profile.level, DraftArena.daily_seed(challenge_id) if daily else rng.randi() % 1000000 + 1, two_ok, multi_ok)
	draft.max_paths = DraftArena.max_paths(flags)  # Fable Nov 24: the opponents' Paths follow the story, never the player's choice
	draft.sleeve = shown_sleeve(last_sleeve)  # Dec 3 sleeves: a draft deck starts in the sleeve the player chose last (Dec 4: never none)
	draft.fee_paid = fee
	draft.dungeon_key = DraftArena.dungeon_key_of(challenge_id)
	save_game()
	return true


func draft_pick(index: int) -> bool:
	if draft == null or not DraftEngine.pick(content, draft, index):
		return false
	save_game()
	return true


func draft_reroll() -> bool:
	if draft == null or not DraftEngine.reroll(content, draft):
		return false
	save_game()
	return true


## The deck builder: a drafted card in or out of the deck, and one more or one fewer basic Infrastructure of a Path.
func draft_toggle_card(index: int) -> bool:
	if draft == null or draft.phase != DraftState.PHASE_DECK or not DraftEngine.toggle_bench(draft, index):
		return false
	save_game()
	return true


func draft_add_basic(path: int, delta: int) -> bool:
	if draft == null or draft.phase != DraftState.PHASE_DECK:
		return false
	var before: int = int(draft.basics.get(path, 0))
	if DraftEngine.add_basic(draft, path, delta) == before:
		return false
	save_game()
	return true


## Leaves the deck builder: the rivals draft and the run begins. Mystery Mini spins its wheel here.
func draft_begin_run() -> bool:
	if draft == null:
		return false
	if DraftArena.kind_of(draft.challenge_id) == DraftArena.KIND_MYSTERY and draft.dungeon_key.is_empty():
		var pool: Array[String] = draft_mystery_pool()
		if pool.is_empty():
			return false
		draft.dungeon_key = pool[(hash([draft.seed, "mystery"]) & 0x7fffffff) % pool.size()]
	if not DraftRun.begin(content, draft):
		return false
	save_game()
	return true


## The duel against the next rival, with the draft's own player (base HP, the drafted gear and items, the drafted deck).
func make_draft_battle() -> BattleContext:
	ensure_game()
	var rival: Dictionary = DraftRun.next_rival(draft)
	var stand_in: PlayerProfile = DraftRun.player_profile(content, draft, profile)
	var context: BattleContext = BattleContext.new()
	context.game = DraftRun.build_game(content, draft, stand_in, rival, rng.randi() % 1000000 + 1)
	context.ai = AIPlayer.for_foe(ZoneDecks.personality(content, str(rival.get("ai", "Balanced"))), DraftRun.skill(), str(rival.get("name", "Rival")))
	context.enemy_name = str(rival.get("name", "Rival"))
	context.enemy_icon = "lorc/card-pick"
	context.draft = true
	context.draft_profile = stand_in
	# the house table (BB-SHUFFLE, Batch 20) for every draft fight, at Trey's cart and in the Shuffle House alike
	context.board_key = "draft"
	# the owner, Nov 23: what the rival wears shows as battle effects under their name, as in other fights
	context.rule_badges = DraftRun.rival_badges(content, rival)
	return context


func start_draft_fight() -> bool:
	if draft == null or draft.phase != DraftState.PHASE_RUN or draft.is_finished() or draft.is_dungeon():
		return false
	var context: BattleContext = make_draft_battle()
	save_game()
	_draft_real_profile = profile
	profile = context.draft_profile  # the battle screen, the item bar and item use all read Session.profile
	start_battle(context)
	return true


func _complete_draft_battle(context: BattleContext) -> void:
	if draft_dungeon_active:
		_complete_draft_dungeon_battle(context)
		return
	var challenge: String = draft.challenge_id if draft != null else ""
	resolve_draft_battle(context)
	if in_zone():
		SceneManager.change_scene(zone_def().scene_path)
	else:
		_back_to_shuffle_house(challenge)
		SceneManager.go_to_town()


## The books of a finished draft fight (no scene change, so tests can run it): the real profile comes back, the win or loss is
## counted, and when the run is over its rewards are paid. Returns the result the draft screen shows.
func resolve_draft_battle(context: BattleContext) -> Dictionary:
	if _draft_real_profile != null:
		profile = _draft_real_profile
		_draft_real_profile = null
	feats.watcher.detach()
	if draft == null:
		return {}
	var won: bool = context.game != null and context.game.winner == 0
	context.won = won
	var over: bool = DraftRun.record(draft, won)
	var result: Dictionary = {"won": won, "over": over, "wins": draft.wins, "losses": draft.losses, "enemy": context.enemy_name}
	if over:
		result["reward"] = _pay_draft_rewards()
	pending_draft_result = result
	save_game()
	return result


## Pays a finished table run once: gold and XP by its wins, the pack of a full win, the first-win bonus and flag, the counters
## the draft quests watch. A finished draft also opens the Shuffle House when the fourth zone draft was the one just won.
func _pay_draft_rewards() -> Dictionary:
	if draft == null or draft.rewarded:
		return draft.result if draft != null else {}
	var won_flag: StringName = StringName(DraftChallenges.won_flag(draft.challenge_id))
	var first: bool = draft.full_win() and not flag(won_flag)
	var pay: Dictionary = DraftChallenges.reward(draft.wins, draft.full_win(), first, draft.challenge_id, draft.paths, flag(MultiPathLock.FLAG_UNLOCKED), draft.seed)
	if DraftArena.kind_of(draft.challenge_id) == DraftArena.KIND_DAILY:
		# Nov 29 (the owner): the Draft of the Day pays its prize once per day. Nov 29 night (the owner): only a WINNING run (three
		# wins) is paid the day's prize and claims the day. A run that falls short keeps the purse of its wins, claims nothing, and
		# the player may try again that day until they win. Once the day is claimed, every run that day pays nothing.
		var today: int = daily_today()
		if not DailyPrize.available(CampaignSlots.active, today, counter(DAILY_CLAIM_COUNTER)):
			pay = DraftChallenges.no_prize()
		elif not draft.full_win():
			pay["daily_open"] = true
		elif DailyPrize.claim(CampaignSlots.active, today, counter(DAILY_CLAIM_COUNTER), save_enabled):
			counters[DAILY_CLAIM_COUNTER] = today
			pay["daily_prize"] = true
		else:
			pay = DraftChallenges.no_prize()
	add_gold(int(pay["gold"]))
	pending_level_ups.append_array(add_xp(int(pay["xp"])))
	for pack: Variant in pay.get("packs", []) as Array:
		if PackCatalog.find(str(pack)) != null:
			add_pack(str(pack), 1)
	draft.rewarded = true
	draft.result = pay
	bump_counter("draft_runs_finished")
	bump_counter("draft_finished:%s" % DraftArena.kind_of(draft.challenge_id))
	if draft.full_win():
		bump_counter("draft_runs_won")
		bump_counter("draft_won_kind:%s" % DraftArena.kind_of(draft.challenge_id))
		if draft.losses == 0:
			bump_counter("draft_flawless")  # the feat "Three and Oh"
		set_flag(won_flag)
		# Fable Nov 24: a Classic, High Rollers or Draft of the Day win with two, three or four Paths counts for that set of Paths
		# (the quests "Two of a Kind", "Three's Company" and "Full House"; the flags of the separate tables of Nov 23)
		if DraftArena.mode_of(draft.challenge_id) == DraftArena.MODE_CLASSIC or DraftArena.mode_of(draft.challenge_id) == DraftArena.MODE_HIGH:
			var goal: String = DraftArena.paths_goal_flag(draft.paths)
			if not goal.is_empty():
				set_flag(StringName(goal))
	open_shuffle_house_if_due()
	refresh_quests()
	return pay


## Nov 29: the day the Draft of the Day's prize was last paid in this campaign (`DailyPrize.day_number`), kept in the save beside the
## account file's record so neither an older save nor a deleted file brings the prize back.
const DAILY_CLAIM_COUNTER: String = "draft_daily_claim_day"
## Tests set a day number here to walk the calendar; -1 reads the system clock.
var daily_day_override: int = -1


func daily_today() -> int:
	return daily_day_override if daily_day_override >= 0 else DailyPrize.day_number()


## True when today's Draft of the Day prize is already paid, by a three-win run (or locked by the clock rule): a run can still be
## played, for nothing.
func daily_prize_claimed() -> bool:
	return DailyPrize.claimed(CampaignSlots.active, daily_today(), counter(DAILY_CLAIM_COUNTER))


## The Shuffle House opens (its flag is set, once) when all four zone drafts are won or three zones are freed. True when it
## opened with this call. Called after a draft, after a zone is freed and when a save loads.
func open_shuffle_house_if_due() -> bool:
	if flag(StringName(DraftChallenges.ARENA_FLAG)) or not DraftArena.is_open(flags):
		return false
	set_flag(StringName(DraftChallenges.ARENA_FLAG))
	offer_auto_quests()
	if toasts != null:
		toasts.show_toast("The Shuffle House has opened its doors: the big striped house on the lawn north-east of Crosspath's square (follow the cobbled path past Pip's).", UIStyle.GOLD, CardIcons.ui("fountain"))
	return true


## After a full win (three wins at a table, or a dungeon cleared): keeps one drafted card in the collection (once per draft).
func draft_keep(card_id: String) -> bool:
	if draft == null or not draft_can_keep(card_id) or not DraftRun.keep(draft, card_id):
		return false
	var card: CardData = card_by_id(card_id)
	if card != null:
		add_cards([card] as Array[CardData])
	save_game()
	return true


## Dec 9 night (Part B3): a draft still offers cards the player has not unlocked, but the kept card must be one they have.
## Dec 10 (Part D2, the owner: the first rule locked far too much): only a REWARD-LOCKED card (`CardAvailability`: a zone boss,
## a mini dungeon's signature card, Trey, the Wanderer, Bellows, the four-Path legendary and the like, earned from a quest, a
## dungeon or a boss) is "Not unlocked yet", until the player has earned its first copy. A card that packs or Auntie Alembic
## can give may be kept whether the player owns one or not: that is how a multi-Path collection grows. A card of three or four
## Paths stays sealed until Primm is defeated (`MultiPathLock`), and a foe's own card is never kept.
const KEEP_LOCKED_HINT: String = "Not unlocked yet: earn your first copy to keep it."
const KEEP_SEALED_HINT: String = "Sealed: cards of three or four Paths are sealed until {villain} is defeated."
const KEEP_ENEMY_HINT: String = "A foe's own card: it can't be kept."
const KEEP_NONE_LINE: String = "None of these cards can be kept yet, so there is no card to keep this time."


func draft_can_keep(card_id: String) -> bool:
	return draft_keep_block(card_id).is_empty()


## Why `card_id` cannot be the kept card ("" when it can): see above.
func draft_keep_block(card_id: String) -> String:
	var card: CardData = card_by_id(card_id)
	if card == null:
		return KEEP_LOCKED_HINT
	if MultiPathLock.blocks(card, earned_cards_map()):
		return Villain.fill(KEEP_SEALED_HINT)
	if CardAvailability.is_enemy_only(card):
		return KEEP_ENEMY_HINT
	if CardAvailability.is_reward_locked(card) and not earned_cards_map().has(card.id):
		return KEEP_LOCKED_HINT
	return ""


## The few words on a card that cannot be kept ("Not unlocked yet", "Sealed", "A foe's card").
func draft_keep_tag(card_id: String) -> String:
	var block: String = draft_keep_block(card_id)
	if block.is_empty():
		return ""
	if block == KEEP_ENEMY_HINT:
		return "A foe's card"
	return "Not unlocked yet" if block == KEEP_LOCKED_HINT else "Sealed"


## True when the draft deck holds at least one card that may be kept.
func draft_has_keepable() -> bool:
	if draft == null:
		return false
	for id: String in draft.cards:
		if draft_can_keep(id):
			return true
	return false


## Puts the finished draft away (or gives up one in progress).
func close_draft() -> void:
	draft = null
	pending_draft_result = {}
	save_game()


# ---- Dungeon drafts (Fable big pass Nov 23, Part 4) --------------------------------------------------------------------------------


## Walks into the draft's dungeon with the drafted deck: one HP pool (the base HP of the player's level with the drafted gear),
## the dungeon's own map and foes (the Shuffled Halls has its cast of rival drafters). The real profile and deck come back in
## `resolve_draft_dungeon`. False when the draft is not at its dungeon's door.
func start_draft_dungeon() -> bool:
	if not prepare_draft_dungeon():
		return false
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")
	return true


## The state changes of `start_draft_dungeon` (no scene change, so tests can run it).
func prepare_draft_dungeon() -> bool:
	if draft == null or not draft.is_dungeon() or draft.phase != DraftState.PHASE_RUN or draft.is_finished() or draft_dungeon_active:
		return false
	var plan: DungeonCatalog.Blueprint = MainDungeons.blueprint(draft.dungeon_key) if MainDungeons.has_def(draft.dungeon_key) else null
	if plan == null:
		return false
	save_game()
	var stand_in: PlayerProfile = DraftRun.player_profile(content, draft, profile)
	for item: ItemData in stand_in.owned_items:
		stand_in.item_uses_remaining[item.id] = 99  # one use in each fight of the dungeon (the per-battle limit still holds)
	_draft_real_profile = profile
	_draft_real_deck = deck
	profile = stand_in
	deck = DraftEngine.build_deck(content, draft)
	_clear_dungeon_mode()
	dungeon_key = draft.dungeon_key
	dungeon_map = MainDungeons.build_map(dungeon_key)
	var sources: Array[ModifierSource] = []
	if dungeon_key == PathologyLab.DUNGEON_ID and DungeonRules.player_source(dungeon_key) != null:
		sources.append(DungeonRules.player_source(dungeon_key))
	run = DungeonRun.enter(profile, deck, sources)
	if dungeon_key == ShatteredGallery.DUNGEON_ID:
		pass  # Nov 25 night (Part D.2): the Silver Reserve is chosen at the Cracked Frame (1 of 3 boons), as in a story run
	run.hp = run.max_hp()
	AudioMix.set_mirror_music(dungeon_key == ShatteredGallery.DUNGEON_ID)
	mini_active = true
	town_side_active = true
	main_dungeon_active = false
	draft_dungeon_active = true
	boss_phase = 0
	boss_phase_pending = false
	dungeon_story_seen = []
	dungeon_rules_intro_seen = false
	trial_finished = false
	pending_reward = null
	draft_cash_out_pending = false
	# Fable Nov 24: a hand-made foe whose HP is measured from the player's (the Shuffled Halls' dealers: a draft is played at the
	# base HP of the player's level) gets its number now, and its room card says what Paths it plays and what it wears
	var base_hp: int = ProgressionTable.row(clampi(draft.level, 1, ProgressionTable.MAX_LEVEL)).max_hp
	for node: DungeonMap.MapNode in dungeon_map.nodes:
		var rival: Dictionary = DraftRivals.for_room(draft, node.number)
		if not rival.is_empty():
			# a draft saved by the build of Nov 23: its room rivals stay
			node.enemy_name = str(rival.get("name", node.enemy_name))
			node.enemy_hp = int(rival.get("hp", node.enemy_hp))
			node.ai_name = str(rival.get("ai", node.ai_name))
			node.blurb = ("Boss: %s. The house always deals." if bool(rival.get("boss", false)) else ("A champion's table: %s." if bool(rival.get("champion", false)) else "%s is dealing here.")) % node.enemy_name
			continue
		var fighter: MainDungeonDef.Foe = MainDungeons.def(dungeon_key).foe(node.enemy_name) if not node.enemy_name.is_empty() else null
		if fighter == null:
			continue
		if fighter.has_hp_vs_player:
			node.enemy_hp = maxi(8, base_hp + fighter.hp_vs_player)
		var notes: PackedStringArray = []
		if not fighter.paths_text.is_empty():
			notes.append("Plays %s." % fighter.paths_text)
		for piece: EquipmentData in MainDungeons.equipment_of(content, dungeon_key, node.enemy_name):
			notes.append("Wears %s (%s)" % [piece.source_name, GearText.effect(piece)])
		if not notes.is_empty():
			node.blurb = "%s %s" % [node.blurb, " ".join(notes)]
	bump_counter("draft_dungeons_entered")
	if dungeon_key == DraftArena.HALLS_DUNGEON:
		bump_counter("draft_halls_played")
		refresh_quests()
	return true


## A fight of a draft dungeon is over: a loss ends the run; a win clears the room and, unless it was the boss, puts three cards
## on the table (the pick is made on the map: add one, swap one in, or pass).
func _complete_draft_dungeon_battle(context: BattleContext) -> void:
	var challenge: String = draft.challenge_id if draft != null else ""
	var over: Dictionary = resolve_draft_dungeon_battle(context)
	if bool(over.get("over", false)):
		_back_to_shuffle_house(challenge)
		SceneManager.go_to_town()
	else:
		SceneManager.change_scene("res://scenes/dungeon_map.tscn")


## The books of a draft dungeon's fight (no scene change). {"won", "over", "cleared"}.
func resolve_draft_dungeon_battle(context: BattleContext) -> Dictionary:
	feats.watcher.detach()
	if run == null or draft == null or dungeon_map == null:
		resolve_draft_dungeon(false)
		return {"won": false, "over": true, "cleared": false}
	run.finish_encounter(context.game)
	var won: bool = context.game != null and context.game.winner == 0 and not run.failed
	context.won = won
	if not won:
		resolve_draft_dungeon(false)
		return {"won": false, "over": true, "cleared": false}
	var room: DungeonMap.MapNode = dungeon_map.node(context.node_id)
	dungeon_map.complete(context.node_id)
	draft.fights_won += 1
	if context.is_boss:
		resolve_draft_dungeon(true)
		return {"won": true, "over": true, "cleared": true}
	DraftEngine.make_dungeon_offer(content, draft, room.number if room != null else draft.fights_won, room != null and room.kind == DungeonMap.Kind.ELITE)
	return {"won": true, "over": false, "cleared": false}


## Resolves the offer a draft dungeon put on the table (the pick after a fight, the Trade Counter, the Chained Vault): `option` < 0
## passes; `replace` is the index (in the draft's picks) of the deck card that leaves for the new one, -1 to simply add it.
func draft_dungeon_pick(option: int, replace: int = -1) -> bool:
	if draft == null or not draft_dungeon_active or not DraftEngine.dungeon_pick(draft, option, replace):
		return false
	deck = DraftEngine.build_deck(content, draft)
	if run != null:
		run.base_deck = deck
	return true


## Leaves the draft dungeon: retreat or a loss (`cleared` false), or the boss fell. The real profile and deck come back, the
## run is paid, and the Shuffle House opens again on the result. No scene change (tests run it); `finish_draft_dungeon` adds it.
func resolve_draft_dungeon(cleared: bool, cashed_out: bool = false) -> Dictionary:
	draft_cash_out_pending = false
	if _draft_real_profile != null:
		profile = _draft_real_profile
		_draft_real_profile = null
	if _draft_real_deck != null:
		deck = _draft_real_deck
		_draft_real_deck = null
	var key: String = dungeon_key
	var was_active: bool = draft_dungeon_active
	draft_dungeon_active = false
	run = null
	dungeon_map = null
	_clear_dungeon_mode()
	AudioMix.set_mirror_music(false)
	trial_finished = false
	pending_reward = null
	if draft == null or not was_active:
		return {}
	DraftRun.finish_dungeon(draft, cleared)
	var pay: Dictionary = _pay_draft_dungeon_rewards(key, cleared, cashed_out and not cleared)
	pending_draft_result = {"won": cleared, "over": true, "dungeon": true, "reward": pay, "enemy": ""}
	save_game()
	return pay


func finish_draft_dungeon(cleared: bool) -> void:
	var challenge: String = draft.challenge_id if draft != null else ""
	resolve_draft_dungeon(cleared)
	_back_to_shuffle_house(challenge)
	SceneManager.go_to_town()


## Fable Nov 24 (Part 4): cashing out at the Counting Halls - the run ends here with part of the prize (`rewards.dungeon.
## halls_cash_out` in the rules file) and it is NOT a win: no clear, no card to keep, no first-clear prize, no "won" flag.
func finish_draft_cash_out() -> void:
	var challenge: String = draft.challenge_id if draft != null else ""
	resolve_draft_dungeon(false, true)
	_back_to_shuffle_house(challenge)
	SceneManager.go_to_town()


## What a dungeon draft pays (once). Every run: gold and XP per fight won. A clear: the dungeon's own repeat-clear rewards (its
## gold and its pack), an extra pack on top (the owner's rule: more than a normal clear), and the card to keep. The Shuffled Halls
## pays its own sums, and its first clear a piece of draft equipment and a Gilded Pack as well.
func _pay_draft_dungeon_rewards(key: String, cleared: bool, cashed_out: bool = false) -> Dictionary:
	if draft == null or draft.rewarded:
		return draft.result if draft != null else {}
	var table: Dictionary = DraftRules.dungeon_rewards()
	var plan: DungeonCatalog.Blueprint = MainDungeons.blueprint(key) if MainDungeons.has_def(key) else null
	var after_primm: bool = flag(MultiPathLock.FLAG_UNLOCKED)
	var gold_pay: int = int(table.get("gold_per_fight_won", 0)) * draft.fights_won
	var xp_pay: int = int(table.get("xp_per_fight_won", 0)) * draft.fights_won
	var packs: Array[String] = []
	var won_flag: StringName = StringName(DraftChallenges.won_flag(draft.challenge_id))
	var first: bool = cleared and not flag(won_flag)
	var pay: Dictionary = {"dungeon": plan.dungeon_name if plan != null else "the dungeon", "cleared": cleared, "fights_won": draft.fights_won, "first_win": first, "keep_card": cleared, "packs": packs}
	var mystery: bool = DraftArena.kind_of(draft.challenge_id) == DraftArena.KIND_MYSTERY
	if cashed_out:
		# the Counting Halls: part of the prize, on top of the gold for the fights won
		var cash: Dictionary = {}
		if table.get("halls_cash_out", {}) is Dictionary:
			cash = table.get("halls_cash_out", {}) as Dictionary
		gold_pay += int(cash.get("gold", 0))
		xp_pay += int(cash.get("xp", 0))
		if not str(cash.get("pack", "")).is_empty():
			packs.append(str(cash.get("pack", "")))
		pay["cashed_out"] = true
	if cleared and plan != null and mystery:
		# Fable Nov 24: Mystery Mini pays a pack of that dungeon's Path (a General Pack when the dungeon has none), and its gold
		gold_pay += DungeonBuilder.SIDE_REPEAT_GOLD
		var mini_path: Affinity.Type = PackRules.path_for_zone(plan.zone_id) if DraftChallenges.ZONES.has(plan.zone_id) else Affinity.Type.NEUTRAL
		packs.append(PackRules.path_pack_id(mini_path) if mini_path != Affinity.Type.NEUTRAL else str(table.get("mystery_pathless_pack", "general_1")))
	elif cleared and plan != null:
		if key == DraftArena.HALLS_DUNGEON:
			gold_pay += int(table.get("halls_clear_gold", 0))
			xp_pay += int(table.get("halls_clear_xp", 0))
			packs.append("general_1")
			if first:
				gold_pay += int(table.get("halls_first_clear_gold", 0))
				xp_pay += int(table.get("halls_first_clear_xp", 0))
				packs.append(str(table.get("halls_first_clear_pack", "gilded_general")))
				var piece: EquipmentData = _draft_gear_prize()
				if piece != null and grant_equipment(piece):
					pay["equipment"] = piece.id
		else:
			var main: bool = DraftChallenges.ZONES.has(key)
			gold_pay += DungeonBuilder.MAIN_REPEAT_GOLD if main else DungeonBuilder.SIDE_REPEAT_GOLD
			var own_pack: String = PackRules.path_pack_id(PackRules.path_for_zone(key)) if main else plan.repeat_pack_id()
			if not own_pack.is_empty():
				packs.append(own_pack)
		packs.append(str(table.get("extra_pack_after_primm", "prismatic")) if after_primm else str(table.get("extra_pack", "gilded_general")))
	add_gold(gold_pay)
	pending_level_ups.append_array(add_xp(xp_pay))
	var paid: Array[String] = []
	for pack: String in packs:
		if PackCatalog.find(pack) != null:
			add_pack(pack, 1)
			paid.append(pack)
	pay["packs"] = paid
	pay["gold"] = gold_pay
	pay["xp"] = xp_pay
	draft.rewarded = true
	draft.result = pay
	bump_counter("draft_runs_finished")
	bump_counter("draft_finished:%s" % DraftArena.kind_of(draft.challenge_id))
	if cleared:
		bump_counter("draft_runs_won")
		bump_counter("draft_dungeons_cleared")
		bump_counter("draft_won_kind:%s" % DraftArena.kind_of(draft.challenge_id))
		set_flag(won_flag)
	refresh_quests()
	return pay


## The piece of draft equipment the Shuffled Halls' first clear guarantees: the first one the player does not own, the modest
## Uncommon pieces first (the quest rewards stay their quests').
func _draft_gear_prize() -> EquipmentData:
	var order: Array[String] = ["pocket_hourglass", "pathwork_waistcoat", "rolled_rulebook", "tinkers_wrench"]
	for id: String in DraftGear.MODEST:
		if not order.has(id):
			order.append(id)
	for id: String in ["lucky_pack_wrapper", "card_sleeve_gauntlets"]:
		order.append(id)
	for id: String in order:
		var piece: EquipmentData = content.equipment_piece(id)
		if piece != null and not owned_equipment_ids().has(id):
			return piece
	return null


# ---- Zone portals (Part G) ---------------------------------------------------------------

## Which placeholder zone (`ZonePortals.Info.id`) the placeholder scene should show.
var pending_zone_id: String = ""


func enter_zone_portal(zone_id: String) -> void:
	pending_zone_id = zone_id
	SceneManager.change_scene("res://scenes/zone_placeholder.tscn")


## Playtest v0.4.0 Part D: every victory counts for the armory quest ("win one fight, any fight"). The gatekeepers (corrupted NPCs), the
## town bosses (the Cairn, Shiro, the Vault) and the arena never counted before. Zone roamers (`resolve_zone_battle`), outskirts roamers
## (`resolve_town_battle`) and dungeon battles (`apply_rewards`) count in their own completion paths, so they are left out here.
func record_victory(context: BattleContext) -> void:
	bestiary_defeat(context.enemy_name)
	if not context.town_npc_id.is_empty() or context.is_graveyard_boss or context.is_ninja_boss or context.is_vault_boss or context.is_old_well_boss or not context.arena_id.is_empty():
		note_duel_won()


## Called by the battle screen when the player leaves the result panel.
func complete_battle(context: BattleContext) -> void:
	pending_battle = null
	end_item_battle()
	if context.draft:
		_complete_draft_battle(context)  # Draft mode: its own books (no victory record, no world pick; the real profile comes back first)
		return
	if context.won and not context.practice and not context.dev_battle:
		_battle_feats(context)
	else:
		feats.watcher.detach()
	flush_feat_toasts()
	if context.won:
		record_victory(context)
		grant_lieutenant_reward(context.enemy_name)
		queue_world_pick(context)
	save_game()  # Overnight Oct 18, Part 3: autosave after every battle (each branch below may save again with its rewards)
	if context.dev_battle:
		SceneManager.go_to_town()
		return
	if context.storeroom_battle:
		resolve_storeroom_battle(context)
		SceneManager.go_to_town()
		return
	if not context.arena_id.is_empty():
		_complete_arena_battle(context)
		return
	if not context.town_roamer_id.is_empty():
		_complete_town_battle(context)
		return
	if not context.town_npc_id.is_empty():
		_complete_npc_challenge(context)
		return
	if context.zone_battle:
		_complete_zone_battle(context)
		return
	if context.is_graveyard_boss:
		_complete_graveyard_challenge(context)
		return
	if context.is_old_well_boss:
		_complete_old_well_challenge(context)
		return
	if context.is_ninja_boss:
		_complete_ninja_challenge(context)
		return
	if context.is_vault_boss:
		_complete_vault_challenge(context)
		return
	if not in_dungeon():
		SceneManager.go_to_town()
		return
	run.finish_encounter(context.game)
	if not context.won or run.failed:
		# Fix pass Nov 7 (owner decisions D1, D2): this replaces the Nov 4-5 retry in place - a loss in the cave sends the hero back to the
		# forest clearing at full HP and the cave starts over (cards and gold won are kept; nothing else is lost).
		keep_cave_cards_in_deck()
		# Dec 8 (Part B4): the notice names the place the hero really wakes in (it said "the forest clearing" after every lost dungeon,
		# Crosspath's and the zones' too). Worked out before the run is put away.
		var loss_notice: String = loss_wake_notice()
		if wakes_in_town_square():
			has_town_return_position = false  # the square itself, never a spot kept from an earlier fight
		abandon_run(loss_notice)
		if not loss_notice.is_empty():
			toasts.show_toast(loss_notice, UIStyle.GOLD, CardIcons.ui("fountain"))
		return
	if context.boss_phase >= 0 and context.boss_phase < PrimmBoss.PHASES - 1:
		boss_phase = context.boss_phase + 1
		boss_phase_pending = true
		save_game()
		SceneManager.change_scene("res://scenes/dungeon_map.tscn")
		return
	dungeon_map.complete(context.node_id)
	var offer: RewardOffer = RewardOffer.new()
	offer.gold = context.gold_reward
	offer.xp = context.xp_reward
	offer.is_boss = context.is_boss
	offer.enemy_name = context.enemy_name
	offer.board_key = context.board_key
	offer.levels_gained = add_xp(context.xp_reward)
	_castle_room_won(context, offer)
	# Part C: the player's first time through the trial only ever offers cards of their own
	# chosen element, so the only on-color cards they own by the end are the 3 they picked here.
	# A later replay (intro_dungeon_cleared already true) is a normal dungeon with normal variety.
	if not profile.intro_dungeon_cleared and context.is_boss and context.card_choices > 0:
		# Dec 31 (Part E): the first boss's pick is a prize - every card Uncommon or better, one of them Epic, none at its cap
		offer.cards = RewardGenerator.first_boss_prize(content, profile.primary_affinity, rng, context.card_choices, earned_cards_map(), at_copy_cap)
		offer.prize_title = FIRST_BOSS_PRIZE_TITLE
		offer.prize_note = FIRST_BOSS_PRIZE_NOTE
	elif not profile.intro_dungeon_cleared:
		offer.cards = RewardGenerator.card_choices_for_color(content, profile.primary_affinity, rng, context.card_choices, context.is_boss, earned_cards_map())
	elif context.card_choices > 0 and _node_is_elite_or_boss(context):
		# Overnight Oct 23, Part 4: an elite's or boss's pick is themed to the fight (RewardPicks); a cleared one offers less.
		offer.cards = reward_pick(context, context.is_boss)
	else:
		offer.cards = RewardGenerator.card_choices(content, profile, rng, context.card_choices, context.is_boss, earned_cards_map(), offer_paths(context))
	# Cards Oct 27, Part 2: a main dungeon's boss always offers the dungeon's REWARD-LOCKED chase card until the player has earned it.
	_force_chase_card(offer, context)
	_castle_rarity_floor(offer.cards, context)
	# Oct 29, Phase 2 (the late sink): outside the tutorial's first run the pick can be rerolled once for gold, drawn the same way.
	if profile.intro_dungeon_cleared and not offer.cards.is_empty():
		offer.reroll_price = Economy.reroll_price(profile.level)
		var themed: bool = context.card_choices > 0 and _node_is_elite_or_boss(context)
		offer.reroll = func() -> Array[CardData]:
			var fresh: Array[CardData] = reward_pick(context, context.is_boss, false) if themed else RewardGenerator.card_choices(content, profile, rng, context.card_choices, context.is_boss, earned_cards_map(), offer_paths(context))
			var again: RewardOffer = RewardOffer.new()
			again.cards = fresh
			_force_chase_card(again, context)
			_castle_rarity_floor(again.cards, context)
			return again.cards
	pending_reward = offer
	trial_finished = context.is_boss
	SceneManager.change_scene("res://scenes/rewards.tscn")


## Fable Nov 21 castle (Parts 3 and 4): what winning an ally room of Primm's Castle adds. With its leader there (the zone is freed) the
## run gains that leader's help against Primm; without, the fight pays a fair sum instead. The Gilded Pantry's Mimic also leaves a
## Gilded Pack (its boon is chosen on the map afterwards: `CastleAllies.SPOILS_EVENT`).
func _castle_room_won(context: BattleContext, offer: RewardOffer) -> void:
	if not main_dungeon_active or dungeon_key != CastleAllies.DUNGEON_KEY or dungeon_map == null or run == null:
		return
	var room: DungeonMap.MapNode = dungeon_map.node(context.node_id)
	if room == null or room.kind == DungeonMap.Kind.BOSS:
		return
	var zone_id: String = CastleAllies.zone_of_room(dungeon_key, room.number)
	if not zone_id.is_empty():
		if CastleAllies.win_room(run, flags, dungeon_key, room.number).is_empty():
			offer.gold += CastleAllies.FAIR_REWARD_GOLD
		else:
			toasts.show_toast("%s will stand with you against Primm." % str(CastleAllies.LEADERS[zone_id]), UIStyle.GOLD, CardIcons.ui("fountain"))
	if room.number == CastleAllies.PANTRY_ROOM and add_pack(CastleAllies.SPOILS_PACK):
		toasts.show_toast("A Gilded Pack from the Pantry Mimic's hoard.", UIStyle.GOLD, CardIcons.ui("fountain"))


# ---- Overnight Oct 23, Part 4: the card pick after an elite or boss --------------------------------------------------------------


## How many times each elite or boss has been beaten with a pick (counter key per enemy name): a repeat offers a smaller pick.
const PICK_COUNTER: String = "pick_wins:%s"


## The themed choice of cards for beating this elite or boss (RewardPicks), counting the win.
func reward_pick(context: BattleContext, boss: bool, count_the_win: bool = true) -> Array[CardData]:
	var key: String = PICK_COUNTER % context.enemy_name
	var repeat: bool = (counter(key) > 1) if not count_the_win else (counter(key) > 0)
	if count_the_win:
		bump_counter(key)
	var owned: Dictionary = {}
	var caps: Dictionary = {}
	for source: Dictionary in [content.cards, content.multipath_cards]:
		for card: Variant in source.values():
			var data: CardData = card as CardData
			owned[data.id] = profile.owned_copies(data.id)
			caps[data.id] = copy_cap(data)
	# Cards Oct 27: a REWARD-LOCKED card earned once but converted since still counts as earned for the pick's availability check.
	for id: Variant in earned_cards.keys():
		if int(owned.get(id, 0)) <= 0:
			owned[id] = 1
	if flag(MultiPathLock.FLAG_UNLOCKED):
		owned[MultiPathLock.UNLOCK_KEY] = 1  # Fable Nov 21 (Part 3): after Primm the picks may hold three- and four-Path cards
	return RewardPicks.choose(content, rng, offer_paths(context), Affinity.Type.NEUTRAL, profile.level, boss, repeat, owned, caps, gatekeeper_pick_path(context))


## Nov 29 night (the owner's decision 4): the Paths a card offer after this fight leans to (`RewardPaths.source`) - the enemy
## deck's Paths, and in a Path zone that zone's Path. Never the Path the player chose at the start.
func offer_paths(context: BattleContext) -> Array[Affinity.Type]:
	var enemy: Array[Affinity.Type] = RewardPicks.deck_paths(foe_deck_of(context.game)) if context != null else ([] as Array[Affinity.Type])
	return RewardPaths.source(enemy, offer_zone_path())


## The Path of the Path zone the player is fighting in: its roads and its own dungeons. NEUTRAL in Crosspath, the Capital, the
## postgame dungeons (they use the enemy deck's Paths) and during a draft.
func offer_zone_path() -> Affinity.Type:
	if not in_zone() or zone_def() == null or draft_dungeon_active:
		return Affinity.Type.NEUTRAL
	if in_dungeon() and OPPONENT_HANDS.is_postgame_dungeon(dungeon_key):
		return Affinity.Type.NEUTRAL
	return ZoneEffects.path_of(zone_def().id)


## Fixes Oct 25, Part 1: a zone gatekeeper's pick offers only cards of that gatekeeper's Path (Brick Bronson: Beefcake, Prudence Pallor:
## Necrocrat, Chef Gravois: Gourmand, Moss Mulligan: Refusemancer). -1 for every other fight.
static func gatekeeper_pick_path(context: BattleContext) -> int:
	if context == null or not CorruptedNpcs.IDS.has(context.town_npc_id):
		return -1
	return int(CorruptedNpcs.element(context.town_npc_id))


## Every card the foe's seat played with (deck, hand, field, Refuse Pile, traps), as a Deck - for its Paths.
static func foe_deck_of(game: GameState) -> Deck:
	var made: Deck = Deck.new()
	if game == null or game.players.size() < 2:
		return made
	var foe: PlayerState = game.players[1]
	for zone: Array[CardInstance] in [foe.deck, foe.hand, foe.field, foe.refuse_pile, foe.traps, foe.infrastructure]:
		for card: CardInstance in zone:
			if not card.is_token():
				made.cards.append(card.data)
	return made


func _node_is_elite_or_boss(context: BattleContext) -> bool:
	if context.is_boss:
		return true
	var node: DungeonMap.MapNode = dungeon_map.node(context.node_id) if dungeon_map != null else null
	return node != null and node.difficulty == DungeonMap.Difficulty.ELITE


## Whether a won world battle (not a dungeon node) was an elite's or a boss's: the gatekeepers, the town bosses, the zone elites, the
## Quota rematch and the arena's tier 2 and 3 battles. Returns "boss", "elite" or "".
func world_pick_kind(context: BattleContext) -> String:
	if context.is_vault_boss:
		# Dec 13 (Part B): the Warden is four trials; his boss pick comes once, with the last one (it is asked before the win is saved)
		return "boss" if VaultTrials.is_last_open(flags, context.vault_trial as Affinity.Type) else ""
	if context.is_graveyard_boss or context.is_ninja_boss or context.is_old_well_boss:
		return "boss"
	if not context.town_npc_id.is_empty():
		return "elite"
	if context.zone_battle and (EncounterCatalog.ZONE_ELITES.has(context.zone_enemy_type) or context.zone_enemy_type == Lieutenants.YARDS_SPOT):
		return "elite"
	if not context.arena_id.is_empty():
		var encounter: ArenaEncounter = ArenaDefs.find(context.arena_id)
		if encounter != null and not encounter.is_puzzle() and encounter.tier >= 2:
			return "boss" if encounter.tier >= 3 else "elite"
	return ""


## After a won world elite or boss: a "choose a card" box queued for the world scene (the popup calls `take_reward_pick`).
func queue_world_pick(context: BattleContext) -> void:
	if in_dungeon() or context.practice or context.dev_battle or profile == null:
		return
	var kind: String = world_pick_kind(context)
	if kind.is_empty():
		return
	var summary: RewardSummary = RewardSummary.new()
	summary.title = context.enemy_name.get_slice(",", 0)
	summary.subtitle = "Beaten. Choose a card for your collection."
	summary.card_choices = reward_pick(context, kind == "boss")
	if not summary.card_choices.is_empty():
		# Oct 29, Phase 2 (the late sink): the pick can be rerolled once for gold; the fresh set is drawn the same way, the win not counted again.
		summary.reroll_price = Economy.reroll_price(profile.level)
		summary.reroll = func() -> Array[CardData]: return reward_pick(context, kind == "boss", false)
		pending_popups.append(summary)


## Oct 29, Phase 2: pays the pick's reroll price and replaces its cards (once per pick). False when it cannot be rerolled or the gold is short.
func reroll_reward_pick(summary: RewardSummary) -> bool:
	if summary == null or not summary.can_reroll() or gold < summary.reroll_price:
		return false
	var fresh: Array[CardData] = summary.reroll.call() as Array[CardData]
	if fresh.is_empty():
		return false
	spend_gold(summary.reroll_price)
	summary.card_choices = fresh
	summary.picked = null
	summary.rerolled = true
	bump_counter("picks_rerolled")
	return true


## Fable Nov 12c (A10b, owner decision on inbox "Fable Nov 12" item 11): every fight of Primm's Castle (its fights are level 21 and up)
## offers at least one Uncommon or better among its three reward cards. The reroll keeps the floor.
const CASTLE_REWARD_FLOOR: CardEnums.Rarity = CardEnums.Rarity.UNCOMMON


func in_castle_run() -> bool:
	return main_dungeon_active and dungeon_key == CapitalZone.ID


func _castle_rarity_floor(cards: Array[CardData], context: BattleContext) -> void:
	if in_castle_run() and not cards.is_empty():
		RewardGenerator.with_rarity_floor(cards, content, profile, rng, CASTLE_REWARD_FLOOR, context != null and context.is_boss, earned_cards_map(), offer_paths(context))


func _force_chase_card(offer: RewardOffer, context: BattleContext) -> void:
	if context.is_boss and main_dungeon_active and not offer.cards.is_empty():
		var chase: CardData = card_by_id(DungeonSignatures.boss_pick_id(dungeon_key))
		if chase != null and not earned_cards_map().has(chase.id) and not offer.cards.has(chase):
			offer.cards[offer.cards.size() - 1] = chase


## Oct 29, Phase 2: pays a dungeon pick's reroll price and replaces its cards (once per pick). False when it cannot be rerolled or the gold is short.
func reroll_dungeon_pick(offer: RewardOffer) -> bool:
	if offer == null or not offer.can_reroll() or gold < offer.reroll_price:
		return false
	var fresh: Array[CardData] = offer.reroll.call() as Array[CardData]
	if fresh.is_empty():
		return false
	spend_gold(offer.reroll_price)
	offer.cards = fresh
	offer.taken = null
	offer.rerolled = true
	bump_counter("picks_rerolled")
	return true


## The card chosen from a world pick (null = skipped); an extra copy over the cap converts to essence as usual.
func take_reward_pick(card: CardData) -> void:
	if card == null or profile == null:
		return
	add_cards([card] as Array[CardData])
	save_game()


## Oct 21: the first win against one of Primm's lieutenants (any of their fights) pays their relic, shown as a reward box back in the world.
## Returns the lieutenant's id, or "" when this was not a first win against one.
func grant_lieutenant_reward(enemy_name: String) -> String:
	var id: String = Lieutenants.for_enemy(enemy_name)
	if id.is_empty() or flag(Lieutenants.flag_beaten(id)):
		return ""
	flags[str(Lieutenants.flag_beaten(id))] = true
	var piece: EquipmentData = content.equipment_piece(Lieutenants.reward_id(id)) if content != null else null
	if piece != null and grant_equipment(piece):
		var summary: RewardSummary = RewardSummary.new()
		summary.title = enemy_name.get_slice(",", 0)
		summary.subtitle = "Beaten. They left something behind."
		summary.equipment.append(piece)
		pending_popups.append(summary)
	return id


## Applies the rewards the player chose. The card (if any) joins the collection; in the tutorial cave's first run it also joins the
## run's deck (`DungeonRun.gain_card`, the picks that build the starting deck). Cards Oct 27, Part 3: everywhere else the deck is the
## player's to build at the Deck Station. Returns true when the dungeon continues (the caller then goes back to the map); false after
## the boss, when the trial-complete step follows.
func apply_rewards() -> bool:
	if pending_reward != null:
		note_duel_won()
		add_gold(pending_reward.gold)
		if pending_reward.taken != null:
			# Overnight Nov 7-8, Part 0 (critic CF #4): a pick at its copy cap converts and does NOT also join the run's deck.
			var capped: bool = at_copy_cap(pending_reward.taken)
			add_cards([pending_reward.taken] as Array[CardData])
			if rewards_go_to_deck() and not capped:
				run.gain_card(pending_reward.taken)
	pending_reward = null
	save_game()
	return not trial_finished


## Clears the run's dungeon bookkeeping once the boss falls. On the very first clear (Part C),
## this is what actually unlocks the town: the run's current deck (42-card starter + the 3
## on-element reward picks = 45, a real legal deck) becomes the player's real deck, and
## `intro_dungeon_cleared`/`trial_cleared` are set - there is no separate deck-choice step any
## more. On a replay, both are already set and there is nothing left to unlock.
func complete_trial() -> void:
	trial_finished = false
	# Cards Oct 27, Part 3: only the first clear builds the deck from the run; a replay leaves the player's deck exactly as it is.
	if run != null and not profile.intro_dungeon_cleared:
		deck = run.deck_after_run()  # Fable Nov 12c (A1): the card the Hollow Well took for the run is back in the deck
		deck.deck_name = DECK_NAME
		# Safety net (older rule: the well could cost a card, D51/D62) - normally the 3
		# reward picks infrastructure exactly on 45, but if the challenge went badly the player would
		# otherwise walk into town one card short of a legal deck. A basic infrastructure of their own
		# color always keeps it legal without changing the "3 on-element picks" story.
		if deck.size() < DeckValidator.MIN_DECK_SIZE:
			var infra: CardData = content.infrastructure[int(profile.primary_affinity)] as CardData
			while deck.size() < DeckValidator.MIN_DECK_SIZE:
				deck.cards.append(infra)
	profile.intro_dungeon_cleared = true
	set_flag(&"trial_cleared")
	run = null
	dungeon_map = null
	if not cleared_dungeons.has(TrialOfTheHollow.DUNGEON_NAME):
		cleared_dungeons.append(TrialOfTheHollow.DUNGEON_NAME)
	EventBus.collection_changed.emit()
	save_game()


## Overnight Nov 4-5, Part 8: true inside the tutorial cave (the intro trial, before Crosspath), where a lost fight is retried on the spot
## at full HP instead of ending the run.
## Fix pass Nov 7 (D1): retired - a cave loss always respawns in the forest clearing now; kept false for old callers.
func tutorial_retry_on_loss() -> bool:
	return false


## Overnight Nov 16 (critic S1, finding 5): in the first cave a reward card "joins your deck", and after a loss it was only in the
## collection (Deck 0/3, Own 1): the next try started without it. The cards won on a lost first run stay in the deck.
func keep_cave_cards_in_deck() -> void:
	if run == null or profile == null or profile.intro_dungeon_cleared or deck == null:
		return
	for card: CardData in run.gained_cards:
		deck.cards.append(card)


const CAVE_LOSS_NOTICE: String = "You come round in the forest clearing at full HP. The cave starts over; the cards and gold you won are kept."


## Dec 8 (Part B4): where a lost dungeon run wakes the hero, as the notice says it: the forest clearing (the first cave before the town is
## reached, the Path-ology Lab), Crosspath's town square (the cave later, and the dungeons entered from the town), or the zone's hub (a
## zone's main and side dungeons; the zone's own wake scene then says the rest). "" for a draft dungeon: it ends at the Shuffle House with
## its own results.
func loss_wake_place() -> String:
	if draft_dungeon_active:
		return ""
	if mini_active and dungeon_key == PathologyLab.DUNGEON_ID:
		return "the forest clearing"
	if (main_dungeon_active or mini_active) and not town_side_active and zone_run != null and ZoneDefs.has_def(zone_run.zone_id):
		var name: String = ZoneDefs.get_def(zone_run.zone_id).display_name
		return "the hub of %s" % (("the " + name.substr(4)) if name.begins_with("The ") else name)
	if flag(&"trial_cleared"):
		return "Crosspath's town square"
	return "the forest clearing"


## True when a loss right now puts the hero in Crosspath's town square.
func wakes_in_town_square() -> bool:
	return loss_wake_place() == "Crosspath's town square"


## The notice for a lost dungeon run ("" when there is none). The first cave keeps its exact wording (`CAVE_LOSS_NOTICE`).
func loss_wake_notice() -> String:
	var place: String = loss_wake_place()
	if place.is_empty():
		return ""
	var cave: bool = not main_dungeon_active and not mini_active
	if cave and place == "the forest clearing":
		return CAVE_LOSS_NOTICE
	return "You come round in %s at full HP. The %s starts over; the cards and gold you won are kept." % [place, "cave" if cave else "dungeon"]


func abandon_run(notice: String = "") -> void:
	if draft_dungeon_active:
		finish_draft_dungeon(false)  # Fable big pass Nov 23: a draft dungeon ends at the Shuffle House, with its consolation
		return
	if main_dungeon_active:
		finish_main_dungeon(false, run != null and (run.failed or run.hp <= 0))
		return
	if mini_active:
		finish_mini_dungeon(false, run != null and (run.failed or run.hp <= 0))
		return
	run = null
	dungeon_map = null
	trial_finished = false
	pending_reward = null
	town_notice = notice
	save_game()
	if flag(&"trial_cleared"):
		SceneManager.go_to_town()
	else:
		# The town has not unlocked yet - a loss in the intro trial sends the player back to
		# the starting area to try again, not to a town they have not reached.
		SceneManager.go_to_start_area()


# ---- Debug helpers (packs) ---------------------------------------------------------------------------------


## Debug: one of every pack kind in the inventory (for the Dev Shrine and the e2e runs).
func grant_dev_packs(amount: int = 1) -> void:
	for pack: PackData in PackCatalog.all():
		add_pack(pack.id, amount)


## Debug: frees a zone as if its dungeon had been cleared for the first time (flag only; no rewards).
func dev_free_zone(zone_id: String) -> void:
	flags[str(ZoneCompletion.flag_name(zone_id))] = true
	_sync_freed_stories()
	sync_path_limit()
	refresh_quests()


# ---- Cosmetics (hats, cloaks, dyes: purely visual) ---------------------------------------------------------------------------------


## Adds a hat or cloak to the wardrobe. False for unknown ids or items already owned. Pass `announce` to toast it.
func grant_cosmetic(item_id: String, announce: bool = false) -> bool:
	if not cosmetics.grant(item_id):
		return false
	EventBus.cosmetics_changed.emit()
	if announce:
		var item: CosmeticData = CosmeticCatalog.find(item_id)
		town_notice = "New %s: %s! (open the wardrobe with T)" % [item.slot_name().to_lower(), item.display_name]
	save_game()
	return true


## Buys a cosmetic at the tailor: pays the price (the vendor discount does not apply to clothes) and adds it.
func buy_cosmetic(item_id: String) -> bool:
	var item: CosmeticData = CosmeticCatalog.find(item_id)
	if item == null or not item.is_for_sale() or cosmetics.owns(item_id):
		return false
	if not Condition.met(item.unlock, unlock_state()):
		return false
	if not SpriteCosmetics.art_ready(item):
		return false  # the art is not imported yet ("arriving soon")
	if not spend_gold(item.price):
		return false
	cosmetics.grant(item_id)
	bump_counter("cosmetics_bought")
	EventBus.cosmetics_changed.emit()
	save_game()
	return true


## Applies a (previewed) look: the equipped hat/cloak and dyes copied from `look`.
func apply_look(look: CosmeticState) -> void:
	cosmetics.hat_id = look.hat_id if cosmetics.owns(look.hat_id) else ""
	cosmetics.cloak_id = look.cloak_id if cosmetics.owns(look.cloak_id) else ""
	var dye: int = Dye.clamp_index(look.cloak_dye)
	cosmetics.cloak_dye = dye if cosmetics.owns_dye(dye) else cosmetics.cloak_dye
	EventBus.cosmetics_changed.emit()
	save_game()


## Fix pass Nov 4 (Part 3.3): buys one cloak dye at Pip's (`Dye.PRICE`). False when owned already or the gold is short.
func buy_dye(index: int) -> bool:
	if index < 0 or index >= Dye.count() or cosmetics.owns_dye(index):
		return false
	if not spend_gold(Dye.PRICE):
		return false
	cosmetics.grant_dye(index)
	bump_counter("cosmetics_bought")
	EventBus.cosmetics_changed.emit()
	save_game()
	return true



# ---- Chest rewards (polish round) ---------------------------------------------------------------------------------------------------------


## Pays out one hidden chest's contents and describes them for the reward box. `reward` is a chest table row: gold (int), item (item id), card (card id),
## equipment (equipment id), cosmetic (cosmetic id), pack (pack id) and xp (int), any of them optional (a missing/empty value means "none of that").
## The caller marks the chest found (`discover_secret`) and saves.
func grant_chest_reward(reward: Dictionary, title: String = "Hidden chest") -> RewardSummary:
	var summary: RewardSummary = RewardSummary.new()
	summary.kind = RewardSummary.Kind.CHEST
	summary.title = title
	var gold_amount: int = Economy.chest_gold(int(reward.get("gold", 0)))  # Overnight Nov 7-8, Part 2.4
	if gold_amount > 0:
		add_gold(gold_amount)
		summary.gold = gold_amount
	var item_id: String = str(reward.get("item", ""))
	if not item_id.is_empty() and content.item(item_id) != null:
		add_item(content.item(item_id))
		summary.items.append(content.item(item_id))
	var card_id: String = str(reward.get("card", ""))
	if not card_id.is_empty() and card_by_id(card_id) != null:
		add_cards([card_by_id(card_id)] as Array[CardData])
		summary.cards.append(card_by_id(card_id))
	var equipment_id: String = str(reward.get("equipment", ""))
	if not equipment_id.is_empty():
		var piece: EquipmentData = content.equipment_piece(equipment_id)
		if piece != null and grant_equipment(piece):
			summary.equipment.append(piece)
		elif content.item(str(reward.get("or_item", ""))) != null:
			# Fable Nov 14: a treasure chest whose piece the hero already owns holds its stand-in item instead (never an empty-handed chest)
			add_item(content.item(str(reward["or_item"])))
			summary.items.append(content.item(str(reward["or_item"])))
	var cosmetic_id: String = str(reward.get("cosmetic", ""))
	if not cosmetic_id.is_empty() and grant_cosmetic(cosmetic_id):
		summary.cosmetics.append(CosmeticCatalog.find(cosmetic_id).display_name)
	var pack_id: String = str(reward.get("pack", ""))
	if not pack_id.is_empty() and add_pack(pack_id):
		var pack: PackData = PackCatalog.find(pack_id)
		summary.add_pack(pack_id, pack.display_name if pack != null else pack_id)
	var xp_amount: int = int(reward.get("xp", 0))
	if xp_amount > 0:
		summary.xp = xp_amount
		var gained: Array[LevelData] = add_xp(xp_amount)
		pending_level_ups.append_array(gained)
		for row: LevelData in gained:
			summary.levels_reached.append(row.level)
	return summary


# ---- Feats (Overnight Oct 28, Part 3; core/feats, docs/design/feats.md) -------------------------------------------------


## What the state feats are scored against: flags, counters, zones freed, collection percent, cleared dungeons, quests started or done,
## level, arena clears and the deck's Path count.
func feats_snapshot() -> Dictionary:
	var quests: Array[String] = []
	for quest: QuestData in QuestCatalog.all():
		if quest_log.is_active(quest.id) or quest_log.is_completed(quest.id):
			quests.append(quest.id)
	return {
		"flags": flags, "counters": counters, "zones": completed_zone_count(), "collection": collection_percent() if profile != null else 0,
		"cleared_dungeons": cleared_dungeons, "quests": quests, "level": profile.level if profile != null else 0,
		"arena_cleared": arena_cleared_count(), "deck_paths": deck.colors().size() if deck != null else 0, "postgame": flag(&"postgame_unlocked"),
	}


## Re-checks every state feat (after a flag, counter, zone or collection change). `announce` false (a load) shows one summary toast.
func check_feats(announce: bool = true) -> void:
	sync_sleeves(announce)  # Dec 3 sleeves: the same moments (a flag set, a zone freed, a save loaded) unlock card sleeves
	if _feats_busy or profile == null:
		return
	_feats_busy = true
	var earned: Array[String] = feats.evaluate(feats_snapshot())
	_feats_busy = false
	_feats_earned(earned, announce)


## A won battle: the battle's facts plus the watcher's moments.
func _battle_feats(context: BattleContext) -> void:
	var hp_left: int = 0
	var flawless: bool = false
	if context.game != null and context.game.players.size() > 0:
		var me: PlayerState = context.game.players[0]
		hp_left = me.hp
		flawless = me.hp >= me.max_hp
	var info: Dictionary = {"boss": context.is_boss, "flawless": flawless, "hp_left": hp_left, "deck_paths": deck.colors().size() if deck != null else 0}
	_feats_earned(feats.on_battle(info), true)
	check_feats()


## Records the feats for the account, pays each reward once per account and shows the toast(s).
func _feats_earned(ids: Array[String], announce: bool) -> void:
	if ids.is_empty():
		return
	var quiet: Array[String] = []
	for id: String in ids:
		var def: FeatDefs.Def = FeatDefs.find(id)
		if def == null:
			continue
		var first: bool = FeatAccount.record(id, save_enabled)
		var reward: String = ""
		if first and (save_enabled or pay_feat_rewards):
			if def.reward_gold > 0:
				gold += def.reward_gold
				EventBus.gold_changed.emit(gold)
			if def.reward_essence > 0 and profile != null:
				for path: Affinity.Type in Affinity.colored_types():
					profile.add_essence(path, def.reward_essence)
			reward = def.reward_text()
		if announce:
			_feat_toast_queue.append("Feat: %s%s" % [def.name, "" if reward.is_empty() else "  (+%s)" % reward])
			_feat_toast_icons.append(FeatDefs.icon_for(def, true))
		else:
			quiet.append(def.name)
	flush_feat_toasts()
	if not quiet.is_empty() and toasts != null:
		toasts.show_toast("%d feat%s recorded from this save" % [quiet.size(), "" if quiet.size() == 1 else "s"], UIStyle.GOLD, CardIcons.ui("level_badge"))
	EventBus.collection_changed.emit()


## Shows the queued feat toasts (with the sting) unless a battle is pending; `complete_battle` calls it once the battle is over.
func flush_feat_toasts() -> void:
	flush_sleeve_notices()  # Dec 3 sleeves: the same moment (the battle is over)
	if _feat_toast_queue.is_empty() or pending_battle != null or toasts == null:
		return
	for index: int in range(_feat_toast_queue.size()):
		var text: String = _feat_toast_queue[index]
		var icon_id: String = _feat_toast_icons[index] if index < _feat_toast_icons.size() else ""
		# First-hour clarity (Phase 2): the first feat toast of a session says where the list lives.
		if not _feat_hint_shown:
			_feat_hint_shown = true
			text += "  -  Menu > Feats"
		var icon: Texture2D = IconArt.texture(icon_id, 48) if IconArt.has(icon_id) else CardIcons.ui("level_badge")
		toasts.show_toast(text, UIStyle.GOLD, icon)
	_feat_toast_queue = []
	_feat_toast_icons = []
	if AudioRegistry.has_id("STG-SECRET"):
		Audio.sting(&"STG-SECRET")
