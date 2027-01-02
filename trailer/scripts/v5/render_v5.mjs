// Trailer V5 (Jan 1): one V5 edit file -> the stems, the mix and the MP4s.
//   node trailer/scripts/v5/render_v5.mjs --edit=trailer/edits/v5_steam.json [--formats=steam,square,vertical] [--sound-only] [--picture-only] [--frames=0-480]
// The picture is Remotion's `TrailerV5` composition (trailer/remotion/src/TrailerV5.tsx), rendered silent. The sound is mixed by
// trailer/scripts/v5/mix.py from the score, the takes' own sound and the game's effect files, and laid under the picture here.
// Nothing is filmed by this script: the takes come from `node trailer/scripts/capture.mjs --list=trailer/shots/shots_v5.json`.
//   --sound-only     re-mix and lay the new sound under the pictures already rendered (kept in trailer/_capture as <name>_<format>_v5pic.mp4)
//   --picture-only   render the picture(s) and stop
//   --frames=a-b     a part of the cut, picture only, to trailer/_capture/<name>_<format>_part.mp4 (for looking at one passage)
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { ROOT, TRAILER, CAPTURE, abs, rel, readJson, freeGb, shotFiles, shotMeta, run, parseArgs, log } from '../lib.mjs';
import { checkEdit, checkShotList } from '../validate.mjs';
import { verify } from '../render.mjs';
import { FORMATS, buildTimeline } from '../../remotion/src/timeline.ts';

const REMOTION = path.join(TRAILER, 'remotion');
const PUBLIC = path.join(REMOTION, 'public');
const SUFFIX = { steam: '', square: '_square', vertical: '_vertical' };
const PYTHON = process.env.WP_PYTHON || path.join(process.env.LOCALAPPDATA || '', 'Programs', 'Python', 'Python312', 'python.exe');

function link(from, to) {
  fs.rmSync(to, { force: true });
  try {
    fs.linkSync(from, to);
  } catch {
    fs.copyFileSync(from, to);
  }
}

function layOut(ids) {
  for (const sub of ['shots', 'fonts', 'art']) fs.mkdirSync(path.join(PUBLIC, sub), { recursive: true });
  for (const id of ids) link(shotFiles(id).video, path.join(PUBLIC, 'shots', `${id}.mp4`));
  for (const font of ['Cinzel/Cinzel-Variable.ttf', 'AlegreyaSans/AlegreyaSans-Regular.ttf', 'AlegreyaSans/AlegreyaSans-Bold.ttf', 'AlegreyaSans/AlegreyaSans-Italic.ttf']) {
    link(abs(`assets/fonts/${font}`), path.join(PUBLIC, 'fonts', path.basename(font)));
  }
  for (const [source, target] of [['TITLE-KEYART.webp', 'TITLE-KEYART.jpg'], ['LOGO-WORDMARK.webp', 'LOGO-WORDMARK.png']]) {
    const to = path.join(PUBLIC, 'art', target);
    if (!fs.existsSync(to)) run('ffmpeg', ['-y', '-loglevel', 'error', '-i', abs(`assets/art/keyart/${source}`), ...(target.endsWith('.jpg') ? ['-q:v', '2'] : []), to]);
  }
  // the four Path icons of the game's UI (core/data/path_icons.gd), for the Path names
  for (const letter of ['B', 'G', 'R', 'N']) {
    const to = path.join(PUBLIC, 'art', `ICON-${letter}.png`);
    if (!fs.existsSync(to)) run('ffmpeg', ['-y', '-loglevel', 'error', '-i', abs(`assets/art/icons/ICON-ENERGY-${letter}.webp`), '-vf', 'scale=256:256:flags=lanczos', to]);
  }
}

