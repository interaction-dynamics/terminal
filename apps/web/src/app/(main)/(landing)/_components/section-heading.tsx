import type { ReactNode } from 'react';
import { cn } from '@/lib/utils';

/** A section's heading in the style of linear.app: a small label, a large title, a grey follow-up. */
export function SectionHeading({
  id,
  label,
  title,
  children,
  className,
}: {
  id: string;
  label: string;
  title: ReactNode;
  children?: ReactNode;
  className?: string;
}) {
  return (
    <div className={cn('max-w-3xl', className)}>
      <p className="flex items-center gap-2 text-sm text-muted-foreground">
        <span aria-hidden="true" className="size-1.5 rounded-full bg-brand" />
        {label}
      </p>
      <h2
        id={id}
        className="text-gradient mt-4 text-4xl font-semibold tracking-[-0.035em] text-balance md:text-5xl"
      >
        {title}
      </h2>
      {children ? (
        <p className="mt-5 max-w-2xl text-lg text-pretty text-muted-foreground">{children}</p>
      ) : null}
    </div>
  );
}
