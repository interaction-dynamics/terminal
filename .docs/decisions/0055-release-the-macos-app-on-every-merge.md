# Release the macOS app on every merge into master

Superseded by [ADR 0059](0059-release-the-macos-app-from-version-tags.md).

## Context and Problem Statement

`macOS Build` uploaded each `master` build of `apps/macos` as a 30-day Actions artifact: version 0.1.0, updater off, downloadable only by someone signed in to GitHub with access to the repository.
Real releases (updater on, signed zip) came only from a version tag pushed by hand, which is easy to forget, so what users install drifts from `master`.
The Work Productivity repository solves the same problem for its menu bar app by publishing a GitHub release on every merge (its ADR 0047).

When should the macOS app be released, and how is each release versioned?

## Considered Options

For the trigger:

- Every push to `master` that changes `apps/macos` (the existing path filter, ADR 0054).
- Every push to `master`, like Work Productivity.
- Keep version tags, plus Actions artifacts for `master`.

For the version:

- `major.minor` from `DEV_VERSION` in `apps/macos/scripts/bundle.ts`, with the workflow's run number as the patch.
- Bump the version in a commit for every release.
- Derive versions from Conventional Commits with a release tool.

## Decision Outcome

Chosen options: "every push to `master` that changes `apps/macos`" and "`major.minor` from `bundle.ts`, run number as the patch", because the user asked for an installable build on every `master` build the way Work Productivity does it, a website-only merge would only publish an identical binary, and a run number gives a unique, increasing version without a commit back to `master`.

- `.github/workflows/macos-release.yml` replaces `macos-build.yml` and `release.yml`: tests, `bun scripts/bundle.ts --version`, `bun scripts/release-package.ts` (zip + Ed25519 signature), then `gh release create v<major>.<minor>.<run>` on the merged commit, marked latest.
- The notes are `apps/macos/release-notes.md` (install steps, version and SHA-256 filled in) followed by GitHub's generated list of merged pull requests.
- Since 2026-12-16 the path filter leaves out Markdown in `apps/macos` and `mise.toml`, because website changes touch both without changing the app: v0.1.4 was released for a website FAQ fix that also updated the app's spec and release notes, and `mise.toml` pins the website's Node and Bun.
- Re-running a workflow run reuses its tag and replaces the files.
- Bump `major` or `minor` in `DEV_VERSION` to start a new series; the patch keeps counting runs.
- Since 2026-12-31 the workflow also publishes release candidates from `v*-rc.<n>` tags (ADR 0058).

### Consequences

- Good, because the downloadable app, the website's download link and every installed copy (through the in-app updater) follow `master`.
- Good, because releasing needs no manual step and no commit back to `master`.
- Bad, because every app change ships to installed copies at once: there is no separate stable channel any more.
- Bad, because a change to the Zig pin alone, or to the release notes, only ships with the next app change or a run started by hand.
- Bad, because patch numbers jump (they count workflow runs, not app changes).
- Bad, because the workflow fails until the `UPDATE_SIGNING_KEY` secret and `Resources/update-public-key.txt` exist (`bun scripts/release-keys.ts --set-secret`).
- Bad, because the app is ad-hoc signed and not notarized: users still confirm the first launch.
