# Dec 4: sleeves reworked and new ones, the Path-ology Lab fixes, Quota's Stopwatch, signs, the forest revisit, Tilly's shop, small UI fixes

Repo: C:\Dev\Deckbuilder-rpg. The owner is playtesting today. If his Godot is open, run only what fits; skip the export if it's still open at the end. Work without stopping to ask. Log questions under "Dec 4" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 3 sleeves");
- the owner's screenshots in `docs/overnight_shots/dec04/ref_*.png`:
  - `ref_sleeve_picker.png`;
  - `ref_capital_arrow_signs.png`: the Exit Interview signs and the arrow signs;
  - `ref_forest_revisit_rip_station.png`: the starting forest revisited and its small Rip station;
  - `ref_ambrose_protocols.png`: the Dr. Ambrose fight, with the battle log over the protocol buttons;
  - `ref_reward_at_cap_text.png`: the "AT CAP" text crowding the instructions.

Run `git status` and tag `pre-dec04`.

House rules are as in `docs/prompts/opus_nov26_day.md`:
- STOP_OVERNIGHT;
- one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push after each part, no public upload;
- the owner constraints;
- a test for every change; the card, gear and encounter audits stay green (update their expectations where the owner changed a rule).

**Saves:** SaveGuard; hash the owner's save folder before and after every run.

Shots go in `docs/overnight_shots/dec04/`, new lines in `docs/dialogue/dec04_lines.csv` with `_ids.txt`, and new art rows in `docs/art/batch23.csv`.

**The owner's answers to "Dec 3 sleeves":** all four as recommended:
1. keep the Steady Sandals;
2. keep the Lucky Sock;
3. the Visor's controller zoom waits until after release;
4. the "no sleeve" question is replaced by Part A1 below.

**The owner's rule again:** the starting Path decides **only the starting deck**. Remove anything else it still steers.

## Part A — Card sleeves, reworked and extended
1. **Remove "Your Path's back"** from the picker.
   - **A new game's first deck starts in the sleeve of the Path the player chose.**
   - **Other new decks** start in the sleeve of the deck's main Path (the most cards), or the last sleeve picked if it has no clear main Path.
   - **Old saves:** a deck on "Your Path's back" gets the matching Path sleeve, so it looks the same.
   - The draft deck keeps defaulting to the last pick.
