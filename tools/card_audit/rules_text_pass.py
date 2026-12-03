#!/usr/bin/env python3
"""Dec 3 (Part B.2): every encounter rule's panel text against its own numbers (data/encounters/modifiers.json).
For each rule: the numbers of its kind (atk, def, count, amount, every, turns) must be said in its text, as a digit or in words;
a keyword or resource the rule names must be named; a rule on the player's side must speak to "you".
    python tools/card_audit/rules_text_pass.py [--all]        prints the rules with a finding (or every rule with --all)
Findings listed in ACCEPTED were read by hand and are fine as written (the reason is beside each)."""
import io
import json
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
WORDS = {0: ['no ', 'never', 'nothing'], 1: ['one', 'a ', 'an ', 'once', 'each turn', 'every turn', 'first', 'single', 'another', 'extra card', 'an extra'],
         2: ['two', 'twice', 'second', 'other turn', 'a pair', 'both'], 3: ['three', 'third'], 4: ['four', 'fourth'], 5: ['five', 'fifth'],
         6: ['six'], 7: ['seven'], 8: ['eight'], 9: ['nine'], 10: ['ten']}
RESOURCES = {'iron': 'iron', 'redtape': 'red tape', 'red_tape': 'red tape', 'ingredient': 'ingredient', 'garbage': 'garbage', 'contract': 'contract'}
NUMBER_FIELDS = {
    'stat': ['atk', 'def'], 'starting_resources': ['count'], 'timed_summon': ['every', 'count'], 'starting_tokens': ['count'],
    'start_of_turn_damage': ['amount'], 'start_of_turn_heal': ['amount'], 'first_turn_draw': ['count'], 'keyword_stat': ['atk'],
    'first_card_cost': ['amount'], 'extra_draws': ['count'], 'opening_hand': ['count'], 'cost_change': ['amount'], 'max_plays': ['count'],
    'starting_infrastructure': ['count'], 'retaliate': ['amount'], 'ally_death_drain': ['amount'], 'start_of_turn_resources': ['count'],
    'hp_gain_bonus': ['amount'], 'token_stats': ['atk', 'def'], 'start_of_turn_buff': ['atk', 'def'], 'start_of_turn_damage_units': ['amount'],
    'max_hp': ['amount'], 'max_traps': ['amount'], 'resource_bonus': ['count'], 'setup_turns': ['turns'],
}
DEFAULTS = {'count': 1, 'amount': 1, 'every': 2, 'atk': 0, 'def': 0}
# key|rule name -> why the finding is fine
ACCEPTED = {
    'The Old Kingdom Automaton|Old Kingdom Engine': 'four rules share one line, "one of each resource": the four resources are named by "each"',
    'Rot Tunnel Horror|Bad Air': '"No one can use Garbage in this fight": the rule binds both sides, so it does not single out "you"',
    'arena:deckpuzzle_last_ride|Round and Round': '"at the start of each of her turns" is every 1 turn',
}


def says(text, value):
    low = text.lower()
    n = abs(int(value))
    if re.search(r'(?<![\d/])[+-]?%d(?![\d])' % n, text):
        return True
    return any(word in low for word in WORDS.get(n, []))


def findings(key, rule):
    kind = rule.get('kind', '')
    text = rule.get('text', '')
    low = text.lower()
    out = []
    if not rule.get('name'):
        out.append('no name')
    if not text:
        out.append('no text')
    if not rule.get('icon'):
        out.append('no icon of its own (the crossed swords stand in)')
    for field in NUMBER_FIELDS.get(kind, []):
        value = rule.get(field, DEFAULTS.get(field, 1))
        if kind in ('stat', 'token_stats', 'start_of_turn_buff') and int(value) == 0:
            continue
        if not says(text, value):
            out.append('%s = %s is not said in the text' % (field, value))
    if kind == 'stat' and int(rule.get('atk', 0)) != 0 and int(rule.get('def', 0)) != 0:
        both = '%+d/%+d' % (int(rule['atk']), int(rule['def']))
        if both not in text and not (says(text, rule['atk']) and says(text, rule['def'])):
            out.append('%s is not said' % both)
    if 'keyword' in rule and str(rule['keyword']).replace('_', ' ').lower() not in low.replace('-', ' '):
        out.append('the keyword %s is not named' % rule['keyword'])
    if 'resource' in rule and RESOURCES.get(str(rule['resource']).lower(), str(rule['resource']).lower()) not in low:
        out.append('the resource %s is not named' % rule['resource'])
    if rule.get('side') == 'player' and not re.search(r'\byou(r)?\b', low):
        out.append("a rule on the player's side that never says 'you'")
    if kind == 'timed_summon' and 'turn' not in low:
        out.append('a timed summon whose text names no turn')
    return out


def main():
    data = json.load(io.open(os.path.join(ROOT, 'data', 'encounters', 'modifiers.json'), encoding='utf-8'))
    show_all = '--all' in sys.argv
    rules = 0
    flagged = 0
    accepted = 0
    for key, entries in data.items():
        if key.startswith('_'):
            continue
        for rule in entries:
            rules += 1
            found = findings(key, rule)
            tag = '%s|%s' % (key, rule.get('name', ''))
            if found and tag in ACCEPTED:
                accepted += 1
                found = []
            if found:
                flagged += 1
            if found or show_all:
                fields = {k: v for k, v in rule.items() if k not in ('name', 'text', 'icon', 'nov26')}
                print('%s | %s | %s\n    "%s"%s' % (key, rule.get('name', ''), json.dumps(fields), rule.get('text', ''), ''.join('\n    -> ' + f for f in found)))
    print('rules text pass: %d rules in %d sets, %d with a finding, %d read and accepted' % (rules, len(data) - 1, flagged, accepted))
    return 1 if flagged else 0


if __name__ == '__main__':
    sys.exit(main())
