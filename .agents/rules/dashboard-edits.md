# Dashboard Edits

Apply this rule before changing a feature in the code: its files in `specs/`, its entry in
`roadmap.json`, or its code (including through the `advance-feature` and `build-feature`
skills).

## Rule

Features live in the code: their specs, requirements, names, summaries, domains, stages
and code folders are written in the repository and sent to the dashboard
(`https://dashboard.interaction-dynamics.io`).
People can still edit them on the dashboard, so before changing a feature in the code:

1. Run the `pull-dashboard-edits` skill (`.agents/skills/pull-dashboard-edits/SKILL.md`):
   it reads the edits the dashboard has not seen in the code yet
   (`pendingDashboardEdits`).
2. If there are any, bring them into the repository in a **dedicated pull request**, cut
   from `origin/master`, never mixed into the feature's own pull request.
3. Ask the user to merge that pull request first, and rebase the feature branch on it when
   both touch the same spec or `roadmap.json` entry.

If neither the Dashboard MCP server nor the `dashboard` CLI is available, say so once and
carry on.

## Red flags

- A feature changed in the code without reading it on the dashboard first.
- Dashboard edits pulled inside the feature's pull request.
- A feature pull request merged before the pending dashboard pull request.

## Why

The dashboard merges what the code sends with what people edited there, three ways, and
keeps an edit the code has not seen yet.
That edit still lives only on the dashboard until someone pulls it: the next change to the
same field in the code turns it into a conflict.
Pulling it in its own pull request keeps it reviewable, and merging it first means the
feature work starts from what people last agreed on the dashboard.
