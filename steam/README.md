# The Steam kit for The Wayward Path

Everything for the Steam store page, the content survey and the first build upload, made on Dec 23 2026. **Nothing here has been sent to Steam or posted anywhere.** Start with `STEAM_CHECKLIST.md`.

| File or folder | What it is |
|---|---|
| `STEAM_CHECKLIST.md` | the steps in order, every Steamworks field with its file or text, a timeline, and what is still missing |
| `store_text.md` | short description, About This Game, features, tags, languages, system requirements |
| `assets/` | every store and library graphic at its exact size, with variants; `assets/README.md` says which to use |
| `screenshots/` | the eight store screenshots in order, four alternates |
| `trailers/` | the upload masters (not in git; `bash steam/tools/make_trailer_masters.sh` makes them) and the titles to type |
| `description_media/` | five short silent clips for the About text |
| `content_survey_draft.md` | recommended answers for the content survey, and the AI disclosure |
| `price_research.md` | comparable games and a price recommendation |
| `system_requirements.md` | what was measured for the requirements, and what was not |
| `steam_cloud.md` | the Steam Cloud settings to enter, and how to test them |
| `achievements_draft.md` | 31 achievements from the Feats, and the plan to build them (not built) |
| `build_for_steam.md` | which build to upload, what is left out, launch options, the first-launch check |
| `steampipe/` | the upload scripts with `<APPID>` and `<DEPOTID>` placeholders, and how to use them |
| `deck_readiness.md` | where the game stands for the Steam Deck |
| `privacy_policy_draft.md` | what the game collects (nothing), a draft policy, and the EULA note |
| `steamworks_facts_dec23.md` | Steam's rules as read on Dec 23, with what differs from the brief |
| `preview/store_preview.html` | a mock-up of the store page: open it in a browser |
| `preview/checks.md` | the measured check of every file |
| `tools/` | the scripts that made and checked all of this |

To check the kit again after a change: `python steam/tools/check_kit.py`.

The folder has a `.gdignore`, so Godot never imports anything in it and none of it goes into the game.
