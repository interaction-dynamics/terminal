import AppKit

/// Vertical tab list (specs/02-look.md), left or right of the terminal:
/// a "New tab" row, then one card per tab. The title line carries the
/// ⌘N shortcut on its right (the ⋮ menu and close buttons on hover), so the
/// folder line below gets the card's full width.
/// In the hotkey dropdown (`compactHeader`) the first row is a + on the left,
/// with the menu button (placed by the root view) on the right.
final class TabSidebarView: NSView {
    var items: [TabBarView.Item] = [] { didSet { needsDisplay = true } }
    var edge: AppConfig.TabsPosition = .left { didSet { needsDisplay = true } }
    var compactHeader = false { didSet { if compactHeader != oldValue { needsDisplay = true; updateToolTips() } } }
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
    private var hoveredNew = false
    private var trackingArea: NSTrackingArea?
    private var drag: TabDrag?
    /// The tab following the pointer, once a drag has started.
    private var draggedIndex: Int? {
        guard let drag, drag.moving else { return nil }
        return items.firstIndex { $0.id == drag.id }
    }

    override var isFlipped: Bool { true }
    override var mouseDownCanMoveWindow: Bool { false }

    /// The first row: "New tab", or the dropdown's + and menu button.
    var headerRect: NSRect {
        NSRect(x: Theme.sidebarMargin, y: Theme.sidebarMargin, width: bounds.width - 2 * Theme.sidebarMargin, height: Theme.sidebarRowHeight)
    }

    private var newRect: NSRect {
        let h = headerRect
        return compactHeader ? NSRect(x: h.minX, y: h.minY, width: h.height, height: h.height) : h
    }

    private var slots: TabSlots { TabSlots(origin: headerRect.maxY + 6, stride: Theme.sidebarCardHeight + 2) }

    /// Tab `i`'s place in the list; under the pointer while it is dragged.
    private func cardRect(_ i: Int) -> NSRect {
        var y = slots.edge(i)
        if let drag, i == draggedIndex, let range = TabDrag.range(of: i, in: items) { y = drag.edge(in: range, slots: slots) }
        return NSRect(x: Theme.sidebarMargin, y: y,
                      width: bounds.width - 2 * Theme.sidebarMargin, height: Theme.sidebarCardHeight)
    }

    /// Middle of the title line (the card's middle when it has no folder line).
    private func titleMidY(_ i: Int) -> CGFloat {
        let r = cardRect(i)
        return items[i].detail.isEmpty ? r.midY : r.minY + Theme.ui(15)
    }

    private func closeRect(_ i: Int) -> NSRect {
        let r = cardRect(i), s = Theme.tabControlSize
        return NSRect(x: r.maxX - 5 - s, y: titleMidY(i) - s / 2, width: s, height: s)
    }

    private func menuRect(_ i: Int) -> NSRect? {
        guard items[i].hasMenu else { return nil }
        return closeRect(i).offsetBy(dx: -Theme.tabControlSize - 1, dy: 0)
    }

    /// Where the rename field goes: over the title line, left of the buttons.
    func titleRect(_ i: Int) -> NSRect {
        let r = cardRect(i)
        let right = (menuRect(i) ?? closeRect(i)).minX - 4
        return NSRect(x: r.minX + 6, y: titleMidY(i) - Theme.ui(9), width: right - r.minX - 6, height: Theme.ui(18))
    }

