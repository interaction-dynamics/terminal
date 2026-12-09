# Open Pull Requests

Apply this rule whenever you finish work on a branch (code, specs, docs, a feature stage, a
fix after a review) and at the end of every turn that pushed commits.

## Rule

**Open the pull request yourself, as soon as the work is pushed. Never wait for the user to
ask for it.**

1. Commit, run the repository's pre-push steps (`AGENTS.md` lists them), and push the
   branch.
2. If the branch has no open pull request, open one: a Conventional Commit title
   (`conventional-commit-pr` skill) and a description that follows the repository's
   template and pull request rules. Open it as a draft while the work or its checks are not
   finished, or when your environment asks for drafts.
3. If the branch already has an open pull request, push to it and update its description.
4. Give the user the link, then follow the repository's rules for watching and merging the
   pull request. Opening a pull request never means merging it.

Never end a turn with "Do you want me to open a pull request?": opening it is part of the
work, not a decision for the user.

### The exception: an open question

Wait only when a question is still open whose answer changes what the pull request holds:
the scope, a choice between options, a feature or UX difference the `check-discrepancies`
skill raised, a risky change the user has not agreed to.
Ask it first (`AskUserQuestion`), then open the pull request once it is answered.

Questions that do not change what you push do not hold the pull request back: questions
tracked on the dashboard with a suggested default (`feature-stages` rule), follow-ups, nice
to haves. Open the pull request and list them in its description.

When nobody can answer (CI, a scheduled run), open the pull request anyway, list the
questions under **Questions to confirm** in its description, and ask for a person's review.

## Red flags

- A pushed branch with no pull request at the end of a turn.
- A summary that ends by offering to open the pull request.
- A pull request opened while a question that changes its content is unanswered.
- A pull request merged without the repository's merge rules because it was opened.

## Why

The pull request is where the work becomes visible: checks and preview deployments run, the
team reviews it, the client reviews it at `validation`, and the dashboard links it to the
feature.
A branch without one is work nobody sees, and waiting for the user to say "open the PR"
costs a round trip that decides nothing.
The only reason to wait is a question whose answer would change the pull request.
