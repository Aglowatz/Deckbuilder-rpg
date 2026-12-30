# The trailer generator

The game films itself, and a small video project cuts the film into a trailer. Nothing is drawn or faked: every shot is the
running game with the HUD on.

```
trailer\make_trailer.ps1 -Edit trailer\edits\v1_story_75s.json
trailer\make_trailer.ps1 -Edit trailer\edits\v1_story_75s.json -Formats steam,square,vertical
trailer\make_trailer.ps1 -Edit trailer\edits\v1_teaser_30s.json
```

The result lands in `builds\trailers\`: `<edit>_<date>.mp4` (1920x1080), `_square.mp4` (1080x1080), `_vertical.mp4`
(1080x1920), a contact sheet (`_contact.jpg`, one frame per shot) and a short log (`.log`: the cut, the times, the loudness).

The first run films every shot the edit uses (about a minute each, one game window at a time). Later runs film only what
changed. A caption change films nothing and takes only the render.

**You need:** Node 24, ffmpeg on the PATH, Godot at `C:\Tools\Godot\` (or set `GODOT`), and **25 GB free** on the drive
before filming the whole list (a few shots need less: 6 GB plus 1.5 GB a shot; a render alone needs 4 GB). Close your own Godot first: one Godot at a time.

**Your saves are safe.** A filming run uses its own user-data folder (`trailer\_capture\userdata`) and runs in the game's
test mode. Your save folder is hashed before and after every run, and the run fails loudly if the hash changed.

## A draft without filming (an animatic)

```
trailer\make_trailer.ps1 -Edit trailer\edits\v1_story_75s.json -Animatic
```

Every shot that has no film yet is shown as its preview pictures (two a second, silent), under the real music, captions
and cards, with a label across the top. It is for judging the order, the lengths and the words before filming, and it
needs no free space to speak of. The file is named `..._ANIMATIC.mp4`. It is not a trailer and not for posting.

## The files

| What | Where |
|---|---|
| The shots the game can film | `trailer/shots/shots.json` |
| The cuts | `trailer/edits/<name>.json` |
| The saves the shots start from | `trailer/fixtures/*.json` |
| Film, previews, the capture user-data folder (not in git) | `trailer/_capture/` |
| The video project (Remotion) | `trailer/remotion/` |
| Finished trailers (not in git) | `builds/trailers/` |

## Change a caption

Open the edit (`trailer/edits/v1_story_75s.json`), find the clip, change `text`:

```json
{ "shot": "beef_play", "in": 1.0, "out": 5.0,
  "captions": [
    { "text": "BEEFCAKE", "sub": "Get big. Hit hard.", "style": "path", "color": "beefcake" }
  ] }
```

- `style`: `big` (gold title line), `path` (a Path's name with its tagline under it), `story` (a quiet line), `small`.
- `color`: `gold`, `parchment`, `muted`, a Path (`beefcake`, `gourmand`, `refusemancer`, `necrocrat`) or `#rrggbb`.
- `position`: `top`, `bottom`, `center`. `at` and `for` are seconds from the clip's start (left out: the whole clip).
- `sub` is the smaller second line.

Then run `make_trailer.ps1` again. **"Coming to Steam" to "Wishlist now":** change `end_card.call_to_action` in the edit
(the other wording is kept beside it as `alternate_call_to_action`).

## Swap a shot, or trim one

Each entry of `timeline` is one clip: a `shot` id from the shot list, `in` and `out` in seconds of that shot's film,
optional `speed` (1 = as played), `transition` (`cut` or `crossfade`, with `fade` seconds), `volume` (the game's own sound
for this clip, 0 to 1), `push` (a slow push-in, 0.03 is gentle) and `focus`.

To swap, change the `shot` id. To see what a shot looks like before using it:

```
node trailer/scripts/capture.mjs --preview=30 --only=beef_play     (pictures only, no film: trailer/_capture/preview/)
python trailer/scripts/preview_sheet.py beef_play                  (one sheet: trailer/_capture/preview/_sheet_beef_play.jpg)
```

`focus` is where the eye should be, as `[across, down]` from 0 to 1. The square and vertical versions slide their window
to it; set it on the clip (or on the shot, as its default) when the action is not in the middle.

## Add a shot

Add an entry to `trailer/shots/shots.json`:

```json
{
  "id": "gour_zone_walk",
  "description": "Walking into the Endless Buffet",
  "fixture": "gourmand_first_zone",
  "scene": "zone:gourmand",
  "setup": ["clear", "calm"],
  "script": ["hold W 3", "hold W+D 2"],
  "duration": 7,
  "tags": ["world", "gourmand"]
}
```

- `fixture`: the save it starts from (a file in `trailer/fixtures/`, without `.json`).
- `scene`: where it starts: `title`, `town`, `forest`, `capital`, `zone:<path>`, `zone:<path>@<anchor>`,
  `dungeon:<ID>`, `encounter:<id>`, `puzzle:1`-`puzzle:5`, or `none`.
- `setup`: commands run before the camera rolls. `script`: commands run while it rolls. They are the test bots' commands
  (`hold W 2`, `key M`, `button Keep Hand`, `wait 1.5`, `pilot 10` = the built-in player plays for 10 seconds) plus the
  film ones (`clickcard <card id>`, `overcard <card id> 0.7`, `overbutton <text>`, `mouse x y`, `mark <name>`, `end`).
  The full list is at the top of `tools/trailer/trailer_director.gd`.
- `duration`: seconds filmed. `warmup`: seconds before the camera rolls (default 2). `seed`: fixes the shuffle.
- `cursor`: `hidden` (default) or `smooth` (the game's own pointer, moved like a hand would move it).
- `staged`: say here, in plain words, what a dev command prepared (cards in hand, units on the board). The review file
  prints it, so nobody has to guess what was arranged.

Check the file, preview the shot, then use its id in an edit:

```
node trailer/scripts/validate.mjs --edit=trailer/edits/v1_story_75s.json
node trailer/scripts/capture.mjs --preview=30 --only=gour_zone_walk
```

A mistake in either file is reported in plain words with the place, for example
`shots[3].cursor: must be one of hidden, smooth (got "fancy")`.

## Change the music

In the edit:

```json
"music": { "track": "MUS-TOWN-BATTLE", "start": 7.27, "bpm": 132, "beat_offset": 0, "volume": 1.0 },
"snap": true
```

- `track`: a file id from `assets/audio/music/` (the game's own soundtrack only).
- `start`: where in the track the trailer begins, in seconds.
- `bpm` and `beat_offset` (seconds from `start` to the first beat): with `snap: true` every cut moves to the nearest
  beat. The log shows how far each cut moved. A clip can opt out with `"snap": false`.
- `sfx.volume` is how loud the game's own sound sits under the music (0.5 by default); each clip has its own `volume`.

The finished file is levelled to about -15 LUFS with a limiter, so it never clips.

## How it works, briefly

1. **Capture.** `node trailer/scripts/capture.mjs` starts the game with `--trailer-shot=<id> --trailer-list=<file>`
   under Godot's Movie Maker (`--write-movie`, 60 frames a second, 1920x1080, with sound). The `TrailerDirector` loads the
   fixture, goes to the scene, hides every debug overlay, plays the script and quits. The film is trimmed to the shot and
   stored as `trailer/_capture/shots/<id>.mp4`. A shot is filmed again only when its entry, its fixture or the game's
   code changed (a hash of the three).
2. **Edit.** `trailer/remotion` reads the edit file and lays the clips, captions, cards and music on a timeline.
3. **Render.** One MP4 per format (H.264, AAC), then the loudness pass, the checks and the contact sheet.

The director is off unless the game is started with both flags, refuses to run outside the capture folder, and is not in
exported builds at all (`tools/` and `trailer/` are excluded from the export; `tests/test_trailer_boot.gd` checks it).

## When something goes wrong

- **The film is 1600x900**: Godot's movie writer takes its size from `project.godot`, not from the command line. The two `window_*_override.movie` lines there must stay (a test checks them).
- **"only N GB free"**: filming is refused under 25 GB. Free space, or render with `-NoCapture` if the film is already there.
- **"another Godot is running"**: close it (one Godot at a time).
- **"the fixture ... did not load"**: the save format moved on. `bash trailer/rebuild_fixtures.sh` lets the story bots
  play new ones (about 40 minutes a Path).
- **A shot looks wrong**: preview it (above), fix its `script`, run again. `-Refilm id1,id2` films a shot again whatever
  the cache says.
- **Stop a long run**: create a file named `STOP_OVERNIGHT` in the project folder; it stops before the next shot.

## Trailer v2 (Dec 18)

The v2 cuts are written from one table: `python trailer/scripts/build_v2_edits.py` (add `--necro=ghosttown|prudence|mortimer` to try another Necrocrat scene) writes `trailer/edits/v2_*.json`. Render one with
`node trailer/scripts/render.mjs --edit=trailer/edits/v2_story_75s.json --formats=steam,square,vertical --no-capture`; files land in `builds/trailers/v2/`.
Add `--audio-only` to re-mix the sound of a finished file without rendering the picture again (half a minute).

| Tool | What it does |
|---|---|
| `trailer/scripts/check_mp4.py <files> --md=out.md` | size, rate, codecs, length, loudness, whole decode, still runs |
| `trailer/scripts/motion.py <film>` | frame-to-frame motion of a film |
| `trailer/scripts/trace_report.py` | reads a `--trace` capture (camera, hero, pointer, cards per frame) |
| `trailer/scripts/review_v2.py` | writes `docs/trailer/shotlist_review_v2.md` with thumbnails |
| `trailer/music/` | the two music options and how they were made |

An edit may set `music.file`, `sounds` (with `gain_db`), top-level `captions`, `out` and `loudness`; see `trailer/schema/edit.schema.json`.
