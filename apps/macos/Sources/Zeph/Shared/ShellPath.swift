import Foundation

/// Writes file names the way a shell reads them back as one word.
enum ShellPath {
    private static let special = Set(" '\"()&;|<>$`\\!*?[]{}#~^")

    static func escape(_ path: String) -> String {
        // A backslash can't escape a newline or an escape code: spell them out.
        if path.unicodeScalars.contains(where: { $0.properties.generalCategory == .control }) { return ansiQuoted(path) }
        var s = ""
        for c in path {
            if special.contains(c) { s.append("\\") }
            s.append(c)
        }
        return s
    }

    /// `$'…'`, with control characters as octal codes.
    private static func ansiQuoted(_ path: String) -> String {
        var s = "$'"
        for u in path.unicodeScalars {
            if u.properties.generalCategory == .control {
                for byte in String(u).utf8 { s += "\\" + String(format: "%03o", Int(byte)) }
            } else {
                if u == "'" || u == "\\" { s += "\\" }
                s.unicodeScalars.append(u)
            }
        }
        return s + "'"
    }
}
