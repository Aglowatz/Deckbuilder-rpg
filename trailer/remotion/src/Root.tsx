import React from 'react';
import { Composition } from 'remotion';
import { Trailer } from './Trailer.tsx';
import { TrailerV4 } from './TrailerV4.tsx';
import type { TrailerV4Props } from './TrailerV4.tsx';
import { TrailerV5 } from './TrailerV5.tsx';
import type { TrailerV5Props } from './TrailerV5.tsx';
import { TrailerV6 } from './TrailerV6.tsx';
import type { TrailerV6Props } from './TrailerV6.tsx';
import type { TrailerProps } from './Trailer.tsx';
import { FORMATS, buildTimeline } from './timeline.ts';

// The props come from trailer/scripts/render.mjs (--props): the edit file, the length of each filmed shot and the format.
const placeholder: TrailerProps = {
  format: 'steam',
  durations: {},
  edit: {
    name: 'placeholder',
    fps: 60,
    snap: false,
    music: { track: 'MUS-TOWN-BATTLE', start: 7.27, bpm: 132, beat_offset: 0 },
    title_card: { tagline: 'A deckbuilder RPG' },
    end_card: { recap: 'Deckbuilder RPG · Story campaign', call_to_action: 'Coming to Steam' },
    timeline: [{ card: 'title', duration: 3 }, { card: 'end', duration: 4 }],
  },
};

export const Root: React.FC = () => (
  <>
  <Composition
    id="TrailerV6"
    component={TrailerV6}
    defaultProps={placeholder as TrailerV6Props}
    fps={60}
    width={1920}
    height={1080}
    durationInFrames={420}
    calculateMetadata={({ props }) => {
      const timeline = buildTimeline(props.edit, props.durations);
      return { durationInFrames: timeline.totalFrames, fps: props.edit.fps, ...FORMATS[props.format] };
    }}
  />
  <Composition
    id="TrailerV5"
    component={TrailerV5}
    defaultProps={placeholder as TrailerV5Props}
    fps={60}
    width={1920}
    height={1080}
    durationInFrames={420}
    calculateMetadata={({ props }) => {
      const timeline = buildTimeline(props.edit, props.durations);
      return { durationInFrames: timeline.totalFrames, fps: props.edit.fps, ...FORMATS[props.format] };
    }}
  />
  <Composition
    id="TrailerV4"
    component={TrailerV4}
    defaultProps={placeholder as TrailerV4Props}
    fps={60}
    width={1920}
    height={1080}
    durationInFrames={420}
    calculateMetadata={({ props }) => {
      const timeline = buildTimeline(props.edit, props.durations);
      return { durationInFrames: timeline.totalFrames, fps: props.edit.fps, ...FORMATS[props.format] };
    }}
  />
  <Composition
    id="Trailer"
    component={Trailer}
    defaultProps={placeholder}
    fps={60}
    width={1920}
    height={1080}
    durationInFrames={420}
    calculateMetadata={({ props }) => {
      const timeline = buildTimeline(props.edit, props.durations);
      return { durationInFrames: timeline.totalFrames, fps: props.edit.fps, ...FORMATS[props.format] };
    }}
  />
  </>
);
