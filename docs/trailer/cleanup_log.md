# Trailer V6: cleanup log (Jan 2)

Free space on C: before: **18.79 GB**. After the first cleanup (before filming): 19.73 GB. At the end, with every V6 film, stem and QA file on disk: **17.40 GB**. Free space never went under 17.3 GB while filming or rendering (the floor was 8 GB). Nothing was moved to `G:\My Drive\Wayward Trailer Archive\` (nothing was in doubt).

`builds/trailers/` was 1.1 GB, `trailer/_capture/` 585 MB, `steam/trailers/` 390 MB at the start; now 640 MB (all V6), 954 MB, 213 MB (the three V6 masters).

| When | Deleted | Size |
|---|---|---|
| before filming | `builds/trailers/v5/`: `qa/`, the four `*_stems` folders, every `v5_social*` film and log, `v5_steam_wishlist.mp4` and its log, `checks.md` | about 960 MB |
| before filming | `trailer/_capture/placements_v5_*.json`, `props_v5_*.json` | under 1 MB |
| after the V6 master was checked | `builds/trailers/v5/v5_steam.mp4` and its log (the one V5 master kept until then) | 148 MB |
| after the V6 master was checked | the four V5 masters in `steam/trailers/` (replaced by `steam/tools/make_trailer_masters.sh`) | 390 MB |
| after the V6 master was checked | 20 takes V6 does not use, film and marks (`v4_deck_add`, `v4_puzzle`, `v5_bake_b`, `v5_capital`, `v5_freed_b/g/n/r`, `v5_kitchen`, `v5_primm`, `v5_pump`, `v5_pump_b`, `v5_questlog`, `v5_recycle`, `v5_recycle_b`, `v5_station`, `v5_talk_bertram`, `v5_wake`, `v5_walk_forest`, `v5_worldmap`) in `trailer/_capture/shots/` and their hard links in `trailer/remotion/public/shots/` | 245 MB (the links name the same data) |

Kept: the generator code, schemas, scripts, every recipe (`shots_v5.json` can film the deleted takes again), fixtures, music sources, the 20 takes V6 uses, the five silent V6 pictures in `trailer/_capture/` (a new mix needs no new render), the V6 stems and QA sheets.

---

# Trailer V5: cleanup log (Jan 1)

The owner's instruction: nothing from v1 to v4 is worth keeping. Every deletion is listed with its size. Nothing was moved to the archive drive (nothing was in doubt).

Free space on C: before: **18.55 GB**. `builds/trailers/` was 3.0G, `trailer/_capture/` 2.5G, `trailer/remotion/public/shots/` 1.4G (hard links to the same takes).

## Deleted

| What | Size |
|---|---|
| `builds/trailers/v1_story_75s_2026-12-17_ANIMATIC.log` | 4.0K |
| `builds/trailers/v1_story_75s_2026-12-17_ANIMATIC.mp4` | 48M |
| `builds/trailers/v1_story_75s_2026-12-17_ANIMATIC_contact.jpg` | 660K |
| `builds/trailers/v1_story_75s_2026-12-17_ANIMATIC_square.mp4` | 31M |
| `builds/trailers/v1_story_75s_2026-12-18.log` | 4.0K |
| `builds/trailers/v1_story_75s_2026-12-18.mp4` | 118M |
| `builds/trailers/v1_story_75s_2026-12-18_contact.jpg` | 952K |
| `builds/trailers/v1_story_75s_2026-12-18_square.mp4` | 80M |
| `builds/trailers/v1_story_75s_2026-12-18_vertical.mp4` | 84M |
| `builds/trailers/v1_teaser_30s_2026-12-17_ANIMATIC.log` | 4.0K |
| `builds/trailers/v1_teaser_30s_2026-12-17_ANIMATIC.mp4` | 18M |
| `builds/trailers/v1_teaser_30s_2026-12-17_ANIMATIC_contact.jpg` | 460K |
| `builds/trailers/v1_teaser_30s_2026-12-17_ANIMATIC_vertical.mp4` | 14M |
| `builds/trailers/v1_teaser_30s_2026-12-18.log` | 4.0K |
| `builds/trailers/v1_teaser_30s_2026-12-18.mp4` | 28M |
| `builds/trailers/v1_teaser_30s_2026-12-18_contact.jpg` | 456K |
| `builds/trailers/v2` | 971M |
| `builds/trailers/v2b` | 858M |
| `builds/trailers/v4` | 806M |
| `trailer/_capture/animatic` | 55M |
| `trailer/_capture/preview` | 270M |
| `trailer/_capture/det_a` | 7.7M |
| `trailer/_capture/det_b` | 7.7M |
| `trailer/_capture/sheet` | 320K |
| `trailer/_capture/mk` | 282K |
| `trailer/_capture/` loose files: props, placements, logs, check stills, the six `*_v4pic.mp4` edit renders (87 files) | 720 MB |
| `trailer/_capture/shots/` everything not `v4_*` (v1, v2, v2b takes; 174 files) | 1128 MB |
| `trailer/_capture/raw/` everything not `v4_*` (v1, v2, v2b takes; 117 files) | 0 MB |
| `trailer/remotion/public/shots/` everything not `v4_*` (v1, v2, v2b takes; 55 files) | 1087 MB |
| `trailer/remotion/public/music/TRAILER-V2-A-TEASER.ogg` | 740K |
| `trailer/remotion/public/music/TRAILER-V2-A.ogg` | 2.0M |
| `trailer/remotion/public/music/TRAILER-V2-B.ogg` | 1.7M |
| `trailer/remotion/public/music/MUS-TOWN-BATTLE.ogg` | 2.7M |

## Kept

- the generator: `trailer/` code, schemas, scripts, recipes, fixtures, `tools/trailer/`;
- `trailer/music/` (sources and rendered cues);
- `trailer/_capture/userdata/` (the capture runs' own user-data folder and its fixture saves);
- the V4 real-play takes (`trailer/_capture/shots/v4_*`, their marks in `raw/`, their links in `trailer/remotion/public/shots/`, the finder lists `v4_find_*.txt`), as candidates only;
- `steam/trailers/` until the V5 masters replace it;
- `trailer/remotion/public/art|fonts|sfx` (copies of game files the render needs).

Free space after the first clean-up: **23.67 GB**.

## End of the V5 run (Jan 1)

**V4 takes V5 uses (kept):** `v4_walk_town`, `v4_walk_gain`, `v4_walk_buffet`, `v4_walk_dump`, `v4_walk_dna`, `v4_layoffs`, `v4_giant`, `v4_draft`, `v4_puzzle`, `v4_deck_add` (their recipes were copied into `trailer/shots/shots_v5.json`).

**V4 takes V5 didn't use (deleted, with their marks, links and finder lists):**

| Take | Size |
|---|---|
| `v4_challenger` | 3 MB |
| `v4_feast` | 6 MB |
| `v4_hook` | 17 MB |
| `v4_iron` | 7 MB |
| `v4_mix` | 6 MB |
| `v4_possum` | 8 MB |
| `v4_reward` | 7 MB |
| `v4_find_feast.txt`, `v4_find_hook_*.txt`, `v4_find_iron.txt`, `v4_find_mix.txt`, `v4_find_possum.txt` | under 1 MB |

**Render intermediates deleted:** the silent pictures `trailer/_capture/*_v5pic.mp4` (1,234 MB), the preview frames `trailer/_capture/preview/` (71 MB), the test render and the render and preview logs.

**Old Steam masters replaced:** `steam/trailers/wayward_path_gameplay_trailer_75s*.mp4` and `wayward_path_teaser_30s*.mp4` (309 MB, cut v2b) were removed by `steam/tools/make_trailer_masters.sh` when it wrote the four V5 masters (390 MB).

**What V5 left on disk:** `builds/trailers/v5/` 1,100 MB (eight films, stems, QA sheets); `trailer/_capture/` 585 MB (37 takes: 27 new, 10 from V4; finder lists; the capture user-data folder); `steam/trailers/` 390 MB.

**Nothing was moved to `G:\My Drive\Wayward Trailer Archive\`:** nothing deleted was in doubt.

**Free space on C: at the end: 21.81 GB** (18.55 GB before the run; 23.67 GB after the first clean-up; never under 20.6 GB while filming or rendering).
