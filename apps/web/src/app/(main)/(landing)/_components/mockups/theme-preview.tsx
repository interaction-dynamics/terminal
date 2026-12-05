import { Screen, TrafficLights } from './parts';

/*
 * The four built-in themes (apps/macos/specs/09-settings.md). Only midnight has
 * exact colours in the look spec; the others follow their descriptions.
 */
const themes = {
  midnight: {
    bg: '#0e0e0e',
    sidebar: '#141414',
    text: '#d4d4d4',
    dim: '#949494',
    green: '#4eba65',
    border: '#2c2c2c',
  },
  graphite: {
    bg: '#2b2b2e',
    sidebar: '#323236',
    text: '#d0d0d2',
    dim: '#9d9da2',
    green: '#7cc48c',
    border: '#45454a',
  },
  frost: {
    bg: '#2e3440',
    sidebar: '#353c4a',
    text: '#e5e9f0',
    dim: '#a9b1c1',
    green: '#a3be8c',
    border: '#4c566a',
  },
  paper: {
    bg: '#f7f5f0',
    sidebar: '#eeebe3',
    text: '#2d2d2d',
    dim: '#666660',
    green: '#2c7a3c',
    border: '#d9d4c7',
  },
} as const;

export type ThemeName = keyof typeof themes;
export const themeNames = Object.keys(themes) as ThemeName[];

/** A small Zeph window in one of the built-in themes. */
export function ThemePreview({ name }: { name: ThemeName }) {
  const theme = themes[name];

  return (
    <Screen label={`A Zeph window in the ${name} theme.`} scale="clamp(7px, 4.2cqw, 13px)">
      <div
        className="flex aspect-[4/3] overflow-hidden rounded-[0.8em] border"
        style={{ backgroundColor: theme.bg, borderColor: theme.border, color: theme.text }}
      >
        <div
          className="w-[28%] shrink-0 border-r px-[0.7em] py-[0.8em]"
          style={{ backgroundColor: theme.sidebar, borderColor: theme.border }}
        >
          <TrafficLights />
          <div
            className="mt-[1.1em] rounded-[0.35em] border px-[0.5em] py-[0.3em]"
            style={{ borderColor: theme.border, backgroundColor: theme.bg }}
          >
            ⌘1
          </div>
          <div className="mt-[0.4em] px-[0.5em]" style={{ color: theme.dim }}>
            ⌘2
          </div>
        </div>
        <div className="min-w-0 flex-1 px-[0.9em] py-[0.8em] leading-[1.5]">
          <div style={{ color: theme.dim }}>
            ~/terminal <span style={{ color: theme.green }}>main</span>
          </div>
          <div>git status</div>
          <div className="truncate">nothing to commit</div>
          <div style={{ color: theme.green }}>
            ✓ <span style={{ color: theme.dim }}>0.031s</span>
          </div>
        </div>
      </div>
    </Screen>
  );
}
