# Implementation Plan: [FEATURE NAME]

**Branch**: `[NNN-feature-slug]` | **Date**: [YYYY-MM-DD] | **Spec**: [spec.md](spec.md) | **UX**: [ux.md](ux.md)

<!--
  specs/NNN-feature-slug/plan.md, in the GitHub Spec Kit plan structure so /speckit.tasks
  works from it. Implementation is allowed here: name tables, modules, routes and libraries.
  Every section cites the FRs and screens it serves. Remove these comments when written.
-->

## Summary

[The feature in two sentences, and the technical approach in two more.]

## Technical Context

**Language/Version**: [as in the repository]
**Primary Dependencies**: [frameworks and libraries this change uses; new ones in bold]
**Storage**: [database, files, cache; "N/A"]
**Testing**: [unit, contract, end-to-end tools the repository uses]
**Target Platform**: [web, server, CLI, mobile]
**Performance Goals**: [from the spec's success criteria, or "N/A"]
**Constraints**: [limits, compliance, compatibility]
**Scale/Scope**: [data volumes, users, screens]

## Project Rules Check

<!-- The repository's rules (AGENTS.md, .agents/rules/, architecture overview) that apply, and
     how this plan follows each. A rule the plan breaks goes to Complexity Tracking. -->

- [Rule] — [how the plan follows it]

## Data Model

<!-- New and changed entities, fields, relations, constraints, indexes. "No change" if none. -->

## API and Server Actions

<!-- Routes, actions, MCP tools or CLI commands added or changed: inputs, outputs, errors,
     who may call them. -->

## Adapters and Integrations

<!-- External services touched, through which port; new vendors (and their decision record). -->

## Migrations

<!-- Schema migrations and data backfills, their order, and how they stay safe while the
     previous release still serves traffic. "None" if none. -->

## Project Structure

<!-- The files to create or change, grouped by layer, following the repository's layout. -->

```text
[path/to/feature-folder/]
├── [file]   # [what it holds]
```

## Tests

<!-- What each FR and screen state is tested by: unit, contract, end-to-end, accessibility. -->

| Covers | Test                   | Kind |
| ------ | ---------------------- | ---- |
| FR-001 | [what the test checks] | unit |

## Decisions

<!-- One line per technical choice, linking its decision record. -->

- [Choice] — [decision record link]

## Complexity Tracking _(only if a project rule is broken)_

| Rule broken | Why needed | Simpler alternative rejected because |
| ----------- | ---------- | ------------------------------------ |
