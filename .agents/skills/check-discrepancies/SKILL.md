---
name: check-discrepancies
description: Compare the changes about to be pushed with the rest of the codebase and flag what is done differently — code patterns, feature behaviour and UX — from the closest existing code. Fixes unintended code-pattern drift and asks the user to confirm every feature or UX difference before pushing.
when_to_use: Before every `git push` and before opening a pull request (rule `.agents/rules/discrepancy-check.md`), or when the user asks whether a change is consistent with the rest of the code. Also invocable as `/check-discrepancies`.
user-invocable: true
---

# Check Discrepancies

Agents write each change from scratch, so a new feature often works, passes
the checks, and still does things its own way: another error-handling style,
a delete without the confirmation every other delete has, a success toast
where the rest of the app redirects.
This skill finds those differences before they are pushed.

A discrepancy is a difference between the change and **the closest existing
code that does the same kind of thing**. It is not a bug, and it is not wrong
by itself: sometimes the new way is better, or the difference is wanted.
The goal is that every difference is a decision, not an accident.

Rule: `.agents/rules/discrepancy-check.md`.

## Steps

### 1. Collect the change

```bash
git fetch origin master
git diff --stat origin/master...HEAD
git diff origin/master...HEAD
bunx features diff apps/web/src --since origin/master
```

On a branch that was already pushed and checked, focus the code lens on the
new commits (`git diff @{push}...HEAD`), but keep the whole branch in mind for
the feature and UX lenses.
Note the features touched and the specs in `specs/` that cover them.

If the diff changes no behaviour (docs, formatting, dependency bumps, CI),
run only the code lens on what changed (a new script, a new workflow, a new
config file) and skip steps 4 and 5.

### 2. Find the closest existing code

For each new or changed piece, find **at least two** existing examples that do
the same kind of thing, outside the diff:

| The change adds…                           | Compare it with…                                                           |
| ------------------------------------------ | -------------------------------------------------------------------------- |
| A Server Action, use case or query         | Other `actions.ts`, `_use-cases/`, `use-cases/` files                      |
| A page or route                            | Sibling pages in the same route group, and pages of similar features       |
| A form, list, table, dialog or empty state | The same kind of UI in other features                                      |
| An adapter or vendor integration           | Other vendors of the same capability, and other capabilities' entry points |
| An entity, schema or migration             | Existing entities in `domain/entities` and tables in the Drizzle schema    |
| A test                                     | Tests of the same kind (unit, contract, e2e) next to similar code          |
| A script, hook, workflow or config         | Existing scripts in `.config/`, `.github/`, `.agents/hooks/`               |
| A feature                                  | Features with a similar purpose, object or flow (step 4)                   |

```bash
bunx features scan apps/web/src --json --skip-changes > "${TMPDIR:-/tmp}/features.json"
rg -n "<distinctive word of the change>" apps/web/src infrastructure domain
rg -ln "use server" apps/web/src
```

When the examples disagree with each other, the most recent or most common
one is the convention; mention the split instead of picking a side silently.
If there is no comparable code, say so: there is no discrepancy to check.

### 3. Code lens: patterns

Compare how the change is written with the examples. Look for:

- **Structure**: file and folder names, where the code sits (feature folder,
  `_components/`, `use-cases/`), public entry points, exports.
- **Naming**: functions, components, files, events, translation keys, URLs.
- **Data flow**: Server Components vs client fetching, Server Actions vs API
  routes, `cache()`, revalidation, where validation happens (Zod schemas from
  `@ship-it/entities`).
- **Errors**: thrown vs returned results, error shapes, what is logged or sent
  to monitoring, what the user is told.
- **Dependencies**: adapters through `@ship-it/adapters/<capability>`, a new
  library where an existing one does the job, a hand-written helper that
  duplicates one in `lib/`.
- **Auth and permissions**: how other features check the session and roles.
- **Config and flags**: env vars through the env schemas, feature flags
  through the experimentation adapter, analytics events named like others.
- **Tests**: same runner, helpers, fixtures and level of coverage as siblings.

Skip what the linters and checks already enforce (formatting, boundaries,
types): this lens is for what they cannot see.

### 4. Feature lens: behaviour

Find the features closest to the change: same object (a user, an order, a
post), same kind of flow (create, edit, delete, invite, pay, notify, import,
search), or same page type (list, detail, settings). Read their specs in
`specs/` and their code, then compare what the user can do:

