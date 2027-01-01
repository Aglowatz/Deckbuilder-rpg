# Checks of the Steam kit

Written by `python steam/tools/check_kit.py`. Every file is measured, not assumed. Rules: `steamworks_facts_dec23.md`.

**Result: PASS** (67 checks, 0 failed)


## Graphics

| Check | Result | Measured |
|---|---|---|
| header_capsule_D_cards_right.png | PASS | 920x430 PNG, 722 KB |
| header_capsule_E_cards_below.png | PASS | 920x430 PNG, 745 KB |
| small_capsule_D_cards.png | PASS | 462x174 PNG, 160 KB |
| small_capsule_E_one_card.png | PASS | 462x174 PNG, 157 KB |
| main_capsule_D_cards.png | PASS | 1232x706 PNG, 1482 KB |
| main_capsule_E_cards_right.png | PASS | 1232x706 PNG, 1345 KB |
| vertical_capsule_D_cards.png | PASS | 748x896 PNG, 1097 KB |
| library_capsule.png | PASS | 600x900 PNG, 921 KB |
| library_header.png | PASS | 920x430 PNG, 788 KB |
| library_hero.png | PASS | 3840x1240 PNG, 5482 KB |
| library_logo.png | PASS | 1280x641 PNG, 905 KB |
| app_icon_184.jpg | PASS | 184x184 JPEG, 31 KB |
| shortcut_icon_512.png | PASS | 512x512 PNG, 384 KB |
| event_cover_800x450.png | PASS | 800x450 PNG, 712 KB |
| event_header_1920x622.png | PASS | 1920x622 PNG, 1959 KB |
| page_background_1438x810.png | PASS | 1438x810 PNG, 808 KB |
| library_logo.png has a transparent background | PASS | RGBA |
| no file of an unknown size in assets/ | PASS | none |

## Screenshots

| Check | Result | Measured |
|---|---|---|
| eight numbered screenshots | PASS | 8 found |
| 01_battle_gourmand_turn6.jpg | PASS | 1920x1080 JPEG, 1063 KB |
| 02_walk_endless_buffet.jpg | PASS | 1920x1080 JPEG, 943 KB |
| 03_battle_big_unit_attacks.jpg | PASS | 1920x1080 JPEG, 1084 KB |
| 04_talk_bertram.jpg | PASS | 1920x1080 JPEG, 854 KB |
| 05_boss_clench_rules.jpg | PASS | 1920x1080 JPEG, 1015 KB |
| 06_draft_table.jpg | PASS | 1920x1080 JPEG, 707 KB |
| 07_battle_mass_layoffs.jpg | PASS | 1920x1080 JPEG, 869 KB |
| 08_deck_station_yeet.jpg | PASS | 1920x1080 JPEG, 659 KB |
| alternates/alt_09_battle_two_paths.jpg | PASS | 1920x1080 |
| alternates/alt_10_battle_refusemancer_turn6.jpg | PASS | 1920x1080 |
| alternates/alt_11_battle_necrocrat_turn6.jpg | PASS | 1920x1080 |
| alternates/alt_12_battle_beefcake_turn5.jpg | PASS | 1920x1080 |
| alternates/alt_13_reward_pick.jpg | PASS | 1920x1080 |
| alternates/alt_14_walk_crosspath.jpg | PASS | 1920x1080 |
| alternates/alt_15_walk_gainlands.jpg | PASS | 1920x1080 |
| alternates/alt_16_walk_verdant_dump.jpg | PASS | 1920x1080 |

## Description clips

| Check | Result | Measured |
|---|---|---|
| three to five clips, each as .webm and .mp4 | PASS | 10 files |
| 01_steal_and_throw.mp4 | PASS | h264 1170x658, 11.5 s, 1.16 MB, silent |
| 01_steal_and_throw.webm | PASS | vp9 1170x658, 11.5 s, 1.18 MB, silent |
| 02_walk_the_buffet.mp4 | PASS | h264 1170x658, 7.0 s, 2.69 MB, silent |
| 02_walk_the_buffet.webm | PASS | vp9 1170x658, 7.0 s, 3.35 MB, silent |
| 03_mass_layoffs.mp4 | PASS | h264 1170x658, 8.0 s, 0.47 MB, silent |
| 03_mass_layoffs.webm | PASS | vp9 1170x658, 8.0 s, 0.61 MB, silent |
| 04_open_a_pack.mp4 | PASS | h264 1170x658, 10.0 s, 1.00 MB, silent |
| 04_open_a_pack.webm | PASS | vp9 1170x658, 10.0 s, 1.01 MB, silent |
| 05_draft_table.mp4 | PASS | h264 1170x658, 9.0 s, 0.57 MB, silent |
| 05_draft_table.webm | PASS | vp9 1170x658, 9.0 s, 0.64 MB, silent |

