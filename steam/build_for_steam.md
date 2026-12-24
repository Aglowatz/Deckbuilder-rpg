# The build to upload to Steam

## Which build: the normal one

| | Normal (stock engine) | Slim (custom engine) |
|---|---|---|
| Zip | `builds/TheWaywardPath-v1.0.0-windows.zip`, 836 MB | `...-windows-slim.zip`, 818 MB |
| Exe | 109.3 MB, the official Godot 4.7.2 release template | 62.9 MB, a size-trimmed engine built on this PC |
| On disk | 1,040 MB | 994 MB |
| State | the build every check and playthrough has run on | built and checked on Dec 6, **not approved by you** (an open decision since then) |

**Recommendation: upload the normal build.** The slim one saves 18 MB of an 836 MB download (2 %). In return it puts a self-built engine in front of every player, Valve's build review and every antivirus, with far less play time on it. If you approve the slim build later it can go up as an update: Steam only sends players the files that changed.

## What goes in the depot

Made by `bash steam/tools/prepare_steam_build.sh` (add `slim` for the other one) into `builds/steam_content/`:

| File | Size | Kept? |
|---|---|---|
| `TheWaywardPath.exe` | 109 MB | yes |
| `TheWaywardPath.pck` | 931 MB | yes |
| `THIRD_PARTY_LICENSES.txt` | 20 KB | yes: the licences ask to travel with the game |
| `README.txt` | | **left out**: it explains unzipping, SmartScreen and the `.bat` files, none of which apply on Steam |
| five `Start (...).bat` files | | **left out**: Steam launch options do their job (below) |

The depot script also excludes `*.bat`, `README*.txt`, `*.pdb` and `steam_appid.txt`, in case one is ever left in the folder.

Nothing else is needed: no installer, no redistributables (checked: the exe names no Visual C++ runtime DLL; DirectX 12 is part of Windows 10 and 11), no registry keys, no files outside the game's folder and `%APPDATA%\Deckbuilder-RPG`. Bug reports go to `Documents\The Wayward Path\Bug Reports` only when the player makes one.

## Launch options (Steamworks > Installation > General)

Executable for all four: `TheWaywardPath.exe`. OS: Windows. These replace the `.bat` files; Steam shows the list when the player presses Play.

| # | Description (what the player sees) | Arguments | Type |
|---|---|---|---|
| 1 | Play The Wayward Path | (none) | Launch (Default) |
| 2 | Play with Vulkan (if DirectX 12 gives trouble) | `--rendering-driver vulkan` | Launch |
| 3 | Safe Mode (lowest graphics) | `--rendering-driver d3d12 -- --safe-mode` | Launch |
| 4 | Compatibility Mode (older graphics cards) | `--rendering-method gl_compatibility --rendering-driver opengl3 -- --safe-mode` | Launch |

The arguments are copied from the `.bat` files of today's zip. The fifth `.bat` ("Verbose", `--verbose`) is a developer aid and is not offered; a player can still type it in the game's Properties > Launch Options. The game also falls back by itself: after a start that failed, the next start uses safer settings (the boot guard).

## First launch from a clean PC: checked today

The Steam content folder's exe was started with an empty user-data folder (APPDATA pointed at a new folder, so your own saves could not be touched; their hash was the same before and after: `2f8ef8c87b49`).

| Check | Result |
|---|---|
| Starts with no user data | yes: title screen 0.9 s after the engine was up, no error in either log |
| Title screen | "New Game, Settings, Credits, Report a Bug, Quit"; no Continue, as it should be with no save |
| Renderer | Direct3D 12, Forward+, no arguments |
| First-launch settings | Low-end preset chosen for the integrated GPU; 30 fps steady on the title |
| Memory | 685 MB |
| What it wrote | `settings.cfg`, `boot_state.cfg`, `logs/`, `shader_cache/` in `Deckbuilder-RPG`; nothing anywhere else |
| Clean exit | boot state says `stage="exit"` after the window was closed |
| Steam Cloud rules on that folder | 0 files would sync (right: nothing to save yet), 0 mistakes |

**Where saves go, and whether the Cloud rules catch them.** Saves are written to `%APPDATA%\Deckbuilder-RPG\saves\` (`user://saves` in the code; campaigns 2 and 3 in `campaign_2\` and `campaign_3\` below it). `python steam/tools/check_cloud_patterns.py "%APPDATA%\Deckbuilder-RPG"` was run, read-only, on your real folder, which holds saves made by this build's code: 17 files, 1.03 MB would sync (every save and its picture, the Feats, the Draft of the Day record, the title screen's memory); backups, settings, logs and caches stay local; no mistakes.

**Not checked here:** a new game played and saved inside the clean folder by the Steam content exe itself. A release exe cannot be driven by a script, and I do not click in windows. The exported smoke and the play checks did that on the same pack on Dec 22. It is the first thing your own five-minute playtest from Steam covers (checklist, 2.11).

## Found today: export once more before the first upload

The two v1.0.0 zips of Dec 22 (and so `builds/steam_content/`, which is unpacked from one) carry developer files that should not ship: the trailer generator's shot list, edit files, 13 fixture saves and four trailer music tracks, about 5 MB or more. They do nothing in the game (the trailer camera itself is not in the pack and refuses to run in a release build), but they do not belong in a store build.

Cause: the Dec 22 build commit dropped `trailer/*` from the Windows export's exclude list. A test caught it today in the full run (`tests/test_trailer_boot.gd`); the full run was not repeated on Dec 22. The line is restored and the test passes. **I did not export again**: that would make a second, different "v1.0.0", and whether to replace the Dec 22 zips (you may have shared them) is your call. The next export is clean by itself.

## Before each upload

1. Export as usual (`docs/release/how_to_build.md`) and run the exported smoke.
2. `bash steam/tools/prepare_steam_build.sh`
3. `steam\steampipe\upload_build.ps1 ... -Preview`, then without `-Preview` (`steampipe/README.md`).
