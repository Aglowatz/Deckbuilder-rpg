class_name VaultTrials
extends RefCounted
## Dec 13 (Part B): the Warden of the Four Seals is four Path trials, one battle per Path, fought in any order from the cellar door.
## In a trial only cards of that trial's Path may be played (`Modifier.Kind.ONLY_PATH_PLAYS` on both seats: units, spells, traps,
## tools, wonders and Infrastructure alike; a multi-Path card that includes the Path counts, a card with no Path does not). The
## player brings their own deck. A won trial is saved (`flag_for`); the vault's reward (`VaultGuardian`, `Session.apply_vault_win`)
## is paid once, when the fourth is won. A save that beat the old single fight (`VaultGuardian.FLAG_DEFEATED`) counts as all four.
## Single source of truth for each trial's Warden (HP, deck, the guardians its seal sends), its rules, badges and lines. Pure rules.

const PATHS: Array[Affinity.Type] = [Affinity.Type.BEEFCAKE, Affinity.Type.GOURMAND, Affinity.Type.REFUSEMANCER, Affinity.Type.NECROCRAT]
const FLAG_PREFIX: String = "vault_trial_"
## Set once the Warden has explained the trials (his first lines are longer than his later ones).
const FLAG_MET: StringName = &"vault_trials_met"
const RULES_KEY_PREFIX: String = "town:vault:"

const GUARDIANS_NAME: String = "Guardians Protect the Seals"
const GUARDIANS_TEXT: String = "Each turn, the seal sends a guardian."
const GUARDIANS_ICON: String = "lorc/padlock"
const GUARDIANS_LABEL: String = "The seal sends a guardian"

## Each trial's Warden. "hp": his health. "stages": the guardian the seal sends at the start of each of his turns, in order (the
## last one repeats); they are units of the trial's Path (a card of several Paths that include it where the Path has no plain unit
## of that size). "deck": his deck, all of the trial's Path. Tuned by `tools/dec13_sims_tool.gd` (docs/design/win_rates_dec13.md).
const TRIALS: Dictionary = {
	# Beefcake's guardians have Hustle (they attack the turn they arrive), so its Warden is the lightest: small guardians, a small deck
	Affinity.Type.BEEFCAKE: {
		"hp": 14,
		"stages": ["B-01", "B-01", "B-01", "B-01", "B-01", "B-01", "B-07", "B-07", "B-07", "B-07"],
		"deck": {"BAS-B": 14, "B-01": 2, "B-07": 2, "B-06": 2, "B-08": 2},
	},
	Affinity.Type.GOURMAND: {
		"hp": 18,
		"stages": ["T-03", "T-03", "T-05", "T-05", "T-06", "T-06", "T-18", "T-18", "T-07", "T-07"],
		"deck": {"BAS-G": 12, "G-22": 2, "G-29": 1, "G-33": 1, "G-20": 2, "G-23": 2, "G-06": 2, "G-07": 2, "G-05": 2, "G-04": 1, "G-28": 1, "G-36": 2},
	},
	Affinity.Type.REFUSEMANCER: {
		"hp": 22,
		"stages": ["T-02", "T-04", "T-01", "T-01", "T-17", "T-17", "T-18", "T-18", "T-18", "T-18"],
		"deck": {"BAS-R": 12, "R-29": 1, "R-33": 1, "R-09": 2, "R-19": 2, "R-07": 2, "R-05": 2, "R-06": 2, "R-08": 2, "R-22": 1, "R-36": 1, "R-04": 2},
	},
	Affinity.Type.NECROCRAT: {
		"hp": 22,
		"stages": ["T-10", "T-10", "T-11", "T-11", "T-21", "T-21", "T-25", "T-25", "T-25", "T-25"],
		"deck": {"BAS-N": 12, "N-28": 1, "N-31": 1, "N-26": 2, "N-15": 2, "N-29": 1, "N-32": 1, "N-03": 2, "N-05": 2, "N-06": 2, "N-39": 2, "N-02": 2},
	},
}
## The Warden's units do not attack for this many turns ("Setting Up"), as with every boss.
const SETUP_TURNS: int = BossTempo.DEFAULT_SETUP_TURNS
## The balance sims try other numbers here (Path -> {"hp": N, "stages": [...]}); the game never writes it.
static var tuning_override: Dictionary = {}

# ---- The Warden's lines (he never names or lists the Paths) ---------------------------------------------------------------------

