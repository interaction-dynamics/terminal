---
owner: friedrith
creation_date: 2026-12-16
status: active
---

# File drop

Lets the user drag files and screenshots into the terminal or the input box to insert their path, for example to attach an image in Claude Code.

## How it works

- `FileDrop` reads the dragged files: real ones, and promised ones that the other app writes into a temporary folder.
- The window's content controller sends the escaped paths to the input box, or to the running program as a paste.

## Related

- Spec: [Smart input, "Dropping files"](../../../../specs/04-smart-input.md)
- Used by: [Smart input](../smart-input/README.md), [Terminal window](../terminal-window/README.md)
