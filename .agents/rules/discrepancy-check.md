# Discrepancy Check

Apply this rule before every `git push` and before opening a pull request in
this repository.

## Rule

**Before every push, run the `check-discrepancies` skill on the commits you are
about to push.**
It compares the change with the closest existing code and flags what is done
differently:

- **Code patterns**: structure, naming, data flow, error handling,
  dependencies, auth checks, tests.
- **Feature behaviour**: a new feature close to an existing one (same object,
  same kind of flow) that follows other rules, other side effects or another
  lifecycle.
- **UX**: the same kind of screen or action that gives other feedback, other
  wording, other safety steps or another flow.

What to do with a finding:

- A code pattern that differs by accident: fix it to match the convention.
- A feature or UX difference: **ask the user to confirm** (`AskUserQuestion`)
  before pushing, naming the change, the closest existing feature and the
  options (align, keep the difference, change the others too). Never decide
  alone.
- A difference the user keeps: record why, in the feature spec's
  `## Clarifications` (`feature-specs.md`) or in a decision record for a code
  pattern (`decision-records.md`).

Put the result under **Discrepancies** in the pull request description: what
was fixed, what was kept and why, and the follow-ups.

A push that changes no behaviour (docs, formatting, dependency bumps, CI) only
needs the code-pattern check on what it adds.
When nobody can answer (CI, a scheduled run), list the open questions under
**Discrepancies to confirm** in the pull request description and ask for a
person's review instead of deciding.

This check comes on top of the pre-push hook (`.agents/hooks/prepush-check.ts`)
and `/code-review`: they catch errors and broken rules, this one catches code
that works but does not do things the way the rest of the product does.

## Red flags

- A push of new behaviour with no discrepancy check.
- A feature or UX difference with a close existing feature that the user was
  never asked about.
- A kept difference with no Clarifications entry or decision record.
- A pull request description with no **Discrepancies** section for a change
  that adds or changes behaviour.

## Why

Most changes here are written by agents, each from a fresh context. Every one
can pass the checks and still invent its own way to delete, confirm, validate
or report an error, so the product slowly stops feeling like one product and
the code like one codebase. Comparing each change with its closest neighbours
before it leaves the machine turns those differences into decisions the user
makes, not accidents a reviewer may miss. See ship-it ADR 0055.
