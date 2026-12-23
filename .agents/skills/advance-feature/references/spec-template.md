# Feature Specification: [FEATURE NAME]

**Feature Branch**: `[NNN-feature-slug]`

**Created**: [YYYY-MM-DD]

**Status**: [Draft | Implemented]

**Input**: [Where the need comes from: `requirements.md`, the client document, a request, an issue, or "Reverse-engineered from the shipped code"]

**Client**: [CLIENT NAME — keep it when /business:write-spec wrote it; leave the line out for an internal product]

**Feature Breakdown**: [features.md](../../.docs/proposals/[NNN-request-name]/features.md) [keep it when /business:write-spec wrote it; otherwise leave the line out]

**Domain**: [Domain name, as in roadmap.json]

**Milestone**: [Milestone name, as in roadmap.json, or "None"]

**Stage**: [requirements | specification | ux | architecture | development | validation | experimentation | release]

**Depends on**: [specs this feature needs first, e.g. `001-teams-and-projects`, or "None"]

<!--
  One spec per feature, in specs/NNN-feature-slug/spec.md, where feature-slug is the feature's
  `slug` in roadmap.json. Structure = GitHub Spec Kit spec template: keep section order and
  headings so /speckit.clarify, /speckit.plan and /speckit.tasks work.
  **Stage** is the version's stage on the dashboard: change it in the same commit as the stage
  move (feature-stages rule).
  Describe behaviour, not implementation: no table, component or library names outside the
  Source lines. The spec must stand on its own: restate any cross-feature rule it relies on.
  Follows the Interaction Dynamics spec convention (/business:write-spec): a Source on every
  story and FR, Q-ids with a suggested default, the client document's language with headings,
  IDs, MUST, Given/When/Then and [NEEDS CLARIFICATION] in English. Remove optional sections
  that do not apply (never "N/A").
  Remove these comments when the spec is written.
-->

## User Scenarios & Testing _(mandatory)_

<!--
  User stories are PRIORITIZED user journeys, each INDEPENDENTLY TESTABLE: shipping only P1
  still gives a usable feature.
  Source: the requirement it serves (R-number in requirements.md, with its locator when useful),
  "proposed" for a story the team adds, or the code that implements it once built.
-->

### User Story 1 - [Brief Title] (Priority: P1)

[This user journey in plain language]

**Why this priority**: [The value and why it has this priority]

**Independent Test**: [How to test this alone, e.g. "Can be fully tested by [action] and delivers [value]"]

**Source**: [R1 — §2.3 | proposed | `path/to/code`]

**Acceptance Scenarios**:

1. **Given** [initial state], **When** [action], **Then** [expected outcome]
2. **Given** [initial state], **When** [action], **Then** [expected outcome]

---

[More user stories as needed, each with a priority]

### Edge Cases

- What happens when [boundary condition]?
- How does the system handle [error scenario]?

## Requirements _(mandatory)_

### Functional Requirements

<!--
  Every FR traces to a client requirement (R-number, with its locator when useful), or is
  "proposed" by the team, with why (best practice, accessibility, security, an edge case the
  client did not mention). A proposed item that affects price or scope is also a question.
-->

- **FR-001**: System MUST [specific capability] _(Source: R1 — §2.3)_
- **FR-002**: Users MUST be able to [key interaction] _(Source: R2 — call 2026-11-04)_
- **FR-003**: System MUST [accessibility, security or edge-case rule] _(Source: proposed — [why, e.g. WCAG 2.2 AA])_
- **FR-004**: System MUST retain customer data for [NEEDS CLARIFICATION: Q[n] retention period not specified] _(Source: R3)_

### Key Entities _(include if feature involves data)_

- **[Entity]**: [What it represents, key attributes, relationships — no implementation]

## Success Criteria _(mandatory)_

### Measurable Outcomes

- **SC-001**: [User-facing, measurable, technology-agnostic outcome]
- **SC-002**: [...]

## Assumptions

- [Reasonable default where nothing decides, or a dependency on another feature]

## Feature Flag & Experiment _(mandatory)_

<!--
  The A/B hypothesis and Guardrail metric lines exist only when the project has experiments on
  (`"experiments": true` at the top level of roadmap.json). When it is false, missing, or there
  is no roadmap.json, delete both lines and invent no test.
-->

- **Flag**: `[feature-slug]` — [Core: always on, the flag serves A/B tests of variants when experiments are on | Can be switched off | None yet: shipped without a flag]
- **When off**: [What users see instead; no broken links or dead ends]
- **Primary metric**: [The one number that says whether the feature works — also an SC above]
- **A/B hypothesis**: [Experiments on only. If we show [variant] to [share of users], then [metric] will [change], because [reason].]
- **Guardrail metric**: [Experiments on only. A number that must not get worse]

## Out of Scope _(include if anything is excluded or deferred)_

- [Excluded or deferred, and why]

## Clarifications _(include once a question is answered)_

### Session [YYYY-MM-DD]

- Q[n]: [Question] → A: [Answer] ([who answered])

## Open Questions _(include if any question is not answered yet)_

<!--
  Kind: specification (the client answers, once a developer validated it), architecture or
  ux (developers answer). A missing Kind means specification. IDs are unique across the
  project's specs. Ask each question once: a question another spec already asks stays in that
  spec and goes under "Questions Asked in Other Features" below, never here (the dashboard
  reads this table as this feature's questions). Move a row to Clarifications (specification),
  ux.md (ux) or plan.md (architecture) once it is answered.
  A spec from /business:write-spec calls this section "Questions for the Client" and has no Kind
  column: rename the heading and add the column (its rows are specification questions).
-->

| ID   | Kind          | Question             | Blocks                 | Suggested default             |
| ---- | ------------- | -------------------- | ---------------------- | ----------------------------- |
| Q[n] | specification | [One clear question] | [User Story 1, FR-004] | [What we assume if no answer] |

## Questions Asked in Other Features _(include if this feature waits on a question another spec asks)_

<!--
  Questions this feature needs answered but another spec already asks (its home, see the
  feature-stages rule). They block this feature's stage of their kind like its own questions;
  read their state on the home feature. Never copy them into Open Questions above. Once one is
  answered, add a Clarifications entry naming the home spec and take its row out.
-->

| ID   | Asked in     | Question                          | Blocks here |
| ---- | ------------ | --------------------------------- | ----------- |
| Q[m] | [NNN-<slug>] | [The question, as it reads there] | [FR-002]    |
