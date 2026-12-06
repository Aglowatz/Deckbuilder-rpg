# Dec 6: the Reps minigame overlap, the Gainlands' floating cones, and size savings with no visible loss

Repo: C:\Dev\Deckbuilder-rpg. The owner is playtesting today. If his Godot is open, run only what fits; skip the export if it's still open at the end. Work without stopping to ask. Log questions under "Dec 6" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Dec 5 night");
- `docs/perf/dec05n.md`;
- the owner's screenshots in `docs/overnight_shots/dec06/ref_*.png`:
  - `ref_reps_card_blocks_leave.png`;
  - `ref_gainlands_floating_cones.png`.

Run `git status` and tag `pre-dec06`.

House rules are as in `docs/prompts/fable_dec05_night.md`:
- headless Godot for every script;
- STOP_OVERNIGHT, one Godot at a time, `--min-free=1200`, never edit while Godot runs;
- commit and push after each part, no public upload;
- the owner constraints;
- a test for every change;
- SaveGuard.

**Don't apply the five "Dec 5 night" decisions.** They wait for the owner.

## Part A — The Reps minigame (Studio 3 AM: Reps)
- **The bug:** on the results message ("Play again" / "Leave"), the card under the mouse pops up enlarged over the message, blocks it, and stops the player clicking Leave.
- **The fix:** while the results message (or any pop-up or overlay) is open, **cards underneath don't react to hover or clicks** (no zoom, no pop-up). The message's buttons always sit on top and stay clickable.
- **Check the other minigames and screens for the same pattern** (a card zooming over a dialog or results panel: the matching game, the conveyor, the filing game, draft screens, rewards) and fix them the same way, in the shared hover and zoom code if possible.
- Add a test (results shown, mouse over the card's spot, Leave clickable) and shots.

## Part B — The Gainlands: remove the floating cones
- The pale green **floating double-cone (diamond) shapes** in the Gainlands (`ref_gainlands_floating_cones.png`, on the island near Ripley and Dmitri) must go.
- Find what they are: probably a debug or editor marker, a waypoint or trigger gizmo, or a placeholder prop left visible.
- **If it marks something functional** (a teleport, quest point, rift or interaction), keep the function and replace the cone with the game's proper marker or nothing.
- Remove every one in the Gainlands, and **check every other zone** for the same object. Add a probe that no debug or editor-only mesh is visible in any zone.
- Shots before and after.

## Part C — Size: cut what doesn't change anything on screen
The Dec 5 night pass found nothing safe left among the game's files. The remaining options:
1. **A smaller game executable (do it if it works cleanly):** the `.exe` is 109 MB, the stock export template. Build a **custom Windows release template** with the engine features the game doesn't use turned off (for example the unused 3D physics extras, XR, WebRTC, navigation if unused, unused importers, Vulkan or GL drivers if only one is used, and whatever else applies; check the game's real use first). Use size-optimised build flags. Expect roughly 30–60 MB saved.
   - **Only ship it if** every test, smoke, probe, story bot and the exported checks pass exactly as with the stock template, and performance is no worse (re-run the Dec 5 night frame-time flows for Crosspath, a battle and the Capital).
   - If the toolchain can't be set up on this PC within about an hour, or anything differs, stop and report what it would take.
   - Record the build recipe in `docs/build/custom_template.md` and update `tools/export_windows.sh`.
2. **Music (prepare only, don't apply):** music is 304 MB of the pack. Make **A/B samples** for the owner: three representative tracks (an orchestral zone theme, the Gainlands' rock battle, the Shuffle House techno), each at the current quality, about 160 kbps and about 128 kbps Ogg, 30 seconds each, named clearly, in `G:\My Drive\Card Game Art\Music Review\Size test Dec 6\`. Report the total size the game would save at each setting. **Don't change the game's music.** The owner decides by ear.
3. **Anything else** that's truly identical on screen and in sound (for example duplicate files, unused engine data, the export's own settings). Measure each and report it.

## Part D — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the audits, the draft smoke, the walk smokes, `gamepad_smoke` and the probes (including the new debug-mesh probe);
   - the four story bots, one after another;
   - a 25-minute soak with the save guard on.
2. **Export 1.0.0** (with the custom template if it passed), then the exported smoke, the three `play_exported.sh` checks and a test bug report.
3. **`docs/overnight_report.md`,** at the top, under "Dec 6":
   - each part done or not, with shots;
   - the cones (what they were);
   - the size before and after;
   - the music sample sizes and where they are;
   - what's left;
   - the zip;
   - decisions needed (at most 4, each with a recommendation).
4. Commit and push. No public upload.
