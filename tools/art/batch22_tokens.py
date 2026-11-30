"""Batch 22 (Nov 29 night, Part A): the five tokens that wore borrowed art get their own pictures - the Tea Sprout, the Painted
Pony and the Pit Boss of Octavia's puzzle tables, the Overgrown Scarecrow's Crow (its grey tint goes) and the Hive's Mutant Bee.
Edits the rule files as text, line by line, so nothing else in them moves. Idempotent.
    python tools/art/batch22_tokens.py"""
import io
import json
import os
import re

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
FILES = ['data/encounters/modifiers.json', 'data/encounters/encounter_scripts.json']
ART = {'Tea Sprout': 'TOK-TEASPROUT', 'Painted Pony': 'TOK-PAINTEDPONY', 'Pit Boss': 'TOK-PITBOSS', 'Crow': 'TOK-CROW', 'Mutant Bee': 'TOK-MUTANTBEE'}
NO_TINT = ['Crow']


def block(lines, index):
    """The first and last line of the JSON object the line `index` sits in (by indentation)."""
    indent = len(lines[index]) - len(lines[index].lstrip('\t'))
    start = index
    while not (lines[start].rstrip('\r\n').endswith('{') and len(lines[start]) - len(lines[start].lstrip('\t')) == indent - 1):
        start -= 1
    end = index
    while not (lines[end].lstrip('\t').startswith('}') and len(lines[end]) - len(lines[end].lstrip('\t')) == indent - 1):
        end += 1
    return start, end


def main():
    for name in FILES:
        path = os.path.join(ROOT, name)
        lines = io.open(path, encoding='utf-8', newline='').read().split('\n')
        changed = 0
        index = 0
        while index < len(lines):
            found = re.match(r'^(\t+)"token_name": "([^"]+)",?(\r?)$', lines[index])
            if not found or found.group(2) not in ART:
                index += 1
                continue
            tabs, token, cr = found.group(1), found.group(2), found.group(3)
            want = '%s"token_art": "res://assets/art/cards/%s.webp",%s' % (tabs, ART[token], cr)
            start, end = block(lines, index)
            art = [i for i in range(start, end) if lines[i].startswith(tabs + '"token_art"')]
            if art:
                tail = '' if lines[art[0]].rstrip('\r').endswith(',') else None
                new = want if tail == '' else want.replace('",' + cr, '"' + cr)
                if lines[art[0]] != new:
                    lines[art[0]] = new
                    changed += 1
            else:
                if not lines[index].rstrip('\r').endswith(','):
                    lines[index] = lines[index].rstrip('\r') + ',' + cr
                    want = want.replace('",' + cr, '"' + cr)
                lines.insert(index + 1, want)
                changed += 1
                end += 1
            if token in NO_TINT:
                for i in range(start, end):
                    if lines[i].startswith(tabs + '"token_tint"'):
                        del lines[i]
                        changed += 1
                        break
            index += 1
        text = '\n'.join(lines)
        json.loads(text)
        io.open(path, 'w', encoding='utf-8', newline='').write(text)
        print('%s: %d lines changed' % (name, changed))


if __name__ == '__main__':
    main()
