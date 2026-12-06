# Dec 5 night: Batch 23 imported, the Dec 5 answers, performance and loading, and beta readiness (bug-report button, story and quest check, first-hour runs, battle comforts, save backups)

Repo: C:\Dev\Deckbuilder-rpg. The owner is asleep; the beta launches in about two weeks. Work without stopping to ask. Log questions under "Dec 5 night" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 5");
- `docs/prompts/owner_decisions_dec05.md`;
- `docs/art/batch23.csv`;
- `docs/release/RELEASE_CHECKLIST.md`.

Run `git status` and tag `pre-dec05-night`.

House rules are as in `docs/prompts/opus_nov26_day.md`:
- STOP_OVERNIGHT;
- one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- **run Godot headless for every script and sim** (no editor error pop-ups that wait for a click), and make sure a script file is written before launching it;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push after each part, no public upload;
- the owner constraints (including: no difficulty setting, no combat pacing changes, the battle board layout stays, no enemy intent);
- a test for every change; the card, gear and encounter audits stay green.

**Saves:** SaveGuard; hash the owner's save folder before and after every run.

Shots go in `docs/overnight_shots/dec05n/`. New or changed lines go in `docs/dialogue/dec05n_lines.csv` with `_ids.txt`. The voice rules hold: main quests clear and emotional, humour in side quests, each main character keeps their own voice, no short clipped sentences.

**The owner's Google Sheet "Card List" was synced with the game on Dec 5,** including the 40 trap-pass cells. List any further card text you change so it can be copied again.

## Part A — The owner's answers to "Dec 5" (`owner_decisions_dec05.md`)
1. **No more trap tuning** unless the owner asks (he adjusts them by hand now).
2. **The AI keeps ignoring the player's face-down traps.**
3. **Farm-to-Table Chef:** "use a Garbage" becomes **"eat a Garbage"** (check it behaves as an eat). Update the card CSV and audit, and list the sheet cell.
4. **Retire `town_interact_smoke` and `e2e_demo`:** remove them from the test lists, scripts and docs. Keep `gamepad_smoke`.
5. **Gary stays strictly static** on his bench.

Also add today's trap changes and the two trap boots to `docs/release/RELEASE_NOTES_v1.0.0.md`.

## Part B — Import Batch 23 (all 22 approved)
- **The source:** `G:\My Drive\Card Game Art\Pending Review\Batch 23`, one PNG per ID. `docs/art/batch23.csv` says where each goes.
- **Import them the way earlier batches were:** convert, size, set import options, and check the icons have real transparency.
- **Where they go:**
  - **the 9 medallion sleeves and 7 Full Art sleeves** replace their stand-ins: the picker, the draw pile, deck tiles and Sleeve buttons. Keep the animated shimmer on the Path-ology sleeve;
  - **TOK-BLASTDOOR, TOK-SAFETYBAR and TOK-GYMGOLEM** replace their tokens' stand-ins;
  - **LOAD-GAINLANDS** replaces the loading screen with the extra-legged hamsters. Keep the dark band for the tip text;
  - **ICON-EQ-TRIPWIRETREADS and ICON-EQ-SNAPBACKSNEAKERS** replace the boots' stand-in icons everywhere (vendor, rewards, character page, Collection Book, draft picks).
- **Copy each to its approved folder** in the CSV, mark Batch 23 imported, and remove the stand-in builder outputs that are no longer used.
- **Shots:** the sleeve picker, a duel with a painted sleeve and with the Path-ology shimmer, the three tokens, the loading screen, the two icons.

## Part C — Smoother, smaller, faster loading (no loss of visible quality)
1. **Measure first.** Record the baseline in the exported build at 1920x1080 and on the Low-end setting:
   - frame time (average, 1% low, and the worst spikes) in the Capital, Crosspath, the Endless Buffet, the Shuffle House, a big battle and a dungeon map;
   - memory use;
   - load time for the title, each zone, entering a battle, entering a dungeon and leaving each;
   - the zip and unpacked size.

   Write it in `docs/perf/dec05n.md`.
2. **Smoother:** find what causes hitches and stutter. Typical causes are shader compilation the first time something appears (pre-warm or cache it during loading), scenes or textures loaded during play instead of before, per-frame work in scripts that runs too often, too many lights, shadows or particles, and draw calls. Fix the biggest causes.
3. **Faster loading:**
   - load the next zone or battle in the background while the loading screen shows (threaded or interactive loading);
   - keep often-used shared assets (card art atlases, UI, the battle board) in memory between scenes instead of reloading them, within the memory budget;
   - avoid loading whole folders of art when only a few are needed;
   - make sure the loading screen appears instantly.
