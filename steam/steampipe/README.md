# Uploading the build to Steam (SteamPipe)

You do this yourself. Nothing here has been run against Steam, and no script in this folder runs unless you start it.

## What is here

| File | What it is |
|---|---|
| `app_build_APPID.vdf` | the app build script, with `<APPID>` and `<DEPOTID>` still to fill in |
| `depot_build_DEPOTID.vdf` | the depot build script for the one Windows depot |
| `upload_build.ps1` | fills in both scripts with your numbers, checks the build folder and starts steamcmd |
| `_generated/` | made by `upload_build.ps1`: the filled-in scripts under their real names (`app_build_<your app id>.vdf`, `depot_build_<your depot id>.vdf`) |

Windows does not allow `<` and `>` in file names, so the templates are named `APPID` and `DEPOTID`. The filled-in copies carry the real numbers.

## Before the first upload

1. **Get the numbers.** In Steamworks, your app's page shows the **App ID**. Under SteamPipe > Depots you see the **Depot ID** (usually the App ID plus one, but read it there).
2. **Install steamcmd.** Download `steamcmd.zip` from Valve (the link is on https://partner.steamgames.com/doc/sdk/uploading), unzip it to `C:\steamcmd`, and run `steamcmd.exe` once so it updates itself.
3. **Consider a build account.** Valve recommends a second Steam account that can only upload builds for this app (Steamworks > Users & Permissions). Then your main account's password never goes near a script. Either works.
4. **Set the launch options** in Steamworks: see `../build_for_steam.md`.
5. **Make the content folder:**

   ```
   bash steam/tools/prepare_steam_build.sh
   ```

   It unpacks `builds/TheWaywardPath-v1.0.0-windows.zip` into `builds/steam_content/` and leaves out the playtest README and the `.bat` launchers. For the slim build add `slim`.

## Uploading

Open PowerShell in the repo and run a **preview** first. steamcmd checks everything and uploads nothing:

```
.\steam\steampipe\upload_build.ps1 -AppId <APPID> -DepotId <DEPOTID> -SteamUser <your account name> -Preview
```

Then the real upload:

```
.\steam\steampipe\upload_build.ps1 -AppId <APPID> -DepotId <DEPOTID> -SteamUser <your account name> -Desc "1.0.0 first upload"
```

What happens:
- The script shows the App ID, the Depot ID, the folder, the file count and size, and waits for you to type `YES`.
- steamcmd asks for your **password** and then your **Steam Guard code** in the same window. They go to steamcmd only. The script does not take them as parameters, does not read them and does not store them. (steamcmd keeps its own login token in its own folder, as it does for everyone.)
- About 1 GB goes up the first time. Later uploads send only what changed.

## After the upload

The build is **not live**. In Steamworks: SteamPipe > Builds, find the new build (your description is on it), and set it live on a branch:
- a private branch with a password first (create one under Builds, for example `test`), and install the game from Steam on your own PC to check it;
- then `default` when you are ready. A script cannot set `default` live; that is Steam's rule.

Then **Publish** the change (the Publish tab). Until the app is released, only your own accounts can see any of it.

## If something goes wrong

| What you see | What to do |
|---|---|
| "steamcmd.exe was not found" | pass `-SteamCmd C:\path\to\steamcmd.exe` |
| "The content folder ... does not exist" | run `prepare_steam_build.sh` |
| "These files should not ship on Steam" | run `prepare_steam_build.sh` again; something was copied in by hand |
| steamcmd: "Login Failure: Rate Limit Exceeded" | too many tries; wait half an hour |
| steamcmd: "Failed to commit build" or an access error | the account lacks "Edit App Metadata" and "Publish App Changes To Steam" for this app |
| anything else | the logs are in `builds\steam_output\` |

## By hand, without the script

```
C:\steamcmd\steamcmd.exe +login <your account name> +run_app_build "C:\Dev\Deckbuilder-rpg\steam\steampipe\_generated\app_build_<APPID>.vdf" +quit
```

with the two `.vdf` files filled in as their first lines describe.
