import { Globe, SquareTerminal } from 'lucide-react';
import { NewTabRow, Screen, Tab } from './parts';

const tabs = [
  { title: 'terminal', path: '~/Developer/terminal', shortcut: '⌘1' },
  { title: 'bun dev', path: '~/Developer/terminal/apps/web', shortcut: '⌘2', web: true },
  { title: 'zsh', path: '~/Downloads', shortcut: '⌘3' },
];

/** The tab sidebar: ⌘1 to ⌘3 move the selection; a dot marks a finished background command. */
export function TabSidebarMockup() {
  return (
    <Screen
      label="The tab sidebar: tabs named after their folder or command, with Command 1 to 3 shortcuts and a green dot on a tab whose command finished."
      scale="clamp(7px, 3.4cqw, 14px)"
      className="h-full w-full"
    >
      <div className="h-full min-h-[18em] overflow-hidden rounded-[0.8em] border border-term-separator bg-term-sidebar">
        <NewTabRow />
        <div className="relative px-[0.5em]">
          {/* The selected tab's background, moving between the first three tabs. */}
          <div className="loop-tab-pick absolute inset-x-[0.5em] top-0 h-[4.5em] rounded-[0.5em] border border-term-tab-border bg-term-tab" />
          {tabs.map((tab) => (
            <div key={tab.title} className="relative h-[4.5em]">
              <Tab
                title={tab.title}
                path={tab.path}
                shortcut={tab.shortcut}
                icon={
                  tab.web ? (
                    <Globe className="size-[1.1em]" />
                  ) : (
                    <SquareTerminal className="size-[1.1em]" />
                  )
                }
              />
            </div>
          ))}
          <div className="relative h-[4.5em]">
            <Tab title="cargo build" path="~/Developer/ghostty" shortcut="⌘4" done />
          </div>
        </div>
      </div>
    </Screen>
  );
}
