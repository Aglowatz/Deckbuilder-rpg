// Trailer V6 (Jan 2), "longer shots": the V6 cut's own picture (docs/trailer/v6_brief.md, "Picture").
//   - few, long clips: a clip may dissolve in (`transition: "crossfade"`) from the one before it, which keeps playing underneath;
//   - the game's name is the largest text of the opening ("Welcome to" small, THE WAYWARD PATH in the display font);
//   - the set-up is a still of the game's own art with a slow push, then the four Path icons and names arriving together;
//   - Path names: the display font (Cinzel), upper case, in the Path's colour, with its icon; the tagline under it may arrive in parts,
//     each on the frame its action happens. There is NO stamp graphic in V6: the Necrocrat line is a caption and a sound;
//   - every other caption is clean semibold (Alegreya Sans Bold), inside the 6 % title-safe margin, at most two lines;
//   - the end card holds still: key art, wordmark, the line under it, the call to action;
//   - square and vertical are framed by hand per clip; on a phone the caption sits above the play area.
// The sound is not mixed here: trailer/scripts/v5/mix.py writes the stems and the mix, render_v5.mjs lays the mix under the picture.
import React from 'react';
import { AbsoluteFill, Easing, Img, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import { BODY_FONT, COLORS, TITLE_FONT, color, loadFonts } from './style.ts';
import { FORMATS, buildTimeline } from './timeline.ts';
import type { Clip, Edit, FormatName, Placed } from './timeline.ts';

loadFonts();

type Framing = { zoom?: number; focus?: [number, number]; push?: number };
type ClipV6 = Framing & { formats?: Partial<Record<FormatName, Framing>> };
type Where = 'top' | 'bottom' | 'center';

type Part = { text: string; at?: number };
type CaptionV6 = {
  at: number;
  for: number;
  text: string;
  /** line: a second line under the first (arrives `sub_at` seconds in); title: the line under the game's name */
  sub?: string;
  sub_at?: number;
  /** title: the small words over the name ("Welcome to") */
  over?: string;
  /** path: a tagline that arrives in parts, each `at` seconds after the caption starts */
  parts?: Part[];
  /** line: a sentence; path: a Path's name, icon and tagline; title: the game's name over the footage */
  kind?: 'line' | 'path' | 'title';
  position?: Where;
  color?: string;
  icon?: string;
  formats?: Partial<Record<FormatName, { position?: Where; hide?: boolean; text?: string; sub?: string }>>;
};

type SetupV6 = { image: string; icons_at: number; paths: { name: string; icon: string; color: string }[] };
type EndCardV6 = { tagline: string; cta: string; note?: string };

export type EditV6 = Edit & { v6?: { captions?: CaptionV6[]; setup?: SetupV6; end_card?: EndCardV6; vertical?: { play_top?: number; play_height?: number } } };
export type TrailerV6Props = { edit: EditV6; durations: Record<string, number>; format: FormatName };

const INK = 'rgba(10,6,16,';
const SHADOW = `0 3px 0 ${INK}0.95), 0 0 8px ${INK}0.95), 0 0 22px ${INK}0.85), 0 0 44px ${INK}0.6)`;
const SAFE = 0.06;
const CLAMP = { extrapolateLeft: 'clamp' as const, extrapolateRight: 'clamp' as const };
const EASE = { ...CLAMP, easing: Easing.out(Easing.cubic) };

function playArea(format: FormatName, edit: EditV6): { x: number; y: number; w: number; h: number } {
  const { width, height } = FORMATS[format];
  if (format === 'vertical') return { x: 0, y: edit.v6?.vertical?.play_top ?? 520, w: width, h: edit.v6?.vertical?.play_height ?? 1020 };
  return { x: 0, y: 0, w: width, h: height };
}

function framingOf(clip: Clip, format: FormatName): Framing {
  const own = ((clip as Clip & { v6?: ClipV6 }).v6 ?? {}) as ClipV6;
  const forFormat = own.formats?.[format] ?? {};
  return { zoom: forFormat.zoom ?? own.zoom ?? 1, focus: forFormat.focus ?? own.focus ?? [0.5, 0.5], push: forFormat.push ?? own.push ?? 0 };
}

function filmBox(area: { w: number; h: number }, zoom: number, focus: [number, number]): { left: number; top: number; width: number; height: number } {
  const scale = Math.max(area.w / 1920, area.h / 1080) * zoom;
  const width = 1920 * scale;
  const height = 1080 * scale;
  const left = Math.min(0, Math.max(area.w - width, area.w / 2 - focus[0] * width));
  const top = Math.min(0, Math.max(area.h - height, area.h / 2 - focus[1] * height));
  return { left, top, width, height };
}

/** A clip's opacity: 1, or its dissolve in over `fadeIn` frames. */
function useDissolve(placed: Placed): number {
  const frame = useCurrentFrame();
  return placed.fadeIn > 0 ? interpolate(frame, [0, placed.fadeIn], [0, 1], { ...CLAMP, easing: Easing.inOut(Easing.quad) }) : 1;
}

const ShotV6: React.FC<{ placed: Placed; format: FormatName; edit: EditV6 }> = ({ placed, format, edit }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const clip = placed.clip;
  const area = playArea(format, edit);
  const framing = framingOf(clip, format);
  const push = 1 + (framing.push ?? 0) * (frame / Math.max(1, placed.frames));
  const box = filmBox(area, (framing.zoom ?? 1) * push, framing.focus ?? [0.5, 0.5]);
  const src = staticFile(`shots/${clip.shot}.mp4`);
  const trim = Math.round(placed.sourceIn * fps);
  const opacity = useDissolve(placed);
  return (
    <AbsoluteFill style={{ opacity }}>
      {format === 'vertical' ? (
        <OffthreadVideo src={src} trimBefore={trim} playbackRate={placed.speed} muted style={{ position: 'absolute', left: -1166, top: 0, width: 3413, height: 1920, maxWidth: 'none', filter: 'blur(38px) brightness(0.34) saturate(0.9)' }} />
      ) : null}
      <div style={{ position: 'absolute', left: area.x, top: area.y, width: area.w, height: area.h, overflow: 'hidden', boxShadow: format === 'vertical' ? `0 0 0 2px rgba(244,206,120,0.25), 0 10px 40px ${INK}0.8)` : undefined }}>
        <OffthreadVideo src={src} trimBefore={trim} playbackRate={placed.speed} muted style={{ position: 'absolute', left: box.left, top: box.top, width: box.width, height: box.height, maxWidth: 'none' }} />
      </div>
    </AbsoluteFill>
  );
};

/** The set-up: a still of the game's art, pushed in slowly; then the four Path icons and names, together. */
const SetupV6View: React.FC<{ placed: Placed; edit: EditV6; format: FormatName }> = ({ placed, edit, format }) => {
  const frame = useCurrentFrame();
  const { fps, width, height } = useVideoConfig();
  const setup = edit.v6?.setup;
  const opacity = useDissolve(placed);
  if (!setup) return <AbsoluteFill style={{ backgroundColor: COLORS.ink }} />;
  const zoom = 1.02 + 0.07 * (frame / Math.max(1, placed.frames + placed.tail));
  const from = Math.round(setup.icons_at * fps);
  const show = interpolate(frame, [from, from + 12], [0, 1], EASE);
  const steam = format === 'steam';
  const size = steam ? 210 : 170;
  const nameSize = steam ? 40 : 44;   // REFUSEMANCERS must fit its column
  return (
    <AbsoluteFill style={{ backgroundColor: COLORS.ink, opacity }}>
      <Img src={staticFile(`art/${setup.image}`)} style={{ position: 'absolute', width, height, objectFit: 'cover', transform: `scale(${zoom})`, transformOrigin: '62% 38%' }} />
      <AbsoluteFill style={{ background: `linear-gradient(to bottom, ${INK}0) 45%, ${INK}0.75) 100%)` }} />
      <AbsoluteFill style={{ backgroundColor: `${INK}1)`, opacity: 0.5 * show }} />
      <div style={{ position: 'absolute', left: width * SAFE, right: width * SAFE, top: steam ? height * 0.2 : height * 0.16, display: 'grid', gridTemplateColumns: steam ? 'repeat(4, 1fr)' : 'repeat(2, 1fr)', rowGap: 40, justifyItems: 'center' }}>
        {setup.paths.map((path, index) => {
          const tint = color(path.color, 'gold');
          return (
            <div key={index} style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', opacity: show, transform: `translateY(${(1 - show) * 26}px) scale(${0.86 + 0.14 * show})` }}>
              <Img src={staticFile(`art/${path.icon}`)} style={{ width: size, height: size, filter: `drop-shadow(0 6px 16px ${INK}0.9)) drop-shadow(0 0 26px ${tint}66)` }} />
              <div style={{ marginTop: 18, fontFamily: TITLE_FONT, fontWeight: 900, fontSize: nameSize, letterSpacing: '0.03em', color: tint, textTransform: 'uppercase', textShadow: SHADOW, WebkitTextStroke: `1.5px ${INK}0.9)`, paintOrder: 'stroke fill' }}>{path.name}</div>
            </div>
          );
        })}
      </div>
    </AbsoluteFill>
  );
};

const CaptionV6View: React.FC<{ caption: CaptionV6; format: FormatName }> = ({ caption, format }) => {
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
  const marginX = width * SAFE;
  const marginY = height * SAFE;
  const inPart = interpolate(frame, [0, 8], [0, 1], EASE);
  const outPart = interpolate(frame, [frames - 8, frames], [1, 0], CLAMP);
  const subFrom = Math.round((caption.sub_at ?? 0.4) * fps);
  const subShow = interpolate(frame, [subFrom, subFrom + 8], [0, 1], EASE);
  const topBand = format !== 'vertical' ? (
    <div style={{ position: 'absolute', left: 0, right: 0, top: 0, height: height * 0.4, background: `linear-gradient(to bottom, ${INK}0.88) 0%, ${INK}0.64) 55%, ${INK}0) 100%)`, opacity: inPart * outPart }} />
  ) : null;

  if (kind === 'title') {
    // the game's name: as wide as the safe area allows on a phone
    const nameSize = steam ? 136 : Math.min(104, (width - 2 * marginX) / (text.length * 0.7));
    const top = format === 'vertical' ? 150 : marginY - 10 * k;
    return (
      <>
        {topBand}
        <div style={{ position: 'absolute', left: marginX, right: marginX, top, display: 'flex', flexDirection: 'column', alignItems: 'center', opacity: outPart, pointerEvents: 'none' }}>
          {caption.over ? <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: steam ? 58 : 48, lineHeight: 1.1, color: COLORS.parchment, textShadow: SHADOW, opacity: inPart }}>{caption.over}</div> : null}
          <div style={{ fontFamily: TITLE_FONT, fontWeight: 900, fontSize: nameSize, lineHeight: 1.05, letterSpacing: '0.03em', color: COLORS.gold, textTransform: 'uppercase', textShadow: SHADOW, WebkitTextStroke: `${Math.max(1.5, nameSize * 0.014)}px ${INK}0.9)`, paintOrder: 'stroke fill', textAlign: 'center', opacity: Math.min(1, inPart * 1.4), transform: `scale(${1.12 - 0.12 * inPart})`, whiteSpace: steam ? 'nowrap' : 'normal' }}>{text}</div>
          {subText ? <div style={{ marginTop: 10 * k, fontFamily: BODY_FONT, fontWeight: 700, fontSize: steam ? 60 : 48, lineHeight: 1.12, color: COLORS.parchment, textShadow: SHADOW, textAlign: 'center', opacity: subShow, transform: `translateY(${(1 - subShow) * 12}px)` }}>{subText}</div> : null}
        </div>
      </>
    );
  }

  if (kind === 'path') {
    const tint = color(caption.color, 'gold');
    const nameSize = steam ? 128 : Math.min(100, (width - 2 * marginX - 150) / (text.length * 0.78));
    const iconSize = nameSize * 1.12;
    const tagSize = steam ? 64 : 50;
    const parts = caption.parts ?? (subText ? [{ text: subText, at: 0.4 }] : []);
    const top = format === 'vertical' ? 190 : marginY - 14 * k;
    return (
      <>
        {topBand}
        <div style={{ position: 'absolute', left: marginX, right: marginX, top, display: 'flex', flexDirection: 'column', alignItems: 'center', opacity: outPart, pointerEvents: 'none' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: nameSize * 0.2, opacity: Math.min(1, inPart * 1.4), transform: `scale(${1.18 - 0.18 * inPart})`, transformOrigin: '50% 60%' }}>
            {caption.icon ? <Img src={staticFile(`art/${caption.icon}`)} style={{ width: iconSize, height: iconSize, filter: `drop-shadow(0 4px 10px ${INK}0.9))` }} /> : null}
            <div style={{ fontFamily: TITLE_FONT, fontWeight: 900, fontSize: nameSize, lineHeight: 1, letterSpacing: '0.035em', color: tint, textTransform: 'uppercase', textShadow: SHADOW, WebkitTextStroke: `${Math.max(1.5, nameSize * 0.014)}px ${INK}0.9)`, paintOrder: 'stroke fill' }}>{text}</div>
          </div>
          <div style={{ width: nameSize * text.length * 0.5, height: 6 * k, marginTop: 8 * k, borderRadius: 3, background: tint, opacity: 0.9 * inPart, transform: `scaleX(${inPart})`, boxShadow: `0 2px 8px ${INK}0.9)` }} />
          <div style={{ marginTop: 12 * k, display: 'flex', flexWrap: 'wrap', justifyContent: 'center', columnGap: tagSize * 0.34, minHeight: tagSize * 1.2 }}>
            {parts.map((part, index) => {
              const from = Math.round((part.at ?? 0) * fps);
              const show = interpolate(frame, [from, from + 7], [0, 1], EASE);
              return (
                <div key={index} style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: tagSize, lineHeight: 1.15, color: COLORS.parchment, textShadow: SHADOW, opacity: show, transform: `translateY(${(1 - show) * 12}px)`, whiteSpace: 'nowrap' }}>{part.text}</div>
              );
            })}
          </div>
        </div>
      </>
    );
  }

  const position = forFormat.position ?? caption.position ?? 'bottom';
  const place: React.CSSProperties =
    format === 'vertical'
      ? { top: 250, left: 70, right: 70 }
      : position === 'top'
        ? { top: marginY, left: marginX, right: marginX }
        : position === 'center'
          ? { top: 0, bottom: 0, left: marginX, right: marginX, alignItems: 'center' }
          : { bottom: marginY, left: marginX, right: marginX };
  const longest = Math.max(...text.split('\n').map((line) => line.length));
  const main = (steam ? 84 : 64) * (longest > 40 ? 0.8 : longest > 32 ? 0.9 : 1);
  const second = (steam ? 84 : 64) * ((subText ?? '').length > 40 ? 0.8 : (subText ?? '').length > 32 ? 0.9 : 1);
  const tint = color(caption.color, 'parchment');
  return (
    <div style={{ position: 'absolute', ...place, display: 'flex', justifyContent: 'center', opacity: inPart * outPart, pointerEvents: 'none' }}>
      <div style={{ display: 'inline-flex', flexDirection: 'column', alignItems: 'center', padding: `${12 * k}px ${44 * k}px ${16 * k}px`, borderRadius: 22 * k, background: `${INK}0.66)`, boxShadow: `0 0 34px 16px ${INK}0.5)`, transform: `translateY(${(1 - inPart) * (position === 'top' ? -14 : 14)}px)` }}>
        <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: main, lineHeight: 1.1, color: tint, textShadow: SHADOW, textAlign: 'center', whiteSpace: 'pre-line' }}>{text}</div>
        {subText ? <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: second, lineHeight: 1.1, color: COLORS.gold, textShadow: SHADOW, marginTop: 4 * k, textAlign: 'center', whiteSpace: 'pre-line', opacity: subShow }}>{subText}</div> : null}
      </div>
    </div>
  );
};

