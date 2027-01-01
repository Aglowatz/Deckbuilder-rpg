// Trailer V5 (Jan 1), "Welcome to Pathordia": the V5 cut's own picture (docs/trailer/v5_brief.md, "Typography").
//   - Path names are the largest text after the logo: the game's display font (Cinzel), upper case, in the Path's colour, with its icon;
//     the tagline sits under the name in the same font and may arrive in parts ("Pump Iron." ... "Get stronger."), each part on the
//     frame its action happens;
//   - every other caption is clean semibold (Alegreya Sans Bold), one idea at a time, inside the 6 % title-safe margin;
//   - the Necrocrat stamp LANDS on the frame its sound lands;
//   - insets magnify an area of the SAME frame of the game's own HUD (a resource counter), never a drawn one;
//   - square and vertical are framed by hand per clip; on a phone the caption sits above the play area.
// The sound is not mixed here: trailer/scripts/v5/mix.py writes the stems and the mix, render_v5.mjs lays the mix under the picture.
import React from 'react';
import { AbsoluteFill, Easing, Img, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import { BODY_FONT, COLORS, TITLE_FONT, color, loadFonts } from './style.ts';
import { FORMATS, buildTimeline } from './timeline.ts';
import type { Clip, Edit, FormatName, Placed } from './timeline.ts';

loadFonts();

type Rect = [number, number, number, number];
type Inset = { src: Rect; dst: Rect; at?: number; for?: number; label?: string; color?: string; hold?: boolean };
type Framing = { zoom?: number; focus?: [number, number]; insets?: Inset[]; push?: number };
type ClipV5 = Framing & { formats?: Partial<Record<FormatName, Framing>>; flash?: boolean };

type Part = { text: string; at?: number };
type CaptionV5 = {
  at: number;
  for: number;
  text: string;
  sub?: string;
  /** a tagline that arrives in parts: each part appears `at` seconds after the caption starts and stays */
  parts?: Part[];
  /** line: a sentence; path: a Path's name, icon and tagline; stamp: the rubber stamp (`at` is the frame it LANDS);
   *  call: a large centred line in the display font; count: a big figure with a word under it */
  kind?: 'line' | 'path' | 'stamp' | 'call' | 'count';
  position?: 'top' | 'bottom' | 'center';
  color?: string;
  /** path: the icon file in public/art (ICON-B.png ...) */
  icon?: string;
  formats?: Partial<Record<FormatName, { position?: 'top' | 'bottom' | 'center'; hide?: boolean; text?: string; sub?: string }>>;
};

type EndCardV5 = { tagline: string; promise: string; cta: string };

export type EditV5 = Edit & { v5?: { captions?: CaptionV5[]; end_card?: EndCardV5; vertical?: { play_top?: number; play_height?: number } } };
export type TrailerV5Props = { edit: EditV5; durations: Record<string, number>; format: FormatName };

const INK = 'rgba(10,6,16,';
const SHADOW = `0 3px 0 ${INK}0.95), 0 0 8px ${INK}0.95), 0 0 22px ${INK}0.85), 0 0 44px ${INK}0.6)`;
const SAFE = 0.06;

function playArea(format: FormatName, edit: EditV5): { x: number; y: number; w: number; h: number } {
  const { width, height } = FORMATS[format];
  if (format === 'vertical') {
    const top = edit.v5?.vertical?.play_top ?? 520;
    const tall = edit.v5?.vertical?.play_height ?? 1020;
    return { x: 0, y: top, w: width, h: tall };
  }
  return { x: 0, y: 0, w: width, h: height };
}

function framingOf(clip: Clip, format: FormatName): Framing {
  const own = ((clip as Clip & { v5?: ClipV5 }).v5 ?? {}) as ClipV5;
  const forFormat = own.formats?.[format] ?? {};
  return {
    zoom: forFormat.zoom ?? own.zoom ?? 1,
    focus: forFormat.focus ?? own.focus ?? [0.5, 0.5],
    insets: forFormat.insets ?? (format === 'steam' ? own.insets ?? [] : []),
    push: forFormat.push ?? own.push ?? 0,
  };
}

function filmBox(area: { w: number; h: number }, zoom: number, focus: [number, number]): { left: number; top: number; width: number; height: number } {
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
  void sh;
  const scale = dw / sw;
  const appear = inset.hold ? 1 : interpolate(frame, [from, from + 5], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.out(Easing.cubic) });
  const leave = until >= frames ? 1 : interpolate(frame, [until - 4, until], [1, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const ring = color(inset.color, 'parchment');
  return (
    <div style={{ position: 'absolute', left: dx, top: dy, width: dw, height: dh, opacity: appear * leave, transform: `scale(${0.92 + 0.08 * appear})`, borderRadius: 16, overflow: 'hidden', border: `4px solid ${ring}`, boxShadow: `0 8px 30px ${INK}0.8)`, background: COLORS.ink }}>
      <OffthreadVideo
        src={staticFile(`shots/${shot}.mp4`)}
        trimBefore={Math.round(sourceIn * fps)}
        playbackRate={speed}
        muted
        style={{ position: 'absolute', left: -sx * scale, top: -sy * scale, width: 1920 * scale, height: 1080 * scale, maxWidth: 'none' }}
      />
      {inset.label ? (
        <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, padding: '2px 10px 5px', background: `${INK}0.82)`, fontFamily: BODY_FONT, fontWeight: 700, fontSize: 30, color: ring, textAlign: 'center' }}>{inset.label}</div>
      ) : null}
    </div>
  );
};

