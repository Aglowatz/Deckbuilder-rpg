#!/usr/bin/env python3
"""Dec 5 (Parts A and B): the trap tuning pass, Unstable Rift and Gym Rat, in the card sheet's CSV and the card scripts.

The owner's rule: a trap can be played around, so it does noticeably more than a spell of its cost; a 4-cost trap essentially
kills a unit when it springs. CHANGES lists every changed card: its old and new casting cost, its old and new rules text, and
its old and new script line. Idempotent (a card already changed is left alone; a card that is neither old nor new stops the run).

    python tools/card_audit/card_changes_dec05.py            apply to data/source/card_list.csv and data/scripts/*.txt
    python tools/card_audit/card_changes_dec05.py --table    print the markdown table and the Google Sheet cells (no writing)
then
    bash tools/import_cards.sh --stamp ; bash tools/import_cards.sh --write
"""
import csv
import glob
import io
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
SHEET = os.path.join(ROOT, 'data', 'source', 'card_list.csv')
SCRIPTS = os.path.join(ROOT, 'data', 'scripts')

ATT = 'When an opposing unit attacks, '
# id: (old cost, new cost, old text, new text, old script line, new script line, why)   None = unchanged
CHANGES = {
    # ---- Refusemancer
    'R-13': ('2(R)', '1(R)', None, None, None, None, 'one Infrastructure for 3 was a spell\'s rate'),
    'R-14': (None, None, ATT + 'deal 2 damage to it.', ATT + 'deal 4 damage to it.',
             'trap(attacks:opp) => damage(trig,2)', 'trap(attacks:opp) => damage(trig,4)', 'a 2-cost spell deals 3'),
    'R-15': (None, None, ATT + 'the unit you control with the highest attack brawls it.',
             ATT + 'the unit you control with the highest attack gets +1/+1 until the end of the enemy\'s turn, then brawls it.',
             'trap(attacks:opp) => brawl(top_atk(unit.mine),trig)',
             'trap(attacks:opp) => pump(top_atk(unit.mine),1,1,eot); brawl(top_atk(unit.mine),trig)', 'it needs a unit of yours and often traded evenly'),
    'R-16': ('2(R)', '1(R)', 'When your opponent plays a Tool or Wonder, destroy it and create a Garbage.',
             'When your opponent plays a Tool or Wonder, destroy it and create two Garbage.',
             'trap(plays:opp:tool|wonder) => destroy(trig); create(garbage)', 'trap(plays:opp:tool|wonder) => destroy(trig); create(garbage,2)',
             'narrow: the 3-cost spell destroys any Tool or Wonder on the table'),
    'R-24': (None, None, 'When a unit you control dies, return it to your hand and create a Garbage.',
             'When a unit you control dies, return it to your hand and create two Garbage.',
             'trap(unit_dies:mine) => to_hand(trig); create(garbage)', 'trap(unit_dies:mine) => to_hand(trig); create(garbage,2)',
             'Permission to Die - Denied puts the unit back on the table for the same cost'),
    'R-31': ('3(R)(R)', '1(R)(R)', None, None, None, None, 'an Epic that waits for the opponent to play a Tool or Wonder: 5 was never worth holding'),
    # ---- Gourmand
    'G-17': ('2(G)', '1(G)', ATT + 'send it back to its owner\'s hand.', ATT + 'send it back to its owner\'s hand and create an Ingredient.',
             'trap(attacks:opp) => send_back(trig)', 'trap(attacks:opp) => send_back(trig); create(ingredient)',
             'the 3-cost spell sends back any unit, at once'),
    'G-24': (None, None, 'When an opposing unit enters, send it back to its owner\'s hand and create an Ingredient.',
             'When an opposing unit enters, send it back to its owner\'s hand and create two Ingredients.',
             'trap(unit_enters:opp) => send_back(trig); create(ingredient)', 'trap(unit_enters:opp) => send_back(trig); create(ingredient,2)',
             'the unit comes straight back next turn'),
    # ---- Necrocrat
    'N-11': (None, None, 'When your opponent plays a card that costs 4 or more, they lose 2 HP.',
             'When your opponent plays a card that costs 4 or more, they lose 3 HP and you create a Red Tape.',
             'trap(plays:opp:cost>=4) => lose(opp,2)', 'trap(plays:opp:cost>=4) => lose(opp,3); create(redtape)', '2 HP for a card that may never spring'),
    'N-12': (None, None, 'When an opposing unit enters, exhaust it. It doesn\'t refresh during its controller\'s next turn.',
             'When an opposing unit enters, exhaust it. It doesn\'t refresh during its controller\'s next turn. Create a Red Tape.',
             'trap(unit_enters:opp) => exhaust(trig); no_refresh(trig)', 'trap(unit_enters:opp) => exhaust(trig); no_refresh(trig); create(redtape)',
             'a delay, not an answer: it comes with a Red Tape now'),
    'N-36': (None, None, 'When your opponent plays their second card in a turn, they lose 2 HP and you create a Red Tape.',
             'When your opponent plays their second card in a turn, they lose 3 HP and you create a Red Tape.',
             'trap(plays:opp) ? played(opp)==2 => lose(opp,2); create(redtape)', 'trap(plays:opp) ? played(opp)==2 => lose(opp,3); create(redtape)',
             'in line with Late Fee'),
    # ---- Two Paths
    'GR-05': ('1(G)(R)', '(G)(R)', 'When your opponent plays a Wonder, destroy it and create two Ingredients.',
              'When your opponent plays a Tool or Wonder, destroy it and create two Ingredients.',
              'trap(plays:opp:wonder) => destroy(trig); create(ingredient,2)', 'trap(plays:opp:tool|wonder) => destroy(trig); create(ingredient,2)',
              'Wonders only, at 3: the narrowest trap in the game'),
    'GR-06': (None, None, 'When a unit you control dies, create a Garbage and an Ingredient.',
              'When a unit you control dies, create two Garbage and two Ingredients.',
              'trap(unit_dies:mine) => create(garbage); create(ingredient)', 'trap(unit_dies:mine) => create(garbage,2); create(ingredient,2)',
              'two resources for a card and a dead unit'),
    'GR-14': ('2(G)(R)', '1(G)(R)', ATT + 'Plate it and create a Garbage.', ATT + 'Plate it and create a Garbage and an Ingredient.',
              'trap(attacks:opp) => plate(trig); create(garbage)', 'trap(attacks:opp) => plate(trig); create(garbage); create(ingredient)',
              'an Epic at 4 that did little more than Dinner Is Served at 2'),
    'GN-05': (None, None, 'When an opposing unit with defense 2 or less enters, destroy it and create an Ingredient.',
              'When an opposing unit with defense 4 or less enters, destroy it and create an Ingredient.',
              'trap(unit_enters:opp:def<=2) => destroy(trig); create(ingredient)', 'trap(unit_enters:opp:def<=4) => destroy(trig); create(ingredient)',
              'Garbage Pit destroys any unit for the same cost'),
    'GB-04': (None, None, ATT + 'units you control get +1/+2 until the end of the enemy\'s turn. Create an Ingredient.',
              ATT + 'units you control get +2/+2 until the end of the enemy\'s turn. Create an Ingredient.',
              'trap(attacks:opp) => pump(all(unit.mine),1,2,eot); create(ingredient)', 'trap(attacks:opp) => pump(all(unit.mine),2,2,eot); create(ingredient)',
              'your blockers should win the fight it starts'),
    'NR-06': (None, None, ATT + 'create three 1/1 Rat tokens.', ATT + 'create four 1/1 Rat tokens.',
              'trap(attacks:opp) => create(T-02,3)', 'trap(attacks:opp) => create(T-02,4)', 'three 1/1 for 3 is a spell\'s rate'),
    'NR-07': ('1(N)(R)', '(N)(R)', 'When your opponent creates a token, they lose 1 HP and you create a Garbage.',
              'When your opponent creates a token, they lose 3 HP and you create two Garbage.',
              'trap(creates_token:opp) => lose(opp,1); create(garbage)', 'trap(creates_token:opp) => lose(opp,3); create(garbage,2)',
              'since Dec 3 it springs on unit tokens and Contracts only: rare, so it pays more'),
    'NR-08': ('1(N)(R)', '(N)(R)', 'When an opposing unit dies, create a 1/1 Rat token and a Garbage.',
              'When an opposing unit dies, create two 1/1 Rat tokens and a Garbage.',
              'trap(unit_dies:opp) => create(T-02); create(garbage)', 'trap(unit_dies:opp) => create(T-02,2); create(garbage)',
              'a 1/1 and a Garbage for 3'),
    'NB-11': ('1(N)(B)', '(N)(B)', None, None, None, None, 'it needs your own unit to die first'),
    'BR-07': (None, None, ATT + 'the unit you control with the highest attack gets +2/+0 until the end of the enemy\'s turn, then brawls it.',
              ATT + 'the unit you control with the highest attack gets +3/+3 until the end of the enemy\'s turn, then brawls it.',
              'trap(attacks:opp) => pump(top_atk(unit.mine),2,0,eot); brawl(top_atk(unit.mine),trig)',
              'trap(attacks:opp) => pump(top_atk(unit.mine),3,3,eot); brawl(top_atk(unit.mine),trig)', 'your unit should survive the brawl it wins'),
    'BR-08': (None, None, 'When a unit you control dies, put two buffs on target unit you control.',
              'When a unit you control dies, put three buffs on target unit you control.',
              'trap(unit_dies:mine) t=unit.mine => buff(t,2)', 'trap(unit_dies:mine) t=unit.mine => buff(t,3)', 'it needs a death and a second unit'),
    'BR-09': (None, None, 'When an opposing unit enters, deal 3 damage to it.', 'When an opposing unit enters, deal 6 damage to it.',
              'trap(unit_enters:opp) => damage(trig,3)', 'trap(unit_enters:opp) => damage(trig,6)', 'the owner\'s example: a 4-cost trap kills what it catches'),
    'BR-15': (None, None, ATT + 'deal 4 damage to each attacking unit.', ATT + 'deal 6 damage to each attacking unit.',
              'trap(attacks:opp) => damage(all(unit.attacking),4)', 'trap(attacks:opp) => damage(all(unit.attacking),6)',
              'an Epic at 5: Bomb in the Pack deals 4 to every enemy unit at once, attacking or not'),
    # ---- Three Paths
    'GRB-01': ('1(G)(R)(B)', '(G)(R)(B)', ATT + 'it gets -3/-0 until the end of the enemy\'s turn. Create an Ingredient, a Garbage, and an Iron.',
               ATT + 'it gets -4/-0 until the end of the enemy\'s turn. Create an Ingredient, a Garbage, and an Iron.',
               'trap(attacks:opp) => pump(trig,-3,0,eot); create(ingredient); create(garbage); create(iron)',
               'trap(attacks:opp) => pump(trig,-4,0,eot); create(ingredient); create(garbage); create(iron)', 'it kills nothing: it is a 3-cost card now'),
    'GRN-02': (None, None, 'When an opposing unit enters, it gets -2/-2 permanently.', 'When an opposing unit enters, it gets -4/-4 permanently.',
               'trap(unit_enters:opp) => pump(trig,-2,-2,perm)', 'trap(unit_enters:opp) => pump(trig,-4,-4,perm)', 'a 4-cost trap kills what it catches'),
    'GRN-06': ('2(G)(R)(N)', '1(G)(R)(N)', 'When a unit you control dies, Reinstate it at the start of your next turn and create an Ingredient.',
               'When a unit you control dies, Reinstate it at the start of your next turn with two buffs, and create an Ingredient.',
               'trap(unit_dies:mine) => delay_start_next_turn({reinstate(trig)}); create(ingredient)',
               'trap(unit_dies:mine) => delay_start_next_turn({reinstate(trig); buff(trig,2)}); create(ingredient)',
               'an Epic at 5 that did less than Permission to Die - Denied at 2'),
    'NBR-01': ('1(N)(B)(R)', '(N)(B)(R)', None, None, None, None, 'narrow, like Recycling Day'),
    # ---- Pathless (kept modest: every deck can run them)
    'C-16': (None, None, ATT + 'it gets -2/-0 until the end of the enemy\'s turn.', ATT + 'it gets -3/-0 until the end of the enemy\'s turn.',
             'trap(attacks:opp) => pump(trig,-2,0,eot)', 'trap(attacks:opp) => pump(trig,-3,0,eot)', 'a Red Tape does -2/-0 for 1 energy'),
    'C-18': (None, None, 'When your HP drops to 5 or less, gain 4 HP.', 'When your HP drops to 5 or less, gain 5 HP.',
             'trap(hp_drops:mine:le=5) => gain(me,4)', 'trap(hp_drops:mine:le=5) => gain(me,5)', 'one more HP: still a cushion, not a second life'),
}
# Part B (not traps)
OTHER = {
    'C-33': (None, None, 'At the start of your turn, deal 2 damage to a random unit.', 'At the start of your turn, deal 4 damage to a random unit.',
             'sot => damage(rand(unit),2)', 'sot => damage(rand(unit),4)', 'the owner: it should reward a deck with few units'),
    'BR-01': (None, None, 'Exhaust, use a Garbage: create an Iron.', 'Exhaust, eat garbage: create an Iron.',
              'act | exhaust, use(garbage) => create(iron)', 'act | exhaust, eat => create(iron)', 'the owner: the game\'s term is "eat"'),
}
# The traps that were looked at and left alone, with the reason (for the table).
KEPT = {
    'R-12': 'destroys any unit that enters, for 3, and pays Garbage: already the model for the others',
    'R-32': 'Legendary; it saves you from a lethal hit (kept on Dec 3)',
    'G-16': 'tuned on Nov 24 already (the owner cut its cost and kept "attack 3 or less")',
    'B-19': '5 damage for 3: already at the top of the scale',
    'N-25': 'a full Reinstate for 2',
    'GR-04': 'a 3/3 blocker out of nowhere for 2',
    'NR-13': 'destroys the attacker and brings it back as yours',
    'GRB-05': 'shuts the whole enemy board down for a turn and a half',
    'NBR-06': 'six bodies',
    'C-17': 'two blockers for 2 in any deck: a third would make it a must-play',
    'C-27': 'a plain "destroy" for 3 when you are behind, in any deck',
    'C-32': 'a copy of the attacker: it trades with it or better',
}


