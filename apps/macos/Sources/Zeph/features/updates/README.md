---
owner: friedrith
creation_date: 2026-11-27
status: active
---

# Updates

Tells the user when a new version is on GitHub and installs it in one click, then relaunches.

## How it works

- `Updater` checks GitHub's latest release at launch and every 24 h (release builds only), verifies the Ed25519 signature of the zip, swaps the app and relaunches.
- `UpdateBanner` shows a newer version at the top of every window: Release Notes, Install and Relaunch, Skip This Version, close.
- `ReleaseNotes` renders the release's Markdown notes in the Check for Updates… alert.
- Releases are built by `.github/workflows/macos-release.yml` when a version tag such as `v0.2.0` is pushed on a commit of `master`; a merge alone releases nothing. A tag such as `v0.2.0-rc.1`, on any branch, publishes a release candidate, which the updater never offers.

## Related

- Spec: [Releases and updates](../../../../specs/10-updates.md)
- Shown in: [Terminal window](../terminal-window/README.md)
- Decisions: see `__docs__/decisions/`.
