---
name: build-feature
description: Build a feature version tracked on the dashboard once a developer starts development — implement it from its plan.md and ux.md, then move it to validation once the code, checks and pull request are ready — moving the version with the Dashboard MCP server as the work actually reaches each stage.
when_to_use: A developer asks to build, implement or develop a feature version tracked on the dashboard, or pastes the prompt from the "Copy prompt" button of a feature page (it starts with `Build version N … of the feature "…"` and gives the team, project, domain and feature slugs and the version number).
user-invocable: true
argument-hint: <team> <project> <domain> <feature> <version>
---

# Build a feature version

Development starts where `advance-feature` stops: the feature's requirements, spec, UX and
plan are written and agreed on.
This skill writes the code, then hands the version to the client for validation.
Follow the `feature-stages` rule ([feature-stages.md](../../rules/feature-stages.md)).

## Inputs

From the prompt or the developer's message: the **team**, **project**, **domain** and
**feature** slugs, and the **version** number. If one is missing, ask for it.

## Setup

1. Run the `pull-dashboard-edits` skill (`dashboard-edits` rule): edits made on the
   dashboard go into a pull request of their own, merged first.
2. Read the feature with `get_feature` (or `dashboard status` when the MCP server is not
   connected): its stage, spec, questions and decisions.
3. Read `specs/NNN-<slug>/`: `spec.md`, `ux.md`, `plan.md`, and the decision records
   `plan.md` links to.
4. Check it is ready:
   - The version is at `architecture` (done) or already at `development`.
   - No question is `to-validate` or `open` (`list_questions`), including those the spec
     lists under `## Questions Asked in Other Features` (read on their home feature).

   If not, say what is missing and offer `advance-feature` instead.
   Build anyway only when the developer says so explicitly, and list what is skipped in the
   pull request.

5. If neither the Dashboard MCP server nor the `dashboard` CLI is available, say so once
   and carry on. At the end, list the stage moves the developer must make by hand.

## Stages

Move the version with `update_version` (`stage`, `version`, and `spec` with its updated
`**Stage**:` line) when the work actually reaches the stage, and tell the developer in one
line each time (`Version 2 → development`).

1. **`development`**: when you start writing code.
   - Work on the feature's branch (`feature/NNN-<slug>` if `advance-feature` opened it, so
     the pull request carries the specs and the code), following the repository's
     `AGENTS.md`, its architecture overview and rules, and `DESIGN.md` for UI.
   - Build what `plan.md` lists, screen by screen as `ux.md` describes them, with the tests
     the plan maps to each FR and state.
   - Create the feature's folder where `plan.md` puts it. Where the repository has the
     features CLI skills, use `create-feature` (folder, `README.md` with owner and
     description) and `document-feature` (decision records, the README's "How it works"
     once the code exists).
   - If the code lives in a new folder, set it with `update_feature` `codePath` (and in
     `roadmap.json` where the repository writes the code path there).
   - When the plan does not hold, stop and say so: update `plan.md` and its decision record,
     or raise an `architecture` question, before coding around it. A new technical choice
     gets its decision record and `add_decision`.
   - Set the spec's `**Status**:` to `Implemented` once the feature is built, and keep its
     FRs true to what the code does.
2. **`validation`**: once the code is done, the repository's tests, lint, types and format
   pass, the features check passes where the repository uses features-cli
   (`validate-features`), its pre-push checks (including the `check-discrepancies` skill when it has one) are
   done, and the pull request is open, so the client can review it.
   Moving here notifies the client: only do it when the work is really ready.

## Rules

- One stage at a time, only forward. Never skip a stage silently: if one does not apply,
  say why when you pass it.
- Move back only when the work truly goes back (for example, the spec was wrong), and say
  why.
- Never move to `experimentation` or `release`: they follow the deployment and the
  client's sign-off, and the team makes those moves.
- If the version is already past a stage, never move it back just because the prompt says
  to start there: carry on from where it is.

## Red flags

- Code written while a question of the feature is `to-validate` or `open`, without the
  developer's explicit go-ahead.
- Code that departs from `plan.md` or `ux.md` with no update to them.
- A version moved to `validation` before the pull request is open or while checks fail.
- Several stages jumped in one call, or a stage skipped without a word.
- A version moved to `experimentation` or `release` by an agent.
