# The Steam checklist for The Wayward Path

In order, in plain words. Every step is yours: I prepared the files and texts, and sent nothing to Steam. Tick the boxes as you go.

The rules quoted here were read from the public Steamworks pages on Dec 23 2026 (`steamworks_facts_dec23.md` has the sources). Where a page and your brief disagree, both numbers are given and the plan uses the slower one.

---

## 1. Getting on Steam (the steps only you can do)

- [ ] **Join Steamworks.** Go to https://partner.steamgames.com and sign up with the Steam account that will own the game. Use your legal name or company name exactly as on your bank account and tax forms: Steam checks that they match.
- [ ] **Pay the Steam Direct fee: $100** for this one game. It is not refundable. Steam pays it back after the game has earned $1,000.
- [ ] **Bank details.** The account holder's name must match the name you signed up with.
- [ ] **Tax interview.** As a US person this is a W-9 form filled in online.
- [ ] **Identity check.** Steam may ask for a document.
- [ ] **Wait.** Steam says the tax and identity checks "may take up to 30 days" (your brief: 15 to 30 days). Nothing can be published until they pass.
- [ ] **Note the release clock.** From the day you pay the fee there is a waiting period before the game may be released: **30 days** by your brief, **21 days** on the page as read today. Plan for 30.
- [ ] When Steam gives you access, **create the app**. You now have the **App ID**. Write it down, and the **Depot ID** from SteamPipe > Depots.
- [ ] **Answer the developer-name question** in `docs/overnight_inbox.md` ("Steam"): the name to show as developer and publisher. The drafts use "Alex Glowatz".

The other waits, for planning:

| What | How long | Source |
|---|---|---|
| Store page review | "typically 3-5 business days"; submit at least **7 business days** before you want it live | Steamworks |
| Coming Soon page | must be live **at least 2 weeks** before release | Steamworks |
| Build review | no time is given; plan 5 business days, allow up to 12. It now includes a **five-minute playtest through Steam within the past 7 days**. | Steamworks; the 12 days is a press report |
| Release | manual: you press Publish, then Release | Steamworks |

---

## 2. Every Steamworks page and field, with the file or text to use

Paths are inside `steam/` unless they start with `builds/`.

### 2.1 Store page > Basic Info

| Field | Use |
|---|---|
| Name | The Wayward Path |
| Developer, Publisher | your answer (placeholder: Alex Glowatz) |
| Franchise | leave empty |
| Short description | `store_text.md`, section 1 |
| Genres | `store_text.md`, section 4 |
| Tags (Tag Wizard) | `store_text.md`, section 4, in that order |
| Supported features / categories | `store_text.md`, section 4: Single-player, Partial Controller Support. **Not** Steam Cloud or Achievements until they work. |
| Languages | English: Interface and Subtitles; `store_text.md`, section 5 |
| System requirements | `store_text.md`, section 6 |
| Support contact | an email address (also the address for bug reports: see `privacy_policy_draft.md`) |
| Website, social links | optional |
| Legal lines | `store_text.md`, section 8 |
| Privacy policy link | after you finalise `privacy_policy_draft.md` and host it |
| Release date | "Coming soon" for now; section 3 below |

### 2.2 Store page > Description

| Field | Use |
|---|---|
| About This Game | `store_text.md`, section 2 (the block in the code box) |
| The five clips in it | upload from `description_media/` in the editor's "Upload Custom Image" section; `.webm` or `.mp4` |
| Preview before pasting | open `preview/store_preview.html` in a browser |

### 2.3 Store page > Graphical Assets

All files are in `assets/` at the exact size. `assets/thumbnail_check.jpg` shows every capsule at the sizes Steam really shows it.

