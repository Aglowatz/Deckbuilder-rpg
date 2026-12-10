# Dec 9 night: the owner's decisions and playtest list, then Steam-quality work (game feel, controller and Steam Deck, a polish audit)

Repo: C:\Dev\Deckbuilder-rpg. The owner loves playing the game, and the target is now **a Steam launch at high-end indie quality.** The owner is asleep. Work without stopping to ask. Log questions under "Dec 9 night" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 8 + Dec 9");
- the "Dec 6" section of the report;
- `docs/design/win_rates_dec09.md`.

Run `git status` and tag `pre-dec09-night`.

House rules are as in `docs/prompts/fable_dec05_night.md`:
- headless Godot for every script;
- STOP_OVERNIGHT, one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- sims batched at most 30 variants with a 20-minute limit;
- **commit and push after each part, in small steps** (the PC has shut down overnight before), no public upload;
- the owner constraints (no difficulty setting, no combat pacing changes to turn flow, the battle board layout stays, no enemy intent, each zone keeps its own grade, family friendly);
- a test for every change;
- the audits stay green;
- SaveGuard.

New or changed lines go in `docs/dialogue/dec09n_lines.csv` with `_ids.txt`. New art needs go in `docs/art/batch24.csv` (with references copied as small JPGs into `G:\My Drive\Card Game Art\Batch 24 Refs`). **List every card text change** so the owner's Google Sheet can be updated.

## Part A — The owner's decisions
**From "Dec 8 + Dec 9":**
1. **Roaming enemies get Caught Unprepared back**, until the first zone is freed, like the gatekeepers and main dungeons. Update the badge, its rule and tests. Side dungeons stay at full strength.
2. **Side dungeons before the first freed zone** stay at full strength, but **say so on the door or entry prompt** (for example "This place is meant for later: its foes are at full strength."). Make sure no early quest step points a new player at one.
3. **The Test Kitchen as a second zone:** bring back **-1 enemy unit attack in the Test Kitchen until two zones are freed**, shown as a badge like Caught Unprepared. The owner says "we need a bit more balancing": re-run the Dec 9 zone sims (batched) for every zone as a second and third zone, and **propose** (don't apply) any further light changes that smooth the curve, with numbers.
4. **Plume's broadcast** keeps "start expecting visitors".
5. **The Beefcake first hour:** the owner will play the House of Gains himself. No change.
6. **The Capital walk smoke's flaky waypoint (108, 63):** find out why it fails on the first run and fix the walker or the route, so it passes every time.

**From "Dec 6":**

7. **The smaller executable:** yes, for a playtest build. Export **both** builds today: the normal `TheWaywardPath-v1.0.0-windows.zip` (stock executable) and **`TheWaywardPath-v1.0.0-windows-slim.zip`** (custom template), each through the exported smoke and play checks. Note in the report which one the owner and a tester on Intel or Nvidia graphics should try.
8. **Music:** keep it as it is.
9. **The abnormal exit when quitting from inside an area:** find the cause and fix it, so the game exits cleanly from everywhere. Add a test or exported check.
10. **Retire the two failing old smokes** (the battle human-turns smoke and the card games smoke).

## Part B — The owner's playtest list
1. **Concede:** pressing **Escape in a duel** (the pause menu in battle) offers **"Concede"**, with a confirm ("Concede this duel? It counts as a loss."). Conceding counts exactly like losing that fight: in a dungeon or draft run it ends the run as a loss, with the normal defeat flow. It isn't offered in the tutorial's scripted first fight if that would break it; say what you chose. Tests.
2. **A Fog trap:** the game needs a trap that **prevents all combat damage** (a fog effect), for example "When an opposing unit attacks, prevent all combat damage this turn." **Reuse an existing card that isn't good:** pick a weak, rarely-picked card from the audit and sim data (a Pathless or fitting-Path card whose art can read as fog or mist, or that suits it). Rework it into this trap at a sensible cost, keep its art (or note a Batch 24 art row if the art doesn't fit), and list its old and new text. Card audit expectations and tests (both seats, and how it works with Bulldoze and other "can't be prevented" effects, if any).
3. **Zone drafts and locked cards:** zone drafts can offer cards the player hasn't unlocked yet (zone bosses, Trey, the Wanderer, Bellows and the like). **Keep offering them in the draft,** but **they can't be chosen as the kept card until the player owns at least one copy.**
   - On the "keep a card" screen after a win, they appear **darker**, and hovering over them shows **"Not unlocked yet: earn your first copy to keep it."** They can't be clicked to keep.
   - The same rule applies in every draft mode with a kept card.
   - Tests and shots.
