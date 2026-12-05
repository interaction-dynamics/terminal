import Image from 'next/image';
import { getCompanyName, getProductName, getSocials } from '@/config/project';
import { getLatestReleaseUrl, getRepositoryUrl } from '@/config/repository';
import { getCurrentYear } from '@/lib/current-date';

export async function Footer() {
  const columns = [
    {
      title: 'Product',
      links: [
        { name: 'Features', href: '/#features' },
        { name: 'Philosophy', href: '/#philosophy' },
        { name: 'Pricing', href: '/#pricing' },
        { name: 'FAQ', href: '/#faq' },
      ],
    },
    {
      title: 'Resources',
      links: [
        { name: 'Download', href: getLatestReleaseUrl(), external: true },
        { name: 'Source code', href: getRepositoryUrl(), external: true },
        { name: 'Report an issue', href: `${getRepositoryUrl()}/issues`, external: true },
      ],
    },
    {
      title: 'Contact',
      links: [{ name: 'Email', href: getSocials().email }].filter((link) => link.href),
    },
  ];

  return (
    <footer data-testid="footer" className="border-t border-border">
      <div className="mx-auto grid max-w-6xl gap-12 px-6 py-16 md:grid-cols-[1.4fr_repeat(3,1fr)]">
        <div className="flex items-start gap-2.5">
          <Image src="/zeph-mark.svg" alt="" width={22} height={22} className="rounded-md" />
          <span className="text-sm font-medium text-foreground">{getProductName()}</span>
        </div>
        {columns.map((column) => (
          <nav key={column.title} aria-label={column.title}>
            <h2 className="text-sm font-medium text-foreground">{column.title}</h2>
            <ul className="mt-4 space-y-3">
              {column.links.map((link) => (
                <li key={link.name}>
                  <a
                    href={link.href}
                    {...('external' in link && link.external
                      ? { target: '_blank', rel: 'noopener noreferrer' }
                      : {})}
                    className="text-sm text-muted-foreground transition-colors hover:text-foreground"
                  >
                    {link.name}
                  </a>
                </li>
              ))}
            </ul>
          </nav>
        ))}
      </div>
      <div className="mx-auto max-w-6xl px-6 pb-10">
        <p className="text-sm text-muted-foreground">
          &copy; {getCurrentYear()} {getCompanyName()}. Open source under the MIT licence.
        </p>
      </div>
    </footer>
  );
}