def cost_total(cost):
    return sum(int(x) for x in re.findall(r'\d+', cost)) + len(re.findall(r'\([A-Z]\)', cost))


def load_sheet():
    return list(csv.reader(io.open(SHEET, encoding='utf-8-sig', newline='')))


def table(rows):
    by_id = {row[14]: (index + 1, row) for index, row in enumerate(rows) if len(row) > 14 and row[14]}
    out = ['| Card | Paths | Cost | Text | Why |', '|---|---|---|---|---|']
    cells = ['| Card | Row | Cell | New value |', '|---|---:|---|---|']
    for group in (CHANGES, OTHER):
        for cid, (old_cost, new_cost, old_text, new_text, _old_script, _new_script, why) in group.items():
            line, row = by_id[cid]
            now_cost = row[3]
            cost_words = '%s (%d) -> **%s (%d)**' % (old_cost, cost_total(old_cost), new_cost, cost_total(new_cost)) if new_cost else '%s (%d)' % (now_cost, cost_total(now_cost))
            text_words = '%s -> **%s**' % (old_text, new_text) if new_text else '%s (unchanged)' % row[5].replace('\n', ' ')
            out.append('| %s (`%s`) | %s | %s | %s | %s |' % (row[2], cid, cid.split('-')[0], cost_words, text_words, why))
            if new_cost:
                cells.append('| %s (`%s`) | %d | D%d (Casting Cost) | `%s` |' % (row[2], cid, line, line, new_cost))
            if new_text:
                cells.append('| %s (`%s`) | %d | F%d (Card Text/Effect) | %s |' % (row[2], cid, line, line, new_text))
    kept = ['| Card | Cost | Text | Why it stays |', '|---|---|---|---|']
    for cid, why in KEPT.items():
        line, row = by_id[cid]
        kept.append('| %s (`%s`) | %s (%d) | %s | %s |' % (row[2], cid, row[3], cost_total(row[3]), row[5].replace('\n', ' '), why))
    return '\n'.join(out), '\n'.join(kept), '\n'.join(cells)


