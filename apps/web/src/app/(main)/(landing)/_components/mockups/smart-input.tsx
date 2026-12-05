import { MousePointer2 } from 'lucide-react';
import type { CSSProperties } from 'react';
import { Caret, Chip, Keycap, Screen } from './parts';

const command = 'git commit -m "Rename the tab title"';
const word = 'tab title';
const from = command.indexOf(word);
const to = from + word.length;

/** The input box: the pointer drags across two words and selects them, like any Mac text field. */
export function SmartInputMockup() {
  return (
    <Screen
      label="The smart input: the mouse pointer drags across the words tab title in a git commit command and selects them."
      scale="clamp(7px, 2.6cqw, 14px)"
      className="h-full w-full"
    >
      <div className="flex h-full min-h-[18em] flex-col justify-center rounded-[0.8em] bg-term-bg px-[1.6em] py-[1.4em]">
        <div className="rounded-[0.7em] border border-term-tab-border bg-term-sidebar px-[1.1em] py-[1em]">
          <div className="flex gap-[0.5em]">
            <Chip icon="folder">~/Developer/terminal</Chip>
            <Chip icon="branch" tone="green">
              main
            </Chip>
          </div>
          <div
            className="relative mt-[0.8em] whitespace-pre text-term-text"
            style={{ '--from': from, '--to': to } as CSSProperties}
          >
            <span
              className="loop-selection absolute top-[-0.1em] h-[1.6em] rounded-[0.15em] bg-[#264f78]"
              style={{ left: `${from}ch` }}
            />
            <span className="relative">{command}</span>
            <Caret />
            <MousePointer2 className="loop-pointer absolute left-0 top-0 size-[1.4em] fill-white text-black" />
          </div>
        </div>
        <div className="mt-[1.2em] flex flex-wrap gap-[0.6em] text-term-dim">
          <span className="flex items-center gap-[0.4em]">
            <Keycap>⌥←</Keycap> word
          </span>
          <span className="flex items-center gap-[0.4em]">
            <Keycap>⇧</Keycap>+ click
          </span>
          <span className="flex items-center gap-[0.4em]">
            <Keycap>⌘Z</Keycap> undo
          </span>
        </div>
      </div>
    </Screen>
  );
}
