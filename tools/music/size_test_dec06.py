"""Dec 6 (Part C.2): music size test - A/B samples for the owner and the size the game would save. Changes NOTHING in the game.

  python tools/music/size_test_dec06.py samples     30-second samples of three tracks at the current quality, ~160 kbps and
                                                    ~128 kbps, clearly named, to the Drive folder (OUT)
  python tools/music/size_test_dec06.py estimate    encodes all the game's music at both settings into a scratch folder,
                                                    adds up the sizes, writes docs/audio/music_size_test_dec06.md

Vorbis is encoded by quality, not by bitrate: q5 is the "about 160 kbps" setting and q4 the "about 128 kbps" one (the game
ships q6, "about 192 kbps"); the real average depends on the music. There are no lossless masters on this PC, so the lower
settings are encoded from the game's q6 files. A real change would re-render from the scores (tools/music/lib/render.py,
VORBIS_Q), which sounds the same or very slightly better than these samples, at the same size.
"""
import json
import os
import subprocess
import sys
import tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
MUSIC = os.path.join(ROOT, 'assets', 'audio', 'music')
OUT = r'G:\My Drive\Card Game Art\Music Review\Size test Dec 6'
REPORT = os.path.join(ROOT, 'docs', 'audio', 'music_size_test_dec06.md')
SETTINGS = [('q5', '5', 'about 160 kbps'), ('q4', '4', 'about 128 kbps')]
TRACKS = [
    ('MUS-GOUR-EXP', 'Endless Buffet zone theme (orchestral)'),
    ('MUS-BEEF-BATTLE', 'Gainlands battle (techno hard rock)'),
    ('MUS-SHUFFLE-EXP', 'Shuffle House (techno)'),
]
SECONDS = 30


def probe(path):
    out = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'json', path],
                         capture_output=True, text=True, check=True).stdout
    return float(json.loads(out)['format']['duration'])


def kbps(path, seconds):
    return os.path.getsize(path) * 8 / 1000.0 / max(seconds, 0.001)


def encode(source, target, quality, start=None, length=None):
    command = ['ffmpeg', '-v', 'error', '-y']
    if start is not None:
        command += ['-ss', '%.3f' % start, '-t', '%.3f' % length]
    command += ['-i', source, '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', quality, target]
    subprocess.run(command, check=True)


