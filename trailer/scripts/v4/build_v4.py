"""Trailer V4: writes the two final edit files from one table of cuts.

    python trailer/scripts/v4/build_v4.py          -> trailer/edits/v4_steam.json, trailer/edits/v4_social.json

Every cut is given in FRAMES (60 a second): where it sits in the trailer and which frames of which take it shows. The frames of a take
are counted from the first frame of its film in trailer/_capture/shots (the takes of shots_v4.json as filmed on Dec 31; a take that
is filmed again keeps its game, turn for turn, but its mouse may arrive a few frames earlier or later, so look at it again).
The package's timing (docs/trailer/v4_package/02_Frame_Map.md) is kept: 4,224 frames for Steam, 1,824 for the teaser, cuts on the
150 BPM grid (24 frames a beat).
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
FPS = 60

# where the game draws your Path resources: the four medallions under the turn panel (Iron, Red Tape, Ingredients, Garbage)
MEDALS = [1622, 630, 278, 90]
# the foe's name plate and HP, upper left
FOE_HP = [0, 0, 330, 78]


def clip(shot, start, end, src, **more):
    """Frames [start, end) of the trailer show the take from its frame `src` on (at `speed`)."""
    speed = more.pop('speed', 1.0)
    frames = end - start
    entry = {'shot': shot, 'in': round(src / FPS, 4), 'out': round((src + frames * speed) / FPS, 4)}
    if speed != 1.0:
        entry['speed'] = speed
    entry.update(more)
    entry['_start'] = start
    entry['_end'] = end
    return entry


def card(start, end):
    return {'card': 'end', 'duration': round((end - start) / FPS, 4), '_start': start, '_end': end}


def cap(start, end, text, sub=None, kind='line', position='bottom', color=None, **more):
    entry = {'at': round(start / FPS, 4), 'for': round((end - start) / FPS, 4), 'text': text, 'kind': kind, 'position': position}
    if sub:
        entry['sub'] = sub
    if color:
        entry['color'] = color
    entry.update(more)
    return entry


def medal_inset(at_frame, for_frames, label, color):
    """The real resource row of the same frame, magnified 2.3 times, at the right edge under the caption line."""
    return {'src': MEDALS, 'dst': [1254, 300, 640, 207], 'at': round(at_frame / FPS, 4), 'for': round(for_frames / FPS, 4), 'label': label, 'color': color}


def finish(name, total, timeline, v4, notes, music_file):
    at = 0
    for entry in timeline:
        assert entry['_start'] == at, f"{name}: a gap or overlap at frame {at} (the next cut starts at {entry['_start']})"
        at = entry['_end']
        del entry['_start'], entry['_end']
    assert at == total, f'{name}: {at} frames, not {total}'
    v4['frames'] = total
    edit = {
        'name': name,
        'notes': notes,
        'fps': FPS,
        'shots': 'trailer/shots/shots_v4.json',
        'music': {'file': music_file, 'start': 0, 'bpm': 150, 'beat_offset': 0, 'volume': 1.0,
                  'why': 'the V4 score (trailer/music/trailer_v4.py). The V4 render lays the mix of trailer/scripts/v4/mix.py under the picture; this entry names the score for the record.'},
        'snap': False,
        'loudness': -14,
        'out': f'builds/trailers/v4/{name}',
        'timeline': timeline,
        'v4': v4,
    }
    path = os.path.join(REPO, 'trailer', 'edits', f'{name}.json')
    with open(path, 'w', encoding='utf8', newline='\n') as handle:
        json.dump(edit, handle, indent=2, ensure_ascii=False)
        handle.write('\n')
    print(f'{path}: {len(timeline)} cuts, {total} frames')


SFX = 'assets/audio/sfx'


def steam():
    world = {'stem': 'ambience'}
    t = [
        # H: the stolen giant (turn 8 and turn 9 of one duel)
        clip('v4_hook', 0, 252, 22, v4={'formats': {'square': {'focus': [0.42, 0.5]}, 'vertical': {'focus': [0.42, 0.5]}}}),
        clip('v4_hook', 252, 336, 648),
        clip('v4_hook', 336, 480, 836),
        # W: the world, a challenger, a card won and kept
        clip('v4_walk_town', 480, 672, 45, v4=world),
        clip('v4_walk_gain', 672, 864, 15, v4=world),
        clip('v4_challenger', 864, 960, 0, v4=world),
        clip('v4_reward', 960, 1152, 0),
        clip('v4_deck_add', 1152, 1296, 0),
        # G: the giant, yours this time
        clip('v4_giant', 1296, 1440, 0),
        # B
        clip('v4_walk_gain', 1440, 1536, 300, v4=world),
        clip('v4_iron', 1536, 1596, 70),
        clip('v4_iron', 1596, 1704, 236),
        clip('v4_iron', 1704, 1824, 540),
        # F
        clip('v4_walk_buffet', 1824, 1920, 72, v4=world),
        clip('v4_feast', 1920, 2064, 50),
        clip('v4_feast', 2064, 2208, 226),
        # R
        clip('v4_walk_dump', 2208, 2304, 66, v4=world),
        clip('v4_possum', 2304, 2364, 62),
        clip('v4_possum', 2364, 2496, 222),
        clip('v4_possum', 2496, 2592, 590),
        # N
        clip('v4_walk_dna', 2592, 2688, 81, v4=world),
        clip('v4_layoffs', 2688, 3072, 46),
        # P and L
        clip('v4_draft', 3072, 3264, 75),
        clip('v4_puzzle', 3264, 3456, 0),
        clip('v4_mix', 3456, 3648, 0),
        # G: the same duel, a turn later
        clip('v4_giant', 3648, 3744, 0),
        clip('v4_giant', 3744, 3936, 0),
        card(3936, 4224),
    ]
    captions = [
        cap(12, 218, 'Steal their giant.', position='top'),
        cap(252, 383, 'Throw it back.'),
        cap(483, 668, 'A single-player deckbuilding RPG'),
        cap(675, 860, 'A 15 to 20 hour story campaign'),
        cap(966, 1145, 'Win cards. Keep them.'),
        cap(1158, 1292, 'Build your deck.'),
        cap(1440, 1700, 'Beefcake', 'Pump Iron.', kind='path', position='top', color='beefcake'),
        cap(1824, 2051, 'Gourmand', 'Build Infrastructure.', kind='path', position='top', color='gourmand'),
        cap(2064, 2204, 'Spend 3 Ingredients.', position='top'),
        cap(2208, 2470, 'Refusemancer', 'Feed the possum Garbage.', kind='path', position='top', color='refusemancer'),
        cap(2592, 2798, 'Necrocrat', 'Turn layoffs into Red Tape.', kind='path', position='top', color='necrocrat'),
        cap(2808, 2904, 'Filed.', kind='stamp', color='necrocrat'),
        cap(3075, 3260, 'Draft', 'Pick one of three.', kind='path'),
        cap(3267, 3452, 'Puzzles', 'Win this turn.', kind='path', position='top'),
        cap(3465, 3638, 'Mix the Paths.'),
    ]
    v4 = {
        'score': 'trailer/music/out/v4/V4-STEAM-score.wav',
        'captions': captions,
        'end_card': {'lines': ['330+ cards to keep', 'No microtransactions'], 'cta': 'Wishlist now'},
        'game_gain_db': 0.0,
        'score_gain_db': 0.0,
        'ducks': [],
        'sounds': [],
        'silences': [],
    }
    finish('v4_steam', 4224, t, v4,
           'Trailer V4, the Steam gameplay trailer: 70.4 s, 44 bars at 150 BPM. Written by trailer/scripts/v4/build_v4.py; rendered by trailer/scripts/v4/render_v4.mjs.',
           'trailer/music/out/v4/V4-STEAM-score.ogg')


def social():
    world = {'stem': 'ambience'}
    t = [
        clip('v4_hook', 0, 252, 22),
        clip('v4_hook', 252, 336, 648),
        clip('v4_hook', 336, 480, 836),
        clip('v4_walk_town', 480, 672, 45, v4=world),
        clip('v4_reward', 672, 864, 0),
        clip('v4_giant', 864, 1008, 0),
        clip('v4_walk_dna', 1008, 1104, 81, v4=world),
        clip('v4_layoffs', 1104, 1440, 82),
        clip('v4_giant', 1440, 1536, 0),
        card(1536, 1824),
    ]
    captions = [
        cap(12, 218, 'Steal their giant.', position='top'),
        cap(252, 383, 'Throw it back.'),
        cap(483, 668, 'A single-player deckbuilding RPG'),
        cap(681, 854, 'Win cards. Keep them.'),
        cap(1011, 1187, 'The undead work in HR.'),
        cap(1200, 1296, 'Filed.', kind='stamp', color='necrocrat'),
    ]
    v4 = {
        'score': 'trailer/music/out/v4/V4-SOCIAL-score.wav',
        'captions': captions,
        'end_card': {'lines': ['330+ cards to keep'], 'cta': 'Wishlist on Steam'},
        'game_gain_db': 0.0,
        'score_gain_db': 0.0,
        'ducks': [],
        'sounds': [],
        'silences': [],
    }
    finish('v4_social', 1824, t, v4,
           'Trailer V4, the social teaser: 30.4 s, 19 bars at 150 BPM, for 16:9, 1:1 and 9:16. Written by trailer/scripts/v4/build_v4.py.',
           'trailer/music/out/v4/V4-SOCIAL-score.ogg')


if __name__ == '__main__':
    steam()
    social()
