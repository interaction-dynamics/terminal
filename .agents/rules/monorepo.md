# Monorepo

Apply this rule whenever you add code that is not a change inside an existing
workspace: a new app (web, mobile, desktop, CLI), a backend service, a shared
package, a script, or code in another language (Rust, Swift).

## Rule

**One project, one repository: this monorepo.**
Everything a project needs lives here, as Bun workspaces run by Turborepo:
web and mobile apps, backend services, shared packages, domain entities,
adapters, tooling, specs and docs.
Never create a second repository, a git submodule or a copied folder for a part
of this project; add a workspace instead.

## Where code goes

| The code is…                                                          | It goes in…                                                               | Package name             |
| --------------------------------------------------------------------- | ------------------------------------------------------------------------- | ------------------------ |
| Something people run or deploy: web app, mobile app, API, worker, CLI | `apps/<name>/`                                                            | `@ship-it/<name>`        |
| A domain model shared by apps                                         | `domain/entities/` (`domain-entities.md`)                                 | `@ship-it/entities`      |
| A vendor integration                                                  | `infrastructure/adapters/src/<capability>/` (`hexagonal-architecture.md`) | `@ship-it/adapters`      |
| Code shared by two or more apps (UI kit, business logic, utilities)   | `packages/<name>/`                                                        | `@ship-it/<name>`        |
| Shared tool configuration (TypeScript, lint presets)                  | `config/<name>/`                                                          | `@ship-it/<name>-config` |
| Code used by one app only                                             | Inside that app (`feature-layout.md` for `apps/web`)                      | —                        |

`@ship-it` is the scope of this repository; a project created from the
boilerplate renames it with the `rebrand-project` skill.

## How workspaces work together

- **Depend through the workspace, never through paths.** Add
  `"@ship-it/<name>": "workspace:*"` to the consumer's `package.json` and import
  the package by name. Never import another workspace with a relative path
  (`../../packages/…`).
- **Expose a public API.** A package exports its entry points in the
  `exports` map of its `package.json`; consumers import only those.
- **One toolchain.** One `bun.lock` at the root, versions pinned in `mise.toml`,
  one oxlint, oxfmt, knip and dependency-cruiser setup, `tsconfig.json`
  extending `@ship-it/typescript-config`.
- **Same task names everywhere.** Each workspace exposes the tasks that apply
  to it (`dev`, `build`, `check-types`, `test`, `test:ci`) so `turbo` runs and
  caches them from the root. A workspace in another language wraps its tool in
  these scripts (`"build": "cargo build --release"`, `"test:ci": "cargo test"`).
- **One change, one pull request.** A change that spans an app and a package
  lands in one pull request, so both stay in step.

Use the `add-workspace` skill to add a workspace.

## Red flags

- A new repository, submodule or copy of a package for a part of the project.
- Code copied between two apps instead of moved to `packages/`.
- A relative import across workspace folders, or a dependency on a workspace
  through a `file:` or `link:` path.
- A workspace with its own lockfile, its own tool versions, or task names that
  `turbo` does not know.
- A workspace outside `apps/`, `packages/`, `domain/`, `infrastructure/` or
  `config/`.

## Why

Interaction Dynamics builds every project as a monorepo (playbook, technical
decision 0001): one place to clone, one pull request for a cross-cutting change,
one set of tools and versions, and code shared between web, mobile and backend
without publishing packages. See ship-it ADR 0007 for the boilerplate's monorepo setup.
