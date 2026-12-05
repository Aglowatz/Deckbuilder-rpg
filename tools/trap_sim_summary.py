#!/usr/bin/env python3
"""Dec 5 (Part A): one table from the trap sims' batches (docs/design/sim/dec05/traps_<batch>_<before|after>.md, written by
tools/run_trap_sims.sh). Reads the ROW lines of every batch and prints markdown: trap-heavy decks in the main game, trap-heavy
drafted decks, and the key traps by themselves, each before and after the tuning pass, with the size of the sample.

    python tools/trap_sim_summary.py            prints the tables
    python tools/trap_sim_summary.py --write    also writes docs/design/sim/dec05/summary.md
"""
import glob
import io
import math
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
FOLDER = os.path.join(ROOT, 'docs', 'design', 'sim', 'dec05')
PATHS = ['beefcake', 'gourmand', 'necrocrat', 'refusemancer']


def rows():
    found = {}
    for path in sorted(glob.glob(os.path.join(FOLDER, 'traps_*_*.md'))):
        tag = os.path.basename(path)[:-3].rsplit('_', 1)[1]
        for line in io.open(path, encoding='utf-8'):
            m = re.match(r'ROW (\w+) (\S+) without=(\d+)/(\d+) with=(\d+)/(\d+)(.*)', line.strip())
            if m:
                extra = dict(re.findall(r'(\w+)=(\d+)', m.group(7)))
                found[(m.group(1), m.group(2), tag)] = {'a': (int(m.group(3)), int(m.group(4))), 'b': (int(m.group(5)), int(m.group(6))),
                                                       'extra': {k: int(v) for k, v in extra.items()}}
    return found


def pct(pair):
    return '%d %%' % round(100.0 * pair[0] / pair[1]) if pair[1] else '-'


def rate(pair):
    return 100.0 * pair[0] / pair[1] if pair[1] else 0.0


def margin(pair):
    """Half-width of a rough 95 % interval, in points."""
    if not pair[1]:
        return 0
    p = pair[0] / pair[1]
    return round(196.0 * math.sqrt(max(p * (1.0 - p), 0.04) / pair[1]))


def add(total, pair):
    return (total[0] + pair[0], total[1] + pair[1])


def section(found, kind, keys, title, plain_words, trap_words, name=lambda key: key.capitalize()):
    out = ['**%s**' % title, '',
           '| | %s (before) | %s (before) | Gap before | %s (after) | %s (after) | Gap after | Games each |' % (plain_words, trap_words, plain_words, trap_words),
           '|---|---:|---:|---:|---:|---:|---:|---:|']
    totals = {'before': [(0, 0), (0, 0)], 'after': [(0, 0), (0, 0)]}
    for key in keys:
        cells = []
        games = 0
        for tag in ('before', 'after'):
            row = found.get((kind, key, tag))
            if row is None:
                cells += ['-', '-']
                continue
            cells += [pct(row['a']), pct(row['b'])]
            games = row['b'][1]
            totals[tag][0] = add(totals[tag][0], row['a'])
            totals[tag][1] = add(totals[tag][1], row['b'])
        before = found.get((kind, key, 'before'))
        after = found.get((kind, key, 'after'))
        # the gap: what the traps did to the deck in that run (the trap deck's win rate minus its plain twin's, same seeds)
        gap_before = '%+d' % round(rate(before['b']) - rate(before['a'])) if before else '-'
        gap_after = '%+d' % round(rate(after['b']) - rate(after['a'])) if after else '-'
        out.append('| %s | %s | %s | %s | %s | %s | %s | %d |' % (name(key), cells[0], cells[1], gap_before, cells[2], cells[3], gap_after, games))
    b, a = totals['before'], totals['after']
    gap_before = '%+d' % round(rate(b[1]) - rate(b[0])) if b[1][1] else '-'
    gap_after = '%+d' % round(rate(a[1]) - rate(a[0])) if a[1][1] else '-'
    out.append('| **All** | **%s** | **%s** | **%s** | **%s** | **%s** | **%s** | %d (about +/-%d points on each rate) |'
               % (pct(b[0]), pct(b[1]), gap_before, pct(a[0]), pct(a[1]), gap_after, max(a[1][1], b[1][1]), margin(a[1] if a[1][1] else b[1])))
    return '\n'.join(out), totals


def main():
    found = rows()
    names = {}
    for path in glob.glob(os.path.join(FOLDER, 'traps_cards_*.md')):
        for line in io.open(path, encoding='utf-8'):
            m = re.match(r'\| (.+?) \(`([A-Z0-9\-]+)`\) \|', line)
            if m:
                names[m.group(2)] = m.group(1)
    cards = sorted({key for (kind, key, _tag) in found if kind == 'card'})
    parts = []
    text, _ = section(found, 'heavy', PATHS, 'Trap-heavy decks against standard decks (the main game\'s reference decks at level 14; eight traps in place of the deck\'s spells)',
                      'Standard deck', 'Trap-heavy deck')
    parts.append(text)
    text, _ = section(found, 'draftheavy', PATHS, 'Draft trap picks (a Classic Draft deck with its six weakest picks swapped for traps of its Path, against the draft\'s three rivals)',
                      'As drafted', 'With six traps')
    parts.append(text)
    text, _ = section(found, 'card', cards, 'Single traps (three copies in place of a drafted deck\'s three weakest picks)', 'Without it', 'With three copies',
                      lambda key: '%s (`%s`)' % (names.get(key, key), key))
    parts.append(text)
    result = '\n\n'.join(parts) + '\n'
    print(result)
    if '--write' in sys.argv:
        io.open(os.path.join(FOLDER, 'summary.md'), 'w', encoding='utf-8', newline='\n').write(
            '# The trap sims, before and after the Dec 5 tuning pass\n\nWritten by `python tools/trap_sim_summary.py --write` from the batches of `tools/run_trap_sims.sh`.\n\n' + result)


if __name__ == '__main__':
    main()
