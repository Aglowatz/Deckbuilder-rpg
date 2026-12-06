"""Dec 5 night (Part D2): the story and quest TEXT check - every player-facing string the game shows, searched for old names, leftover
words and typos. Read-only; prints findings by kind (a human decides what is wrong).

Sources: every dialogue line (node tools/export_dialogue.js -> the CSV given), every card (name, rules, flavour), every equipment
piece, item, feat, bestiary entry and loading tip, the glossary, and the quoted strings of every player-facing .gd under ui/, app/,
world/ and core/ (strings with a space in them: sentences, not ids).
    python tools/story_quest_check.py <all_lines.csv> [--md=<out.md>]
"""
import csv
import glob
import io
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')

# old names the owner named (Patchwork as the kingdom, Colorless, Ratatouille) and the canon file's banned list
OLD = [(re.compile(r'\bColou?rless\b'), 'Colorless (now Pathless)'),
       (re.compile(r'\bRatatouille\b', re.I), 'Ratatouille'),
       (re.compile(r'\b(the )?(Kingdom|kingdom|realm) of Patchwork\b|\bPatchwork (Kingdom|Throne|crown|realm)\b|\bin Patchwork\b|\bof Patchwork\b'), 'Patchwork (the kingdom is Pathwork)')]
TYPOS = [r'\bteh\b', r'\brecieve', r'\bseperat', r'\boccured', r'\buntill\b', r'\bwich\b', r'\bthier\b', r'\balot\b', r'\bdefinately', r'\bacheiv',
         r'\bbeleiv', r'\bgaurd', r'\bwierd', r'\btommorow', r'\bneccess', r'\baccross', r'\bpersue', r'\bexcercise', r'\bgrammer', r'\bpublically',
         r'\bthe the\b', r'\ba a\b', r'\bto to\b', r'\bof of\b', r'\band and\b', r'\bis is\b', r'\bit it\b', r'  +\S', r' [,.;:!?](?!\.)', r'\bi\b(?! \w+\.)',
         r'\bTODO\b', r'\bFIXME\b', r'PLACEHOLDER', r'\blorem\b', r'\bXXX\b', r'\bTBD\b', r'\{[a-z_]+\}\{', r'\bits\'', r'\bit\'s own\b', r'\byour\'re\b',
         r'\bloose (a|the|your|HP|health)\b', r'\bthen (?=you\b|they\b)(?!.*\bif\b)']


def banned():
    text = io.open(os.path.join(ROOT, 'docs', 'design', 'canon.md'), encoding='utf-8').read()
    block = text.split('## Banned old names', 1)[1].split('\n## ', 1)[0]
    return [line[2:].strip() for line in block.splitlines() if line.startswith('- ') and line[2:].strip()]


def strings(csv_path):
    out = []
    for row in csv.reader(io.open(csv_path, encoding='utf-8-sig')):
        if len(row) > 4 and row[0] != 'ID':
            out.append(('line', row[0], row[4]))
    for path in glob.glob(os.path.join(ROOT, 'data', 'cards', '*.tres')) + glob.glob(os.path.join(ROOT, 'data', 'equipment', '**', '*.tres'), recursive=True) + glob.glob(os.path.join(ROOT, 'data', 'items', '**', '*.tres'), recursive=True):
        text = io.open(path, encoding='utf-8').read()
        for field in ('display_name', 'rules_text', 'flavor_text', 'description', 'source_name', 'flavor', 'source'):
            for value in re.findall(r'^%s = "((?:[^"\\]|\\.)*)"' % field, text, re.M):
                out.append(('data', os.path.relpath(path, ROOT) + ':' + field, value))
    for path in glob.glob(os.path.join(ROOT, 'data', '**', '*.json'), recursive=True) + glob.glob(os.path.join(ROOT, 'data', '**', '*.txt'), recursive=True):
        if 'source' in path.replace('\\', '/').split('/data/')[-1].split('/')[0]:
            continue
        text = io.open(path, encoding='utf-8', errors='ignore').read()
        for value in re.findall(r'"((?:[^"\\]|\\.){12,})"', text) if path.endswith('.json') else text.splitlines():
            if ' ' in value:
                out.append(('data', os.path.relpath(path, ROOT), value))
    for folder in ('ui', 'app', 'world', 'core'):
        for path in glob.glob(os.path.join(ROOT, folder, '**', '*.gd'), recursive=True):
            for number, line in enumerate(io.open(path, encoding='utf-8').read().splitlines(), 1):
                code = line.split('##', 1)[0]
                if code.lstrip().startswith('#'):
                    continue
                for value in re.findall(r'"((?:[^"\\]|\\.)*)"', code):
                    if ' ' in value and re.search(r'[a-z]{3,}', value) and not value.startswith('res://'):
                        out.append(('code', '%s:%d' % (os.path.relpath(path, ROOT), number), value))
    return out


def main():
    csv_path = sys.argv[1]
    md = next((a.split('=', 1)[1] for a in sys.argv if a.startswith('--md=')), '')
    found = {}
    names = [(re.compile(re.escape(name)), 'banned name: ' + name) for name in banned()]
    typos = [(re.compile(pattern), 'typo or leftover: ' + pattern) for pattern in TYPOS]
    texts = strings(csv_path)
    for kind, where, value in texts:
        for pattern, label in OLD + names + typos:
            if pattern.search(value):
                found.setdefault(label, []).append('%s  %s  |  %s' % (kind, where.replace('\\', '/'), value[:150]))
    lines = ['%d strings checked' % len(texts)]
    for label in sorted(found):
        lines.append('\n## %s (%d)' % (label, len(found[label])))
        lines.extend(found[label][:40])
    report = '\n'.join(lines)
    print(report)
    if md:
        io.open(md, 'w', encoding='utf-8').write(report + '\n')


if __name__ == '__main__':
    main()
