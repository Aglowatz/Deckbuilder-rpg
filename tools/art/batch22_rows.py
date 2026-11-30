"""Batch 22 (Nov 29 night, Part A): appends the sheet rows the importers need (the Buffet's candy sky, the Capital's cracked
mirror, the clean draft baize) and marks docs/art/batch22.csv "In Game" with each row's Approved file. NPC-OCTAVIA-FULL was
not made and stays Optional. Idempotent.    python tools/art/batch22_rows.py"""
import csv
import io
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
B22 = 'See docs/art/batch22.csv (Batch 22, Nov 29).'
ZONE_ROWS = {
    'buffet': ['BUFF-SKY-CANDY,"Candy afternoon sky",Sky / backdrop,BACKDROP,"%s","4096x1024 PNG (wraps left to right)","Zone sky",2,Approved' % B22],
    'capital': ['CAP-PROP-CRACKED-MIRROR,"The Cracked Mirror",Prop,CUTOUT,"%s","1024x1536 PNG, transparent","The way into the Shattered Gallery, at the top of Grave Row",2,Approved' % B22],
}
UI_ROWS = ['UI-DRAFT-BG-CLEAN,Draft pick table (baize, no card places),Screen pieces,"Behind the offered cards on the draft pick screen; each card draws its own place","1536x864 PNG","%s",,Approved' % B22]
# the card importer's folder is Approved/ (the sheet called it Approved_Cards)
FOLDER = [('BUFF-', 'Approved_ZoneKits/Buffet'), ('CAP-', 'Approved_ZoneKits/Capital'), ('UI-', 'Approved_UI'), ('', 'Approved')]
NOT_MADE = ['NPC-OCTAVIA-FULL']


def append(path, rows):
    text = io.open(path, encoding='utf-8', newline='').read()
    have = {line.split(',', 1)[0] for line in text.splitlines()}
    new = [r for r in rows if r.split(',', 1)[0] not in have]
    if new:
        if not text.endswith('\n'):
            text += '\n'
        text += '\n'.join(new) + '\n'
        io.open(path, 'w', encoding='utf-8', newline='').write(text)
    print('%s: +%d' % (os.path.relpath(path, ROOT), len(new)))


def main():
    source = os.path.join(ROOT, 'data', 'source')
    for zone, rows in ZONE_ROWS.items():
        append(os.path.join(source, '%s_kit.csv' % zone), rows)
    append(os.path.join(source, 'ui_art_kit.csv.csv'), UI_ROWS)
    path = os.path.join(ROOT, 'docs', 'art', 'batch22.csv')
    rows = [row for row in csv.reader(io.open(path, encoding='utf-8', newline='')) if row]
    done = 0
    for row in rows[1:]:
        if row[0] in NOT_MADE:
            continue
        folder = next(folder for prefix, folder in FOLDER if row[0].startswith(prefix))
        row[2] = '%s/%s.png' % (folder, row[0])
        row[6] = 'In Game (Batch 22, imported Nov 29)'
        done += 1
    out = io.StringIO()
    csv.writer(out, lineterminator='\n').writerows(rows)
    io.open(path, 'w', encoding='utf-8', newline='').write(out.getvalue())
    print('batch22.csv: %d rows, %d in game' % (len(rows) - 1, done))


if __name__ == '__main__':
    main()
