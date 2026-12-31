// Trailer V4 (Dec 31): the V4 cut's own picture. Scoped: the v1/v2 composition (Trailer.tsx, Captions.tsx) is not touched.
// What V4 asks for (docs/trailer/v4_package/01_Direction.md, "Picture and typography"):
//   - captions in the game's readable UI family, bold, sentence case, 68-78 px primary and 52-60 px secondary at 1080p, inside 6 % margins,
//     a small local backing instead of a band, four-frame fades, stable across cuts;
//   - one stamp, about 24 % of the frame wide, lower right, whose graphic LANDS on the frame the sound lands;
//   - an end card with no black lead: wordmark by +12 frames, the promise by +18, the call to action by +30;
//   - insets: a magnified area of the SAME frame of the game's own HUD (a resource counter, the foe's HP), never a drawn one;
//   - square and vertical layouts framed by hand per clip, with the caption outside the play area on a phone.
// The sound is not mixed here: trailer/scripts/v4/mix.py writes the stems and the mix, and render_v4.mjs lays the mix under the picture.
import React from 'react';
import { AbsoluteFill, Easing, Img, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import { BODY_FONT, COLORS, color, loadFonts } from './style.ts';
import { FORMATS, buildTimeline } from './timeline.ts';
import type { Clip, Edit, FormatName, Placed } from './timeline.ts';

loadFonts();

/** A rectangle of the 1920x1080 film (pixels). */
type Rect = [number, number, number, number];

type Inset = {
  /** the area of the film that is magnified */
  src: Rect;
  /** where it is shown: a rectangle of the output frame (pixels of that format) */
  dst: Rect;
  /** seconds into the clip, and for how long (default: the whole clip) */
  at?: number;
  for?: number;
  label?: string;
  color?: string;
  hold?: boolean;
};

type Framing = { zoom?: number; focus?: [number, number]; insets?: Inset[] };

type ClipV4 = Framing & { formats?: Partial<Record<FormatName, Framing>> };

type CaptionV4 = {
  at: number;
  for: number;
  text: string;
  sub?: string;
  /** line: a sentence; path: a Path's name with its line; stamp: the rubber stamp (its `at` is the frame it LANDS) */
  kind?: 'line' | 'path' | 'stamp';
  position?: 'top' | 'bottom';
  color?: string;
  /** per format: another place, or `hide` */
  formats?: Partial<Record<FormatName, { position?: 'top' | 'bottom'; hide?: boolean; text?: string; sub?: string }>>;
};

type EndCardV4 = { lines: string[]; cta: string; formats?: Partial<Record<FormatName, { lines?: string[] }>> };

export type EditV4 = Edit & { v4?: { captions?: CaptionV4[]; end_card?: EndCardV4; vertical?: { play_top?: number; play_height?: number } } };

export type TrailerV4Props = { edit: EditV4; durations: Record<string, number>; format: FormatName };

const SHADOW = '0 2px 0 rgba(10,6,16,0.95), 0 0 10px rgba(10,6,16,0.9), 0 0 26px rgba(10,6,16,0.75)';
/** the title-safe margin: 6 % of each side */
const SAFE = 0.06;

/** The play area of a format: where the film is shown. On a phone it is a band in the middle; the caption sits above it. */
function playArea(format: FormatName, edit: EditV4): { x: number; y: number; w: number; h: number } {
  const { width, height } = FORMATS[format];
  if (format === 'vertical') {
    const top = edit.v4?.vertical?.play_top ?? 430;
    const tall = edit.v4?.vertical?.play_height ?? 1110;
    return { x: 0, y: top, w: width, h: tall };
  }
  return { x: 0, y: 0, w: width, h: height };
}

function framingOf(clip: Clip, format: FormatName): Framing {
  const own = ((clip as Clip & { v4?: ClipV4 }).v4 ?? {}) as ClipV4;
  const forFormat = own.formats?.[format] ?? {};
  return {
    zoom: forFormat.zoom ?? (format === 'steam' ? clip.zoom ?? own.zoom ?? 1 : own.zoom ?? clip.zoom ?? 1),
    focus: forFormat.focus ?? clip.focus ?? own.focus ?? [0.5, 0.5],
    insets: forFormat.insets ?? (format === 'steam' ? own.insets ?? [] : []),
  };
}

/** The film scaled and placed so that `focus` sits in the middle of the play area, never showing past the film's edge. */
function filmBox(area: { w: number; h: number }, zoom: number, focus: [number, number]): { left: number; top: number; width: number; height: number } {
  // the film covers the play area at zoom 1 (as `object-fit: cover` would), then `zoom` closer
  const cover = Math.max(area.w / 1920, area.h / 1080);
  const scale = cover * zoom;
  const width = 1920 * scale;
  const height = 1080 * scale;
  const left = Math.min(0, Math.max(area.w - width, area.w / 2 - focus[0] * width));
  const top = Math.min(0, Math.max(area.h - height, area.h / 2 - focus[1] * height));
  return { left, top, width, height };
}

const InsetView: React.FC<{ inset: Inset; shot: string; sourceIn: number; speed: number; frames: number }> = ({ inset, shot, sourceIn, speed, frames }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const from = Math.round((inset.at ?? 0) * fps);
  const until = inset.for !== undefined ? Math.min(frames, from + Math.round(inset.for * fps)) : frames;
  if (frame < from || frame >= until) return null;
  const [sx, sy, sw, sh] = inset.src;
  const [dx, dy, dw, dh] = inset.dst;
  const scale = dw / sw;
  // `hold`: the magnifier carries on from the clip before (same take, same place), so it does not fade in again on the cut
  const appear = inset.hold ? 1 : interpolate(frame, [from, from + 5], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.out(Easing.cubic) });
  const leave = until >= frames ? 1 : interpolate(frame, [until - 4, until], [1, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const ring = color(inset.color, 'parchment');
  return (
    <div style={{ position: 'absolute', left: dx, top: dy, width: dw, height: dh, opacity: appear * leave, transform: `scale(${0.94 + 0.06 * appear})`, borderRadius: 14, overflow: 'hidden', border: `3px solid ${ring}`, boxShadow: '0 6px 24px rgba(8,5,14,0.75)', background: COLORS.ink }}>
      <OffthreadVideo
        src={staticFile(`shots/${shot}.mp4`)}
        trimBefore={Math.round(sourceIn * fps)}
        playbackRate={speed}
        muted
        style={{ position: 'absolute', left: -sx * scale, top: -sy * scale, width: 1920 * scale, height: 1080 * scale, maxWidth: 'none' }}
      />
      {inset.label ? (
        <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, padding: '2px 10px 4px', background: 'rgba(12,8,18,0.78)', fontFamily: BODY_FONT, fontWeight: 700, fontSize: 26, color: ring, textAlign: 'center' }}>{inset.label}</div>
      ) : null}
    </div>
  );
};

