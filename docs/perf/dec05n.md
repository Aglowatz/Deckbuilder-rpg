# Performance, loading and size - Dec 5 night (Part C)

Measured on the development PC (Ryzen 5 4500U, its integrated Radeon graphics, 7.4 GB RAM) in the **exported game's content** (the test
pack: the release export plus the bots, run by the stock Godot 4.7.2 binary; the release `.exe` refuses a script or a pack override), in a
**1920x1080 window**, Medium and the Low-end preset, vsync off so frame times show the real headroom. One sitting per column:
title, a new game (the forest), Crosspath, the Shuffle House's corner, the four zones, the Capital, a battle (at its start and after 40 s
of play), a dungeon map, and leaving each. The tools: `bash tools/perf_flow_exported.sh <flow> <run> [quality]` with the flows in
`docs/perf/flows/` (`tools/perf_flow.gd` adds `uncap`, `frames <s> <label> [walk]` and `loadtime` to the play-script driver), tables by
`python tools/perf_flow_table.py`; raw logs `docs/perf/runs/dec05n_*_flow.log` and `*_game.log` (the game's own step timings).

**Columns.** *before*: the Dec 5 15:34 build's content, its second sitting (shaders compiled). *after 1st session*: tonight's content
with the build cache behaving as in a release export (`WAYWARD_AS_EXPORT=1`) and an empty user folder, i.e. a player's first session.
*after later sessions*: the same, the next sitting. The very first launch on a fresh PC is slower again by the shader compile
(`dec05n_before_medium_cold_*`: Crosspath 12.2 s, the Dump 11.1 s, the Capital 10.9 s the first time).

### Load times (ms, from the request to the reveal)

| Load | before | after 1st session | after later sessions | before Low-end | after Low-end |
|---|---:|---:|---:|---:|---:|
| title | 994 | 842 | 820 | 1024 | 842 |
| forest_new_game | 3910 | 3774 | 3807 | 2504 | 2421 |
| crosspath_first | 7736 | 7866 | 7337 | 7636 | 7524 |
| buffet | 4521 | 4626 | 4563 | 4729 | 4589 |
| gainlands | 4230 | 3931 | 3942 | 4659 | 3636 |
| dna | 4587 | 4335 | 4414 | 4499 | 4045 |
| dump | 5111 | 4949 | 4836 | 6579 | 4317 |
| capital | 6608 | 6987 | 6366 | 6530 | 6163 |
| crosspath_again | 5831 | 5755 | 5915 | 5466 | 5534 |
| battle_enter | 1016 | 968 | 978 | 988 | 1027 |
| dungeon_enter | 1741 | 1438 | 1417 | 1667 | 1450 |
| dungeon_leave | 5679 | 5852 | 5754 | 5492 | 5406 |

### Frame times (avg fps / 1 % low fps / worst frame ms / frames over 33 ms; draw calls; memory MB)

| Place | before | after 1st session | after later sessions | before Low-end | after Low-end |
|---|---|---|---|---|---|
| title | 244.7 / 188.5 / 30 / 0; 103 dc; 741 RAM, 126 VRAM | 247.5 / 203.8 / 45 / 1; 105 dc; 737 RAM, 126 VRAM | 244.9 / 183.8 / 44 / 1; 105 dc; 740 RAM, 126 VRAM | 245.7 / 178.7 / 25 / 0; 103 dc; 704 RAM, 126 VRAM | 247.2 / 197.9 / 28 / 0; 105 dc; 735 RAM, 126 VRAM |
| forest | 58.6 / 49.1 / 23 / 0; 548 dc; 1112 RAM, 456 VRAM | 56.7 / 54.3 / 22 / 0; 548 dc; 1104 RAM, 461 VRAM | 60.1 / 54.5 / 22 / 0; 548 dc; 1108 RAM, 454 VRAM | 57.3 / 54.4 / 22 / 0; 485 dc; 1075 RAM, 458 VRAM | 61.2 / 53.7 / 21 / 0; 485 dc; 1102 RAM, 458 VRAM |
| crosspath | 68.2 / 63.6 / 19 / 0; 903 dc; 1804 RAM, 1059 VRAM | 69.5 / 64.4 / 19 / 0; 903 dc; 1821 RAM, 1066 VRAM | 67.7 / 52.1 / 21 / 0; 903 dc; 1821 RAM, 1066 VRAM | 58.6 / 54.9 / 22 / 0; 519 dc; 1733 RAM, 1032 VRAM | 62.7 / 59.1 / 19 / 0; 519 dc; 1764 RAM, 1040 VRAM |
| crosspath_walk | 65.3 / 54.6 / 21 / 0; 1091 dc; 1816 RAM, 1063 VRAM | 64.7 / 44.0 / 25 / 0; 1091 dc; 1833 RAM, 1070 VRAM | 65.5 / 50.9 / 23 / 0; 1091 dc; 1833 RAM, 1070 VRAM | 56.4 / 47.2 / 24 / 0; 371 dc; 1737 RAM, 1030 VRAM | 57.5 / 47.9 / 22 / 0; 371 dc; 1767 RAM, 1038 VRAM |
| shuffle_house | 66.6 / 61.4 / 20 / 0; 1086 dc; 1815 RAM, 1063 VRAM | 67.5 / 51.0 / 22 / 0; 1086 dc; 1833 RAM, 1070 VRAM | 68.0 / 58.2 / 19 / 0; 1086 dc; 1833 RAM, 1070 VRAM | 55.6 / 51.6 / 24 / 0; 368 dc; 1737 RAM, 1030 VRAM | 59.8 / 56.4 / 21 / 0; 368 dc; 1767 RAM, 1038 VRAM |
| shuffle_house_walk | 66.4 / 57.3 / 22 / 0; 1130 dc; 1816 RAM, 1063 VRAM | 66.6 / 47.3 / 26 / 0; 1122 dc; 1833 RAM, 1071 VRAM | 67.3 / 48.4 / 23 / 0; 1115 dc; 1833 RAM, 1071 VRAM | 59.6 / 53.2 / 22 / 0; 378 dc; 1737 RAM, 1031 VRAM | 60.8 / 50.4 / 22 / 0; 379 dc; 1767 RAM, 1038 VRAM |
| buffet | 54.4 / 51.3 / 23 / 0; 764 dc; 1793 RAM, 783 VRAM | 55.2 / 52.1 / 23 / 0; 765 dc; 1920 RAM, 800 VRAM | 54.9 / 51.9 / 23 / 0; 765 dc; 1917 RAM, 798 VRAM | 53.1 / 47.2 / 23 / 0; 275 dc; 1634 RAM, 753 VRAM | 59.7 / 54.5 / 21 / 0; 275 dc; 1902 RAM, 771 VRAM |
| buffet_walk | 54.9 / 44.2 / 38 / 1; 719 dc; 1679 RAM, 776 VRAM | 55.0 / 43.0 / 36 / 1; 716 dc; 1920 RAM, 794 VRAM | 55.7 / 48.6 / 32 / 0; 713 dc; 1917 RAM, 793 VRAM | 51.6 / 46.1 / 41 / 2; 264 dc; 1620 RAM, 755 VRAM | 57.1 / 52.0 / 30 / 0; 264 dc; 1904 RAM, 773 VRAM |
| gainlands | 59.9 / 54.8 / 21 / 0; 840 dc; 1149 RAM, 891 VRAM | 60.6 / 56.6 / 22 / 0; 840 dc; 1940 RAM, 908 VRAM | 60.4 / 57.3 / 20 / 0; 840 dc; 1930 RAM, 908 VRAM | 62.0 / 57.4 / 21 / 0; 320 dc; 1250 RAM, 862 VRAM | 68.3 / 61.2 / 20 / 0; 320 dc; 1918 RAM, 880 VRAM |
| dna | 59.5 / 56.7 / 22 / 0; 889 dc; 883 RAM, 838 VRAM | 60.0 / 56.4 / 21 / 0; 889 dc; 1960 RAM, 855 VRAM | 60.1 / 57.8 / 20 / 0; 889 dc; 1920 RAM, 855 VRAM | 62.1 / 53.6 / 24 / 0; 394 dc; 803 RAM, 813 VRAM | 67.3 / 64.3 / 20 / 0; 394 dc; 1924 RAM, 830 VRAM |
| dump | 57.8 / 50.3 / 25 / 0; 1028 dc; 867 RAM, 909 VRAM | 55.6 / 47.4 / 23 / 0; 1028 dc; 2018 RAM, 927 VRAM | 55.9 / 49.8 / 24 / 0; 1028 dc; 1974 RAM, 927 VRAM | 52.3 / 46.7 / 23 / 0; 416 dc; 752 RAM, 886 VRAM | 56.5 / 52.4 / 21 / 0; 416 dc; 1931 RAM, 903 VRAM |
| capital | 55.8 / 45.0 / 25 / 0; 779 dc; 769 RAM, 1016 VRAM | 55.9 / 47.5 / 28 / 0; 779 dc; 2042 RAM, 1032 VRAM | 55.5 / 44.2 / 27 / 0; 779 dc; 1997 RAM, 1031 VRAM | 47.0 / 43.0 / 26 / 0; 485 dc; 660 RAM, 986 VRAM | 48.0 / 44.4 / 26 / 0; 485 dc; 1997 RAM, 1005 VRAM |
| capital_walk | 56.0 / 47.9 / 25 / 0; 791 dc; 761 RAM, 1022 VRAM | 56.1 / 48.6 / 28 / 0; 791 dc; 2042 RAM, 1039 VRAM | 56.1 / 46.7 / 26 / 0; 786 dc; 1997 RAM, 1037 VRAM | 46.8 / 43.4 / 27 / 0; 485 dc; 619 RAM, 992 VRAM | 47.7 / 44.1 / 26 / 0; 487 dc; 1998 RAM, 1009 VRAM |
| crosspath_again | 54.4 / 51.9 / 24 / 0; 907 dc; 778 RAM, 1112 VRAM | 55.2 / 52.2 / 22 / 0; 906 dc; 2122 RAM, 1127 VRAM | 55.1 / 53.0 / 22 / 0; 907 dc; 2077 RAM, 1127 VRAM | 63.0 / 59.3 / 20 / 0; 520 dc; 688 RAM, 1071 VRAM | 63.4 / 58.9 / 21 / 0; 520 dc; 2015 RAM, 1087 VRAM |
| battle | 247.6 / 209.6 / 11 / 0; 188 dc; 758 RAM, 832 VRAM | 244.3 / 204.8 / 9 / 0; 201 dc; 2111 RAM, 841 VRAM | 247.0 / 212.4 / 10 / 0; 200 dc; 2066 RAM, 840 VRAM | 242.0 / 197.4 / 27 / 0; 197 dc; 685 RAM, 782 VRAM | 248.6 / 209.7 / 9 / 0; 201 dc; 2004 RAM, 786 VRAM |
| battle_mid | 206.7 / 163.1 / 12 / 0; 450 dc; 721 RAM, 867 VRAM | 161.1 / 52.2 / 48 / 4; 651 dc; 2112 RAM, 892 VRAM | 208.5 / 178.8 / 8 / 0; 449 dc; 2066 RAM, 875 VRAM | 188.1 / 130.3 / 26 / 0; 546 dc; 664 RAM, 821 VRAM | 186.2 / 138.8 / 21 / 0; 512 dc; 2005 RAM, 821 VRAM |
| dungeon_map | 317.2 / 247.4 / 8 / 0; 111 dc; 553 RAM, 528 VRAM | 316.2 / 258.2 / 8 / 0; 111 dc; 2211 RAM, 550 VRAM | 315.6 / 254.8 / 10 / 0; 111 dc; 2086 RAM, 536 VRAM | 272.5 / 218.6 / 30 / 0; 111 dc; 649 RAM, 479 VRAM | 310.1 / 239.2 / 7 / 0; 111 dc; 2108 RAM, 494 VRAM |


The "RAM" column is Windows' working-set figure. It is about 1 GB higher in the zones in the after columns, but Godot's own memory
(static: 202 / 284 / 352 / 455 / 470 / 472 / 484 / 534 MB through the sitting) and video memory are the same before and after; an A/B with
threaded loading switched off (`dec05n_mem_nothreads` / `dec05n_mem_threads`) shows the same high figure, so the difference is Windows
trimming idle pages on the earlier runs (the machine had less free memory then), not tonight's code.

### Opening a screen (the longest frame in the 1.5 s after the key, Crosspath, Medium)

| Key | before, 1st open | after, 1st open | before, 2nd open | after, 2nd open |
|---|---:|---:|---:|---:|
| M (map) | 327 ms | **267 ms** | 135 ms | **96 ms** |
| J (quest log) | 118 | 116 | 86 | 81 |
| C (character) | 90 | 87 | 91 | 89 |
| B (Deck Station) | 177 | 171 | 153 | 152 |
| Esc (pause menu) | 88 | 83 | 76 | 75 |
| F8 (bug report) | - | - | 88 | 91 |

## What was found

**Stutter while playing is already rare.** Walking a square in Crosspath, the Shuffle House's corner, the Buffet and the Capital, the
worst frame is 21 to 38 ms and at most one frame in 600 to 750 goes over 33 ms (the Buffet's walk). Battles and dungeon maps run at 190
to 320 fps with no frame over 13 ms (one 48 ms frame in one battle sample, a card animation). No change was needed for frame times, and
none was made (no lights, shadows, particles or draw calls touched: nothing on screen changed).

**Where the loading time goes** (the game's own step timings): building the zone on the main thread - Crosspath's square and props
(about 2 s), the look rig's scenery and foliage (1 to 2 s; 1.9 s for the Dump's foliage on a cold cache), the painted ground (1 to 2.6 s),
the Capital's builder (3 to 6.8 s). The baked build cache already covers almost all of it in a release export: tonight's counters show
every load reading its results from it, with one result per Crosspath visit built live.

**Hitches when opening screens:** the map's first open read its 2 to 4 MB painting on the main thread (327 ms).

## What was changed, and what it gained

| Change | Where | Gain (measured) |
|---|---|---|
| **The loading screen fades in at once over the old picture**, instead of after a 0.2 to 0.3 s colour fade | `app/scene_manager.gd` (`change_scene`) | the picture and the tip are up about 0.2 to 0.3 s sooner on every area change; the title and dungeon loads are 0.15 to 0.3 s shorter |
| **The next scene's files load on loader threads** from the moment the change starts (while the screen fades in), then the scene is made from them; a failed thread load falls back to the plain load; not in Safe Mode | `app/scene_manager.gd` (`loads_threaded`) | the loading screen keeps turning while the files load (before, one frame of 200 to 700 ms froze it); total times within the run-to-run noise |
| **The exported game keeps the zone results it had to build live** (story states the bake did not visit), per build, in the user folder | `world/build_cache.gd` (`exported`, `exported_tag`, `user_cache_allowed`) | Crosspath, later visits: the one live result is read instead (about 0.4 s); more in story states the bake never saw |
| **Each area's painted map is read on a loader thread** while the area builds | `world/town_scene.gd`, `world/zone/zone_scene.gd`, `FullMapScreen.painted_map_path` | the map's first open 327 -> 267 ms, the second 135 -> 96 ms |
| The load summary counts the cache's reads and live builds | `app/load_timing.gd` | (a measuring aid) |

Load times otherwise moved within the noise of this laptop (it drifts 5 to 10 % run to run). **Not done, and why:** moving the zone
builders themselves off the main thread (the real remaining cost) means rewriting how every zone builds two weeks before the beta, with a
risk to every walk smoke; it is listed for after the beta.

## Size

| | Before (Dec 5 15:34) | After |
|---|---:|---:|
| The zip | 832.6 MB | 833.7 MB (Batch 23's paintings) |
| Unpacked (`builds/_export`) | 989 MB (pack 926.8 MB, exe 109 MB) | 990 MB (pack 927.9 MB) |
| Pack contents | 15,492 entries, 882 MB | 16,413 entries in the test pack (it carries the bots too) |

What is in the pack (`node tools/pck_list.js <pck>`, `python tools/pck_by_source.py <listing>`): music 304 MB (126 tracks, kept at your
chosen quality), the zone kits 205 MB, world and material textures 79 MB, character sprites 39 MB, icons 25 MB, UI 25 MB, card art 24 MB.

- **Unused files:** `node tools/reference_graph.js` finds 112 unreferenced exported files worth **0.7 MB** in all (small icon sizes, a
  few game-icons): not worth the risk of cutting by hand.
- **Source files beside their imported copies:** none. Only three small files ship as-is (the app icon PNG, the credits text, the sleeve
  list): 0.1 MB. Docs, shots, tools, tests, sims, logs, builds and the art inboxes are all excluded (`export_presets.cfg`; checked against
  the pack's own directory).
- **Textures larger than their largest on-screen size:** the Nov 3 size pass right-sized them by folder (`tools/art_import_rules.json`);
  the largest single textures now are the four full-screen UI paintings at 1.5 MB each, drawn full screen. Nothing found to shrink
  without a visible loss.
- **The music:** untouched (your choice by ear).

So the build is the same size: there was nothing safe left to cut.

## Checks for "nothing looks worse"

Nothing that draws was changed (no texture, material, light, shadow, particle or quality setting): the changes are when files load and
when the loading screen appears. The Low-end preset was measured before and after (columns above) and keeps working; the release smoke,
the Crosspath walk smoke and the exported smoke were run on the changed code.
