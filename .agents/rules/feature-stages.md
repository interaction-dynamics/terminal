# Feature Stages

Apply this rule whenever you move a feature through its stages, write one of its stage
files (`requirements.md`, `spec.md`, `ux.md`, `plan.md`), raise or answer one of its
questions, or change the `**Stage**:` line of a spec.

## Rule

Every feature version sits at one stage on the dashboard
(`https://dashboard.interaction-dynamics.io`), in this order:

`requirements` → `specification` → `ux` → `architecture` → `development` → `validation` →
`experimentation` → `release`

Agents prepare a feature up to the end of `architecture` with the `advance-feature` skill,
then **stop**. Development starts only when a developer asks for it, with the
`build-feature` skill.

## What each stage produces

All files live in the feature's spec folder, `specs/NNN-<slug>/`.

| Stage             | Produces                                                                                            | Skill                 | Moved by                     |
| ----------------- | --------------------------------------------------------------------------------------------------- | --------------------- | ---------------------------- |
| `requirements`    | `requirements.md`: what the client asked for, in their words, with sources                          | `gather-requirements` | Agent                        |
| `specification`   | `spec.md`: the Spec Kit spec, from the requirements plus what the client left out                   | `write-specification` | Agent                        |
| `ux`              | `ux.md`: flows, screens, states and wording                                                         | `design-ux`           | Agent                        |
| `architecture`    | `plan.md`: data model, API, adapters, migrations, tests; a decision record per new technical choice | `plan-architecture`   | Agent                        |
| `development`     | The code and its tests                                                                              | `build-feature`       | Agent, on a developer's word |
| `validation`      | An open pull request with passing checks, for the client to review                                  | `build-feature`       | Agent                        |
| `experimentation` | The feature behind its flag, measured                                                               | —                     | The team                     |
| `release`         | The feature on for everyone                                                                         | —                     | The team                     |

A stage with nothing to do (no UI for `ux`, a change with no new technical choice) still
gets its file, saying in one line why it is empty, so the next reader knows it was checked.

## The `**Stage**:` line

`spec.md` carries the version's stage in its header, next to `**Domain**:` and
`**Milestone**:`:

```markdown
**Stage**: architecture
```

Change the line in the same commit as the stage move (`update_version` `stage`), and send
the spec with it (`update_version` `spec`).
The dashboard merges the line three ways like the rest of the spec: a stage moved on the
dashboard and not yet in the code shows up in `pendingDashboardEdits`
(`pull-dashboard-edits` skill).

## Questions

Every question about a feature is a row of the spec's `## Open Questions` table:

```markdown
| ID  | Kind          | Question            | Blocks               | Suggested default           |
| --- | ------------- | ------------------- | -------------------- | --------------------------- |
| Q1  | specification | One clear question? | User Story 2, FR-004 | What we assume if no answer |
```

- `ID` is `Q<n>`, unique across the project's specs (the next number after the highest
  `Q<n>` in `specs/`) and never reused, even once answered.
- The spot it blocks in the spec carries `[NEEDS CLARIFICATION: Q<n> <short question>]`.
- `Kind` is `specification`, `architecture` or `ux`. A missing value means `specification`.
- `Suggested default` is always filled: work goes on with it until the answer comes.

### Ask each question once

A question is asked once in a project, however many features need its answer.
The dashboard reads each spec's `## Open Questions` table as that feature's own questions, so
the same row in two specs asks the client (or the developers) twice.

1. **Look before you ask.** Before raising a question, look for the same decision already
   asked: the `## Open Questions`, `## Questions Asked in Other Features` and
   `## Clarifications` sections of every spec in `specs/`, and `list_questions` for the whole
   project (no `feature`). Match on the decision, not on the wording.
   - Already answered: do not ask it again. Fold the answer in, with a `## Clarifications`
     entry that says where it was answered (`- Q3: … → A: … (client, asked in 004-members)`).
   - Still waiting: do not ask it again. Refer to it (step 3), and widen its `Blocks` cell or
     its wording in its home spec if this feature needs a little more from the answer.
2. **One home.** A question several features need has one row, in one spec: its home, the
   spec where it was first asked (for new questions, the lowest-numbered spec it blocks).
   Only the home feature registers it on the dashboard.
