import AppKit

/// Warp-style tab bar drawn in the title bar: rounded tabs, folder or command
/// as label, a `+` button. On hover a tab shows its ⋮ menu and close buttons.
final class TabBarView: NSView {
    struct Item {
        /// The session's id, to follow a tab while it is dragged.
        var id = ""
        var label: String
        var detail = ""
        var active: Bool
        var bell: Bool
        /// SF Symbol drawn before the label (the Settings tab).
        var symbol: String?
        /// Colour the user gave the tab.
        var color: NSColor?
        var pinned = false
        /// Claude Code runs in the tab: its icon goes before the label.
        var claudeCode = false
        /// Shell tabs have the ⋮ menu (pin, rename, colour, new window); Settings doesn't.
        var hasMenu = false
    }

    var items: [Item] = [] { didSet { needsDisplay = true; updateTracking() } }
    var leadingInset: CGFloat = Theme.trafficLightsInset { didSet { needsDisplay = true } }
    var onSelect: ((Int) -> Void)?
    var onClose: ((Int) -> Void)?
    var onNew: (() -> Void)?
    /// Open tab `i`'s menu, anchored under a rect in this view.
    var onMenu: ((Int, NSRect) -> Void)?
    /// Double-click on a tab: rename it.
    var onRename: ((Int) -> Void)?
    /// Tab `from` was dragged to the place of tab `to`.
    var onMove: ((_ from: Int, _ to: Int) -> Void)?

    private var hovered: Int?
    private var hoveredClose = false
    private var hoveredMenu = false
    private var hoveredPlus = false
    private var trackingArea: NSTrackingArea?
    private var drag: TabDrag?
    /// The tab following the pointer, once a drag has started.
    private var draggedIndex: Int? {
        guard let drag, drag.moving else { return nil }
        return items.firstIndex { $0.id == drag.id }
    }

    override var isFlipped: Bool { true }
    override var mouseDownCanMoveWindow: Bool { false }

    private var tabWidth: CGFloat {
        let available = bounds.width - leadingInset - 48
        guard !items.isEmpty else { return 0 }
        return max(Theme.ui(80), min(Theme.ui(200), available / CGFloat(items.count) - 6))
    }

    private var slots: TabSlots { TabSlots(origin: leadingInset, stride: tabWidth + 6) }

    /// Tab `i`'s place in the bar; under the pointer while it is dragged.
    private func tabRect(_ i: Int) -> NSRect {
        var x = slots.edge(i)
        if let drag, i == draggedIndex, let range = TabDrag.range(of: i, in: items) { x = drag.edge(in: range, slots: slots) }
        return NSRect(x: x, y: (bounds.height - Theme.tabHeight) / 2, width: tabWidth, height: Theme.tabHeight)
    }

    private var plusRect: NSRect {
        let x = slots.edge(items.count)
        return NSRect(x: x, y: (bounds.height - Theme.tabHeight) / 2, width: Theme.tabHeight, height: Theme.tabHeight)
    }

    private func closeRect(_ i: Int) -> NSRect {
        let r = tabRect(i)
        let s = Theme.ui(16)
        return NSRect(x: r.maxX - 6 - s, y: r.midY - s / 2, width: s, height: s)
    }

    private func menuRect(_ i: Int) -> NSRect? {
        guard items[i].hasMenu else { return nil }
        return closeRect(i).offsetBy(dx: -Theme.ui(16) - 1, dy: 0)
    }

    /// Where the rename field goes.
    func titleRect(_ i: Int) -> NSRect {
        let r = tabRect(i)
        let right = (menuRect(i) ?? closeRect(i)).minX - 3
        return NSRect(x: r.minX + 8, y: r.midY - Theme.ui(9), width: right - r.minX - 8, height: Theme.ui(18))
    }

