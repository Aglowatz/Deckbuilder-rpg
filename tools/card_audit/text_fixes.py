#!/usr/bin/env python3
"""The card audit's wording fixes (Nov 29 night, Part C.4), in the card sheet's CSV. No number, cost or effect changes.
  - Requisition Form (N-18): "Draw 2 cards." -> "Draw two cards." (every other card writes the number in words).
  - Membership Cancellation (NB-06): "Destroy target tool or wonder." -> "Destroy target Tool or Wonder." (the card types keep
    their capital on every other card).
  - Recipe for Disaster (GB-09): "...divided as you choose among any number of target units." The player chooses the targets
    (up to four) and the game divides the damage, finishing off what it can first; the text now says so.
Idempotent.    python tools/card_audit/text_fixes.py   then   bash tools/import_cards.sh --stamp ; bash tools/import_cards.sh --write
"""
import csv
import io
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
SHEET = os.path.join(ROOT, 'data', 'source', 'card_list.csv')
TEXTS = {
    'N-18': ('Draw 2 cards.', 'Draw two cards.'),
    'NB-06': ('Destroy target tool or wonder.', 'Destroy target Tool or Wonder.'),
    'GB-09': ('deal 4 damage divided as you choose among any number of target units.',
              'deal 4 damage divided among up to four target units. It finishes off what it can first.'),
}


def main():
    rows = list(csv.reader(io.open(SHEET, encoding='utf-8-sig', newline='')))
    changed = 0
    for row in rows:
        if len(row) <= 14:
            continue
        cid = row[14]
        if cid in TEXTS and TEXTS[cid][0] in row[5]:
            row[5] = row[5].replace(TEXTS[cid][0], TEXTS[cid][1])
            changed += 1
        elif cid in TEXTS and TEXTS[cid][1] not in row[5]:
            raise SystemExit('%s: neither the old nor the new wording is in the sheet: %r' % (cid, row[5]))
    out = io.StringIO()
    csv.writer(out, lineterminator='\n').writerows(rows)
    io.open(SHEET, 'w', encoding='utf-8', newline='').write(out.getvalue())
    print('changed %d card texts' % changed)


if __name__ == '__main__':
    main()
