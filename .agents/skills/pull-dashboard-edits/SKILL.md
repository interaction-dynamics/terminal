---
name: pull-dashboard-edits
description: Before changing a feature in the code, read it on the dashboard, find what was edited there since the code last sent it (name, summary, domain, code folder, milestone, spec, or a feature only the dashboard has), and bring those edits into the repository in a dedicated pull request, so the next push does not overwrite them.
when_to_use: Before changing a feature in the code — its spec in `specs/`, its entry in `roadmap.json`, or its code (the `build-feature` skill runs it in its setup). Also when the user asks to "pull the dashboard edits", "sync the specs from the dashboard" or "bring the roadmap back from the dashboard".
user-invocable: true
---

# Pull dashboard edits

The repository is the source of truth for features: their specs, names, summaries,
domains and code folders (`.agents/rules/dashboard-edits.md`).
People still edit features on the dashboard (`https://dashboard.interaction-dynamics.io`),
from its pages or its MCP server.
Where `.github/workflows/dashboard.yml` exists, every push to `master` sends the
repository's files again and overwrites those edits.
This skill brings them into the code first, in a pull request of their own.

## 1. Find the project and the features

1. Take the team and project slugs from the prompt (the `build-feature` prompt gives them).
   Otherwise call `list_teams`, then `list_integrations` on the likely projects, and take
   the one whose GitHub integration points to this repository
   (`git remote get-url origin`). The project slug may differ from the repository name.
   If none matches, ask the user.
2. Call `list_features` for the project, then `get_feature` for each feature you are about
   to change. Check every feature only when the user asks for a full sync.
3. If the Dashboard MCP server is not connected, say so once and go on without this
   skill: there is nothing to compare with.

## 2. Read what the code last sent

Compare the dashboard with `origin/master` (`git fetch origin` first), never with your
working branch: the branch holds your own changes, which the dashboard has not seen yet.

| Dashboard (`get_feature`)    | In the code                                                                                        |
| ---------------------------- | -------------------------------------------------------------------------------------------------- |
| `spec`                       | `specs/NNN-<slug>/spec.md`, the folder whose name ends with the feature slug                       |
| `name`                       | `roadmap.json`, or the spec's title when `roadmap.json` is generated from the specs                |
| `summary`                    | `roadmap.json`, or the source the generator reads it from (the feature breakdown's summary column) |
| `domain`                     | The domain of `roadmap.json` that lists the feature, or the spec's `**Domain**:` line              |
| `codePath`                   | The feature's `path` in `roadmap.json`, or its code folder                                         |
| latest version's `milestone` | The feature's `milestone` in `roadmap.json`, or the spec's `**Milestone**:` line                   |

`roadmap.json` is generated from the specs when `package.json` has a `roadmap` script
(`bun run roadmap`): edit what the generator reads, never the generated file.
A field the code does not set at all (no `milestone` on the feature, no `path`) belongs to
the dashboard: leave it there.

## 3. Tell dashboard edits from code changes

- **The repository sends its files** (`.github/workflows/dashboard.yml` exists): check
  that the workflow's last run on `master` succeeded on the current `origin/master`
  commit:

  ```bash
  gh run list --workflow dashboard.yml --branch master --limit 1 --json headSha,conclusion
  ```

  If it did, every difference is an edit made on the dashboard: pull it.
  If it failed or ran on an older commit, the dashboard may simply be behind: show the
  differences to the user and ask which side wins before pulling anything.

- **The repository sends nothing** (no `dashboard.yml`): the dashboard only changes through
  its pages, its MCP server and `update_version`. Show each difference and ask the user
  which side wins, feature by feature.

Ignore differences in trailing white space and line endings.
A feature the dashboard has and the code does not is a dashboard edit too: it needs a
spec (and a `roadmap.json` entry where the file is written by hand).
If nothing differs, say `No dashboard edits to pull.` in one line and go back to the task.

## 4. Open the dedicated pull request

Pull the edits on a branch of their own, cut from `origin/master`, so they can be merged
before the feature work and reviewed alone:

1. `git worktree add -b docs/pull-dashboard-edits-<YYYY-MM-DD> .claude/worktrees/pull-dashboard-edits-<YYYY-MM-DD> origin/master`
   and work there.
2. Write each edit into the file and field of the table above:
   - the dashboard's `spec` replaces the spec file as a whole;
   - a feature only the dashboard has gets `specs/NNN-<slug>/spec.md` with its spec (the
     next free number), and its `roadmap.json` entry where the file is written by hand
     (`project-catalog` skill when the repository has it).
3. Regenerate and check what the repository has: `bun run roadmap`,
   `bun run check-roadmap`, `bun run check-catalog-files`, then `bun install` and
   `bun run format:fix`.
4. Commit with `docs(specs): pull feature edits made on the dashboard`, listing each feature
   and field in the body.
5. Push and open the pull request with the same title. In its description, list every
   pulled edit (feature, field, dashboard value in short), and under **Discrepancies**:
   `Documentation only: specs and roadmap pulled from the dashboard.`
   Follow the repository's pull request rules (`.agents/rules/pr-watching.md` when it
   exists).
6. Remove the worktree, go back to the feature work, and tell the user in one line to merge
   the dashboard pull request first.
   If your feature branch changes the same spec or `roadmap.json` entry, rebase it on the
   dashboard branch so it keeps the pulled edits.

## Red flags

- A spec, `roadmap.json` entry or feature folder changed without reading the feature on the
  dashboard first.
- Dashboard edits mixed into the feature's own pull request.
- Comparing the dashboard with the working branch instead of `origin/master`.
- Overwriting the dashboard with the code when the Dashboard workflow's last run failed,
  without asking which side wins.
- Editing a generated `roadmap.json` by hand.
