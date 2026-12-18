// Dec 17 night (the trailer generator, Parts B and C): one edit file -> the MP4s, a contact sheet and a log.
//   node trailer/scripts/render.mjs --edit=trailer/edits/v1_story_75s.json [--formats=steam,square,vertical] [--no-capture] [--keep] [--refilm=id,id]
// Steps: check the files, film the shots the edit uses that are missing or changed (one Godot at a time), lay out Remotion's public
// folder (shots, music, fonts, art), render each format, set the loudness, check each file, write the contact sheet and the log.
// `trailer/make_trailer.ps1` is the front door; this is what it runs.
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { ROOT, TRAILER, CAPTURE, abs, rel, readJson, freeGb, resolveShot, shotFiles, shotMeta, run, ffprobe, parseArgs, log } from './lib.mjs';
import { captureShots } from './capture.mjs';
import { checkEdit, checkShotList } from './validate.mjs';
import { FORMATS, buildTimeline } from '../remotion/src/timeline.ts';

const REMOTION = path.join(TRAILER, 'remotion');
const PUBLIC = path.join(REMOTION, 'public');
const OUT = path.join(ROOT, 'builds', 'trailers');
const SUFFIX = { steam: '', square: '_square', vertical: '_vertical' };
/** The loudness of the finished file: online video level, with room under full scale so nothing clips. */
const loudnessFilter = (edit) => `loudnorm=I=${edit.loudness ?? -15}:TP=-1.5:LRA=11`;

/** The file's measured loudness (LUFS, integrated). */
function measuredLoudness(file) {
  const probe = spawnSync('ffmpeg', ['-hide_banner', '-nostats', '-i', file, '-vn', '-af', 'ebur128', '-f', 'null', '-'], { encoding: 'utf8', maxBuffer: 256 * 1024 * 1024 });
  const text = probe.stderr || '';
  return Number((text.slice(text.lastIndexOf('Summary:')).match(/I:\s+(-?[\d.]+) LUFS/) || [])[1]);
}

/**
 * v2: an edit that names a loudness gets exactly that. One-pass loudnorm lands up to 2 LU off on a cut with a silent gap in it, so the
 * level is measured and set by a plain gain, with a limiter under full scale; the mix itself (music against effects) is not touched.
 */
function exactLoudness(edit, raw) {
  const measured = measuredLoudness(raw);
  const gain = Number.isFinite(measured) ? edit.loudness - measured : 0;
  return `volume=${gain.toFixed(2)}dB,alimiter=limit=0.84:attack=3:release=60:level=disabled`;
}

function link(from, to) {
  fs.rmSync(to, { force: true });
  try {
    fs.linkSync(from, to);
  } catch {
    fs.copyFileSync(from, to);
  }
}

/** Remotion's public folder: only what this edit uses. Hard links where the drive allows, so the shots are not stored twice. */
function layOutPublic(edit, ids, films = {}) {
  for (const sub of ['shots', 'music', 'fonts', 'art', 'sfx']) fs.mkdirSync(path.join(PUBLIC, sub), { recursive: true });
  for (const id of ids) link(films[id] || shotFiles(id).video, path.join(PUBLIC, 'shots', `${id}.mp4`));
  const musicFile = edit.music.file ? abs(edit.music.file) : abs(`assets/audio/music/${edit.music.track}.ogg`);
  link(musicFile, path.join(PUBLIC, 'music', path.basename(musicFile)));
  for (const sound of edit.sounds || []) {
    const to = path.join(PUBLIC, 'sfx', path.basename(sound.file));
    // a sound with `gain_db` is laid in louder (a copy; the game's file is not touched)
    if (sound.gain_db) {
      fs.rmSync(to, { force: true });
      run('ffmpeg', ['-y', '-loglevel', 'error', '-i', abs(sound.file), '-af', `volume=${sound.gain_db}dB,alimiter=limit=0.95:level=disabled`, to]);
    } else link(abs(sound.file), to);
  }
  for (const font of ['Cinzel/Cinzel-Variable.ttf', 'AlegreyaSans/AlegreyaSans-Regular.ttf', 'AlegreyaSans/AlegreyaSans-Bold.ttf', 'AlegreyaSans/AlegreyaSans-Italic.ttf']) {
    link(abs(`assets/fonts/${font}`), path.join(PUBLIC, 'fonts', path.basename(font)));
  }
  // the title art and the wordmark, as files a browser shows without fuss
  const art = [['TITLE-KEYART.webp', 'TITLE-KEYART.jpg'], ['LOGO-WORDMARK.webp', 'LOGO-WORDMARK.png']];
  for (const [source, target] of art) {
    const to = path.join(PUBLIC, 'art', target);
    if (!fs.existsSync(to)) run('ffmpeg', ['-y', '-loglevel', 'error', '-i', abs(`assets/art/keyart/${source}`), ...(target.endsWith('.jpg') ? ['-q:v', '2'] : []), to]);
  }
}

