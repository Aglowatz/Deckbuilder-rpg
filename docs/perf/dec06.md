# Size - Dec 6 (Part C): the game executable, the music, and what else could go

Nothing on screen or in sound was changed today. The game's music is untouched. Measured on the development PC (Ryzen 5 4500U,
its Radeon graphics, 7.4 GB RAM).

## In short

| What | Saves on disk | Saves in the download | State |
|---|---:|---:|---|
| A custom game executable (the engine without what the game never uses) | **46 MB** (109 -> 63 MB) | **18 MB** (38 -> 20 MB inside the zip) | built, checked, **ready but not used in today's build** (your call: decision 1) |
| Music at about 160 kbps (Vorbis q5) | about 70 to 95 MB | the same | samples made; nothing changed (decision 2) |
| Music at about 128 kbps (Vorbis q4) | about 105 to 125 MB | the same | samples made; nothing changed |
| Two textures stored several times | 4.5 MB | about 4 MB | measured, not changed |
| Two stray dev files in the pack | 6 KB | 6 KB | removed from the export |
| The zip at its strongest standard setting | 0 | 0.5 MB | not worth the longer export |

The brief expected 30 to 60 MB from the executable. That holds on disk (46 MB). The download shrinks by less, 18 MB (2 %),
because the stock executable is the one part of the build a zip already squeezes well (109 MB down to 38 MB); the pack beside
it (928 MB of music and pictures that are compressed already) barely shrinks at all.

## 1. The custom executable

The recipe, the list of what is left out and why each is safe: **`docs/build/custom_template.md`**. Built with
`bash tools/build_custom_template.sh` (about 20 minutes the first time; the toolchain is a folder under `C:\Tools\godot-build`,
nothing was installed).

| Executable | Size | Inside a zip |
|---|---:|---:|
| Stock Godot 4.7.2 release template (today's game) | 109,268,480 bytes (109.3 MB) | 38.1 MB |
| Custom, size-optimised (`wayward_windows_release_x86_64.exe`, SHA-256 `d0b79ebff333...`) | 62,899,712 bytes (62.9 MB) | 20.1 MB |
| Custom, speed-optimised (the same trimming, the stock optimisation; a fallback, not needed) | 83,043,840 bytes (83.0 MB) | not measured |
| Custom without Direct3D 12, ANGLE and the screen reader (the first proof build; cannot ship) | 44,299,776 bytes (44.3 MB) | |

### How it was checked

The exported checks have always run on the stock *editor* binary, because a release executable refuses the test arguments. A new
runner, `tools/run_on_template.sh`, starts a release executable the way a player's game starts (it finds the pack beside it) and
picks the test scene with an `override.cfg`. So for the first time the stock release executable and the custom one went through
the same runs, on the same pack (the Dec 6 04:26 test pack), one after the other:

| Check | Stock release executable | Custom executable |
|---|---|---|
| The exported smoke, Direct3D 12 | PASSED, 20 checks | PASSED, 20 checks; the result lines are the same |
| The exported smoke, Vulkan | PASSED, 20 checks | PASSED, 20 checks |
| The exported smoke, OpenGL (Compatibility), without Safe Mode | 17 pass, 3 fail (the pause menu is not up after six Esc taps) | the same 17 and the same 3 |
| Play check A (title, credits, new game, Crosspath, shop, Deck Station, Wardrobe, packs, a battle, pause, settings, save, load) | ran to the end, 0 script errors, 16 shots | ran to the end, 0 script errors, 16 shots |
| Play check B | ran to the end, 0 script errors, 6 buttons skipped | the same, line for line |
| Play check C | ran to the end, 0 script errors | ran to the end, 0 script errors |
| The measured flow (title, forest, Crosspath, the four zones, the Capital, a battle, a dungeon), twice | ran to the end both times | ran to the end both times |
| The engine's warnings and errors while playing | none | none |

Play check A's battle goes differently on every run (the stock executable against itself as well: 16 and 23 bot decisions in two
runs), so its logs are compared by what was reached, not line by line.