## The first time the cellar is opened.
const MEET_LINES: Array[String] = [
	"[calm] The seals have turned. The door has not. I am the Warden. I keep what the Paths agreed to bury.",
	"[calm] Prove mastery of the Paths. One trial for each. In a trial, only that Path's cards will answer you.",
	"[calm] Pass every trial, and the vault opens. Fail one, and that one waits for you. Choose.",
]
## Coming back with trials left ({left} = "Three trials remain." and so on).
const RETURN_LINES: Array[String] = ["[calm] You are back. {left} The vault is patient. So am I. Choose."]
## A trial is chosen, just before its duel.
const CHOSEN_LINES: Array[String] = ["[calm] So be it. Here, one Path alone will answer you. Show me you know it."]
## A trial is won and others are left.
const TRIAL_WON_LINES: Array[String] = ["[calm] This seal is yours. That Path knows your hand. {left}"]
const TRIAL_LOST_LINES: Array[String] = ["[calm] The seal holds. That Path does not know you yet. The trial waits. So do I."]
## The last trial is won (the vault's reward follows).
const ALL_WON_LINES: Array[String] = [
	"[calm] The last trial is passed. Mastery, proven.",
	"[angry] The seals... are yours. Every Path bows to you.",
	"[calm] Take what was buried here. Use it wisely. Or at least loudly.",
]
const LEFT_WORDS: Dictionary = {1: "One trial remains.", 2: "Two trials remain.", 3: "Three trials remain.", 4: "Four trials remain."}

## The picker at the cellar door.
const PICKER_TITLE: String = "The Warden's Trials"
const PICKER_KICKER: String = "Prove mastery of the Paths"
const PICKER_NOTE: String = "One trial for each Path, in any order. In a trial only that Path's cards may be played. Pass all four to open the vault."
const PICKER_PROGRESS: String = "Trials passed: %d of %d"
const PICKER_PASSED: String = "Passed"
const PICKER_OPEN: String = "Not yet passed"
const PICKER_LEAVE: String = "Not now"


static func key_of(path: Affinity.Type) -> String:
	return Affinity.display_name(path).to_lower()


static func flag_for(path: Affinity.Type) -> StringName:
	return StringName(FLAG_PREFIX + key_of(path))


static func rules_key(path: Affinity.Type) -> String:
	return RULES_KEY_PREFIX + key_of(path)


## "Beefcake Trial"
static func trial_name(path: Affinity.Type) -> String:
	return "%s Trial" % Affinity.display_name(path)


## "Only Beefcake cards may be played."
static func rule_text(path: Affinity.Type) -> String:
	return "Only %s cards may be played." % Affinity.display_name(path)


# ---- Progress --------------------------------------------------------------------------------------------------------------------


## True when this trial is passed: its own flag, or the old single fight's win (an old save keeps its reward and all four trials).
static func is_won(flags: Dictionary, path: Affinity.Type) -> bool:
	return flags.get(String(flag_for(path)), false) == true or flags.get(String(VaultGuardian.FLAG_DEFEATED), false) == true


static func won_count(flags: Dictionary) -> int:
	var count: int = 0
	for path: Affinity.Type in PATHS:
		if is_won(flags, path):
			count += 1
	return count


static func remaining(flags: Dictionary) -> int:
	return PATHS.size() - won_count(flags)


static func all_won(flags: Dictionary) -> bool:
	return remaining(flags) == 0


## The first trial not yet passed, in the door's order (NEUTRAL when all are).
static func next_open(flags: Dictionary) -> Affinity.Type:
	for path: Affinity.Type in PATHS:
		if not is_won(flags, path):
			return path
	return Affinity.Type.NEUTRAL


## True when winning `path` now would be the last trial.
static func is_last_open(flags: Dictionary, path: Affinity.Type) -> bool:
	return not is_won(flags, path) and remaining(flags) == 1


## "Three trials remain." ("" when none do).
static func left_words(count: int) -> String:
	return str(LEFT_WORDS.get(count, ""))


static func _filled(lines: Array[String], left: int) -> Array[String]:
	var result: Array[String] = []
	for line: String in lines:
		result.append(line.replace("{left}", left_words(left)).replace("  ", " ").strip_edges())
	return result


## What the Warden says when the cellar door is opened with trials left.
static func greeting(flags: Dictionary) -> Array[String]:
	if flags.get(String(FLAG_MET), false) != true:
		return MEET_LINES.duplicate()
	return _filled(RETURN_LINES, remaining(flags))


## What he says after a trial: `left` trials remain after it (0 = the last one was just passed).
static func result_lines(won: bool, left: int) -> Array[String]:
	if not won:
		return TRIAL_LOST_LINES.duplicate()
	if left <= 0:
		return ALL_WON_LINES.duplicate()
	return _filled(TRIAL_WON_LINES, left)


