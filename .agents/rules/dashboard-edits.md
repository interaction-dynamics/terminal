# Dashboard Edits

Apply this rule before changing a feature in the code: its spec in `specs/`, its entry
in `roadmap.json`, or its code (including through the `build-feature` skill).

## Rule

Features live in the code: their specs, names, summaries, domains and code folders are
written in the repository and sent to the dashboard
(`https://dashboard.interaction-dynamics.io`).
People can still edit them on the dashboard, so before changing a feature in the code:

1. Run the `pull-dashboard-edits` skill
   (`.agents/skills/pull-dashboard-edits/SKILL.md`): read the feature on the dashboard
   and compare it with what `origin/master` last sent.
2. If it was edited on the dashboard, bring those edits into the repository in a
   **dedicated pull request**, cut from `origin/master`, never mixed into the feature's own
   pull request.
3. Ask the user to merge that pull request first, and rebase the feature branch on it when
   both touch the same spec or `roadmap.json` entry.

If the Dashboard MCP server is not connected, say so once and carry on.

## Red flags

- A feature changed in the code without reading it on the dashboard first.
- Dashboard edits pulled inside the feature's pull request.
- A feature pull request merged before the pending dashboard pull request.

## Why

The Dashboard workflow sends the repository's files on every push to `master`, and the
file wins: an edit made on the dashboard and never pulled is lost at the next merge.
Pulling it in its own pull request keeps it reviewable, and merging it first means the
feature work starts from what people last agreed on the dashboard.
