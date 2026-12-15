---
name: write-specification
description: Write a feature's GitHub Spec Kit spec.md from its requirements.md, following the Interaction Dynamics spec convention — a Source on every story and FR (an R-number, or "proposed" for what the team adds), the four feature tests, the product vision, best practices, edge cases, accessibility, security and privacy the client did not ask for, Qn questions with a suggested default and a Kind — and check it with the quality checklist.
when_to_use: The `advance-feature` skill runs it while a feature version is at the `specification` stage. Also when the user asks to "write the spec", "specify" or "turn the requirements into a spec" for a feature.
user-invocable: true
---

# Write the specification

The `specification` stage says what the feature does, completely enough to design and plan
it: what the client asked for, plus what a good product needs that they did not think to
ask.
Follow the `feature-stages` rule ([feature-stages.md](../../rules/feature-stages.md)).

This skill follows the Interaction Dynamics spec convention, the one `/business:write-spec`
(business plugin, `write-spec/references/convention.md`) applies to a whole client request
before the sale: its §4 (what a feature and a domain are), §5 (spec rules) and §8 (quality
checklist).
A spec written by `write-spec` is a valid starting point: this skill completes it rather
than rewriting it.
The rules it needs are summarized below, so the repository does not need the plugin.

## Inputs

- `specs/NNN-<slug>/requirements.md` (`gather-requirements` skill). Without it, run that
  stage first, or its "extract from an existing spec" part when the spec already exists.
- The existing `spec.md` if there is one, and the feature on the dashboard (`get_feature`):
  its answered questions, decisions and versions.
- The repository's own context: `AGENTS.md`, the product's other specs in `specs/` (the
  closest features and the ones this one depends on), `roadmap.json` (including its
  top-level `experiments` switch), the feature breakdown when there is one
  (`.docs/proposals/NNN-<request>/features.md`), and the product vision wherever the
  repository keeps it (`README.md`, `.docs/`).
- Where the repository documents its features with features-cli, the feature map (the
  `explore-features` skill) and the features close to this one.

## 1. Check it is one feature

A feature is the smallest capability that passes the four tests of the convention:

1. **Shippable alone**: it can go to production while the features after it do not exist.
2. **Switchable**: it can sit behind its own flag, and the product still works, with no
   broken link or dead end, when the flag is off.
3. **Measurable**: one metric says whether it works (and, when experiments are on, a share
   of users can get it or a variant while the others do not).
4. **Valuable**: a user or the client would notice and care if it disappeared.

- It usually has 1 to 3 user stories, all of the same priority; a story of a lower
  priority is its own feature.
- It is cut by user value, never by layer (no "back end" or "API" feature).
- A few features cannot be switched off without breaking the product or the law (sign-up,
  sign-in, legal pages, cookie consent, account deletion, admin access): they are **Core**,
  always on, still small, still flagged.
- It depends only on lower-numbered features; it degrades gracefully when a feature it does
  not strictly need is off.
- It belongs to exactly one **domain** (a business area with the same users, data and
  vocabulary), named in the client's words.
- Before writing, check no existing feature already covers it (the repository's specs and
  `roadmap.json`, and the feature map where there is one).

If the requirements fail a test, say so and propose the split or the merge before writing:
it changes `roadmap.json` and the other specs.

## 2. Write `spec.md`

Write `specs/NNN-<slug>/spec.md` from
[references/spec-template.md](references/spec-template.md): Spec Kit sections and order,
every header line filled, the HTML comments removed, optional sections that do not apply
removed (never "N/A").

- **Header**: `**Domain**:` and `**Milestone**:` as in `roadmap.json`; `**Stage**:` the
  version's stage on the dashboard (it changes only with a stage move); `**Input**:`
  `requirements.md` (keep the client document a `write-spec` spec names, and its
  `**Client**:` and `**Feature Breakdown**:` lines).
- **What, not how**: written for the client and the team, never naming technology,
  frameworks, APIs, tables or components. How it looks goes into `ux.md`, how it is built
  into `plan.md`.
- **User stories**: prioritized (P1 alone is usable), each independently testable, with
  Given/When/Then scenarios that include unhappy paths, and a `**Source**:` line.
- **Functional requirements**: `FR-###: System MUST …` / `Users MUST be able to …`, one
  testable capability each.
- **Source on everything**: every story and FR names where it comes from:
  `R<n>`, with the locator of its quote when useful (`*(Source: R2 — §2.3)*`,
  `*(Source: R4 — call 2026-11-04)*`); or `proposed` for anything the team adds, with why
  (`*(Source: proposed — WCAG 2.2 AA)*`).
  Every R-section is covered by at least one FR, or listed in `Out of Scope` with the
  reason.
- **Success criteria**: `SC-###`, measurable (number, unit, timeframe), technology-agnostic,
  user- or business-focused. A client goal without a number gets a proposed target and a
  question.
- **Self-contained**: restate briefly each cross-feature rule the spec relies on.
- **Language**: the client document's language; headings, IDs, `MUST`, `Given/When/Then`
  and `[NEEDS CLARIFICATION]` stay in English so tools can read the file.

## 3. Add what the client left out

Scan each item every time and add the FRs, SCs, scenarios and edge cases it calls for,
marked `Source: proposed` (cross-cutting ones live in the Core feature that owns them):

- **Product vision**: does it fit the product's other features, its wording, its roles and
  permissions? Reuse the rules the closest specs already state, restated here.
