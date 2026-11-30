#!/usr/bin/env python3
"""The card audit's text pass (Nov 29 night, Part C.3): every card's rules text against the glossary's wording and the display
rules. Reads data/cards/*.tres and data/tokens/*.tres; prints the findings and writes _logs/card_audit/text_pass.json.
    python tools/card_audit/text_pass.py
What it checks:
  - keywords are written as the glossary writes them (Hustle, Sucker Punch...): only that spelling is drawn bold and gold on a
    card (`KeywordInfo.rules_bbcode`), so a lower-case keyword would be shown as plain text;
  - a card's own keywords open its text, each as its own sentence;
  - no word from another game (graveyard, discard, exile, tap, mana, life, sacrifice, counter...): the glossary has its own;
  - glossary verbs and nouns keep their capital (Reinstate, Shred, Bury, Peek, Plate, Refuse Pile, Tool, Wonder, Infrastructure,
    the four resources, Contract);
  - a duration is one of the four the game knows; a token is written "a 1/1 Rat token"; a sentence ends with a full stop;
  - numbers of cards drawn are written one way.
"""
import io
import json
import os
import re

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
KEYWORDS = ['Flying', 'Swat', 'Hustle', 'Wallflower', 'Bulldoze', 'Sucker Punch', 'One-Two Punch', 'Toxic', 'Nourish', 'Overtime', 'Elusive', 'Untouchable', 'Unbreakable']
KW_ENUM = ['Flying', 'Swat', 'Hustle', 'Wallflower', 'Bulldoze', 'Sucker Punch', 'Nourish', 'Overtime', 'One-Two Punch', 'Toxic', 'Elusive', 'Untouchable', 'Unbreakable']
FOREIGN = ['graveyard', 'discard', 'exile', 'untap', 'tapped', 'mana', 'library', 'creature', 'sacrifice', 'battlefield', 'scry', 'mill', 'haste', 'trample',
    'lifelink', 'deathtouch', 'vigilance', 'hexproof', 'indestructible', 'life', 'colorless', 'enchantment', 'artifact', 'sorcery', 'instant', 'counters']
CAPITAL = ['Reinstate', 'Shred', 'Bury', 'Peek', 'Refuse Pile', 'Infrastructure', 'Red Tape', 'Ingredient', 'Garbage', 'Contract', 'Processing', 'Fertilize']
TYPE_WORDS = ['Tool', 'Wonder']
DURATIONS = ['until the end of your turn', "until the end of the enemy's turn", 'until the start of your next turn', 'permanently', 'this turn']


def field(text, name, default=''):
    found = re.search(r'^%s = (.*)$' % re.escape(name), text, re.M)
    if not found:
        return default
    value = found.group(1)
    if not value.startswith('"'):
        return value
    out = []
    i = found.start(1) + 1
    while i < len(text):
        c = text[i]
        if c == '\\':
            out.append({'n': '\n', 't': '\t'}.get(text[i + 1], text[i + 1]))
            i += 2
            continue
        if c == '"':
            break
        out.append(c)
        i += 1
    return ''.join(out)


def cards():
    result = []
    for folder in ['data/cards', 'data/tokens']:
        for name in sorted(os.listdir(os.path.join(ROOT, folder))):
            if not name.endswith('.tres'):
                continue
            text = io.open(os.path.join(ROOT, folder, name), encoding='utf-8').read().replace('\r\n', '\n')
            keywords = [KW_ENUM[int(k)] for k in re.findall(r'\d+', field(text, 'keywords').split('(', 1)[-1])] if field(text, 'keywords') else []
            result.append({'id': field(text, 'id'), 'name': field(text, 'display_name'), 'text': field(text, 'rules_text'), 'kw': keywords, 'type': int(field(text, 'type', '1'))})
    return result