    override func draw(_ dirtyRect: NSRect) {
        let theme = Theme.current
        // A shade apart from the terminal, with a hairline on the inner edge.
        theme.chromeBackground.setFill()
        bounds.fill()
        theme.foreground.withAlphaComponent(0.025).setFill()
        bounds.fill(using: .sourceOver)
        theme.separator.setFill()
        let lineX = edge == .left ? bounds.width - 1 : 0
        NSRect(x: lineX, y: 0, width: 1, height: bounds.height).fill(using: .sourceOver)

        // "New tab" row.
        let nr = newRect
        if hoveredNew {
            theme.tabHover.setFill()
            NSBezierPath(roundedRect: nr, xRadius: Theme.tabCorner, yRadius: Theme.tabCorner).fill()
        }
        let newColor = hoveredNew ? theme.foreground : theme.dim
        if compactHeader {
            let s = Theme.ui(11)
            TabGlyph.plus(in: NSRect(x: nr.midX - s / 2, y: nr.midY - s / 2, width: s, height: s), color: newColor)
        } else {
            let s = Theme.ui(10)
            TabGlyph.plus(in: NSRect(x: nr.minX + 10, y: nr.midY - s / 2, width: s, height: s), color: newColor)
            ("New tab" as NSString).draw(at: NSPoint(x: nr.minX + 10 + Theme.ui(18), y: nr.midY - Theme.ui(8)), withAttributes: [
                .font: Theme.uiFont(), .foregroundColor: newColor,
            ])
            drawShortcut("⌘T", right: nr.maxX - 10, midY: nr.midY, color: theme.dim)
        }

        // The dragged tab goes last, over the others.
        let dragged = draggedIndex
        for i in items.indices.filter({ $0 != dragged }) + (dragged.map { [$0] } ?? []) {
            let item = items[i]
            let r = cardRect(i)
            guard r.intersects(dirtyRect) else { continue }
            let path = NSBezierPath(roundedRect: r, xRadius: Theme.tabCorner, yRadius: Theme.tabCorner)
            if i == dragged {
                // Tab colours are translucent: hide the card underneath.
                theme.background.setFill()
                path.fill()
            }
            if item.active {
                theme.tabActive.setFill()
                path.fill()
                theme.foreground.withAlphaComponent(0.08).setStroke()
                path.lineWidth = 1
                path.stroke()
            } else if hovered == i {
                theme.tabHover.setFill()
                path.fill()
            }
            if let color = item.color {
                color.setFill()
                let strip = NSRect(x: r.minX + 3, y: r.minY + 8, width: Theme.tabColorStrip, height: r.height - 16)
                NSBezierPath(roundedRect: strip, xRadius: Theme.tabColorStrip / 2, yRadius: Theme.tabColorStrip / 2).fill()
            }

            let midY = titleMidY(i)
            var x = r.minX + 10
            if item.bell {
                theme.accent.setFill()
                let s = Theme.ui(6)
                NSBezierPath(ovalIn: NSRect(x: x, y: midY - s / 2, width: s, height: s)).fill()
                x += s + 5
            }
            if item.pinned {
                x += TabGlyph.pin(at: NSPoint(x: x, y: midY), color: item.active ? theme.foreground : theme.dim) + 5
            }
            if item.claudeCode {
                x += TabGlyph.claudeCode(at: NSPoint(x: x, y: midY)) + 6
            }
            if let name = item.symbol, let image = NSImage(systemSymbolName: name, accessibilityDescription: nil) {
                let symbol = image.withSymbolConfiguration(.init(pointSize: Theme.ui(12), weight: .regular)) ?? image
                let size = symbol.size
                let tinted = NSImage(size: size, flipped: false) { rect in
                    symbol.draw(in: rect)
                    (item.active ? theme.foreground : theme.dim).set()
                    rect.fill(using: .sourceAtop)
                    return true
                }
                tinted.draw(in: NSRect(x: x, y: midY - size.height / 2, width: size.width, height: size.height))
                x += size.width + 7
            }

            // Top-right of the card: the shortcut, or the ⋮ and close buttons on hover.
            var right = r.maxX - 10
            if hovered == i {
                let cr = closeRect(i)
                if hoveredClose { TabGlyph.hoverBackground(cr) }
                TabGlyph.x(in: cr.insetBy(dx: Theme.ui(5), dy: Theme.ui(5)), color: hoveredClose ? theme.foreground : theme.dim)
                right = cr.minX - 4
                if let mr = menuRect(i) {
                    if hoveredMenu { TabGlyph.hoverBackground(mr) }
                    TabGlyph.dots(in: mr, color: hoveredMenu ? theme.foreground : theme.dim)
                    right = mr.minX - 4
                }
            } else if i < 9, item.symbol == nil {
                let w = drawShortcut(i == 8 ? "⌘9" : "⌘\(i + 1)", right: r.maxX - 10, midY: midY, color: theme.dim)
                right -= w + 6
            }

            let truncating: NSParagraphStyle = {
                let p = NSMutableParagraphStyle()
                p.lineBreakMode = .byTruncatingMiddle
                return p
            }()
            (item.label as NSString).draw(in: NSRect(x: x, y: midY - Theme.ui(8), width: max(0, right - x), height: Theme.ui(16)), withAttributes: [
                .font: Theme.uiFont(weight: item.active ? .medium : .regular),
                .foregroundColor: item.active ? theme.foreground : theme.foreground.withAlphaComponent(0.8),
                .paragraphStyle: truncating,
            ])
            if !item.detail.isEmpty {
                let head: NSParagraphStyle = {
                    let p = NSMutableParagraphStyle()
                    p.lineBreakMode = .byTruncatingHead
                    return p
                }()
                (item.detail as NSString).draw(in: NSRect(x: r.minX + 10, y: r.minY + Theme.ui(24), width: r.width - 20, height: Theme.ui(14)), withAttributes: [
                    .font: Theme.uiFont(10.5), .foregroundColor: theme.dim, .paragraphStyle: head,
                ])
            }
        }
    }

