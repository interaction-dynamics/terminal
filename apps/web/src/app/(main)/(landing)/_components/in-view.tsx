'use client';
import { type ComponentProps, useEffect, useRef, useState } from 'react';

/**
 * Marks its block `data-in-view="true"` while it is on screen, so the CSS loops
 * inside it (`.loop-*` in globals.css) run only when someone can see them.
 */
export function InView({ children, ...props }: ComponentProps<'div'>) {
  const ref = useRef<HTMLDivElement>(null);
  const [inView, setInView] = useState(false);

  useEffect(() => {
    const observer = new IntersectionObserver(
      ([entry]) => setInView(entry?.isIntersecting ?? false),
      { threshold: 0.25 },
    );
    if (ref.current) observer.observe(ref.current);

    return () => observer.disconnect();
  }, []);

  return (
    <div ref={ref} data-in-view={inView} {...props}>
      {children}
    </div>
  );
}
