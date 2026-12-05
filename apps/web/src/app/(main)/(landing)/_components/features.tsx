import {
  Command,
  Download,
  History,
  type LucideProps,
  PanelLeft,
  Palette,
  SquareTerminal,
  TextCursorInput,
  Zap,
} from 'lucide-react';
import type { ForwardRefExoticComponent, RefAttributes } from 'react';
import { WobbleCard } from '@/components/ui/wobble-card';
import { getProductName } from '@/config/project';

interface CardProps {
  containerClassName?: string;
  icon?: ForwardRefExoticComponent<Omit<LucideProps, 'ref'> & RefAttributes<SVGSVGElement>>;
  className?: string;
  title: React.ReactNode;
  description: React.ReactNode;
  children?: React.ReactNode;
}

function Card({
  containerClassName,
  className,
  title,
  icon: Icon,
  description,
  children,
}: CardProps) {
  return (
    <WobbleCard containerClassName={containerClassName} className="">
      <div className={className}>
        <h3 className="text-left text-balance text-base md:text-xl lg:text-3xl font-semibold tracking-[-0.015em] flex items-center text-white">
          {Icon && <Icon className="h-8 w-8 mr-2" />}
          {title}
        </h3>
        <p className="mt-4 text-left  text-base/6 text-neutral-200">{description}</p>
      </div>
      {children}
    </WobbleCard>
  );
}

export function Features() {
  const name = getProductName();

  return (
    <div className="my-20 px-5 md:px-10 lg:px-20">
      <div className="text-center mb-16">
        <h2 className="text-center text-4xl md:text-5xl font-bold mb-6 text-foreground">
          A good-looking terminal that keeps up
        </h2>
        <p className="text-xl text-muted-foreground  max-w-3xl mx-auto">
          The layout you like, a command line you can click, and nothing that makes you wait.
        </p>
        <div className="max-w-7xl m-auto mt-10 grid grid-cols-1 lg:grid-cols-3 gap-4">
          <Card
            containerClassName="col-span-1 lg:col-span-2 h-full bg-pink-800 min-h-[300px]"
            className="max-w-md"
            icon={Command}
            title="Hotkey window"
            description="Press ⌘⇧\ and a terminal drops over whatever you are doing, on every Space and over full-screen apps. Press it again, or click away, and it is gone."
          />
          <Card
            containerClassName="col-span-1 min-h-[300px]"
            icon={TextCursorInput}
            title="Smart input"
            description="Type commands in a real text box pinned to the bottom of the window. Click to move the cursor, select with the mouse, edit like anywhere else on your Mac."
          />
          <Card
            containerClassName="col-span-1 min-h-[300px]"
            icon={History}
            title="Autocompletion"
            className="max-w-sm"
            description="Suggestions learned from your own history, ranked for the folder and repository you are in, plus paths, git branches and package scripts."
          />
          <Card
            containerClassName="col-span-1 lg:col-span-2 min-h-[300px] bg-green-900"
            icon={PanelLeft}
            title="Tabs in a sidebar"
            className="max-w-md"
            description="Each tab is named after its folder or running command, one ⌘1 to ⌘9 away. A dot tells you when a command in a background tab has finished."
          />
          <Card
            containerClassName="col-span-1 lg:col-span-3 min-h-[300px] bg-pink-800"
            icon={Zap}
            title="Ghostty's engine"
            className="max-w-xl"
            description={`Escape codes, screen state and the Metal renderer come from libghostty, the core of Ghostty. ${name} builds the parts you see on top and leaves the terminal itself to the best.`}
          />
          <Card
            containerClassName="col-span-1 min-h-[300px] bg-green-900"
            icon={Palette}
            title="Themes and settings"
            className="max-w-sm"
            description="Dark by default, with built-in themes, font size, opacity and tab position in a Settings tab. Everything also lives in one plain config file."
          />
          <Card
            containerClassName="col-span-1 min-h-[300px] bg-pink-800"
            icon={SquareTerminal}
            title="Your shell"
            className="max-w-sm"
            description="zsh, bash, fish or any shell you have installed. The smart input needs zsh for now; the others work as a plain terminal."
          />
          <Card
            containerClassName="col-span-1 min-h-[300px]"
            icon={Download}
            title="One-click updates"
            className="max-w-sm"
            description="A banner tells you when a new version is out. One click installs it and relaunches. Nothing is installed without you."
          />
        </div>
      </div>
    </div>
  );
}