    /// Draws a shortcut right-aligned at `right`; returns its width.
    @discardableResult
    private func drawShortcut(_ text: String, right: CGFloat, midY: CGFloat, color: NSColor) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [.font: Theme.uiFont(10.5), .foregroundColor: color.withAlphaComponent(0.7)]
        let size = (text as NSString).size(withAttributes: attrs)
        (text as NSString).draw(at: NSPoint(x: right - size.width, y: midY - size.height / 2), withAttributes: attrs)
        return size.width
    }

    // MARK: Mouse

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea { removeTrackingArea(trackingArea) }
        let t = NSTrackingArea(rect: bounds, options: [.mouseMoved, .mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self)
        addTrackingArea(t)
        trackingArea = t
        updateToolTips()
    }

    private func updateToolTips() {
        removeAllToolTips()
        addToolTip(newRect, owner: "New tab (⌘T)" as NSString, userData: nil)
    }

    private func index(at p: NSPoint) -> Int? { items.indices.first { cardRect($0).contains(p) } }

    override func mouseMoved(with event: NSEvent) { updateHover(at: convert(event.locationInWindow, from: nil)) }

    private func updateHover(at p: NSPoint) {
        let h = index(at: p)
        let hc = h.map { closeRect($0).contains(p) } ?? false
        let hm = h.flatMap { menuRect($0)?.contains(p) } ?? false
        let hn = newRect.contains(p)
        if h != hovered || hc != hoveredClose || hm != hoveredMenu || hn != hoveredNew {
            hovered = h; hoveredClose = hc; hoveredMenu = hm; hoveredNew = hn
            needsDisplay = true
        }
    }

    override func mouseExited(with event: NSEvent) {
        hovered = nil; hoveredClose = false; hoveredMenu = false; hoveredNew = false
        needsDisplay = true
    }

    override func mouseDown(with event: NSEvent) {
        drag = nil
        let p = convert(event.locationInWindow, from: nil)
        if newRect.contains(p) { onNew?(); return }
        guard let i = index(at: p) else { return }
        if hovered == i, closeRect(i).contains(p) { onClose?(i); return }
        if hovered == i, let mr = menuRect(i), mr.contains(p) { onMenu?(i, mr); return }
        if event.clickCount == 2, items[i].hasMenu { onRename?(i); return }
        onSelect?(i)
        // Until the pointer moves away this is a plain click.
        if TabDrag.range(of: i, in: items) != nil { drag = TabDrag(id: items[i].id, pointer: p.y, edge: cardRect(i).minY) }
    }

    override func mouseDragged(with event: NSEvent) {
        guard drag != nil else { return }
        drag?.move(to: convert(event.locationInWindow, from: nil).y)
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


/// The strip across the top of the window: traffic lights on the left, the
/// settings gear on the right, the active tab's title in between when the
/// tabs are in a sidebar. Drags the window; double-click zooms.
final class TitleBarView: NSView {
    var title = "" { didSet { if title != oldValue { needsDisplay = true } } }
    var showsTitle = false { didSet { needsDisplay = true } }

    override var isFlipped: Bool { true }
    override var mouseDownCanMoveWindow: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        let theme = Theme.current
        theme.separator.setFill()
        NSRect(x: 0, y: bounds.height - 1, width: bounds.width, height: 1).fill(using: .sourceOver)
        guard showsTitle, !title.isEmpty else { return }
        let p = NSMutableParagraphStyle()
        p.alignment = .center
        p.lineBreakMode = .byTruncatingMiddle
        let inset = Theme.trafficLightsInset + 8
        let h = Theme.ui(16)
        (title as NSString).draw(in: NSRect(x: inset, y: (bounds.height - h) / 2, width: bounds.width - 2 * inset, height: h), withAttributes: [
            .font: Theme.uiFont(weight: .medium), .foregroundColor: theme.dim, .paragraphStyle: p,
        ])
    }

    override func mouseDown(with event: NSEvent) {
        // The borderless hotkey dropdown stays where it is.
        guard let window, window.styleMask.contains(.titled) else { return }
        if event.clickCount == 2 { window.performZoom(nil) } else { window.performDrag(with: event) }
    }
}
