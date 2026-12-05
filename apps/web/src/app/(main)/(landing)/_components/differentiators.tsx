import { Apple, BotOff, CloudOff, EyeOff, FileCog, Gauge, Moon, UserX } from 'lucide-react';
import { getProductName } from '@/config/project';
import { cn } from '@/lib/utils';

type CardProps = {
  title: string;
  description: string;
  icon: React.ReactNode;
  className?: string;
  containerClassName?: string;
  titleClassName?: string;
};

function Card({
  title,
  description,
  icon,
  className,
  containerClassName,
  titleClassName,
}: CardProps) {
  return (
    <div
      className={cn(
        'group relative bg-gradient-to-br border rounded-xl p-6 transition-all duration-300 hover:scale-105',
        containerClassName,
      )}
    >
      <div
        className={cn(
          'absolute inset-0 bg-gradient-to-br from-blue-500/5 to-cyan-500/5 rounded-xl opacity-0 group-hover:opacity-100 transition-opacity',
          className,
        )}
      ></div>
      <div className="relative z-10">
        <div
          className={cn(
            'w-12 h-12 bg-gradient-to-br from-blue-400 to-cyan-400 rounded-lg flex items-center justify-center mb-4 group-hover:scale-110 transition-transform',
            titleClassName,
          )}
        >
          <span className="text-foreground">{icon}</span>
        </div>
        <h3 className="text-lg font-semibold text-foreground mb-2">{title}</h3>
        <p className="text-sm text-muted-foreground">{description}</p>
      </div>
    </div>
  );
}

const iconClassName = 'h-6 w-6';

export function Differentiators() {
  const name = getProductName();

  return (
    <section className="relative z-10 px-6 py-20 mt-60">
      <div className="max-w-7xl mx-auto">
        <div className="text-center mb-16">
          <h2 className="text-4xl md:text-5xl font-bold mb-6 text-foreground">
            Fast because of <br />
            what it leaves out
          </h2>
          <p className="text-xl text-muted-foreground max-w-3xl mx-auto">
            A terminal gets heavy from its extras, not its language. {name} keeps the layout and
            drops the weight. Adding any of these back needs a decision and a speed check.
          </p>
        </div>

        <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
          <Card
            title="No account"
            description="No sign-in, no team, no login screen between you and your shell."
            icon={<UserX className={iconClassName} />}
            className="from-blue-500/5 to-cyan-500/5"
            containerClassName="from-blue-500/10 to-cyan-500/10 border-blue-500/20 hover:border-blue-400/40"
            titleClassName="from-blue-400 to-cyan-400"
          />
          <Card
            title="No telemetry"
            description="Nothing is sent about you. Your command history stays on your Mac."
            icon={<EyeOff className={iconClassName} />}
            className="from-blue-600/5 to-blue-800/5"
            containerClassName="from-blue-600/10 to-blue-800/10 border-blue-600/20 hover:border-blue-500/40"
            titleClassName="from-blue-500 to-blue-700"
          />
          <Card
            title="No cloud sync"
            description="One network call: a check for updates at launch and once a day."
            icon={<CloudOff className={iconClassName} />}
            className="from-cyan-500/5 to-blue-500/5"
            containerClassName="from-cyan-500/10 to-blue-500/10 border-cyan-500/20 hover:border-cyan-400/40"
            titleClassName="from-cyan-400 to-blue-500"
          />
          <Card
            title="No AI by default"
            description="Your terminal runs your commands. Bring your own agent if you want one."
            icon={<BotOff className={iconClassName} />}
            className="from-slate-600/5 to-slate-800/5"
            containerClassName="from-slate-600/10 to-slate-800/10 border-slate-600/20 hover:border-slate-500/40"
            titleClassName="from-slate-500 to-slate-700"
          />
          <Card
            title="Quiet when idle"
            description="No timers and no polling: nothing runs unless you are using it."
            icon={<Moon className={iconClassName} />}
            className="from-emerald-500/5 to-green-500/5"
            containerClassName="from-emerald-500/10 to-green-500/10 border-emerald-500/20 hover:border-emerald-400/40"
            titleClassName="from-emerald-400 to-green-500"
          />
          <Card
            title="No plugins"
            description="Settings are a tab and one plain file, not an extension system."
            icon={<FileCog className={iconClassName} />}
            className="from-yellow-500/5 to-orange-500/5"
            containerClassName="from-yellow-500/10 to-orange-500/10 border-yellow-500/20 hover:border-yellow-400/40"
            titleClassName="from-yellow-400 to-orange-500"
          />
          <Card
            title="Mac only"
            description="Written in Swift and AppKit for macOS, not ported from somewhere else."
            icon={<Apple className={iconClassName} />}
            className="from-violet-500/5 to-purple-500/5"
            containerClassName="from-violet-500/10 to-purple-500/10 border-violet-500/20 hover:border-violet-400/40"
            titleClassName="from-violet-400 to-purple-500"
          />
          <Card
            title="Measured"
            description="Every feature is timed before it ships. If it slows typing down, it does not ship."
            icon={<Gauge className={iconClassName} />}
            className="from-orange-500/5 to-red-500/5"
            containerClassName="from-orange-500/10 to-red-500/10 border-orange-500/20 hover:border-orange-400/40"
            titleClassName="from-orange-400 to-red-500"
          />
        </div>
      </div>
    </section>
  );
}
