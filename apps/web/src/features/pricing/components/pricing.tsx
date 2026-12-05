import { CheckIcon, Download } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { getProductName } from '@/config/project';
import { getLatestReleaseUrl } from '@/config/repository';

export function Pricing() {
  const name = getProductName();

  const included = [
    'Hotkey window, smart input and autocompletion',
    'Tabs, built-in themes and any shell',
    'One-click updates from GitHub releases',
    'No account, no telemetry',
    'Open source under the MIT licence',
  ];

  return (
    <section className="relative isolate px-6 py-24 sm:py-32 lg:px-8">
      <div
        aria-hidden="true"
        className="absolute inset-x-0 -top-3 -z-10 transform-gpu overflow-hidden px-36 blur-3xl"
      >
        <div
          style={{
            clipPath:
              'polygon(74.1% 44.1%, 100% 61.6%, 97.5% 26.9%, 85.5% 0.1%, 80.7% 2%, 72.5% 32.5%, 60.2% 62.4%, 52.4% 68.1%, 47.5% 58.3%, 45.2% 34.5%, 27.5% 76.7%, 0.1% 64.9%, 17.9% 100%, 27.6% 76.8%, 76.1% 97.7%, 74.1% 44.1%)',
          }}
          className="mx-auto aspect-1155/678 w-288.75 bg-linear-to-tr from-[#ff80b5] to-[#9089fc] opacity-30"
        />
      </div>
      <div className="max-w-3xl mx-auto text-center">
        <h2 className="text-center text-4xl md:text-5xl font-bold mb-6 text-foreground">
          Free. No account.
        </h2>
        <p className="text-xl text-muted-foreground  max-w-3xl mx-auto">
          {name} is free and open source. Download it from GitHub; it updates itself when you say
          so.
        </p>
      </div>
      <div className="relative mx-auto mt-16 max-w-lg rounded-3xl bg-primary p-8 shadow-2xl ring-1 ring-gray-900/10 sm:mt-20 sm:p-10">
        <h3 className="text-base/7 font-semibold text-primary-foreground">{name}</h3>
        <p className="mt-4 flex items-baseline gap-x-2">
          <span className="text-5xl font-semibold tracking-tight text-primary-foreground">
            Free
          </span>
        </p>
        <p className="mt-6 text-base/7 text-primary-foreground">
          Everything, for everyone. macOS 14 or later.
        </p>
        <ul className="mt-8 space-y-3 text-sm/6 text-primary-foreground sm:mt-10">
          {included.map((item) => (
            <li key={item} className="flex gap-x-3">
              <CheckIcon aria-hidden="true" className="h-6 w-5 flex-none text-indigo-400" />
              {item}
            </li>
          ))}
        </ul>
        <Button variant="secondary" className="mt-8 w-full" asChild>
          <a href={getLatestReleaseUrl()} target="_blank" rel="noopener noreferrer">
            <Download aria-hidden="true" /> Download for macOS
          </a>
        </Button>
      </div>
    </section>
  );
}
