import Image from 'next/image';
import Link from 'next/link';
import { Button } from '@/components/ui/button';
import { hideLogoLocal, hideLogoPostHog, hideLogoStatsig, hideLogoVercel } from '@/config/flags';
import { getProductName } from '@/config/project';
import { getLatestReleaseUrl, getRepositoryUrl } from '@/config/repository';
import { GitHubMark } from './github-mark';

const sections = [
  { label: 'Features', href: '/#features' },
  { label: 'Philosophy', href: '/#philosophy' },
  { label: 'Pricing', href: '/#pricing' },
  { label: 'FAQ', href: '/#faq' },
];

export async function SiteHeader() {
  const hideLogo =
    (await hideLogoLocal()) ||
    (await hideLogoVercel()) ||
    (await hideLogoPostHog()) ||
    (await hideLogoStatsig());

  return (
    <header className="sticky top-0 z-50 border-b border-border bg-background/70 backdrop-blur-xl backdrop-saturate-150">
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between gap-6 px-6">
        <Link href="/" className="flex items-center gap-2.5 rounded-md">
          {hideLogo ? null : (
            <Image src="/zeph-mark.svg" alt="" width={26} height={26} className="rounded-md" />
          )}
          <span className="text-[15px] font-semibold tracking-tight text-foreground">
            {getProductName()}
          </span>
        </Link>

        <nav aria-label="Sections" className="hidden items-center gap-1 md:flex">
          {sections.map((section) => (
            <a
              key={section.href}
              href={section.href}
              className="rounded-md px-3 py-2 text-sm text-muted-foreground transition-colors hover:text-foreground"
            >
              {section.label}
            </a>
          ))}
        </nav>

        <div className="flex items-center gap-2">
          <a
            href={getRepositoryUrl()}
            target="_blank"
            rel="noopener noreferrer"
            className="hidden items-center gap-2 rounded-md px-3 py-2 text-sm text-muted-foreground transition-colors hover:text-foreground sm:flex"
          >
            <GitHubMark className="size-4" />
            GitHub
          </a>
          <Button size="sm" className="rounded-lg px-3.5" asChild>
            <a href={getLatestReleaseUrl()} target="_blank" rel="noopener noreferrer">
              Download
            </a>
          </Button>
        </div>
      </div>
    </header>
  );
}
