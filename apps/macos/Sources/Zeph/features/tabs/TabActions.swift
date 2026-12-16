import AppKit

/// Colours a tab can be given from its ⋮ menu. They come from the terminal
/// theme's ANSI palette, so they always match the theme.
enum TabColor: String, CaseIterable {
    case red, yellow, green, cyan, blue, magenta

    var title: String { rawValue.capitalized }

    /// Index in the ANSI palette.
    private var paletteIndex: Int {
        switch self {
        case .red: 1
        case .green: 2
        case .yellow: 3
        case .blue: 4
        case .magenta: 5
        case .cyan: 6
        }
    }

    private var fallback: NSColor {
        switch self {
        case .red: .systemRed
        case .green: .systemGreen
        case .yellow: .systemYellow
        case .blue: .systemBlue
        case .magenta: .systemPurple
        case .cyan: .systemTeal
        }
    }

    var color: NSColor { TerminalEngine.shared.paletteColor(paletteIndex) ?? fallback }

    /// A round swatch for the Color menu.
    var swatch: NSImage {
        let c = color
        return NSImage(size: NSSize(width: 12, height: 12), flipped: false) { r in
            c.setFill()
            NSBezierPath(ovalIn: r.insetBy(dx: 1, dy: 1)).fill()
            return true
        }
    }
}

/// What the ⋮ button (or a right-click) on a tab can do.
enum TabAction {
    case togglePin
    case rename
    case color(TabColor?)
    case openInNewWindow
    case close
}

extension NSMenu {
    /// The tab menu (specs/02-look.md): Pin, Rename, Color, Open in New Window, Close.
    static func tabMenu(pinned: Bool, color: TabColor?, canDetach: Bool, perform: @escaping (TabAction) -> Void) -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        func add(_ title: String, to m: NSMenu = menu, image: NSImage? = nil, on: Bool = false, enabled: Bool = true, _ action: TabAction) {
            let item = ClosureMenuItem(title: title) { perform(action) }
            item.image = image
            item.state = on ? .on : .off
            item.isEnabled = enabled
            m.addItem(item)
        }
        add(pinned ? "Unpin Tab" : "Pin Tab", .togglePin)
        add("Rename Tab…", .rename)
        let colors = NSMenu()
        colors.autoenablesItems = false
        add("None", to: colors, on: color == nil, .color(nil))
        colors.addItem(.separator())
        for c in TabColor.allCases { add(c.title, to: colors, image: c.swatch, on: c == color, .color(c)) }
        let colorItem = NSMenuItem(title: "Color", action: nil, keyEquivalent: "")
        colorItem.submenu = colors
        menu.addItem(colorItem)
        add("Open in New Window", enabled: canDetach, .openInNewWindow)
        menu.addItem(.separator())
        add("Close Tab", .close)
        menu.appearance = NSAppearance(named: Theme.current.background.brightness < 0.5 ? .darkAqua : .aqua)
        return menu
    }
}

/// A menu item that runs a closure.
final class ClosureMenuItem: NSMenuItem {
    private let handler: () -> Void

    init(title: String, handler: @escaping () -> Void) {
        self.handler = handler
        super.init(title: title, action: #selector(run), keyEquivalent: "")
        target = self
    }

    required init(coder: NSCoder) { fatalError() }

    @objc private func run() { handler() }
}

/// The text field shown over a tab's title while it is renamed. Enter or
/// clicking away keeps the name, Esc cancels; an empty name goes back to the
/// automatic one (folder or running command).
final class TabRenameField: NSTextField, NSTextFieldDelegate {
    /// Called once: the new name, or nil when cancelled.
    var onEnd: ((String?) -> Void)?
    private var ended = false

    init(frame: NSRect, text: String) {
        super.init(frame: frame)
        stringValue = text
        font = Theme.uiFont(weight: .medium)
        textColor = Theme.current.foreground
        backgroundColor = Theme.current.background
        drawsBackground = true
        isBordered = false
        focusRingType = .none
        usesSingleLineMode = true
        cell?.isScrollable = true
        wantsLayer = true
        layer?.cornerRadius = 4
        layer?.borderWidth = 1
        layer?.borderColor = Theme.current.accent.cgColor
        delegate = self
    }

    required init?(coder: NSCoder) { fatalError() }

    private func end(_ value: String?) {
        guard !ended else { return }
        ended = true
        removeFromSuperview()
        onEnd?(value)
    }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
        switch selector {
        case #selector(NSResponder.insertNewline(_:)): end(stringValue); return true
        case #selector(NSResponder.cancelOperation(_:)): end(nil); return true
        default: return false
        }
    }

    func controlTextDidEndEditing(_ obj: Notification) { end(stringValue) }
}

/// Small glyphs shared by the sidebar and the top tab bar.
enum TabGlyph {
    static func x(in r: NSRect, color: NSColor) {
        let p = NSBezierPath()
        p.move(to: NSPoint(x: r.minX, y: r.minY)); p.line(to: NSPoint(x: r.maxX, y: r.maxY))
        p.move(to: NSPoint(x: r.maxX, y: r.minY)); p.line(to: NSPoint(x: r.minX, y: r.maxY))
        p.lineWidth = 1.3
        p.lineCapStyle = .round
        color.setStroke()
        p.stroke()
    }

    static func plus(in r: NSRect, color: NSColor) {
        let p = NSBezierPath()
        p.move(to: NSPoint(x: r.midX, y: r.minY)); p.line(to: NSPoint(x: r.midX, y: r.maxY))
        p.move(to: NSPoint(x: r.minX, y: r.midY)); p.line(to: NSPoint(x: r.maxX, y: r.midY))
        p.lineWidth = 1.4
        p.lineCapStyle = .round
        color.setStroke()
        p.stroke()
    }

    /// Three vertical dots (the tab menu button), centred in `r`.
    static func dots(in r: NSRect, color: NSColor) {
        color.setFill()
        let scale = ConfigStore.shared.config.uiScale
        let d = 2.6 * scale
        for k in -1...1 {
            let y = r.midY + CGFloat(k) * 4.2 * scale
            NSBezierPath(ovalIn: NSRect(x: r.midX - d / 2, y: y - d / 2, width: d, height: d)).fill()
        }
    }

    /// The pin shown before a pinned tab's title; returns its width.
    @discardableResult
    static func pin(at origin: NSPoint, color: NSColor) -> CGFloat {
        guard let image = NSImage(systemSymbolName: "pin.fill", accessibilityDescription: "Pinned") else { return 0 }
        let symbol = image.withSymbolConfiguration(.init(pointSize: Theme.ui(9), weight: .regular)) ?? image
        let size = symbol.size
        let tinted = NSImage(size: size, flipped: false) { rect in
            symbol.draw(in: rect)
            color.set()
            rect.fill(using: .sourceAtop)
            return true
        }
        tinted.draw(in: NSRect(x: origin.x, y: origin.y - size.height / 2, width: size.width, height: size.height))
        return size.width
    }

    /// A small rounded button background (hovered close or menu button).
    static func hoverBackground(_ r: NSRect) {
        Theme.current.tabActive.setFill()
        NSBezierPath(roundedRect: r, xRadius: 4, yRadius: 4).fill()
    }
}
