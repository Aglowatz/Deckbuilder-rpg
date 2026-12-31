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
FOE_HP = [24, 4, 340, 128]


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


def medal_inset(at_frame, for_frames, label, color, hold=False):
    """The real resource row of the same frame, magnified 2.3 times, at the right edge under the caption line."""
    inset = {'src': MEDALS, 'dst': [1254, 300, 640, 207], 'at': round(at_frame / FPS, 4), 'for': round(for_frames / FPS, 4), 'label': label, 'color': color}
    if hold:
        inset['hold'] = True
    return inset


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
WORLD = {'stem': 'ambience', 'gain_db': 1.0}
REWARD = {'zoom': 1.28, 'focus': [0.5, 0.47], 'formats': {'square': {'zoom': 1.2, 'focus': [0.5, 0.5]}, 'vertical': {'zoom': 1.16, 'focus': [0.5, 0.5]}}}


def every_format(src, steam, square, vertical, frames, label=None, color=None, at=0, hold=False):
    """One magnified area of the same frame, placed for each of the three formats."""
    def one(dst):
        inset = {'src': src, 'dst': dst, 'at': round(at / FPS, 4), 'for': round(frames / FPS, 4)}
        if label:
            inset['label'] = label
        if color:
            inset['color'] = color
        if hold:
            inset['hold'] = True
        return inset
    return {'insets': [one(steam)], 'formats': {'square': {'insets': [one(square)]}, 'vertical': {'insets': [one(vertical)]}}}


def foe_hp(frames, hold=False):
    """The foe's own name plate and HP, magnified twice: the hit and the count to zero are read in the same frame they happen."""
    return every_format(FOE_HP, [60, 150, 680, 256], [40, 150, 544, 205], [60, 446, 544, 205], frames, hold=hold)


def red_tape(at, frames):
    return every_format(MEDALS, [1254, 300, 640, 207], [560, 150, 480, 155], [540, 446, 480, 155], frames, 'Red Tape', 'necrocrat', at)



def marks(shot):
    """The marks of a filmed take, in frames from the first frame of its film."""
    with open(os.path.join(REPO, 'trailer', '_capture', 'shots', f'{shot}.json'), encoding='utf8') as handle:
        return {name: round(value * FPS) for name, value in json.load(handle).get('marks', {}).items()}


def game(insets=None, **more):
    """A fight clip: the take's own sound on the `ui` stem; `insets` (steam only) magnify the real counters of the same frame."""
    v4 = dict(more)
    if insets:
        v4['insets'] = insets
    return v4


def sound(at_frame, file, onset=0.0, gain_db=0.0, stem='hits'):
    return {'file': f'{SFX}/{file}', 'at': round(at_frame / FPS, 4), 'onset': onset, 'gain_db': gain_db, 'stem': stem}


def duck(at_frame, db=-4.0, hold=0.3):
    return {'at': round(at_frame / FPS, 4), 'db': db, 'hold': hold}


def hook(t):
    """H, shared by both cuts: turn 8 (the Contract takes the giant) and turn 9 (Yeet throws it back) of one duel with Vivienne Quota.
    The throw is slowed to 0.7 until contact so the hit lands on frame 390, in the score's hole."""
    t += [
        clip('v4_hook', 0, 252, 22),
        clip('v4_hook', 252, 336, 648),
        clip('v4_hook', 336, 390, 816, speed=0.7037, v4=foe_hp(54)),
        clip('v4_hook', 390, 480, 854, v4=foe_hp(90, hold=True)),
    ]


