import React from 'react';
import { AbsoluteFill, Audio, Img, OffthreadVideo, Sequence, interpolate, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import { CaptionView } from './Captions.tsx';
import { BODY_FONT, COLORS, TITLE_FONT, loadFonts } from './style.ts';
import { FORMATS, buildTimeline } from './timeline.ts';
import type { Edit, FormatName, Placed } from './timeline.ts';

export type TrailerProps = {
  edit: Edit;
  /** seconds of film per shot id (from the capture) */
  durations: Record<string, number>;
  format: FormatName;
  /** a label burnt into a draft (an animatic made of preview pictures); empty for a real trailer */
  watermark?: string;
};

loadFonts();

/** Where the 1920x1080 film sits in each format, around the clip's focus point. */
function framing(format: FormatName, focus: [number, number]): { left: number; top: number; width: number; height: number; safeTop: number; safeBottom: number } {
  const { width, height } = FORMATS[format];
  if (format === 'steam') return { left: 0, top: 0, width, height, safeTop: 0, safeBottom: 0 };
  // square and vertical: the film at full height of a 1080 band, the window slid sideways to the focus
  const filmWidth = 1920;
  const filmHeight = 1080;
  const left = Math.min(0, Math.max(width - filmWidth, width / 2 - focus[0] * filmWidth));
  const top = (height - filmHeight) / 2;
  return { left, top, width: filmWidth, height: filmHeight, safeTop: format === 'vertical' ? 150 : 0, safeBottom: format === 'vertical' ? 190 : 0 };
}

const ShotClip: React.FC<{ placed: Placed; format: FormatName; sfx: number }> = ({ placed, format, sfx }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const clip = placed.clip;
  const focus: [number, number] = clip.focus ?? [0.5, 0.5];
  const box = framing(format, focus);
  const total = placed.frames + placed.tail;
  const opacity = placed.fadeIn ? interpolate(frame, [0, placed.fadeIn], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' }) : 1;
  const scale = (clip.zoom ?? 1) * (1 + (clip.push ?? 0) * Math.min(1, frame / Math.max(1, placed.frames)));
  const level = (clip.volume ?? 1) * sfx;
  const edge = Math.round(0.08 * fps);
  return (
    <AbsoluteFill style={{ opacity }}>
      <div style={{ position: 'absolute', left: box.left, top: box.top, width: box.width, height: box.height, overflow: 'hidden' }}>
        <OffthreadVideo
          src={staticFile(`shots/${clip.shot}.mp4`)}
          trimBefore={Math.round(placed.sourceIn * fps)}
          playbackRate={placed.speed}
          muted={level <= 0}
          volume={(f) => level * interpolate(f, [0, edge, total - edge, total], [0, 1, 1, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' })}
          style={{ width: '100%', height: '100%', transform: `scale(${scale})`, transformOrigin: `${focus[0] * 100}% ${focus[1] * 100}%` }}
        />
      </div>
      {(clip.captions ?? []).map((caption, index) => (
        <CaptionView key={index} caption={caption} clipFrames={placed.frames} format={format} safeTop={box.safeTop} safeBottom={box.safeBottom} />
      ))}
    </AbsoluteFill>
  );
};

/** The title and end cards: the game's own title art and wordmark, in the game's fonts and colours. */
const Card: React.FC<{ placed: Placed; edit: Edit; format: FormatName }> = ({ placed, edit, format }) => {
  const frame = useCurrentFrame();
  const { fps, width, height } = useVideoConfig();
  const isEnd = placed.clip.card === 'end';
  const k = format === 'steam' ? 1 : 0.86;
  const rise = interpolate(frame, [0, Math.round(0.6 * fps)], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const later = interpolate(frame, [Math.round(0.7 * fps), Math.round(1.3 * fps)], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const last = interpolate(frame, [Math.round(1.4 * fps), Math.round(2.0 * fps)], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const opacity = placed.fadeIn ? interpolate(frame, [0, placed.fadeIn], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' }) : 1;
  const zoom = 1.04 + 0.03 * (frame / Math.max(1, placed.frames));
  const line: React.CSSProperties = { fontFamily: BODY_FONT, fontWeight: 700, color: COLORS.parchment, fontSize: 40 * k, textAlign: 'center', textShadow: '0 2px 12px rgba(10,6,16,0.9)', letterSpacing: '0.02em' };
  return (
    <AbsoluteFill style={{ backgroundColor: COLORS.ink, opacity }}>
      <Img src={staticFile('art/TITLE-KEYART.jpg')} style={{ position: 'absolute', width, height, objectFit: 'cover', transform: `scale(${zoom})`, filter: `brightness(${isEnd ? 0.42 : 0.6})` }} />
      <AbsoluteFill style={{ background: 'radial-gradient(ellipse at center, rgba(20,16,28,0.15) 0%, rgba(20,16,28,0.78) 100%)' }} />
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', flexDirection: 'column', padding: 60 }}>
        <Img src={staticFile('art/LOGO-WORDMARK.png')} style={{ width: Math.min(width * 0.78, 1040), opacity: rise, transform: `scale(${0.96 + 0.04 * rise})` }} />
        {!isEnd && edit.title_card?.tagline ? <div style={{ ...line, marginTop: 34, opacity: later }}>{edit.title_card.tagline}</div> : null}
        {isEnd && edit.end_card?.recap ? <div style={{ ...line, fontSize: 48 * k, marginTop: 38, opacity: later, maxWidth: width * 0.9, whiteSpace: 'pre-line' }}>{format === 'steam' ? edit.end_card.recap : edit.end_card.recap.split(' · ').join('\n')}</div> : null}
        {isEnd && edit.end_card?.call_to_action ? (
          <div style={{ fontFamily: TITLE_FONT, fontWeight: 800, color: COLORS.gold, fontSize: 76 * k, marginTop: 54, letterSpacing: '0.05em', textTransform: 'uppercase', textAlign: 'center', opacity: last, textShadow: '0 3px 0 rgba(10,6,16,0.9), 0 0 30px rgba(10,6,16,0.8)' }}>
            {edit.end_card.call_to_action}
          </div>
        ) : null}
      </AbsoluteFill>
      {(placed.clip.captions ?? []).map((caption, index) => (
        <CaptionView key={index} caption={caption} clipFrames={placed.frames} format={format} safeTop={0} safeBottom={0} />
      ))}
    </AbsoluteFill>
  );
};

export const Trailer: React.FC<TrailerProps> = ({ edit, durations, format, watermark }) => {
  const { fps, durationInFrames } = useVideoConfig();
  const timeline = buildTimeline(edit, durations);
  const music = edit.music;
  const fadeIn = Math.round((music.fade_in ?? 0.15) * fps);
  const fadeOut = Math.max(0, Math.round((music.fade_out ?? 2.5) * fps));
  return (
    <AbsoluteFill style={{ backgroundColor: COLORS.ink }}>
      {format === 'vertical' ? <AbsoluteFill style={{ background: `radial-gradient(ellipse at 50% 50%, ${COLORS.plum} 0%, ${COLORS.ink} 70%)` }} /> : null}
      {timeline.clips.map((placed) => (
        <Sequence key={placed.index} from={placed.start} durationInFrames={placed.frames + placed.tail} name={placed.clip.shot ?? placed.clip.card ?? 'clip'}>
          {placed.clip.shot ? <ShotClip placed={placed} format={format} sfx={edit.sfx?.volume ?? 0.5} /> : <Card placed={placed} edit={edit} format={format} />}
        </Sequence>
      ))}
      {watermark ? (
        <div style={{ position: 'absolute', left: 0, right: 0, top: format === 'vertical' ? 60 : 0, padding: '6px 14px', background: 'rgba(12,8,18,0.82)', color: COLORS.parchment, fontFamily: BODY_FONT, fontSize: 24, textAlign: 'center' }}>{watermark}</div>
      ) : null}
      {(edit.captions ?? []).map((caption, index) => {
        const from = Math.round((caption.at ?? 0) * fps);
        const frames = Math.max(1, Math.round((caption.for ?? 2) * fps));
        return (
          <Sequence key={`caption${index}`} from={from} durationInFrames={frames} name={`caption ${caption.text}`}>
            <CaptionView caption={{ ...caption, at: 0, for: undefined }} clipFrames={frames} format={format} safeTop={format === 'vertical' ? 150 : 0} safeBottom={format === 'vertical' ? 190 : 0} fadeOut />
          </Sequence>
        );
      })}
      {(edit.sounds ?? []).map((sound, index) => (
        <Sequence key={`sound${index}`} from={Math.round(sound.at * fps)} name={`sound ${sound.file}`}>
          <Audio src={staticFile(`sfx/${sound.file.split('/').pop()}`)} volume={sound.volume ?? 1} />
        </Sequence>
      ))}
      <Audio
        src={staticFile(`music/${(music.file ?? `${music.track}.ogg`).split('/').pop()}`)}
        trimBefore={Math.round(music.start * fps)}
        volume={(f) => ((edit.mute_music ?? []).some(([from, to]) => f >= from * fps && f < to * fps) ? 0 : 1) * (music.volume ?? 1) * (fadeIn ? interpolate(f, [0, fadeIn], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' }) : 1) * (fadeOut ? interpolate(f, [durationInFrames - fadeOut, durationInFrames], [1, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' }) : 1)}
      />
    </AbsoluteFill>
  );
};
