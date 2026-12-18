// Dec 17 night (the trailer generator, Part B): an edit file turned into frames. Pure functions with no React in them, so the Node
// scripts (the checks, the review file, the contact sheet) and the Remotion composition place every clip the same way.
// Only plain, erasable TypeScript here: Node runs this file as it is.

export type FormatName = 'steam' | 'square' | 'vertical';

export const FORMATS: Record<FormatName, { width: number; height: number }> = {
  steam: { width: 1920, height: 1080 },
  square: { width: 1080, height: 1080 },
  vertical: { width: 1080, height: 1920 },
};

export type Caption = {
  text: string;
  /** a smaller second line (a Path's tagline) */
  sub?: string;
  /** seconds into the clip (default 0.25) and how long it stays (default: to the end of the clip) */
  at?: number;
  for?: number;
  /** big: a selling point; path: a Path's name with its tagline; story: a sentence; small: a quiet label */
  /** stamp (v2): a rubber stamp slammed onto the picture; title (v2): the game's wordmark over the footage, `text` as the line under it */
  style?: 'big' | 'path' | 'story' | 'small' | 'stamp' | 'title';
  position?: 'top' | 'bottom' | 'center';
  /** gold, parchment, beefcake, gourmand, refusemancer, necrocrat, or a #rrggbb colour */
  color?: string;
};

export type Clip = {
  /** a shot id of the shot list - or a card */
  shot?: string;
  card?: 'title' | 'end';
  /** the part of the shot to use, in seconds of the shot */
  in?: number;
  out?: number;
  /** a card's length in seconds */
  duration?: number;
  speed?: number;
  /** how this clip comes in */
  transition?: 'cut' | 'crossfade';
  fade?: number;
  /** the shot's own sound (the game's effects), 0..1, before the edit's sfx volume */
  volume?: number;
  /** where the eye should be, 0..1 of the picture: the square and vertical versions frame the shot around it */
  focus?: [number, number];
  /** a fixed close-up round the focus point (v2): 1.5 = one and a half times closer */
  zoom?: number;
  /** a slow push-in over the clip: 0.05 = 5 % closer at the end */
  push?: number;
  /** false: this clip's end is not moved to a beat */
  snap?: boolean;
  captions?: Caption[];
  note?: string;
};

export type Edit = {
  name: string;
  fps: 30 | 60;
  shots?: string;
  music: {
    /** a track of the game's soundtrack (assets/audio/music/<track>.ogg) - or `file`, a cue made for the trailer under trailer/music */
    track?: string;
    file?: string;
    /** seconds into the track where the trailer starts */
    start: number;
    bpm: number;
    /** seconds into the track of a first beat */
    beat_offset: number;
    volume?: number;
    fade_in?: number;
    fade_out?: number;
  };
  /** cuts land on a beat */
  snap: boolean;
  /** the grid cuts snap to, in beats (1 = every beat, 2 = every other, 4 = a bar of 4/4) */
  snap_beats?: number;
  sfx?: { volume?: number };
  /** v2: captions on the trailer's own clock, single sounds over the cut, where the render goes, its loudness */
  captions?: Caption[];
  sounds?: { file: string; at: number; volume?: number; gain_db?: number; note?: string }[];
  out?: string;
  loudness?: number;
  mute_music?: [number, number][];
  title_card?: { tagline?: string };
  end_card?: { recap?: string; call_to_action?: string; alternate_call_to_action?: string; note?: string };
  timeline: Clip[];
};

export type Placed = {
  index: number;
  clip: Clip;
  /** first frame in the trailer, and how many frames it holds the picture alone */
  start: number;
  frames: number;
  /** frames it keeps playing under the next clip's crossfade */
  tail: number;
  /** frames of its own crossfade in */
  fadeIn: number;
  /** seconds: where in the shot it starts and ends (after snapping) */
  sourceIn: number;
  sourceOut: number;
  speed: number;
  /** seconds its end was moved by to land on a beat */
  snappedBy: number;
};

export type Timeline = { clips: Placed[]; totalFrames: number; seconds: number; problems: string[] };

const MIN_CLIP_SECONDS = 0.5;

/** The trailer time (seconds) of the beat nearest to `time`, at most `latest`. */
export function nearestBeat(edit: Edit, time: number, earliest: number, latest: number): number {
  const beat = (60 / edit.music.bpm) * (edit.snap_beats ?? 1);
  const toTrailer = (k: number) => edit.music.beat_offset + k * beat - edit.music.start;
  let k = Math.round((edit.music.start + time - edit.music.beat_offset) / beat);
  while (toTrailer(k) > latest + 1e-6) k -= 1;
  while (toTrailer(k) < earliest - 1e-6) k += 1;
  return toTrailer(k) > latest + 1e-6 ? time : toTrailer(k);
}

export function buildTimeline(edit: Edit, durations: Record<string, number>): Timeline {
  const fps = edit.fps;
  const problems: string[] = [];
  const clips: Placed[] = [];
  let time = 0;
  edit.timeline.forEach((clip, index) => {
    const speed = clip.speed ?? 1;
    const isLast = index === edit.timeline.length - 1;
    let sourceIn = 0;
    let length: number;
    let longest: number;
    if (clip.shot) {
      const whole = durations[clip.shot];
      if (whole === undefined) problems.push(`timeline[${index}]: shot "${clip.shot}" has no film (run the capture)`);
      sourceIn = clip.in ?? 0;
      const sourceOut = clip.out ?? whole ?? sourceIn + 3;
      length = (sourceOut - sourceIn) / speed;
      longest = ((whole ?? sourceOut) - sourceIn) / speed;
    } else {
      length = clip.duration ?? 4;
      longest = length + 2;
    }
    let end = time + length;
    let snappedBy = 0;
    if (edit.snap && clip.snap !== false && !isLast) {
      const snapped = nearestBeat(edit, end, time + MIN_CLIP_SECONDS, time + longest);
      snappedBy = snapped - end;
      end = snapped;
    }
    const start = Math.round(time * fps);
    const frames = Math.max(1, Math.round(end * fps) - start);
    const fadeIn = clip.transition === 'crossfade' && index > 0 ? Math.round((clip.fade ?? 0.3) * fps) : 0;
    clips.push({ index, clip, start, frames, tail: 0, fadeIn, sourceIn, sourceOut: sourceIn + (end - time) * speed, speed, snappedBy });
    time = end;
  });
  // a clip keeps playing under the next one's crossfade, as far as its film goes
  clips.forEach((placed, index) => {
    const next = clips[index + 1];
    if (!next || !next.fadeIn) return;
    if (placed.clip.shot) {
      const whole = durations[placed.clip.shot] ?? placed.sourceOut;
      const spare = Math.max(0, Math.floor(((whole - placed.sourceOut) / placed.speed) * fps));
      placed.tail = Math.min(next.fadeIn, spare);
    } else {
      placed.tail = next.fadeIn;
    }
  });
  const totalFrames = clips.length ? clips[clips.length - 1].start + clips[clips.length - 1].frames : 1;
  return { clips, totalFrames, seconds: totalFrames / fps, problems };
}
