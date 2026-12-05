import { Ellipsis, Folder, GitBranch, Plus, SquareTerminal } from 'lucide-react';
import type { ComponentProps, ReactNode } from 'react';
import { cn } from '@/lib/utils';

/*
 * Pieces of the Zeph window, drawn after apps/macos/specs/02-look.md.
 * Every size is in `em`, so a picture scales with the font size its <Screen> sets.
 */

/**
 * The frame of an app picture: hidden from screen readers, described by `label`,
 * and scaled to the width of its container.
 */
export function Screen({
  label,
  className,
  scale = 'clamp(5px, 1.18cqw, 13px)',
  children,
}: {
  label: string;
  className?: string;
  /** The font size, which sets the size of everything in the picture. */
  scale?: string;
  children: ReactNode;
}) {
  return (
    <figure aria-label={label} className={cn('@container select-none', className)}>
      <div aria-hidden="true" className="h-full font-mono" style={{ fontSize: scale }}>
        {children}
      </div>
    </figure>
  );
}

export function TrafficLights() {
  return (
    <div className="flex gap-[0.6em]">
      <span className="size-[0.95em] rounded-full bg-[#ff5f57]" />
      <span className="size-[0.95em] rounded-full bg-[#febc2e]" />
      <span className="size-[0.95em] rounded-full bg-[#28c840]" />
    </div>
  );
}

export function MenuButton() {
  return (
    <span className="grid size-[1.6em] place-items-center rounded-full border border-term-tab-border text-term-dim">
      <Ellipsis className="size-[1.1em]" />
    </span>
  );
}

export function NewTabRow() {
  return (
    <div className="flex items-center justify-between px-[0.9em] py-[0.7em] text-term-dim">
      <span className="flex items-center gap-[0.5em]">
        <Plus className="size-[1.1em]" /> New tab
      </span>
      <span>⌘T</span>
    </div>
  );
}

export interface TabProps {
  title: string;
  path: string;
  shortcut: string;
  selected?: boolean;
  /** A command finished in this background tab. */
  done?: boolean;
  icon?: ReactNode;
}

export function Tab({ title, path, shortcut, selected, done, icon }: TabProps) {
  return (
    <div
      className={cn(
        'relative rounded-[0.5em] border px-[0.8em] py-[0.6em]',
        selected ? 'border-term-tab-border bg-term-tab' : 'border-transparent',
      )}
    >
      <div className="flex items-center gap-[0.5em] text-term-text">
        <span className="text-term-dim">{icon ?? <SquareTerminal className="size-[1.1em]" />}</span>
        <span className="min-w-0 flex-1 truncate">{title}</span>
        {done ? (
          <span className="relative grid size-[0.6em] place-items-center">
            <span className="loop-ping absolute inset-0 rounded-full bg-term-green" />
            <span className="relative size-[0.6em] rounded-full bg-term-green" />
          </span>
        ) : (
          <span className="text-term-dim">{shortcut}</span>
        )}
      </div>
      <div className="mt-[0.25em] truncate text-term-dim">{path}</div>
    </div>
  );
}

export function Chip({
  icon,
  children,
  tone = 'neutral',
}: {
  icon: 'folder' | 'branch';
  children: ReactNode;
  tone?: 'neutral' | 'green';
}) {
  const Icon = icon === 'folder' ? Folder : GitBranch;
  return (
    <span
      className={cn(
        'inline-flex items-center gap-[0.4em] rounded-[0.45em] border px-[0.5em] py-[0.15em]',
        tone === 'green'
          ? 'border-term-green/40 text-term-green'
          : 'border-term-tab-border text-term-text',
      )}
    >
      <Icon className="size-[1em]" />
      {children}
    </span>
  );
}

/** One command with its header (folder, branch), output and footer (status, duration). */
export function CommandBlock({
  folder,
  branch,
  command,
  output,
  duration,
  failed,
}: {
  folder: string;
  branch?: string;
  command: string;
  output?: ReactNode;
  duration: string;
  failed?: boolean;
}) {
  return (
    <div className="border-b border-term-separator pb-[0.7em] mb-[0.8em]">
      <div className="text-term-dim">
        {folder}
        {branch ? <span className="text-term-green"> {branch}</span> : null}
      </div>
      <div className="mt-[0.2em] text-term-text">{command}</div>
      {output ? <div className="mt-[0.4em] whitespace-pre text-term-text">{output}</div> : null}
      <div className="mt-[0.5em] flex items-center gap-[0.6em]">
        <span className={failed ? 'text-term-red' : 'text-term-green'}>{failed ? '✗ 1' : '✓'}</span>
        <span className="text-term-dim">{duration}</span>
      </div>
    </div>
  );
}

export function Caret() {
  return (
    <span className="loop-caret -mr-[0.12em] inline-block h-[1.2em] w-[0.12em] align-[-0.2em] bg-term-text" />
  );
}

export function Keycap({ className, children, ...props }: ComponentProps<'kbd'>) {
  return (
    <kbd
      className={cn(
        'inline-grid min-w-[1.9em] place-items-center rounded-[0.4em] border border-term-tab-border bg-term-tab px-[0.45em] py-[0.15em] font-sans text-term-text shadow-[0_0.15em_0_0_#000]',
        className,
      )}
      {...props}
    >
      {children}
    </kbd>
  );
}

/** The input area pinned at the bottom of the window: prompt chips, then the text box. */
export function InputArea({
  folder,
  branch,
  children,
}: {
  folder: string;
  branch?: string;
  children: ReactNode;
}) {
  return (
    <div className="border-t border-term-separator px-[1.2em] pb-[1em] pt-[0.8em]">
      <div className="flex items-center gap-[0.5em]">
        <Chip icon="folder">{folder}</Chip>
        {branch ? (
          <Chip icon="branch" tone="green">
            {branch}
          </Chip>
        ) : null}
      </div>
      <div className="relative mt-[0.6em] text-term-text">{children}</div>
    </div>
  );
}
