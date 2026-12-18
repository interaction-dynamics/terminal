import AppKit

/// Tells whether Claude Code runs in a tab, from what the terminal already
/// reports: no polling, no process lookup (specs/02-look.md).
struct ClaudeCodeDetector {
    /// Starts Claude Code's title while it waits for the user ("✳ Fix the login").
    private static let idleMark: Character = "✳"
    /// Start its title while it works. Other programs use spinners too, so one
    /// only keeps the icon on. Braille frames come from older versions.
    private static func isSpinner(_ c: Character) -> Bool {
        guard let v = c.unicodeScalars.first?.value else { return false }
        return (0x25D0...0x25D3).contains(v) || (0x2800...0x28FF).contains(v)
    }

    private var fromTitle = false
    private var fromCommand = false

    var isRunning: Bool { fromTitle || fromCommand }

    mutating func titleChanged(_ title: String) {
        guard let first = title.first else { fromTitle = false; return }
        // The mark may carry an emoji variation selector.
        if first.unicodeScalars.first == Self.idleMark.unicodeScalars.first {
            fromTitle = true
        } else if !Self.isSpinner(first) {
            fromTitle = false
        }
    }

    mutating func commandStarted(_ command: String) {
        fromTitle = false
        fromCommand = Self.launchesClaudeCode(command)
    }

    /// The shell is back at its prompt.
    mutating func commandEnded() {
        fromTitle = false
        fromCommand = false
    }

    /// Claude Code's title without its mark or spinner, which the icon
    /// replaces; any other title unchanged.
    func name(fromTitle title: String) -> String {
        guard fromTitle, let space = title.firstIndex(of: " ") else { return title }
        return String(title[title.index(after: space)...])
    }

    /// Whether a command line starts Claude Code by name. Aliases and scripts
    /// are caught by the title instead.
    static func launchesClaudeCode(_ command: String) -> Bool {
        let separators = CharacterSet(charactersIn: ";&|\n")
        return command.components(separatedBy: separators).contains { part in
            let words = part.split(whereSeparator: \.isWhitespace)
            // Skip variables set for the command (`FOO=1 claude`).
            guard let program = words.first(where: { !$0.contains("=") }) else { return false }
            return program.split(separator: "/").last == "claude"
        }
    }
}

extension TabGlyph {
    private static let sparkColor = NSColor(srgbRed: 0.85, green: 0.47, blue: 0.34, alpha: 1)
    private static let sparkSize: CGFloat = 11
    private static let sparkStroke: CGFloat = 1.5
    private static let sparkSpokes = 4

    /// The spark shown before the title of a tab running Claude Code, its left
    /// edge at `origin.x` and centred on `origin.y`; returns its width.
    @discardableResult
    static func claudeCode(at origin: NSPoint) -> CGFloat {
        let size = Theme.ui(sparkSize), stroke = Theme.ui(sparkStroke)
        let radius = (size - stroke) / 2
        let center = NSPoint(x: origin.x + size / 2, y: origin.y)
        let p = NSBezierPath()
        for k in 0..<sparkSpokes {
            let angle = CGFloat(k) * .pi / CGFloat(sparkSpokes)
            let dx = cos(angle) * radius, dy = sin(angle) * radius
            p.move(to: NSPoint(x: center.x - dx, y: center.y - dy))
            p.line(to: NSPoint(x: center.x + dx, y: center.y + dy))
        }
        p.lineWidth = stroke
        p.lineCapStyle = .round
        sparkColor.setStroke()
        p.stroke()
        return size
    }
}
