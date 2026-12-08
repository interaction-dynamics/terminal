---
name: build-feature
description: Build a feature version tracked on the Interaction Dynamics dashboard, moving it through the dashboard stages (specification, architecture, ux, development, validation) with the Dashboard MCP server as the work reaches each one.
when_to_use: The user pastes the prompt from the dashboard's "Copy prompt" button on a feature page (it starts with `Build version N … of the feature "…"` and gives the team, project, domain and feature slugs and the version number), or asks to build or implement a feature version tracked on the dashboard.
user-invocable: true
argument-hint: <team> <project> <domain> <feature> <version>
---

# Build a feature version

The dashboard does not move a version when its prompt is copied.
You move it, one stage at a time, as the work actually gets there, so the team and the client see where it stands.

This skill only covers the dashboard stage flow.
For how the code is laid out, follow the repository's own rules and skills:
`create-feature` for a new feature, `document-feature` for its README, specs and decisions, and `validate-features` before committing.
In this repository the macOS app (`apps/macos`) keeps its specs in `apps/macos/specs` and follows `apps/macos/CLAUDE.md`; the website (`apps/web`) follows `AGENTS.md` and `.agents/rules/`.

## Setup

1. Take the team, project, domain and feature slugs and the version number from the prompt.
2. Read the feature with the Dashboard MCP server's `get_feature`: its spec, the client's answers and open questions, its versions and their current stage, and its `codePath`.
3. If the Dashboard MCP server is not connected, say so once and carry on.
   Keep a list of the stage moves you would have made, and give it to the user at the end so they can make them by hand.
4. Before changing the spec, `roadmap.json` or the code, run the `pull-dashboard-edits` skill: edits made on the dashboard since `master` last sent the feature go into a pull request of their own, merged first (`.agents/rules/dashboard-edits.md`).

## Move the version through the stages

Call `update_version` with `stage` (and `version`) when the work reaches each stage, and tell the user in one line, for example "Moved version 2 to architecture: starting to read the code."

1. **`specification`**: read the spec, the client's answers and the open questions.
   Ask the user about anything unclear before going on.
   If the spec changes, send the new text back with `update_version` `spec`.
2. **`architecture`**: when you start investigating the code and planning the change.
   Record each technical choice with `add_decision`, and also as a decision record in the repository when its rules ask for one (`.docs/decisions/` for the website, `apps/macos/specs` for the app).
3. **`ux`**: when you design screens or flows.
   If the version has no UI, say so and go on to development.
4. **`development`**: when you start writing code.
   If the code lives in a new folder, set it with `update_feature` `codePath`.
5. **`validation`**: once the code is done, tests, lint and types pass, and the pull request is open, so the client can review it.
   Moving here notifies the client: only do it when the work is really ready.

## Rules

- Move one stage at a time and only forward. Never skip a stage silently: if one does not apply, say why as you pass it.
- Move back only when the work truly goes back (for example, the spec turned out to be wrong), and say why.
- Never move to `experimentation` or `release`. Those follow deployment and the client's sign-off; the team does them.
- If the version is already past a stage, never move it backward just because the prompt says to start there. Pick up from its current stage.