const ShotV5: React.FC<{ placed: Placed; format: FormatName; edit: EditV5 }> = ({ placed, format, edit }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const clip = placed.clip;
  const own = ((clip as Clip & { v5?: ClipV5 }).v5 ?? {}) as ClipV5;
  const area = playArea(format, edit);
  const framing = framingOf(clip, format);
  const push = 1 + (framing.push ?? 0) * (frame / Math.max(1, placed.frames));
  const box = filmBox(area, (framing.zoom ?? 1) * push, framing.focus ?? [0.5, 0.5]);
  const src = staticFile(`shots/${clip.shot}.mp4`);
  const trim = Math.round(placed.sourceIn * fps);
  // `flash`: two bright frames on a hard cut into a section (a cut that must be felt with the sound off)
  const flash = own.flash ? interpolate(frame, [0, 5], [0.55, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' }) : 0;
  return (
    <AbsoluteFill>
      {format === 'vertical' ? (
        <OffthreadVideo src={src} trimBefore={trim} playbackRate={placed.speed} muted style={{ position: 'absolute', left: -1166, top: 0, width: 3413, height: 1920, maxWidth: 'none', filter: 'blur(38px) brightness(0.34) saturate(0.9)' }} />
      ) : null}
      <div style={{ position: 'absolute', left: area.x, top: area.y, width: area.w, height: area.h, overflow: 'hidden', boxShadow: format === 'vertical' ? `0 0 0 2px rgba(244,206,120,0.25), 0 10px 40px ${INK}0.8)` : undefined }}>
        <OffthreadVideo src={src} trimBefore={trim} playbackRate={placed.speed} muted style={{ position: 'absolute', left: box.left, top: box.top, width: box.width, height: box.height, maxWidth: 'none' }} />
      </div>
      {(framing.insets ?? []).map((inset, index) => (
        <InsetView key={index} inset={inset} shot={clip.shot as string} sourceIn={placed.sourceIn} speed={placed.speed} frames={placed.frames} />
      ))}
      {flash > 0 ? <AbsoluteFill style={{ backgroundColor: '#fff6e0', opacity: flash }} /> : null}
    </AbsoluteFill>
  );
};

const CaptionV5View: React.FC<{ caption: CaptionV5; format: FormatName; edit: EditV5 }> = ({ caption, format, edit }) => {
  const frame = useCurrentFrame();
  const { fps, width, height } = useVideoConfig();
  const frames = Math.max(1, Math.round(caption.for * fps));
  const forFormat = caption.formats?.[format] ?? {};
  if (forFormat.hide) return null;
  const kind = caption.kind ?? 'line';
  const text = forFormat.text ?? caption.text;
  const subText = forFormat.sub ?? caption.sub;
  const steam = format === 'steam';
  const k = width / (steam ? 1920 : 1080);
  const area = playArea(format, edit);
  const marginX = width * SAFE;
  const marginY = height * SAFE;

  if (kind === 'stamp') {
    const LEAD = 5;
    const land = interpolate(frame, [0, LEAD], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.in(Easing.quad) });
    const settle = interpolate(frame, [LEAD, LEAD + 4], [1.06, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
    const out = interpolate(frame, [frames + LEAD - 4, frames + LEAD], [1, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
    const ink = color(caption.color, 'necrocrat');
    const wide = width * (steam ? 0.4 : 0.7);
    const size = wide / (text.length * 0.78);
    const place: React.CSSProperties = format === 'vertical' ? { left: (width - wide) / 2, top: 330 } : steam ? { left: (width - wide) / 2, top: height * 0.285 } : { left: (width - wide) / 2, top: height * 0.25 };
    return (
      <div style={{ position: 'absolute', ...place, width: wide, opacity: Math.min(1, land * 1.6) * out, transform: `rotate(-5deg) scale(${(2.2 - 1.2 * land) * settle})`, transformOrigin: '50% 50%', border: `${size * 0.1}px solid ${ink}`, borderRadius: size * 0.2, padding: `${size * 0.08}px 0 ${size * 0.16}px`, background: `${INK}0.82)`, boxShadow: `inset 0 0 0 ${size * 0.035}px ${INK}0.82), inset 0 0 0 ${size * 0.07}px ${ink}, 0 10px 40px ${INK}0.7)`, boxSizing: 'border-box' }}>
        <div style={{ fontFamily: TITLE_FONT, fontWeight: 900, fontSize: size, letterSpacing: '0.04em', color: ink, textTransform: 'uppercase', textAlign: 'center', lineHeight: 1.05 }}>{text}</div>
      </div>
    );
  }

  const outPart = interpolate(frame, [frames - 5, frames], [1, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });

  if (kind === 'path') {
    const tint = color(caption.color, 'gold');
    const slam = interpolate(frame, [0, 7], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.out(Easing.cubic) });
    // the name: as wide as the longest Path name allows inside the safe area
    const nameSize = steam ? 132 : Math.min(100, (width - 2 * marginX - 150) / (text.length * 0.78));
    const iconSize = nameSize * 1.12;
    const tagSize = steam ? 62 : 50;
    const parts = caption.parts ?? (subText ? [{ text: subText, at: 0.25 }] : []);
    const top = format === 'vertical' ? 190 : marginY - 14 * k;
    return (
      <>
        {format !== 'vertical' ? <div style={{ position: 'absolute', left: 0, right: 0, top: 0, height: height * 0.36, background: `linear-gradient(to bottom, ${INK}0.86) 0%, ${INK}0.62) 55%, ${INK}0) 100%)`, opacity: slam * outPart }} /> : null}
        <div style={{ position: 'absolute', left: marginX, right: marginX, top, display: 'flex', flexDirection: 'column', alignItems: 'center', opacity: outPart, pointerEvents: 'none' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: nameSize * 0.2, opacity: Math.min(1, slam * 1.5), transform: `scale(${1.5 - 0.5 * slam})`, transformOrigin: '50% 60%' }}>
            {caption.icon ? <Img src={staticFile(`art/${caption.icon}`)} style={{ width: iconSize, height: iconSize, filter: `drop-shadow(0 4px 10px ${INK}0.9))`, transform: `rotate(${-14 + 14 * slam}deg)` }} /> : null}
            <div style={{ fontFamily: TITLE_FONT, fontWeight: 900, fontSize: nameSize, lineHeight: 1, letterSpacing: '0.035em', color: tint, textTransform: 'uppercase', textShadow: SHADOW, WebkitTextStroke: `${Math.max(1.5, nameSize * 0.014)}px ${INK}0.9)`, paintOrder: 'stroke fill' }}>{text}</div>
          </div>
          <div style={{ width: nameSize * text.length * 0.5, height: 6 * k, marginTop: 8 * k, borderRadius: 3, background: tint, opacity: 0.9 * slam, transform: `scaleX(${slam})`, boxShadow: `0 2px 8px ${INK}0.9)` }} />
          <div style={{ marginTop: 12 * k, display: 'flex', flexWrap: 'wrap', justifyContent: 'center', columnGap: tagSize * 0.38, minHeight: tagSize * 1.2 }}>
            {parts.map((part, index) => {
              const from = Math.round((part.at ?? 0) * fps);
              const show = interpolate(frame, [from, from + 5], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.out(Easing.cubic) });
              return (
                <div key={index} style={{ fontFamily: TITLE_FONT, fontWeight: 700, fontSize: tagSize, lineHeight: 1.15, color: COLORS.parchment, textShadow: SHADOW, opacity: show, transform: `translateY(${(1 - show) * 14}px) scale(${1.12 - 0.12 * show})`, whiteSpace: 'nowrap' }}>{part.text}</div>
              );
            })}
          </div>
        </div>
      </>
    );
  }

  const inPart = interpolate(frame, [0, 5], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.out(Easing.cubic) });
  const position = forFormat.position ?? caption.position ?? 'bottom';
  const place: React.CSSProperties =
    format === 'vertical'
      ? { top: kind === 'call' || kind === 'count' ? 250 : 270, left: 70, right: 70 }
      : position === 'top'
        ? { top: marginY, left: marginX, right: marginX }
        : position === 'center'
          ? { top: 0, bottom: 0, left: marginX, right: marginX, alignItems: 'center' }
          : { bottom: marginY, left: marginX, right: marginX };
  void area;

  if (kind === 'call' || kind === 'count') {
    const tint = color(caption.color, 'gold');
    const size = (kind === 'count' ? (steam ? 190 : 150) : steam ? 124 : 92) * (text.length > 20 ? 0.86 : 1);
    return (
      <div style={{ position: 'absolute', ...place, display: 'flex', justifyContent: 'center', opacity: outPart, pointerEvents: 'none' }}>
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', opacity: Math.min(1, inPart * 1.5), transform: `scale(${1.35 - 0.35 * inPart})`, padding: `${18 * k}px ${60 * k}px`, background: `radial-gradient(ellipse at center, ${INK}0.8) 0%, ${INK}0.55) 55%, ${INK}0) 75%)` }}>
          <div style={{ fontFamily: TITLE_FONT, fontWeight: 900, fontSize: size, lineHeight: 1.02, letterSpacing: '0.02em', color: tint, textShadow: SHADOW, WebkitTextStroke: `2px ${INK}0.9)`, paintOrder: 'stroke fill', textAlign: 'center', whiteSpace: 'pre-line' }}>{text}</div>
          {subText ? <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: (steam ? 64 : 52), lineHeight: 1.1, color: COLORS.parchment, textShadow: SHADOW, marginTop: 6 * k, textAlign: 'center' }}>{subText}</div> : null}
        </div>
      </div>
    );
  }

  const main = (steam ? 88 : 68) * (text.length > 34 ? 0.84 : 1);
  const second = steam ? 62 : 50;
  const tint = color(caption.color, 'parchment');
  const subFrom = 14;
  const subShow = interpolate(frame, [subFrom, subFrom + 5], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  return (
    <div style={{ position: 'absolute', ...place, display: 'flex', justifyContent: 'center', opacity: inPart * outPart, pointerEvents: 'none' }}>
      <div style={{ display: 'inline-flex', flexDirection: 'column', alignItems: 'center', padding: `${12 * k}px ${40 * k}px ${16 * k}px`, borderRadius: 22 * k, background: `${INK}0.62)`, boxShadow: `0 0 34px 16px ${INK}0.5)`, transform: `translateY(${(1 - inPart) * (position === 'top' ? -16 : 16)}px)` }}>
        <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: main, lineHeight: 1.08, color: tint, textShadow: SHADOW, textAlign: 'center', whiteSpace: 'pre-line' }}>{text}</div>
        {subText ? <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: second, lineHeight: 1.12, color: COLORS.gold, textShadow: SHADOW, marginTop: 6 * k, textAlign: 'center', whiteSpace: 'pre-line', opacity: subShow }}>{subText}</div> : null}
      </div>
    </div>
  );
};

