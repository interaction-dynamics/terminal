import { History, Package } from 'lucide-react';
import { Caret, Chip, Screen } from './parts';

const scripts = [
  { name: 'dev', detail: 'next dev' },
  { name: 'build', detail: 'next build' },
  { name: 'test:ci', detail: 'vitest run src/' },
  { name: 'lint', detail: 'oxlint' },
];

/** The Tab menu listing the package scripts, its highlight walking down the list. */
export function AutocompletionMockup() {
  return (
    <Screen
      label="Autocompletion: after typing bun run, a menu lists the package scripts dev, build, test:ci and lint, with the last-used command from history."
      scale="clamp(7px, 2.6cqw, 14px)"
      className="h-full w-full"
    >
      <div className="flex h-full min-h-[18em] flex-col justify-end rounded-[0.8em] bg-term-bg px-[1.6em] py-[1.4em]">
        <div className="mb-[0.5em] w-[24em] max-w-full overflow-hidden rounded-[0.6em] border border-term-tab-border bg-term-sidebar shadow-[0_1em_2em_-0.5em_rgb(0_0_0/0.7)]">
          <div className="relative">
            <div className="loop-menu-pick absolute inset-x-0 top-0 h-[2.2em] bg-term-tab" />
            {scripts.map((script) => (
              <div
                key={script.name}
                className="relative flex h-[2.2em] items-center gap-[0.6em] px-[0.8em]"
              >
                <Package className="size-[1em] text-term-dim" />
                <span className="text-term-text">{script.name}</span>
                <span className="ml-auto truncate text-term-dim">{script.detail}</span>
              </div>
            ))}
          </div>
          <div className="flex items-center gap-[0.5em] border-t border-term-separator px-[0.8em] py-[0.5em] text-term-dim">
            <History className="size-[1em]" />
            Last run here: bun run test:ci
          </div>
        </div>
        <div className="rounded-[0.7em] border border-term-tab-border bg-term-sidebar px-[1.1em] py-[1em]">
          <Chip icon="folder">~/Developer/terminal/apps/web</Chip>
          <div className="mt-[0.8em] text-term-text">
            bun run <Caret />
          </div>
        </div>
      </div>
    </Screen>
  );
}