/**
 * An animatic stand-in for a shot that has no film yet: its preview pictures (the same game run, one picture every half second)
 * shown in time, silent. For judging the order, the lengths and the captions before the film exists; never a trailer.
 */
function animaticClip(id, seconds) {
  const source = path.join(CAPTURE, 'preview');
  const frames = fs.existsSync(source) ? fs.readdirSync(source).filter((file) => new RegExp(`^${id}_p\\d+\\.jpg$`).test(file)).sort() : [];
  if (frames.length < 2) throw new Error(`shot "${id}" has no film and no preview pictures (node trailer/scripts/capture.mjs --preview=30 --only=${id})`);
  const dir = path.join(CAPTURE, 'animatic');
  fs.mkdirSync(dir, { recursive: true });
  const step = (Number(frames[1].slice(id.length + 2, -4)) - Number(frames[0].slice(id.length + 2, -4))) / 60;
  const listFile = path.join(dir, `${id}.txt`);
  fs.writeFileSync(listFile, frames.map((file) => `file '${path.join(source, file).replaceAll('\\', '/')}'\nduration ${step}`).join('\n') + `\nfile '${path.join(source, frames.at(-1)).replaceAll('\\', '/')}'\n`);
  const target = path.join(dir, `${id}.mp4`);
  run('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', listFile, '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo', '-t', seconds.toFixed(3),
    '-vf', 'scale=1920:1080:flags=lanczos,fps=60', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-shortest', target]);
  return target;
}

/** What Part E2 asks of a finished file: it plays, its size, rate and codecs, no clipping, no black or frozen stretch. */
export function verify(file, expect) {
  const info = ffprobe(file);
  const video = info.streams.find((stream) => stream.codec_type === 'video');
  const audio = info.streams.find((stream) => stream.codec_type === 'audio');
  const problems = [];
  const [rateTop, rateBottom] = (video?.r_frame_rate || '0/1').split('/').map(Number);
  const fps = rateTop / (rateBottom || 1);
  if (!video || video.codec_name !== 'h264') problems.push(`video codec is ${video?.codec_name}, not h264`);
  if (!audio || audio.codec_name !== 'aac') problems.push(`audio codec is ${audio?.codec_name}, not aac`);
  if (video && (video.width !== expect.width || video.height !== expect.height)) problems.push(`size is ${video.width}x${video.height}, not ${expect.width}x${expect.height}`);
  if (Math.abs(fps - expect.fps) > 0.01) problems.push(`frame rate is ${fps}, not ${expect.fps}`);
  const duration = Number(info.format.duration);
  if (Math.abs(duration - expect.seconds) > 0.25) problems.push(`length is ${duration.toFixed(2)} s, not ${expect.seconds.toFixed(2)} s`);
  // decode the whole file once: a broken file fails here; the filters report loudness, peaks, black and frozen stretches
  const decode = spawnSync('ffmpeg', ['-hide_banner', '-nostats', '-i', file, '-vf', 'blackdetect=d=0.5:pix_th=0.06,freezedetect=n=0.003:d=2.5', '-af', 'ebur128=peak=true', '-f', 'null', '-'], { encoding: 'utf8', maxBuffer: 512 * 1024 * 1024 });
  const text = decode.stderr || '';
  if (decode.status !== 0) problems.push('ffmpeg could not decode the whole file');
  const summary = text.slice(text.lastIndexOf('Summary:'));
  const loudness = Number((summary.match(/I:\s+(-?[\d.]+) LUFS/) || [])[1]);
  const peak = Number((summary.match(/Peak:\s+(-?[\d.]+) dBFS/) || [])[1]);
  if (!(peak < -0.5)) problems.push(`the sound peaks at ${peak} dBFS (clipping risk)`);
  const black = [...text.matchAll(/black_start:([\d.]+) black_end:([\d.]+)/g)].map((match) => `${Number(match[1]).toFixed(1)}-${Number(match[2]).toFixed(1)} s`);
  const frozen = [...text.matchAll(/freeze_start: ([\d.]+)/g)].map((match) => `${Number(match[1]).toFixed(1)} s`);
  if (black.length) problems.push(`black picture at ${black.join(', ')}`);
  return { file: rel(file), width: video?.width, height: video?.height, fps, duration, video: video?.codec_name, audio: audio?.codec_name, loudness_lufs: loudness, true_peak_dbfs: peak, black, frozen, mb: fs.statSync(file).size / 1e6, problems };
}

/** One frame per clip, labelled with the shot's id and its time in the cut. */
function contactSheet(file, timeline, fps, target) {
  const dir = path.join(TRAILER, '_capture', 'sheet');
  fs.rmSync(dir, { recursive: true, force: true });
  fs.mkdirSync(dir, { recursive: true });
  const font = 'assets/fonts/AlegreyaSans/AlegreyaSans-Bold.ttf';
  timeline.clips.forEach((placed, index) => {
    const at = (placed.start + placed.frames * 0.5) / fps;
    const label = `${String(index + 1).padStart(2, '0')}  ${placed.clip.shot ?? `${placed.clip.card} card`}  ${(placed.start / fps).toFixed(1)}-${((placed.start + placed.frames) / fps).toFixed(1)} s`;
    run('ffmpeg', ['-y', '-loglevel', 'error', '-ss', at.toFixed(3), '-i', file, '-frames:v', '1', '-vf',
      `scale=480:270:force_original_aspect_ratio=decrease,pad=480:300:(ow-iw)/2:0:color=0x14101c,drawtext=fontfile=${font}:text='${label.replaceAll(':', '\\:').replaceAll("'", '')}':fontcolor=0xf3e9d2:fontsize=17:x=8:y=276`,
      path.join(dir, `f${String(index).padStart(3, '0')}.jpg`)], { cwd: ROOT });
  });
  const columns = 5;
  const rows = Math.ceil(timeline.clips.length / columns);
  run('ffmpeg', ['-y', '-loglevel', 'error', '-framerate', '1', '-i', path.join(dir, 'f%03d.jpg'), '-frames:v', '1', '-vf', `tile=${columns}x${rows}:color=0x14101c`, '-q:v', '3', target]);
}

export async function renderEdit(options) {
  const started = Date.now();
  const editPath = abs(options.edit);
  const edit = readJson(editPath);
  const listPath = abs(options.list || edit.shots || 'trailer/shots/shots.json');
  const problems = [...checkShotList(listPath), ...checkEdit(editPath, listPath)];
  if (problems.length) throw new Error(`the files have ${problems.length} problem(s):\n  ${problems.join('\n  ')}`);
  const formats = String(options.formats || 'steam').split(',').map((name) => name.trim()).filter(Boolean);
  for (const format of formats) if (!FORMATS[format]) throw new Error(`unknown format "${format}" (steam, square, vertical)`);
  const ids = [...new Set(edit.timeline.filter((clip) => clip.shot).map((clip) => clip.shot))];
  const lines = [`${edit.name}: ${ids.length} shots, formats ${formats.join(', ')}; ${freeGb().toFixed(1)} GB free`];
  // film what is missing or changed
  let captured = [];
  if (!options['no-capture'] && !options.animatic) {
    captured = await captureShots({ list: listPath, only: ids.join(','), keep: options.keep, force: false });
    if (options.refilm) captured.push(...await captureShots({ list: listPath, only: String(options.refilm), force: true }));
    const failed = captured.filter((result) => result.status === 'FAILED');
    if (failed.length) throw new Error(`could not film: ${failed.map((result) => `${result.id} (${result.error})`).join('; ')}`);
    lines.push(`shots: ${captured.filter((r) => r.status === 'filmed').length} filmed (${captured.filter((r) => r.status === 'filmed').reduce((sum, r) => sum + r.seconds, 0).toFixed(0)} s), ${captured.filter((r) => r.status === 'cached').length} unchanged`);
  }
  const durations = {};
  const films = {};
  for (const id of ids) {
    const meta = shotMeta(id);
    if (!meta && options.animatic) {
      durations[id] = resolveShot(readJson(listPath), id).duration;
      films[id] = animaticClip(id, durations[id]);
      continue;
    }
    if (!meta) throw new Error(`shot "${id}" has no film in trailer/_capture/shots (run without --no-capture)`);
    durations[id] = meta.duration;
  }
  const timeline = buildTimeline(edit, durations);
  if (timeline.problems.length) throw new Error(timeline.problems.join('\n'));
  layOutPublic(edit, ids, films);
  const stand = Object.keys(films).length;
  const watermark = stand ? `ANIMATIC - ${stand} of ${ids.length} shots are preview pictures (2 a second, no sound), not film` : '';
  if (stand) lines.push(watermark);
  fs.mkdirSync(OUT, { recursive: true });
  fs.writeFileSync(path.join(ROOT, 'builds', '.gdignore'), '');
  const now = new Date();
  const date = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
  const results = [];
  for (const format of formats) {
    const formatStart = Date.now();
    const props = path.join(TRAILER, '_capture', `props_${edit.name}_${format}.json`);
    fs.writeFileSync(props, JSON.stringify({ edit, durations, format, watermark }));
    const raw = path.join(TRAILER, '_capture', `${edit.name}_${format}_raw.${options['audio-only'] ? 'wav' : 'mp4'}`);
    // v2: an edit that names its own place (`out`) is written there under that name, with no date in it
    const final = edit.out ? abs(`${edit.out}${stand ? '_ANIMATIC' : ''}${SUFFIX[format]}.mp4`) : path.join(OUT, `${edit.name}_${date}${stand ? '_ANIMATIC' : ''}${SUFFIX[format]}.mp4`);
    fs.mkdirSync(path.dirname(final), { recursive: true });
    log(`render: ${edit.name} ${format} (${FORMATS[format].width}x${FORMATS[format].height}, ${timeline.seconds.toFixed(1)} s at ${edit.fps} fps) ...`);
    const cli = path.join(REMOTION, 'node_modules', '@remotion', 'cli', 'remotion-cli.js');
    const rendered = spawnSync(process.execPath, [cli, 'render', 'src/index.ts', 'Trailer', raw, `--props=${props}`, '--public-dir=public', '--log=error',
      ...(options['audio-only'] ? ['--codec=wav'] : []), ...(options.concurrency ? [`--concurrency=${options.concurrency}`] : [])], { cwd: REMOTION, stdio: ['ignore', 'inherit', 'inherit'] });
    if (rendered.status !== 0) throw new Error(`Remotion failed on ${format} (exit ${rendered.status})`);
    // --audio-only: the sound was rendered alone; the picture of the finished file is kept as it is
    if (options['audio-only']) {
      const mixed = `${final}.sound.mp4`;
      run('ffmpeg', ['-y', '-loglevel', 'error', '-i', final, '-i', raw, '-map', '0:v', '-map', '1:a', '-c:v', 'copy', '-af', edit.loudness !== undefined ? exactLoudness(edit, raw) : loudnessFilter(edit), '-ar', '48000', '-c:a', 'aac', '-b:a', '320k', '-movflags', '+faststart', mixed]);
      fs.rmSync(final, { force: true });
      fs.renameSync(mixed, final);
      fs.rmSync(raw, { force: true });
      const again = verify(final, { ...FORMATS[format], fps: edit.fps, seconds: timeline.seconds });
      results.push(again);
      lines.push(`${again.file}: sound re-mixed, ${again.loudness_lufs} LUFS, peak ${again.true_peak_dbfs} dBFS${again.problems.length ? `; PROBLEMS: ${again.problems.join('; ')}` : ''}`);
      continue;
    }
    // the loudness pass: the picture is copied as it is, the sound is levelled and limited, AAC
    run('ffmpeg', ['-y', '-loglevel', 'error', '-i', raw, '-c:v', 'copy', '-af', edit.loudness !== undefined ? exactLoudness(edit, raw) : loudnessFilter(edit), '-ar', '48000', '-c:a', 'aac', '-b:a', '320k', '-movflags', '+faststart', final]);
    fs.rmSync(raw, { force: true });
    const check = verify(final, { ...FORMATS[format], fps: edit.fps, seconds: timeline.seconds });
    check.render_seconds = (Date.now() - formatStart) / 1000;
    results.push(check);
    lines.push(`${check.file}: ${check.width}x${check.height} ${check.fps} fps ${check.video}/${check.audio}, ${check.duration.toFixed(2)} s, ${check.mb.toFixed(1)} MB, ${check.loudness_lufs} LUFS, peak ${check.true_peak_dbfs} dBFS, rendered in ${check.render_seconds.toFixed(0)} s${check.frozen.length ? `; still picture from ${check.frozen.join(', ')} (look: a card or a storybook picture is fine)` : ''}${check.problems.length ? `; PROBLEMS: ${check.problems.join('; ')}` : ''}`);
    if (format === formats[0]) {
      const sheet = edit.out ? abs(`${edit.out}${stand ? '_ANIMATIC' : ''}_contact.jpg`) : path.join(OUT, `${edit.name}_${date}${stand ? '_ANIMATIC' : ''}_contact.jpg`);
      contactSheet(final, timeline, edit.fps, sheet);
      lines.push(`contact sheet: ${rel(sheet)}`);
    }
  }
  lines.push('cut:');
  for (const placed of timeline.clips) {
    lines.push(`  ${(placed.start / edit.fps).toFixed(2).padStart(6)} s  ${(placed.frames / edit.fps).toFixed(2)} s  ${placed.clip.shot ?? `[${placed.clip.card} card]`}${placed.clip.shot ? ` (${placed.sourceIn.toFixed(2)}-${placed.sourceOut.toFixed(2)})` : ''}${Math.abs(placed.snappedBy) > 0.005 ? ` snapped ${placed.snappedBy > 0 ? '+' : ''}${placed.snappedBy.toFixed(2)}` : ''}${(placed.clip.captions || []).map((caption) => `  "${caption.text.replaceAll('\n', ' / ')}"`).join('')}`);
  }
  lines.push(`total ${((Date.now() - started) / 1000).toFixed(0)} s; ${freeGb().toFixed(1)} GB free after`);
  const logFile = edit.out ? abs(`${edit.out}${stand ? '_ANIMATIC' : ''}.log`) : path.join(OUT, `${edit.name}_${date}${stand ? '_ANIMATIC' : ''}.log`);
  fs.writeFileSync(logFile, `${lines.join('\n')}\n`);
  for (const line of lines) log(line);
  return { results, timeline, log: logFile };
}

if (process.argv[1] && process.argv[1].replaceAll('\\', '/').endsWith('scripts/render.mjs')) {
  const args = parseArgs(process.argv.slice(2));
  if (!args.edit) {
    console.error('usage: node trailer/scripts/render.mjs --edit=trailer/edits/<name>.json [--formats=steam,square,vertical]');
    process.exit(2);
  }
  renderEdit(args).then(({ results }) => {
    process.exit(results.some((result) => result.problems.length) ? 1 : 0);
  }).catch((error) => {
    console.error(`make_trailer: ${error.message}`);
    process.exit(2);
  });
}
