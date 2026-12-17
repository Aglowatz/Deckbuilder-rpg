"""Batch 24 (Dec 17 day, Part A): the nine approved pictures of Pending Review/Batch 24 go to their Approved folders on the
Drive (COPIES: the Pending Review files stay where they are; a different same-named file already in an Approved folder moves to
Superseded/Batch 24 replaced/ first: the old STORY-CLENCH-THRONE and LOAD-GAINLANDS), the sheets that list them are marked, and
the two sprite sheets are cut:

  - AGNES-SPRITE-GHOST (front, three-quarter front, side looking left, back) -> _art_inbox/batch24_sprites/SPR-AGNES_GHOST-<FRAME>.png
    (FRONT_IDLE, FRONTSIDE_IDLE, SIDE_IDLE, BACK_IDLE and FRONT_TALK = the front view, the frames of her living set plus the
    three-quarter view), each on the sheet's full height so the NPC importer keeps one scale and baseline;
  - CAP-WHEEL-RUNNER (four side-view run frames looking left) -> assets/art/world_test/sprites/WHEEL_RUNNER/SIDE_WALK1-4.png and
    SIDE_IDLE.png on one canvas, the sheet's own ground line and scale kept (the flight frame stays off the ground), the head
    and chest held on one column; the set is written into the sprite manifest with one direction (the game mirrors it).

    python tools/art/batch24_import.py            copy, rows, cut
    python tools/art/batch24_import.py --check    only report
    python tools/art/batch24_import.py --finish   after the importers: Agnes's height in the manifest, the CSV marks
then the importers, one at a time (tools/art/batch24_import.sh runs all of it).
"""
import csv
import filecmp
import io
import json
import os
import shutil
import sys

import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
DRIVE = 'G:/My Drive/Card Game Art'
SOURCE = DRIVE + '/Pending Review/Batch 24'
OLD = DRIVE + '/Superseded/Batch 24 replaced'
FOLDER = {
    'NPC-AGNES-GHOST': 'Approved_Characters',
    'AGNES-SPRITE-GHOST': 'Approved_Sprites',
    'CAP-WHEEL-RUNNER': 'Approved_Sprites',
    'STORY-GRAVESIDE': 'Approved_KeyArt',
    'STORY-CLENCH-THRONE': 'Approved_KeyArt',
    'LOAD-GAINLANDS': 'Approved_KeyArt',
    'UI-PACK-LOCKED-P': 'Approved_UI',
    'BUFF-NPC-OLD-MEATLOAF-BROKEN': 'Approved_ZoneKits/Buffet',
    'BUFF-NPC-OLD-MEATLOAF-MENDED': 'Approved_ZoneKits/Buffet',
}
IN_GAME = {
    'NPC-AGNES-GHOST': 'assets/art/portraits/NPC-AGNES-GHOST.webp',
    'AGNES-SPRITE-GHOST': 'assets/art/world_test/sprites/AGNES_GHOST/',
    'CAP-WHEEL-RUNNER': 'assets/art/world_test/sprites/WHEEL_RUNNER/',
    'STORY-GRAVESIDE': 'assets/art/keyart/STORY-GRAVESIDE.webp',
    'STORY-CLENCH-THRONE': 'assets/art/keyart/STORY-CLENCH-THRONE.webp',
    'LOAD-GAINLANDS': 'assets/art/keyart/LOAD-GAINLANDS.webp',
    'UI-PACK-LOCKED-P': 'assets/art/ui/UI-PACK-LOCKED-P.webp',
    'BUFF-NPC-OLD-MEATLOAF-BROKEN': 'assets/art/zone_kits/buffet/BUFF-NPC-OLD-MEATLOAF-BROKEN.webp',
    'BUFF-NPC-OLD-MEATLOAF-MENDED': 'assets/art/zone_kits/buffet/BUFF-NPC-OLD-MEATLOAF-MENDED.webp',
}
SPRITES = os.path.join(ROOT, 'assets', 'art', 'world_test', 'sprites')
MANIFEST = os.path.join(SPRITES, 'manifest.json')
INBOX = os.path.join(ROOT, '_art_inbox', 'batch24_sprites')
REQUESTS = os.path.join(ROOT, 'docs', 'art_requests', 'batch24.csv')
ALPHA_MIN = 24
STATUS = 'imported (Dec 17): in the game'
# Agnes: the living set's height beside the hero (data/source: 0.9); the ghost is the same lady.
AGNES_REL_HEIGHT = 0.9
RUNNER_FIG_H = 440
RUNNER_BOTTOM_PAD = 16
RUNNER_TOP_PAD = 24


def runs_of(alpha):
    columns = (alpha >= ALPHA_MIN).sum(axis=0) > 0
    runs, start = [], None
    for x, on in enumerate(columns):
        if on and start is None:
            start = x
        if not on and start is not None:
            runs.append([start, x])
            start = None
    if start is not None:
        runs.append([start, len(columns)])
    runs = [run for run in runs if run[1] - run[0] > 4]
    while len(runs) > 4:
        gaps = [runs[i + 1][0] - runs[i][1] for i in range(len(runs) - 1)]
        i = gaps.index(min(gaps))
        runs[i] = [runs[i][0], runs[i + 1][1]]
        del runs[i + 1]
    assert len(runs) == 4, 'expected four figures, found %d' % len(runs)
    return runs


