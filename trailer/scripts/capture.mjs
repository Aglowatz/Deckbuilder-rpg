// Dec 17 night (the trailer generator, Part A): films the shots of a shot list, one Godot at a time.
//   node trailer/scripts/capture.mjs [--list=trailer/shots/shots.json] [--only=id,id] [--force] [--preview=20] [--frames=30,120] [--fullscreen] [--out=<dir>]
// Film mode (the default): each shot that is missing or changed (its entry, its fixture or the game's code: a hash) is run under
// Godot's movie writer at 1920x1080, 60 fps with sound, cut at the director's marks and kept as trailer/_capture/shots/<id>.mp4.
// Preview mode (--preview=<n>): no film; every nth frame of the shot as a small JPG in trailer/_capture/preview/ - for writing shots.
// --frames=a,b,c also saves those frames of the shot as full-size PNGs (the determinism check compares them between two runs).
// Every run has its own user-data folder (trailer/_capture/userdata) and the save guard on; the owner's save folder is hashed before
// and after and the run fails loudly if it changed.
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import {
  ROOT, CAPTURE, SHOTS_DIR, USERDATA, GODOT, FPS, MIN_FREE_GB_CAPTURE, abs, rel, readJson, freeGb, godotRunning, stopRequested,
  realSavesHash, resolveShot, shotHash, shotFiles, shotMeta, run, parseArgs, log,
} from './lib.mjs';

/** Frames between the director's count and the movie's (measured: see trailer/README.md, "How a shot is cut"). */
const FRAME_OFFSET = Number(process.env.TRAILER_FRAME_OFFSET || 0);

function runGodot(args, logFile, timeoutSeconds) {
  return new Promise((resolve) => {
    const out = fs.openSync(logFile, 'w');
    const child = spawn(GODOT, args, {
      cwd: ROOT,
      env: { ...process.env, APPDATA: USERDATA, WAYWARD_TEST_SAVES: '1' },
      stdio: ['ignore', out, out],
      windowsHide: false,
    });
    const timer = setTimeout(() => {
      child.kill();
      resolve({ code: -1, timedOut: true });
    }, timeoutSeconds * 1000);
    child.on('exit', (code) => {
      clearTimeout(timer);
      fs.closeSync(out);
      resolve({ code, timedOut: false });
    });
  });
}