2. **The arena and Shuffle House sleeves show the NPCs who run them:**
   - the arena (Grand Clashatorium) sleeve shows **its walrus host** (check who runs it in-game: the walrus the owner means; if the walrus is Maurice of the Shuffled Halls, ask in the inbox and use the Clashatorium's own host);
   - the Shuffle House sleeve shows **Octavia Eightfold**.
   - Same unlocks as before.
3. **Full-art versions:** for **every character sleeve**, add a second "Full Art" sleeve: the character painted edge to edge across the whole back, with only a thin ornamental border. That covers Flex, the Grand Chef, Agnes, Compostella, the arena's walrus, Octavia and Primm. Each unlocks at the same time as its medallion sleeve.
4. **New sleeves:**
   - **Primm** (medallion and Full Art) and **Prismatic** (a four-Path prismatic design, like the Prismatic pack), both unlocked by **defeating Primm**;
   - **Path-ology**, unlocked by **clearing the Path-ology Lab**. Make it **shiny, colourful and special:** an iridescent, colour-shifting design, and in the game a subtle animated shimmer or holo effect on that sleeve (in the picker and on the draw pile), cheap on performance.
5. **The picker** grows to fit: group medallion and Full Art side by side, and keep the "how to unlock" text for locked ones. Old saves that already meet a condition unlock on load. Update the tests, the sleeve list and the notices.
6. **Art:** temporary art for every new sleeve from existing assets. Rewrite `docs/art/batch23.csv` with every painted sleeve still needed: the six existing requests updated (arena = the walrus, Shuffle House = Octavia), plus the seven Full Art sleeves, Primm, Prismatic and Path-ology. Each row gets a full description in the card-back size and layout, the references copied as small JPGs (under 1 MB) into `G:\My Drive\Card Game Art\Batch 23 Refs`, and where it goes.

## Part B — Equipment: Quota's Stopwatch
Its new text: **"You always go first. Restore 1 HP at the start of each of your turns. The first Infrastructure you play each duel gives one extra resource."**
- **"Always go first"** also covers puzzles and scripted fights. If both players have a "go first" effect, keep whatever rule already exists, or the player wins; say which.
- **"Extra resource"** means one extra of what that Infrastructure produces, once per duel, as written.
- Update the text, the gear audit expectations and tests.

## Part C — The Path-ology Lab
1. **Escaped Specimen:** the Shed Skin restores **8 HP**.
2. **The Decontamination room:** reveal a random unit from the player's deck. **If its defence is 4 or more, the player heals** (heal equal to its defence, capped at max HP; log the amount you chose). **Otherwise the player loses HP equal to its defence.** Show the revealed card and the result clearly. Run-only, with tests.
3. **The Lab's intro** says there's only one place to heal: make it accurate.
4. **The Night Shift Break Room** no longer heals. Give it a **card effect** instead, for example a choice of removing a card from the run deck, duplicating a card for the run, or drawing an extra card in the next fight. Pick something fitting, clear and fair.
5. **The Mentor's Study boon:** +2 HP becomes **+5 HP**.
6. **Antechamber Sentry:** its Blast Doors must be **0/4** (they're 1/2 today). Check the "starts with two Blast Doors" text matches. **Art:** add `TOK-BLASTDOOR` to Batch 23 (a heavy riveted lab blast door token), with a stand-in meanwhile.
7. **The Dr. Ambrose Siphon fight:**
   - **all four Protocols are always active,** whether or not Elowen is with the player;
   - **if Elowen is with the player:** at the start of each player turn, **the player picks which Protocol Elowen jams until their next turn.** Show a clear choice pop-up or click on a Protocol button. The AI never picks for the player;
   - **hovering over a Protocol** (in the rule list and on its button) shows what it does;
   - **move the battle log** (or the Protocol buttons) so they don't overlap at 1280x720 or 1920x1080;
   - **the "+0/+0" pop-up** over every unit each turn: find the cause (probably the Augmentation Protocol applying a zero buff while jammed, or the Enhanced Specimens rule) and show stat pop-ups **only when a stat actually changes**, game-wide;
   - update the fight's text, the panel and tests, and re-sim the fight (batched) to check it's still beatable.
8. **After the Lab:** Elowen waits outside, but **has no quest marker.** Give her the hand-in marker. Talking to her **completes the quest and gives its rewards then** (Siphon's Lens and so on), with a notice. Old saves that cleared the Lab without the reward get it when they talk to her. Add a test.

## Part D — The world
1. **The Capital:** **remove the Exit Interview signs.** Then **audit every arrow sign in the game** (the right-pointing arrow signs in `ref_capital_arrow_signs.png` and every other zone):
   - an arrow sign stays only if it **points accurately toward a real place** (rotate or mirror it to point the right way, and name the place in its tooltip if signs have one);
   - otherwise **replace it with a fitting non-arrow sign** (a shop, notice or zone sign from existing art), or remove it if it serves nothing;
   - list every sign changed. Request new sign art in Batch 23 only if nothing existing fits.
2. **Revisiting the starting forest** (to reach the Path-ology Lab): today the player can't open the menu, character screen or equipment there. **After the opening scene is done, every menu and option must work there**, like any other area. Check every other area that reuses an opening or cutscene mode for the same problem.
3. **The Rip station in the forest is too small.** Make **every Rip station the same size** across the game, and add a probe that checks rift station sizes match.
4. **Tilly's shop:** **buy several of the same item at once,** with a quantity picker (−/+, max affordable or the stock limit, total price shown, Confirm and Cancel; mouse, keyboard and controller). Reuse the "how many?" pop-up style. Check that other shops would benefit; add the picker where it fits.

## Part E — Battles and rewards
1. **The card reward screen:** when a card shows "AT CAP: becomes essence", the text crowds and overlaps "Click a card to choose it". Fix the spacing: the cap note sits neatly under its card, and the instructions move lower (or above), clear of everything, at both window sizes.
2. **The Squat Rack Sentinel fight:** the **Safety Bar** token must be **0/4** as described (it shows 0/1). Add art rows **`TOK-SAFETYBAR`** and **`TOK-GYMGOLEM`** (the Gym Golem token also needs art) to Batch 23, with stand-ins meanwhile. **Check every token's stats against its description** in the audit, and fix any other mismatch.
3. **Exhaust abilities:** units **can't use Exhaust abilities on the turn they enter unless they have Hustle.** Confirm it in the engine for the player and the AI (units, and tools attached to units that just entered). Fix anything that breaks the rule, and add tests. List any card whose text or design expects otherwise.

## Part F — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the card, gear and encounter audits;
   - the draft smoke, the walk smokes and the probes (including the new rift station size probe);
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`, then the exported smoke and the three `play_exported.sh` checks. Godot must be closed. If the owner's is open, skip the export and say so.
3. **`docs/overnight_report.md`,** at the top, under "Dec 4":
   - each part done or not, with shots;
   - the sleeve list and unlocks;
   - the Lab changes and the Ambrose re-sim;
   - every sign changed;
   - the Exhaust check;
   - the Batch 23 list;
   - what's left;
   - the zip;
   - decisions needed (at most 6, each with a recommendation).
4. **Update `docs/release/RELEASE_CHECKLIST.md`:**
   - the owner has played the postgame (fine) and the "how many?" pop-up (works);
   - his Google Sheet's Card List is synced with the game (Dec 4);
   - still his: Table 5 retest later, the 20-minute `.exe` play and playtesters, the itch page, the upload.

   Also remove the stale Escape note and update `docs/release/known_issues.md` to today.
5. Commit and push. No public upload.

If time runs short: C (the Lab), then A, B, E, D.