def clean(image):
    data = np.asarray(image.convert('RGBA')).copy()
    data[data[..., 3] < 6] = 0
    return Image.fromarray(data, 'RGBA')


def cut_agnes():
    sheet = clean(Image.open(SOURCE + '/AGNES-SPRITE-GHOST.png'))
    runs = runs_of(np.asarray(sheet)[..., 3])
    os.makedirs(INBOX, exist_ok=True)
    names = ['FRONT_IDLE', 'FRONTSIDE_IDLE', 'SIDE_IDLE', 'BACK_IDLE']
    for (x0, x1), name in zip(runs, names):
        pad = 8
        frame = sheet.crop((max(0, x0 - pad), 0, min(sheet.size[0], x1 + pad), sheet.size[1]))
        frame.save(os.path.join(INBOX, 'SPR-AGNES_GHOST-%s.png' % name))
        if name == 'FRONT_IDLE':
            frame.save(os.path.join(INBOX, 'SPR-AGNES_GHOST-FRONT_TALK.png'))
    print('Agnes: 5 frames in _art_inbox/batch24_sprites (columns %s)' % runs)


def cut_runner():
    sheet = clean(Image.open(SOURCE + '/CAP-WHEEL-RUNNER.png'))
    alpha = np.asarray(sheet)[..., 3]
    runs = runs_of(alpha)
    boxes = []
    for x0, x1 in runs:
        rows = np.where((alpha[:, x0:x1] >= ALPHA_MIN).sum(axis=1) > 0)[0]
        boxes.append((x0, int(rows.min()), x1, int(rows.max()) + 1))
    ground = max(box[3] for box in boxes)
    # the standing height: the frames with a foot on the ground, head to ground
    standing = sorted(ground - box[1] for box in boxes if ground - box[3] < 12)
    scale = RUNNER_FIG_H / float(standing[len(standing) // 2])
    parts = []
    half = 0.0
    top = 0
    for box in boxes:
        crop = sheet.crop(box)
        size = (max(1, round(crop.size[0] * scale)), max(1, round(crop.size[1] * scale)))
        small = crop.resize(size, Image.LANCZOS)
        a = np.asarray(small)[..., 3].astype(float)
        upper = a[:int(size[1] * 0.4)]
        xs = np.arange(size[0])
        middle = float((upper.sum(axis=0) * xs).sum() / max(1.0, upper.sum()))
        lift = round((ground - box[3]) * scale)
        parts.append((small, middle, lift))
        half = max(half, middle, size[0] - middle)
        top = max(top, size[1] + lift)
    canvas_w = int(np.ceil((half * 2 + 24) / 8.0)) * 8
    canvas_h = int(np.ceil((top + RUNNER_TOP_PAD + RUNNER_BOTTOM_PAD) / 8.0)) * 8
    out = os.path.join(SPRITES, 'WHEEL_RUNNER')
    os.makedirs(out, exist_ok=True)
    frames = []
    for n, (small, middle, lift) in enumerate(parts, 1):
        canvas = Image.new('RGBA', (canvas_w, canvas_h), (0, 0, 0, 0))
        canvas.alpha_composite(small, (round(canvas_w / 2.0 - middle), canvas_h - RUNNER_BOTTOM_PAD - lift - small.size[1]))
        canvas.save(os.path.join(out, 'SIDE_WALK%d.png' % n))
        frames.append('SIDE_WALK%d' % n)
        if n == 1:
            canvas.save(os.path.join(out, 'SIDE_IDLE.png'))
            frames.append('SIDE_IDLE')
    text = io.open(MANIFEST, encoding='utf-8', newline='').read()
    data = json.loads(text)
    data['WHEEL_RUNNER'] = {'bottom_pad': RUNNER_BOTTOM_PAD, 'canvas': [canvas_w, canvas_h], 'dirs': ['SIDE'], 'fig_h': RUNNER_FIG_H,
                            'frames': sorted(frames), 'has_talk': False, 'rel_height': 1.0, 'walk_dirs': ['SIDE']}
    write_manifest(text, data)
    print('wheel runner: 4 run frames + SIDE_IDLE, canvas %dx%d, scale %.3f, lifts %s' % (canvas_w, canvas_h, scale, [p[2] for p in parts]))


def write_manifest(text, data):
    newline = '\r\n' if '\r\n' in text else '\n'
    out = json.dumps(data, indent='\t', ensure_ascii=False).replace('\n', newline)
    if text.endswith(newline):
        out += newline
    io.open(MANIFEST, 'w', encoding='utf-8', newline='').write(out)


def mark_sheet(path, ids, column_from_end=1):
    """Status "Needed" -> "Approved" on the rows of `ids` (the last column of the kit sheets)."""
    full = os.path.join(ROOT, path)
    text = io.open(full, encoding='utf-8', newline='').read()
    newline = '\r\n' if '\r\n' in text else '\n'
    lines = text.split(newline)
    changed = 0
    for i, line in enumerate(lines):
        if line.split(',', 1)[0] in ids and line.endswith(',Needed'):
            lines[i] = line[:-len('Needed')] + 'Approved'
            changed += 1
    if changed:
        io.open(full, 'w', encoding='utf-8', newline='').write(newline.join(lines))
    print('%s: %d rows marked Approved' % (path, changed))


def request_rows():
    text = io.open(REQUESTS, encoding='utf-8-sig', newline='').read()
    return [row for row in csv.reader(io.StringIO(text)) if row]


def mark_requests():
    rows = request_rows()
    head = rows[0]
    if 'Status' not in head:
        head.extend(['Status', 'Approved file', 'In the game'])
    width = len(head)
    ids = [row[0] for row in rows[1:]]
    if 'LOAD-GAINLANDS' not in ids:
        rows.append(['LOAD-GAINLANDS', 'The Gainlands loading screen, redone once more: the hamsters and their wheels drawn right (not asked for in this sheet; it arrived with Batch 24).',
                     'See docs/art/batch23.csv, row LOAD-GAINLANDS (the full prompt is there).', '1536x864 PNG (16:9), full bleed', 'the LOAD-GAINLANDS of Batch 23'])
    for row in rows[1:]:
        del row[5:]
        row.extend([STATUS, '%s/%s.png' % (FOLDER[row[0]], row[0]), IN_GAME[row[0]]])
        assert len(row) == width
    out = io.StringIO()
    csv.writer(out, lineterminator='\n', quoting=csv.QUOTE_ALL).writerows(rows)
    io.open(REQUESTS, 'w', encoding='utf-8-sig', newline='').write(out.getvalue())
    print('docs/art_requests/batch24.csv: %d rows marked imported' % (len(rows) - 1))
    # the older list (docs/art/batch24.csv): its two rows are in the game too
    path = os.path.join(ROOT, 'docs', 'art', 'batch24.csv')
    old = [row for row in csv.reader(io.open(path, encoding='utf-8', newline='')) if row]
    for row in old[1:]:
        row[6] = 'In Game (Batch 24, imported Dec 17)'
    out = io.StringIO()
    csv.writer(out, lineterminator='\n').writerows(old)
    io.open(path, 'w', encoding='utf-8', newline='').write(out.getvalue())


def finish():
    text = io.open(MANIFEST, encoding='utf-8', newline='').read()
    data = json.loads(text)
    assert 'AGNES_GHOST' in data, 'the NPC importer has not written AGNES_GHOST yet'
    data['AGNES_GHOST']['rel_height'] = AGNES_REL_HEIGHT
    write_manifest(text, data)
    print('manifest: AGNES_GHOST at %.2f of the hero' % AGNES_REL_HEIGHT)
    mark_requests()


def check():
    bad = 0
    for stem, folder in sorted(FOLDER.items()):
        source = '%s/%s.png' % (SOURCE, stem)
        target = '%s/%s/%s.png' % (DRIVE, folder, stem)
        if not os.path.exists(source):
            print('NOT in Pending Review any more:', stem)
            bad += 1
        elif not os.path.exists(target) or not filecmp.cmp(source, target, shallow=False):
            print('NOT in its Approved folder:', stem)
            bad += 1
        place = os.path.join(ROOT, IN_GAME[stem])
        if not os.path.exists(place) or (os.path.isdir(place) and not os.listdir(place)):
            print('not in the game:', stem, IN_GAME[stem])
            bad += 1
    rows = request_rows()
    for row in rows[1:]:
        if len(row) < 6 or not row[5].startswith('imported'):
            print('not marked imported:', row[0])
            bad += 1
    if len(rows) - 1 != len(FOLDER):
        print('the request sheet has %d rows, not %d' % (len(rows) - 1, len(FOLDER)))
        bad += 1
    print('batch 24: %d pictures, %d problems' % (len(FOLDER), bad))
    return bad


def main():
    if '--check' in sys.argv:
        sys.exit(1 if check() else 0)
    if '--finish' in sys.argv:
        finish()
        return
    copied, same, replaced = [], 0, []
    for stem, folder in sorted(FOLDER.items()):
        source = '%s/%s.png' % (SOURCE, stem)
        target = '%s/%s/%s.png' % (DRIVE, folder, stem)
        if os.path.exists(target):
            if filecmp.cmp(source, target, shallow=False):
                same += 1
                continue
            os.makedirs(OLD, exist_ok=True)
            shutil.move(target, OLD + '/' + stem + '.png')
            replaced.append(stem)
        shutil.copy2(source, target)
        copied.append('%s -> %s' % (stem, folder))
    print('copied %d, already there %d, replaced %s' % (len(copied), same, replaced))
    for line in copied:
        print('  ' + line)
    mark_sheet('data/source/ui_art_kit.csv.csv', {'UI-PACK-LOCKED-P'})
    mark_sheet('data/source/buffet_kit.csv', {'BUFF-NPC-OLD-MEATLOAF-BROKEN', 'BUFF-NPC-OLD-MEATLOAF-MENDED'})
    cut_agnes()
    cut_runner()


if __name__ == '__main__':
    main()
