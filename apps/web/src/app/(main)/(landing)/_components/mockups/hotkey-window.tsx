import { getProductName } from '@/config/project';
import { Caret, Chip, Keycap, Screen, TrafficLights } from './parts';

/** A desktop with an editor open; the hotkey window drops over it and slides away on ⌘⇧\. */
export function HotkeyWindowMockup() {
  return (
    <Screen
      label={`${getProductName()}'s hotkey window sliding down over an editor, toggled with Command, Shift and Backslash.`}
      scale="clamp(6px, 1.9cqw, 13px)"
      className="h-full w-full"
    >
      <div className="relative h-full min-h-[24em] overflow-hidden rounded-[0.8em] bg-[radial-gradient(120%_90%_at_80%_110%,#1d3a36_0%,#121619_45%,#0c0d0f_100%)]">
        {/* An editor window on the desktop */}
        <div className="absolute inset-x-[8%] bottom-[-2em] top-[22%] rounded-[0.7em] border border-white/10 bg-[#16181b]">
          <div className="flex h-[2.4em] items-center border-b border-white/5 px-[0.9em]">
            <TrafficLights />
          </div>
          <div className="space-y-[0.7em] p-[1.2em]">
            {[70, 45, 82, 30, 64, 52, 76, 40].map((width, index) => (
              <div
                key={width}
                className="h-[0.55em] rounded-full bg-white/[0.07]"
                style={{ width: `${width}%`, marginLeft: `${(index % 3) * 4}%` }}
              />
            ))}
          </div>
        </div>

        {/* The hotkey window */}
        <div className="loop-hotkey-panel absolute inset-x-0 top-0 h-[58%] rounded-b-[0.8em] border-b border-term-tab-border bg-term-bg/95 shadow-[0_1.5em_3em_-1em_rgb(0_0_0/0.8)] backdrop-blur">
          <div className="flex h-full flex-col px-[1.2em] pt-[1em] text-term-text">
            <div className="text-term-dim">
              ~/Developer/terminal<span className="text-term-green"> main</span>
            </div>
            <div className="mt-[0.2em]">git log --oneline -3</div>
            <div className="mt-[0.3em] whitespace-pre">
              <span className="text-term-yellow">ce16d23</span> release the app on every merge{'\n'}
              <span className="text-term-yellow">4e518a0</span> redraw the zsh prompt once{'\n'}
              <span className="text-term-yellow">e2586ff</span> run each workflow when needed
            </div>
            <div className="mt-auto border-t border-term-separator py-[0.8em]">
              <Chip icon="folder">~/Developer/terminal</Chip>
              <div className="mt-[0.5em]">
                <Caret />
              </div>
            </div>
          </div>
        </div>

        {/* The shortcut */}
        <div className="absolute bottom-[1.4em] left-1/2 flex -translate-x-1/2 gap-[0.5em] text-[1.25em]">
          <Keycap className="loop-keycap">⌘</Keycap>
          <Keycap className="loop-keycap">⇧</Keycap>
          <Keycap className="loop-keycap">\</Keycap>
        </div>
      </div>
    </Screen>
  );
}
