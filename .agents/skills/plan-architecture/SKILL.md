---
name: plan-architecture
description: Write a feature's Spec Kit plan.md — data model, API, adapters, migrations, project structure and tests — from its spec and ux.md, record a decision record for each new technical choice in the repository's decisions folder and on the dashboard, and raise architecture questions for developers.
when_to_use: The `advance-feature` skill runs it while a feature version is at the `architecture` stage. Also when the user asks to "plan the architecture", "write the plan" or "write plan.md" for a feature.
user-invocable: true
---

# Plan the architecture

The `architecture` stage says how the feature is built, precisely enough that development
only has to follow the plan.
It is the last stage an agent completes on its own: after it, the feature waits for a
developer.
Follow the `feature-stages` rule ([feature-stages.md](../../rules/feature-stages.md)).

## Inputs

- `specs/NNN-<slug>/spec.md` and `ux.md`, with no `specification` or `ux` question left
  `to-validate` or `open`.
- The repository's architecture: `AGENTS.md`, its architecture overview and rules
  (`.docs/architecture/`, `.agents/rules/`), and its existing decision records
  (`.docs/decisions/` or wherever the repository keeps them).
- The code of the closest existing features: plan the new one the way they are built.

## Building on the features CLI skills

Where the repository has the features CLI skills installed (`.agents/skills/` or the
agent's skills list), lean on them instead of redoing their work; they are referenced here,
not copied:

- **`explore-features`**: the feature map (`features scan … --json`): where each feature
  lives, its owner, specs, accepted decisions and imports between features.
- **`plan-feature-breakdown`**: its rules for where code goes: one folder per business
  capability, shared code outside the features once two features use it, application glue
  where it is, nesting only along product boundaries.
- **`document-feature`**: its formats for the feature's `README.md` and decision records,
  when the repository keeps decisions inside feature folders (`__docs__/decisions/`).
- **`create-feature`**: the folder and README the plan names; `build-feature` runs it when
  development starts.

Without them, do the same by reading the code.

## 1. Investigate

Map the features first (`explore-features` when it is installed): find the feature this one
extends, or the folder it will get, and the features it will import.
Read their accepted decisions and respect them, or raise an `architecture` question when the
plan goes against one.
Then read the code the feature touches: the modules it extends, the entities and tables it
reads, the ports and adapters it needs, the tests next to them.
Note every place the plan must follow an existing pattern, and every place it cannot.

## 2. Write `plan.md`

Write `specs/NNN-<slug>/plan.md` from
[references/plan-template.md](references/plan-template.md), in the Spec Kit plan structure:

- **Data model**: entities first, persistence second, following the repository's rules for
  both. Name each migration and how it stays safe while the previous release still runs.
- **API**: every route, action, tool or command added or changed, with who may call it and
  its errors.
- **Adapters**: every external service through its port; a new vendor needs its port, its
  adapter and its contract tests as the repository's rules require, and an entry in the
  repository's integrations list if it keeps one.
- **Project structure**: the files to create or change, where the repository's layout puts
  them: the feature's own folder (a new top-level feature, or a sub-feature of the one it
  only makes sense inside), shared code outside it, and no reach into another feature's
  internals (`plan-feature-breakdown` rules).
- **Tests**: every FR and every screen state of `ux.md` maps to at least one test.
- Each section cites the FRs and screens it serves.

## 3. Record the decisions

For each new technical choice (a library, a vendor, a pattern, a protocol, a data shape
with alternatives):

1. Write a decision record where the repository keeps them, with its template and the next
   free number (check the folder; the repository may have a numbering check): its decisions
   folder (`.docs/decisions/` or similar), or the feature's `__docs__/decisions/` when the
   repository documents its features with features-cli and the choice concerns this feature
   only (`document-feature` format).
   Fill the context, the options considered, the decision and its consequences.
2. Record it on the dashboard with `add_decision` (`status` `proposed` until a developer
   accepts it, `url` the record's file on the repository's default branch once merged).
3. List it under `## Decisions` in `plan.md`.

A choice already settled by an existing record or rule needs no new record: cite it.

## 4. Ask the questions

A choice developers should make (two sound designs, a trade-off on cost or risk, a rule to
bend) is an `architecture` question: add it to the spec's `## Open Questions` with `Kind`
`architecture`, a suggested default, and register it with `add_question` on this feature.
Ask each question once (`feature-stages` rule): if another spec already asks the same
choice, or it was already answered for another feature, refer to it under
`## Questions Asked in Other Features` or fold its answer in, instead of adding a row.
Write the decision record for the suggested default with status `proposed`, and update it
when the answer comes.

Fold answered `architecture` questions into `plan.md` and their decision records, and take
their rows out of the spec's table.

## 5. Finish

- Commit `docs(<slug>): plan the architecture`.
- `advance-feature` stops here once no `architecture` question is `to-validate` or `open`:
  the version stays at `architecture`, ready for a developer to start `build-feature`.
  Never move it into `development` and never write the feature's code in this skill.

## Red flags

- A plan written without reading the code it changes.
- A new dependency or vendor with no decision record.
- An FR or a screen state with no test in the plan.
- A migration that breaks the code still live during the deploy.
- Feature code written during the `architecture` stage.
- An `architecture` question another feature already asks or had answered, asked again.