- Does the change duplicate or overlap a capability that already exists?
- Do the same rules apply? Validation of the same field, limits, who may do
  it (roles, ownership), what happens to related data.
- Same lifecycle? Soft vs hard delete, drafts, undo, archiving, statuses.
- Same side effects? Emails and notifications sent, analytics events, audit
  trail, cache revalidation.
- Same edge cases? Empty input, duplicates, concurrent edits, missing
  permissions, failures of a vendor.

### 5. UX lens: experience

Compare the change's UI with the same kind of UI elsewhere, in the browser
when you can (`bun dev`, then the preview tools), otherwise in the code:

- **Flow**: steps, where the entry point sits (navigation, button placement),
  where the user lands after the action.
- **Feedback**: loading, empty, error and success states; toast vs inline
  message vs redirect; optimistic updates.
- **Safety**: confirmation before destructive actions, unsaved-changes
  warnings, undo.
- **Forms**: field order, labels, required markers, when validation runs,
  submit button wording and position.
- **Wording**: tone, terms for the same thing (`remove` vs `delete`,
  `workspace` vs `team`), capitalisation, translated strings.
- **Components**: the same design-system components and variants as similar
  screens (`use-design-system` skill), keyboard and screen-reader behaviour.
- **Responsiveness**: same behaviour on small screens as sibling pages.

### 6. Sort the findings

For each difference, decide:

| Finding                                                                          | Action                                                                                                                     |
| -------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| Code pattern that differs by accident, convention is clear                       | Fix the change to match. No question.                                                                                      |
| Code pattern where the new way looks better, or the convention is split          | Ask: align with the existing code, or keep the new pattern (then record it in an ADR and leave the old code as follow-up). |
| Feature behaviour that differs from a close feature                              | **Ask the user.** Never decide alone.                                                                                      |
| UX that differs from the same kind of UI elsewhere                               | **Ask the user.** Never decide alone.                                                                                      |
| Difference already explained by the prompt, the feature's spec or an ADR         | No question. List it as intended in the report.                                                                            |
| Inconsistency between two pieces of existing code that the change does not touch | No question. Mention it in the report as a possible follow-up.                                                             |

### 7. Ask for confirmation

Ask with `AskUserQuestion` (at most four questions per call; batch them).
Each question must stand on its own: what the change does, what the closest
existing feature does (with its path), and the options.

> The new "Remove member" action in `settings/members` deletes the member at
> once. "Delete project" (`projects/_components/delete-project-dialog.tsx`)
> and "Revoke API key" both ask for confirmation first. Align or keep?
>
> - **Align (Recommended)**: add the same confirmation dialog.
> - **Keep the difference**: removing a member is reversible by re-inviting.
> - **Change the others too**: keep this, and plan a follow-up for the others.

Then act on each answer:

- **Align** → change the code, then run this skill again on the new diff.
- **Keep the difference** → record why: a `Q: … → A: …` line in the
  feature spec's `## Clarifications` (and an edge case or `FR-###` if it is a
  rule), or an ADR for a code pattern. The next reviewer then sees it was
  deliberate.
- **Change the others too** → keep the change, and list the follow-up in the
  report and the pull request description.

Do not push while a feature or UX question is unanswered.
In a session where nobody can answer (CI, a scheduled run), push nothing new
that depends on the answer: put the questions in the pull request
description under **Discrepancies to confirm** and ask for a person's review.

### 8. Report

End with a short report, and copy its open and kept items into the pull
request description under **Discrepancies**:

```markdown
## Discrepancies

Compared with: `settings/members` ↔ `projects`, `api-keys`; `actions.ts` ↔ 4 sibling actions.

- Fixed: `inviteMember` threw raw errors; now returns `{ ok, error }` like the other actions.
- Kept (confirmed): member removal has no confirmation dialog: reversible by re-inviting (spec 007, Clarifications).
- Follow-up: `projects` and `api-keys` use different toast wording for success.
```

When there is nothing to report, say so in one line, with what you compared.

## Red flags

- A feature or UX difference resolved without asking the user.
- A finding with no named comparison ("this seems inconsistent").
- Comparing with a single example, or with code from the same diff.
- A "keep the difference" answer with no Clarifications entry or ADR.
- Rewriting existing code to match the new change without being asked.
- Reporting what the linters, `check-types` or `lint:boundaries` already catch.
