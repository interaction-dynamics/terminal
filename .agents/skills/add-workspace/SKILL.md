---
name: add-workspace
description: Add a new app, service or shared package to the project's monorepo as a Bun workspace run by Turborepo — right folder, scoped name, shared TypeScript config, standard task names, workspace dependencies, and lint, knip and boundary checks wired in.
when_to_use: The user asks for a new app (mobile, desktop, API, worker, CLI, second web app), a backend service, a shared package or library, or code in another language (Rust, Swift), or code must be shared between two apps. Never create a separate repository for these.
---

# Add a Workspace

Every part of the project lives in this monorepo. Rule:
`.agents/rules/monorepo.md`.

## 1. Choose the folder and the name

| Kind                                           | Folder            | Name                     |
| ---------------------------------------------- | ----------------- | ------------------------ |
| App or service (web, mobile, API, worker, CLI) | `apps/<name>`     | `@ship-it/<name>`        |
| Shared package (UI kit, business logic, utils) | `packages/<name>` | `@ship-it/<name>`        |
| Tool configuration                             | `config/<name>`   | `@ship-it/<name>-config` |

Name it after what it does (`mobile`, `api`, `pricing-engine`), not the
technology. Read the scope from the root `package.json` (`@ship-it` here,
another scope in a rebranded project). Check first that no existing workspace
already does the job (`ls apps packages domain infrastructure config`): a
vendor integration belongs in `infrastructure/adapters`
(`hexagonal-adapters` skill) and a domain model in `domain/entities`
(`domain-entities` rule), not in a new workspace.

For a new app, write or update the feature spec first
(`.agents/rules/feature-specs.md`) and record the technical choice (framework,
language) in a decision record (`.agents/rules/decision-records.md`).

## 2. Create it

**TypeScript package** (`packages/<name>`):

```jsonc
// packages/<name>/package.json
{
  "name": "@ship-it/<name>",
  "version": "0.0.1",
  "type": "module",
  "exports": { ".": "./src/index.ts" },
  "scripts": {
    "check-types": "tsc --noEmit",
    "test": "vitest src/",
    "test:ci": "vitest run src/",
  },
  "devDependencies": {
    "@ship-it/typescript-config": "workspace:*",
    "typescript": "<same version as the other workspaces>",
  },
}
```

```json
// packages/<name>/tsconfig.json
{
  "$schema": "https://json.schemastore.org/tsconfig",
  "extends": "@ship-it/typescript-config",
  "include": ["src"]
}
```

Add `vitest` and a `vitest.config.ts` only when the package has tests; copy the
versions the other workspaces use.

**App** (`apps/<name>`): scaffold it with the framework's own generator inside
`apps/` (for example `bunx create-expo-app apps/mobile`), then:

- delete any lockfile, `.git` folder or tool-version file it created;
- rename it to `@ship-it/<name>` and make its `tsconfig.json` extend
  `@ship-it/typescript-config`;
- give it the standard scripts that apply (`dev`, `build`, `check-types`,
  `test`, `test:ci`) and remove its own lint and format setup: the root oxlint
  and oxfmt cover every workspace.

**Another language** (Rust, Swift): keep the native layout inside the folder
(`Cargo.toml`, `Package.swift`) and add a `package.json` whose scripts wrap the
native tool, so Turborepo runs it like the rest:

```json
{
  "name": "@ship-it/<name>",
  "private": true,
  "scripts": {
    "build": "cargo build --release",
    "test:ci": "cargo test",
    "check-types": "cargo check"
  }
}
```

Pin the toolchain in the root `mise.toml` (`rust = "<version>"`), not in a
file of the workspace.

## 3. Wire it into the monorepo

1. **Workspaces**: the root `package.json` already lists `apps/*`,
   `config/*`, `domain/*`, `infrastructure/*` and `packages/*`; add a glob only
   for a new top-level folder (avoid one).
2. **Dependencies**: in each consumer, add `"@ship-it/<name>": "workspace:*"`
   and import the package by name, then run `bun install` at the root.
3. **Turborepo**: if a task writes output somewhere other than `.next/` or
   `dist/` (for example `target/` for Rust), add it to the task's `outputs` in
   `turbo.json`. Read the installed Turborepo docs first (see `AGENTS.md`).
4. **knip**: add the workspace to `knip.jsonc` with its entry points.
5. **Boundaries**: add the folder to `lint:boundaries` in the root
   `package.json` when it is a TypeScript workspace outside `apps`, `domain`
   and `infrastructure`, and add rules to `.config/dependency-cruiser.cjs` if
   it must not import something (a package never imports an app).
6. **Deployment**: a new deployable app gets its own Vercel project with
   **Root Directory** `apps/<name>` (`.docs/how-to/deploy-to-vercel.md`).
7. **Docs**: add the workspace to the layout in
   `.docs/architecture/overview.md` and to the list at the top of `AGENTS.md`.

## 4. Move shared code into it

When the package exists because two apps need the same code, move the code
(`git mv`), update every import to `@ship-it/<name>`, and delete the copies.
Never leave two versions of the same code.

## 5. Check

```bash
bun install
bun run check-types
bun run lint
bun run lint:boundaries
bun run knip
bun run test:ci
bun run build
```

Every command must pass from the root. Commit with a scope naming the
workspace: `feat(mobile): add the mobile app workspace`.