### Frame times and load times (1920x1080, Medium, Direct3D 12, vsync off)

"1st" is each executable's first sitting, "2nd" its second. The stock executable's first sitting was the first run of the day on
an empty build cache, which is why its first loads are long; compare the 2nd columns.

### Load times (ms, from the request to the reveal)

| Load | stock 1st | stock 2nd | custom 1st | custom 2nd |
|---|---:|---:|---:|---:|
| title | 867 | 820 | 788 | 841 |
| forest_new_game | 8951 | 3384 | 4075 | 3347 |
| crosspath_first | 12693 | 6729 | 6845 | 7026 |
| buffet | 6072 | 4197 | 4321 | 3855 |
| gainlands | 4588 | 3560 | 3418 | 3361 |
| dna | 6810 | 4109 | 3947 | 3679 |
| dump | 5500 | 4353 | 4373 | 4114 |
| capital | 7313 | 5477 | 5569 | 5369 |
| crosspath_again | 5176 | 4827 | 5224 | 5213 |
| battle_enter | 1053 | 885 | 916 | 867 |
| dungeon_enter | 1400 | 1401 | 1406 | 1397 |
| dungeon_leave | 4739 | 4853 | 5101 | 5194 |

### Frame times (avg fps / 1 % low fps / worst frame ms / frames over 33 ms; draw calls; memory MB)

