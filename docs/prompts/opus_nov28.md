# Nov 28: NPC markers and a "talk" marker, a brighter Endless Buffet, the owner's playtest fixes

Repo: C:\Dev\Deckbuilder-rpg. This run is on Opus. Work without stopping to ask. Log questions under "Nov 28" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
- the top of `docs/overnight_report.md` ("Nov 27 day");
- the owner's screenshots in `docs/overnight_shots/nov28/ref_*.png`:
  - `ref_marker_tarragon.png`: Sous-Chef Tarragon's quest marker sits off his head;
  - `ref_buffet_turntable.png`: the Endless Buffet's turntable and its brown look;
  - `ref_buffet_tower_house.png`: a tower fused into a house;
  - `ref_draft_table_outlines.png`: the draft table's painted outlines not under the three cards.

Run `git status` and tag `pre-nov28`.

House rules are as in `docs/prompts/opus_nov26_day.md`:
- STOP_OVERNIGHT;
- one Godot at a time, `--min-free=1200`;
- sims batched at most 30 variants with a 20-minute limit;
- commit and push after each part, no public upload;
- the owner constraints, except that the owner has asked for the Endless Buffet's grade to change (Part B);
- a test for every change.

Shots go in `docs/overnight_shots/nov28/`, new lines in `docs/dialogue/nov28_lines.csv` with `_ids.txt`, and new art rows in `docs/art/batch22.csv`.

**Saves:** the SaveGuard rules from Nov 27 stand. Never touch the owner's real save folder; check it before and after every bot or script run.

**Balance:** change no numbers except Royal Audit (Part D). The Nov 26 night proposals still wait for the owner.

## Part A — NPC markers
1. **Markers over the wrong spot.** Quest, hand-in and interaction markers don't sit over many NPCs' or objects' heads. In the screenshot, Sous-Chef Tarragon's yellow marker floats to his side.
   - Find the cause: a fixed height or offset, the sprite's pivot, the marker anchored to the wrong node, or the camera's perspective.
   - **Anchor every marker** above the top of the sprite's visible pixels (or the object's real top), centred on it, for every NPC and interactable in every zone, town and dungeon hub, from every camera preset.
   - **Add a probe and test:** for every NPC and object with a marker, the marker is centred over it (within a few pixels) and just above its head at the default and steepest cameras.
   - Shots before and after in Crosspath, each zone town and the Capital.
2. **A new marker for NPCs you can talk to who have no quest** (the owner's request). Build it like this:
   - **A small speech bubble with "…"** in the game's painted UI style (cream bubble, dark outline), smaller and quieter than the quest markers.
   - It appears **only when the player is near** (about 6–8 m) and fades in and out, so towns don't fill with icons. Quest markers keep showing at their current range.
   - **Priority:** a quest to hand in, then a quest to offer, then the talk bubble. Show only one marker per NPC.
   - **When the NPC has something new to say** (a line not yet heard, or one changed by story progress), the bubble has a gentle bob or sparkle. Once everything has been heard, the bubble is dimmed.
   - Shops and services keep their existing markers or icons; don't stack the bubble on them.
   - Add the marker meanings to the help or legend if the game has one.
   - Tests: priority, range, the new and heard states, and saves keeping what's been heard.
   - Shots in Crosspath and one zone.

## Part B — The Endless Buffet: bright, fun, alive
1. **Remove the brownish cast.** Lighten and brighten its colour grade, lighting and fog: warmer, clearer whites, saturated candy and food colours, a cheerful sky. It should still feel like its own zone and look different from the others. Check the Buffet's town, its dungeons and its battles.
2. **Silverware that's bright and sparkles:** polished, reflective forks, spoons and knives with highlights and a light, occasional twinkle (keep it cheap: shared particles, no heavy shaders).
3. **The turntable** (the big spinning circle in the middle): today the player dips low when stepping on and off it.
   - Make getting on and off smooth.
   - Keep the player on the same plane: the platform top flush with the ground, or a gentle lip the controller steps over.
   - No bobbing while it spins, and NPCs and the camera behave the same.
   - Test: the player's height stays within a few centimetres while crossing on and off at several angles.
4. **The tower fused into the house:** separate them so neither overlaps the other and the spacing looks good. Check the rest of the Buffet for any other overlapping buildings and fix those too (a probe for overlapping building bounds in every zone would be ideal).
5. **Shots before and after:** the town square, the turntable, the tower and house, a dungeon map and a battle.
6. **Keep the walk smokes and fade probe green.**

## Part C — Battle and draft UI
1. **Escape cancels target selection** in battles, the same as the Cancel button. Make sure it doesn't also open the pause menu on that press. Controller back does the same. Add a test.
2. **The draft table's three outlines** don't line up with the three cards on offer.
   - Line the cards up with the outlines, at every window size, for every pick screen (zone drafts, the Shuffle House, the rewards' "take one of three").
   - If the outlines are painted into the table picture and can't be matched at every size, draw them in the UI instead under each card, and add a Batch 22 row for a clean table without outlines.
   - Shots at 1280x720 and 1920x1080.

## Part D — Cards and tokens
1. **Royal Audit costs 3.** Update the text and add a test.
2. **The Overgrown Scarecrow's Crow** (the Rotheart draft encounter) shows mushroom art. Give the Crow token the best stand-in from existing art (a bird) and add a Batch 22 row: `TOK-CROW`, a scruffy 1/1 crow from the Rotheart's fields, in the token style.
3. **The Raccoon bug.** With a Raccoon out, units may eat Garbage for free. "Free" means **no energy and no extra costs** (life or anything else), but **a real Garbage is still used.** Today the Possum Prowler can be pumped without limit with a Raccoon on the board. It's intermittent: another time it worked correctly.
   - Find every path where an eat happens (the button, the AI, auto-play, effects that eat, two Raccoons, a Raccoon entering mid-turn, Garbage at 0).
   - Fix it so every eat needs and spends a Garbage.
   - Tests: with and without the Raccoon, at 0, 1 and 3 Garbage, for the player and the AI, and for the Possum Prowler and other eaters.
   - Check other "free" effects for the same mistake.
   - **Note in the report** that the Raccoon's draft numbers in the Nov 26/27 audits may have been inflated by this bug. Re-run the Raccoon's draft lift after the fix, batched, and report it.

## Part E — Checks, build, report
1. **Tests and smokes:**
   - all test shards green, in small groups;
   - the draft smoke, the walk smokes and the probes (including the new marker probe);
   - the four story bots, one after another;
   - one 25-minute soak: `bash tools/soak_bot.sh 5 25 1920x1080`, with the save guard on.
2. **Export 1.0.0:** `EXPORT_LOW_MEMORY_OK=1 bash tools/export_windows.sh 1.0.0`, then the exported smoke and the three `play_exported.sh` checks. Godot must be closed. If the owner's Godot is open, skip the export and say so.
3. **`docs/overnight_report.md`,** at the top, under "Nov 28":
   - each part done or not, with shots;
   - the marker cause and fix;
   - the Raccoon cause and its re-measured draft lift;
   - what's left;
   - the zip;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push. No public upload.