| Steamworks slot | File | Size |
|---|---|---|
| Header Capsule | `header_capsule_D_cards_right.png` (recommended since Dec 31) | 920x430 |
| Small Capsule | `small_capsule_E_one_card.png` (recommended since Dec 31) | 462x174 |
| Main Capsule | `main_capsule_D_cards.png` (recommended since Dec 31) | 1232x706 |
| Vertical Capsule | `vertical_capsule_D_cards.png` | 748x896 |
| Page Background (optional) | `page_background_1438x810.png` | 1438x810 |
| Library Capsule | `library_capsule.png` | 600x900 |
| Library Header | `library_header.png` | 920x430 |
| Library Hero | `library_hero.png` (made by `python steam/tools/make_assets.py`; not in git because of its size). **Dec 27:** now the native painting STEAM-HERO-4K, used pixel for pixel; the Wanderer stands inside the 860x380 centre that Steam always shows | 3840x1240 |
| Library Logo | `library_logo.png`; after upload choose the position **centred bottom** or **bottom left** | 1280x641 |
| App Icon (community icon) | `app_icon_184.jpg` | 184x184 |
| Shortcut Icon | `shortcut_icon_512.png` | 512x512 |
| Event Cover (for news and events later) | `event_cover_800x450.png` | 800x450 |
| Event Header (optional) | `event_header_1920x622.png` | 1920x622 |

**Dec 31:** the capsules now show a fan of the game's own cards (The Big Unit in the middle) so the page says "card game" at a glance. The other new variants are `header_capsule_E_cards_below.png`, `main_capsule_E_cards_right.png` and `small_capsule_D_cards.png`. The Dec 23 capsules without cards are kept in `assets/_dec23/`. **One thing to know before you upload:** Steam's capsule rule allows the logo and artwork and no other text, and a card carries its name and rules text. If the review objects, use the `_dec23` set (variant A) and ask for the Batch 27 painting (`docs/art_requests/batch27.csv`). Why these: `assets/README.md`.

### 2.4 Store page > Screenshots

- [ ] Upload the eight files in `screenshots/` in their numbered order. `screenshots/README.md` says what each shows. **Dec 31:** a new set, every battle from a real game (turn 5 or later, nothing placed by hand); the Dec 23 set is in `screenshots/_dec23/`.
- [ ] Mark all eight as suitable for all ages (Steam needs at least four).

### 2.5 Store page > Trailers