/** The end card: key art and wordmark from its first frame, then the tagline, the promise and the call to action. */
const EndCardV5View: React.FC<{ placed: Placed; edit: EditV5; format: FormatName }> = ({ placed, edit, format }) => {
  const frame = useCurrentFrame();
  const { width, height } = useVideoConfig();
  const card = edit.v5?.end_card ?? { tagline: '', promise: '', cta: '' };
  const k = format === 'steam' ? 1 : 0.82;
  const ease = { extrapolateLeft: 'clamp' as const, extrapolateRight: 'clamp' as const, easing: Easing.out(Easing.cubic) };
  const mark = interpolate(frame, [0, 10], [0.4, 1], ease);
  const tag = interpolate(frame, [10, 20], [0, 1], ease);
  const promise = interpolate(frame, [34, 46], [0, 1], ease);
  const cta = interpolate(frame, [70, 82], [0, 1], ease);
  const zoom = 1.03 + 0.04 * (frame / Math.max(1, placed.frames));
  const flash = interpolate(frame, [0, 6], [0.5, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  return (
    <AbsoluteFill style={{ backgroundColor: COLORS.ink }}>
      <Img src={staticFile('art/TITLE-KEYART.jpg')} style={{ position: 'absolute', width, height, objectFit: 'cover', transform: `scale(${zoom})`, filter: 'brightness(0.55)' }} />
      <AbsoluteFill style={{ background: 'radial-gradient(ellipse at center, rgba(20,16,28,0.15) 0%, rgba(20,16,28,0.78) 100%)' }} />
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', flexDirection: 'column', padding: `${height * SAFE}px ${width * SAFE}px` }}>
        <Img src={staticFile('art/LOGO-WORDMARK.png')} style={{ width: Math.min(width * 0.82, 1000), opacity: mark, transform: `scale(${1.12 - 0.12 * mark})` }} />
        <div style={{ marginTop: 22 * k, opacity: tag, fontFamily: TITLE_FONT, fontWeight: 700, fontSize: 50 * k, letterSpacing: '0.03em', color: COLORS.gold, textShadow: SHADOW, textAlign: 'center' }}>{card.tagline}</div>
        <div style={{ marginTop: 24 * k, opacity: promise, transform: `translateY(${(1 - promise) * 12}px)`, fontFamily: BODY_FONT, fontWeight: 700, fontSize: 52 * k, lineHeight: 1.15, color: COLORS.parchment, textShadow: SHADOW, textAlign: 'center', maxWidth: width * 0.86 }}>{card.promise}</div>
        {card.cta ? (
          <div style={{ marginTop: 40 * k, opacity: cta, transform: `scale(${0.9 + 0.1 * cta})`, padding: `${12 * k}px ${48 * k}px ${14 * k}px`, borderRadius: 18 * k, background: COLORS.gold, boxShadow: `0 6px 28px ${INK}0.7)` }}>
            <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: 66 * k, lineHeight: 1.05, color: COLORS.ink, textAlign: 'center' }}>{card.cta}</div>
          </div>
        ) : null}
      </AbsoluteFill>
      {flash > 0 ? <AbsoluteFill style={{ backgroundColor: '#fff6e0', opacity: flash }} /> : null}
    </AbsoluteFill>
  );
};

export const TrailerV5: React.FC<TrailerV5Props> = ({ edit, durations, format }) => {
  const { fps } = useVideoConfig();
  const timeline = buildTimeline(edit, durations);
  return (
    <AbsoluteFill style={{ backgroundColor: COLORS.ink }}>
      {timeline.clips.map((placed) => (
        <Sequence key={placed.index} from={placed.start} durationInFrames={placed.frames} name={placed.clip.shot ?? placed.clip.card ?? 'clip'}>
          {placed.clip.shot ? <ShotV5 placed={placed} format={format} edit={edit} /> : <EndCardV5View placed={placed} edit={edit} format={format} />}
        </Sequence>
      ))}
      {(edit.v5?.captions ?? []).map((caption, index) => {
        const lead = caption.kind === 'stamp' ? 5 : 0;
        const from = Math.round(caption.at * fps) - lead;
        const frames = Math.max(1, Math.round(caption.for * fps)) + lead;
        return (
          <Sequence key={`caption${index}`} from={from} durationInFrames={frames} name={`caption ${caption.text}`}>
            <CaptionV5View caption={caption} format={format} edit={edit} />
          </Sequence>
        );
      })}
    </AbsoluteFill>
  );
};