const ShotV4: React.FC<{ placed: Placed; format: FormatName; edit: EditV4 }> = ({ placed, format, edit }) => {
  const { fps } = useVideoConfig();
  const clip = placed.clip;
  const area = playArea(format, edit);
  const framing = framingOf(clip, format);
  const box = filmBox(area, framing.zoom ?? 1, framing.focus ?? [0.5, 0.5]);
  const src = staticFile(`shots/${clip.shot}.mp4`);
  const trim = Math.round(placed.sourceIn * fps);
  return (
    <AbsoluteFill>
      {format === 'vertical' ? (
        // behind the play area on a phone: the same frame, soft and dark, so there is no empty band
        <OffthreadVideo src={src} trimBefore={trim} playbackRate={placed.speed} muted style={{ position: 'absolute', left: -1166, top: 0, width: 3413, height: 1920, maxWidth: 'none', filter: 'blur(38px) brightness(0.34) saturate(0.9)' }} />
      ) : null}
      <div style={{ position: 'absolute', left: area.x, top: area.y, width: area.w, height: area.h, overflow: 'hidden', boxShadow: format === 'vertical' ? '0 0 0 2px rgba(244,206,120,0.25), 0 10px 40px rgba(8,5,14,0.8)' : undefined }}>
        <OffthreadVideo src={src} trimBefore={trim} playbackRate={placed.speed} muted style={{ position: 'absolute', left: box.left, top: box.top, width: box.width, height: box.height, maxWidth: 'none' }} />
      </div>
      {(framing.insets ?? []).map((inset, index) => (
        <InsetView key={index} inset={inset} shot={clip.shot as string} sourceIn={placed.sourceIn} speed={placed.speed} frames={placed.frames} />
      ))}
    </AbsoluteFill>
  );
};

