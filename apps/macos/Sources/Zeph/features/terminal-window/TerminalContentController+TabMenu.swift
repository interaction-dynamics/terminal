import AppKit

extension TerminalContentController {
    // MARK: Tab menu (⋮ on a tab, or right-click)

    func showTabMenu(_ index: Int, anchor: NSRect, in view: NSView?) {
        guard let view, sessions.indices.contains(index) else { return }
        let s = sessions[index]
        // Moving the only tab of a normal window to a new window changes nothing.
        let canDetach = sessions.count > 1 || root.window is HotkeyPanel
        let menu = NSMenu.tabMenu(pinned: s.pinned, color: s.color, canDetach: canDetach) { [weak self, weak s] action in
            guard let self, let s else { return }
            self.perform(action, on: s)
        }
        menu.popUp(positioning: nil, at: NSPoint(x: anchor.minX, y: anchor.maxY + 2), in: view)
    }

    private func perform(_ action: TabAction, on s: Session) {
        guard let i = sessions.firstIndex(where: { $0 === s }) else { return }
        switch action {
        case .togglePin: setPinned(!s.pinned, s)
        case .rename: beginRename(i)
        case .color(let c):
            s.color = c
            refresh()
        case .openInNewWindow: openInNewWindow(s)
        case .close: closeTab(at: i)
        }
    }

    /// Pinned tabs sit together at the top of the list: pinning moves a tab to
    /// the end of that group, unpinning to just after it.
    func setPinned(_ pinned: Bool, _ s: Session) {
        guard let i = sessions.firstIndex(where: { $0 === s }) else { return }
        reorder {
            sessions.remove(at: i)
            s.pinned = pinned
            let pinnedCount = sessions.filter(\.pinned).count
            sessions.insert(s, at: pinnedCount)
        }
    }

    /// A tab was dragged along the list. Pinned tabs stay together at the top,
    /// so it only trades places with tabs pinned like it.
    func moveTab(from: Int, to: Int) {
        guard from != to, sessions.indices.contains(from), sessions.indices.contains(to),
              sessions[from].pinned == sessions[to].pinned else { return }
        reorder { sessions.insert(sessions.remove(at: from), at: to) }
    }

    /// Changes the tabs' order; the active tab stays the same one.
    private func reorder(_ change: () -> Void) {
        let activeSession = active
        change()
        if let activeSession, let a = sessions.firstIndex(where: { $0 === activeSession }) { activeIndex = a }
        refresh()
    }

    // MARK: Rename

    /// Shows a text field over tab `index`'s title.
    func beginRename(_ index: Int) {
        guard sessions.indices.contains(index) else { return }
        let s = sessions[index]
        let sideBar = !sidebar.isHidden
        let host: NSView = sideBar ? sidebar : tabBar
        let rect = sideBar ? sidebar.titleRect(index) : tabBar.titleRect(index)
        host.subviews.compactMap { $0 as? TabRenameField }.forEach { $0.removeFromSuperview() }
        let field = TabRenameField(frame: rect, text: s.label)
        field.onEnd = { [weak self, weak s] value in
            guard let self, let s else { return }
            if let value {
                let name = value.trimmingCharacters(in: .whitespacesAndNewlines)
                s.customName = name.isEmpty ? nil : name
            }
            self.refresh()
            self.focusActive()
        }
        host.addSubview(field)
        root.window?.makeFirstResponder(field)
        field.currentEditor()?.selectAll(nil)
    }

    // MARK: Open in a new window

    /// Moves a tab, with its running shell, to a window of its own.
    func openInNewWindow(_ s: Session) {
        guard let app = NSApp.delegate as? AppDelegate else { return }
        s.draft = s === active ? input.textView.string : s.draft
        s.surface.setOccluded(true)
        remove(s)
        app.openWindow(with: s)
    }
}