- [ ] Upload from `trailers/` (the folder's `README.md` has the titles to type and which category to pick).
- [ ] Order: the 75-second gameplay trailer first, the 30-second teaser second. Only the first two show before the screenshots.
- [ ] **Listen to the music before you upload.** Nobody has heard these mixes: I cannot hear. That warning stands from Dec 18.

### 2.6 Content Survey

- [ ] Fill it in from `content_survey_draft.md`. The generative-AI box takes the disclosure text in that file.

### 2.7 Pricing

- [ ] Choose the US price (`price_research.md`: suggested $19.99) and accept or adjust Steam's suggestions for other currencies.
- [ ] Set up the launch discount **before** the release date (suggested 10 % for 7 days).
- [ ] Pricing is reviewed by Steam too; submit it with the store page.

### 2.8 Release date and Coming Soon

- [ ] Set the release date field to "Coming soon" (or a quarter, for example "Q1 2027") until you are sure of a day.
- [ ] When the store page passes review, **publish it as Coming Soon.** The two-week clock starts then, and wishlists start counting.

### 2.9 Steam Cloud

- [ ] Enter the quota and the five Auto-Cloud rules from `steam_cloud.md`, with "developers only" ticked at first.
- [ ] Test as that file describes, then untick "developers only" and publish.
- [ ] Only then tick Steam Cloud under supported features on the store page.

### 2.10 Installation > General (launch options)

- [ ] Enter the launch options from `build_for_steam.md` (one normal start and three fallback starts that replace the `.bat` files).
- [ ] Installation folder name: `The Wayward Path`.
- [ ] Redistributables: none needed.

### 2.11 SteamPipe > Depots, and the build

- [ ] Check there is one depot, for Windows 64-bit. Note its ID.
- [ ] **Export a fresh build first** (`docs/release/how_to_build.md`, or ask me). The Dec 22 zips contain a few developer files by mistake; see `build_for_steam.md`.
- [ ] Make the content folder: `bash steam/tools/prepare_steam_build.sh`
- [ ] Upload with `steam\steampipe\upload_build.ps1` as `steampipe/README.md` describes: `-Preview` first, then for real.
- [ ] On SteamPipe > Builds, set the build live on a private test branch, install it from Steam on your PC, and play for at least five minutes (Steam's build review asks for a recent playtest through Steam).
- [ ] Check on that install: it starts from Steam, a new game saves, Continue works after a restart, the Steam overlay opens (Shift+Tab), and the saves land in `%APPDATA%\Deckbuilder-RPG\saves`.
- [ ] Set the build live on `default` and publish.

### 2.12 Reviews: store page, then build

- [ ] Store page: on the app's landing page, "Mark as ready for review" for the store page (with pricing). Steam replies with approval or a list of fixes.
- [ ] Build: after the store page is submitted, "Mark as ready for review" for the build.

### 2.13 Release

- [ ] The Coming Soon page has been live for two weeks or more, the wait after the fee has passed, and both reviews are approved.
- [ ] Press **Release My App** (it does not release itself).
- [ ] After release: post a short announcement with `assets/event_cover_800x450.png`.

---

## 3. A suggested timeline from today (Wednesday, Dec 23 2026)

"Earliest" assumes everything passes first time and the paperwork takes 15 days. "Slower" assumes 30 days of paperwork and a second round of review. The holidays may slow Valve's replies; that is my assumption, not a published rule.

| Step | Earliest | Slower |
|---|---|---|
| Sign up, pay the fee, send bank, tax and identity details | Wed Dec 23 | by Mon Dec 28 |
| Paperwork approved, App ID in hand | Thu Jan 7 | Fri Jan 22 to Wed Jan 27 |
| Store page filled in from this kit and submitted (one evening's work) | Fri Jan 8 | Thu Jan 28 |
| Store page approved (3 to 5 business days) | Fri Jan 15 | Thu Feb 11 |
| **Coming Soon page live** | **Fri Jan 15** | **Thu Feb 11** |
| Build uploaded and tested from Steam; Cloud tested; build submitted | Mon Jan 18 | Mon Feb 15 |
| Build approved | Mon Jan 25 | Wed Mar 3 |
| The wait after the fee is over (30 days) | Fri Jan 22 | Wed Jan 27 |
| Two weeks of Coming Soon are over | Fri Jan 29 | Thu Feb 25 |
| **Earliest possible release** | **Fri Jan 29 2027** | **early March 2027** |

**What I would suggest instead of the earliest date.** A Coming Soon page gathers wishlists, and wishlists are most of what a small game launches with. Two weeks is the minimum, not a target. If the Coming Soon page is live in mid-January to mid-February, a release **6 to 10 weeks later** (late March to April 2027) gives time to: gather wishlists, get the achievement icons made if you want achievements at launch, and try the game on a Steam Deck. Avoid releasing in the week of a Steam seasonal sale, and remember that a launch discount blocks other discounts for 30 days.

You decide the date.

---

## 4. What is still missing, and who does it

| What | Who | Notes |
|---|---|---|
| The Steamworks account, fee, bank, tax, identity | you | section 1 |
| The developer and publisher name | you | inbox question |
| The price and the launch discount | you | `price_research.md` |
| Listening to the trailer music and mix | you | not heard by anyone yet |
| Final wording of the AI disclosure and the public note | you | `content_survey_draft.md` |
| The privacy policy, and where it is hosted | you | `privacy_policy_draft.md` |
| A support email address | you | also where bug reports go |
| What happens to the free itch.io version | you | `price_research.md`, last section |
| App ID and Depot ID into the upload command | you | `steampipe/README.md` |
| ~~A native 3840-wide library hero~~ **Done Dec 27** (Batch 25, STEAM-HERO-4K). The capsules, the library capsule, the event pictures and the page background were re-made from the new title picture the same day; `preview/checks.md` passes 66 of 66 | done | `assets/README.md` |
| Achievement icons (31 pairs), if achievements ship | ChatGPT or cut from existing art, then me | `achievements_draft.md` |
| Building achievements (GodotSteam) | me, after your yes | `achievements_draft.md`, the plan |
| Steam Deck: text size, on-screen keyboard, a test on a real Deck | you (the device), me (the fixes) | `deck_readiness.md` |
| Renaming the save folder from `Deckbuilder-RPG`, if you want it | me, before Cloud goes live | `steam_cloud.md` |
| Steam Cloud test with a real App ID | you | `steam_cloud.md` |
| A code-signing certificate, so Windows does not warn about the exe | you, optional | a game started by Steam does not usually get the SmartScreen warning the itch zip does; skip unless you see a problem |
