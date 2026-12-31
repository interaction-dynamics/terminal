import AppKit

/// Renders a release's Markdown notes for the Check for Updates… alert
/// (specs/10-updates.md). Foundation parses the Markdown; this turns its
/// blocks into headings, lists and paragraphs AppKit can draw.
enum ReleaseNotes {
    /// Look of the notes. Tune here.
    enum Tuning {
        static let width: CGFloat = 420
        static let maxHeight: CGFloat = 260
        static let inset = NSSize(width: 6, height: 8)
        static let fontSize: CGFloat = 12
        static let headingSize: CGFloat = 14
        static let codeSize: CGFloat = 11
        static let listIndent: CGFloat = 20
        static let lineSpacing: CGFloat = 2
        static let itemSpacing: CGFloat = 4
        static let blockSpacing: CGFloat = 8
        static let headingSpacing: CGFloat = 14
    }

    /// The notes as styled text; the Markdown itself if it can't be parsed.
    static func render(_ markdown: String) -> NSAttributedString {
        let source = markdown.trimmingCharacters(in: .whitespacesAndNewlines)
        let out = NSMutableAttributedString()
        guard let parsed = try? AttributedString(markdown: source, options: .init(interpretedSyntax: .full)) else {
            return NSAttributedString(string: source, attributes: [
                .font: NSFont.systemFont(ofSize: Tuning.fontSize), .foregroundColor: NSColor.labelColor,
            ])
        }

        var block: Int?                // the paragraph, heading… being written
        var markedItems = Set<Int>()   // list items whose bullet or number is written
        var style = NSParagraphStyle.default
        for run in parsed.runs {
            // Innermost first: [paragraph, listItem, orderedList, …].
            let parts = run.presentationIntent?.components ?? []
            let heading = parts.contains { if case .header = $0.kind { return true }; return false }
            let codeBlock = parts.contains { if case .codeBlock = $0.kind { return true }; return false }

            if out.length == 0 || parts.first?.identity != block {
                block = parts.first?.identity
                let item = parts.firstIndex { if case .listItem = $0.kind { return true }; return false }
                let isNewItem = item.map { !markedItems.contains(parts[$0].identity) } ?? false
                let depth = parts.filter { $0.kind == .orderedList || $0.kind == .unorderedList }.count
                let spacing = heading ? Tuning.headingSpacing : isNewItem ? Tuning.itemSpacing : Tuning.blockSpacing
                style = paragraphStyle(depth: depth, marker: isNewItem, spacingBefore: out.length == 0 ? 0 : spacing)
                if out.length > 0 { out.append(NSAttributedString(string: "\n")) }
                if let item, isNewItem {
                    markedItems.insert(parts[item].identity)
                    out.append(NSAttributedString(string: marker(parts, item: item) + "\t", attributes: [
                        .font: NSFont.systemFont(ofSize: Tuning.fontSize),
                        .foregroundColor: NSColor.secondaryLabelColor,
                        .paragraphStyle: style,
                    ]))
                }
            }

            var text = String(parsed[run.range].characters)
            let inline = run.inlinePresentationIntent ?? []
            if inline.contains(.lineBreak) { text = "\u{2028}" }   // same paragraph, next line
            if codeBlock {
                text = text.trimmingCharacters(in: .newlines).replacingOccurrences(of: "\n", with: "\u{2028}")
            }
            var attributes: [NSAttributedString.Key: Any] = [
                .font: font(heading: heading, code: codeBlock || inline.contains(.code),
                            bold: inline.contains(.stronglyEmphasized), italic: inline.contains(.emphasized)),
                .foregroundColor: NSColor.labelColor,
                .paragraphStyle: style,
            ]
            if inline.contains(.strikethrough) { attributes[.strikethroughStyle] = NSUnderlineStyle.single.rawValue }
            // Only web links open: the notes come from the network.
            if let link = run.link, ["http", "https"].contains(link.scheme?.lowercased() ?? "") { attributes[.link] = link }
            out.append(NSAttributedString(string: text, attributes: attributes))
        }
        return out
    }

    /// The notes in a read-only box as tall as they are, up to `maxHeight`, then scrolling.
    static func view(_ notes: NSAttributedString) -> NSView {
        let scroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: Tuning.width, height: Tuning.maxHeight))
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.borderType = .noBorder
        scroll.drawsBackground = false

        let text = NSTextView(frame: NSRect(origin: .zero, size: scroll.contentSize))
        text.isEditable = false
        text.isSelectable = true
        text.drawsBackground = false
        text.textContainerInset = Tuning.inset
        text.isVerticallyResizable = true
        text.autoresizingMask = [.width]
        text.textContainer?.widthTracksTextView = true
        text.textStorage?.setAttributedString(notes)
        scroll.documentView = text

        if let layout = text.layoutManager, let container = text.textContainer {
            layout.ensureLayout(for: container)
            let height = ceil(layout.usedRect(for: container).height) + Tuning.inset.height * 2
            text.setFrameSize(NSSize(width: scroll.contentSize.width, height: height))
            scroll.setFrameSize(NSSize(width: Tuning.width, height: min(height, Tuning.maxHeight)))
        }
        return scroll
    }

    private static func marker(_ parts: [PresentationIntent.IntentType], item: Int) -> String {
        // The list an item belongs to comes right after it.
        guard case .listItem(let ordinal) = parts[item].kind, item + 1 < parts.count,
              parts[item + 1].kind == .orderedList else { return "•" }
        return "\(ordinal)."
    }

    private static func paragraphStyle(depth: Int, marker: Bool, spacingBefore: CGFloat) -> NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        let indent = CGFloat(depth) * Tuning.listIndent
        style.headIndent = indent
        style.firstLineHeadIndent = marker ? indent - Tuning.listIndent : indent
        style.tabStops = [NSTextTab(textAlignment: .left, location: indent)]
        style.lineSpacing = Tuning.lineSpacing
        style.paragraphSpacingBefore = spacingBefore
        return style
    }

    private static func font(heading: Bool, code: Bool, bold: Bool, italic: Bool) -> NSFont {
        let weight: NSFont.Weight = heading || bold ? .semibold : .regular
        let font = code
            ? NSFont.monospacedSystemFont(ofSize: heading ? Tuning.headingSize : Tuning.codeSize, weight: weight)
            : NSFont.systemFont(ofSize: heading ? Tuning.headingSize : Tuning.fontSize, weight: weight)
        return italic ? NSFontManager.shared.convert(font, toHaveTrait: .italicFontMask) : font
    }
}
