# 10. Releases and updates

Releases are built by GitHub Actions and published on GitHub. The app checks
for a newer release and, if you agree, installs it and relaunches.

Decided by Thibault (2026-11-27): ad-hoc signing for now, a check at launch
and every 24 hours, ask before installing, and our own small updater rather
than Sparkle.

## Making a release

Push a version tag on a commit of `master`. Merging into `master` publishes
nothing (ADR 0059): pull requests and merges that change the app only build and
test it (`.github/workflows/macos-build.yml`, ADR 0060).

1. Once, from `apps/macos`: `bun scripts/release-keys.ts --set-secret` creates the Ed25519 key
   pair. The public key goes to `Resources/update-public-key.txt`
   (committed); the private key goes to the `UPDATE_SIGNING_KEY` GitHub secret,
   with a copy in `~/.config/terminal-release/` to keep somewhere safe.
2. Tag the commit to release, with a number after the latest release:
   `git fetch origin && git tag v0.1.12 origin/master && git push origin v0.1.12`.
   This runs `.github/workflows/macos-release.yml`: it builds libghostty
   (unless cached), runs the tests, builds the app with the tag's version
   (`bun scripts/bundle.ts --version`), zips and signs it
   (`bun scripts/release-package.ts`), then creates the GitHub release, marked
   latest, with `Zeph-<version>.zip` and `Zeph-<version>.zip.sig`.
3. The notes are `apps/macos/release-notes.md` (install steps, version and the
   zip's SHA-256 filled in), then GitHub's list of merged pull requests.
4. The run fails before building when the tag is not `v<major>.<minor>.<patch>`
   (or a candidate, below), is not on `master`, or is older than the latest
   release. Delete a wrong tag with `git push --delete origin <tag>` and
   `git tag -d <tag>`.
5. Re-running a run reuses its tag and replaces the files.

Asked by Thibault (2026-12-31): "do not release automatically when on master.
Do you think it is better to come from a git tag or from the github UI
release?" A tag: don't create the release in the GitHub UI. It would be public
and latest before its zip exists, so the website's download link would lead to
a release with nothing to install until the build ends, or for good if it
fails.

Builds are for Apple silicon (libghostty is built for the runner's arch).

## Release candidates

Asked by Thibault (2026-12-31): "update the pipeline to be able to create
release candidate from branches", then: "it will create a build but it won't
notify zeph instance that there is a new version available. The version number
will contain rc. Not all branches will create a release candidate. It needs to
be tagged" (ADR 0058).

- **Tag a commit to make one**, on any branch, once it is pushed:
  `git tag v0.1.11-rc.1 && git push origin v0.1.11-rc.1`. A branch without
  such a tag publishes nothing.
- **The version is the tag**, `<major>.<minor>.<patch>-rc.<n>`, and shows in the
  app. Take the patch after the latest release, and raise `n` for each new try.
- The commit must contain this version of the workflow: merge `master` into an
  older branch first, or the tag does nothing.
- Same build and tests as a release, published as a GitHub **pre-release** with
  the notes in `apps/macos/release-notes-candidate.md`, then the changes since
  the last release.
- **No installed Zeph is told about it**: it is never marked latest, so the
  updater and the website's download link don't see it. It is not signed with
  the update key either, so the updater would refuse it, and code that is not
  merged never gets that key.
- A Mac running a candidate still checks for updates: it is offered the
  release with the same number or a later one, never another candidate.
- Candidates stay on GitHub until deleted:
  `gh release delete v0.1.11-rc.1 --cleanup-tag`.

## Signing

- The app is **ad-hoc signed**, not notarised. On the first launch of a
  download from GitHub, macOS says it "could not verify Zeph is free of
  malware". The user clicks **Open Anyway** in System Settings › Privacy &
  Security, or runs `xattr -dr com.apple.quarantine /Applications/Zeph.app`.
  Right-click → Open no longer skips the check on macOS 15 and later, so the
  release notes and the website don't suggest it (Thibault, 2026-12-05).
  Updates installed by the app don't need any of this.
- Every release zip is signed with the Ed25519 key (release candidates are
  not). The app installs nothing whose signature
  doesn't match the public key it ships with.
- Developer ID signing and notarisation can be added later in the workflow.

## The updater (in the app)

- **Only in release builds** (`TerminalReleaseBuild` in Info.plist, set by
  `bundle.ts --version`). Local builds never check.
- **When:** at launch if the last check is more than 24 h old, then every
  24 h while the app runs, and from **Check for Updates…** in the app menu.
  This is the one exception to "no network calls": one small request to
  GitHub's latest-release API, nothing sent about the user.
- **Found a newer version:** a banner at the top of the terminal area of
  every window (like Warp's notices): "Zeph 0.3.0 is available. You
  have 0.2.0." on the left; **Release Notes**, **Install and Relaunch**,
  **Skip This Version** and a close button on the right. Closing hides it
  until the next check finds the version again. A background check never
  pops an alert; **Check for Updates…** also answers with an alert (same three
  choices, **Later** leaves the banner up). The alert shows the whole release
  notes with their Markdown rendered (headings, lists, bold, code, clickable
  links) in a box that scrolls when they are long (Thibault, 2026-12-31: "fix
  the markdown in the check updates popup"). While installing, the banner says
  it is downloading. Its look lives in `UpdateBanner.Tuning`.
- **Install:** download the `.sig` and the zip, check the signature, unzip
  with `ditto`, check the bundle id and version, swap the app in place, and
  relaunch once the old process has exited. All of this runs off the main
  thread; only the alerts are on it.
- If the app sits somewhere it can't write to, it says so and installs
  nothing.
- Settings to tune (repository, interval) live in `UpdateTuning`
  (`Sources/Zeph/Update/Updater.swift`).

## Testing without publishing

`ZEPH_UPDATE_URL` points the updater at another "latest release" URL.
A local Bun server that serves the same JSON and the two files is enough to
run the whole flow (check, alert, download, verify, swap, relaunch) on a
release build.

## The rename to Zeph

Releases up to 0.1.x were called **Terminal** (`Terminal-<version>.zip`,
bundle id `io.interaction-dynamics.terminal`). From the next release the app,
the zip and the release are **Zeph** (`io.interaction-dynamics.zeph`).

- An installed Terminal 0.1.x can't update itself to Zeph: its updater looks
  for `Terminal-<version>.zip` and the old bundle id. Download Zeph once by
  hand; it updates itself from then on.
- On its first launch Zeph carries over what Terminal left: the config folder
  (`~/.config/terminal` → `~/.config/zeph`), the history database
  (`Application Support/Terminal` → `Application Support/Zeph`) and the
  preferences, each only if Zeph has none yet (`RenameMigration`).
