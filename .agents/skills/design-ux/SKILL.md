---
name: design-ux
description: Write a feature's ux.md — flows, screens, their states (empty, loading, error, success) and exact wording — from its spec, following the repository's DESIGN.md and its closest existing screens, and raise ux questions for developers.
when_to_use: The `advance-feature` skill runs it while a feature version is at the `ux` stage. Also when the user asks to "design the UX", "design the screens" or "write ux.md" for a feature.
user-invocable: true
---

# Design the UX

The `ux` stage says how the feature looks and behaves on screen, so development builds the
same thing the team agreed on and the product keeps feeling like one product.
Follow the `feature-stages` rule ([feature-stages.md](../../rules/feature-stages.md)).

## Inputs

- `specs/NNN-<slug>/spec.md` with no `specification` question left `to-validate` or `open`.
- The repository's `DESIGN.md` and UI rules (`AGENTS.md`, `.agents/rules/`): its design
  patterns, components and tokens.
- The **closest existing screens**: find two or three screens of the product that show the
  same kind of object or action (a list, a settings card, a destructive action, a form) and
  read their code (the `explore-features` skill finds them by feature, where the repository
  has the features CLI skills). New screens copy their layout, feedback and wording unless
  the spec says otherwise.

If the feature has no UI (an API, a job, a CLI command with no new output), write `ux.md`
with one line saying so and why, and finish.

## 1. Write `ux.md`

Write `specs/NNN-<slug>/ux.md` with these sections:

```markdown
# UX: <feature name>

**Spec**: [spec.md](spec.md)

**Closest screens**: <the existing screens followed, with their code paths>

## Flows

<One numbered flow per user story: entry point, steps, exit. Cite the story (User Story 1).>

## Screens

### <Screen or component name>

- **Where**: <route or place in the page, and how users get there>
- **Layout**: <regions and components, reusing the design system's components by name>
- **States**: empty, loading, error, success, no permission, very long content
- **Wording**: <exact labels, button text, messages, confirmations; in the product's languages>
- **Accessibility**: <focus order, keyboard shortcuts, accessible names, announcements>

## Differences from existing screens

<Anything that does not follow the closest screens, and why; or "None".>
```

- Every state the spec's edge cases describe appears on a screen.
- Wording is final text, not placeholders; follow the product's voice and existing labels.
- Reference design-system components and tokens; invent none when one exists.
- Link mockups when you make them (Figma, a design file in the repository), but the text
  must stand on its own.

## 2. Ask the questions

A choice between two reasonable designs, or a departure from the closest screens, is a
`ux` question for developers: add it to the spec's `## Open Questions` with `Kind` `ux`, a
suggested default (usually: follow the closest screen), and register it with
`add_question` on this feature.
Ask each question once (`feature-stages` rule): if another spec already asks the same
choice, or it was already answered for another feature, refer to it under
`## Questions Asked in Other Features` or fold its answer in, instead of adding a row.
A question only the client can answer (what the feature does) is a `specification`
question: raise it, and say the `specification` stage has to be revisited.

Fold answered `ux` questions into the screen or flow they decide, and take their rows out of
the spec's table.

## 3. Finish

- Commit `docs(<slug>): design the ux`; `advance-feature` moves the stage once no `ux`
  question is `to-validate` or `open`.

## Red flags

- A screen with no empty, loading or error state.
- Placeholder wording (`Lorem`, `TODO`, `Button`).
- A new component or pattern where the design system already has one.
- A difference from the closest screens with no reason and no `ux` question.
- A `ux` question another feature already asks or had answered, asked again.
