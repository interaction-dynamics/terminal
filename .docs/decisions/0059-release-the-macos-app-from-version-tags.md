# Release the macOS app from version tags

## Context and Problem Statement

Every merge into `master` that changed the app published a release, which installed copies offer as an update within a day (ADR 0055).
Thibault asked on 2026-12-31 to stop releasing automatically from `master`, so that merging and shipping are two separate decisions.

What should start a release instead?

## Considered Options

- Push a version tag `v<major>.<minor>.<patch>`.
- Create the release in the GitHub UI, and let the workflow add the files to it.
- Start the workflow by hand from the Actions tab.

## Decision Outcome

Chosen option: "push a version tag", because release candidates already work this way (ADR 0058), the tag gives both the commit and the version, and the release only becomes public once the app is built, tested and signed.

- A release created in the GitHub UI is public and latest before its zip exists: the website's download link leads to an empty release while the app builds, and for good if the build fails.
- Starting the workflow by hand needs the version typed in a form, and builds whatever `master` is at that moment.
- The tag must be on `master`, because the key installed copies trust should not sign code that is not merged.
- The tag must not be older than the latest release, because each release is marked latest.
- `DEV_VERSION` in `apps/macos/scripts/bundle.ts` is now only the version of local builds.

This supersedes ADR 0055.
ADR 0058 stands, except that starting the workflow by hand is gone: a tag is the only trigger.

### Consequences

- Good, because several merges can ship as one release, when Thibault decides.
- Good, because versions are chosen and follow each other, instead of counting workflow runs.
- Good, because a release can carry the number of the candidate that was tested.
- Good, because the path filter is gone: a website-only merge cannot release the app by mistake.
- Bad, because releasing is a manual step that can be forgotten, so installed copies can fall behind `master`.
- Bad, because a build or test failure of the app only shows when a tag is pushed: this workflow is the only one that builds it (fixed by ADR 0060).
- Bad, because a tag's run cannot read a cache saved by another tag's run, and `master` no longer saves one: once its current cache expires, every release and candidate builds libghostty again, a few minutes more (fixed by ADR 0060).
