# Privacy policy draft for The Wayward Path

**You are the privacy attorney: this is raw material, not advice.** Part 1 is what the game does, checked in the code. Part 2 is a short policy written to fit exactly that. Part 3 is about the EULA.

## Part 1: what the game collects, sends and stores (checked Dec 23 2026)

| Question | Answer | How it was checked |
|---|---|---|
| Does the game send anything over the internet? | **No.** | No use of any network class in the shipped scripts, scenes or data (`HTTPRequest`, `HTTPClient`, `WebSocket`, TCP, UDP, ENet, WebRTC, the multiplayer API). Details: `content_survey_draft.md`, "How it was checked". |
| Accounts, logins, email? | **None.** | no such screen or code |
| Analytics, telemetry, crash upload, ads? | **None.** | no SDK in the project; the only add-on is the test framework, which is left out of the build |
| What does it store on the player's PC? | Saves, settings, Feats, a Draft of the Day record, the title screen's memory, logs and graphics caches, all in `%APPDATA%\Deckbuilder-RPG\`. | `steam_cloud.md` lists every file |
| Personal data in those files? | The **names the player types**: save names, deck names and gear loadout names (in the save files). The hero has no typed name. The log's first lines hold the Windows version, the processor's name, the amount of memory, the graphics card and driver, and the command line. The log does not hold the Windows user name: the player's home folder is replaced with `<home>` in a bug report's copy of it. | `app/save_system.gd`, `app/game_log.gd`, `app/feedback_report.gd` (`scrub`) |
| Steam Cloud (if you turn it on) | Steam copies the save files, the Feats file, the Draft of the Day record and the title screen's memory to the player's Steam account. That is Valve's service under Valve's policy; the game itself still sends nothing. | `steam_cloud.md` |
| Steam itself | Valve knows who owns and plays the game, playtime and (if built later) achievements. The game does not read the player's Steam name or ID today: the Steam SDK is not in it. | no Steam code in the project |

### The bug-report button (the main thing)

Where: **F8**, "Report a Bug" in the pause menu and on the title screen.

What it does: makes **one zip file** in `Documents\The Wayward Path\Bug Reports\` (or in the game's own data folder if Documents cannot be written) and shows the player where it is. **It sends nothing.** The player decides whether to send the file to you, and how.

What is in the zip:

| Entry | Contents |
|---|---|
| `note.txt` | what the player typed (up to 4,000 characters), an optional 0 to 5 rating, the date and time |
| `report.json` | the game's version and build date, the save format, the OS name, the engine version, the graphics card and renderer, the graphics settings, the window size, the area the player is in; and if a game is loaded: level, location, campaign number, current quest, Path, deck size, duels won, zones freed |
| `system.txt` | Windows version, processor name and thread count, memory size, graphics card, vendor and driver, screen size and refresh rate, window size and mode, the settings in one line |
| `screenshot.png` | the game's picture just before the menu opened |
| `game.log`, `wayward.log`, `wayward_previous_run.log` | the engine's and the game's logs of this run and the one before |
| `boot_state.cfg` | how far the last start got |
| `save/...` | a copy of the current campaign's autosave, its newest backup and the settings file |

Does it identify the player?
- **Not by design.** No Windows user name, no computer name, no email, no Steam ID, no IP address, no hardware serial number. The home folder (`C:\Users\<name>`) is cut out of every text in the zip and replaced with `<home>`.
- **It can, through what the player puts in:** the note is free text, the save holds the save, deck and loadout names they typed, and the screenshot shows whatever was on the game's screen.
- The hardware details (processor, graphics card, driver, screen size) describe a PC, not a person, but together with an email address they become data about that person once the file reaches you.

So the game collects nothing; **you** receive personal data only when a player sends you a report, by whatever channel you give them (an email address, a Steam discussion post). The policy below is written for that.

One thing to decide: the report says "Nothing is sent anywhere" on its own screen. On Steam, tell players **where** to send the zip (a support email is the usual answer), and that address is then the place personal data arrives.

## Part 2: the draft policy

```
Privacy Policy for The Wayward Path

Last updated: [date]

Who this is from
The Wayward Path is made by [your name or company] ("I", "me"). Contact: [support email].

The short version
The game does not collect any information about you and does not connect to the internet. It has no accounts, no analytics, no advertising and no online features.

What the game stores on your computer
The game keeps your saved games, your settings, your Feats and its log files in a folder on your own computer (%APPDATA%\Deckbuilder-RPG on Windows). These files stay on your computer. They contain your progress, the names you gave your saves and decks, your settings, and technical notes about how the game ran (for example your Windows version and graphics card). I cannot see them.

Bug reports
If you choose "Report a Bug", the game creates one zip file in your Documents folder (Documents\The Wayward Path\Bug Reports). The game does not send this file anywhere. It contains the note you wrote, a screenshot of the game, a copy of your current save and settings, the game's log files, and basic technical details of your computer (Windows version, processor, memory, graphics card and driver, screen size). It does not contain your Windows user name, your computer's name, your email address or your Steam account.

If you decide to send me that file, I receive what is in it together with whatever comes with your message, such as your email address. I use it only to find and fix the problem you reported and to reply to you. I do not share it with anyone else, and I delete it when the problem is dealt with, and in any case within [12 months]. You can ask me at any time to delete what you sent.

Steam
If you play through Steam, Valve Corporation operates the store, your Steam account, and, where enabled, Steam Cloud (which keeps a copy of your saved games in your Steam account) [and Steam Achievements]. Valve handles that information under its own privacy policy: https://store.steampowered.com/privacy_agreement/ . The game itself does not read or send your Steam account details.

Children
The game does not collect information from anyone, including children.

Your rights
Because the game collects nothing, there is normally nothing for me to give you, correct or delete. If you have sent me a bug report or written to me, you can ask for a copy of what I hold, ask me to correct or delete it, or object to my use of it, by writing to [support email]. [Add the statements your jurisdiction requires: the legal basis for handling support messages, the right to complain to a supervisory authority, and any state-specific notices.]

Changes
If the game ever starts to collect information, I will update this policy before that version is released, and say so in the game's update notes.
```

Things in the brackets are yours to fill in or strike. The policy assumes you turn Steam Cloud on; remove that clause if you do not. If achievements ship, keep the bracketed words.

Where it goes: host it on any page you control and put the link in Steamworks (look in Basic Info for a privacy policy or legal field; no public Steamworks page says when it is required). It can also go in the game's Credits.

## Part 3: the EULA

- With no EULA of your own, the **Steam Subscriber Agreement** between Valve and the player covers the licence to play the game. That is the usual choice for a single-player game with no online service, and it needs nothing from you.
- A custom EULA is **optional**. Steamworks has a place to upload one; players then accept it on top of the Subscriber Agreement. Steam's build review checks "EULAs and third-party disclosures", so if you add one it must be accurate.
- I found no public Steamworks page that states this in so many words (the EULA pages need a login), so confirm it in Steamworks when you get there.
- The game already carries its third-party notices: the Credits screen and `THIRD_PARTY_LICENSES.txt` beside the exe (Godot's licence, the fonts, the soundfont, the CC0 and CC BY assets). That file stays in the Steam build.

Recommendation: no custom EULA; a short privacy policy as above, linked from the store page.
