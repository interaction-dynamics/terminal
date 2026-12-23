---
name: pull-dashboard-edits
description: Before changing a feature in the code, read the edits made on the dashboard that the code has not seen yet (pendingDashboardEdits — name, summary, domain, code folder, milestone, stage, spec, or a feature only the dashboard has) and bring them into the repository in a dedicated pull request, so they are reviewed and kept.
when_to_use: Before changing a feature in the code — its files in `specs/`, its entry in `roadmap.json`, or its code (the `advance-feature` and `build-feature` skills run it first). Also when the user asks to "pull the dashboard edits", "sync the specs from the dashboard" or "bring the roadmap back from the dashboard".
user-invocable: true
---

# Pull dashboard edits

The repository is the source of truth for features: their specs, requirements, names,
summaries, domains, stages and code folders (`dashboard-edits` rule).
People still edit features on the dashboard (`https://dashboard.interaction-dynamics.io`),
from its pages or its MCP server.
The dashboard merges what the code sends with those edits three ways and keeps each edit
the code has not seen yet, listing it in `pendingDashboardEdits`.
This skill brings those edits into the code, in a pull request of their own.

## 1. Find the project and the features

1. Take the team and project slugs from the prompt (the `advance-feature` and
   `build-feature` prompts give them).
   Otherwise call `list_teams`, then `list_integrations` on the likely projects, and take the
   one whose GitHub integration points to this repository (`git remote get-url origin`).
   The project slug may differ from the repository name. If none matches, ask the user.
2. Call `get_feature` for each feature you are about to change, or `list_features` for the
   project when the user asks for a full sync.

## 2. Read the pending edits

`get_feature` and `list_features` return `pendingDashboardEdits`: the fields whose dashboard
value differs from what the code last sent.
Read the dashboard's current value of each field from the same `get_feature` answer.

| Dashboard field              | In the code                                                                           |
| ---------------------------- | ------------------------------------------------------------------------------------- |
| `spec`                       | `specs/NNN-<slug>/spec.md`, the folder whose name ends with the feature slug          |
| `requirements`               | `specs/NNN-<slug>/requirements.md`                                                    |
| `name`                       | `roadmap.json`, or the spec's title when `roadmap.json` is generated from the specs   |
| `summary`                    | `roadmap.json`, or the source the generator reads it from                             |
| `domain`                     | The domain of `roadmap.json` that lists the feature, or the spec's `**Domain**:` line |
| `codePath`                   | The feature's `path` in `roadmap.json`, or its code folder                            |
| latest version's `milestone` | The feature's `milestone` in `roadmap.json`, or the spec's `**Milestone**:` line      |
| latest version's `stage`     | The spec's `**Stage**:` line                                                          |
| project's `experiments`      | The top-level `"experiments"` of `roadmap.json` (`get_project`)                       |

A feature the dashboard has and the code does not is a pending edit too: it needs a spec
folder (and a `roadmap.json` entry where the file is written by hand).
If no feature has pending edits, say `No dashboard edits to pull.` in one line and go back
to the task.

**Without the MCP server**, run `dashboard pull --pr` from the repository root: the CLI
reads the same pending edits, writes them into the files and opens the pull request of
step 3. Check its diff, then go to step 3.5.

**If the dashboard returns no `pendingDashboardEdits` field** (an older server), compare the
dashboard with `origin/master` (`git fetch origin` first), never with your working branch,
and ask the user which side wins for each difference before pulling anything.
Ignore differences in trailing white space and line endings.

## 3. Open the dedicated pull request

Pull the edits on a branch of their own, cut from `origin/master`, so they can be merged
before the feature work and reviewed alone:

1. Create the branch `docs/pull-dashboard-edits-<YYYY-MM-DD>` from `origin/master`, in a
   separate worktree when you are in the middle of other work.
2. Write each edit into the file and field of the table above:
   - the dashboard's `spec` (or `requirements`) replaces the file as a whole;
   - a feature only the dashboard has gets `specs/NNN-<slug>/spec.md` with its spec (the
     next free number), and its `roadmap.json` entry where the file is written by hand
     (`project-catalog` skill when the repository has it). It is often a client's feature
     request the team moved out of the `requests` domain: write its `requirements` too.
     A request still in `requests` is never listed: the code gets no `requests` domain.
   - `roadmap.json` generated from the specs (a `roadmap` script in `package.json`): edit
     what the generator reads, never the generated file, then regenerate it.
3. Run the repository's catalog checks and formatter (for example
   `bun run check-catalog-files` and `bun run format:fix`).
4. Commit with `docs(specs): pull feature edits made on the dashboard`, listing each feature
   and field in the body.
5. Push and open the pull request with the same title. In its description, list every
   pulled edit (feature, field, dashboard value in short), and under **Discrepancies**:
   `Documentation only: specs and roadmap pulled from the dashboard.`
   Follow the repository's pull request rules.
6. Go back to the feature work, and tell the user in one line to merge the dashboard pull
   request first.
   If your feature branch changes the same spec or `roadmap.json` entry, rebase it on the
   dashboard branch so it keeps the pulled edits.

## Red flags

- A spec, `roadmap.json` entry or feature folder changed without reading
  `pendingDashboardEdits` first.
- Dashboard edits mixed into the feature's own pull request.
- Comparing the dashboard with the working branch instead of `origin/master`.
- A `dashboard pull --pr` pull request pushed without reading its diff.
- Editing a generated `roadmap.json` by hand.