3. **Refer from the others.** Every other spec it blocks lists it under
   `## Questions Asked in Other Features`, never under `## Open Questions`, and marks the spot
   with `[NEEDS CLARIFICATION: Q<n> (asked in NNN-<slug>) <short question>]`:

   ```markdown
   | ID  | Asked in    | Question            | Blocks here |
   | --- | ----------- | ------------------- | ----------- |
   | Q3  | 004-members | One clear question? | FR-002      |
   ```

4. **Same gate.** A referred question blocks this feature's stage of its kind like its own
   questions: read its state on its home feature (`list_questions` for the whole project).
5. **Fold it everywhere.** Once it is answered (or closed), fold the answer (or the kept
   default) into its home spec and, when
   each of the other features next moves, into theirs (a `## Clarifications` entry naming the
   home spec), and take its row out of their `## Questions Asked in Other Features`.

When you list questions for someone to answer (a report, a message to the client, a pull
request description), list each one once, with every feature it blocks.

Register each new question of a spec's `## Open Questions` on the dashboard with
`add_question`, on that feature only (skip the IDs that `list_questions` already returns),
so it gets a state:

| State         | Meaning                                                                     | Waits on   |
| ------------- | --------------------------------------------------------------------------- | ---------- |
| `to-validate` | A `specification` question no developer has validated yet                   | Developers |
| `open`        | A validated `specification` question, or an `architecture` or `ux` question | See below  |
| `answered`    | Answered; fold the answer into the files                                    | Nobody     |
| `closed`      | Closed by a developer without an answer; its suggested default stands       | Nobody     |

Who answers what:

- **`specification`**: a developer validates it first (`validate_question`), which shows it
  to the client; the **client** answers it.
- **`architecture`** and **`ux`**: **developers** answer them; the client never sees them.

On the dashboard, a developer may also take a validation back (the question is `to-validate`
again) or close a question that no longer needs an answer, and reopen it later.

Agents never validate or answer a question on their own, nor take an answer back.
Call `validate_question` or `answer_question` only when a developer validates or answers it
in the conversation, quoting their words.
Call `unanswer_question` only when a developer says in the conversation that an answer was
given by mistake, quoting their words: it deletes the answer, and the question waits again
(`open` once validated, `to-validate` otherwise). If the answer was already folded into the
files, take it out and put the row back in `## Open Questions`.

## When a stage is done

A question blocks the stage of its kind: `specification` questions block the
`specification` stage, `ux` questions the `ux` stage, `architecture` questions the
`architecture` stage.
The `requirements` stage raises `specification` questions but is never blocked by them.

A stage is done when its file is written and none of its questions, nor of the questions it
refers to in other features, is `to-validate` or `open`.
Raise later-stage questions as early as you see them: they only block their own stage.

When an answer arrives, fold it in and take the row out of `## Open Questions`:

- `specification`: a `## Clarifications` entry in `spec.md`
  (`- Q3: <question> → A: <answer> (<who>)` under `### Session YYYY-MM-DD`),
  and the requirements, scenarios and FRs it changes.
- `ux`: `ux.md`, in the screen or flow it decides.
- `architecture`: `plan.md`, and a decision record when it picks a technical option.

When a question is `closed`, take its row out of `## Open Questions` (and out of the
`## Questions Asked in Other Features` of the specs that refer to it) too: its suggested default
stands, folded in the same place as an answer (`- Q3: <question> → Closed, kept: <default>`), and
its `[NEEDS CLARIFICATION]` marker goes.

## Rules

- One stage at a time, only forward; move back only when the work truly goes back (the
  requirements were wrong, the design does not hold), and say why.
- Never skip a stage silently: an empty stage still gets its file and its move.
- Never move a version into `development` from `advance-feature`: stop at the end of
  `architecture` and say the feature is ready for a developer.
- Never move a version to `experimentation` or `release`: the team does, after deployment
  and the client's sign-off.
- If a version is already past a stage, never move it back because a skill starts there.

## Red flags

- A question with no `Kind` that is really about code or screens (it then reaches the
  client).
- A question validated or answered by an agent without a developer's word.
- A stage moved while one of its questions is `to-validate` or `open`.
- The same question in the `## Open Questions` of two specs, or a new question that asks
  again what another feature already asked or had answered.
- A `**Stage**:` line that differs from the version's stage on the dashboard.
- Code written for a feature whose version is not in `development`.

## Why

The client sees each feature's stage and the questions meant for them on the dashboard.
Moving the stage only when its file is really written, and asking each question once, of the
person who can answer it, keeps that view true: developers decide how it is built, the
client decides what it does, and nobody writes code for a feature nobody has agreed on.
