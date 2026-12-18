// Dec 17 night (the trailer generator, Part D): writes the owner's review file, docs/trailer/shotlist_review.md.
//   node trailer/scripts/review.mjs [--edits=v1_story_75s,v1_teaser_30s]
// For every clip of each cut: a thumbnail, its time in the cut, the shot, the line on screen, why it is there and what was
// staged. Then the candidates no cut uses, and the hand-written notes (docs/trailer/review_notes.md: taglines, music, the
// storybook pictures and the spoiler check). Thumbnails come from the film when a shot has been filmed, else from its preview.
import fs from 'node:fs';
import path from 'node:path';
import { ROOT, CAPTURE, abs, rel, readJson, resolveShot, shotFiles, shotMeta, run, parseArgs, log } from './lib.mjs';
import { buildTimeline } from '../remotion/src/timeline.ts';

const DOCS = path.join(ROOT, 'docs', 'trailer');
const THUMBS = path.join(DOCS, 'thumbs');

/** A 400-pixel-wide picture of a shot at `seconds`; returns its file name under docs/trailer/thumbs, or '' if there is nothing to show. */
function thumbnail(id, seconds, name) {
  const target = path.join(THUMBS, `${name}.jpg`);
  const film = shotFiles(id).video;
  if (fs.existsSync(film)) {
    run('ffmpeg', ['-y', '-loglevel', 'error', '-ss', seconds.toFixed(3), '-i', film, '-frames:v', '1', '-vf', 'scale=400:-2', '-q:v', '5', target]);
    return `${name}.jpg`;
  }
  const dir = path.join(CAPTURE, 'preview');
  if (!fs.existsSync(dir)) return fs.existsSync(target) ? `${name}.jpg` : '';
  const frames = fs.readdirSync(dir).filter((file) => file.startsWith(`${id}_p`) && file.endsWith('.jpg'))
    .map((file) => ({ file, frame: Number(file.slice(id.length + 2, -4)) })).filter((entry) => Number.isFinite(entry.frame));
  if (!frames.length) return fs.existsSync(target) ? `${name}.jpg` : '';
  frames.sort((a, b) => Math.abs(a.frame / 60 - seconds) - Math.abs(b.frame / 60 - seconds));
  run('ffmpeg', ['-y', '-loglevel', 'error', '-i', path.join(dir, frames[0].file), '-frames:v', '1', '-vf', 'scale=400:-2', '-q:v', '5', target]);
  return `${name}.jpg`;
}

const cell = (text) => String(text ?? '').replaceAll('|', '\\|').replaceAll('\n', ' / ');
const time = (seconds) => `${Math.floor(seconds / 60)}:${(seconds % 60).toFixed(1).padStart(4, '0')}`;