4. **The Thinking Cap and the First Pick Fedora** do essentially the same thing. **Change one of them** to something distinct in the same slot and power band (prefer changing the one whose name fits a new effect better; the Fedora could lean into "first pick" and drafting). Update the text, gear audit expectations and tests; say which changed and why.
5. **Minigame rewards show their pictures:** when a minigame gives a reward that has an image (packs, equipment, items, cards, cosmetics), the results message shows **the small square icon** next to its name. Apply this to every minigame.
6. **Dex's minigame:** finishing it plays a sound but **nothing pops up.** Show the standard result pop-up: won or lost, what the reward is (with its icon), and a button to continue. Check every other minigame has one too.
7. **Arena rewards show their pictures:** when the arena (the Grand Clashatorium) pays packs, equipment, items, cards or anything with an icon, the rewards screen **shows each one's picture** with its name. Check the other reward screens (quests, dungeon clears, level-ups, the Puzzle Tables, drafts) for the same, and fix any that list rewards as plain text.
8. **Magic beans in the Verdant Dump:** make sure there are **enough beans on the map for every vine growth spot** (at least one bean per growth, plus a small spare), placed where players can find them. Add a probe that counts beans against growth spots.
9. **Foil Fenwick's shop and inventory screen looks horrible.** Find out what happened (a broken theme or layout, missing art, a scaling bug or an old screen never updated) and **write the cause in the report.** Then fix it so it matches the game's other shops (the stained-glass info style, readable cards and prices, the pack art, the quantity picker if it sells several), at 1280x720 and 1920x1080, with mouse and controller. Shots before and after. If it needs new art, add a Batch 24 row and use the best existing art meanwhile.

## Part C — Steam quality, part 1: game feel (the biggest jump in perceived quality)
Make battles and menus feel alive and responsive **without changing turn pacing or the board layout:**
- **cards:** a gentle lift and settle when played, a short arc to the board, a glow when a card is playable, a small shake when it can't be played;
- **hits:** a short hit-stop (a few frames) on big hits, a small screen shake scaled to damage (subtle), a flash on the damaged unit, clear floating damage and heal numbers, death puffs or fades that fit each Path;
- **resources and HP:** HP bars that drain smoothly with a trailing "lost" segment, and resource counters that pop when they change;
- **menus:** buttons with hover and press states and soft sounds, smooth transitions between screens (fades or slides, quick), reward reveals with a little ceremony (packs shine, rare cards sparkle);
- **sound:** an audit that every action has a sound (playing, attacking, damage, healing, buffs, traps springing, resources, button presses, rewards, errors). Fill the gaps from the game's existing sound library or generate fitting ones the way the game already does, and balance the volumes;
- **a Settings option "Reduce motion and screen shake"** (for accessibility), which turns off shake, hit-stop and big animations;
- **check it's cheap:** re-measure frame times in a big battle (no regression on the Low-end setting).

Shots or short clips (GIF or MP4, small) of a turn before and after in `docs/overnight_shots/dec09n/feel/`.

## Part D — Steam quality, part 2: controller and Steam Deck readiness
1. **Controller-only:** every screen and every action can be done with a controller alone: menus, the world, battles (targeting, the "how many?" picker, Concede), shops, the deck builders, drafts, minigames, the Collection Book, Settings, the bug report. Fix any screen that needs a mouse. Extend `gamepad_smoke` to walk through them.
2. **Button prompts** switch automatically between keyboard/mouse and controller glyphs (Xbox-style is fine as the default), wherever a key is shown.
3. **1280x800 (the Steam Deck screen):** run every screen at 1280x800 and check text is readable (no text below a sensible minimum size), nothing is cut off, and touch-sized targets are reasonable. Fix problems, and screenshot every screen at 1280x800.
4. **A Linux build test:** export a Linux build (if the export preset exists or is simple to add), run the exported smoke on it if possible on this PC (or report what's needed), and note any Linux-only problem. Don't zip or ship it unless it passes.
5. **Write `docs/release/STEAM_DECK_CHECKLIST.md`:** Valve's Deck Verified criteria (input, display, seamlessness, system support), each marked pass, fail or n/a with notes.

## Part E — Steam quality, part 3: a polish audit
1. **Write a short UI style guide** (`docs/design/ui_style_guide.md`) from what the best screens already do: fonts and sizes, colours (the Path colours, text, the stained-glass panels), spacing, button styles, icons, how rewards and costs are shown.
2. **Check every screen against it** (contact sheets at 1920x1080), and fix inconsistencies: mismatched fonts or sizes, misaligned elements, off-style panels, inconsistent buttons, placeholder or low-resolution art, text in different styles for the same thing.
3. List what was fixed and anything that needs new art (Batch 24).

## Part F — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the audits, the draft smoke, the walk smokes (the Capital one passing first time), `gamepad_smoke` (extended) and the probes (including the new bean probe);
   - the four story bots, one after another;
   - the first-hour bots for each Path;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0, both builds (Part A7):** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0` and the slim one, each with the exported smoke, the three `play_exported.sh` checks and a test bug report.
3. **`docs/overnight_report.md`,** at the top, under "Dec 9 night":
   - each part done or not, with shots and clips;
   - the decisions applied;
   - the balance sims and proposals;
   - the Fog trap (which card was reworked);
   - which gear changed;
   - the cause of Fenwick's screen;
   - the game-feel changes;
   - the controller and Deck results;
   - the polish fixes;
   - the card text changes for the sheet;
   - Batch 24 rows;
   - what's left for Steam (including what needs a Steamworks account: achievements, Cloud saves, rich presence, store assets);
   - the two zips;
   - decisions needed (at most 6, each with a recommendation).
4. Update the release checklist and release notes. Commit and push. No public upload.

If time runs short: A, then B, then C, D, E. Commit as you go.
