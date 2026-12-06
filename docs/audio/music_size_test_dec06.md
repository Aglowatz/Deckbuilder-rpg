# Music size test - Dec 6 (Part C.2)

Nothing in the game was changed. Every one of the game's 126 music tracks (4.0 hours) was encoded at the two lower
settings into a scratch folder and the sizes added up (`python tools/music/size_test_dec06.py estimate`).

| Setting | Music, total | Average bitrate | Saved against today |
|---|---:|---:|---:|
| Today (Vorbis q6) | 298.1 MB | 176 kbps | - |
| Vorbis q5 (about 160 kbps) | 209.6 MB | 124 kbps | **88.5 MB** |
| Vorbis q4 (about 128 kbps) | 176.9 MB | 104 kbps | **121.2 MB** |

The music is stored as it is in the pack and the zip (Ogg Vorbis does not compress further), so the zip shrinks by the same amount.

These totals come from re-encoding the game files, which are already compressed once. Music rendered fresh from the
scores at the same setting can come out somewhat larger (the Nov 3 set, re-encoded at q5 by the old pipeline, was 23 %
smaller than its q6 render, where this test shows 30 %). **Expect about 65 to 90 MB saved at q5 and about 100 to
120 MB at q4**; the exact figure is known once the tracks are re-rendered
(`WP_VORBIS_Q=5 bash tools/music/rerender_all.sh render`).

The samples to listen to: `G:\My Drive\Card Game Art\Music Review\Size test Dec 6` (three tracks, 30 seconds each, at the three settings, with a READ_ME).

## The ten largest tracks

| Track | Length | Today | q5 | q4 |
|---|---:|---:|---:|---:|
| MUS-CREDITS | 5:01 | 6.0 MB | 4.2 MB | 3.7 MB |
| MUS-SIPHON-BOSS | 2:38 | 3.6 MB | 2.7 MB | 2.2 MB |
| MUS-REF-BOSS | 2:46 | 3.6 MB | 2.4 MB | 2.0 MB |
| MUS-REF-DUN-BATTLE | 2:30 | 3.6 MB | 2.5 MB | 2.1 MB |
| MUS-NECRO-BOSS | 2:47 | 3.5 MB | 2.3 MB | 2.0 MB |
| MUS-LAB-EXP | 2:33 | 3.5 MB | 2.5 MB | 2.1 MB |
| MUS-BEEF-BOSS | 2:49 | 3.5 MB | 2.6 MB | 2.1 MB |
| MUS-GOUR-FREED | 2:34 | 3.4 MB | 2.2 MB | 2.0 MB |
| MUS-NECRO-DUN-BATTLE | 2:37 | 3.3 MB | 2.2 MB | 1.9 MB |
| MUS-LAB-BATTLE | 2:24 | 3.2 MB | 2.4 MB | 1.9 MB |
