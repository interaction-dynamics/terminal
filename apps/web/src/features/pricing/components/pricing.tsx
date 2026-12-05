import { Check, Download } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { getProductName } from '@/config/project';
import { getLatestReleaseUrl } from '@/config/repository';

const included = [
  'Hotkey window, smart input and autocompletion',
  'Tabs, built-in themes and any shell',
  'One-click updates from GitHub releases',
  'No account, no telemetry',
  'Open source under the MIT licence',
];

export function Pricing() {
  const name = getProductName();

  return (
    <section aria-labelledby="pricing" className="mx-auto max-w-6xl px-6 py-24 md:py-32">
      <div className="grid items-start gap-12 lg:grid-cols-2">
        <div>
          <p className="flex items-center gap-2 text-sm text-muted-foreground">
            <span aria-hidden="true" className="size-1.5 rounded-full bg-brand" />
            Pricing
          </p>
          <h2
            id="pricing"
            className="text-gradient mt-4 text-4xl font-semibold tracking-[-0.035em] text-balance md:text-5xl"
          >
            Free. No account.
          </h2>
          <p className="mt-5 max-w-md text-lg text-pretty text-muted-foreground">
            {name} is free and open source. Download it from GitHub; it updates itself when you say
            so.
          </p>
        </div>

        <div className="relative rounded-2xl border border-border bg-card/60 p-8 shadow-[inset_0_1px_0_0_oklch(1_0_0/0.06)] sm:p-10">
          <div className="flex items-baseline justify-between gap-4">
            <h3 className="text-base font-medium text-foreground">{name}</h3>
            <span className="text-sm text-muted-foreground">macOS 14 or later</span>
          </div>
          <p className="mt-6 text-6xl font-semibold tracking-[-0.04em] text-foreground">Free</p>
          <p className="mt-2 text-muted-foreground">Everything, for everyone.</p>
          <ul className="mt-8 space-y-3 border-t border-border pt-8 text-[15px] text-foreground">
            {included.map((item) => (
              <li key={item} className="flex gap-3">
                <Check aria-hidden="true" className="mt-0.5 size-4 flex-none text-brand" />
                {item}
              </li>
            ))}
          </ul>
          <Button
            className="mt-10 h-11 w-full rounded-lg text-[15px] transition-transform active:scale-[0.99]"
            asChild
          >
            <a href={getLatestReleaseUrl()} target="_blank" rel="noopener noreferrer">
              <Download aria-hidden="true" /> Download for macOS
            </a>
          </Button>
        </div>
      </div>
    </section>
  );
}