# ---- The fight -------------------------------------------------------------------------------------------------------------------


static func tuning(path: Affinity.Type) -> Dictionary:
	var made: Dictionary = (TRIALS.get(path, TRIALS[Affinity.Type.BEEFCAKE]) as Dictionary).duplicate()
	if tuning_override.has(path):
		for key: Variant in (tuning_override[path] as Dictionary).keys():
			made[key] = (tuning_override[path] as Dictionary)[key]
	return made


static func hp(path: Affinity.Type) -> int:
	return int(tuning(path)["hp"])


static func stage_ids(path: Affinity.Type) -> Array[String]:
	var result: Array[String] = []
	for id: Variant in tuning(path)["stages"] as Array:
		result.append(str(id))
	return result


static func deck_recipe(path: Affinity.Type) -> Dictionary:
	return tuning(path)["deck"] as Dictionary


static func deck(content: ContentSet, path: Affinity.Type) -> Deck:
	return ZoneDecks.from_recipe(content, VaultGuardian.DISPLAY_NAME, deck_recipe(path))


## The rule of the trial as a modifier for a seat.
static func path_modifier(path: Affinity.Type) -> Modifier:
	var modifier: Modifier = CardBuilder.modifier(Modifier.Kind.ONLY_PATH_PLAYS, int(path))
	modifier.label = trial_name(path)
	return modifier


## The trial's rule as a source: it goes on both seats (the Warden's deck is all of the Path anyway).
static func path_source(path: Affinity.Type) -> ModifierSource:
	return CardBuilder.modifier_source(trial_name(path), ModifierSource.SourceKind.DUNGEON, [path_modifier(path)] as Array[Modifier])


static func guardians_modifier(path: Affinity.Type) -> Modifier:
	var modifier: Modifier = Modifier.new()
	modifier.kind = Modifier.Kind.SCRIPTED_ESCALATING_SUMMON
	var stages: Array[CardData] = []
	for id: String in stage_ids(path):
		var data: CardData = TokenRegistry.data(id)
		if data != null:
			stages.append(data)
	modifier.tokens = stages
	modifier.label = GUARDIANS_LABEL
	return modifier


## The Warden's seat for the trial of `path`.
static func enemy_setup(content: ContentSet, path: Affinity.Type) -> PlayerSetup:
	var source: ModifierSource = ModifierSource.new()
	source.source_name = "The Four-Seal Vault"
	source.source_kind = ModifierSource.SourceKind.DUNGEON
	source.modifiers = [guardians_modifier(path), path_modifier(path)] as Array[Modifier]
	var setup: PlayerSetup = PlayerSetup.create(deck(content, path), null, [source] as Array[ModifierSource], VaultGuardian.DISPLAY_NAME)
	setup.starting_hp = hp(path)
	setup.profile = PlayerProfile.new()
	setup.profile.max_hp = hp(path)
	EncounterModifiers.ensure_setup_rule(rules_key(path), SETUP_TURNS)
	EncounterModifiers.apply_to_enemy(setup, rules_key(path))
	return setup


## "Beefcake Trial - Only Beefcake cards may be played.", in the Path's colour with the Path's icon; it binds both seats.
static func trial_badge(path: Affinity.Type) -> RuleBadges.Badge:
	var badge: RuleBadges.Badge = RuleBadges.special(trial_name(path), rule_text(path), PathIcons.icon(path), [path_modifier(path)] as Array[Modifier])
	badge.side = RuleBadges.SIDE_BOTH
	badge.tint = PathPalette.main(path)
	return badge


## "Guardians Protect the Seals - Each turn, the seal sends a guardian." (it was "The Seals Send Guardians").
static func guardians_badge(path: Affinity.Type) -> RuleBadges.Badge:
	return RuleBadges.special(GUARDIANS_NAME, GUARDIANS_TEXT, GUARDIANS_ICON, [guardians_modifier(path)] as Array[Modifier])


## Every badge of the trial's fight, in the order shown: the trial's rule, the guardians, then the trial's other rules and events.
static func badges(path: Affinity.Type) -> Array[RuleBadges.Badge]:
	EncounterModifiers.ensure_setup_rule(rules_key(path), SETUP_TURNS)
	var result: Array[RuleBadges.Badge] = [trial_badge(path), guardians_badge(path)]
	result.append_array(RuleBadges.for_encounter(EncounterModifiers.rules(rules_key(path))))
	return result
