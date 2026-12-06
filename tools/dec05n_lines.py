"""Dec 5 night: the record of the night's new or changed player-facing lines (docs/dialogue/dec05n_lines.csv + _ids.txt), in the format of
the earlier records (ID, Zone/Area, Speaker, When it's heard, Current line, New line). No story line was rewritten tonight; the rows are
the new hints and screens and the one changed card text.
    python tools/dec05n_lines.py"""
import csv
import io
import os
import re

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')


def tutorial_text(step_id):
    text = io.open(os.path.join(ROOT, 'ui', 'battle', 'tutorial_layer.gd'), encoding='utf-8').read()
    found = re.search(r'\{"id": "%s", "title": "([^"]*)", "info": true,\s*"text": "((?:[^"\\]|\\.)*)"\}' % step_id, text)
    return found.group(1), found.group(2).replace('\\"', '"')


ROWS = [
    ('data/cards/GR-01.tres::rules_text', 'Card: Farm-to-Table Chef', '(card text)', 'The card', 'Exhaust, use a Garbage: create an Ingredient.', 'Exhaust, eat garbage: create an Ingredient.'),
]


def main():
    rows = list(ROWS)
    for step in ('exhaust', 'eat_garbage', 'plate', 'reinstate', 'amount'):
        title, text = tutorial_text(step)
        rows.append(('ui/battle/tutorial_layer.gd::STEPS/%s/title' % step, 'Battle', '(first-time hint)', 'The first time a card of yours uses it', '', title))
        rows.append(('ui/battle/tutorial_layer.gd::STEPS/%s/text' % step, 'Battle', '(first-time hint)', 'The first time a card of yours uses it', '', text))
    picker = io.open(os.path.join(ROOT, 'ui', 'widgets', 'sleeve_picker.gd'), encoding='utf-8').read()
    sleeve = re.search(r'const SLEEVE_TIP_TEXT: String = "((?:[^"\\]|\\.)*)"', picker).group(1)
    rows.append(('ui/widgets/sleeve_picker.gd::SLEEVE_TIP_TEXT', 'Deck Station', '(first-time hint)', 'The first time the sleeve picker opens', '', sleeve))
    rows.append(('ui/battle/battle_screen.gd::auto_end_countdown', 'Battle', '(screen)', 'Auto-end turn on, nothing left to play', 'Nothing left to play: turn ended', 'Nothing left to play - ending your turn in 3 (Cancel)'))
    form = io.open(os.path.join(ROOT, 'ui', 'screens', 'feedback_form.gd'), encoding='utf-8').read()
    about = re.search(r'var about: Label = UIKit.label\("((?:[^"\\]|\\.)*)"', form).group(1)
    rows.append(('ui/screens/feedback_form.gd::title', 'Anywhere (F8)', '(screen)', 'Report a Bug', 'Report a Problem', 'Report a Bug'))
    rows.append(('ui/screens/feedback_form.gd::about', 'Anywhere (F8)', '(screen)', 'Report a Bug', 'What happened? A screenshot, the log, your save, the area and your quest are saved with this. Nothing is sent anywhere.', about))
    rows.append(('ui/screens/save_slots_screen.gd::restore', 'Load Game', '(screen)', 'A slot with backups', '', 'Restore from backup'))
    rows.append(('ui/screens/save_slots_screen.gd::damaged', 'Load Game', '(screen)', 'A slot whose file is damaged', '', 'This save file was damaged. What you see here, and what Load opens, is its newest good backup.'))
    out = io.StringIO()
    writer = csv.writer(out, quoting=csv.QUOTE_ALL, lineterminator='\n')
    writer.writerow(['ID', 'Zone/Area', 'Speaker', "When it's heard", 'Current line', 'New line'])
    writer.writerows(rows)
    io.open(os.path.join(ROOT, 'docs', 'dialogue', 'dec05n_lines.csv'), 'w', encoding='utf-8-sig', newline='').write(out.getvalue())
    io.open(os.path.join(ROOT, 'docs', 'dialogue', 'dec05n_lines_ids.txt'), 'w', encoding='utf-8', newline='\n').write('\n'.join(r[0] for r in rows) + '\n')
    print('dec05n_lines.csv: %d rows' % len(rows))


if __name__ == '__main__':
    main()
