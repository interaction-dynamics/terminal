---
status: accepted
date: 2026-12-16
---

# Detect Claude Code from its terminal title

## Context

A tab running Claude Code shows its own icon ([Look](../../../../../../specs/02-look.md)).
The app has to know when Claude Code starts and exits without polling (the lean rule).

## Considered options

- Read the terminal title
- Look at the command typed in the smart input
- Look up the terminal's foreground process
- Install Claude Code hooks that report to the app

## Decision

Chosen option: "Read the terminal title", with the typed command as a fallback.
Claude Code (checked with 2.1.330) sets `✳ name` when it waits, `◐ name` / `◑ name` while it works, and clears the title when it exits.
Only `✳` switches the icon on, because other programs use spinners too; a spinner keeps it on, any other title or a new prompt switches it off.

## Consequences

- Good: event-driven, free when idle, and works through aliases, scripts and `ssh`.
- Good: nothing to install in the user's Claude Code settings.
- Bad: it depends on an undocumented title format; if it changes, the fallback still covers a typed `claude`.
- Bad: with titles turned off in Claude Code, an alias or `ssh` is not detected.