def steam():
    reward = marks('v4_reward')
    deck = marks('v4_deck_add')
    puzzle = marks('v4_puzzle')
    t = []
    hook(t)
    t += [
        # W: the world, a challenger, a card won and kept
        clip('v4_walk_town', 480, 672, 45, v4=WORLD),
        clip('v4_walk_gain', 672, 864, 15, v4=WORLD),
        clip('v4_challenger', 864, 960, 40),
        clip('v4_reward', 960, 1152, reward['offer'] - 1, speed=1.3, v4=REWARD),
        clip('v4_deck_add', 1152, 1296, deck['add'] - 84, v4={'zoom': 1.45, 'focus': [0.0, 0.18]}),
        # G: the giant, yours this time
        clip('v4_giant', 1296, 1440, 170),
        # B
        clip('v4_walk_gain', 1440, 1536, 215, v4=WORLD),
        clip('v4_iron', 1536, 1596, 70, v4=game([medal_inset(0, 60, 'Iron', 'beefcake')])),
        clip('v4_iron', 1596, 1704, 236, v4=game([medal_inset(0, 108, 'Iron', 'beefcake', hold=True)])),
        clip('v4_iron', 1704, 1824, 550),
        # F
        clip('v4_walk_buffet', 1824, 1920, 72, v4=WORLD),
        clip('v4_feast', 1920, 2064, 50, v4=game([medal_inset(0, 144, 'Ingredients', 'gourmand')])),
        clip('v4_feast', 2064, 2208, 226, v4=game([medal_inset(0, 144, 'Ingredients', 'gourmand', hold=True)])),
        # R
        clip('v4_walk_dump', 2208, 2304, 66, v4=WORLD),
        clip('v4_possum', 2304, 2364, 100, v4=game([medal_inset(0, 60, 'Garbage', 'refusemancer')])),
        clip('v4_possum', 2364, 2496, 222, v4=game([medal_inset(0, 132, 'Garbage', 'refusemancer', hold=True)])),
        clip('v4_possum', 2496, 2592, 590),
        # N: the stamp lands at 46.8 s (frame 2808), on the first layoff
        clip('v4_walk_dna', 2592, 2688, 81, v4=WORLD),
        clip('v4_layoffs', 2688, 3072, 90, v4=red_tape(216, 168)),
        # P and L
        clip('v4_draft', 3072, 3264, 55, speed=1.9),
        clip('v4_puzzle', 3264, 3300, puzzle['start'] - 30),
        clip('v4_puzzle', 3300, 3406, puzzle['flex'] + 10),
        clip('v4_puzzle', 3406, 3456, puzzle['win'] + 34),
        clip('v4_mix', 3456, 3648, 110),
        # G: the same duel, a turn later
        clip('v4_giant', 3648, 3744, 760),
        clip('v4_giant', 3744, 3936, 856, v4=foe_hp(192)),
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
        'game_gain_db': 2.0,
        'score_gain_db': 0.0,
        'ducks': [duck(390, -5.0, 0.35), duck(2808, -5.0, 0.3)],
        'sounds': [
            sound(390, 'card/thud_heavy_01.wav', 0.0, -3.0),
            sound(2808, 'necro/stamp_04.wav', 0.002, -2.0, 'stamp'),
            sound(2808, 'card/thud_heavy_02.wav', 0.0, -9.0, 'stamp'),
        ],
        'silences': [],
    }
    finish('v4_steam', 4224, t, v4,
           'Trailer V4, the Steam gameplay trailer: 70.4 s, 44 bars at 150 BPM. Written by trailer/scripts/v4/build_v4.py; rendered by trailer/scripts/v4/render_v4.mjs.',
           'trailer/music/out/v4/V4-STEAM-score.ogg')


def social(name='v4_social', cta='Wishlist on Steam'):
    reward = marks('v4_reward')
    t = []
    hook(t)
    t += [
        clip('v4_walk_town', 480, 672, 45, v4=WORLD),
        clip('v4_reward', 672, 864, reward['offer'] - 1, speed=1.3, v4=REWARD),
        clip('v4_giant', 864, 1008, 170, v4={'formats': {'square': {'focus': [0.57, 0.5]}, 'vertical': {'focus': [0.57, 0.5]}}}),
        clip('v4_walk_dna', 1008, 1104, 81, v4=WORLD),
        # the stamp lands at 20.0 s (frame 1200), on the first layoff
        clip('v4_layoffs', 1104, 1440, 114, v4=red_tape(240, 96)),
        clip('v4_giant', 1440, 1536, 952, v4=foe_hp(96)),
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
        'end_card': {'lines': ['330+ cards to keep'], 'cta': cta},
        'game_gain_db': 2.0,
        'score_gain_db': 0.0,
        'ducks': [duck(390, -5.0, 0.35), duck(1200, -5.0, 0.3)],
        'sounds': [
            sound(390, 'card/thud_heavy_01.wav', 0.0, -3.0),
            sound(1200, 'necro/stamp_04.wav', 0.002, -2.0, 'stamp'),
            sound(1200, 'card/thud_heavy_02.wav', 0.0, -9.0, 'stamp'),
        ],
        'silences': [],
    }
    finish(name, 1824, t, v4,
           'Trailer V4, the social teaser: 30.4 s, 19 bars at 150 BPM, for 16:9, 1:1 and 9:16. Written by trailer/scripts/v4/build_v4.py.',
           'trailer/music/out/v4/V4-SOCIAL-score.ogg')


if __name__ == '__main__':
    steam()
    social()
    # the same teaser for use before the store page is live ("Wishlist on Steam" is only true once it is)
    social('v4_social_coming', 'Coming to Steam')
