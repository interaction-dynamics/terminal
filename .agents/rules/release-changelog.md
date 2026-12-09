# Release Changelog

Apply this rule when preparing or cutting a release, when asked for release notes, and
when writing a commit message or pull request title (they become the release notes).

## How a release reaches the dashboard

A release is a `v*` git tag (`v1.4.0`).
Where the repository has a release workflow (for example
`.github/workflows/release-changelog.yml`), pushing the tag builds the release notes and
sends them to the dashboard's `POST /api/v1/releases` with the `DASHBOARD_TOKEN` repository
secret, where they show first on the project's Changelog page.
Sending the same tag again replaces its notes (re-run the workflow).

The notes come from `.changelog/<tag>.md` when that file exists, else from the
Conventional Commits since the previous tag of the same series:

- `feat` under **New**, `perf` under **Improvements**, `fix` under **Fixes**, and any `!` /
  `BREAKING CHANGE` first under **Breaking changes**;
- the changes of one scope gathered under that scope, in plain words
  (`project-payments` → **Project payments**);
- `refactor`, `style` and `revert` left out: they change nothing a user sees;
- `docs`, `chore`, `ci`, `test`, `build` and `deps` merged into a single
  **Behind the scenes** line (`Documentation, tests and CI updates (12 changes).`);
- the release named after the scopes of its features (`Feature page, Project payments and 2 more`).

If the repository has no release workflow, the same rules apply to the notes you write by
hand; tell the user they are not sent anywhere.

## Preparing a release

When asked to prepare or cut a release:

1. Find the previous tag (`git describe --tags --abbrev=0 --match 'v[0-9]*'`) and read the
   commits since it (`git log --no-merges <previous>..HEAD`).
2. Pick the next version with Semantic Versioning: a breaking change bumps the major, a
   `feat` the minor, anything else the patch.
3. Write `.changelog/v<version>.md` when the generated notes would read poorly (many small
   commits on one change, unclear subjects, a highlight worth explaining):
   - First line `# <a short, friendly name>`, such as `# Release notes in the changelog`.
   - Then `## New`, `## Improvements`, `## Fixes` (and `## Breaking changes` first, with
     what to do), each a short bullet list.
   - Aggregate: one bullet per change a user notices, not per commit. Fold follow-up fixes
     of a feature shipped in the same release into that feature's bullet.
   - Leave out refactors, style changes and reverted work.
   - Fold docs, chores, CI, tests, build and dependency updates into one
     `## Behind the scenes` bullet, or drop it when nothing there matters.
   - Write for the client, not the developer: what they can now do or what works better,
     in plain words; no commit hashes, file paths or internal jargon.
4. Commit the file, then give the user the tag commands to run once it is merged:
   `git tag v<version> && git push origin v<version>`. Never push a tag yourself.

## Commit messages

Since the subjects are the notes, keep them readable on their own: a scope that names the
feature (its slug in `roadmap.json`, or its code folder) and a description of what changes
for the user, not how the code changed.

## Red flags

- A release tag whose workflow run was skipped because `DASHBOARD_TOKEN` is missing.
- A `.changelog/<tag>.md` that lists refactors, commit hashes or one bullet per commit.
- A tag pushed by an agent rather than by the user.

## Why

The dashboard's Changelog page shows one entry per release, so clients read what changed in
words they understand, while every commit stays one switch away.
