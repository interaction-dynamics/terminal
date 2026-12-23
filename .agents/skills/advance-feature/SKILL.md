---
name: advance-feature
description: Move a feature tracked on the dashboard, stage by stage, from the client's need to just before development — requirements, specification, ux, architecture — following each stage's instructions, stopping on any question that still waits for a developer or the client, folding in new answers on every re-run, and keeping one pull request per feature.
when_to_use: The user asks to advance, prepare, specify or "move forward" a feature, to take a client request "up to development", to pick up a feature again once questions were answered, or to take a spec written by `/business:write-spec` into the stages. Also when the user asks for one stage only: "gather the requirements", "extract the requirements from the spec", "write the spec", "design the UX", "design the screens", "plan the architecture", or to write requirements.md, spec.md, ux.md or plan.md for a feature. Also when the user pastes a dashboard prompt for a feature version that is before `development`.
user-invocable: true
argument-hint: <team> <project> <domain> <feature> [version]
---

# Advance a feature

Takes one feature version from wherever it is, up to the end of `architecture`, one stage
at a time, and stops where a person has to decide.
Run it again after people answer: it picks up the answers and carries on.
It never starts development.

Read the `feature-stages` rule ([feature-stages.md](../../rules/feature-stages.md)) first: it defines the
stages, the files they produce, the question kinds and who answers them.

## Inputs

The **team**, **project**, **domain** and **feature** slugs, and the **version** (the
latest when left out), from the prompt or the user. If one is missing, find it with
`list_teams` and `list_features`, or ask.

## Tools

Prefer the Dashboard MCP server: `get_feature`, `list_questions`, `add_question`,
`update_version`, `list_documents`, `list_feedbacks`, `add_decision`.
If it is not connected, fall back to the `dashboard` CLI: `dashboard status` to read the
feature's stage, questions and pending edits, `dashboard pull --pr` to pull dashboard
edits.
If neither is available, say so once, carry on with the files, and give the user at the end
the stage moves and questions to make on the dashboard by hand.

## 1. Pull dashboard edits

Run the `pull-dashboard-edits` skill for this feature (`dashboard-edits` rule).
If it opens a pull request, ask the user to merge it first, and cut or rebase the feature
branch on it.

## 2. Read the feature

1. `get_feature`: the version's stage, `spec`, `requirements`, `questions`, decisions and
   `pendingDashboardEdits`.
2. `list_questions` for the feature, to see every question's kind and state, and for the
   whole project when the spec has `## Questions Asked in Other Features`, to see the state
   of the questions it refers to on their home feature.
3. Find the spec folder, `specs/NNN-<slug>/`, and its files (`requirements.md`, `spec.md`,
   `ux.md`, `plan.md`, `checklists/requirements.md`), and the feature breakdown that lists
   the feature when there is one (`.docs/proposals/NNN-<request>/features.md`).
4. Check that the spec's `**Stage**:` line matches the version's stage. If it does not, and
   `pull-dashboard-edits` did not explain it, ask the user which one is right.

If the version is already at `development` or later, stop: say where it is, and that a
developer continues it with `build-feature`.

### A spec from `/business:write-spec`

`/business:write-spec` (business plugin) turns a whole client request into one spec per
feature before the sale, with the same convention as this kit, but writes no
`requirements.md`, no `**Stage**:` or `**Milestone**:` line and no `Kind` column.
Adopt such a spec instead of rewriting it, in one commit
(`docs(<slug>): adopt the spec in the feature stages`):

