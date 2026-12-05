import { ChevronRight } from 'lucide-react';
import type { CSSProperties } from 'react';
import { getProductName } from '@/config/project';
import { getRepositoryUrl } from '@/config/repository';
import { DownloadButtons } from './download-buttons';
import { InView } from './in-view';
import { ZephWindow } from './mockups/zeph-window';

const delay = (ms: number) => ({ '--delay': `${ms}ms` }) as CSSProperties;

export function Hero() {
  const name = getProductName();

  return (
    <section aria-labelledby="hero-title" className="relative isolate overflow-hidden">
      {/* Light from above, as on linear.app */}
      <div
        aria-hidden="true"
        className="pointer-events-none absolute inset-x-0 -top-40 -z-10 h-[46rem] bg-[radial-gradient(60%_50%_at_50%_0%,oklch(0.83_0.12_175/0.16),transparent_70%)]"
      />
      <div
        aria-hidden="true"
        className="pointer-events-none absolute inset-0 -z-10 bg-[linear-gradient(to_right,oklch(1_0_0/0.035)_1px,transparent_1px),linear-gradient(to_bottom,oklch(1_0_0/0.035)_1px,transparent_1px)] bg-[size:72px_72px] [mask-image:radial-gradient(70%_55%_at_50%_0%,black,transparent)]"
      />

      <div className="mx-auto max-w-6xl px-6 pt-20 md:pt-28">
        <a
          href={getRepositoryUrl()}
          target="_blank"
          rel="noopener noreferrer"
          className="enter group inline-flex items-center gap-2 rounded-full border border-border bg-white/[0.03] py-1 pl-1 pr-3 text-sm text-muted-foreground transition-colors hover:border-white/15 hover:text-foreground"
          style={delay(0)}
        >
          <span className="rounded-full bg-brand/15 px-2 py-0.5 text-xs font-medium text-brand">
            Open source
          </span>
          What Warp should have been
          <ChevronRight
            aria-hidden="true"
            className="size-3.5 transition-transform duration-200 group-hover:translate-x-0.5"
          />
        </a>

        <h1
          id="hero-title"
          className="enter text-gradient mt-8 max-w-4xl text-5xl leading-[1.02] font-semibold tracking-[-0.045em] text-balance sm:text-6xl md:text-7xl lg:text-[5.25rem]"
          style={delay(80)}
        >
          The terminal for your Mac, fast and light
        </h1>

        <p
          className="enter mt-6 max-w-xl text-lg text-pretty text-muted-foreground md:text-xl"
          style={delay(180)}
        >
          {name} is a macOS terminal built on Ghostty&apos;s engine: quick to open, light to run,
          with a command line you can click and edit.
        </p>

        <DownloadButtons className="enter mt-10" style={delay(260)} />
        <p className="enter mt-4 text-sm text-muted-foreground" style={delay(320)}>
          Free · macOS 14 or later · No account
        </p>
      </div>

      <div className="relative mx-auto mt-16 max-w-6xl px-4 md:mt-20 md:px-6">
        <div
          aria-hidden="true"
          className="absolute inset-x-10 -top-10 -z-10 h-40 rounded-full bg-brand/20 blur-[90px]"
        />
        <InView
          className="enter-window rounded-[14px] p-px [background:linear-gradient(180deg,oklch(1_0_0/0.18),oklch(1_0_0/0.04)_40%,transparent)] shadow-[0_40px_120px_-30px_rgb(0_0_0/0.9)]"
          style={delay(450)}
        >
          <ZephWindow />
        </InView>
      </div>
    </section>
  );
}
