// Dec 17 night (the trailer generator): checks a shot list and an edit file against their schemas, in plain words.
//   node trailer/scripts/validate.mjs [--list=trailer/shots/shots.json] [--edit=trailer/edits/v1_story_75s.json]
// The same schema files as the game-side check (tools/trailer/trailer_schema.gd, tests/test_trailer_files.gd).
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { TRAILER, abs, rel, readJson, parseArgs, resolveShot } from './lib.mjs';

const require = createRequire(path.join(TRAILER, 'remotion', 'package.json'));

function where(instancePath) {
  const text = instancePath.replace(/^\//, '').replace(/\/(\d+)/g, '[$1]').replaceAll('/', '.');
  return text || '(the file)';
}

function plain(error, data) {
  const at = where(error.instancePath);
  let value = data;
  for (const part of error.instancePath.split('/').filter(Boolean)) value = value?.[part];
  const got = typeof value === 'string' ? `"${value}"` : JSON.stringify(value);
  switch (error.keyword) {
    case 'required': return `${at}: "${error.params.missingProperty}" is missing`;
    case 'additionalProperties': return `${at === '(the file)' ? '' : `${at}.`}${error.params.additionalProperty}: unknown field (the fields here are: ${Object.keys(error.parentSchema.properties || {}).join(', ')})`;
    case 'enum': return `${at}: must be one of ${error.params.allowedValues.join(', ')} (got ${got})`;
    case 'type': return `${at}: must be ${{ string: 'text', number: 'a number', integer: 'a whole number', boolean: 'true or false', array: 'a list', object: 'an object { }' }[error.params.type] || error.params.type} (got ${got})`;
    case 'minimum': return `${at}: must be at least ${error.params.limit} (got ${got})`;
    case 'maximum': return `${at}: must be at most ${error.params.limit} (got ${got})`;
    case 'minItems': return `${at}: needs at least ${error.params.limit} entries`;
    case 'maxItems': return `${at}: takes at most ${error.params.limit} entries`;
    case 'minLength': return `${at}: must not be empty`;
    case 'pattern': return `${at}: ${got} does not look right (${error.parentSchema.description || `pattern ${error.params.pattern}`})`;
    default: return `${at}: ${error.message}`;
  }
}

function checkSchema(data, schemaFile) {
  const Ajv = require('ajv');
  const ajv = new Ajv({ allErrors: true, verbose: true, strict: false });
  const validate = ajv.compile(readJson(path.join(TRAILER, 'schema', schemaFile)));
  return validate(data) ? [] : validate.errors.map((error) => plain(error, data));
}

/** Every problem of a shot list file, one line each. */
export function checkShotList(listPath) {
  const list = readJson(listPath);
  const errors = checkSchema(list, 'shots.schema.json');
  if (errors.length) return errors;
  const seen = new Map();
  list.shots.forEach((shot, index) => {
    if (seen.has(shot.id)) errors.push(`shots[${index}].id: "${shot.id}" is used twice (also shots[${seen.get(shot.id)}])`);
    seen.set(shot.id, index);
    if (shot.fixture && !fs.existsSync(path.join(TRAILER, 'fixtures', `${shot.fixture}.json`))) {
      errors.push(`shots[${index}].fixture: no fixture "${shot.fixture}" in trailer/fixtures (bash trailer/rebuild_fixtures.sh builds them)`);
    }
  });
  return errors;
}

/** Every problem of an edit file against its schema and its shot list, one line each. */
export function checkEdit(editPath, listPath) {
  const edit = readJson(editPath);
  const errors = checkSchema(edit, 'edit.schema.json');
  if (errors.length) return errors;
  const list = readJson(listPath);
  if (edit.name !== path.basename(editPath, '.json')) errors.push(`name: "${edit.name}" should be the file's name, "${path.basename(editPath, '.json')}"`);
  if (!edit.music.track === !edit.music.file) errors.push('music: needs either "track" (the game\'s soundtrack) or "file" (a cue under trailer/music), not both, not neither');
  if (edit.music.track && !fs.existsSync(abs(`assets/audio/music/${edit.music.track}.ogg`))) errors.push(`music.track: no assets/audio/music/${edit.music.track}.ogg`);
  if (edit.music.file && !fs.existsSync(abs(edit.music.file))) errors.push(`music.file: no ${edit.music.file}`);
  (edit.sounds || []).forEach((sound, index) => {
    if (!fs.existsSync(abs(sound.file))) errors.push(`sounds[${index}].file: no ${sound.file}`);
  });
  edit.timeline.forEach((clip, index) => {
    if (!clip.shot === !clip.card) errors.push(`timeline[${index}]: needs either "shot" or "card" (not both, not neither)`);
    if (clip.card && clip.duration === undefined) errors.push(`timeline[${index}]: a card needs a "duration"`);
    if (!clip.shot) return;
    const shot = resolveShot(list, clip.shot);
    if (!shot) {
      errors.push(`timeline[${index}].shot: "${clip.shot}" is not in the shot list (${rel(listPath)})`);
      return;
    }
    const from = clip.in ?? 0;
    const to = clip.out ?? shot.duration;
    if (to <= from) errors.push(`timeline[${index}]: out (${to}) must be after in (${from})`);
    if (to > shot.duration + 0.001) errors.push(`timeline[${index}]: out (${to}) is past the end of shot "${clip.shot}" (${shot.duration} s long)`);
    for (const [number, caption] of (clip.captions || []).entries()) {
      if ((caption.at ?? 0.25) >= (to - from) / (clip.speed ?? 1)) errors.push(`timeline[${index}].captions[${number}]: starts after the clip has ended`);
    }
  });
  return errors;
}

if (process.argv[1] && process.argv[1].replaceAll('\\', '/').endsWith('scripts/validate.mjs')) {
  const args = parseArgs(process.argv.slice(2));
  const listPath = abs(args.list || 'trailer/shots/shots.json');
  let failed = false;
  try {
    const problems = [...checkShotList(listPath).map((line) => `${rel(listPath)}: ${line}`)];
    if (args.edit) problems.push(...checkEdit(abs(args.edit), listPath).map((line) => `${rel(abs(args.edit))}: ${line}`));
    for (const line of problems) console.error(line);
    failed = problems.length > 0;
    if (!failed) console.log(`valid: ${rel(listPath)}${args.edit ? ` and ${rel(abs(args.edit))}` : ''}`);
  } catch (error) {
    console.error(error.message);
    failed = true;
  }
  process.exit(failed ? 1 : 0);
}