/** The end card: key art and wordmark, held still; the line under the name; the call to action. */
const EndCardV6View: React.FC<{ placed: Placed; edit: EditV6; format: FormatName }> = ({ placed, edit, format }) => {
  const frame = useCurrentFrame();
  const { width, height } = useVideoConfig();
  const card = edit.v6?.end_card ?? { tagline: '', cta: '' };
  const k = format === 'steam' ? 1 : 0.82;
  const opacity = useDissolve(placed);
  const mark = interpolate(frame, [0, 14], [0, 1], EASE);
  const tag = interpolate(frame, [22, 36], [0, 1], EASE);
  const cta = interpolate(frame, [56, 70], [0, 1], EASE);
  const note = interpolate(frame, [76, 90], [0, 1], EASE);
  return (
    <AbsoluteFill style={{ backgroundColor: COLORS.ink, opacity }}>
      <Img src={staticFile('art/TITLE-KEYART.jpg')} style={{ position: 'absolute', width, height, objectFit: 'cover', transform: 'scale(1.04)', filter: 'brightness(0.6)' }} />
      <AbsoluteFill style={{ background: 'radial-gradient(ellipse at center, rgba(20,16,28,0.2) 0%, rgba(20,16,28,0.8) 100%)' }} />
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', flexDirection: 'column', padding: `${height * SAFE}px ${width * SAFE}px` }}>
        <Img src={staticFile('art/LOGO-WORDMARK.png')} style={{ width: Math.min(width * 0.82, 1040), opacity: mark, transform: `scale(${1.06 - 0.06 * mark})` }} />
        <div style={{ marginTop: 26 * k, opacity: tag, transform: `translateY(${(1 - tag) * 10}px)`, fontFamily: BODY_FONT, fontWeight: 700, fontSize: 60 * k, lineHeight: 1.15, color: COLORS.parchment, textShadow: SHADOW, textAlign: 'center', maxWidth: width * 0.86 }}>{card.tagline}</div>
        {card.cta ? (
          <div style={{ marginTop: 44 * k, opacity: cta, transform: `scale(${0.94 + 0.06 * cta})`, padding: `${12 * k}px ${52 * k}px ${14 * k}px`, borderRadius: 18 * k, background: COLORS.gold, boxShadow: `0 6px 28px ${INK}0.7)` }}>
            <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: 70 * k, lineHeight: 1.05, color: COLORS.ink, textAlign: 'center' }}>{card.cta}</div>
          </div>
        ) : null}
        {card.note ? <div style={{ marginTop: 22 * k, opacity: note, fontFamily: BODY_FONT, fontWeight: 700, fontSize: 46 * k, color: COLORS.gold, textShadow: SHADOW, textAlign: 'center' }}>{card.note}</div> : null}
      </AbsoluteFill>
    </AbsoluteFill>
  );
};

export const TrailerV6: React.FC<TrailerV6Props> = ({ edit, durations, format }) => {
  const { fps } = useVideoConfig();
  const timeline = buildTimeline(edit, durations);
  return (
    <AbsoluteFill style={{ backgroundColor: COLORS.ink }}>
      {timeline.clips.map((placed) => (
        <Sequence key={placed.index} from={placed.start} durationInFrames={placed.frames + placed.tail} name={placed.clip.shot ?? placed.clip.card ?? 'clip'}>
          {placed.clip.shot ? <ShotV6 placed={placed} format={format} edit={edit} /> : placed.clip.card === 'title' ? <SetupV6View placed={placed} edit={edit} format={format} /> : <EndCardV6View placed={placed} edit={edit} format={format} />}
        </Sequence>
      ))}
      {(edit.v6?.captions ?? []).map((caption, index) => (
        <Sequence key={`caption${index}`} from={Math.round(caption.at * fps)} durationInFrames={Math.max(1, Math.round(caption.for * fps))} name={`caption ${caption.text}`}>
          <CaptionV6View caption={caption} format={format} />
        </Sequence>
      ))}
    </AbsoluteFill>
  );
};