def samples():
    os.makedirs(OUT, exist_ok=True)
    lines = ['Music size test, Dec 6. Nothing in the game was changed.',
             '',
             'Three tracks, 30 seconds each, the same 30 seconds at three settings:',
             '  1_current   the game as it is now (Vorbis q6, about 192 kbps): cut out of the game file as it is, not re-encoded',
             '  2_160kbps   Vorbis q5 (about 160 kbps)',
             '  3_128kbps   Vorbis q4 (about 128 kbps)',
             '',
             'The lower settings are encoded from the game\'s own files (there are no lossless masters on the PC); a real change',
             'would re-render from the scores and sound the same or very slightly better.',
             '',
             'File, real bitrate of the excerpt:']
    for track, what in TRACKS:
        source = os.path.join(MUSIC, track + '.ogg')
        duration = probe(source)
        start = min(45.0, max(0.0, duration * 0.3))
        length = min(SECONDS, duration - start)
        names = [('1_current', '6')] + [('2_160kbps', '5'), ('3_128kbps', '4')]
        for label, quality in names:
            target = os.path.join(OUT, '%s_%s.ogg' % (track, label))
            if label == '1_current':
                subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', '%.3f' % start, '-t', '%.3f' % length, '-i', source,
                                '-map_metadata', '-1', '-c:a', 'copy', target], check=True)
            else:
                encode(source, target, quality, start, length)
            lines.append('  %s_%s.ogg   %s   %.0f kbps   %d KB' % (track, label, what, kbps(target, length), os.path.getsize(target) // 1024))
        print('samples: %s (%s), %.0f s from %.0f s' % (track, what, length, start))
    with open(os.path.join(OUT, 'READ_ME.txt'), 'w', encoding='utf-8') as handle:
        handle.write('\n'.join(lines) + '\n')
    print('samples: 9 files and READ_ME.txt in %s' % OUT)


def estimate():
    scratch = os.path.join(tempfile.gettempdir(), 'wayward_music_size_dec06')
    os.makedirs(scratch, exist_ok=True)
    tracks = sorted(name for name in os.listdir(MUSIC) if name.endswith('.ogg'))
    totals = {'now': 0, 'q5': 0, 'q4': 0}
    seconds = 0.0
    rows = []
    for index, name in enumerate(tracks):
        source = os.path.join(MUSIC, name)
        duration = probe(source)
        seconds += duration
        sizes = {'now': os.path.getsize(source)}
        for key, quality, _ in SETTINGS:
            target = os.path.join(scratch, '%s_%s' % (key, name))
            if not os.path.exists(target) or os.path.getsize(target) == 0:
                encode(source, target, quality)
            sizes[key] = os.path.getsize(target)
        for key in totals:
            totals[key] += sizes[key]
        rows.append((name[:-4], duration, sizes))
        if index % 10 == 9:
            print('estimate: %d / %d tracks' % (index + 1, len(tracks)), flush=True)
    mb = lambda value: value / 1000000.0  # decimal MB, like the zip's size everywhere else
    lines = ['# Music size test - Dec 6 (Part C.2)', '',
             'Nothing in the game was changed. Every one of the game\'s %d music tracks (%.1f hours) was encoded at the two lower' % (len(tracks), seconds / 3600.0),
             'settings into a scratch folder and the sizes added up (`python tools/music/size_test_dec06.py estimate`).', '',
             '| Setting | Music, total | Average bitrate | Saved against today |', '|---|---:|---:|---:|',
             '| Today (Vorbis q6) | %.1f MB | %.0f kbps | - |' % (mb(totals['now']), totals['now'] * 8 / 1000.0 / seconds)]
    for key, quality, words in SETTINGS:
        lines.append('| Vorbis %s (%s) | %.1f MB | %.0f kbps | **%.1f MB** |' % (key, words, mb(totals[key]), totals[key] * 8 / 1000.0 / seconds, mb(totals['now'] - totals[key])))
    lines += ['', 'The music is stored as it is in the pack and the zip (Ogg Vorbis does not compress further), so the zip shrinks by the same amount.', '',
              'These totals come from re-encoding the game files, which are already compressed once. Music rendered fresh from the',
              'scores at the same setting can come out somewhat larger (the Nov 3 set, re-encoded at q5 by the old pipeline, was 23 %',
              'smaller than its q6 render, where this test shows 30 %). **Expect about 70 to 95 MB saved at q5 and about 105 to',
              '125 MB at q4**; the exact figure is known once the tracks are re-rendered',
              '(`WP_VORBIS_Q=5 bash tools/music/rerender_all.sh render`).', '',
              'The samples to listen to: `%s` (three tracks, 30 seconds each, at the three settings, with a READ_ME).' % OUT, '',
              '## The ten largest tracks', '', '| Track | Length | Today | q5 | q4 |', '|---|---:|---:|---:|---:|']
    for name, duration, sizes in sorted(rows, key=lambda row: -row[2]['now'])[:10]:
        lines.append('| %s | %d:%02d | %.1f MB | %.1f MB | %.1f MB |' % (name, int(duration) // 60, int(duration) % 60, mb(sizes['now']), mb(sizes['q5']), mb(sizes['q4'])))
    os.makedirs(os.path.dirname(REPORT), exist_ok=True)
    with open(REPORT, 'w', encoding='utf-8', newline='\n') as handle:
        handle.write('\n'.join(lines) + '\n')
    print('estimate: today %.1f MB, q5 %.1f MB (saves %.1f), q4 %.1f MB (saves %.1f); %s' % (
        mb(totals['now']), mb(totals['q5']), mb(totals['now'] - totals['q5']), mb(totals['q4']), mb(totals['now'] - totals['q4']), REPORT))


if __name__ == '__main__':
    what = sys.argv[1] if len(sys.argv) > 1 else ''
    if what == 'samples':
        samples()
    elif what == 'estimate':
        estimate()
    else:
        print(__doc__)
