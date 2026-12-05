# 10. Releases and updates

Releases are built by GitHub Actions and published on GitHub. The app checks
for a newer release and, if you agree, installs it and relaunches.

Decided by Thibault (2026-11-27): ad-hoc signing for now, a check at launch
and every 24 hours, ask before installing, and our own small updater rather
than Sparkle.

## Making a release

1. Once, from `apps/macos`: `bun scripts/release-keys.ts --set-secret` creates the Ed25519 key
   pair. The public key goes to `Resources/update-public-key.txt`
   (committed); the private key goes to the `UPDATE_SIGNING_KEY` GitHub secret,
   with a copy in `~/.config/terminal-release/` to keep somewhere safe.
2. Each release: `git tag v0.2.0 && git push origin v0.2.0`.
3. `.github/workflows/release.yml` builds libghostty (cached), runs the
   tests, builds the app with that version (`bun scripts/bundle.ts --version`),
   zips it and signs the zip (`bun scripts/release-package.ts`), then creates
   the GitHub release with `Terminal-<version>.zip` and
   `Terminal-<version>.zip.sig`, and notes generated from the commits.

Builds are for Apple silicon (libghostty is built for the runner's arch).

## Builds from master

Asked by Thibault (2026-12-05): a build that can be downloaded after each
build on master.

- `.github/workflows/macos-build.yml` runs on every push to `master` that
  changes `apps/macos` (or by hand from the Actions tab): it runs the tests,
  builds the app with `bun scripts/bundle.ts` and uploads
  `Terminal-<short sha>.zip` as an artifact of the run, kept 30 days.
- Download it from Actions → macOS Build → the run → Artifacts (needs a
  GitHub account with access to the repository).
- These are development builds: version 0.1.0, ad-hoc signed, **updater
  off**, so they never replace themselves with a release. Same right-click →
  Open (or `xattr`) on first launch as releases.

## Signing

- The app is **ad-hoc signed**, not notarised. The first download from GitHub
  needs a right-click → Open (or `xattr -dr com.apple.quarantine
  Terminal.app`). Updates installed by the app don't need that.
- Every zip is signed with the Ed25519 key. The app installs nothing whose
  signature doesn't match the public key it ships with.
- Developer ID signing and notarisation can be added later in the workflow.

## The updater (in the app)

- **Only in release builds** (`TerminalReleaseBuild` in Info.plist, set by
  `bundle.ts --version`). Local builds never check.
- **When:** at launch if the last check is more than 24 h old, then every
  24 h while the app runs, and from **Check for Updates…** in the app menu.
  This is the one exception to "no network calls": one small request to
  GitHub's latest-release API, nothing sent about the user.
- **Found a newer version:** a banner at the top of the terminal area of
  every window (like Warp's notices): "The Terminal 0.3.0 is available. You
  have 0.2.0." on the left; **Release Notes**, **Install and Relaunch**,
  **Skip This Version** and a close button on the right. Closing hides it
  until the next check finds the version again. A background check never
  pops an alert; **Check for Updates…** also answers with an alert (same three
  choices, **Later** leaves the banner up). While installing, the banner says
  it is downloading. Its look lives in `UpdateBanner.Tuning`.
- **Install:** download the `.sig` and the zip, check the signature, unzip
  with `ditto`, check the bundle id and version, swap the app in place, and
  relaunch once the old process has exited. All of this runs off the main
  thread; only the alerts are on it.
- If the app sits somewhere it can't write to, it says so and installs
  nothing.
- Settings to tune (repository, interval) live in `UpdateTuning`
  (`Sources/Terminal/Update/Updater.swift`).

## Testing without publishing

`TERMINAL_UPDATE_URL` points the updater at another "latest release" URL.
A local Bun server that serves the same JSON and the two files is enough to
run the whole flow (check, alert, download, verify, swap, relaunch) on a
release build.
