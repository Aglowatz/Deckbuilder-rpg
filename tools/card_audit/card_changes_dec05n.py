#!/usr/bin/env python3
"""Dec 5 night (Part A3): Farm-to-Table Chef eats its Garbage, like Gym Rat (the owner's answer 3 to "Dec 5").
The card sheet's CSV, the card script and the audit's expectation. Idempotent.

    python tools/card_audit/card_changes_dec05n.py            apply
    python tools/card_audit/card_changes_dec05n.py --table    print the Google Sheet cell (no writing)
then
    bash tools/import_cards.sh --stamp ; bash tools/import_cards.sh --write
"""
import csv
import glob
import io
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..')
SHEET = os.path.join(ROOT, 'data', 'source', 'card_list.csv')
SCRIPTS = os.path.join(ROOT, 'data', 'scripts')

# id: (old text, new text, old script line, new script line, the audit's cases)
CHANGES = {
    'GR-01': ('Exhaust, use a Garbage: create an Ingredient.', 'Exhaust, eat garbage: create an Ingredient.',
              'act | exhaust, use(garbage) => create(ingredient)', 'act | exhaust, eat => create(ingredient)',
              [{'do': ['play', 'nextturn', 'act 0', '= res me garbage -1', '= res me ingredient +1', '= exhinfra me 1', '= exh SELF']},
               {'name': 'no Garbage: it cannot', 'setup': ['res me garbage 0'], 'do': ['play', 'nextturn', 'noact 0']}]),
}


def main():
    rows = list(csv.reader(io.open(SHEET, encoding='utf-8-sig', newline='')))
    if '--table' in sys.argv:
        print('| Card | Row | Cell | New value |\n|---|---:|---|---|')
        for index, row in enumerate(rows):
            if len(row) > 14 and row[14] in CHANGES:
                print('| %s (`%s`) | %d | F%d (Card Text/Effect) | %s |' % (row[2], row[14], index + 1, index + 1, CHANGES[row[14]][1]))
        return
    cells = 0
    for row in rows:
        if len(row) <= 14 or row[14] not in CHANGES:
            continue
        old_text, new_text = CHANGES[row[14]][0], CHANGES[row[14]][1]
        if row[5] != new_text:
            if row[5] != old_text:
                raise SystemExit('%s: the sheet\'s text is %r, neither the old nor the new wording' % (row[14], row[5]))
            row[5] = new_text
            cells += 1
    out = io.StringIO()
    csv.writer(out, lineterminator='\n').writerows(rows)
    io.open(SHEET, 'w', encoding='utf-8', newline='').write(out.getvalue())
    scripted = 0
    for path in sorted(glob.glob(os.path.join(SCRIPTS, '*.txt'))):
        raw = io.open(path, encoding='utf-8', newline='').read()
        crlf = '\r\n' in raw
        lines = raw.replace('\r\n', '\n').split('\n')
        current = ''
        touched = False
        for index, line in enumerate(lines):
            header = re.match(r'^== (\S+) ', line)
            if header:
                current = header.group(1)
                continue
            if current in CHANGES and line == CHANGES[current][2]:
                lines[index] = CHANGES[current][3]
                touched = True
                scripted += 1
        if touched:
            text = '\n'.join(lines)
            io.open(path, 'w', encoding='utf-8', newline='').write(text.replace('\n', '\r\n') if crlf else text)
    expected = 0
    for path in sorted(glob.glob(os.path.join(HERE, 'expected', '*.json'))):
        raw = io.open(path, encoding='utf-8', newline='').read()
        text = raw
        for cid, change in CHANGES.items():
            found = re.compile(r'\t"%s": \{.*?\}(?=,\n\t"|\n\})' % re.escape(cid), re.S).search(text)
            if not found:
                continue
            old = json.loads(found.group(0).split(': ', 1)[1])
            old['cases'] = change[4]
            text = text[:found.start()] + '\t%s: %s' % (json.dumps(cid), json.dumps(old, ensure_ascii=False)) + text[found.end():]
        if text != raw:
            json.loads(text)
            io.open(path, 'w', encoding='utf-8', newline='').write(text)
            expected += 1
    print('sheet: %d cells changed; scripts: %d lines changed; expectation files: %d' % (cells, scripted, expected))


if __name__ == '__main__':
    main()
