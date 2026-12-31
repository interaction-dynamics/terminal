# Zeph

**What Warp should have been.**

A fast, light terminal for macOS, built on Ghostty's engine.

## Projects

This monorepo holds two projects, side by side in `apps/`:

| Project         | Folder                     | Stack                              |
| --------------- | -------------------------- | ---------------------------------- |
| **The app**     | [`apps/macos`](apps/macos) | Swift, AppKit, libghostty          |
| **The website** | [`apps/web`](apps/web)     | Next.js on the Ship it boilerplate |

```text
apps/
├── macos/       # the macOS app: Package.swift, Sources/, Tests/, Resources/, scripts/, specs/
└── web/         # the website (Next.js)
config/          # website: shared TypeScript configuration
domain/          # website: domain entities
infrastructure/  # website: vendor adapters
specs/           # website: feature specs
```

## The app

Start with the [specs](apps/macos/specs/README.md).

### Build

Needs macOS 14+, Xcode with the Metal Toolchain, and [mise](https://mise.jdx.dev)
(for the pinned Zig and Bun). Run from `apps/macos`:

```bash
cd apps/macos
xcodebuild -downloadComponent MetalToolchain   # once
mise install
bun scripts/build-libghostty.ts                # clones and builds Ghostty v1.4.0 (a few minutes)
bun scripts/bundle.ts --open                   # builds build/Zeph.app and opens it
```

`swift test` runs the logic tests (config, history ranking, completion).
Launch with `TERMINAL_DEBUG=1` to print shell events to stderr.

### Release

Merging into `master` releases nothing. Push a version tag on a commit of `master` to publish a GitHub
release, which the app offers to installed copies:

```bash
git fetch origin && git tag v0.1.12 origin/master && git push origin v0.1.12
```

One-time setup and details:
[apps/macos/specs/10-updates.md](apps/macos/specs/10-updates.md).

## The website

Lives in `apps/web`; run its commands from the repository root.

Built on [Ship it](https://github.com/interaction-dynamics/ship-it), a boilerplate with [Next.js](https://nextjs.org/), [Tailwind CSS](https://tailwindcss.com/), and [TypeScript](https://www.typescriptlang.org/).

### Pull Boilerplate Updates

```bash
git remote add boilerplate git@github.com:interaction-dynamics/ship-it.git
git pull boilerplate master --rebase
```

> You can also follow the steps in the [GETTING_STARTED.md](./GETTING_STARTED.md) for more customization.

### Getting Started

If you use [mise](https://mise.jdx.dev/), install the Bun and Node versions pinned in `mise.toml`:

```bash
mise trust
mise install
```

Then, run the development server:

```bash
bun install

bun dev
```

### Libraries

This is a [Next.js](https://nextjs.org/) project bootstrapped with [`create-next-app`](https://github.com/vercel/next.js/tree/canary/packages/create-next-app).

- React
- [Next.js](https://nextjs.org/)
- Tailwind
- Typescript
- Vitest
- React Testing Library
- Oxlint
- Oxfmt
- Playwright (including accessibility tests)
- Commitlint
- Github Actions
- Dark mode
- Custom Translation system
- Lefthook
- [shadcn/ui](https://ui.shadcn.com/)
- Stripe
- Google Analytics
- Hotjar
- Markdown support
- [Mailgun](https://www.mailgun.com/) OR [Resend](https://resend.com) with [React.Email](https://react.email)
- Custom Error pages
- Localized date and time formatting
- Dark mode toggle
- Language selector
- PostHog OR Vercel flags OR Statsig

### AI Agent Support

This project ships with pre-configured rules and skills for AI coding assistants (Claude Code, Cursor, etc.).

- **`.agents/rules/`** — coding conventions the agent must follow (commits, architecture, Next.js, UI, etc.)
- **`.agents/skills/`** — step-by-step procedures the agent can invoke (`hexagonal-adapters`, `rebrand-project`, `client-changelog`, `design-taste-frontend`)
- **`.agents/hooks/`** — pre-push checks (format, lint, commitlint, and build, type check and unit tests for affected packages) run in parallel before every `git push`
- **`.claude/`** — Claude Code session configuration (permissions, hooks, launch targets)

No extra setup required — the rules and skills are picked up automatically when you open the project in a supported editor.

### Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details on our code of conduct, and the process for submitting pull requests.

### License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