    override func draw(_ dirtyRect: NSRect) {
        let theme = Theme.current
        // Hairline under the bar.
        theme.separator.setFill()
        NSRect(x: 0, y: bounds.height - 1, width: bounds.width, height: 1).fill()

        // The dragged tab goes last, over the others.
        let dragged = draggedIndex
        for i in items.indices.filter({ $0 != dragged }) + (dragged.map { [$0] } ?? []) {
            let item = items[i]
            let r = tabRect(i)
            if i == dragged {
                // Tab colours are translucent: hide the tab underneath.
                theme.background.setFill()
                NSBezierPath(roundedRect: r, xRadius: Theme.tabCorner, yRadius: Theme.tabCorner).fill()
            }
            if item.active {
                theme.tabActive.setFill()
                NSBezierPath(roundedRect: r, xRadius: Theme.tabCorner, yRadius: Theme.tabCorner).fill()
            } else if hovered == i {
                theme.tabHover.setFill()
                NSBezierPath(roundedRect: r, xRadius: Theme.tabCorner, yRadius: Theme.tabCorner).fill()
            }
            if let color = item.color {
                // A short bar along the bottom of the tab.
                color.setFill()
                let strip = NSRect(x: r.minX + 8, y: r.maxY - Theme.tabColorStrip, width: r.width - 16, height: Theme.tabColorStrip)
                NSBezierPath(roundedRect: strip, xRadius: Theme.tabColorStrip / 2, yRadius: Theme.tabColorStrip / 2).fill()
            }
            let color = item.active ? theme.foreground : theme.dim
            let attrs: [NSAttributedString.Key: Any] = [
                .font: Theme.uiFont(weight: item.active ? .medium : .regular),
                .foregroundColor: color,
                .paragraphStyle: {
                    let p = NSMutableParagraphStyle()
                    p.alignment = .center
                    p.lineBreakMode = .byTruncatingMiddle
                    return p
                }(),
            ]
            let label = (item.bell ? "• " : "") + item.label
            // Keep the label centred; on hover it leaves room for ⋮ and ×.
            let inset = Theme.ui(hovered == i && item.hasMenu ? 40 : 24)
            var textX = r.minX + inset
            if item.pinned {
                TabGlyph.pin(at: NSPoint(x: r.minX + 9, y: r.midY), color: color)
                textX = max(textX, r.minX + Theme.ui(22))
            }
            if item.claudeCode {
                let x = r.minX + (item.pinned ? Theme.ui(22) : 9)
                textX = max(textX, x + TabGlyph.claudeCode(at: NSPoint(x: x, y: r.midY)) + 5)
            }
            let h = Theme.ui(16)
            (label as NSString).draw(in: NSRect(x: textX, y: r.minY + (r.height - h) / 2, width: max(0, r.maxX - inset - textX), height: h), withAttributes: attrs)

            if hovered == i {
                let cr = closeRect(i)
                if hoveredClose { TabGlyph.hoverBackground(cr) }
                TabGlyph.x(in: cr.insetBy(dx: Theme.ui(4.5), dy: Theme.ui(4.5)), color: hoveredClose ? theme.foreground : theme.dim)
                if let mr = menuRect(i) {
                    if hoveredMenu { TabGlyph.hoverBackground(mr) }
                    TabGlyph.dots(in: mr, color: hoveredMenu ? theme.foreground : theme.dim)
                }
            }
        }

        let pr = plusRect
        if hoveredPlus {
            theme.tabHover.setFill()
            NSBezierPath(roundedRect: pr, xRadius: Theme.tabCorner, yRadius: Theme.tabCorner).fill()
        }
        let s = Theme.ui(10)
        TabGlyph.plus(in: NSRect(x: pr.midX - s / 2, y: pr.midY - s / 2, width: s, height: s), color: hoveredPlus ? theme.foreground : theme.dim)
    }

    // MARK: Mouse

    private func updateTracking() {
        if let trackingArea { removeTrackingArea(trackingArea) }
        let t = NSTrackingArea(rect: bounds, options: [.mouseMoved, .mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self)
        addTrackingArea(t)
        trackingArea = t
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        updateTracking()
    }

    private func index(at p: NSPoint) -> Int? {
        return items.indices.first { tabRect($0).contains(p) }
    }

    override func mouseMoved(with event: NSEvent) { updateHover(at: convert(event.locationInWindow, from: nil)) }

    private func updateHover(at p: NSPoint) {
        let h = index(at: p)
        let hc = h.map { closeRect($0).contains(p) } ?? false
        let hm = h.flatMap { menuRect($0)?.contains(p) } ?? false
        let hp = plusRect.contains(p)
        if h != hovered || hc != hoveredClose || hm != hoveredMenu || hp != hoveredPlus {
            hovered = h; hoveredClose = hc; hoveredMenu = hm; hoveredPlus = hp
            needsDisplay = true
        }
    }

    override func mouseExited(with event: NSEvent) {
        hovered = nil; hoveredClose = false; hoveredMenu = false; hoveredPlus = false
        needsDisplay = true
    }

    override func mouseDown(with event: NSEvent) {
        drag = nil
        let p = convert(event.locationInWindow, from: nil)
        if plusRect.contains(p) { onNew?(); return }
        if let i = index(at: p) {
            if closeRect(i).contains(p) { onClose?(i) }
            else if let mr = menuRect(i), mr.contains(p) { onMenu?(i, mr) }
            else if event.clickCount == 2, items[i].hasMenu { onRename?(i) }
            else {
                onSelect?(i)
                // Until the pointer moves away this is a plain click.
                if TabDrag.range(of: i, in: items) != nil { drag = TabDrag(id: items[i].id, pointer: p.x, edge: tabRect(i).minX) }
            }
            return
        }
        // Empty space: drag the window, double-click zooms like a title bar.
        if event.clickCount == 2 { window?.performZoom(nil) } else { window?.performDrag(with: event) }
    }

    override func mouseDragged(with event: NSEvent) {
        guard drag != nil else { return }
        drag?.move(to: convert(event.locationInWindow, from: nil).x)
        guard let drag, let i = draggedIndex, let range = TabDrag.range(of: i, in: items) else { return }
        hovered = nil; hoveredClose = false; hoveredMenu = false
        needsDisplay = true
        let slot = drag.slot(in: range, slots: slots)
        if slot != i { onMove?(i, slot) }
    }

    override func mouseUp(with event: NSEvent) {
        guard drag != nil else { return }
        drag = nil
        needsDisplay = true
        updateHover(at: convert(event.locationInWindow, from: nil))
    }

    override func rightMouseDown(with event: NSEvent) {
        let p = convert(event.locationInWindow, from: nil)
        guard let i = index(at: p), items[i].hasMenu else { return }
        onMenu?(i, NSRect(x: p.x, y: p.y, width: 0, height: 0))
    }

    override func otherMouseDown(with event: NSEvent) {
        // Middle-click closes a tab.
        if let i = index(at: convert(event.locationInWindow, from: nil)) { onClose?(i) }
    }
}