def main():
    rows = load_sheet()
    if '--table' in sys.argv:
        changed, kept, cells = table(rows)
        print(changed + '\n\n' + kept + '\n\n' + cells)
        return
    every = dict(CHANGES)
    every.update(OTHER)
    done = 0
    for row in rows:
        if len(row) <= 14 or row[14] not in every:
            continue
        old_cost, new_cost, old_text, new_text, _a, _b, _why = every[row[14]]
        if new_cost and row[3] != new_cost:
            if row[3] != old_cost:
                raise SystemExit('%s: the sheet\'s cost is %r, neither %r nor %r' % (row[14], row[3], old_cost, new_cost))
            row[3] = new_cost
            done += 1
        if new_text and row[5] != new_text:
            if row[5] != old_text:
                raise SystemExit('%s: the sheet\'s text is %r, neither the old nor the new wording' % (row[14], row[5]))
            row[5] = new_text
            done += 1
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
            if current in every and every[current][5]:
                old_line, new_line = every[current][4], every[current][5]
                if line == old_line:
                    lines[index] = new_line
                    touched = True
                    scripted += 1
                elif line.startswith('trap(') and line != new_line and current in CHANGES:
                    raise SystemExit('%s: its script line is %r, neither the old nor the new one' % (current, line))
        if touched:
            text = '\n'.join(lines)
            io.open(path, 'w', encoding='utf-8', newline='').write(text.replace('\n', '\r\n') if crlf else text)
    print('sheet: %d cells changed; scripts: %d lines changed' % (done, scripted))


if __name__ == '__main__':
    main()
