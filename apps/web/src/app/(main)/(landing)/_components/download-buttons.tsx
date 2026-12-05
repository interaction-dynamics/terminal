import { ArrowRight, Download } from 'lucide-react';
import type { CSSProperties } from 'react';
import { Button } from '@/components/ui/button';
import { getLatestReleaseUrl, getRepositoryUrl } from '@/config/repository';
import { cn } from '@/lib/utils';

/** The page's one action, download, and its companion, the source on GitHub. */
export function DownloadButtons({
  className,
  style,
}: {
  className?: string;
  style?: CSSProperties;
}) {
  return (
    <div className={cn('flex flex-col gap-3 sm:flex-row sm:items-center', className)} style={style}>
      <Button
        size="lg"
        className="h-11 rounded-lg px-5 text-[15px] transition-transform active:scale-[0.98]"
        asChild
      >
        <a href={getLatestReleaseUrl()} target="_blank" rel="noopener noreferrer">
          <Download aria-hidden="true" />
          Download for macOS
        </a>
      </Button>
      <Button
        size="lg"
        variant="ghost"
        className="group h-11 rounded-lg px-4 text-[15px] text-muted-foreground hover:bg-white/5 hover:text-foreground"
        asChild
      >
        <a href={getRepositoryUrl()} target="_blank" rel="noopener noreferrer">
          Read the source
          <ArrowRight
            aria-hidden="true"
            className="transition-transform duration-200 group-hover:translate-x-0.5"
          />
        </a>
      </Button>
    </div>
  );
}
