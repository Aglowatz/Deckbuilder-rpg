# Trailers for the store page

The three `.mp4` files in this folder are the upload masters. They are not in git; `bash steam/tools/make_trailer_masters.sh` makes them again from `builds/trailers/v6/` without re-encoding.

**Jan 2: the masters are Trailer V6, "longer shots"** (brief: `docs/trailer/v6_brief.md`; how it is made: `trailer/V6.md`; report: `docs/overnight_report.md`, "Trailer V6"). The V5 masters are gone.

| File | Length | Use |
|---|---|---|
| `wayward_path_trailer_60s.mp4` | 65.0 s | **the Steam trailer** (score A, small orchestra) |
| `wayward_path_trailer_60s_altmusic.mp4` | 65.0 s | the same picture with score B (chamber arrangement): upload **one** of the two, whichever sounds better |
| `wayward_path_trailer_30s.mp4` | 30.0 s | the teaser, 16:9: second trailer, or for posts |

The square (1:1) and vertical (9:16) teasers are in `builds/trailers/v6/` (`v6_teaser_30s_square.mp4`, `v6_teaser_30s_vertical.mp4`). They are for social posts, not for Steam.

Every end card reads "Wishlist now on Steam" with "Coming soon to Steam" under it, as the V6 brief words it. If the store page is not taking wishlists when a film is used, change `END_CARD` in `trailer/scripts/v6/build_v6.py` and render again.

## What to type in Steamworks

| File | Title | Category |
|---|---|---|
| 60 s | The Wayward Path: Gameplay Trailer | Gameplay |
| 30 s | The Wayward Path: Teaser | Teaser (or General, if the list has no Teaser) |

- Order: 60 s first, 30 s second.
- Thumbnail: Steam picks a frame; you can upload your own. `assets/main_capsule_D_cards.png` fits.

## The files, measured

All three: H.264, 1920x1080, 60 frames a second (constant); sound AAC stereo, 48 kHz; -14 LUFS, true peak -2.1 dBFS; index at the front of the file. The numbers per file are in the report and in `builds/trailers/v6/checks.md`.

## Before you upload

**Listen to both masters.** Nobody has heard the music or the mix: every judgement of the sound was by measurement. Nothing has been uploaded anywhere.
