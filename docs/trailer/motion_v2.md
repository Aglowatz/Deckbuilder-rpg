# Trailer v2: why v1 looked choppy, measured (Dec 18)

Two tools were written for this and are kept: `trailer/scripts/motion.py` measures a finished film frame by frame (how much the picture changed, how far it moved), and the director's `--trailer-trace` writes where the camera, the hero, the pointer and the fastest card were on every filmed frame (`trailer/scripts/trace_report.py` reads it).

## What was ruled out

| Suspect | Finding |
|---|---|
| The render or the encode dropping or doubling frames | No. The v1 final copies the film frame for frame; every file is a constant 60 fps (`60/1`, average rate equal). |
| A slow machine | No. Under the movie writer every game step is exactly 0.01667 s, however long the frame took to draw (the worst frame took 92 ms and it does not show). |
| A loading hitch | None found in any shot used; warm-ups run before the camera rolls. |

## What it was

| # | Cause | Where | Fix |
|---|---|---|---|
| 1 | **Walks were three held keys.** Eight directions only, so each change of leg was an instant 45-degree turn; between legs the hero stopped. In Crosspath he walked into the fountain and stood there. | The capture scripts | A new `path` command: a smooth curve through points, walked with the stick's input at a steady speed, started before the camera rolls so no shot begins from a standstill. |
| 2 | **Cuts landed in waits.** Shot scripts waited for the board to go idle and then waited again; v1's cuts used some of those stretches, so the picture stood still inside "action". | The capture scripts and the edit | Scripts no longer wait for idle; each cut goes from the decision to the result. |
| 3 | **Two portraits ghosting through each other** at every change of speaker. | The game (players saw it too) | Fixed in the game: speakers keep their sides. |
| 4 | **The hit pause and the final-blow slow motion.** On an impact the game freezes for 3 to 5 frames; on a final blow it runs at 30 % for 36 frames. | The game, by design (battle feel) | Left alone: it is the game's own impact effect and reads as one. |
| 5 | **The hero's walk cycle has four frames.** | The game's art | Not changed (art). Listed in `game_improvements.md`. |

## Before and after

"Uneven" is how much a frame's step differs from its neighbours', as a share of the step: 0 % is perfectly even motion. A "stall" is a moving thing standing still for a frame or more in mid-move; a "jump" is a step about twice its neighbours'.

### 1. A walk (Crosspath)

Traced in the game, frame by frame, 420 frames each.

| | v1 `walk_crosspath` (held keys) | v2 `v2_walk_town` (smooth path) |
|---|---|---|
| Frames the hero is moving | 270 of 420 | 419 of 420 |
| Hero's step, median (min to max) | 0.1102 m (0.0095 to 0.1103) | 0.1071 m (0.1070 to 0.1072) |
| Hero: uneven | 2.0 % | 0.1 % |
| Hero: stalls / jumps | 6 / 5 | 0 / 0 |
| Camera: uneven | 1.7 % | 0.1 % |
| Camera: stalls | 1 | 0 |

The same two shots measured in the finished films (whole-picture motion):

| | v1 film | v2 film |
|---|---|---|
| Frames with motion | 259 of 420 | 306 of 420 |
| Jitter (median / 95th percentile) | 5.0 % / 18.3 % | 3.1 % / 9.9 % |
| Stalls / jumps | 4 / 3 | 1 / 0 |

### 2. A card played by hand

| | v1 `beef_play` (a click; the card flies itself) | v2 `v2_infra_gourmand` (the card is dragged) |
|---|---|---|
| Pointer: frames moving | 56 | 189 |
| Pointer: uneven | 17.9 % | 18.6 % |
| Pointer: largest step | 46 px | 39 px |
| Largest single-frame move of any card | 362 px | 217 px |

The pointer's unevenness is the easing: a hand speeds up and slows down, and that is kept on purpose. What changed is that the card now travels with the hand instead of appearing mid-flight; the largest one-frame move of a card fell from 362 to 217 pixels. That remaining 217 is the hand's other cards closing the gap, which is the game's own animation.

### 3. A combat animation (the opening fight)

Frames whose picture is the same as the frame before, in the windows each cut opens with. The pointer is too small to count as a change, so "the same" here means a still board, with or without the pointer moving over it.

| | v1 opening (`hook_big_turn`) | v2 opening (`v2_hook_steal_yeet`) |
|---|---|---|
| First clip: still frames | 57 of 109 (52 %) | 77 of 191 (40 %) |
| First clip: longest still run | 48 frames (0.80 s), nothing moving | 36 frames (0.60 s), the pointer travelling to its target |
| Second clip: still frames | 27 of 109 (25 %) | 24 of 191 (13 %) |
| Second clip: longest still run | 23 frames | 24 frames (the game's slow motion on the final blow) |
| The attack itself (`v2_big_unit`, 32.8 to 35.2 s in the cut) | - | 7 still frames of 71, longest 5 (the hit pause) |

This is the smallest of the three gains, and it is stated as measured: a card game's board stands still between plays. What changed is that v1's longest still was a wait with nothing on screen moving, and v2's is a hand moving to the card it is about to pick. The rest are the game's own impact effects (cause 4).

## The finished files

`python trailer/scripts/check_mp4.py <file>` runs the frame-motion check on a finished MP4 and lists every stretch of 0.2 s or more where the picture does not change. In v2 those are the storybook picture, menus, boss cards, pop-ups, dialogue and the end card, plus a pointer moving over a still board; the table is in the report.
