import React from 'react';
import { AbsoluteFill, Easing, interpolate, useCurrentFrame, useVideoConfig } from 'remotion';
import { BODY_FONT, TITLE_FONT, color } from './style.ts';
import type { Caption, FormatName } from './timeline.ts';

const SHADOW = '0 3px 0 rgba(10,6,16,0.9), 0 0 18px rgba(10,6,16,0.85), 0 0 46px rgba(10,6,16,0.7)';

/** One caption over a clip. `clipFrames` is how long the clip is on screen; the caption fades in, holds and fades out inside it. */
export const CaptionView: React.FC<{ caption: Caption; clipFrames: number; format: FormatName; safeTop: number; safeBottom: number }> = ({ caption, clipFrames, format, safeTop, safeBottom }) => {
  const frame = useCurrentFrame();
  const { fps, width } = useVideoConfig();
  const from = Math.round((caption.at ?? 0.25) * fps);
  const until = caption.for !== undefined ? Math.min(clipFrames, from + Math.round(caption.for * fps)) : clipFrames;
  if (frame < from || frame >= until) return null;
  const rise = Math.round(0.22 * fps);
  const fall = Math.round(0.18 * fps);
  const inPart = interpolate(frame, [from, from + rise], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.out(Easing.cubic) });
  const outPart = until >= clipFrames ? 1 : interpolate(frame, [until - fall, until], [1, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const opacity = inPart * outPart;
  const style = caption.style ?? 'big';
  const position = caption.position ?? 'bottom';
  // one scale for every format: the widths are 1920 and 1080
  const k = width / 1920;
  const narrow = format !== 'steam';
  const sizes = {
    big: narrow ? 74 : 86 * k,
    path: narrow ? 92 : 112 * k,
    story: narrow ? 50 : 54 * k,
    small: narrow ? 36 : 36 * k,
  };
  const main: React.CSSProperties = {
    fontFamily: style === 'story' || style === 'small' ? BODY_FONT : TITLE_FONT,
    fontWeight: style === 'story' ? 700 : style === 'small' ? 400 : 800,
    fontSize: sizes[style],
    letterSpacing: style === 'big' || style === 'path' ? '0.04em' : '0.01em',
    lineHeight: 1.08,
    color: color(caption.color, style === 'story' || style === 'small' ? 'parchment' : 'gold'),
    textShadow: SHADOW,
    textTransform: style === 'big' || style === 'path' ? 'uppercase' : 'none',
    textAlign: 'center',
    whiteSpace: 'pre-line',
  };
  const sub: React.CSSProperties = {
    fontFamily: BODY_FONT,
    fontStyle: 'italic',
    fontWeight: 400,
    fontSize: (narrow ? 44 : 46 * k),
    color: color(undefined, 'parchment'),
    textShadow: SHADOW,
    textAlign: 'center',
    marginTop: 10 * (narrow ? 1 : k),
  };
  const band = position === 'top'
    ? 'linear-gradient(to bottom, rgba(12,8,18,0.82) 0%, rgba(12,8,18,0.55) 55%, rgba(12,8,18,0) 100%)'
    : position === 'bottom'
      ? 'linear-gradient(to top, rgba(12,8,18,0.86) 0%, rgba(12,8,18,0.6) 55%, rgba(12,8,18,0) 100%)'
      : 'radial-gradient(ellipse at center, rgba(12,8,18,0.78) 0%, rgba(12,8,18,0.5) 45%, rgba(12,8,18,0) 72%)';
  const box: React.CSSProperties = {
    position: 'absolute',
    left: 0,
    right: 0,
    padding: `${position === 'top' ? safeTop + 34 : 70}px ${narrow ? 56 : 120 * k}px ${position === 'bottom' ? safeBottom + 44 : 70}px`,
    background: band,
    opacity,
    transform: `translateY(${(1 - inPart) * (position === 'top' ? -14 : 14)}px)`,
    ...(position === 'top' ? { top: 0 } : position === 'bottom' ? { bottom: 0 } : { top: '50%', transform: `translateY(-50%) scale(${0.97 + 0.03 * inPart})` }),
  };
  return (
    <AbsoluteFill style={{ pointerEvents: 'none' }}>
      <div style={box}>
        <div style={main}>{caption.text}</div>
        {caption.sub ? <div style={sub}>{caption.sub}</div> : null}
      </div>
    </AbsoluteFill>
  );
};