def check(card):
    notes = []
    text = card['text']
    if not text.strip():
        return notes
    low = text.lower()
    # keywords: only the glossary's spelling is highlighted
    for keyword in KEYWORDS:
        for found in re.finditer(r'(?<![A-Za-z])%s(?![A-Za-z])' % re.escape(keyword), text, re.I):
            if found.group(0) != keyword:
                notes.append('"%s" is written "%s": only "%s" is drawn as a keyword' % (keyword, found.group(0), keyword))
    # its own keywords open the text
    paragraphs = [p.strip() for p in text.split('\n') if p.strip()]
    opening = []
    for paragraph in paragraphs:
        parts = [p.strip() for p in paragraph.rstrip('.').split('.') if p.strip()]
        if parts and all(p in KEYWORDS for p in parts):
            opening += parts
    for keyword in card['kw']:
        if keyword not in opening:
            notes.append('it has %s, and the text does not give it as a sentence of its own ("%s.")' % (keyword, keyword))
    for keyword in opening:
        if keyword not in card['kw']:
            notes.append('the text opens with %s, and the card does not have it' % keyword)
    if card['kw'] and paragraphs:
        first = [p.strip() for p in paragraphs[0].rstrip('.').split('.') if p.strip()]
        team = paragraphs[0].split(':')[0] if ':' in paragraphs[0] else ''
        if not all(p in KEYWORDS for p in first) and not team and card['type'] == 1 and not paragraphs[0].startswith(('Starts on', 'As an additional cost')):
            notes.append('its keywords are not the first line')
    # words of other games
    for word in FOREIGN:
        if re.search(r'(?<![A-Za-z])%s(?![A-Za-z])' % word, low):
            notes.append('uses "%s": not a word of this game\'s glossary' % word)
    # glossary words keep their capital
    for word in CAPITAL:
        for found in re.finditer(r'(?<![A-Za-z])%s' % re.escape(word), text, re.I):
            if found.group(0)[0].islower():
                notes.append('"%s" is written without its capital ("%s")' % (word, found.group(0)))
    for word in TYPE_WORDS:
        if re.search(r'(?<![A-Za-z])%s(?![A-Za-z])' % word.lower(), text):
            notes.append('"%s" is written without its capital' % word)
    if re.search(r'(?<![A-Za-z])iron(?![A-Za-z])', text):
        notes.append('"Iron" is written without its capital')
    # durations
    for found in re.finditer(r'until [^.,;:]*', low):
        phrase = found.group(0).strip()
        if not any(phrase.startswith(d) for d in DURATIONS):
            notes.append('an unusual duration: "%s"' % phrase)
    # tokens: "a 1/1 Rat token"
    for found in re.finditer(r'(\d+/\d+) ([A-Z][A-Za-z\' -]*?) tokens?', text):
        pass
    for found in re.finditer(r'([A-Z][a-z]+(?: [A-Z][a-z]+)*) tokens? ', text):
        before = text[max(0, found.start() - 8):found.start()]
        if not re.search(r'\d+/\d+ $', before) and found.group(1) not in ('Golem', 'Rat', 'Zombie Temp', 'Clause', 'Schmuck', 'Snack') and 'token' in found.group(0):
            if not re.search(r'\d+/\d+ (?:[A-Z][a-z\']+ )*%s' % re.escape(found.group(1)), text):
                notes.append('a token named without its stats: "%s"' % found.group(0).strip())
    # punctuation
    for paragraph in paragraphs:
        if not paragraph.rstrip().endswith(('.', ')', '!', '?')):
            notes.append('a line does not end with a full stop: "...%s"' % paragraph[-28:])
    if '  ' in text.replace('\n', ' ').strip() and re.search(r'\S  +\S', text):
        notes.append('a double space')
    # numbers of cards
    if re.search(r'[Dd]raw \d+ cards?', text):
        notes.append('"%s": the other cards write the number in words ("Draw two cards")' % re.search(r'[Dd]raw \d+ cards?', text).group(0))
    return notes


def main():
    findings = {}
    for card in cards():
        notes = check(card)
        if notes:
            findings[card['id']] = {'name': card['name'], 'text': card['text'], 'notes': notes}
    out = os.path.join(ROOT, '_logs', 'card_audit')
    os.makedirs(out, exist_ok=True)
    io.open(os.path.join(out, 'text_pass.json'), 'w', encoding='utf-8', newline='\n').write(json.dumps(findings, indent='\t', ensure_ascii=False))
    for cid, row in findings.items():
        print('%s %s' % (cid, row['name']))
        for note in row['notes']:
            print('    ' + note)
    print('text pass: %d cards read, %d with a finding' % (len(cards()), len(findings)))


if __name__ == '__main__':
    main()
