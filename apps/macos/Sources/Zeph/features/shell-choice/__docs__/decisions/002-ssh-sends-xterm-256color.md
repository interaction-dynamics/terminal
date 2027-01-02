---
status: proposed
date: 2026-12-31
---

# ssh sends xterm-256color instead of xterm-ghostty

## Context

libghostty starts shells with `TERM=xterm-ghostty` and points `TERMINFO` at the entry bundled with the app. `ssh` passes `TERM` on but not the entry, so on most hosts `clear`, `vim`, `less` or `htop` fail with "unknown terminal type".

## Considered options

- Wrap `ssh` in our zsh integration and send `xterm-256color`
- Use `xterm-256color` for everything (`term` in the libghostty config)
- Install the `xterm-ghostty` entry on each host at the first connection

## Decision

Chosen option: "Wrap `ssh` in our zsh integration", because it fixes remote sessions without changing what local programs see. The global setting would take Ghostty's extra capabilities away from local programs. Installing the entry needs an extra connection and writes to the user's servers.

## Consequences

- Good: remote programs work on any host, with nothing to set up.
- Good: an `ssh` alias, a `TERM` the user chose and `SetEnv` in `~/.ssh/config` still apply.
- Bad: remote programs don't see Ghostty's extra capabilities, even on a host that has the entry.
- Bad: bash and fish, the user's own `ssh` function, and programs that start `ssh` themselves are not covered.