| Place | stock 1st | stock 2nd | custom 1st | custom 2nd |
|---|---|---|---|---|
| title | 249.6 / 189.7 / 30 / 0; 105 dc; 626 RAM, 126 VRAM | 254.9 / 212.8 / 28 / 0; 105 dc; 612 RAM, 126 VRAM | 261.1 / 216.8 / 28 / 0; 105 dc; 594 RAM, 126 VRAM | 260.3 / 196.3 / 30 / 0; 105 dc; 592 RAM, 126 VRAM |
| forest | 62.6 / 58.6 / 23 / 0; 548 dc; 1063 RAM, 454 VRAM | 58.8 / 47.1 / 23 / 0; 548 dc; 980 RAM, 454 VRAM | 56.4 / 54.0 / 22 / 0; 548 dc; 998 RAM, 461 VRAM | 56.2 / 54.3 / 22 / 0; 548 dc; 961 RAM, 461 VRAM |
| crosspath | 69.4 / 65.1 / 20 / 0; 903 dc; 1815 RAM, 1067 VRAM | 68.1 / 64.4 / 24 / 0; 903 dc; 1676 RAM, 1067 VRAM | 70.3 / 67.0 / 19 / 0; 903 dc; 1714 RAM, 1067 VRAM | 68.9 / 64.8 / 19 / 0; 903 dc; 1630 RAM, 1063 VRAM |
| crosspath_walk | 64.8 / 44.6 / 104 / 3; 1090 dc; 1846 RAM, 1071 VRAM | 64.0 / 51.9 / 73 / 2; 1091 dc; 1665 RAM, 1071 VRAM | 67.0 / 58.2 / 38 / 1; 1091 dc; 1725 RAM, 1070 VRAM | 65.8 / 51.3 / 24 / 0; 1091 dc; 1641 RAM, 1067 VRAM |
| shuffle_house | 68.0 / 59.1 / 20 / 0; 1086 dc; 1841 RAM, 1071 VRAM | 66.3 / 53.2 / 21 / 0; 1086 dc; 1645 RAM, 1071 VRAM | 68.7 / 65.2 / 19 / 0; 1086 dc; 1725 RAM, 1070 VRAM | 67.4 / 64.4 / 19 / 0; 1086 dc; 1641 RAM, 1067 VRAM |
| shuffle_house_walk | 67.8 / 56.2 / 21 / 0; 1123 dc; 1841 RAM, 1072 VRAM | 66.2 / 56.2 / 24 / 0; 1124 dc; 1624 RAM, 1072 VRAM | 68.7 / 57.0 / 20 / 0; 1110 dc; 1725 RAM, 1071 VRAM | 67.0 / 55.6 / 20 / 0; 1114 dc; 1641 RAM, 1068 VRAM |
| buffet | 58.3 / 55.8 / 51 / 1; 766 dc; 1963 RAM, 805 VRAM | 53.9 / 51.5 / 44 / 1; 765 dc; 1511 RAM, 799 VRAM | 53.9 / 51.7 / 23 / 0; 765 dc; 1800 RAM, 798 VRAM | 54.4 / 51.2 / 23 / 0; 765 dc; 1744 RAM, 794 VRAM |
| buffet_walk | 56.4 / 50.5 / 63 / 2; 718 dc; 1964 RAM, 807 VRAM | 54.6 / 46.4 / 55 / 3; 719 dc; 1505 RAM, 794 VRAM | 54.8 / 47.8 / 65 / 1; 716 dc; 1801 RAM, 793 VRAM | 55.2 / 47.3 / 34 / 1; 716 dc; 1744 RAM, 790 VRAM |
| gainlands | 59.9 / 47.7 / 30 / 0; 840 dc; 1986 RAM, 922 VRAM | 58.6 / 48.4 / 44 / 1; 840 dc; 1470 RAM, 907 VRAM | 60.2 / 57.7 / 27 / 0; 840 dc; 1810 RAM, 908 VRAM | 59.8 / 51.2 / 21 / 0; 840 dc; 1758 RAM, 904 VRAM |
| dna | 60.0 / 57.8 / 22 / 0; 889 dc; 2004 RAM, 869 VRAM | 59.8 / 52.2 / 28 / 0; 889 dc; 1489 RAM, 855 VRAM | 60.0 / 57.8 / 23 / 0; 889 dc; 1839 RAM, 855 VRAM | 59.8 / 56.6 / 20 / 0; 889 dc; 1779 RAM, 851 VRAM |
| dump | 55.4 / 49.2 / 25 / 0; 1028 dc; 2019 RAM, 940 VRAM | 54.2 / 50.7 / 28 / 0; 1028 dc; 1232 RAM, 927 VRAM | 55.8 / 53.1 / 23 / 0; 1028 dc; 1888 RAM, 933 VRAM | 55.0 / 51.0 / 23 / 0; 1028 dc; 1832 RAM, 923 VRAM |
| capital | 54.5 / 48.9 / 25 / 0; 695 dc; 2100 RAM, 1050 VRAM | 54.6 / 49.9 / 27 / 0; 695 dc; 1188 RAM, 1037 VRAM | 54.8 / 52.5 / 24 / 0; 695 dc; 1935 RAM, 1045 VRAM | 54.9 / 52.3 / 22 / 0; 695 dc; 1846 RAM, 1033 VRAM |
| capital_walk | 54.5 / 47.3 / 58 / 2; 703 dc; 2100 RAM, 1051 VRAM | 54.4 / 45.0 / 32 / 0; 699 dc; 1186 RAM, 1037 VRAM | 54.5 / 48.2 / 54 / 1; 701 dc; 1935 RAM, 1045 VRAM | 54.7 / 44.5 / 31 / 0; 704 dc; 1846 RAM, 1033 VRAM |
| crosspath_again | 55.2 / 52.8 / 30 / 0; 906 dc; 2163 RAM, 1128 VRAM | 54.0 / 51.1 / 25 / 0; 906 dc; 1185 RAM, 1128 VRAM | 54.9 / 52.6 / 24 / 0; 906 dc; 1985 RAM, 1136 VRAM | 53.8 / 51.6 / 28 / 0; 906 dc; 1931 RAM, 1124 VRAM |
| battle | 248.5 / 204.5 / 12 / 0; 191 dc; 2163 RAM, 843 VRAM | 238.9 / 196.5 / 12 / 0; 191 dc; 1177 RAM, 837 VRAM | 243.9 / 209.2 / 9 / 0; 198 dc; 1976 RAM, 845 VRAM | 244.3 / 203.7 / 8 / 0; 211 dc; 1922 RAM, 840 VRAM |
| battle_mid | 191.4 / 122.7 / 35 / 1; 484 dc; 2163 RAM, 884 VRAM | 200.3 / 161.4 / 13 / 0; 508 dc; 1179 RAM, 876 VRAM | 202.8 / 169.8 / 8 / 0; 513 dc; 1977 RAM, 890 VRAM | 186.9 / 153.4 / 27 / 0; 591 dc; 1922 RAM, 886 VRAM |
| dungeon_map | 313.0 / 247.8 / 8 / 0; 111 dc; 2256 RAM, 550 VRAM | 312.7 / 249.3 / 10 / 0; 111 dc; 1190 RAM, 536 VRAM | 315.5 / 255.8 / 11 / 0; 111 dc; 1996 RAM, 546 VRAM | 317.2 / 248.9 / 14 / 0; 111 dc; 1962 RAM, 545 VRAM |

