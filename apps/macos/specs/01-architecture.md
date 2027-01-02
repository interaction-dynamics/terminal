# 1. Architecture

## Principle

Build the **app**, not the **engine**. Everything this project cares about
(look, hotkey window, smart input, autocompletion) sits next to the engine,
not inside it.

## Layers

```text
┌──────────────────────────────────────────────────────────┐
│ App (Swift / AppKit)                                     │
│  • Windows: hotkey dropdown + normal windows             │
│  • Tab bar, theme, config                                │
│  • Smart input: text box, ghost suggestions, Tab menu    │
│  • History store (SQLite) + ranking                      │
│  • Completion specs runner (JavaScriptCore)              │
├──────────────────────────────────────────────────────────┤
│ Engine layer (our own thin Swift wrapper)                │
│  • TerminalSurface protocol: write input, resize,        │
│    focus, events (title, cwd, prompt marks, exit codes)  │
├──────────────────────────────────────────────────────────┤
│ libghostty (Zig, C API)                                  │
│  • PTY + shell process                                   │
│  • Escape-code parsing, screen grid, scrollback          │
│  • Metal renderer, fonts, Unicode                        │
└──────────────────────────────────────────────────────────┘
```

## The engine layer

- All engine calls go through **one Swift protocol** (`TerminalSurface`).
  No other file imports the libghostty C API.
- This keeps the engine swappable. If we later want more control, the planned
  path is **libghostty-vt** (parsing and screen state only) plus our own Metal
  renderer, behind the same protocol.
- Events the app needs from the engine:
  - **Prompt marks** (OSC 133: prompt start, input start, command started,
    command finished with exit code). These drive the smart input.
  - **Current folder** (OSC 7).
  - **Window title**, bell, child process exit.
  - **Alternate screen** on/off (full-screen programs like vim, htop).

## libghostty

- Ghostty's macOS app is itself Swift on top of libghostty's C API, so this is
  a known-good path. cmux is an outside app that embeds it the same way.
- **The API is not officially stable.** Pin libghostty to one Ghostty commit
  or release. Upgrade on purpose, never automatically.
- Pinned to **Ghostty v1.4.0**, built with Zig 0.17.1 (pinned in `mise.toml`)
  as `GhosttyKit.xcframework` by `scripts/build-libghostty.ts`. Needs Xcode's
  Metal Toolchain. The app is a Swift package (`Package.swift`) linking that
  xcframework; `scripts/bundle.ts` assembles and signs `Zeph.app`.
- **Conditional config breaks per-surface options.** When the config uses a
  `light:…,dark:…` theme, libghostty rebuilds each new surface's config from
  the file and drops the env vars and command the app passes. The app
  resolves light/dark itself and hands libghostty a plain theme.
- Ghostty is MIT-licensed. Keep its licence file in the repo.

## Shell integration

- **Our own scripts**, not Ghostty's: Ghostty's shell integration is GPL-3.0,
  unlike the rest of Ghostty, so it is neither reused nor bundled. They live in
  `Resources/shell-integration/` and are injected when a shell starts
  (zsh: `ZDOTDIR` points at ours, which then loads the user's), so dotfiles
  don't need changes.
- zsh: `precmd` emits OSC 133;D (exit code) and OSC 7 (folder, host
  `localhost` because libghostty only accepts a local host), `preexec` emits
  OSC 133;C. OSC 7 at each prompt is how the app knows the prompt is ready.
  With the smart input on, the shell's own prompt is emptied.
  With it off, the prompt is wrapped in OSC 133;A (prompt start) and 133;B
  (input start), so on a resize libghostty erases it before reflowing and
  zsh draws it once, instead of leaving the reflowed old copy beside the
  new one. Every new tab resizes once: libghostty starts the shell at a
  placeholder size, before the view has its real one.
- **`ssh`**: programs run with `TERM=xterm-ghostty`, which remote hosts
  usually don't know, so `clear`, `vim` or `less` fail there. The zsh
  integration wraps `ssh` in a function that sends `TERM=xterm-256color`
  instead; local programs keep `xterm-ghostty`. Nothing is installed on the
  remote host. Not covered: other shells, and programs or scripts that start
  `ssh` themselves.
- **zsh first** (the macOS default), then fish and bash.

## Threads

- **Main thread:** UI and input only. Nothing that can take more than ~1 ms.
- **Engine threads:** owned by libghostty (IO, rendering).
- **Background queue:** history queries, ranking, completion specs, file
  listing. Every query is cancellable: a new keystroke cancels the old one.

## Repo layout

```text
terminal/                     # the monorepo: the app and its website
├── README.md
├── AGENTS.md, CLAUDE.md      # rules for agents working in this repo
├── mise.toml                 # pinned Zig, Bun and Node
├── apps/
│   ├── macos/                # the app (this project)
│   │   ├── CLAUDE.md         # rules for agents working on the app
│   │   ├── Package.swift     # Swift package: the app and its tests
│   │   ├── specs/            # this folder
│   │   ├── Sources/Zeph/
│   │   │   ├── App/          # launch, menus (application glue)
│   │   │   ├── Engine/       # TerminalSurface + libghostty wrapper (shared)
│   │   │   ├── Config/       # config file, themes (shared)
│   │   │   ├── Git/          # branch and repo root, read from .git (shared)
│   │   │   ├── Shared/       # small views used by several features
│   │   │   └── features/     # one folder per feature, each with a README
│   │   │       ├── shell-choice/      autocompletion/   updates/
│   │   │       ├── smart-input/       tabs/             hotkey-window/
│   │   │       └── settings/          onboarding/       terminal-window/
│   │   ├── Resources/        # shell integration scripts, update public key
│   │   ├── Tests/
│   │   ├── Vendor/ghostty/   # pinned libghostty build output
│   │   └── scripts/          # Bun/TypeScript tooling (build libghostty, bundle, release)
│   └── web/                  # the website (Next.js)
└── config/, domain/, infrastructure/, specs/   # the website's packages and specs
```

## Settings

- One JSON file, `~/.config/zeph/settings.json`, edited by hand or
  through the Settings tab, kept in sync in real time.
  See [settings](09-settings.md).
