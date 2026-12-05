import { Activity, Globe, SquareTerminal } from 'lucide-react';
import type { CSSProperties } from 'react';
import { getProductName } from '@/config/project';
import {
  Caret,
  CommandBlock,
  InputArea,
  Keycap,
  MenuButton,
  NewTabRow,
  Screen,
  Tab,
  TrafficLights,
} from './parts';

const typed = 'git switch ';
const suggestion = 'feat/hotkey-window';

/** The whole Zeph window: tab sidebar, command output, and the input typing with a suggestion. */
export function ZephWindow() {
  return (
    <Screen
      label={`The ${getProductName()} window: a sidebar of tabs, the output of git status and the tests, and the input suggesting a branch name from history.`}
      className="w-full"
    >
      <div className="flex aspect-[16/10] overflow-hidden rounded-[0.9em] border border-term-tab-border bg-term-bg text-[1em] leading-[1.45]">
        {/* Sidebar */}
        <div className="flex w-[17em] shrink-0 flex-col border-r border-term-separator bg-term-sidebar">
          <div className="flex h-[2.8em] items-center px-[0.9em]">
            <TrafficLights />
          </div>
          <NewTabRow />
          <div className="flex flex-col gap-[0.3em] px-[0.5em]">
            <Tab title="terminal" path="~/Developer/terminal" shortcut="⌘1" selected />
            <Tab
              title="bun dev"
              path="~/Developer/terminal/apps/web"
              shortcut="⌘2"
              icon={<Globe className="size-[1.1em]" />}
            />
            <Tab title="dotfiles" path="~/dotfiles" shortcut="⌘3" done />
            <Tab title="htop" path="~" shortcut="⌘4" icon={<Activity className="size-[1.1em]" />} />
            <Tab
              title="ssh build-box"
              path="~/Developer"
              shortcut="⌘5"
              icon={<SquareTerminal className="size-[1.1em]" />}
            />
          </div>
        </div>

        {/* Main */}
        <div className="flex min-w-0 flex-1 flex-col">
          <div className="flex h-[2.8em] shrink-0 items-center justify-between border-b border-term-separator px-[1em]">
            <span className="w-[1.6em]" />
            <span className="text-term-dim">terminal</span>
            <MenuButton />
          </div>

          <div className="min-h-0 flex-1 overflow-hidden px-[1.2em] pt-[1em]">
            <CommandBlock
              folder="~/Developer/terminal"
              branch="main"
              command="git status"
              output={`On branch main\nYour branch is up to date with 'origin/main'.\n\nnothing to commit, working tree clean`}
              duration="0.031s"
            />
            <CommandBlock
              folder="~/Developer/terminal"
              branch="main"
              command="bun run test:ci"
              output={
                <>
                  <span className="text-term-green">✓</span> src/adapters/translation (6 tests)
                  {'\n'}
                  <span className="text-term-green">✓</span> src/mdx-components (2 tests)
                  {'\n\n'}
                  <span className="text-term-dim"> Test Files </span>2 passed (2)
                  {'\n'}
                  <span className="text-term-dim"> Tests </span>8 passed (8)
                </>
              }
              duration="1.84s"
            />
            <CommandBlock
              folder="~/Developer/terminal"
              branch="main"
              command="ls apps"
              output={<span className="text-term-blue">macos{'  '}web</span>}
              duration="0.004s"
            />
          </div>

          <InputArea folder="~/Developer/terminal" branch="main">
            <span className="loop-type" style={{ '--chars': typed.length } as CSSProperties}>
              {typed}
            </span>
            <Caret />
            <span className="loop-ghost text-term-dim">{suggestion}</span>
            <span className="loop-hint ml-[1em] inline-flex items-center gap-[0.4em] text-term-dim">
              <Keycap>→</Keycap> to accept
            </span>
          </InputArea>
        </div>
      </div>
    </Screen>
  );
}