The opening forest read lower on the custom executable in both sittings (56 against 59 to 63 fps), so it was measured again by
itself, three sittings each, standing / walking / standing (`docs/perf/flows/dec06_forest.txt`):

| Sitting | Stock | Custom (size) | Custom (speed) |
|---|---|---|---|
| 1 | 56.4 / 56.3 / 56.3 | 56.8 / 56.8 / 56.8 | 56.4 / 56.6 / 56.6 |
| 2 | 56.5 / 56.6 / 56.6 | 56.2 / 59.9 / 59.9 | 56.7 / 56.7 / 56.6 |
| 3 | 59.2 / 59.0 / 59.0 | 56.0 / 56.0 / 56.0 | 58.9 / 59.8 / 58.8 |

The forest settles at about 56 or about 59 fps from one launch to the next on every executable (the graphics chip's doing, not
the engine's code). **Performance is the same**: every place is within this laptop's run-to-run spread, and the size-optimised
build is no slower than the speed-optimised one, so the bigger fallback is not needed. Video memory is the same; the "RAM"
column is Windows' working-set figure, which moves with how much memory was free at the time (the stock executable's second
sitting is the lowest of the four), so it says nothing either way.

### What differs (the reason it is not in today's build)

The brief's rule was: ship it only if everything passes exactly as with the stock template; if anything differs, stop and report.
Everything passes the same, and two things differ:

1. **Four extra lines in the log when the game is closed from inside an area.** Quitting with "Quit Game" in Crosspath (tried
   twice on each): both executables end the process abnormally (exit code 139 or 127 instead of 0: the engine trips over its own
   shutdown while the 3D scene is still loaded; nothing is lost, the game has saved by then). The stock one dies silently; the
   custom one first prints `5 RIDs of type "CanvasItem" were leaked`, two `Pages in use exist at exit` and `3 shaders ... were
   never freed`, then ends the same way. A player sees no difference. A tester's bug report would carry those four lines in the
   log of the run before. (The unclean exit itself is in the stock game as you ship it today: see "What is left" in the report.)
2. **It names itself differently:** `4.7.2.stable.custom_build` instead of `4.7.2.stable.official`, in the first line of the log
   and in a bug report's `system.txt`.

And one thing no check here can show: it was tested on this one PC (AMD graphics). The stock executable is the one thousands of
Godot games run on every kind of graphics chip; this one is built with a different compiler from the same source.

**To use it:** `sha256sum builds/templates/wayward_windows_release_x86_64.exe | cut -c1-64 > tools/custom_template.sha256`, then
export as usual. `tools/export_windows.sh` uses the custom template only when that file's hash matches; delete the hash file to go
back. The build is in `builds/templates/` already.

