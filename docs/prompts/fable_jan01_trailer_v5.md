# Jan 1: trailer V5, "Welcome to Pathordia"

Working directory: C:\Dev\Deckbuilder-rpg. Use Godot 4.7.2 only. Work autonomously from start to finish. Log questions under "Trailer V5" in `docs/overnight_inbox.md` and take the safest choice.

Read first:
1. **`docs/trailer/v5_brief.md`: the owner's brief. It supersedes every earlier trailer brief, including the V4 package.** Follow it in full: the structure, the Path names and taglines, the must-show list, typography, sound, the real-play rule and the outputs.
2. `trailer/README.md`, and the generator's code and recipes (`trailer/`).
3. The "Trailer V4" section of `docs/overnight_report.md`, for how the V4 takes were captured (the method only; its creative choices are superseded).
4. The Dec 31 sections: the new node icons, the press kit, the screenshots.

You are the creative director, editor, capture director and sound designer. The benchmark is the Steam trailers of Balatro, Inscryption, Cult of the Lamb, SteamWorld Quest and Cross Blitz. Be ambitious and critical, and review the actual renders after every pass.

Run `git status` and tag `pre-trailer-v5`. Report uncommitted changes and don't touch them.

House rules:
- one Godot at a time, never edit while Godot runs, STOP_OVERNIGHT honoured;
- **SaveGuard**: capture runs use their own user-data folder; hash the owner's save folder before and after;
- don't change the shipping game for a shot; if a game bug blocks a take, log it and use a truthful alternative;
- commit and push the code, edits, recipes, music sources and docs in small steps (not renders or raw captures);
- no public upload; nothing sent to Steam.

## Step 1 — Clear the old trailer material (the owner's instruction)
The owner says **nothing from v1 to v4 is worth keeping.**
1. Measure the free space on C:, and the size of `builds/trailers/` and `trailer/_capture/`.
2. **Delete:**
   - all of `builds/trailers/` (v1, v2, v2b, v4 and the rest);
   - everything in `trailer/_capture/` except:
     - the fixtures and user-data templates the generator needs;
     - **the V4 real-play raw takes**, kept only as candidates. Reuse one only if it fits the V5 brief exactly. At the end of the run, delete every V4 take V5 didn't use.
   - the old props, edit renders and animatics.
3. **Keep:**
   - the generator code, schemas, scripts, recipes and fixtures;
   - the music sources in `trailer/music/`;
   - `steam/trailers/` until the V5 Steam masters replace it (then replace its contents with V5's);
   - anything outside the trailer folders.
4. If you're unsure whether something is old trailer material, **move it** to `G:\My Drive\Wayward Trailer Archive\` (check that the copy's size matches) instead of deleting it.
5. Log every deletion and move in `docs/trailer/cleanup_log.md`, with the sizes, and the free space before and after.
6. Keep at least 8 GB free while filming.

## Step 2 — Check the facts before any caption
- **The country is "Pathordia"** (check the game's text). "Pathwork" is the use of the Paths.
- The four Paths' plural names as the game uses them (Beefcakes, Gourmands, Refusemancers, Necrocrats).
- The real story wording (how the game phrases the Paths, harmony and Primm), so that story captions match the game.
- The resource names (Iron, Ingredients, Garbage, Red Tape).
- The verified card count (the Steam draft says 330+).
- That single-player, not a roguelike, no multiplayer and no microtransactions are all true. That Gourmands bake Golems with Ingredients, and that Refusemancers recycle Garbage, in real cards.
- Adjust any caption whose claim isn't true in the game, and say so.

## Step 3 — Capture
Film every section in the brief with the real-play rule:
- the best-looking world areas;
- mid-game battles for each Path, each showing its tagline's action, with the resource counter visibly changing;
- multi-Path cards and a cross-Path combo;
- a pack opening;
- the collection, the deckbuilder, the character page and equipping gear;
- a level-up;
- a quest completing;
- a dungeon map with its node icons;
- a draft pick and a puzzle;
- story scenes (no spoilers);
- the zone-freed moments;
- a big late-game turn.

Film several candidates per beat, with handles. Keep the cursor smooth, the hero clear of NPCs, the portraits apart, no error tooltips and no stuck panels. Check the frames of every take before using it.

## Step 4 — Music and sound
- One upbeat arrangement from the game's main theme, following the brief's sections, with the drop-out for "File... paperwork?" and the stamp as its hit.
- The game's own sounds on the real actions.
- Prefer short, punchy instruments and sparse arrangements; avoid exposed synthetic brass and strings.
- Separate stems.
- About -14 LUFS, with true peak at -1.5 dBTP or below.

## Step 5 — Edit, render, review, iterate
1. **Build the V5 edits** (Steam master about 80–90 s; social 30 s) in the existing Remotion pipeline, with new typography per the brief:
   - Path names large, in their colour, with the icon;
   - taglines beneath them;
   - the Necrocrat comic timing;
   - the end card with the title, "A single-player deckbuilding adventure", "Build your deck. Remember the past. Save the kingdom." and the call to action ("Free the four lands. Defeat Primm. Save Pathordia." before it, and "Coming soon to Steam", with "Wishlist on Steam" as a one-line swap).
2. **Render, then review at full size, at 640x360 muted, and as six one-second micro-trailer samples.** Check:
   - within 3 s: moving world and a card battle;
   - within 10 s: a deckbuilding RPG;
   - every caption followed by its action;
   - every Path's picture matching its tagline;
   - no error, spoiler or glitch frame;
   - text inside the safe area.
3. Fix what's weak, and repeat at least twice more. Keep the intermediate renders only until the final one is done.
4. **Outputs** in `builds/trailers/v5/`:
   - the Steam master, 1920x1080 at 60 fps (CFR, H.264, AAC, about -14 LUFS);
   - the 30 s social cut in 16:9, 1:1 and 9:16, framed by hand.
   
   Check each with ffprobe and `trailer/scripts/check_mp4.py`. Replace `steam/trailers/` with the V5 masters.

## Step 6 — Report
At the top of `docs/overnight_report.md`, under "Trailer V5", **best master first**:
- the file paths;
- the cleanup log summary and the free space;
- the fact checks, and any caption changed because a claim wasn't true;
- each section of the brief: done, and which take (and what replaced the ideal if it wasn't possible);
- the QA measurements;
- the remaining issues;
- an honest score out of 10 for the hook, clarity, pacing, sound, polish and wish-to-play;
- decisions needed (at most 6, each with a recommendation).

Commit and push. No public upload.
