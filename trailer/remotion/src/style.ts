// The game's own look (docs/design/ui_style_guide.md, core/data/path_palette.json): its two fonts and its colours.
import { continueRender, delayRender, staticFile } from 'remotion';

export const COLORS: Record<string, string> = {
  gold: '#f4ce78',
  parchment: '#f3e9d2',
  muted: '#a89bb5',
  ink: '#14101c',
  plum: '#241c30',
  // the Paths' lighter "text" steps: readable on dark footage
  beefcake: '#f26a54',
  gourmand: '#96c8f7',
  refusemancer: '#86be64',
  necrocrat: '#c39be6',
};

export const TITLE_FONT = 'Cinzel';
export const BODY_FONT = 'Alegreya Sans';

export function color(name: string | undefined, fallback: string): string {
  if (!name) return COLORS[fallback];
  return name.startsWith('#') ? name : (COLORS[name] ?? COLORS[fallback]);
}

let started = false;
/** Loads the game's fonts (copied into public/fonts by the render script) and holds the render until they are in. */
export function loadFonts(): void {
  if (started || typeof document === 'undefined') return;
  started = true;
  const handle = delayRender('the game fonts');
  const faces = [
    new FontFace(TITLE_FONT, `url(${staticFile('fonts/Cinzel-Variable.ttf')})`, { weight: '400 900' }),
    new FontFace(BODY_FONT, `url(${staticFile('fonts/AlegreyaSans-Regular.ttf')})`, { weight: '400' }),
    new FontFace(BODY_FONT, `url(${staticFile('fonts/AlegreyaSans-Bold.ttf')})`, { weight: '700' }),
    new FontFace(BODY_FONT, `url(${staticFile('fonts/AlegreyaSans-Italic.ttf')})`, { weight: '400', style: 'italic' }),
  ];
  Promise.all(faces.map((face) => face.load()))
    .then((loaded) => {
      loaded.forEach((face) => document.fonts.add(face));
      continueRender(handle);
    })
    .catch((error) => {
      console.error('font load failed', error);
      continueRender(handle);
    });
}