export async function captureShots(options) {
  const listPath = abs(options.list || 'trailer/shots/shots.json');
  const list = readJson(listPath);
  const preview = Number(options.preview || 0);
  const wanted = options.only ? String(options.only).split(',').filter(Boolean) : list.shots.map((shot) => shot.id);
  const outDir = abs(options.out || path.join(CAPTURE, preview ? 'preview' : 'raw'));
  fs.mkdirSync(outDir, { recursive: true });
  fs.mkdirSync(SHOTS_DIR, { recursive: true });
  fs.mkdirSync(USERDATA, { recursive: true });
  fs.writeFileSync(path.join(CAPTURE, '.gdignore'), '');
  const results = [];
  const todo = [];
  for (const id of wanted) {
    const shot = resolveShot(list, id);
    if (!shot) throw new Error(`no shot "${id}" in ${rel(listPath)}`);
    const hash = shotHash(list, id);
    const meta = shotMeta(id);
    if (!preview && !options.force && meta && (meta.hash === hash || options.keep)) {
      results.push({ id, status: 'cached', seconds: 0 });
      continue;
    }
    todo.push({ id, shot, hash });
  }
  if (!todo.length) return results;
  if (!preview) {
    const free = freeGb();
    // Dec 30: the 25 GB gate is for filming the whole list. A few shots need far less (a shot's raw film is 0.2 to 0.5 GB and is
    // deleted once encoded; a render needs 4 GB): 6 GB plus 1.5 GB a shot, never more than the full gate.
    const needed = Math.min(MIN_FREE_GB_CAPTURE, 6 + todo.length * 1.5);
    if (free < needed) {
      throw new Error(`only ${free.toFixed(1)} GB free on this drive; filming ${todo.length} shot(s) needs at least ${needed} GB (${todo.map((t) => t.id).join(', ')})`);
    }
  }
  const before = realSavesHash();
  log(`capture: ${todo.length} shot(s) to ${preview ? 'preview' : 'film'}; real saves ${before.hash} (${before.files} files)`);
  for (const { id, shot, hash } of todo) {
    if (stopRequested()) {
      log('capture: STOP_OVERNIGHT found, stopping');
      break;
    }
    const others = godotRunning();
    if (others.length) throw new Error(`another Godot is running (${others.join(', ')}): one Godot at a time. Close it and run again.`);
    const started = Date.now();
    const avi = path.join(outDir, `${id}.avi`);
    const marksFile = path.join(outDir, `${id}.marks.json`);
    for (const stale of [avi, marksFile]) fs.rmSync(stale, { force: true });
    // an earlier look at this shot: its pictures would mix with the new ones
    for (const old of fs.readdirSync(outDir)) if (new RegExp(`^${id}_[pf]\\d+\\.(jpg|png)$`).test(old)) fs.rmSync(path.join(outDir, old), { force: true });
    const args = ['--path', '.', '--fixed-fps', String(FPS), '--resolution', '1920x1080', '--position', '0,0'];
    if (!preview) args.push('--write-movie', avi);
    // --fullscreen (a preview only): a window is clamped under its title bar on a 1920x1080 screen (frames come out 1886x1061);
    // full screen gives the exact 1920x1080 picture a store screenshot needs. The movie writer already films at the exact size.
    if (preview && options.fullscreen) args.unshift('--fullscreen');
    args.push('--', '--no-save', `--trailer-shot=${id}`, `--trailer-list=${listPath}`, `--trailer-out=${outDir}`);
    if (preview) args.push(`--trailer-preview=${preview}`);
    // a quick look needs no clock alignment; a frame comparison does (clock-driven shimmer starts from the same frame)
    if (preview && !options.frames) args.push('--trailer-align=0');
    if (options.frames) args.push(`--trailer-frames=${options.frames}`);
    // --trace: the director writes <id>.trace.csv (camera, hero, pointer, card and wall time of every filmed frame)
    if (options.trace) args.push('--trailer-trace=1');
    const limit = 480 + Number(shot.duration) * 6 + Number(shot.warmup || 0) * 3;
    const exit = await runGodot(args, path.join(outDir, `${id}.stdout.log`), limit);
    const seconds = (Date.now() - started) / 1000;
    let marks = null;
    try {
      marks = JSON.parse(fs.readFileSync(marksFile, 'utf8'));
    } catch {
      /* no marks: the run died */
    }
    if (exit.timedOut || !marks || !marks.ok) {
      const why = exit.timedOut ? `timed out after ${limit.toFixed(0)} s` : marks ? marks.error : `no marks file (exit ${exit.code}); see ${rel(path.join(outDir, `${id}.stdout.log`))}`;
      results.push({ id, status: 'FAILED', seconds, error: why });
      log(`capture: ${id} FAILED: ${why}`);
      fs.rmSync(avi, { force: true });
      continue;
    }
    const warnings = marks.warnings || [];
    if (preview) {
      results.push({ id, status: 'previewed', seconds, warnings, frames: marks.frames });
      log(`capture: ${id} previewed (${(marks.frames / FPS).toFixed(1)} s of shot, ${seconds.toFixed(0)} s to run)${warnings.length ? ` - ${warnings.length} warning(s): ${warnings.join(' | ')}` : ''}`);
      continue;
    }
    // cut the film at the director's marks; the AVI holds the loading and the set-up too
    const files = shotFiles(id);
    const start = Math.max(0, (marks.rec_start_frame + FRAME_OFFSET) / FPS);
    const duration = marks.frames / FPS;
    run('ffmpeg', ['-y', '-loglevel', 'error', '-ss', start.toFixed(4), '-i', avi, '-t', duration.toFixed(4), '-r', String(FPS),
      '-c:v', 'libx264', '-preset', 'slow', '-crf', '14', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', files.video]);
    run('ffmpeg', ['-y', '-loglevel', 'error', '-ss', (duration * 0.5).toFixed(3), '-i', files.video, '-frames:v', '1', '-vf', 'scale=480:-1', '-q:v', '4', files.thumb]);
    const aviBytes = fs.statSync(avi).size;
    fs.rmSync(avi, { force: true });
    fs.writeFileSync(files.meta, JSON.stringify({ id, hash, duration, frames: marks.frames, fps: FPS, marks: marks.marks || {}, warnings, filmed_at: new Date().toISOString(), avi_mb: Math.round(aviBytes / 1e6), run_seconds: Math.round(seconds) }, null, 2));
    results.push({ id, status: 'filmed', seconds, warnings, frames: marks.frames });
    log(`capture: ${id} filmed (${duration.toFixed(1)} s, raw ${(aviBytes / 1e6).toFixed(0)} MB, ${seconds.toFixed(0)} s to run)${warnings.length ? ` - warnings: ${warnings.join(' | ')}` : ''}`);
  }
  const after = realSavesHash();
  if (after.hash !== before.hash) {
    const theirs = godotRunning();
    throw new Error(`REAL SAVES CHANGED during the capture (${before.hash} -> ${after.hash}).${theirs.length ? ' A Godot is open now: if you played meanwhile, that is your own autosave.' : ''} Check %APPDATA%\\Deckbuilder-RPG\\saves before anything else.`);
  }
  log(`capture: real saves unchanged (${after.hash})`);
  return results;
}

if (process.argv[1] && process.argv[1].replaceAll('\\', '/').endsWith('scripts/capture.mjs')) {
  captureShots(parseArgs(process.argv.slice(2))).then((results) => {
    const failed = results.filter((result) => result.status === 'FAILED');
    log(`capture: ${results.length} shot(s): ${results.filter((r) => r.status === 'cached').length} cached, ${results.filter((r) => r.status === 'filmed' || r.status === 'previewed').length} run, ${failed.length} failed`);
    process.exit(failed.length ? 1 : 0);
  }).catch((error) => {
    console.error(`capture: ${error.message}`);
    process.exit(2);
  });
}