## Trailers

| Check | Result | Measured |
|---|---|---|
| four upload masters (two films, each with and without the wishlist card) | PASS | wayward_path_gameplay_trailer_75s.mp4, wayward_path_gameplay_trailer_75s_wishlist.mp4, wayward_path_teaser_30s.mp4, wayward_path_teaser_30s_wishlist.mp4 |
| wayward_path_gameplay_trailer_75s.mp4 | PASS | h264 High yuvj420p, 1920x1080, 60.00 fps (avg 60.00), 12.0 Mbps, 75.2 s, 107 MB; audio aac 48000 Hz 2ch 320 kbps; fast start yes |
| wayward_path_gameplay_trailer_75s.mp4: colour range | note | full-range 4:2:0 (yuvj420p), as the trailer generator renders it. Steam re-encodes every upload; look at the dark scenes once on the store page. |
| wayward_path_gameplay_trailer_75s_wishlist.mp4 | PASS | h264 High yuvj420p, 1920x1080, 60.00 fps (avg 60.00), 12.0 Mbps, 75.2 s, 107 MB; audio aac 48000 Hz 2ch 320 kbps; fast start yes |
| wayward_path_gameplay_trailer_75s_wishlist.mp4: colour range | note | full-range 4:2:0 (yuvj420p), as the trailer generator renders it. Steam re-encodes every upload; look at the dark scenes once on the store page. |
| wayward_path_teaser_30s.mp4 | PASS | h264 High yuvj420p, 1920x1080, 60.00 fps (avg 60.00), 12.7 Mbps, 30.4 s, 46 MB; audio aac 48000 Hz 2ch 316 kbps; fast start yes |
| wayward_path_teaser_30s.mp4: colour range | note | full-range 4:2:0 (yuvj420p), as the trailer generator renders it. Steam re-encodes every upload; look at the dark scenes once on the store page. |
| wayward_path_teaser_30s_wishlist.mp4 | PASS | h264 High yuvj420p, 1920x1080, 60.00 fps (avg 60.00), 12.7 Mbps, 30.4 s, 46 MB; audio aac 48000 Hz 2ch 316 kbps; fast start yes |
| wayward_path_teaser_30s_wishlist.mp4: colour range | note | full-range 4:2:0 (yuvj420p), as the trailer generator renders it. Steam re-encodes every upload; look at the dark scenes once on the store page. |

## Text

| Check | Result | Measured |
|---|---|---|
| short description | PASS | 271 characters (limit 300) |
| short description, alternative 1 | PASS | 225 characters (limit 300) |
| short description, alternative 2 | PASS | 224 characters (limit 300) |
| the character count stated in store_text.md is right | PASS | stated 271, counted 271 |
| About This Game: every BBCode tag is one Steam knows and is closed | PASS | 3779 characters |
| About This Game: no web links | PASS |  |
| About This Game: every clip it names is in description_media/ | PASS | 5 clips; missing: none |
| nothing to paste says roguelite or roguelike | PASS | none |
| nothing to paste claims a Steam feature that is not built | PASS | none |
| tags | PASS | 20 tags, first five: Card Battler, Deckbuilding, RPG, Singleplayer, Story Rich |
| AI disclosure (content survey) | note | 1310 characters, 221 words. No limit is published for this box; if the form cuts it, the first paragraph stands alone. |
| every kit file a document names exists | PASS |  |

## Upload scripts

| Check | Result | Measured |
|---|---|---|
| placeholders, no real ids | PASS | <APPID>, <DEPOTID> |
| the build is never set live by the script | PASS | no SetLive branch |
| .bat files and the readme are left out of the depot | PASS | FileExclusion lines |
| no password or Steam Guard code is taken, kept or passed | PASS | steamcmd asks for them itself |
| it asks before uploading | PASS | type YES |
