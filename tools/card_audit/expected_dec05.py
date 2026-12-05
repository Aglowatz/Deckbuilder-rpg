#!/usr/bin/env python3
"""Dec 5 (Parts A and B): the card audit's expectations for the cards whose text changed (tools/card_audit/card_changes_dec05.py),
rewritten from the NEW text. Each entry replaces the card's whole entry in tools/card_audit/expected/*.json (found by its id);
everything else in the files is left as it is. Idempotent.
    python tools/card_audit/expected_dec05.py
The board (card_audit.gd): mine M1 2/2, M2 3/3, M3 5/5; theirs E1 2/2, E2 3/3, E3 4/6."""
import glob
import io
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))


def one(do, name='', setup=None):
    case = {}
    if name:
        case['name'] = name
    if setup:
        case['setup'] = setup
    case['do'] = do
    return case


NEW = {
    # ---- Refusemancer
    'R-14': [one(['play', 'endturn', 'oppattack E3', '= dmg E3 4', '= hp me -4', '= self refuse me']),
             one(['play', 'endturn', 'oppattack E2', '= dead E2', '= hp me +0'], 'a 3/3 attacker dies of it')],
    'R-15': [one(['play', 'endturn', 'oppattack E3', '= dead E3', '= dmg M3 4', '= atk M3 6', '= dmg M1 0', '= hp me +0', '= self refuse me', 'endturn', '= atk M3 5'])],
    'R-16': [one(['play', 'endturn', 'oppplay tool as OT', '= dead OT', '= res me garbage +2', '= self refuse me']),
             one(['play', 'endturn', 'oppplay wonder as OW', '= dead OW', '= res me garbage +2'], 'a Wonder too'),
             one(['play', 'endturn', 'oppplay unit 1/1 as OU1', '= alive OU1', '= self trap me'], 'not a unit')],
    'R-24': [one(['play', 'endturn', 'kill M1', '= inhand M1 me', '= res me garbage +2', '= self refuse me'])],
    # ---- Gourmand
    'G-17': [one(['play', 'endturn', 'oppattack E3', '= inhand E3 opp', '= hp me +0', '= res me ingredient +1', '= self refuse me'])],
    'G-24': [one(['play', 'endturn', 'oppplay unit 2/2 as N1', '= inhand N1 opp', '= res me ingredient +2', '= self refuse me'])],
    # ---- Necrocrat
    'N-11': [one(['play', 'endturn', 'oppplay unit 4/4 c4 as N1', '= hp opp -3', '= res me redtape +1', '= self refuse me', '= onfield N1 opp']),
             one(['play', 'endturn', 'oppplay unit 2/2 c3 as N1', '= hp opp +0', '= res me redtape +0', '= self trap me'], 'a 3-cost card does not spring it')],
    'N-12': [one(['play', 'endturn', 'oppplay unit 2/2 as N1', '= exh N1', '= res me redtape +1', '= self refuse me', 'endturn', 'endturn', '= exh N1', 'endturn', 'endturn', '= ready N1'])],
    'N-36': [one(['play', 'endturn', 'oppplay unit 1/1 as A1', '= hp opp +0', '= self trap me', 'oppplay unit 1/1 as A2', '= hp opp -3', '= res me redtape +1', '= self refuse me'])],
    # ---- Two Paths
    'GR-05': [one(['play', 'endturn', 'oppplay wonder as OW', '= dead OW', '= res me ingredient +2', '= self refuse me']),
              one(['play', 'endturn', 'oppplay tool as OT', '= dead OT', '= res me ingredient +2', '= self refuse me'], 'a Tool too'),
              one(['play', 'endturn', 'oppplay unit 1/1 as OU1', '= alive OU1', '= self trap me'], 'not a unit')],
    'GR-06': [one(['play', 'endturn', 'kill M1', '= res me garbage +2', '= res me ingredient +2', '= self refuse me'])],
    'GR-14': [one(['play', 'endturn', 'oppattack E3', '= stat E3 1/1', '= res me garbage +1', '= res me ingredient +1', '= self refuse me'])],
    'GN-05': [one(['play', 'endturn', 'oppplay unit 3/2 as N1', '= dead N1', '= res me ingredient +1', '= self refuse me']),
              one(['play', 'endturn', 'oppplay unit 2/4 as N1', '= dead N1', '= self refuse me'], 'defense 4 too'),
              one(['play', 'endturn', 'oppplay unit 2/5 as N1', '= alive N1', '= self trap me'], 'defense 5: it stays set')],
    'GB-04': [one(['play', 'endturn', 'oppattack E1', '= stat M1 4/4', '= stat M3 7/7', '= res me ingredient +1', '= self refuse me', 'endturn', '= stat M1 2/2'])],
    'NR-06': [one(['play', 'endturn', 'oppattack E1', '= tok me T-02 +4', '= self refuse me'])],
    'NR-07': [one(['play', 'endturn', 'oppplay card C-22 as OC', '= hp opp -3', '= res me garbage +2', '= self refuse me']),
              one(['play', 'endturn', 'oppplay infra N', '= res opp redtape +1', '= hp opp +0', '= res me garbage +0', '= intrap SELF'], 'a resource is not a token: it stays set'),
              one(['play', 'endturn', 'oppplay card N-17 XU2', '= res opp contract +1', '= hp opp -3', '= res me garbage +2', '= self refuse me'], 'a Contract is a token: it springs')],
    'NR-08': [one(['play', 'endturn', 'kill E1', '= tok me T-02 +2', '= res me garbage +1', '= self refuse me'])],
    'BR-07': [one(['play', 'endturn', 'oppattack E3', '= dead E3', '= dmg M3 4', '= atk M3 8', '= hp me +0', '= self refuse me', 'endturn', '= atk M3 5', '= alive M3'])],
    'BR-08': [one(['play', 'endturn', 'ans M3', 'kill M1', '= buffs M3 3', '= stat M3 8/8', '= self refuse me'])],
    'BR-09': [one(['play', 'endturn', 'oppplay unit 2/4 as N1', '= dead N1', '= self refuse me']),
              one(['play', 'endturn', 'oppplay unit 2/7 as N1', '= dmg N1 6', '= alive N1'], 'a 7-defense unit lives, with 6 damage')],
    'BR-15': [one(['play', 'endturn', 'oppattack E1 E3', '= dead E1', '= dead E3', '= dmg E2 0', '= hp me +0', '= self refuse me'])],
    # ---- Three Paths
    'GRB-01': [one(['play', 'endturn', 'oppattack E3', '= atk E3 0', '= hp me +0', '= res me ingredient +1', '= res me garbage +1', '= res me iron +1', '= self refuse me', 'endturn', '= atk E3 4'])],
    'GRN-02': [one(['play', 'endturn', 'oppplay unit 5/5 as N1', '= stat N1 1/1', '= self refuse me', 'endturn', 'endturn', '= stat N1 1/1']),
               one(['play', 'endturn', 'oppplay unit 4/4 as N1', '= dead N1'], 'a 4/4 dies of it')],
    'GRN-06': [one(['play', 'endturn', 'kill M1', '= res me ingredient +1', '= inrefuse M1 me', '= self refuse me', 'endturn', '= onfield M1 me', '= buffs M1 2', '= stat M1 4/4'])],
    # ---- Pathless
    'C-16': [one(['play', 'endturn', 'oppattack E3', '= hp me -1', '= stat E3 1/6', '= self refuse me', 'endturn', '= stat E3 4/6'])],
    'C-18': [one(['play', 'endturn', 'hit me 3', '= hp me 10', '= self refuse me'], '', ['hp me 8']),
             one(['play', 'endturn', 'hit me 2', '= hp me 6', '= self trap me'], '6 HP does not spring it', ['hp me 8'])],
    # ---- Part B
    'C-33': [one(['play', 'nextturn', '= oneunit 4'])],
    'BR-01': [one(['play', 'nextturn', 'act 0', '= res me garbage -1', '= res me iron +1', '= exhinfra me 1', '= exh SELF']),
              one(['play', 'nextturn', 'noact 0'], 'no Garbage: it cannot', ['res me garbage 0'])],
}


def main():
    left = dict(NEW)
    for path in sorted(glob.glob(os.path.join(HERE, 'expected', '*.json'))):
        raw = io.open(path, encoding='utf-8', newline='').read()
        text = raw
        for cid in list(left.keys()):
            pattern = re.compile(r'\t"%s": \{.*?\}(?=,\n\t"|\n\})' % re.escape(cid), re.S)
            found = pattern.search(text)
            if not found:
                continue
            old = json.loads(found.group(0).split(': ', 1)[1])
            old['cases'] = left.pop(cid)
            text = text[:found.start()] + '\t%s: %s' % (json.dumps(cid), json.dumps(old, ensure_ascii=False)) + text[found.end():]
        if text != raw:
            json.loads(text)  # still valid
            io.open(path, 'w', encoding='utf-8', newline='').write(text)
            print('updated', os.path.basename(path))
    if left:
        raise SystemExit('no entry found for: %s' % ', '.join(left))


if __name__ == '__main__':
    main()
