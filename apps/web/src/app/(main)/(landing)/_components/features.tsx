import {
  Download,
  Gauge,
  type LucideIcon,
  Palette,
  ScanLine,
  SquareTerminal,
  ZoomIn,
} from 'lucide-react';
import type { ReactNode } from 'react';
import { getProductName } from '@/config/project';
import { cn } from '@/lib/utils';
import { InView } from './in-view';
import { AutocompletionMockup } from './mockups/autocompletion';
import { HotkeyWindowMockup } from './mockups/hotkey-window';
import { SmartInputMockup } from './mockups/smart-input';
import { TabSidebarMockup } from './mockups/tab-sidebar';
import { SectionHeading } from './section-heading';
import { Spotlight } from './spotlight';

function FeatureCard({
  title,
  description,
  visual,
  className,
}: {
  title: string;
  description: ReactNode;
  visual: ReactNode;
  className?: string;
}) {
  return (
    <Spotlight
      className={cn(
        'flex flex-col overflow-hidden rounded-2xl border border-border bg-card/60 transition-colors duration-300 hover:border-white/15',
        className,
      )}
    >
      <InView className="relative flex-1 p-2">{visual}</InView>
      <div className="px-6 pb-6 pt-3">
        <h3 className="text-lg font-medium tracking-tight text-foreground">{title}</h3>
        <p className="mt-1.5 max-w-md text-[15px] text-pretty text-muted-foreground">
          {description}
        </p>
      </div>
    </Spotlight>
  );
}

const more: Array<{ icon: LucideIcon; title: string; description: string }> = [
  {
    icon: Gauge,
    title: "Ghostty's engine",
    description:
      'Escape codes, screen state and the Metal renderer come from libghostty, the core of Ghostty.',
  },
  {
    icon: ScanLine,
    title: 'Command headers',
    description:
      'Each command shows its folder and branch, and ends with its exit code and how long it took.',
  },
  {
    icon: Palette,
    title: 'Themes',
    description:
      'Dark by default, with built-in themes, font size, opacity and tab position in a Settings tab.',
  },
  {
    icon: SquareTerminal,
    title: 'Your shell',
    description: 'zsh, bash, fish or any shell you have. The smart input needs zsh for now.',
  },
  {
    icon: ZoomIn,
    title: 'Zoom',
    description: '⌘+ and ⌘− resize the text and the window chrome together, from 8 to 36 points.',
  },
  {
    icon: Download,
    title: 'One-click updates',
    description: 'A banner says when a new version is out. One click installs it and relaunches.',
  },
];

export function Features() {
  const name = getProductName();

  return (
    <section aria-labelledby="features" className="mx-auto max-w-6xl px-6 py-24 md:py-32">
      <SectionHeading
        id="features"
        label="Features"
        title={
          <>
            Made for the keyboard.
            <br />
            Friendly to the mouse.
          </>
        }
      >
        The layout you like, a command line you can click, and suggestions that know where you are.
      </SectionHeading>

      <div className="mt-14 grid grid-cols-1 gap-4 md:grid-cols-6">
        <FeatureCard
          className="md:col-span-4"
          title="Hotkey window"
          description={
            <>
              Press ⌘⇧\ and {name} drops over whatever you are doing, on every Space and over
              full-screen apps. Press it again, or click away, and it is gone.
            </>
          }
          visual={<HotkeyWindowMockup />}
        />
        <FeatureCard
          className="md:col-span-2"
          title="Tabs in a sidebar"
          description="Each tab is named after its folder or command, one ⌘1 to ⌘9 away. A dot says when a background command has finished."
          visual={<TabSidebarMockup />}
        />
        <FeatureCard
          className="md:col-span-3"
          title="Smart input"
          description="Type in a real text box pinned to the bottom. Click to move the cursor, drag to select, undo, like anywhere else on your Mac."
          visual={<SmartInputMockup />}
        />
        <FeatureCard
          className="md:col-span-3"
          title="Autocompletion"
          description="Suggestions learned from your own history, ranked for the folder you are in, plus paths, git branches and package scripts."
          visual={<AutocompletionMockup />}
        />
      </div>

      <ul className="mt-16 grid grid-cols-1 gap-x-10 gap-y-10 border-t border-border pt-14 sm:grid-cols-2 lg:grid-cols-3">
        {more.map(({ icon: Icon, title, description }) => (
          <li key={title}>
            <Icon aria-hidden="true" className="size-5 text-foreground" strokeWidth={1.6} />
            <h3 className="mt-4 text-[15px] font-medium text-foreground">{title}</h3>
            <p className="mt-1.5 text-[15px] text-pretty text-muted-foreground">{description}</p>
          </li>
        ))}
      </ul>
    </section>
  );
}