## 2. The music (prepared only)

Music is 313 MB of the 928 MB pack (126 tracks, 4.0 hours, Vorbis q6, 176 kbps on average). The game's files were not touched.

**Samples:** `G:\My Drive\Card Game Art\Music Review\Size test Dec 6\` - three tracks, the same 30 seconds of each at three
settings, named by what they are, with a `READ_ME.txt`:

| Track | `_1_current` (cut from the game file) | `_2_160kbps` (Vorbis q5) | `_3_128kbps` (Vorbis q4) |
|---|---:|---:|---:|
| `MUS-GOUR-EXP`, the Endless Buffet's zone theme (orchestral) | 194 kbps, 712 KB | 165 kbps, 603 KB | 139 kbps, 508 KB |
| `MUS-BEEF-BATTLE`, the Gainlands' battle (techno hard rock) | 186 kbps, 681 KB | 157 kbps, 574 KB | 126 kbps, 460 KB |
| `MUS-SHUFFLE-EXP`, the Shuffle House (techno) | 211 kbps, 773 KB | 140 kbps, 513 KB | 114 kbps, 416 KB |

**What the whole game would save** (every track encoded at both settings into a scratch folder and added up:
`docs/audio/music_size_test_dec06.md`):

| Setting | Music, total | Saved |
|---|---:|---:|
| Today (q6) | 312.6 MB | - |
| About 160 kbps (q5) | 219.8 MB in this test | 92.8 MB in this test; **expect 70 to 95 MB** |
| About 128 kbps (q4) | 185.5 MB in this test | 127.1 MB in this test; **expect 105 to 125 MB** |

The test encodes the game's own files (there are no lossless masters on this PC), and a second encoding squeezes a little harder
than a fresh render from the scores would; hence the ranges. The zip shrinks by the same amount as the pack (music does not zip).
The samples were made the same way, so a fresh render would sound the same or very slightly better than what you hear.

## 3. Anything else

- **Files stored more than once** (`python tools/pck_dupes.py builds/_export/TheWaywardPath.pck`, `docs/perf/dec06_pck_dupes.md`;
  the pack's own checksums): three groups in 15,520 files, **4.55 MB** (the third is 10 KB of build-cache data). The medieval hexagon kit's texture is in the pack four times
  (1 MB each: its buildings, nature, props and tiles folders each import their own copy) and the hero's two rogue models carry
  the same 1.4 MB texture each. Removing the copies means re-pointing those models at one shared file and re-importing them.
  Identical on screen, but it touches the hero and the town's kit two weeks before the beta for half a percent: measured, not done.
- **Two stray dev files were in the shipped pack** (6 KB): a scratch folder of old probe scripts (`_probe/`) and the test
  runner's config (`.gutconfig.json`). Both are excluded from the export now (`tools/update_export_excludes.js`).
- **The zip's compression:** at the strongest standard setting the zip is 833,178,451 bytes against 833,700,964 (0.5 MB less) for
  a slower export. Not changed. A `.7z` would be smaller still, but Windows 10 cannot open one without extra software.
- **The export's own settings:** scripts are already stored as compiled, compressed tokens; textures are already right-sized
  (Dec 5 night); the baked Direct3D 12 shader caches (16 MB) and the baked zone build cache (28 MB) are what make the first visit
  to each area fast. Nothing to take.
- **Unused engine data:** that is the custom executable above; the pack holds none.

## Tools made today

`tools/build_custom_template.sh` (the build), `tools/run_on_template.sh` (any test scene on a release executable),
`tools/template_smoke_launcher.*` (the exported smoke as a scene), `tools/music/size_test_dec06.py` (samples and totals),
`tools/pck_dupes.py` (repeated files in a pack), `docs/perf/flows/dec06_forest.txt`. Raw logs: `docs/perf/runs/dec06_*`.