- **Best practices** of this kind of feature (undo, confirmation of destructive actions,
  pagination, notifications, audit trail).
- **Edge cases**: empty data, very large data, concurrent edits, partial failure, offline,
  deleted or renamed references, limits and quotas.
- **Quality needs**, made testable: security; privacy and data retention (GDPR for European
  clients); accessibility (WCAG 2.2 AA); supported devices and browsers; languages;
  performance under the expected load; availability; analytics.
- **Feature flag**: the flag key (the feature slug), Core or not, what users see when it is
  off, and one primary metric, also an SC.
- **Experiment**: only when `roadmap.json` has `"experiments": true` at its top level, add
  the A/B hypothesis and one guardrail metric. When it is `false`, missing, or there is no
  `roadmap.json`, leave both lines out and invent no test; mention in the report a feature
  that would clearly benefit from one.

**No invented scope**: a `proposed` item is a suggestion, never a silent addition; if it
affects price or scope, it is also a `specification` question.

## 4. Ask the questions

Make an informed guess for each low-impact gap and record it in `## Assumptions`.
Ask only what changes scope, price, security or privacy, or legal exposure and has no
reasonable default (in that order of priority); unlike plain Spec Kit, there is no limit of
three, because the client answers later.

Put every question in `## Open Questions` with its `Kind`:

- `specification`: what the feature does, which only the client can decide. A developer
  validates it before the client sees it, so write it for the client: plain words, one
  decision per question, answerable in one message.
- `ux`: how it looks or flows, for developers (raise it now if you see it; it blocks only
  the `ux` stage).
- `architecture`: how it is built, for developers (blocks only the `architecture` stage).

Ask each question once (`feature-stages` rule, "Ask each question once"): before adding a
row, look for the same decision in every spec of `specs/` and in `list_questions` for the
whole project.
If it was answered, fold the answer in instead of asking.
If another spec already asks it, list it under `## Questions Asked in Other Features` with the
spec it is asked in, and mark the spot `[NEEDS CLARIFICATION: Q<n> (asked in NNN-<slug>) …]`.

Mark the spot of each new question with `[NEEDS CLARIFICATION: Q<n> <short question>]`, fill
`Suggested default`, and register it with `add_question` on this feature only (skip the IDs
`list_questions` already returns).
Fold answered questions in as the `feature-stages` rule says (`## Clarifications`, then the
FRs they change), and take their rows out of the table.

## 5. Check with the quality checklist

Write `specs/NNN-<slug>/checklists/requirements.md` (convention §8, keep the file when
`write-spec` already wrote it) and check the spec against it, fixing what fails, up to three
passes:

```markdown
# Specification Quality Checklist: <feature name>

**Purpose**: Validate specification completeness and quality before proceeding to planning
**Created**: <YYYY-MM-DD>
**Feature**: [spec.md](../spec.md)

## Content Quality

- [ ] No implementation details (languages, frameworks, APIs)
- [ ] Focused on user value and business needs
- [ ] Written for non-technical stakeholders
- [ ] All mandatory sections completed

## Requirement Completeness

- [ ] No [NEEDS CLARIFICATION] markers remain
- [ ] Requirements are testable and unambiguous
- [ ] Success criteria are measurable
- [ ] Success criteria are technology-agnostic (no implementation details)
- [ ] All acceptance scenarios are defined
- [ ] Edge cases are identified
- [ ] Scope is clearly bounded
- [ ] Dependencies and assumptions identified

## Feature Readiness

- [ ] All functional requirements have clear acceptance criteria
- [ ] User scenarios cover primary flows
- [ ] Feature meets measurable outcomes defined in Success Criteria
- [ ] No implementation details leak into specification

## Client Traceability

- [ ] Every story and FR has a Source (an R-number, or `proposed`)
- [ ] Every R-section of requirements.md is covered by an FR or listed in Out of Scope
- [ ] Every `proposed` item that affects price or scope has a question (Q-id)
- [ ] Every question has a Kind and a suggested default
- [ ] No question asks again what another spec asks or already had answered
- [ ] Depends on lists only lower-numbered features, and the rules relied on are restated
- [ ] Feature passes the four feature tests (shippable alone, switchable, measurable, valuable) and has 1–3 stories
- [ ] Feature Flag & Experiment is filled (flag key, Core or not, behaviour when off, primary metric), with the hypothesis and guardrail metric only if `"experiments": true` in roadmap.json
- [ ] Domain and Milestone match roadmap.json, and Stage matches the dashboard

## Notes

- "No [NEEDS CLARIFICATION] markers remain" stays unchecked until the questions are answered.
```

## 6. Finish

- Run the repository's catalog check if it has one (for example
  `bun run check-catalog-files`), then its formatter.
- Commit `docs(<slug>): write the specification`; `advance-feature` sends the spec with
  `update_version` `spec` and moves the stage once no `specification` question is
  `to-validate` or `open`.

## Red flags

- A story or FR with no `Source`, or a `proposed` item passed off as a client requirement.
- A requirement of `requirements.md` that no FR covers and `Out of Scope` does not mention.
- A `specification` question about code or screens (it would reach the client), or a
  low-impact gap asked instead of assumed.
- A question that another spec already asks, or that was already answered, asked again.
- Technology, component, table or library names in the spec.
- An A/B hypothesis in a project whose `roadmap.json` does not set `"experiments": true`.
- A silent scope increase the client never approved.
