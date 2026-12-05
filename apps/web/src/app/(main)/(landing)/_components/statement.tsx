import { Feather, Gauge, Sparkles } from 'lucide-react';
import type { CSSProperties } from 'react';
import { getProductName } from '@/config/project';
import { InView } from './in-view';
import { ThemePreview, themeNames } from './mockups/theme-preview';

const statement = 'Your Mac deserves a beautiful terminal.';

const pillars = [
  {
    icon: Sparkles,
    title: 'Beautiful',
    description:
      'A tab sidebar, command headers and clean type, dark by default. Four built-in themes to match your setup.',
  },
  {
    icon: Feather,
    title: 'Light',
    description:
      'No account, no telemetry, no background work. Nothing runs unless you are using it.',
  },
  {
    icon: Gauge,
    title: 'Optimized',
    description:
      "Ghostty's engine draws on the GPU with Metal, and every feature is timed before it ships.",
  },
];

/** The promise: as good-looking as your setup, without the weight. Words light up one by one. */
export function Statement() {
  const name = getProductName();

  return (
    <section aria-labelledby="statement" className="mx-auto max-w-6xl px-6 py-24 md:py-36">
      <InView>
        <h2
          id="statement"
          className="max-w-4xl text-4xl leading-[1.08] font-semibold tracking-[-0.04em] text-balance text-foreground md:text-6xl"
        >
          {statement.split(' ').map((word, index) => (
            <span
              // Words repeat nowhere in this sentence, so the word is a stable key.
              key={word}
              className="word"
              style={{ '--word': index } as CSSProperties}
            >
              {word}{' '}
            </span>
          ))}
        </h2>
        <p className="mt-6 max-w-2xl text-lg text-pretty text-muted-foreground md:text-xl">
          One that matches your aesthetics, and stays light and optimized. {name} looks the way you
          want and keeps out of the way of your typing.
        </p>
      </InView>

      <ul className="mt-14 grid grid-cols-2 gap-4 lg:grid-cols-4">
        {themeNames.map((theme) => (
          <li key={theme} className="group">
            <div className="transition-transform duration-300 group-hover:-translate-y-0.5">
              <ThemePreview name={theme} />
            </div>
            <p className="mt-3 font-mono text-sm text-muted-foreground">{theme}</p>
          </li>
        ))}
      </ul>

      <ul className="mt-16 grid grid-cols-1 gap-10 border-t border-border pt-12 md:grid-cols-3">
        {pillars.map(({ icon: Icon, title, description }) => (
          <li key={title}>
            <Icon aria-hidden="true" className="size-5 text-brand" strokeWidth={1.6} />
            <h3 className="mt-4 text-[15px] font-medium text-foreground">{title}</h3>
            <p className="mt-1.5 text-[15px] text-pretty text-muted-foreground">{description}</p>
          </li>
        ))}
      </ul>
    </section>
  );
}