function main() {
  const args = parseArgs(process.argv.slice(2));
  if (!args.edit) throw new Error('usage: node trailer/scripts/v5/render_v5.mjs --edit=trailer/edits/<name>.json [--formats=steam,square,vertical]');
  const started = Date.now();
  const editPath = abs(args.edit);
  const edit = readJson(editPath);
  const listPath = abs(edit.shots || 'trailer/shots/shots_v5.json');
  const problems = [...checkShotList(listPath), ...checkEdit(editPath, listPath)];
  if (problems.length) throw new Error(`the files have ${problems.length} problem(s):\n  ${problems.join('\n  ')}`);
  // Trailer V6 (trailer/scripts/v6/build_v6.py): the same pipeline; its edits carry a `v6` block and use the TrailerV6 composition
  const block = edit.v6 || edit.v5;
  const composition = edit.v6 ? 'TrailerV6' : 'TrailerV5';
  if (!edit.out || !block) throw new Error('a V5 edit needs "out" and a "v5" block (a V6 edit: a "v6" block)');
  const formats = String(args.formats || 'steam').split(',').map((name) => name.trim()).filter(Boolean);
  const ids = [...new Set(edit.timeline.filter((clip) => clip.shot).map((clip) => clip.shot))];
  const durations = {};
  for (const id of ids) {
    const meta = shotMeta(id);
    if (!meta) throw new Error(`shot "${id}" has no film in trailer/_capture/shots`);
    durations[id] = meta.duration;
  }
  const timeline = buildTimeline(edit, durations);
  if (timeline.problems.length) throw new Error(timeline.problems.join('\n'));
  if (block.frames && timeline.totalFrames !== block.frames) throw new Error(`the cut is ${timeline.totalFrames} frames, not the ${block.frames} the edit names`);
  layOut(ids);
  // the still of the V6 set-up (one of the game's own loading pictures)
  if (block.setup?.image) {
    const to = path.join(PUBLIC, 'art', block.setup.image);
    if (!fs.existsSync(to)) run('ffmpeg', ['-y', '-loglevel', 'error', '-i', abs(`assets/art/keyart/${block.setup.image.replace(/\.jpg$/, '.webp')}`), '-q:v', '2', to]);
  }
  const lines = [`${edit.name}: ${ids.length} takes, ${timeline.totalFrames} frames (${timeline.seconds.toFixed(2)} s), formats ${formats.join(', ')}; ${freeGb().toFixed(1)} GB free`];
  const outBase = abs(edit.out);
  fs.mkdirSync(path.dirname(outBase), { recursive: true });
  fs.writeFileSync(path.join(ROOT, 'builds', '.gdignore'), '');

  // a part of the picture, for review
  if (args.frames) {
    for (const format of formats) {
      const props = path.join(CAPTURE, `props_${edit.name}_${format}.json`);
      fs.writeFileSync(props, JSON.stringify({ edit, durations, format }));
      const target = path.join(CAPTURE, `${edit.name}_${format}_part.mp4`);
      const cli = path.join(REMOTION, 'node_modules', '@remotion', 'cli', 'remotion-cli.js');
      const rendered = spawnSync(process.execPath, [cli, 'render', 'src/index.ts', composition, target, `--props=${props}`, '--public-dir=public', '--log=error', `--frames=${args.frames}`, '--muted'], { cwd: REMOTION, stdio: ['ignore', 'inherit', 'inherit'] });
      if (rendered.status !== 0) throw new Error(`Remotion failed on ${format}`);
      log(`part: ${rel(target)}`);
    }
    return 0;
  }

  // the sound
  const stemsDir = `${outBase}_stems`;
  let mix = null;
  if (!args['picture-only']) {
    const placements = {
      edit,
      total_frames: timeline.totalFrames,
      clips: timeline.clips.map((placed) => ({
        shot: placed.clip.shot || null,
        file: placed.clip.shot ? shotFiles(placed.clip.shot).video : null,
        start: placed.start,
        frames: placed.frames,
        source_in: placed.sourceIn,
        speed: placed.speed,
        volume: placed.clip.volume ?? 1,
        v5: placed.clip.v6 || placed.clip.v5 || {},
      })),
    };
    const placementsFile = path.join(CAPTURE, `placements_${edit.name}.json`);
    fs.writeFileSync(placementsFile, JSON.stringify(placements, null, 1));
    const mixed = spawnSync(PYTHON, [path.join(TRAILER, 'scripts', 'v5', 'mix.py'), placementsFile, stemsDir], { encoding: 'utf8' });
    if (mixed.status !== 0) throw new Error(`the mix failed:\n${mixed.stderr}`);
    mix = JSON.parse(mixed.stdout.trim().split('\n').at(-1));
    lines.push(`mix: ${mix.mix_lufs} LUFS, true peak ${mix.mix_true_peak_db} dBTP (WAV), limiter at most ${mix.limiter_deepest_db} dB, LRA ${mix.lra}; stems in ${rel(stemsDir)}`);
  }

  const results = [];
  for (const format of formats) {
    const formatStart = Date.now();
    const picture = path.join(CAPTURE, `${edit.name}_${format}_v5pic.mp4`);
    if (!args['sound-only']) {
      const props = path.join(CAPTURE, `props_${edit.name}_${format}.json`);
      fs.writeFileSync(props, JSON.stringify({ edit, durations, format }));
      log(`render: ${edit.name} ${format} (${FORMATS[format].width}x${FORMATS[format].height}, ${timeline.seconds.toFixed(1)} s) ...`);
      const cli = path.join(REMOTION, 'node_modules', '@remotion', 'cli', 'remotion-cli.js');
      const rendered = spawnSync(process.execPath, [cli, 'render', 'src/index.ts', composition, picture, `--props=${props}`, '--public-dir=public', '--log=error', '--muted', '--crf=10',
        ...(args.concurrency ? [`--concurrency=${args.concurrency}`] : [])], { cwd: REMOTION, stdio: ['ignore', 'inherit', 'inherit'] });
      if (rendered.status !== 0) throw new Error(`Remotion failed on ${format} (exit ${rendered.status})`);
    }
    if (args['picture-only']) continue;
    if (!fs.existsSync(picture)) throw new Error(`no rendered picture ${rel(picture)} (run without --sound-only)`);
    const final = `${outBase}${SUFFIX[format]}.mp4`;
    // Remotion's picture is full-range 4:2:0 (yuvj420p). The delivery is yuv420p, video range, BT.709: converted here in one high-quality
    // encode. The mix is already at its loudness, so it is only encoded (AAC, 48 kHz, stereo).
    run('ffmpeg', ['-y', '-loglevel', 'error', '-i', picture, '-i', path.join(stemsDir, 'mix.wav'), '-map', '0:v', '-map', '1:a',
      '-vf', 'scale=in_range=full:out_range=tv:flags=accurate_rnd+full_chroma_int,format=yuv420p', '-c:v', 'libx264', '-preset', 'slow', '-crf', '15', '-r', '60', '-fps_mode', 'cfr',
      '-color_range', 'tv', '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-ar', '48000', '-ac', '2', '-c:a', 'aac', '-b:a', '320k',
      '-t', timeline.seconds.toFixed(4), '-movflags', '+faststart', final]);
    const check = verify(final, { ...FORMATS[format], fps: edit.fps, seconds: timeline.seconds });
    check.render_seconds = (Date.now() - formatStart) / 1000;
    results.push(check);
    lines.push(`${check.file}: ${check.width}x${check.height} ${check.fps} fps ${check.video}/${check.audio}, ${check.duration.toFixed(2)} s, ${check.mb.toFixed(1)} MB, ${check.loudness_lufs} LUFS, peak ${check.true_peak_dbfs} dBFS, ${check.render_seconds.toFixed(0)} s${check.problems.length ? `; PROBLEMS: ${check.problems.join('; ')}` : ''}${check.frozen.length ? `; still picture from ${check.frozen.join(', ')}` : ''}`);
  }
  lines.push('cut:');
  for (const placed of timeline.clips) {
    lines.push(`  f${String(placed.start).padStart(4)}  ${String(placed.frames).padStart(4)} f  ${placed.clip.shot ?? `[${placed.clip.card} card]`}${placed.clip.shot ? ` (${placed.sourceIn.toFixed(3)}-${placed.sourceOut.toFixed(3)} s${placed.speed !== 1 ? `, x${placed.speed}` : ''})` : ''}`);
  }
  lines.push(`total ${((Date.now() - started) / 1000).toFixed(0)} s; ${freeGb().toFixed(1)} GB free after`);
  if (!args['picture-only']) fs.writeFileSync(`${outBase}.log`, `${lines.join('\n')}\n`);
  for (const line of lines) log(line);
  return results.some((result) => result.problems.length) ? 1 : 0;
}

try {
  process.exit(main());
} catch (error) {
  console.error(`render_v5: ${error.message}`);
  process.exit(2);
}