1. **Stage**: a spec with no `requirements.md` is at `specification`. Add
   `**Stage**: specification` (or the dashboard's stage when it is further on), and
   `**Milestone**:` from `roadmap.json`. If the dashboard shows `requirements`, move the
   version to `specification` with `update_version` and say why in one line.
2. **Questions**: rename `## Questions for the Client` to `## Open Questions` and add the
   `Kind` column (its rows are `specification` questions; keep their Q-ids, which are unique
   across the request). Ask each question once (`feature-stages` rule): a question that
   another spec already has in its `## Open Questions`, or that `list_questions` for the
   project already returns on another feature, moves to
   `## Questions Asked in Other Features` with that spec as `Asked in`. Register the rest with
   `add_question` on this feature only.
3. **Requirements**: offer the user to extract `requirements.md` from the spec's sources
   (the "Extract requirements from an existing spec" part of [requirements stage](stages/requirements.md)): the
   client document in `**Input**:`, the `Source` of every story and FR, the _Source
   Traceability_ of the feature breakdown (`.docs/proposals/NNN-<request>/features.md`).
   If they accept, run it; the stage stays `specification`. If not, go on: the spec's
   sources stay the trace.
4. Keep the rest (`**Client**:`, `**Feature Breakdown**:`, `checklists/requirements.md`):
   [specification stage](stages/specification.md) completes the spec from there.

## 3. Set up the branch

Work on one branch per feature, `feature/NNN-<slug>`, and one pull request:

- If the branch or its pull request exists (`gh pr list --head feature/NNN-<slug>`), check
  it out and rebase it on `origin/master`.
- Otherwise cut it from `origin/master`.

Follow the repository's own branch and worktree conventions (`AGENTS.md`) when it has them.

## 4. Fold in new answers

For every question `answered` or `closed` on the dashboard and still in the spec's
`## Open Questions` or `## Questions Asked in Other Features` table, fold the answer (or, once
closed, its suggested default) in as the `feature-stages` rule says (`spec.md` Clarifications
and FRs, `ux.md`, or `plan.md` and its decision record) and take the row out of the table.
A referred question's answer is on its home feature; its Clarifications entry names the home
spec.
An answer that changes an earlier stage's file (a client answer that changes a screen, a
plan that no longer holds) updates that file too; if it invalidates a finished stage, say so
and move the version back with a reason.
Commit `docs(<slug>): fold in the answers to Q<n>, Q<m>`.

## 5. Run the stages

From the version's current stage, loop.
When the user asked for one stage only, run that stage alone, whatever stage the version is at:
follow its file and check its gate, then go to step 6 without moving the version. A version that is
already past the stage stays where it is.

| Stage           | Follow                                         | Blocked by questions of kind |
| --------------- | ---------------------------------------------- | ---------------------------- |
| `requirements`  | [requirements stage](stages/requirements.md)   | none                         |
| `specification` | [specification stage](stages/specification.md) | `specification`              |
| `ux`            | [ux stage](stages/ux.md)                       | `ux`                         |
| `architecture`  | [architecture stage](stages/architecture.md)   | `architecture`               |

1. Follow the stage's file. It writes the stage's file, raises its questions with
   `add_question` and commits.
2. Check the gate: `list_questions` for the stage's kind, on this feature and, for the
   questions of `## Questions Asked in Other Features`, on their home feature. If any is
   `to-validate` or `open`, **stop** here and go to step 6.
3. Otherwise the stage is done:
   - **At the end of `architecture`, stop**: the version stays at `architecture`, ready for
     development. Never move it into `development`, never write the feature's code.
   - Else set the spec's `**Stage**:` line to the next stage, commit
     `docs(<slug>): move to <next stage>`, and call `update_version` with that `stage` and
     the new `spec`. Tell the user in one line (`Version 2 → ux`), and loop.

Do as much of each stage as the questions allow before stopping: write the file with the
suggested defaults, so the people answering see the whole picture.

## 6. Push and open the pull request

1. Run the repository's checks for what changed (its catalog check, formatter and linter;
   `AGENTS.md` lists them) and its pre-push steps, including the `check-discrepancies` skill
   when the repository has it.
2. Push the branch. Open the pull request, or update its description if it exists:
   - Title: `docs(<slug>): prepare <feature name> for development`
     (`conventional-commits` rule).
   - Description: the stages done in this run, the files written, the open questions by
     who they wait on, and the repository's required sections (such as
     **Discrepancies**).
   - Follow the repository's pull request rules (watching, reviewers).

## 7. Report

End with what waits on whom, one line per question, each listed once with the features it
blocks when it blocks more than this one (a referred question names its home feature):

```markdown
Version 2 is at **ux** (spec done, UX drafted with the suggested defaults).

**Developers — validate before the client sees them**

- Q4 (specification): Can a member delete another member's comment?

**Developers — answer**

- Q6 (ux): Inline edit or a dialog, as on the members page?

**Client — answer** (validated)

- Q2 (specification): Should archived projects count toward the plan limit?
- Q1 (specification, asked in 003-billing): Is the plan billed per seat or per project?

Pull request: <url>. Run `advance-feature` again once these are answered.
```

When nothing waits, say the feature is ready for development and that a developer starts it
with `build-feature`.

## Red flags

- A stage moved while a question of its kind is `to-validate` or `open`, including one it
  refers to in another feature.
- A question registered on a feature that only refers to it, so the client sees it twice.
- A version moved into `development`, or feature code written, by this skill.
- A question validated or answered without a developer's word in the conversation.
- Several pull requests for one feature, or stage work mixed with dashboard edits.
- A `**Stage**:` line that does not match the stage sent with `update_version`.
- A run that ends without telling the user what waits on whom.
