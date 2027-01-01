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
