import React from 'react';
import { AbsoluteFill, Easing, Img, interpolate, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import { BODY_FONT, TITLE_FONT, color } from './style.ts';
import type { Caption, FormatName } from './timeline.ts';

const SHADOW = '0 3px 0 rgba(10,6,16,0.9), 0 0 18px rgba(10,6,16,0.85), 0 0 46px rgba(10,6,16,0.7)';

/** One caption over a clip. `clipFrames` is how long the clip is on screen; the caption fades in, holds and fades out inside it. */
export const CaptionView: React.FC<{ caption: Caption; clipFrames: number; format: FormatName; safeTop: number; safeBottom: number; fadeOut?: boolean }> = ({ caption, clipFrames, format, safeTop, safeBottom, fadeOut }) => {
  const frame = useCurrentFrame();
  const { fps, width } = useVideoConfig();
  const from = Math.round((caption.at ?? 0.25) * fps);
  const until = caption.for !== undefined ? Math.min(clipFrames, from + Math.round(caption.for * fps)) : clipFrames;
  if (frame < from || frame >= until) return null;
  const rise = Math.round(0.22 * fps);
  const fall = Math.round(0.18 * fps);
  const inPart = interpolate(frame, [from, from + rise], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.out(Easing.cubic) });
  const outPart = until >= clipFrames && !fadeOut ? 1 : interpolate(frame, [until - fall, until], [1, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const opacity = inPart * outPart;
  const style = caption.style ?? 'big';
  if (style === 'stamp') {
    // a rubber stamp: it comes down fast from large, lands with a small overshoot, and sits a little crooked, as stamps do
    const land = interpolate(frame, [from, from + Math.round(0.1 * fps)], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: Easing.in(Easing.cubic) });
    const settle = interpolate(frame, [from + Math.round(0.1 * fps), from + Math.round(0.2 * fps)], [1.06, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
    const ink = color(caption.color, 'necrocrat');
    const size = (format === 'steam' ? 128 : 84) * (width / (format === 'steam' ? 1920 : 1080));
    return (
      <AbsoluteFill style={{ pointerEvents: 'none', alignItems: 'center', justifyContent: 'center', top: caption.position === 'top' ? '-22%' : caption.position === 'bottom' ? '22%' : 0 }}>
        <div style={{ opacity: Math.min(1, land * 1.4) * outPart, transform: `rotate(-7deg) scale(${(2.4 - 1.4 * land) * settle})`, border: `${size * 0.09}px solid ${ink}`, borderRadius: size * 0.16, padding: `${size * 0.14}px ${size * 0.42}px`, background: 'rgba(16,10,24,0.72)', boxShadow: `0 0 0 ${size * 0.03}px rgba(16,10,24,0.72), inset 0 0 0 ${size * 0.03}px ${ink}` }}>
          <div style={{ fontFamily: TITLE_FONT, fontWeight: 900, fontSize: size, letterSpacing: '0.06em', color: ink, textTransform: 'uppercase', textAlign: 'center', whiteSpace: 'pre-line', lineHeight: 1.05 }}>{caption.text}</div>
          {caption.sub ? <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: size * 0.3, letterSpacing: '0.2em', color: ink, textAlign: 'center', textTransform: 'uppercase', marginTop: size * 0.06 }}>{caption.sub}</div> : null}
        </div>
      </AbsoluteFill>
    );
  }
  if (style === 'title') {
    // the game's wordmark over the footage, with one line under it: the name inside the first seconds without leaving the game
    const logo = Math.min(width * 0.62, 900);
    return (
      <AbsoluteFill style={{ pointerEvents: 'none', alignItems: 'center', justifyContent: 'center', flexDirection: 'column', background: 'radial-gradient(ellipse at center, rgba(12,8,18,0.74) 0%, rgba(12,8,18,0.46) 45%, rgba(12,8,18,0.12) 100%)', opacity }}>
        <Img src={staticFile('art/LOGO-WORDMARK.png')} style={{ width: logo, transform: `scale(${0.95 + 0.05 * inPart})` }} />
        <div style={{ fontFamily: BODY_FONT, fontWeight: 700, fontSize: (format === 'steam' ? 46 : 40) * (width / (format === 'steam' ? 1920 : 1080)), letterSpacing: '0.12em', color: color(caption.color, 'parchment'), textShadow: SHADOW, textTransform: 'uppercase', textAlign: 'center', marginTop: 26, whiteSpace: 'pre-line' }}>{caption.text}</div>
      </AbsoluteFill>
    );
  }
  const position = caption.position ?? 'bottom';
  // one scale for every format: the widths are 1920 and 1080
  const k = width / 1920;
  const narrow = format !== 'steam';
  const sizes = {
    big: narrow ? 74 : 86 * k,
    // a long Path line (REFUSEMANCERS - RECYCLE.) is set smaller so it stays on one line
    path: (narrow ? 92 : 112 * k) * (caption.text.length > 20 ? 0.78 : caption.text.length > 17 ? 0.9 : 1),
    story: narrow ? 50 : 54 * k,
    small: narrow ? 36 : 36 * k,
    stamp: 0,
    title: 0,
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