4. **Smaller:**
   - remove unused assets from the export (check with the import list and references, never by guessing);
   - downsize textures that are bigger than their largest on-screen size, keeping a quality margin;
   - make sure source PNGs aren't shipped alongside imported copies, and exclude docs, shots, tools, tests and sims from the export;
   - keep the music at its current quality (the owner chose it by ear) unless a setting is truly identical in sound.
5. **Rules:** nothing on screen looks worse. Check with before and after shots of every zone, the battle board and the card faces. Low-end mode keeps working. Report every change and its gain, and re-measure the same numbers after.

## Part D — Beta readiness
1. **A "Report a bug" button** for playtesters:
   - in the pause menu (and on the title screen), plus a hotkey (for example F8);
   - it asks for a short optional note, then writes **one zip** to a clear folder (for example `Documents/The Wayward Path/Bug Reports/`). The zip holds:
     - the note;
     - the game version and build date;
     - the log;
     - a screenshot taken before the menu opened;
     - a copy of the current save slot;
     - basic system info (OS, GPU name, screen size, settings; nothing personal);
   - then shows where the file is, with a button to open that folder;
   - nothing is sent over the internet;
   - it costs nothing when unused;
   - tests, and a short line in the release notes and the itch text telling testers how to use it.
   - Also show the **version number** small on the title screen and pause menu if it isn't there.
2. **The story and quest check:**
   - **text:** read every quest (title, steps, descriptions, rewards) and every line of dialogue for old names (Patchwork, Colorless, Ratatouille, old place and character names), steps that point to places or NPCs that have moved, quests with no marker, no completion or no reward, contradictions between story beats, and typos;
   - **automated checks:** every quest can start and finish, every step has a target that exists, and every quest-giving NPC shows the right marker;
   - **fixing:** only what is wrong. Keep the owner's voice and wording otherwise, and don't rewrite lines for taste. List every change in `docs/design/story_quest_check_dec05n.md` and the dialogue CSV.
3. **The first hour, one run per Path:**
   - a bot plays a new game with each of the four starting Paths from the start to the first gatekeeper (or about an hour of play);
   - it records the time per section, every fight's result and HP left, gold and XP, and anywhere it got lost (no marker or unclear direction);
   - it flags fights that are much harder for one Path, stretches with nothing to do, missing or confusing tutorial moments, and screens that appear without explanation;
   - **fix what is clearly a bug or a missing hint.** Report balance findings as proposals (no number changes);
   - write `docs/design/first_hour_dec05n.md` with a short summary per Path.
4. **Small comforts in battle:**
   - **"Why can't I play this?":** hovering over (or clicking) a card that can't be played shows the reason (not enough energy, missing resource or pip, no legal target, Just Arrived, hand full, once-per-turn used);
   - **an optional auto-end-turn** when the player has no legal plays left and no attacks to make, with a short visible countdown and a cancel. It's off by default, turned on in Settings, and never skips the player's choice;
   - **first-time hints:** the first time the player meets a new mechanic (traps, Exhaust, eat garbage, Plate, Reinstate, the "how many?" picker, sleeves), show a short hint once, with a "don't show hints" option in Settings;
   - no change to combat pacing or the board layout. Tests and shots.
5. **Save safety:**
   - keep **three rolling backups per save slot** (made on each save, oldest dropped);
   - a **Restore from backup** option in the load screen with clear dates and a confirm;
   - if a save fails to load, offer the newest good backup instead of failing;
   - it never touches the owner's real saves in tests (the SaveGuard rules); tests use the test save folder.

## Part E — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the card, gear and encounter audits;
   - the draft smoke, the walk smokes, `gamepad_smoke` and the probes;
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`, then the exported smoke and the three `play_exported.sh` checks. Make a test bug report in the exported build and open the zip to check it.
3. **`docs/overnight_report.md`,** at the top, under "Dec 5 night":
   - each part done or not, with shots;
   - the performance table before and after (frame times, memory, every load time, size);
   - the bug-report button and where its files go;
   - the story and quest fixes (count and the important ones);
   - the four first-hour summaries;
   - the battle comforts;
   - save backups;
   - any card text changed (sheet cells);
   - what's left before the beta;
   - the zip;
   - decisions needed (at most 6, each with a recommendation).
4. **Update `docs/release/RELEASE_CHECKLIST.md`** and the release notes.
5. Commit and push. No public upload.

If time runs short: A and B, then D1 (bug report) and D5 (backups), then C, D2, D4, D3.
