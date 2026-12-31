# Run CI only for the project that changed

## Context and Problem Statement

The repository holds two projects: the macOS app in `apps/macos` and the website (ADR 0051).
`Validate Code` (lint, format, types, unit tests, build, end-to-end tests) ran on every pull request, even one that only changed the macOS app, although every check in it ignores `apps/macos` (oxfmt, oxlint and knip list it in their ignore patterns).
`Features` checked the macOS app's feature folders on every pull request and every push to `master`, even when only the website changed.
`macOS Build` already ran only when `apps/macos/**` or `mise.toml` changed.
How should each workflow decide whether to run?

## Considered Options

- Workflow-level `paths` / `paths-ignore` filters
- A first job that detects changed paths (for example `dorny/paths-filter`) and gates the other jobs with `if:`
- Keep running every workflow on every change

## Decision Outcome

Chosen option: "Workflow-level `paths` / `paths-ignore` filters", because they need no extra action or job and `master` has no required status checks, so a workflow that does not start cannot block a merge.

- `Validate Code` ignores pull requests that only change `apps/macos/**` or the macOS-only workflows (`features.yml`, `macos-build.yml`, `release.yml`; both replaced by `macos-release.yml` in ADR 0055; `macos-build.yml` is back since ADR 0060).
  Any other file, including `.docs`, `specs/`, root config, `mise.toml` (it also pins the Node and Bun versions the website uses) and `validate.yml` itself, still runs it.
- `Features` runs only when `apps/macos/**` or `features.yml` changes.
- `macOS Build` keeps its existing filter; `Release` runs on version tags; `Audit Dependencies` keeps its filter on `bun.lock` and `package.json` files; `Validate PR Title` runs on every pull request because it checks the title, not the files.

The paths-filter job was rejected because it adds a third-party action and a job to every run, and only pays off once a skipped workflow must still report a status for a required check.
Running everything was rejected because a macOS-only pull request waited for website checks that could not fail because of it.

### Consequences

- Good, because a macOS-only pull request no longer runs the website's install, build and end-to-end tests, and a website-only change no longer runs the macOS feature check.
- Bad, because if `Validate Code` or `Features` becomes a required status check, a pull request that skips the workflow stays pending forever; switch to the paths-filter job then.
- Bad, because a new file the website depends on inside `apps/macos`, or a new macOS-only file outside it, must be added to the filters by hand.
