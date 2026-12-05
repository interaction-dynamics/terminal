'use client';
import type { ComponentProps, PointerEvent } from 'react';
import { cn } from '@/lib/utils';

function onPointerMove(event: PointerEvent<HTMLDivElement>) {
  const box = event.currentTarget.getBoundingClientRect();
  event.currentTarget.style.setProperty('--spot-x', `${event.clientX - box.left}px`);
  event.currentTarget.style.setProperty('--spot-y', `${event.clientY - box.top}px`);
}

/** A card whose border glow follows the pointer (`.spotlight` in globals.css). */
export function Spotlight({ className, children, ...props }: ComponentProps<'div'>) {
  return (
    <div className={cn('spotlight', className)} onPointerMove={onPointerMove} {...props}>
      {children}
    </div>
  );
}
