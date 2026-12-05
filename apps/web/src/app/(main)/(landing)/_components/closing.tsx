import Image from 'next/image';
import { getProductName } from '@/config/project';
import { DownloadButtons } from './download-buttons';

export function Closing() {
  const name = getProductName();

  return (
    <section aria-labelledby="get-zeph" className="relative isolate overflow-hidden">
      <div
        aria-hidden="true"
        className="pointer-events-none absolute inset-x-0 bottom-0 -z-10 h-[30rem] bg-[radial-gradient(50%_60%_at_50%_100%,oklch(0.83_0.12_175/0.14),transparent_70%)]"
      />
      <div className="mx-auto flex max-w-6xl flex-col items-center px-6 py-28 text-center md:py-40">
        <Image
          src="/zeph-mark.svg"
          alt=""
          width={72}
          height={72}
          className="rounded-2xl shadow-[0_0_0_1px_oklch(1_0_0/0.08),0_20px_60px_-10px_oklch(0.83_0.12_175/0.35)]"
        />
        <h2
          id="get-zeph"
          className="text-gradient mt-10 max-w-2xl text-4xl font-semibold tracking-[-0.035em] text-balance md:text-6xl"
        >
          Get {name} for your Mac.
        </h2>
        <p className="mt-5 text-lg text-muted-foreground">
          Free and open source. macOS 14 Sonoma or later.
        </p>
        <DownloadButtons className="mt-10 justify-center" />
      </div>
    </section>
  );
}
