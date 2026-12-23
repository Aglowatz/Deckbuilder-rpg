# Steamworks rules, re-checked Dec 23 2026

The public Steamworks pages were read again on Dec 23 through a web reader that returns short quotes, not whole pages. "Not found" means no partner.steamgames.com page said it; check those in Steamworks itself.

## Where the pages differ from the brief

| Topic | The brief said | The pages say today |
|---|---|---|
| Wait after paying the fee | 30 days | **21 days** on the onboarding page read live. A search snippet of the same page still says 30, so it changed recently. Confirm on your dashboard; the checklist plans for 30 to be safe. |
| Client icon | not listed | A **Shortcut Icon**, 256x256 or 512x512, ICO or PNG. Made: `assets/shortcut_icon_512.png`. |
| Library Hero | 3840x1240, no text or logo | Same, plus: keep what matters inside a centred **860x380** safe area. |
| Event images | cover 800x450 | Also an optional **Event Header 1920x622**. Made. |
| Trailers | first one mainly gameplay | Also: only the **first two** trailers show before the screenshots; four categories (General/Cinematic, Teaser, Gameplay, Interview/Dev Diary). |
| Description clips | "under a few MB" | **12 seconds at most**, 1170 px wide recommended, each file under 5 MB. PNG, JPG, GIF, WEBP, MP4, WEBM. |
| Build review | 3-5 business days | No time is given. It now includes **a five-minute playtest through Steam within the past 7 days**. Press (not Valve) reported up to 12 business days in November. |
| Steam Deck categories | Input, Display, Seamlessness, System Support | Input, Performance (30 fps at 800p), Seamlessness, Proton Requirements, Display. |
| Short description | 300 characters | The page says only "a few hundred characters". 300 is the usual figure from other sources. Ours is under 300. |

## Sizes (all match the brief)

| Asset | Size |
|---|---|
| Header Capsule | 920x430 |
| Small Capsule | 462x174 (Steam makes 120x45 and 184x69 from it) |
| Main Capsule | 1232x706 |
| Vertical Capsule | 748x896 |
| Page Background | 1438x810, optional |
| Screenshots | 1920x1080 or larger, 16:9, at least 5; at least four marked suitable for all ages |
| Library Capsule | 600x900 |
| Library Header | 920x430 |
| Library Hero | 3840x1240, no text |
| Library Logo | 1280 wide and/or 720 tall, transparent PNG, the logotype only |
| App Icon | 184x184 JPG |
| Shortcut Icon | 256x256 or 512x512, ICO or PNG |
| Event Cover | 800x450 |
| Event Header | 1920x622, optional |

Source: https://partner.steamgames.com/doc/store/assets (and `/standard`, `/libraryassets`, `/community`, `/eventassets`, `/rules`).

## Capsule rules (in force since Sept 2022)

No review scores, no award names or logos, no discount text, no text asking the user to do something, nothing promoting another product, no other text. Each capsule must show a readable logo. The small capsule's logo "should nearly fill" it. Artwork must be PG-13.

## Trailers

MP4, MOV or WMV; H.264 and AAC preferred; up to 1920x1080; 30 or 60 fps; 5,000+ kbps; 44.1 or 48 kHz. A custom thumbnail must be a 1920x1080 frame from the video. No maximum file size is stated. Source: https://partner.steamgames.com/doc/store/trailer

## Store text

- No links to other websites in the description (website and social links go in Basic Info).
- No images that imitate Steam's own buttons.
- Tags: at least 5, up to 20; the top 5 should describe the game; some filters use the first 15. Set in the Tag Wizard.
- The pages list no BBCode tags: the editor is visual. The BBCode in `store_text.md` uses the tags the editor has long accepted; check the editor's preview after pasting.

## Content survey: generative AI

- **Pre-generated:** "Any kind of content that ships with your game and is consumed by players" made "with the help of AI tools during development". Examples given: artwork, sound, narrative, localization.
- **Live-generated:** content made with AI "while the game is running"; needs a description of guardrails.
- **Code and tools:** "Efficiency gains through the use of these tools is not the focus of this section." AI-assisted code is not a listed example, so the form does not ask for it (wording changed in January 2026).
- Source: https://partner.steamgames.com/doc/gettingstarted/contentsurvey

## Steam Cloud (Auto-Cloud)

- Root `WinAppDataRoaming` is `%USERPROFILE%\AppData\Roaming\`. Fields: Root, Subdirectory, Pattern (`*` wildcard), OS, Recursive.
- **There is no exclude option.** Scope by subdirectory and pattern only.
- Quotas: bytes per user and files per user; no default is given.
- "Enable cloud support for developers only" limits it to developer accounts for testing.
- Test before release: open `steam://open/console`, run `testappcloudpaths <APPID>` and `set_spew_level 4 4`, start the game from Steam, save, quit, watch the uploads; repeat on a second PC; finish with `testappcloudpaths 0` and `set_spew_level 0 0`.
- Source: https://partner.steamgames.com/doc/features/cloud

## Getting on Steam

- Fee: $100 per app, not refundable, paid back after $1,000 of revenue.
- Tax check: "may take up to 30 days". The bank account holder's name must match the name used at sign-up.
- Store page review: "typically takes 3-5 business days"; submit at least 7 business days before you want it live.
- Coming Soon page: live "for at least two weeks before releasing".
- Release is manual: Publish, then Release Now.
- Sources: https://partner.steamgames.com/doc/gettingstarted/onboarding , `/doc/gettingstarted/appfee` , `/doc/store/review_process` , `/doc/store/releasing` , `/doc/store/coming_soon`

## SteamPipe

- `steamcmd.exe +login <account> +run_app_build <path to app_build vdf> +quit`
- The default branch cannot be set live by a script; set it on the Builds page.
- The depot ID is usually the App ID plus one, but that is a habit, not a rule: read it from the Depots page.
- Valve recommends a separate build account with only build permissions.
- Source: https://partner.steamgames.com/doc/sdk/uploading

## Steam Deck

- All content reachable with the default controller layout, with no settings change.
- No keyboard or mouse glyphs while a controller is in use.
- Text entry must open the on-screen keyboard through the Steam API, or the game provides its own.
- 30 fps at 1280x800.
- Smallest text never under 9 pixels tall at 1280x800; 12 recommended.
- Source: https://partner.steamgames.com/doc/steamdeck/compat

## GodotSteam

- Version 4.24 (Steamworks SDK 1.65), November 2026. Pre-built editor and templates exist for Godot 4.7.2; the GDExtension plug-in ("Godot 4.4+") works with the stock 4.7.2 editor and templates.
- The plug-in adds `addons/godotsteam/` with the library and `steam_api64.dll`; both DLLs ship beside the exe.
- `steam_appid.txt` is for running outside Steam and should not ship.
- Source: https://godotsteam.com

## EULA and privacy policy

No public Steamworks page was found on either. The Steam Subscriber Agreement lets a game add its own EULA on top; with none, the Subscriber Agreement applies. Whether a privacy policy link is asked for: look at the Basic Info fields in Steamworks.

## Discounts

Launch discount 10 to 40 %, 7 to 14 days, set up before release. No other discount for 30 days after release. Source: https://partner.steamgames.com/doc/marketing/discounts
