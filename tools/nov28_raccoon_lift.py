#!/usr/bin/env python3
"""Nov 28 (Part D.3): the Raccoon's (R-27) draft lift before and after the eat fix, on the same batches with the same seeds.
Uses the Nov 26 night audit's measure (tools/nov26n_draft_report.py): the games-weighted mean of (win rate of decks holding the card - the win
rate of the same config's decks without it). Also the Refusemancer win rates per batch and the Possum Prowler (R-08) for comparison.
    python tools/nov28_raccoon_lift.py [--before=docs/design/sim/nov26n/raw] [--after=docs/design/sim/nov28/raw]
"""
import collections, glob, io, json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def arg(name, fallback):
    for raw in sys.argv[1:]:
        if raw.startswith('--%s=' % name):
            return raw.split('=', 1)[1]
    return fallback


def load(folder, names):
    drafts = []
    for name in names:
        path = os.path.join(ROOT, folder, name + '.json')
        if not os.path.exists(path):
            continue
        data = json.load(io.open(path, encoding='utf-8'))
        for d in data['drafts']:
            d['_file'] = name
            drafts.append(d)
    return drafts


def pct(w, g):
    return 100.0 * w / g if g else 0.0


def lift(drafts, card):
    config = collections.defaultdict(lambda: [0, 0])
    for d in drafts:
        config[(d['mode'], d['paths'])][0] += d['wins']
        config[(d['mode'], d['paths'])][1] += d['games']
    holding = [d for d in drafts if card in d['deck']]
    per = collections.defaultdict(lambda: [0, 0])
    for d in holding:
        per[(d['mode'], d['paths'])][0] += d['wins']
        per[(d['mode'], d['paths'])][1] += d['games']
    total = 0.0
    weight = 0
    for key, (w, g) in per.items():
        cw, cg = config[key]
        ow, og = cw - w, cg - g
        if og <= 0 or g <= 0:
            continue
        total += (pct(w, g) - pct(ow, og)) * g
        weight += g
    wins = sum(d['wins'] for d in holding)
    games = sum(d['games'] for d in holding)
    return len(holding), pct(wins, games), (total / weight if weight else 0.0)


def main():
    after_dir = arg('after', 'docs/design/sim/nov28/raw')
    names = sorted(os.path.splitext(os.path.basename(p))[0] for p in glob.glob(os.path.join(ROOT, after_dir, '*.json')))
    before = load(arg('before', 'docs/design/sim/nov26n/raw'), names)
    after = load(after_dir, names)
    print('# The Raccoon\'s draft lift, before and after the eat fix (Nov 28)')
    print('')
    print('Batches (the same configs and seeds, 8 drafts x 1 game per rival): %s.' % ', '.join(names))
    print('')
    print('| Card | Before: decks | win rate | lift | After: decks | win rate | lift |')
    print('|---|---:|---:|---:|---:|---:|---:|')
    for card, label in [('R-27', 'Raccoon'), ('R-08', 'Possum Prowler'), ('R-03', 'Landfill Ox'), ('R-28', 'Poo-uid')]:
        b = lift(before, card)
        a = lift(after, card)
        print('| %s (%s) | %d | %.0f %% | **%+.1f** | %d | %.0f %% | **%+.1f** |' % (label, card, b[0], b[1], b[2], a[0], a[1], a[2]))
    print('')
    print('| Batch | Before: fights won | After |')
    print('|---|---:|---:|')
    for name in names:
        bw = sum(d['wins'] for d in before if d['_file'] == name); bg = sum(d['games'] for d in before if d['_file'] == name)
        aw = sum(d['wins'] for d in after if d['_file'] == name); ag = sum(d['games'] for d in after if d['_file'] == name)
        print('| %s | %d/%d (%.0f %%) | %d/%d (%.0f %%) |' % (name, bw, bg, pct(bw, bg), aw, ag, pct(aw, ag)))
    same = sum(1 for b in before for a in after if b['_file'] == a['_file'] and b['config'] == a['config'] and b['deck'] == a['deck'])
    print('')
    print('Drafts with the identical deck in both runs (the same seed drafted the same cards): %d of %d.' % (same, len(after)))


main()
