# Publish release candidates of the macOS app from tags

## Context and Problem Statement

Every app change merged into `master` ships to installed copies at once (ADR 0055), so a change on a branch can only be tried by others, or on another Mac, after it is released.
The release workflow could already be started by hand on any branch, but it then published that branch as the latest release, which every installed copy offers as an update.

How can a branch be built and shared for testing without installed copies hearing about it?

## Considered Options

For the trigger:

- A pushed tag `v<major>.<minor>.<patch>-rc.<n>`.
- Start the release workflow by hand on the branch.
- Every push to a branch or pull request.

For the result:

- A GitHub pre-release.
- An Actions artifact.

For the signature of the zip:

- No update signature on candidates.
- Sign them like releases.

## Decision Outcome

Chosen options: "a pushed tag", "a GitHub pre-release" and "no update signature on candidates".

- A tag, because Thibault asked that only tagged branches create a candidate, with `rc` in the version; the tag says which commit was built and gives its version.
- The same workflow, because candidates then go through the exact build and tests of a release.
- A pre-release, because anyone can download it without a GitHub account and it does not expire, while GitHub leaves pre-releases out of "latest", which the website's link and the updater read.
- No update signature, because the updater never installs a candidate, and the key that installed copies trust should not sign code that is not merged.

Any other ref than `master` or such a tag fails before the build.
The updater now counts `0.2.0` as newer than `0.2.0-rc.1`, so a tester's copy moves on to the release.

### Consequences

- Good, because a branch can be tried on any Mac before it is merged, and no user is notified.
- Good, because starting the workflow by hand on a branch can no longer publish it to every user.
- Good, because a tag on a commit that still has the old workflow does nothing.
- Bad, because starting the workflow by hand on a branch cut before this change still publishes it as latest, until `master` is merged into it.
- Bad, because the version is typed by hand: a number at or below the latest release makes the candidate offer that release at once.
- Bad, because a release's patch is a run number, so the release that contains the change may not have the candidate's number.
- Bad, because candidates stay on the releases page until someone deletes them, and anyone with write access can publish one.
