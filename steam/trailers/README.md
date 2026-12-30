# Trailers for the store page

The four `.mp4` files in this folder are the upload masters. They are not in git (42 to 94 MB each); `bash steam/tools/make_trailer_masters.sh` makes them again from `builds/trailers/v2b/` without re-encoding.

**Dec 30: the masters are cut v2b.** The Dec 28 review found two faults in v2: a white, stippled Capital shot at 17.6 s (it was filmed from inside a wall) and the game's "Not enough energy" hint at 22.4 s, which reads as an error message. Both shots were filmed again (the Gate Plaza with its fountain; the same Feastforge play without the hint), the caption "Not enough energy..." is gone, and no clip is shorter than 1.6 s now (the fastest were 1.2 s). The music, the length and the end cards are the same. v2 is kept in `builds/trailers/v2/`.

| File | Length | End card | Use |
|---|---|---|---|
| `wayward_path_gameplay_trailer_75s_wishlist.mp4` | 75 s | "Wishlist now on Steam" | **first trailer** while the page is Coming Soon |
| `wayward_path_teaser_30s_wishlist.mp4` | 30 s | "Wishlist now on Steam" | **second trailer** while the page is Coming Soon |
| `wayward_path_gameplay_trailer_75s.mp4` | 75 s | "Coming to Steam" | for other places (YouTube, itch) before release |
| `wayward_path_teaser_30s.mp4` | 30 s | "Coming to Steam" | the same |

The wishlist versions are new today: the same two cuts as Dec 18 with only the last line of the end card changed (edit files `trailer/edits/v2b_story_75s_wishlist.json` and `v2b_teaser_30s_wishlist.json`).

On release day "Wishlist now" becomes wrong. Either swap in a version whose card says "Available now on Steam" (one line in the edit file and a 15-minute render: ask me), or leave the "Coming to Steam" files out and keep the wishlist ones until then.

## What to type in Steamworks

| File | Title | Category |
|---|---|---|
| 75 s | The Wayward Path: Gameplay Trailer | Gameplay |
| 30 s | The Wayward Path: Teaser | Teaser (or General, if the list has no Teaser) |

- Order: 75 s first, 30 s second. On the page the first two trailers show before the screenshots.
- Thumbnail: Steam picks a frame; you can upload your own. `assets/main_capsule_A_wanderer.png` fits.
- Tick "show on the store page" for both; nothing in them needs an age gate.

## The files, measured

All four: H.264 High, 1920x1080, 60 frames a second (constant), about 10 to 11 Mbps; sound AAC stereo, 48 kHz, 320 kbps; index at the front of the file. Steam asks for 1920x1080 at 30 or 60 fps, H.264 at 5,000 kbps or more and AAC 48 kHz stereo, so these fit. The exact numbers per file are in `preview/checks.md`.

One thing to look at: the picture is stored in "full range" colour (ffprobe calls it `yuvj420p`), the way the trailer generator writes it. Steam re-encodes every upload. After upload, watch the dark scenes once on the store page; if blacks look grey or crushed, tell me and I will render a limited-range copy.

## Before you upload

**Listen to both.** Nobody has heard the music or the mix: I cannot hear, and every judgement of the sound so far was by measurement. The scorecard and the full notes are in `docs/trailer/scorecard_v2.md`.

Each trailer is real gameplay with the HUD on, 1280 pixels or wider, with no "roguelite" wording and no claim of a Steam feature that is not built. The 330+ card claim is counted by a test.
