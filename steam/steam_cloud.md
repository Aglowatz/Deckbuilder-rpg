# Steam Cloud settings (Auto-Cloud, no code needed)

Field: Steamworks > your app > Edit Steamworks Settings > Application > Steam Cloud.

Auto-Cloud copies files by folder and name pattern. The game needs no change for it. **Do not tick "Steam Cloud" on the store page until you have set this up and run the test at the end.**

## Where the game writes

The exported game writes everything under one folder:

```
%APPDATA%\Deckbuilder-RPG\          (C:\Users\<you>\AppData\Roaming\Deckbuilder-RPG\)
```

That comes from `project.godot` (`config/use_custom_user_dir=true`, `config/custom_user_dir_name="Deckbuilder-RPG"`). It was checked against a first launch of the exported build on an empty user-data folder: see `build_for_steam.md`, "Clean first launch".

| In that folder | What it is | Sync? |
|---|---|---|
| `saves\autosave.json`, `saves\slot_1.json` to `slot_5.json` | campaign 1: the autosave and five manual slots | **yes** |
| `saves\campaign_2\...`, `saves\campaign_3\...` | campaigns 2 and 3, the same file names | **yes** |
| `saves\*.png` (and in the campaign folders) | the small picture shown on each save slot | **yes** |
| `feats_account.json` | Feats earned across all campaigns | **yes** |
| `daily_account.json` | the Draft of the Day record | **yes** |
| `meta.cfg` | what the title screen remembers (the sunrise picture after the ending) | **yes** |
| `settings.cfg` | sound, graphics, window, text size, key choices | **your call; I recommend no** (below) |
| `saves\*.json.bak`, `.bak2`, `.bak3` | the three rolling backups of each save | no |
| `saves\*.tmp` | a save being written | no |
| `logs\` | the game's log files | no |
| `shader_cache\`, `vulkan\`, `build_cache\` | graphics and world caches (over 200 MB) | no |
| `boot_state.cfg` | how far the last start got (the crash-safe start) | no |
| `bug_reports\` | only used if Documents cannot be written; reports normally go to `Documents\The Wayward Path\Bug Reports\` | no |

Auto-Cloud has no "exclude" setting. Files are left out by not matching a pattern, which is why the rules below name file types and exact files instead of the whole folder.

## The rules to enter

Quota first:

| Field | Value |
|---|---|
| Byte quota per user | `104857600` (100 MB) |
| Number of files allowed per user | `1000` |

A full set of saves today is 28 files and 1.7 MB. Three full campaigns with every slot used come to about 40 files and 8 MB. The quota is roomy on purpose.

Then add these Auto-Cloud paths ("Add new path" for each):

| # | Root | Subdirectory | Pattern | OS | Recursive |
|---|---|---|---|---|---|
| 1 | `WinAppDataRoaming` | `Deckbuilder-RPG/saves` | `*.json` | Windows | **yes** |
| 2 | `WinAppDataRoaming` | `Deckbuilder-RPG/saves` | `*.png` | Windows | **yes** |
| 3 | `WinAppDataRoaming` | `Deckbuilder-RPG` | `feats_account.json` | Windows | no |
| 4 | `WinAppDataRoaming` | `Deckbuilder-RPG` | `daily_account.json` | Windows | no |
| 5 | `WinAppDataRoaming` | `Deckbuilder-RPG` | `meta.cfg` | Windows | no |

Optional, only if you decide to sync settings:

| # | Root | Subdirectory | Pattern | OS | Recursive |
|---|---|---|---|---|---|
| 6 | `WinAppDataRoaming` | `Deckbuilder-RPG` | `settings.cfg` | Windows | no |

Why these are safe:
- Rules 1 and 2 are recursive so they reach `campaign_2` and `campaign_3`. `*.json` does not match `autosave.json.bak` or `autosave.json.tmp`, so backups and half-written files stay local.
- Rules 3 to 5 name one file each and are not recursive, so nothing else in the top folder (logs, caches, test folders) can match.

**Settings: why I recommend leaving them out.** `settings.cfg` holds the window mode, the quality preset, the render scale and the UI scale. Synced, a desktop PC's settings would land on a laptop or a Steam Deck and the other way round. The game picks sensible settings by itself on a first start. The cost of not syncing: a player sets their volume and text size once per PC.

**Steam Deck / Linux.** There is no Linux build. Through Proton, the Windows build writes to the same `AppData\Roaming\Deckbuilder-RPG` inside the Proton prefix, and the `WinAppDataRoaming` root follows it there, so these rules cover the Deck too. Not tested on a Deck.

## The folder's name

The folder is called `Deckbuilder-RPG`, the project's working name, not "The Wayward Path". Players will rarely see it. Changing it now would need code to move existing saves (yours and your testers') and a test. I did not change it. If you want it renamed before launch, say so; it must happen **before** Steam Cloud goes live, because the Cloud rules name the folder.

## How to test before release (from Steam's Cloud page)

1. In Steam Cloud settings, tick **"Enable cloud support for developers only"**, save, and publish the settings.
2. In a browser or Run box open `steam://open/console`.
3. In the console type `testappcloudpaths <APPID>` and then `set_spew_level 4 4`.
4. Start the game **from Steam**, make a save, quit. The console lists each file it uploads. Check that it lists `saves/autosave.json`, the slot you saved and the three account files, and nothing from `logs` or `shader_cache`.
5. On a second PC (or after renaming the local `Deckbuilder-RPG` folder), start the game from Steam and check that Continue shows your save.
6. Finish with `testappcloudpaths 0` and `set_spew_level 0 0`.
7. Untick "developers only" when you are happy, publish, and only then tick Steam Cloud on the store page.

## What was checked here, and what was not

- Checked: the folder and file names above against the code (`app/save_system.gd`, `app/save_slots.gd`, `app/campaign_slots.gd`, `app/settings.gd`, `app/title_meta.gd`, `core/feats/feat_account.gd`, `core/draft/daily_prize.gd`, `app/game_log.gd`) and against what the exported build wrote on a clean first launch.
- Checked: each pattern against that real file list with a script (`steam/tools/check_cloud_patterns.py`): which files match, which do not.
- Not checked: Steam itself. The rules cannot be tried without an App ID.