export function writeReview(options = {}) {
  const listPath = abs(options.list || 'trailer/shots/shots.json');
  const list = readJson(listPath);
  const names = String(options.edits || 'v1_story_75s,v1_teaser_30s').split(',').filter(Boolean);
  fs.mkdirSync(THUMBS, { recursive: true });
  const used = new Map();
  const filmed = list.shots.filter((shot) => shotMeta(shot.id)).length;
  const out = ['# Trailer shot list for review', '',
    'Written by `node trailer/scripts/review.mjs` from the edit files and the shot list. Change a caption or swap a shot in',
    '`trailer/edits/<name>.json` (how: `trailer/README.md`), run `trailer\\make_trailer.ps1` again, and this file follows.', '',
    filmed === list.shots.length ? 'Every thumbnail below is a frame of the filmed shot.'
      : `**${filmed} of ${list.shots.length} shots are filmed.** The other thumbnails are frames of the shot's preview run: the same game, the same script, saved as small pictures instead of film.`,
    '', 'Every shot is the running game with the HUD on. "Staged" says what a dev command set up before the camera rolled (cards in hand, units on the board); the play itself is the game\'s own rules and animations.', ''];
  for (const name of names) {
    const editPath = abs(`trailer/edits/${name}.json`);
    if (!fs.existsSync(editPath)) continue;
    const edit = readJson(editPath);
    const durations = {};
    for (const clip of edit.timeline) if (clip.shot) durations[clip.shot] = shotMeta(clip.shot)?.duration ?? resolveShot(list, clip.shot)?.duration ?? 0;
    const timeline = buildTimeline(edit, durations);
    out.push(`## ${name} (${timeline.seconds.toFixed(1)} s)`, '');
    if (edit.notes) out.push(edit.notes, '');
    out.push(`Music: \`${edit.music.file ?? edit.music.track}\` from ${edit.music.start} s, ${edit.music.bpm} BPM${edit.snap ? ', cuts snapped to the beat' : ''}.${edit.music.why ? ` ${edit.music.why}` : ''}`, '');
    out.push('| # | In the cut | Picture | Shot | On screen | Why this shot | Staged |', '|---|---|---|---|---|---|---|');
    timeline.clips.forEach((placed, index) => {
      const clip = placed.clip;
      const from = placed.start / edit.fps;
      const to = (placed.start + placed.frames) / edit.fps;
      const lines = (clip.captions || []).map((caption) => `**${cell(caption.text)}**${caption.sub ? ` ${cell(caption.sub)}` : ''}`).join('<br>');
      if (!clip.shot) {
        const words = clip.card === 'end' ? [edit.end_card?.recap, `**${edit.end_card?.call_to_action}**`] : [edit.title_card?.tagline];
        out.push(`| ${index + 1} | ${time(from)}-${time(to)} | | *${clip.card} card* (the wordmark over the title art) | ${[...words.filter(Boolean).map(cell), lines].filter(Boolean).join('<br>')} | ${cell(clip.note)} | |`);
        return;
      }
      const shot = resolveShot(list, clip.shot);
      used.set(clip.shot, (used.get(clip.shot) || []).concat(name));
      const picture = thumbnail(clip.shot, (placed.sourceIn + placed.sourceOut) / 2, `${name}_${String(index + 1).padStart(2, '0')}_${clip.shot}`);
      out.push(`| ${index + 1} | ${time(from)}-${time(to)} | ${picture ? `![${clip.shot}](thumbs/${picture})` : '(no picture yet)'} | \`${clip.shot}\` ${placed.sourceIn.toFixed(1)}-${placed.sourceOut.toFixed(1)} s${placed.speed !== 1 ? ` at ${placed.speed}x` : ''}<br>${cell(shot?.description)} | ${lines}${shot?.line ? `${lines ? '<br>' : ''}in the game's own text: "${cell(shot.line)}"` : ''} | ${cell(clip.note)} | ${cell(shot?.staged || '')} |`);
    });
    out.push('');
  }
  const unused = list.shots.filter((shot) => !used.has(shot.id));
  out.push(`## Candidates no cut uses (${unused.length} of ${list.shots.length})`, '',
    'Filmable today; swap one in by its id.', '', '| Picture | Shot | What it shows | Why it is not in | Staged |', '|---|---|---|---|---|');
  for (const entry of unused) {
    const shot = resolveShot(list, entry.id);
    const picture = thumbnail(shot.id, shot.duration * 0.55, `unused_${shot.id}`);
    out.push(`| ${picture ? `![${shot.id}](thumbs/${picture})` : ''} | \`${shot.id}\` (${shot.duration} s) | ${cell(shot.description)} | ${cell(shot.note || '')} | ${cell(shot.staged || '')} |`);
  }
  out.push('');
  const notes = path.join(DOCS, 'review_notes.md');
  if (fs.existsSync(notes)) out.push(fs.readFileSync(notes, 'utf8').trim(), '');
  // drop thumbnails of clips that are gone
  const wanted = new Set(out.join('\n').match(/thumbs\/[^)]+\.jpg/g)?.map((entry) => entry.slice(7)) || []);
  for (const file of fs.readdirSync(THUMBS)) if (!wanted.has(file)) fs.rmSync(path.join(THUMBS, file));
  const target = path.join(DOCS, 'shotlist_review.md');
  fs.writeFileSync(target, `${out.join('\n')}\n`);
  return { target, clips: [...used.keys()].length, unused: unused.length };
}

if (process.argv[1] && process.argv[1].replaceAll('\\', '/').endsWith('scripts/review.mjs')) {
  const result = writeReview(parseArgs(process.argv.slice(2)));
  log(`review: ${rel(result.target)} (${result.clips} shots used, ${result.unused} candidates unused)`);
}
