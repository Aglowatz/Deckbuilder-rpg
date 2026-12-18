# Dec 18: trailer v2 — smooth footage, clean dialogue shots, a new Necrocrat scene, upbeat music, and the director's brief

Repo: C:\Dev\Deckbuilder-rpg. Work autonomously from start to finish. Log questions under "Trailer v2" in `docs/overnight_inbox.md` and take the safest choice.

Read first, in this order:
1. **`docs/trailer/Wayward_Path_Trailer_Director.md`**, the owner's creative brief for the trailer. Follow it in full: the audit, the first ten seconds, the combat stories, infrastructure and Path resources, collecting, the four Paths with humour, the story, the editing standards, music, three review passes, the scorecard and the deliverables.
2. The "Trailer" section at the top of `docs/overnight_report.md` (filmed Dec 18).
3. `trailer/README.md` and `docs/trailer/shotlist_review.md`.

Run `git status` and tag `pre-trailer-v2`. Report uncommitted changes and don't touch them.

House rules are as in `docs/prompts/fable_dec17_trailer.md` and `docs/prompts/fable_dec09_night.md`:
- one Godot at a time;
- never edit while Godot runs;
- **SaveGuard**;
- at least 25 GB free before filming, stopping below 8 GB;
- commit and push in small steps, no public upload, no paid APIs.

**Keep v1 renders** for comparison; v2 files get new names.

## The owner's verdict on v1 and what must change

### 1. The footage is choppy (top priority)
The filmed video isn't smooth and doesn't look good. Movie Maker films at a fixed 60 fps, so the jerkiness almost certainly comes from something that doesn't follow the game's fixed clock. For example:
- code using wall-clock time (`Time.get_ticks_msec/usec`, `OS` time, timers or tweens set to ignore time scale, threaded loading) while each shot ran 10–40 times slower than real time;
- the scripted cursor or camera stepping on real time;
- physics running at a different rate from rendering, without interpolation;
- shader `TIME`;
- the Remotion side resampling, `speed` changes dropping or duplicating frames, a wrong frame rate in the composition, or a variable frame rate in the encode.

**Measure it, don't guess:**
- count duplicate and skipped frames, and measure the per-frame motion of the camera, the cursor and a moving card, in a raw film and in the final render;
- find where each stutter comes from and fix it at the source;
- then prove it with a graph or table of frame-to-frame motion, before and after, for at least three shots (a walk, a card drag and a combat animation).

If a stutter comes from game code that would also stutter for players (for example wall-clock animation), fix it in the game. That's a bug fix, not a gameplay change; say what you changed. Otherwise fix it in the capture or edit path.

**Also:**
- camera moves should ease, never snap;
- walking shots should use smooth paths at a steady speed;
- cursor moves should keep the eased, hand-like motion with no jumps;
- no shot may show a loading hitch: extend the warm-up until it's gone.

### 2. Dialogue shots: Tessar standing in people, and overlapping portraits
- When the wanderer talks to someone in the trailer, **he often seems to stand on or inside them.** Fix the shot scripts: stop at a natural talk distance, face each other, and keep both readable from the camera. If the game's own talk distance lets the player end up inside an NPC in normal play, fix that in the game too (a bug fix).
- **The dialogue portraits overlap and look bad.** Find out why (two portraits at once, the speaker's portrait over the other's, a portrait over the world sprite, a box on top of another). If it happens in normal play, fix it in the game. Otherwise fix the shot.
- Before you film any dialogue shot, check one clean frame of it.

### 3. A different Necrocrat scene
The current Department of Necrotic Affairs shot doesn't look good. **Replace it.**
- Film three to five candidates from the Necrocrat zone, its hub, a boss or its board, and pick the best-looking and funniest. Use the paperwork humour the brief asks for: the "FILE PAPERWORK" beat and the stamp.
- Show the candidates in the review file.

### 4. Music: more exciting and upbeat
v1's music is too calm.
1. **Audition the game's tracks first** for energy and tempo: battle, boss and arena tracks. Rank the five best, with BPM and why.
2. **Making new music is allowed.** The owner's own tools are in `C:\Dev\music_tools` (fluidsynth, soundfonts; LMMS is installed), and the game's music was made with them. If no existing track is upbeat enough, or none has the right shape (a strong opening, a build, a short drop or stop for the Necrocrat stamp, a big finish timed to the end card), **compose a new trailer track** in the game's musical style and instruments, from the game's own themes where possible. Render it to WAV and OGG, and add its source files to the repo under `trailer/music/`.
3. You may also cut and edit an existing track to the trailer's shape, with clean loops and beat-matched edits.
4. Deliver **at least two music options** for the v2 cut (for example the best existing track, edited, and the new track). Render the primary trailer with the strongest, and the other as an alternate.
5. Keep the game's sound effects in the mix (card plays, resources, impacts, comedic sounds) as the brief asks.

### 5. Facts to use, and to check
- **The card count:** v1 used "330+ CARDS" from your count; the brief says "340+".
  - Recount the collectible cards and use the true figure rounded down. Never a figure higher than the real count.
  - Say which you used and why.
- **Check each claim in the brief's list against the game before it appears on screen:** no microtransactions, no paid booster packs, single-player only, the 15–20 hours, and the exact resource names (Ingredients, Weights, Garbage, Red Tape). Use the names exactly as the game spells them.
- **The game is never shown or described as a roguelite.**
- **No spoilers**, as the brief lists.

## Deliverables
These come from the brief, section 15. They go in `builds/trailers/v2/`, with the docs in `docs/trailer/`.
1. `v2_story_75s.mp4`, the primary Steam trailer, plus the alternate-music version.
2. Three alternative openings (A: a combo, B: exploring into battle, C: a funny character into combat). Each is a full 75 s cut with only the opening changed, so they are drop-in comparable.
3. `v2_teaser_30s.mp4`.
4. Square and vertical versions of the primary and the teaser.
5. `docs/trailer/shotlist_review_v2.md`, the thumbnail review: each shot with its 1–10 score, why it's in, what it replaced, and the candidates not used.
6. **`docs/trailer/scorecard_v2.md`, the weighted scorecard**, with timestamps as evidence and honest scores (target 90 or more; don't inflate). It also covers:
   - the three passes (structure, visual, emotional) and what each changed;
   - the 640x360 muted check;
   - six simulated one-second microtrailer excerpts, each judged.
7. **`docs/trailer/game_improvements.md`**, the game changes that would make better footage, each marked "edit only" or "needs a game change".
   - **Don't make these game changes**, except the bug fixes allowed above (stutter, standing inside NPCs, overlapping portraits).
   - List every game file you changed for those, with tests.

## Checks and report
1. **Tests:**
   - all trailer tests;
   - the test shards touched by any game fix;
   - the audits;
   - a walk smoke and a dialogue smoke for the game fixes;
   - the save-guard check before and after.
2. **Every MP4:**
   - ffprobe: size, 60 fps constant, H.264 and AAC, length;
   - loudness, about -14 LUFS for the Steam master;
   - decode it whole;
   - look at frames every half second around the key actions;
   - the frame-motion check for stutter.
3. **`docs/overnight_report.md`,** at the top, under "Trailer v2 (Dec 18)":
   - the cause and fix of the choppiness, with the measurements;
   - the dialogue fixes;
   - the new Necrocrat shot;
   - the music options and the choice;
   - the paths of every file;
   - the scorecard total;
   - the game files changed;
   - decisions needed (at most 6, each with a recommendation).
4. Commit and push the code, the edits, the music sources, the brief and the docs (not the films or renders). No public upload.