/** One caption on the trailer's own clock. */
const CaptionV4View: React.FC<{ caption: CaptionV4; format: FormatName; edit: EditV4 }> = ({ caption, format, edit }) => {
  const frame = useCurrentFrame();
  const { fps, width, height } = useVideoConfig();
  const frames = Math.max(1, Math.round(caption.for * fps));
  const forFormat = caption.formats?.[format] ?? {};
  if (forFormat.hide) return null;
  const kind = caption.kind ?? 'line';
  const text = forFormat.text ?? caption.text;
  const subText = forFormat.sub ?? caption.sub;
  if (kind === 'stamp') {
    // `at` is the frame the stamp lands (the sound's transient). It comes down over the five frames before that; the Sequence starts
    // those five frames early (see TrailerV4), so here frame 5 is the landing.
    const LEAD = 5;
    const land = interpolate(frame, [0, LEAD], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.in(Easing.quad) });
    const settle = interpolate(frame, [LEAD, LEAD + 4], [1.05, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
    const out = interpolate(frame, [frames + LEAD - 4, frames + LEAD], [1, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
    const ink = color(caption.color, 'necrocrat');
    const wide = width * (format === 'steam' ? 0.24 : 0.4);
    const size = wide / 4.1;
    const area = playArea(format, edit);
    const right = width * SAFE + (format === 'steam' ? 40 : 10);
    const bottom = height - (area.y + area.h) + area.h * 0.1 + (format === 'steam' ? height * SAFE : 0);
    return (
      <div style={{ position: 'absolute', right, bottom, width: wide, opacity: Math.min(1, land * 1.6) * out, transform: `rotate(-7deg) scale(${(2.1 - 1.1 * land) * settle})`, transformOrigin: '50% 50%', border: `${size * 0.1}px solid ${ink}`, borderRadius: size * 0.18, padding: `${size * 0.1}px 0 ${size * 0.16}px`, background: 'rgba(16,10,24,0.78)', boxShadow: `inset 0 0 0 ${size * 0.035}px rgba(16,10,24,0.78), inset 0 0 0 ${size * 0.07}px ${ink}`, boxSizing: 'border-box' }}>
        <div style={{ fontFamily: 'Cinzel', fontWeight: 900, fontSize: size, letterSpacing: '0.05em', color: ink, textTransform: 'uppercase', textAlign: 'center', lineHeight: 1.05 }}>{text}</div>
      </div>
    );
  }
  const inPart = interpolate(frame, [0, 4], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const outPart = interpolate(frame, [frames - 4, frames], [1, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const k = width / (format === 'steam' ? 1920 : 1080);
  // 72 px primary and 54 px secondary at 1080p; a phone reads at arm's length, so the narrow formats keep nearly the same pixel size
  const main = (format === 'steam' ? 72 : 62) * k * (text.length > 30 ? 0.9 : 1);
  const second = (format === 'steam' ? 54 : 46) * k;
  const position = forFormat.position ?? caption.position ?? 'bottom';
  const area = playArea(format, edit);
  const marginX = width * SAFE;
  const marginY = height * SAFE;
  const place: React.CSSProperties =
    format === 'vertical'
      ? // outside the play area: above it (important words stay inside y 220-1540)
        { top: 232, left: 90, right: 180 }
      : position === 'top'
        ? { top: marginY, left: marginX, right: marginX }
        : { bottom: marginY, left: marginX, right: marginX };
  void area;
  const tint = kind === 'path' ? color(caption.color, 'gold') : color(caption.color, 'parchment');
  return (
    <div style={{ position: 'absolute', ...place, display: 'flex', justifyContent: format === 'vertical' ? 'flex-start' : 'center', opacity: inPart * outPart, pointerEvents: 'none' }}>
      <div style={{ display: 'inline-flex', flexDirection: 'column', alignItems: format === 'vertical' ? 'flex-start' : 'center', padding: `${10 * k}px ${26 * k}px ${12 * k}px`, borderRadius: 16 * k, background: 'rgba(14,9,20,0.66)', boxShadow: '0 0 28px 10px rgba(14,9,20,0.5)' }}>
        <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: main, lineHeight: 1.08, color: tint, textShadow: SHADOW, letterSpacing: '0.005em', textAlign: format === 'vertical' ? 'left' : 'center', whiteSpace: 'pre-line' }}>{text}</div>
        {subText ? <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: second, lineHeight: 1.1, color: COLORS.parchment, textShadow: SHADOW, marginTop: 4 * k, textAlign: format === 'vertical' ? 'left' : 'center', whiteSpace: 'pre-line' }}>{subText}</div> : null}
      </div>
    </div>
  );
};

/** The end card: key art and wordmark from its first frame, then the promise and the call to action. It holds to the last frame. */
const EndCardV4View: React.FC<{ placed: Placed; edit: EditV4; format: FormatName }> = ({ placed, edit, format }) => {
  const frame = useCurrentFrame();
  const { width, height } = useVideoConfig();
  const card = edit.v4?.end_card ?? { lines: [], cta: '' };
  const lines = card.formats?.[format]?.lines ?? card.lines;
  const k = format === 'steam' ? 1 : 0.9;
  const mark = interpolate(frame, [0, 12], [0.35, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.out(Easing.cubic) });
  const promise = interpolate(frame, [8, 18], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const cta = interpolate(frame, [20, 30], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const zoom = 1.03 + 0.03 * (frame / Math.max(1, placed.frames));
  return (
    <AbsoluteFill style={{ backgroundColor: COLORS.ink }}>
      <Img src={staticFile('art/TITLE-KEYART.jpg')} style={{ position: 'absolute', width, height, objectFit: 'cover', transform: `scale(${zoom})`, filter: 'brightness(0.5)' }} />
      <AbsoluteFill style={{ background: 'radial-gradient(ellipse at center, rgba(20,16,28,0.1) 0%, rgba(20,16,28,0.72) 100%)' }} />
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', flexDirection: 'column', padding: `${height * SAFE}px ${width * SAFE}px` }}>
        <Img src={staticFile('art/LOGO-WORDMARK.png')} style={{ width: Math.min(width * 0.8, 1040), opacity: mark, transform: `scale(${0.97 + 0.03 * mark})` }} />
        <div style={{ marginTop: 34 * k, opacity: promise, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 6 * k }}>
          {lines.map((line, index) => (
            <div key={index} style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: 58 * k, lineHeight: 1.1, color: COLORS.parchment, textShadow: SHADOW, textAlign: 'center' }}>{line}</div>
          ))}
        </div>
        {card.cta ? (
          <div style={{ marginTop: 44 * k, opacity: cta, transform: `scale(${0.96 + 0.04 * cta})`, padding: `${12 * k}px ${44 * k}px ${14 * k}px`, borderRadius: 18 * k, background: COLORS.gold, boxShadow: '0 6px 28px rgba(8,5,14,0.7)' }}>
            <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: 70 * k, lineHeight: 1.05, color: COLORS.ink, textAlign: 'center' }}>{card.cta}</div>
          </div>
        ) : null}
      </AbsoluteFill>
    </AbsoluteFill>
  );
};

export const TrailerV4: React.FC<TrailerV4Props> = ({ edit, durations, format }) => {
  const { fps } = useVideoConfig();
  const timeline = buildTimeline(edit, durations);
  return (
    <AbsoluteFill style={{ backgroundColor: COLORS.ink }}>
      {timeline.clips.map((placed) => (
        <Sequence key={placed.index} from={placed.start} durationInFrames={placed.frames} name={placed.clip.shot ?? placed.clip.card ?? 'clip'}>
          {placed.clip.shot ? <ShotV4 placed={placed} format={format} edit={edit} /> : <EndCardV4View placed={placed} edit={edit} format={format} />}
        </Sequence>
      ))}
      {(edit.v4?.captions ?? []).map((caption, index) => {
        const lead = caption.kind === 'stamp' ? 5 : 0;
        const from = Math.round(caption.at * fps) - lead;
        const frames = Math.max(1, Math.round(caption.for * fps)) + lead;
        return (
          <Sequence key={`caption${index}`} from={from} durationInFrames={frames} name={`caption ${caption.text}`}>
            <CaptionV4View caption={caption} format={format} edit={edit} />
          </Sequence>
        );
      })}
    </AbsoluteFill>
  );
};
