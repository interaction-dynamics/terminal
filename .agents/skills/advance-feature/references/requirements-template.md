# Requirements: [FEATURE NAME]

**Feature**: `[NNN-feature-slug]`

**Gathered**: [YYYY-MM-DD]

**Sources**: [The documents, calls, emails and feedback read, one per line or comma-separated]

<!--
  specs/NNN-feature-slug/requirements.md: what the CLIENT asked for, in their own words.
  - One `## R<n> — <title>` section per requirement. R-numbers are never reused, even when a
    requirement is dropped (mark it "Withdrawn" instead).
  - Under it, the client's need in one or two sentences, in plain words.
  - Then one or more quotes, each a `> "…"` line copied VERBATIM from the source, followed by
    a `— Source: …` line:
      — Source: [label](url)                                  for a link (email, Drive, Notion…)
      — Source: document "<name>", <locator such as p. 4 or §2>  for a project document on the dashboard
      — Source: call YYYY-MM-DD                                for a Spellar call transcript
  - Never invent, merge or paraphrase a quote. A need with no quote is not a requirement:
    it is a gap: an assumption when low-impact, a specification question in the spec when it
    changes scope, price, security, privacy or legal exposure.
  - No solution, design or technology here: that goes into spec.md, ux.md and plan.md.
  Remove these comments when the file is written.
-->

## R1 — [Short title of the need]

[The client's need, in one or two sentences.]

> "[Exact words from the source]"
> — Source: [Kick-off meeting, 2026-11-04](https://example.com/transcript)

> "[Another exact quote backing the same need]"
> — Source: document "[Brief v2]", p. 4

## R2 — [Short title of the need]

[The client's need, in one or two sentences.]

> "[Exact words from the source]"
> — Source: document "[Brief v2]", §3.1

> "[Exact words said on the call]"
> — Source: call 2026-11-04

## Gaps

<!-- What the sources leave open: low-impact gaps become Assumptions in spec.md; gaps that change
     scope, price, security, privacy or legal exposure become `specification` questions. -->

- [What the client did not say, and which requirement it touches] → Q[n] in `spec.md`
- [A low-impact gap] → assumption: [the default the team chooses]
