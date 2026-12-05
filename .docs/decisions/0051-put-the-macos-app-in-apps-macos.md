# Put the macOS app in apps/macos

## Context and Problem Statement

The repository holds two projects: the macOS app (Swift, AppKit, libghostty) and its website (Next.js).
The app lived at the root (`App/`, `Package.swift`, `scripts/`, `Vendor/`, numbered files in `specs/`), mixed with the website's monorepo files, so the root did not show which folders belong to which project.
How should the folders be laid out so the monorepo shows the two projects?

## Considered Options

- Move the app to `apps/macos`, beside `apps/web`
- Two top-level folders, `app/` and `website/`, with the whole Bun monorepo moved into `website/`
- Keep the app at the root and only document the split

## Decision Outcome

Chosen option: "Move the app to `apps/macos`, beside `apps/web`", because `apps/` is where a monorepo lists its deployable projects, and it leaves the website's paths (Vercel Root Directory `apps/web`, Bun workspaces, Turborepo, CI) untouched.

The app keeps everything it needs in its folder: `Package.swift`, `Sources/`, `Tests/`, `Resources/`, `scripts/`, `specs/`, `Vendor/` and its agent rules (`apps/macos/CLAUDE.md`, imported by the root `CLAUDE.md`).
The redundant `App/` level is dropped, so sources are at `apps/macos/Sources`.
`apps/macos` has no `package.json`, so it is not a Bun workspace and `turbo` never runs Swift builds; its commands run from `apps/macos`.
The root `specs/` keeps the website's Spec Kit feature specs only.

### Consequences

- Good, because the root and `apps/` show the two projects at a glance, each with its own README, specs and rules.
- Good, because the app's Bun scripts resolve paths from their own folder, so they work unchanged.
- Good, because the website's tooling only needed `apps/macos` added to its ignore lists (oxlint, oxfmt, knip, dependency-cruiser).
- Bad, because the app's commands now run from `apps/macos`, and the release workflow sets that working directory.
- Bad, because local build outputs (`Vendor/ghostty`, `build/`, `.build/`) must be moved or rebuilt in existing checkouts.
