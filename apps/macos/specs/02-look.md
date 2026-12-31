# 2. Look

Goal: as pretty as Warp, as light as Ghostty. Looks are a must-have: a plain,
unstyled terminal is not acceptable. **Dark by default**, modelled on
Thibault's current Warp setup.

## App icon

The Zeph mark, the same one as the website's: a dark rounded tile holding a
light squircle with a `>` prompt and an underscore cursor that curls up like
a wind line. It sits on Apple's macOS icon grid (with the system shadow) so it
lines up with the other apps in the Dock, the app switcher, Finder and the
About window.

## Layout (Warp-like)

- **Vertical tab sidebar**, drawn by us (not native macOS tabs).
  - **Position is a setting: left (default), right, or top** (horizontal tab
    bar). See [settings](09-settings.md).
  - Top of the sidebar: a **"New tab" row** (`+`, `⌘T`); a **"Search tabs…"
    field** comes later.
  - Each tab is a small card: an icon (shell, or the running program), the
    title (folder or running command, truncated with "…") with its shortcut
    (`⌘1`, `⌘2`…) in the top-right corner, and the full path below it in dim
    text across the card's whole width. The selected tab has a slightly
    lighter background and a thin border.
  - **Claude Code icon**: while Claude Code runs in a tab, an orange spark sits
    before its title (after the pin), in the sidebar and in the top tab bar.
    It goes away when Claude Code exits. Other programs have no icon yet.
    - Detected from the terminal title Claude Code sets (`✳ name` when it
      waits, a spinner then the name when it works), so it also works through
      an alias, a script or `ssh`, and from the command (`claude …`) when its
      titles are turned off. No polling and no process lookup.
    - The mark or spinner is left out when the tab shows that title, since the
      icon replaces it. A renamed tab keeps the icon.
    - The spark is our own drawing, not Anthropic's logo.
  - On hover, the shortcut gives way to two buttons in the same top-right
    corner: **⋮** (the tab menu) and **×** (close).
  - **Tab menu** (⋮, or right-click on the tab): Pin Tab / Unpin Tab, Rename
    Tab…, Color ▸ (None, or a colour from the theme's ANSI palette: red,
    yellow, green, cyan, blue, magenta), Open in New Window, Close Tab.
    - **Pinned** tabs stay together at the top of the list, with a pin
      before the title. New tabs open below them. ⌘W still closes them.
    - **Rename** edits the title in place (double-clicking the tab does the
      same): Enter or clicking away keeps it, Esc cancels, an empty name
      goes back to the automatic one (folder or running command).
    - **Color** draws a thin strip on the card's left edge (under the tab
      in the top bar).
    - **Open in New Window** moves the tab, with its running shell, to a
      new normal window. Off for the only tab of a normal window.
    - Pin, name and colour last as long as the tab (not saved across
      launches, like the tabs themselves).
  - **Drag to reorder**: dragging a tab along the list moves it, in the
    sidebar and in the top tab bar. The tab follows the pointer, the others
    make room as it passes them, and the ⌘1–⌘9 shortcuts follow the new order.
    - Pinned tabs move among the pinned ones and the others among
      themselves; pinning stays in the tab menu.
    - The Settings tab stays last and does not move.
    - A tab stays in its window: dragging it out does nothing (Open in New
      Window does that).
    - The order lasts as long as the tabs, like their pin, name and colour.
  - The top tab bar has the same ⋮ and × on hover, the same menu, the same
    double-click to rename and the same dragging.
- **Title strip** across the top of the window: traffic lights on the left,
  the active tab's title in the middle (sidebar modes), and a **menu button**
  (`…` in a circle) always visible at the top-right. The strip drags the
  window; double-click zooms it.
- **Hotkey dropdown with a sidebar:** no title strip. The sidebar runs from
  the top; its first row has a **+** (new tab) on the left and the menu button
  on the right. With tabs on top, the dropdown keeps the strip.
- **Menu button** opens a menu: Settings… (`⌘,`, opens the
  [Settings tab](09-settings.md)), Check for Updates…, Show Onboarding…, Send
  Feedback… (the GitHub issues page), then About (a small centred window
  with the icon, name, version and a GitHub link; Esc closes it) and Quit.
  The same items are in the app menu, which matters when the app is hidden
  from the Dock and has no menu bar.
- **Terminal output** fills the rest of the window. Each command starts with
  a dim header line (folder, git branch) and ends with a thin line carrying
  its exit code (when it failed, in red) and its duration such as `0.084s`.
- **Input area pinned at the bottom**, like Warp: a small chip with the
  current folder, then the smart input text box. See
  [smart input](04-smart-input.md).
- While a full-screen program runs (vim, htop, Claude Code), the input area
  hides and the terminal takes the whole window.

## Default theme: `midnight` (Warp-like)

Colours picked from a screenshot of Thibault's Warp; tune by eye against it.

| Element | Colour (approx.) |
|---|---|
| Terminal background | `#0E0E0E` (near-black) |
| Sidebar background | `#141414` |
| Selected tab | `#1E1E1E`, border `#2C2C2C` |
| Separators | `#222222` |
| Main text | `#D4D4D4` |
| Dim text (paths, durations, headers) | `#6E6E6E` |
| Success (✓) | `#4EBA65` |
| Error (✗) | `#E5534B` |
| Links / underlined paths | Main text, underlined |
| Banner (warnings) | `#1A1A1A` with a yellow `⚠` icon |

| Setting | Default |
|---|---|
| Font | Monospace, small: JetBrains Mono 12 |
| Interface font | System font, 12 |
| Window padding | 16 px horizontal, 12 px vertical |
| Background | Opaque (no blur by default; available in settings) |
| Cursor | Bar, blinking |
| Corners | Rounded, matching macOS |

Other built-in themes (`graphite`, `frost`, `paper`) are listed in
[settings](09-settings.md). The ANSI colour palette for each theme can also
reuse Ghostty's theme files (the iTerm2 colour scheme collection).

## Feel

- Animations short and optional (hotkey slide ≤ 150 ms; tab switch instant).
- **Zoom**: `⌘+` / `⌘−` / `⌘0` change the text size of the terminal, the
  prompt line, the smart input and its suggestions list in every window
  (8–36 pt). Zoom is not saved: each launch starts at the configured size.
- **Interface font size**: the sidebar, tabs, window title and update banner
  have their own size, separate from the terminal's and from zoom. See
  [settings](09-settings.md#interface-font-size).
- No spinners, no splash screen, no "what's new" pop-ups.
- Subtle separators, no heavy borders.
