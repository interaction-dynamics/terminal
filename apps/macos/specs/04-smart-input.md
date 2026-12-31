# 4. Smart input

Edit the command line like a normal text field, with the mouse, the way Warp
does. Ghostty 1.3 only does part of this (Option+click in zsh, plain click in
fish) and cannot select text at the prompt.

## The idea

While the shell is **waiting for a command**, the app shows its **own native
text box** instead of letting the shell draw the line. When you press Enter,
the text is sent to the shell. While a command **runs**, the box hides and
keys go straight to the program.

## States

Driven by the prompt marks from shell integration (OSC 133):

| State | Between | Input box | Keys go to |
|---|---|---|---|
| Starting | new tab → first prompt (falls back to "No integration" after 3 s) | Visible, focused; a command sent now runs at the first prompt | The input box |
| At prompt | input start → command started | Visible, focused | The input box |
| Running | command started → command finished | Stays for the first 0.3 s, then hidden | The program (PTY) |
| Full-screen | alternate screen on | Hidden, terminal fills the window | The program (PTY) |
| No integration | no prompt marks seen | Hidden | The program (PTY), plain terminal |

Quick commands (`ls`, `cd`, `git status`) finish within 0.3 s
(`Session.runningRevealDelay`): the box stays, the tab keeps its folder name
and the prompt line keeps the previous status until the new one arrives, so
nothing flashes. Longer commands then hide the box and name the tab after
the command.

The last row is the safety net: inside `ssh`, a container, or a shell without
integration, the app behaves like a plain terminal. The terminal type sent over
`ssh` is in [architecture](01-architecture.md#shell-integration).

## Mouse and editing (must work)

- Click to place the cursor
- Drag to select, Shift+click to extend, double-click a word, triple-click the line
- Type or delete to replace the selection
- ⌘C / ⌘X / ⌘V, ⌘Z / ⇧⌘Z (undo, redo)
- ⌥←/⌥→ by word, ⌘←/⌘→ to start/end of line
- Multi-line commands (⇧Enter for a new line)
- Standard macOS text features for free: input methods, accents, emoji
  picker, spell check off

## Dropping files

Drag a file (a screenshot, an image, a folder…) onto the terminal or the input
box to insert its path, so programs like Claude Code can attach it.

- **Where it goes** follows the keyboard (see [States](#states)): the input box
  at the cursor while the shell waits for a command, else the program, as a
  bracketed paste. Nothing is run.
- Paths are absolute and escaped for the shell; several files are separated by
  spaces.
- **Sources:** files (Finder, Desktop) and promised files (apps that write the
  file only once it is dropped). Promised files go to a new folder in the
  system's temporary directory, which macOS cleans up.
- The floating screenshot thumbnail hands over a file in macOS's own temporary
  items, which may disappear after the drop: it is copied to that same folder
  first.
- A drop gives Zeph the keyboard. The Settings tab, the tabs and the title
  strip don't take drops.

## Sending the command

- On Enter, send the text using **bracketed paste**, then a carriage return,
  so the shell receives it as one piece and does not interpret any key inside
  it.
- The command is saved to the history store with its context (see
  [autocompletion](05-autocompletion.md)).

## Shell keys we must handle ourselves

The shell's own line editor is bypassed, so these are rebuilt in the input box:

| Key | Behaviour |
|---|---|
| ↑ / ↓ | Previous / next command from history (on the first / last line) |
| → or End at end of text | Accept the grey suggestion |
| ⌥→ | Accept one word of the suggestion |
| Tab | Completion menu (paths, then Fig specs) |
| Ctrl+R | History search popup (fuzzy, ranked) |
| Ctrl+C | Clear the input (and send interrupt if the shell needs it) |
| Ctrl+D | On empty input, send EOF to the shell |
| Ctrl+L / ⌘K | Clear the screen |
| Ctrl+A / Ctrl+E / Ctrl+U / Ctrl+K / Ctrl+W | Emacs-style shortcuts, like a shell |

## Prompt line

- Drawn by us above the input box: current folder, git branch, last exit
  status, and how long the last command took.
- Folder and branch are Warp-style chips: a small icon and the text in a
  rounded outline: the folder in neutral grey, the branch in the theme's
  green. A long folder is cut from the start
  (`…worktrees/hello-58bd80`); when the line is too narrow the branch chip
  goes first. A detached HEAD shows the short commit hash. Chip sizes live in
  `PromptLineView.Chip`.
- No "files changed" chip like Warp's `± 0` for now: it needs `git status`,
  a process per prompt, which the lean rule rules out.
- The shell integration sets the shell's own prompt to empty inside this
  terminal only, so it is not drawn twice.
- Inline mode (fallback, see [open questions](08-open-questions.md)): keep the
  shell's own prompt and place the text box right after it.

## Known limitations (accepted)

- Shell plugins that work by editing the line (zsh-autosuggestions,
  zsh-syntax-highlighting, fzf's Ctrl+R widget) do nothing in the input box.
  Our own features replace them.
- Custom zsh key bindings (`bindkey`) are not honoured in the input box.
