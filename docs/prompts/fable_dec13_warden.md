# Dec 13: the Warden's four Path trials, the seal rule's new name, Auntie Alembic's lock labels

Repo: C:\Dev\Deckbuilder-rpg. Work without stopping to ask. Log questions under "Dec 13" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 12");
- everything about the Warden of the Four Seals / the Forgotten Vault guardian fight (grep "Warden", "Four Seals", "Seals Send Guardians", "Forgotten Vault");
- Auntie Alembic's brewing screen (grep "After Primm").

**Before anything else:** the owner's `world/town_scene.gd` had a stray "5" typed at the start of line 200 (`5func _open_arrival_under_cover()`), which broke the game. Run `git status` and `git diff world/town_scene.gd`. If that "5" is still there, remove it (restore line 200 to `func _open_arrival_under_cover() -> void:`) and commit it on its own. Report any other uncommitted changes and don't touch them. Then tag `pre-dec13`.

House rules are as in `docs/prompts/fable_dec09_night.md`:
- headless Godot;
- STOP_OVERNIGHT, one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push in small steps, no public upload;
- the owner constraints;
- a test for every change;
- the audits stay green;
- SaveGuard.

New or changed lines go in `docs/dialogue/dec13_lines.csv` with `_ids.txt`. List every card, token or rule-text change for the owner's Google Sheet.

## Part A — Auntie Alembic: no "After Primm" on the locked Paths
On the brewing screen, the locked Path buttons show a padlock with "After Primm" under it. **Remove the "After Primm" label**; the locked buttons show the padlock only. Keep the lock behaviour as it is. Check every other place that brewing UI shows that label (multi-Path crafting included) and remove it there too. Test and a screenshot.

## Part B — The Warden of the Four Seals becomes four Path trials
The vault guardian is now **a series of four battles, one per Path** (Beefcake, Gourmand, Refusemancer, Necrocrat). The vault reward (20 essence of each Path and whatever else it gives now) is paid **only once all four are won**.

**The rule of each trial:** only cards of that trial's Path may be played.
- **The owner's choice: the player uses their own deck.** Cards not of that Path can't be played: they stay in hand, dimmed, with a short reason on hover ("Only Beefcake cards may be played in this trial."). This covers units, spells and infrastructure alike.
- Multi-Path cards that include the trial's Path **can** be played. Cards with no Path can't (strict reading; log it in the inbox so the owner can change it).
- Make sure a hand full of unplayable cards never stalls the fight (the turn can always be ended, AI and bots included), and that the mulligan, discard and hand-size limits behave sensibly.
- Each trial shows the rule as a badge in the battle's rules list, for example **"Beefcake Trial — Only Beefcake cards may be played."**, using that Path's colour and icon.

**Progress:**
- The player picks which trial to fight next (any order) from the Warden's dialogue or the vault.
- Won trials are saved; the player can leave between trials and come back. Show progress (for example the four Path icons, lit when won) where the player talks to the Warden.
- Losing a trial loses only that trial.
- Old saves: a save that already beat the old single fight keeps its reward and counts as all four won; a save mid-progress starts at zero trials won.

**The existing seal rules:** rename **"The Seals Send Guardians"** to **"Guardians Protect the Seals"**, with the description **"Each turn, the seal sends a guardian."** Keep that rule in each trial. Adapt the other Warden rules (Four Seals, Setting Up, The Seal of Iron Breaks, The Last Seal) so they make sense as one seal per trial; drop any that no longer fit, and say what you kept, changed or dropped and why. The guardians of each trial should belong to that trial's Path where fitting enemy units exist.

**Balance:** each trial should be beatable by a typical player who has the vault unlocked, using a deck that is mostly two Paths, with roughly a third or fewer of the deck playable in an off-Path trial. Run batched sims of each trial at the usual level band with such decks (the player's Paths and off-Paths). Tune the Warden's HP and guardian strength per trial; report win rates and flag any trial that's a wall. Note in the report how weak the off-Path trials feel, as decision material.

**Dialogue:** rewrite the Warden's lines so they **don't name or list the four Paths**. He just says the player must **prove mastery of the Paths** (one trial per Path, all must be passed to open the vault). Keep his voice. Add short lines for: choosing a trial, winning a trial (with how many remain), losing one, and passing the last. All in the dialogue CSV.

Tests: the play restriction (single-Path, multi-Path and no-Path cards), the no-stall rule, trial order and saving, the reward paid once, old saves, the renamed rule text.

## Part C — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the audits, the draft smoke, the walk smokes, `gamepad_smoke` and the probes;
   - the four story bots, one after another (each bot clears all four trials if its route reaches the vault);
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0, both builds** (normal first, then `-slim`), each with the exported smoke, the three `play_exported.sh` checks and a test bug report. Godot must be closed; if the owner's is open, skip and say so.
3. **`docs/overnight_report.md`,** at the top, under "Dec 13":
   - each part done or not, with shots (the brewing screen, a trial badge, a dimmed off-Path card, the Warden's progress icons);
   - the town_scene.gd fix;
   - what happened to each old Warden rule;
   - the trial sims and tuning;
   - every changed line;
   - the changes for the sheet;
   - what's left;
   - the zips;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.
