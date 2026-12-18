// Dec 17 night (the trailer generator): what the capture, the checks and the render share.
import { createHash } from 'node:crypto';
import { execFileSync, spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
export const TRAILER = path.join(ROOT, 'trailer');
export const CAPTURE = path.join(TRAILER, '_capture');
export const SHOTS_DIR = path.join(CAPTURE, 'shots');
export const USERDATA = path.join(CAPTURE, 'userdata');
export const GODOT = process.env.GODOT || 'C:/Tools/Godot/Godot_v4.7.2-stable_win64.exe';
export const GODOT_CONSOLE = process.env.GODOT_CONSOLE || 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe';
export const FPS = 60;
/** The owner's rule: no capture with less than this free on the repo's drive. Not a flag on purpose. */
export const MIN_FREE_GB_CAPTURE = 25;
/** What the game's own files are for the "did the code change" hash of a shot. */
export const CODE_PATHS = ['app', 'core', 'ui', 'world', 'scenes', 'data', 'assets', 'project.godot', 'tools/trailer', 'tools/play_script.gd', 'tools/ui_driver.gd', 'tools/battle_pilot.gd'];
export const SHOT_DEFAULTS = { warmup: 2.0, duration: 6.0, speed: 0, cursor: 'hidden', seed: 1701, align: 600 };

export function sha(text) {
  return createHash('sha256').update(text).digest('hex');
}

export function readJson(file) {
  let text;
  try {
    text = fs.readFileSync(file, 'utf8');
  } catch {
    throw new Error(`${rel(file)}: no such file`);
  }
  try {
    return JSON.parse(text);
  } catch (error) {
    throw new Error(`${rel(file)}: not valid JSON (${error.message})`);
  }
}

export function rel(file) {
  return path.relative(ROOT, path.resolve(file)).replaceAll('\\', '/');
}

export function abs(file) {
  return path.isAbsolute(file) ? file : path.resolve(ROOT, file);
}

/** Free space on the repo's drive, in GB. */
export function freeGb() {
  const stats = fs.statfsSync(ROOT);
  return (Number(stats.bavail) * Number(stats.bsize)) / 1024 ** 3;
}

/** Running Godot processes (ours or the owner's editor): one Godot at a time. */
export function godotRunning() {
  const out = spawnSync('tasklist', ['/FO', 'CSV', '/NH'], { encoding: 'utf8' }).stdout || '';
  return out.split('\n').filter((line) => /^"Godot/i.test(line)).map((line) => line.split('","')[0].replace('"', ''));
}

export function stopRequested() {
  return fs.existsSync(path.join(ROOT, 'STOP_OVERNIGHT'));
}

/**
 * The owner's real save folder as one short hash (the same files `tools/save_hash.sh` covers): every file under saves/ and the
 * account files beside it. A capture run must leave it as it found it.
 */
export function realSavesHash() {
  const base = path.join(process.env.APPDATA || '', 'Deckbuilder-RPG');
  const rows = [];
  const walk = (dir) => {
    if (!fs.existsSync(dir)) return;
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) walk(full);
      else rows.push(`${path.relative(base, full).replaceAll('\\', '/')} ${createHash('md5').update(fs.readFileSync(full)).digest('hex')}`);
    }
  };
  walk(path.join(base, 'saves'));
  if (fs.existsSync(base)) {
    for (const name of fs.readdirSync(base)) {
      if (name.endsWith('.json') || name === 'meta.cfg') rows.push(`${name} ${createHash('md5').update(fs.readFileSync(path.join(base, name))).digest('hex')}`);
    }
  }
  rows.sort();
  return { hash: sha(rows.join('\n')).slice(0, 12), files: rows.length };
}

let codeHashCache = null;
/** One hash over the game's code, data and art as they are on disk now (committed or not). */
export function codeHash() {
  if (codeHashCache) return codeHashCache;
  const git = (args) => execFileSync('git', args, { cwd: ROOT, encoding: 'utf8', maxBuffer: 256 * 1024 * 1024 });
  const tracked = git(['ls-files', '-s', '--', ...CODE_PATHS]);
  const dirty = git(['status', '--porcelain', '--', ...CODE_PATHS]).split('\n').filter(Boolean);
  const parts = [tracked];
  for (const line of dirty) {
    const file = line.slice(3).replace(/^"|"$/g, '');
    const full = path.join(ROOT, file);
    if (file.endsWith('.uid') || file.endsWith('.import')) continue;
    parts.push(line.slice(0, 2) + file + (fs.existsSync(full) && fs.statSync(full).isFile() ? sha(fs.readFileSync(full)) : ''));
  }
  codeHashCache = sha(parts.join('\n')).slice(0, 16);
  return codeHashCache;
}

/** A shot with the list's defaults filled in. */
export function resolveShot(list, id) {
  const entry = (list.shots || []).find((shot) => shot.id === id);
  return entry ? { ...SHOT_DEFAULTS, ...(list.defaults || {}), ...entry } : null;
}

/** What decides whether a shot must be filmed again: its entry, its fixture and the game's code. */
export function shotHash(list, id) {
  const shot = resolveShot(list, id);
  const fixture = shot.fixture ? path.join(TRAILER, 'fixtures', `${shot.fixture}.json`) : '';
  const fixtureHash = fixture && fs.existsSync(fixture) ? sha(fs.readFileSync(fixture)) : '';
  // the notes for people (description, tags, the line shown, focus) don't change the film
  const { description, tags, line, focus, staged, ...filmed } = shot;
  return sha(stable(filmed) + fixtureHash + codeHash()).slice(0, 16);
}

/** JSON with the keys of every object in order, so the same content always gives the same text. */
export function stable(value) {
  if (Array.isArray(value)) return `[${value.map(stable).join(',')}]`;
  if (value && typeof value === 'object') return `{${Object.keys(value).sort().map((key) => `${JSON.stringify(key)}:${stable(value[key])}`).join(',')}}`;
  return JSON.stringify(value);
}

export function shotFiles(id) {
  return {
    video: path.join(SHOTS_DIR, `${id}.mp4`),
    meta: path.join(SHOTS_DIR, `${id}.json`),
    thumb: path.join(SHOTS_DIR, `${id}.jpg`),
  };
}

/** The film of a shot on disk, or null: { hash, duration, frames, marks }. */
export function shotMeta(id) {
  const files = shotFiles(id);
  if (!fs.existsSync(files.video) || !fs.existsSync(files.meta)) return null;
  try {
    return JSON.parse(fs.readFileSync(files.meta, 'utf8'));
  } catch {
    return null;
  }
}

export function run(command, args, options = {}) {
  const result = spawnSync(command, args, { encoding: 'utf8', maxBuffer: 256 * 1024 * 1024, ...options });
  if (result.status !== 0) {
    throw new Error(`${path.basename(command)} ${args.slice(0, 6).join(' ')} ... failed (${result.status})\n${(result.stderr || '').split('\n').slice(-12).join('\n')}`);
  }
  return result.stdout;
}

export function ffprobe(file) {
  const out = run('ffprobe', ['-v', 'error', '-show_entries', 'format=duration:stream=codec_type,codec_name,width,height,r_frame_rate,nb_frames,sample_rate,channels', '-of', 'json', file]);
  return JSON.parse(out);
}

export function parseArgs(argv) {
  const args = { _: [] };
  for (const arg of argv) {
    if (arg.startsWith('--')) {
      const [key, ...value] = arg.slice(2).split('=');
      args[key] = value.length ? value.join('=') : true;
    } else {
      args._.push(arg);
    }
  }
  return args;
}

export function log(text) {
  console.log(text);
}
