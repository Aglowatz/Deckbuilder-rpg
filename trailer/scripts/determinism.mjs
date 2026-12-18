// Dec 17 night (the trailer generator, Part A3): is a shot the same film twice?
//   node trailer/scripts/determinism.mjs --shot=<id> [--frames=30,150,300] [--min-psnr=34] [--min-same=0.985]
// Plays the shot twice with the same seed (no film: fixed 60 frames a second, pictures of the named frames only) and compares
// the pictures. A frame passes when nearly every pixel matches (`--min-same`, the share of pixels within a small step) or the
// two pictures are close overall (`--min-psnr`, dB). Particles and shimmer may differ by a little, so the check is a
// tolerance and not a byte compare; a different card drawn, a different position or a missed click fails it by a mile.
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { CAPTURE, abs, readJson, resolveShot, parseArgs, log, rel } from './lib.mjs';
import { captureShots } from './capture.mjs';

/** How alike two pictures are: `psnr` in dB (Infinity = identical) and `same`, the share of pixels that differ by under 10/255. */
export function compareFrames(first, second) {
  const psnrRun = spawnSync('ffmpeg', ['-hide_banner', '-nostats', '-i', first, '-i', second, '-lavfi', 'psnr', '-f', 'null', '-'], { encoding: 'utf8' });
  const match = (psnrRun.stderr || '').match(/average:(inf|[\d.]+)/);
  if (psnrRun.status !== 0 || !match) throw new Error(`could not compare ${rel(first)} and ${rel(second)}`);
  const psnr = match[1] === 'inf' ? Infinity : Number(match[1]);
  // difference picture -> grey -> black/white at 10/255 -> its mean is the share of changed pixels
  const diffRun = spawnSync('ffmpeg', ['-hide_banner', '-nostats', '-i', first, '-i', second, '-lavfi',
    'blend=all_mode=difference,format=gray,lut=y=\'if(gt(val,10),255,0)\',signalstats,metadata=print:key=lavfi.signalstats.YAVG', '-f', 'null', '-'], { encoding: 'utf8' });
  const mean = (diffRun.stderr || '').match(/YAVG=([\d.]+)/);
  const same = mean ? 1 - Number(mean[1]) / 255 : Number.NaN;
  return { psnr, same };
}

export async function checkShot(options) {
  const listPath = abs(options.list || 'trailer/shots/shots.json');
  const shot = resolveShot(readJson(listPath), options.shot);
  if (!shot) throw new Error(`no shot "${options.shot}" in ${rel(listPath)}`);
  const total = Math.round(shot.duration * 60);
  const frames = options.frames ? String(options.frames).split(',').map(Number) : [0.1, 0.35, 0.6, 0.85].map((part) => Math.round(total * part));
  const minPsnr = Number(options['min-psnr'] || 34);
  const minSame = Number(options['min-same'] || 0.985);
  const dirs = ['det_a', 'det_b'].map((name) => path.join(CAPTURE, name));
  for (const dir of dirs) {
    fs.rmSync(dir, { recursive: true, force: true });
    // a preview number larger than the shot: no preview pictures, only the named frames
    const [result] = await captureShots({ list: listPath, only: shot.id, preview: 100000, frames: frames.join(','), out: dir });
    if (!result || result.status !== 'previewed') throw new Error(`the shot did not play: ${result?.error || 'no result'}`);
  }
  const rows = [];
  for (const frame of frames) {
    const name = `${shot.id}_f${String(frame).padStart(5, '0')}.png`;
    const [first, second] = dirs.map((dir) => path.join(dir, name));
    if (!fs.existsSync(first) || !fs.existsSync(second)) {
      rows.push({ frame, ok: false, why: 'the frame was not saved in both runs (did the shot end early?)' });
      continue;
    }
    const { psnr, same } = compareFrames(first, second);
    rows.push({ frame, psnr, same, ok: psnr >= minPsnr || same >= minSame });
  }
  return { shot: shot.id, rows, ok: rows.every((row) => row.ok), minPsnr, minSame };
}

if (process.argv[1] && process.argv[1].replaceAll('\\', '/').endsWith('scripts/determinism.mjs')) {
  const args = parseArgs(process.argv.slice(2));
  if (!args.shot) {
    console.error('usage: node trailer/scripts/determinism.mjs --shot=<id> [--frames=30,150,300]');
    process.exit(2);
  }
  checkShot(args).then((result) => {
    for (const row of result.rows) {
      log(`determinism: ${result.shot} frame ${row.frame}: ${row.why || `${row.psnr === Infinity ? 'identical' : `${row.psnr.toFixed(1)} dB`}, ${(row.same * 100).toFixed(2)} % of pixels the same`} - ${row.ok ? 'ok' : 'DIFFERENT'}`);
    }
    log(`determinism: ${result.shot} ${result.ok ? 'PASS' : 'FAIL'} (a frame passes at >= ${result.minPsnr} dB or >= ${(result.minSame * 100).toFixed(1)} % same)`);
    process.exit(result.ok ? 0 : 1);
  }).catch((error) => {
    console.error(`determinism: ${error.message}`);
    process.exit(2);
  });
}
