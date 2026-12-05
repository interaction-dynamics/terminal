import AppKit

/// Warp-style tab bar drawn in the title bar: rounded tabs, folder or command
/// as label, a `+` button. On hover a tab shows its ⋮ menu and close buttons.
final class TabBarView: NSView {
    struct Item {
        var label: String
        var detail = ""
        var active: Bool
        var bell: Bool
        /// SF Symbol drawn before the label (the Settings tab).
        var symbol: String?
        /// Colour the user gave the tab.
        var color: NSColor?
        var pinned = false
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

    private var hovered: Int?
    private var hoveredClose = false
    private var hoveredMenu = false
    private var hoveredPlus = false
    private var trackingArea: NSTrackingArea?

    override var isFlipped: Bool { true }
    override var mouseDownCanMoveWindow: Bool { false }

    private var tabWidth: CGFloat {
        let available = bounds.width - leadingInset - 48
        guard !items.isEmpty else { return 0 }
        return max(80, min(200, available / CGFloat(items.count) - 6))
    }

    private func tabRect(_ i: Int) -> NSRect {
        let y = (bounds.height - Theme.tabHeight) / 2
        return NSRect(x: leadingInset + CGFloat(i) * (tabWidth + 6), y: y, width: tabWidth, height: Theme.tabHeight)
    }

    private var plusRect: NSRect {
        let x = items.isEmpty ? leadingInset : tabRect(items.count - 1).maxX + 6
        return NSRect(x: x, y: (bounds.height - Theme.tabHeight) / 2, width: Theme.tabHeight, height: Theme.tabHeight)
    }

    private func closeRect(_ i: Int) -> NSRect {
        let r = tabRect(i)
        return NSRect(x: r.maxX - 22, y: r.midY - 8, width: 16, height: 16)
    }

    private func menuRect(_ i: Int) -> NSRect? {
        guard items[i].hasMenu else { return nil }
        return closeRect(i).offsetBy(dx: -17, dy: 0)
    }

    /// Where the rename field goes.
    func titleRect(_ i: Int) -> NSRect {
        let r = tabRect(i)
        let right = (menuRect(i) ?? closeRect(i)).minX - 3
        return NSRect(x: r.minX + 8, y: r.midY - 9, width: right - r.minX - 8, height: 18)
    }

    override func draw(_ dirtyRect: NSRect) {
        let theme = Theme.current
        // Hairline under the bar.
        theme.separator.setFill()
        NSRect(x: 0, y: bounds.height - 1, width: bounds.width, height: 1).fill()

        for (i, item) in items.enumerated() {
            let r = tabRect(i)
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
                .font: NSFont.systemFont(ofSize: 12, weight: item.active ? .medium : .regular),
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
            let inset: CGFloat = hovered == i && item.hasMenu ? 40 : 24
            var textX = r.minX + inset
            if item.pinned {
                TabGlyph.pin(at: NSPoint(x: r.minX + 9, y: r.midY), color: color)
                textX = max(textX, r.minX + 22)
            }
            (label as NSString).draw(in: NSRect(x: textX, y: r.minY + (r.height - 16) / 2, width: max(0, r.maxX - inset - textX), height: 16), withAttributes: attrs)

            if hovered == i {
                let cr = closeRect(i)
                if hoveredClose { TabGlyph.hoverBackground(cr) }
                TabGlyph.x(in: cr.insetBy(dx: 4.5, dy: 4.5), color: hoveredClose ? theme.foreground : theme.dim)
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
        TabGlyph.plus(in: pr.insetBy(dx: 8, dy: 8), color: hoveredPlus ? theme.foreground : theme.dim)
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

    override func mouseMoved(with event: NSEvent) {
        let p = convert(event.locationInWindow, from: nil)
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
        let p = convert(event.locationInWindow, from: nil)
        if plusRect.contains(p) { onNew?(); return }
        if let i = index(at: p) {
            if closeRect(i).contains(p) { onClose?(i) }
            else if let mr = menuRect(i), mr.contains(p) { onMenu?(i, mr) }
            else if event.clickCount == 2, items[i].hasMenu { onRename?(i) }
            else { onSelect?(i) }
            return
        }
        // Empty space: drag the window, double-click zooms like a title bar.
        if event.clickCount == 2 { window?.performZoom(nil) } else { window?.performDrag(with: event) }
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
