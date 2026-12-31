# 10. Releases and updates

Releases are built by GitHub Actions and published on GitHub. The app checks
for a newer release and, if you agree, installs it and relaunches.

Decided by Thibault (2026-11-27): ad-hoc signing for now, a check at launch
and every 24 hours, ask before installing, and our own small updater rather
than Sparkle.

## Making a release

Every merge into `master` that changes the app publishes a release, the same
way as the Work Productivity menu bar app (ADR 0055).

1. Once, from `apps/macos`: `bun scripts/release-keys.ts --set-secret` creates the Ed25519 key
   pair. The public key goes to `Resources/update-public-key.txt`
   (committed); the private key goes to the `UPDATE_SIGNING_KEY` GitHub secret,
   with a copy in `~/.config/terminal-release/` to keep somewhere safe.
2. Each push to `master` that changes `apps/macos` (Markdown aside) or the
   workflow, or a run started by hand from the Actions tab, runs
   `.github/workflows/macos-release.yml`: it builds libghostty (cached), runs
   the tests, builds the app with version `<major>.<minor>.<run number>`
   (`bun scripts/bundle.ts --version`), zips and signs it
   (`bun scripts/release-package.ts`), then creates the GitHub release
   `v<version>` on the merged commit, marked latest, with
   `Zeph-<version>.zip` and `Zeph-<version>.zip.sig`.
3. The notes are `apps/macos/release-notes.md` (install steps, version and the
   zip's SHA-256 filled in), then GitHub's list of merged pull requests.
4. `major.minor` is `DEV_VERSION` in `scripts/bundle.ts`; bump it to start a
   new series. The patch counts workflow runs, so it jumps.
5. Re-running a run reuses its tag and replaces the files.

Asked by Thibault (2026-12-16): "do not release when it updates only the
website". A merge that leaves the app itself unchanged publishes nothing:
website files, Markdown in `apps/macos` (specs, READMEs, release notes), and
`mise.toml`, which also pins the website's Node and Bun. After a change to the
Zig pin alone, start the workflow by hand.

Builds are for Apple silicon (libghostty is built for the runner's arch).

## Builds from master

Asked by Thibault (2026-12-05): a build that can be downloaded after each
build on master. Then (2026-12-05): "create an artifact that can be
installed every time on master the same way it is done for the
work-productivity repository".

- Every build from `master` is a release (above): download it from the
  repository's latest release, or from the website's download link. No GitHub
  account needed, nothing expires.
- Installed copies update themselves to it (updater on), so the installed app
  follows `master`.
- Same first-launch step as any download (see Signing below).

## Release candidates

Asked by Thibault (2026-12-31): "update the pipeline to be able to create
release candidate from branches", then: "it will create a build but it won't
notify zeph instance that there is a new version available. The version number
will contain rc. Not all branches will create a release candidate. It needs to
be tagged" (ADR 0058).

- **Tag a commit to make one**, on any branch, once it is pushed:
  `git tag v0.1.11-rc.1 && git push origin v0.1.11-rc.1`. A branch without
  such a tag publishes nothing, and starting the workflow by hand on a branch
  other than `master` fails.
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
  choices, **Later** leaves the banner up). While installing, the banner says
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
