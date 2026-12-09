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
  `Q<n>` in `specs/`) and never reused, even once answered. A question that blocks several
  features keeps one ID and has a row in each spec it blocks, as `/business:write-spec`
  numbers them across a client request.
- The spot it blocks in the spec carries `[NEEDS CLARIFICATION: Q<n> <short question>]`.
- `Kind` is `specification`, `architecture` or `ux`. A missing value means `specification`.
- `Suggested default` is always filled: work goes on with it until the answer comes.

Register each new question on the dashboard with `add_question`, on every feature it blocks
(skip the IDs that `list_questions` already returns), so it gets a state:

| State         | Meaning                                                                     | Waits on   |
| ------------- | --------------------------------------------------------------------------- | ---------- |
| `to-validate` | A `specification` question no developer has validated yet                   | Developers |
| `open`        | A validated `specification` question, or an `architecture` or `ux` question | See below  |
| `answered`    | Answered; fold the answer into the files                                    | Nobody     |

Who answers what:

- **`specification`**: a developer validates it first (`validate_question`), which shows it
  to the client; the **client** answers it.
- **`architecture`** and **`ux`**: **developers** answer them; the client never sees them.

Agents never validate or answer a question on their own.
Call `validate_question` or `answer_question` only when a developer validates or answers it
in the conversation, quoting their words.

## When a stage is done

A question blocks the stage of its kind: `specification` questions block the
`specification` stage, `ux` questions the `ux` stage, `architecture` questions the
`architecture` stage.
The `requirements` stage raises `specification` questions but is never blocked by them.

A stage is done when its file is written and none of its questions is `to-validate` or
`open`.
Raise later-stage questions as early as you see them: they only block their own stage.

When an answer arrives, fold it in and take the row out of `## Open Questions`:

- `specification`: a `## Clarifications` entry in `spec.md`
  (`- Q3: <question> → A: <answer> (<who>)` under `### Session YYYY-MM-DD`),
  and the requirements, scenarios and FRs it changes.
- `ux`: `ux.md`, in the screen or flow it decides.
- `architecture`: `plan.md`, and a decision record when it picks a technical option.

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
- A `**Stage**:` line that differs from the version's stage on the dashboard.
- Code written for a feature whose version is not in `development`.

## Why

The client sees each feature's stage and the questions meant for them on the dashboard.
Moving the stage only when its file is really written, and asking each question of the
person who can answer it, keeps that view true: developers decide how it is built, the
client decides what it does, and nobody writes code for a feature nobody has agreed on.
