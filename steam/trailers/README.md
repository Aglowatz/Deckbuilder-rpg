# Trailers for the store page

The four `.mp4` files in this folder are the upload masters. They are not in git; `bash steam/tools/make_trailer_masters.sh` makes them again from `builds/trailers/v5/` without re-encoding.

**Jan 1: the masters are Trailer V5, "Welcome to Pathordia"** (brief: `docs/trailer/v5_brief.md`; how it is made: `trailer/V5.md`; report: `docs/overnight_report.md`, "Trailer V5"). The v2b masters are gone.

| File | Length | End card | Use |
|---|---|---|---|
| `wayward_path_trailer_90s.mp4` | 89.6 s | "Coming soon to Steam" | **first trailer** until the page takes wishlists |
| `wayward_path_trailer_30s.mp4` | 30.4 s | "Coming soon to Steam" | **second trailer**; also the 16:9 social cut |
| `wayward_path_trailer_90s_wishlist.mp4` | 89.6 s | "Wishlist on Steam" | swap in when the page is live |
| `wayward_path_trailer_30s_wishlist.mp4` | 30.4 s | "Wishlist on Steam" | the same |

The square (1:1) and vertical (9:16) social cuts are in `builds/trailers/v5/` (`v5_social_square.mp4`, `v5_social_vertical.mp4`, and the `_wishlist` pair). They are for social posts, not for Steam.

## What to type in Steamworks

| File | Title | Category |
|---|---|---|
| 90 s | The Wayward Path: Gameplay Trailer | Gameplay |
| 30 s | The Wayward Path: Teaser | Teaser (or General, if the list has no Teaser) |

- Order: 90 s first, 30 s second.
- Thumbnail: Steam picks a frame; you can upload your own. `assets/main_capsule_D_cards.png` fits.

## The files, measured

All four: H.264, 1920x1080, 60 frames a second (constant); sound AAC stereo, 48 kHz; about -14 LUFS, true peak under -1.5 dBTP; index at the front of the file. The exact numbers per file are in the report.

## Before you upload

**Listen to both.** Nobody has heard the music or the mix: every judgement of the sound was by measurement. Nothing has been uploaded anywhere.

**One wording note.** The 90 s trailer says "Not a roguelike." because the V5 brief asks for it. The store text avoids the word on purpose (`steam/tools/check_kit.py` bans it there). The line is true; say if you'd rather the trailer not use the word either.
