# Build and test the macOS app on pull requests and master

## Context and Problem Statement

Since ADR 0059, `macos-release.yml` runs only on version tags, and it was the only workflow that built the app and ran `swift test`.
`Validate Code` ignores `apps/macos` (ADR 0054), so a change that breaks the build or a test now shows only when someone tries to release.
GitHub also keeps a tag's caches from other tags, so with no run on `master` every release and candidate would build libghostty again.

Where should the app be built and tested without publishing it?

## Considered Options

- A separate workflow on pull requests and on pushes to `master`.
- The same workflow on pull requests only, like `Validate Code` (ADR 0048).
- Pull request and `master` triggers in `macos-release.yml`, with the publishing steps skipped.

## Decision Outcome

Chosen option: "a separate workflow on pull requests and on pushes to `master`", because it catches a broken app before the merge and keeps on `master` a libghostty cache that every tag can restore.

- `.github/workflows/macos-build.yml` installs the tools, restores or builds libghostty, runs `swift test`, then `bun scripts/bundle.ts`. It uploads nothing.
- Pull requests only was rejected because a cache saved by a pull request can be read by that pull request alone. ADR 0048 dropped the run on `master` to save paid minutes; the repository is now public, so its runners are free, and a run takes about 3 minutes with the cache.
- Adding the triggers to `macos-release.yml` was rejected because that workflow can write to the repository and reads the update signing key, and a pull request's code should run with neither. The new workflow has read-only permissions and no secret.
- It runs when `apps/macos/**` (Markdown aside) or the workflow itself changes, the filter releases used before ADR 0059. `mise.toml` is left out because it also pins the website's Node and Bun.
- It uses the cache key and paths of `macos-release.yml`, or a release would not find the cache.
- A new push to a pull request cancels its previous run; runs on `master` are left to finish, so the cache gets saved.

### Consequences

- Good, because a broken build or test shows on the pull request, not at release time.
- Good, because a release or a candidate restores libghostty from `master` instead of building it.
- Bad, because the build steps are written twice, and a change to the cache step in one file only makes releases build libghostty again.
- Bad, because a change to `mise.toml` alone changes the cache key without starting this workflow: start it by hand on `master`, or the next app change does it.
- Bad, because GitHub deletes a cache nobody has read for 7 days, so the first run after a quiet week builds libghostty again, about 5 minutes more.
- Bad, because `bundle.ts` runs without `--version`, so what only a release does (zip, signature, updater key) is still first exercised by a tag.
