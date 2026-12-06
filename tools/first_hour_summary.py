"""Dec 5 night (Part D3): one Path's first part of the game from a strict playthrough log (tools/run_strict_playthrough.sh <path> <limit>):
the time per chapter (wall and game minutes), every fight (won / lost, level, gold), the level and gold reached, and every place the bot
got lost (TRAPPED: no walkable route; MARKER: no quest marker where it went; BLOCKER: a quest that was not offered) or needed a menu call.
    python tools/first_hour_summary.py <log> [<log> ...]
"""
import re
import sys


def summary(path):
    lines = open(path, encoding='utf-8', errors='ignore').read().splitlines()
    name = re.search(r'first_hour_(\w+)', path)
    out = {'path': name.group(1) if name else path, 'chapters': [], 'fights': [], 'losses': [], 'issues': [], 'ui': [], 'errors': 0, 'last': ''}
    for line in lines:
        if 'SCRIPT ERROR' in line:
            out['errors'] += 1
        if not line.startswith('playthrough: '):
            continue
        body = line[len('playthrough: '):]
        out['last'] = body
        if body.startswith('CHAPTER '):
            out['chapters'].append(body[8:])
        elif body.startswith('FIGHT ') and not body.startswith('FIGHT won'):
            out['fights'].append(body[6:])
        elif body.startswith('FIGHT won'):
            out['fights'][-1:] = [out['fights'][-1] + '  -> won'] if out['fights'] else []
        elif body.startswith('LOSS '):
            out['losses'].append(body[5:])
            if out['fights']:
                out['fights'][-1] += '  -> LOST'
        elif body.startswith('ISSUE '):
            out['issues'].append(body[6:])
        elif body.startswith('UI '):
            out['ui'].append(body[3:])
    return out


def main():
    for path in sys.argv[1:]:
        s = summary(path)
        print('\n## %s' % s['path'].capitalize())
        print('\nChapters (wall / game time, then level, gold, deck, gear at its end):')
        for chapter in s['chapters']:
            print('- ' + chapter)
        won = sum(1 for f in s['fights'] if f.endswith('-> won'))
        print('\nFights: %d started, %d won, %d lost' % (len(s['fights']), won, len(s['losses'])))
        for fight in s['fights']:
            print('- ' + fight)
        print('\nWhere it got lost or stuck (%d):' % len(s['issues']))
        for issue in s['issues']:
            print('- ' + issue)
        print('\nMenu steps done by calling the button\'s function (%d): %s' % (len(s['ui']), '; '.join(s['ui'])))
        print('\nScript errors: %d. Last line: %s' % (s['errors'], s['last'][:200]))


if __name__ == '__main__':
    main()
