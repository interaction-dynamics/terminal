import CryptoKit
import AppKit
import XCTest
@testable import Zeph

final class ConfigTests: XCTestCase {
    func testAppKeysAndPassthrough() {
        let c = AppConfig.parse("""
        # comment
        hotkey = cmd+`
        hotkey-height = 60%
        hotkey-position = bottom
        hotkey-autohide = false
        font-size = 16
        theme = "Catppuccin Mocha"
        keybind = cmd+t=new_tab
        """)
        XCTAssertEqual(c.hotkey, "cmd+`")
        XCTAssertEqual(c.hotkeyHeight, .percent(0.6))
        XCTAssertEqual(c.hotkeyPosition, .bottom)
        XCTAssertFalse(c.hotkeyAutohide)
        XCTAssertEqual(c.ghosttyLines, ["font-size = 16", "theme = \"Catppuccin Mocha\""])
        // Forced lines come last so they always win.
        XCTAssertTrue(c.ghosttyConfigText(dark: true).hasSuffix("keybind = super+end=scroll_to_bottom\n"))
        XCTAssertEqual(c.theme, "Catppuccin Mocha")
        XCTAssertTrue(c.ghosttyConfigText(dark: true).contains("theme = Catppuccin Mocha\n"))
        XCTAssertEqual(AppConfig.resolveTheme("Catppuccin Mocha", dark: true), "Catppuccin Mocha")
        XCTAssertEqual(AppConfig.resolveTheme("dark:Nord", dark: false), "Nord")
    }

    func testThemesAndTabs() {
        // Default: midnight, tabs on the left.
        let d = AppConfig.parse("")
        XCTAssertEqual(d.theme, "midnight")
        XCTAssertEqual(d.tabsPosition, .left)
        XCTAssertTrue(d.ghosttyConfigText(dark: false).contains("background = 0e0e0e\n"))
        // Conditional themes are resolved by the app, never passed to libghostty.
        let auto = AppConfig.parse("theme = auto")
        XCTAssertTrue(auto.ghosttyConfigText(dark: false).contains("theme = GitHub Light Default\n"))
        XCTAssertTrue(auto.ghosttyConfigText(dark: true).contains("background = 0e0e0e\n"))
        let split = AppConfig.parse("theme = light:paper,dark:frost")
        XCTAssertTrue(split.ghosttyConfigText(dark: true).contains("theme = Nord\n"))
        XCTAssertFalse(split.ghosttyConfigText(dark: false).contains("light:"))
        // The user's colours come after the theme's, so they win.
        let custom = AppConfig.parse("background = 000000")
        let text = custom.ghosttyConfigText(dark: true)
        XCTAssertLessThan(text.range(of: "background = 0e0e0e")!.lowerBound, text.range(of: "background = 000000")!.lowerBound)
        let t = AppConfig.parse("tabs-position = top\ntabs-width = 9999")
        XCTAssertEqual(t.tabsPosition, .top)
        XCTAssertEqual(t.tabsWidth, AppConfig.tabsWidthRange.upperBound)
    }

    func testInterfaceFontSize() {
        let d = AppConfig.parse("font-size = 18")
        XCTAssertEqual(d.uiFontSize, 12, "the terminal's font size leaves the interface alone")
        XCTAssertEqual(d.tabsWidth, 220)
        // Owned by the app: libghostty must not see the key.
        let c = AppConfig.parse("ui-font-size = 18")
        XCTAssertEqual(c.uiFontSize, 18)
        XCTAssertEqual(c.ghosttyLines, [])
        XCTAssertEqual(c.tabsWidth, 330, "the sidebar widens with its text")
        XCTAssertEqual(AppConfig.parse("ui-font-size = 18\ntabs-width = 200").tabsWidth, 200, "a chosen width is kept")
        XCTAssertEqual(AppConfig.parse("ui-font-size = 99").uiFontSize, AppConfig.uiFontSizeRange.upperBound)
        XCTAssertEqual(AppConfig.parse("ui-font-size = 1").uiFontSize, AppConfig.uiFontSizeRange.lowerBound)
        for bad in ["big", "nan", ""] { XCTAssertEqual(AppConfig.parse("ui-font-size = \(bad)").uiFontSize, 12) }
    }

    func testSuggestionsFollowTerminalFontSize() {
        let store = ConfigStore.shared
        defer { store.zoom(by: 0) }
        store.zoom(by: AppConfig.defaultFontSize - store.fontSize)
        XCTAssertEqual(Theme.termFont(11).pointSize, 11, "unchanged at the default size")
        XCTAssertEqual(SuggestionListView.rowHeight, 24)
        store.zoom(by: 12)
        XCTAssertEqual(Theme.termFont(11).pointSize, 22)
        XCTAssertEqual(SuggestionListView.rowHeight, 48)
        XCTAssertEqual(Theme.uiFont().pointSize, Theme.ui(12), "the interface keeps its own size")
    }

    func testSuggestionsPlacement() {
        let screen = NSRect(x: 0, y: 0, width: 1000, height: 800)
        func place(_ rows: Int, _ rowHeight: CGFloat, y: CGFloat, x: CGFloat = 100, width: CGFloat = 400) -> (frame: NSRect, visibleRows: Int) {
            SuggestionPopup.place(rowCount: rows, rowHeight: rowHeight, chrome: 10, width: width,
                                  anchor: NSRect(x: x, y: y, width: 1, height: 20), screen: screen)
        }
        let normal = place(50, 24, y: 100)
        XCTAssertEqual(normal.visibleRows, 10)
        XCTAssertEqual(normal.frame, NSRect(x: 92, y: 126, width: 400, height: 250))
        XCTAssertEqual(place(3, 24, y: 100).visibleRows, 3)
        XCTAssertEqual(place(50, 24, y: 700).frame.maxY, 694, "no room above: below")
        let large = place(50, 72, y: 100)
        XCTAssertLessThan(large.visibleRows, 10, "large text: fewer rows")
        XCTAssertTrue(screen.contains(large.frame))
        XCTAssertTrue(screen.contains(place(50, 24, y: 100, x: 900, width: 1200).frame))
    }

    func testShorterSuggestionsResetTheScroll() {
        let list = SuggestionListView(frame: NSRect(x: 0, y: 0, width: 300, height: 250))
        list.rows = (0..<50).map { .init(title: "command \($0)", detail: nil) }
        list.selected = 49
        list.scrollToSelection()
        XCTAssertEqual(list.firstVisible, 40)
        list.rows = [.init(title: "only one", detail: nil)]
        list.selected = 0
        list.scrollToSelection()
        XCTAssertEqual(list.firstVisible, 0)
    }

    func testUpdateKeepsOtherLines() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir.appendingPathComponent("zeph"), withIntermediateDirectories: true)
        setenv("XDG_CONFIG_HOME", dir.path, 1)
        defer { unsetenv("XDG_CONFIG_HOME"); try? FileManager.default.removeItem(at: dir) }
        try "# mine\ntheme = Nord\nfont-family = Iosevka\ntheme = frost\n".write(to: AppConfig.fileURL, atomically: true, encoding: .utf8)
        AppConfig.update("theme", to: "paper")
        AppConfig.update("tabs-position", to: "right")
        AppConfig.update("font-family", to: nil)
        XCTAssertEqual(try String(contentsOf: AppConfig.fileURL, encoding: .utf8), "# mine\ntheme = paper\ntabs-position = right\n")
    }

    func testHotkeyAndDock() {
        let d = AppConfig.parse("")
        XCTAssertTrue(d.hotkeyEnabled)
        XCTAssertEqual(d.dockIcon, .auto)
        let c = AppConfig.parse("hotkey-enabled = false\ndock-icon = never")
        XCTAssertFalse(c.hotkeyEnabled)
        XCTAssertEqual(c.dockIcon, .never)
        XCTAssertEqual(AppConfig.parse("dock-icon = sometimes").dockIcon, .auto)
    }

    func testShells() {
        XCTAssertEqual(AppConfig.parse("").shell, "")
        XCTAssertEqual(AppConfig.parse("shell = auto").shell, "")
        XCTAssertEqual(AppConfig.parse("shell = /bin/bash").shell, "/bin/bash")
        XCTAssertEqual(Shells.parse("# List of shells\n/bin/bash\n\n  /bin/zsh \nnot-a-path"), ["/bin/bash", "/bin/zsh"])
        XCTAssertEqual(Shells.resolved("/no/such/shell"), Shells.login)
        XCTAssertEqual(Shells.resolved("/bin/bash"), "/bin/bash")
        XCTAssertTrue(Shells.hasIntegration("/opt/homebrew/bin/zsh"))
        XCTAssertFalse(Shells.hasIntegration("/bin/bash"))
        XCTAssertTrue(Shells.available().contains("/bin/zsh"))
    }

    func testRecordedShortcuts() {
        // kVK_ANSI_Backslash = 42, kVK_ANSI_T = 17, kVK_Space = 49, kVK_F5 = 96
        XCTAssertEqual(HotKey.spec(keyCode: 42, character: "\\", modifiers: [.command, .shift]), "cmd+shift+backslash")
        XCTAssertEqual(HotKey.spec(keyCode: 17, character: "t", modifiers: [.control, .option]), "ctrl+option+t")
        XCTAssertEqual(HotKey.spec(keyCode: 49, character: " ", modifiers: [.option]), "option+space")
        XCTAssertEqual(HotKey.spec(keyCode: 96, character: "", modifiers: []), "f5")
        XCTAssertNil(HotKey.spec(keyCode: 17, character: "t", modifiers: []), "a bare letter would eat that letter")
        XCTAssertNil(HotKey.spec(keyCode: 17, character: "t", modifiers: [.shift]))
        XCTAssertEqual(HotKey.display("cmd+shift+backslash"), "⇧⌘\\")
        XCTAssertEqual(HotKey.display("option+space"), "⌥Space")
        XCTAssertEqual(HotKey.display("ctrl+cmd+t"), "⌃⌘T")
        // Every recorded spec parses back.
        for spec in ["cmd+shift+backslash", "ctrl+option+t", "option+space", "f5"] { XCTAssertNotNil(HotKey.parse(spec)) }
    }

    func testSizes() {
        XCTAssertEqual(AppConfig.Size("45%")?.resolve(in: 1000), 450)
        XCTAssertEqual(AppConfig.Size("300px")?.resolve(in: 1000), 300)
        XCTAssertEqual(AppConfig.Size("3000")?.resolve(in: 1000), 1000)
        XCTAssertNil(AppConfig.Size("tall"))
    }
}

final class HistoryTests: XCTestCase {
    func testPrivacyFilter() {
        XCTAssertFalse(HistoryStore.shouldSave(" secret command"))
        XCTAssertFalse(HistoryStore.shouldSave("export GITHUB_TOKEN=abc"))
        XCTAssertFalse(HistoryStore.shouldSave("curl -H 'Authorization: Bearer x' api"))
        XCTAssertFalse(HistoryStore.shouldSave("mysql --password=hunter2"))
        XCTAssertTrue(HistoryStore.shouldSave("git status"))
        XCTAssertTrue(HistoryStore.shouldSave("echo token"))
        XCTAssertFalse(HistoryStore.shouldSave("   "))
    }

    func testZshHistoryParsing() {
        let text = ": 1700000000:0;git status\n: 1700000001:0;echo one \\\ntwo\nls -la\n\n"
        XCTAssertEqual(HistoryStore.parseShellHistory(text), ["git status", "echo one \ntwo", "ls -la"])
    }
}

final class RankerTests: XCTestCase {
    private func stats(_ cmd: String, count: Int, dir: String? = nil, failures: Int = 0, age: Int64 = 0, prev: String? = nil) -> CommandStats {
        let s = CommandStats(command: cmd)
        s.count = count
        s.failures = failures
        s.lastUsed = Int64(Date().timeIntervalSince1970 * 1000) - age
        if let dir { s.dirs[dir] = count }
        if let prev { s.predecessors[prev] = count }
        return s
    }

    func testFolderBeatsFrequency() {
        let all = [
            "git push": stats("git push", count: 30),
            "git pull --rebase": stats("git pull --rebase", count: 3, dir: "/repo"),
        ]
        let ctx = RankContext(cwd: "/repo", gitRoot: nil, previousCommand: nil)
        XCTAssertEqual(Ranker.bestPrefixMatch("git p", in: all, ctx: ctx), "git pull --rebase")
    }

    func testFollowsPrevious() {
        let all = [
            "git commit -m wip": stats("git commit -m wip", count: 5),
            "git push": stats("git push", count: 2, prev: "git commit -m wip"),
            "git pull": stats("git pull", count: 4),
        ]
        let ctx = RankContext(cwd: "/x", gitRoot: nil, previousCommand: "git commit -m wip")
        XCTAssertEqual(Ranker.bestPrefixMatch("git pu", in: all, ctx: ctx), "git push")
    }

    func testFailedOnlyHidden() {
        let all = ["mkae build": stats("mkae build", count: 2, failures: 2)]
        XCTAssertNil(Ranker.bestPrefixMatch("mk", in: all, ctx: RankContext(cwd: "/", gitRoot: nil, previousCommand: nil)))
    }

    func testFuzzy() {
        XCTAssertNotNil(Ranker.fuzzyScore("gco", "git checkout"))
        XCTAssertNil(Ranker.fuzzyScore("xyz", "git checkout"))
        XCTAssertGreaterThan(Ranker.fuzzyScore("check", "git checkout")!, Ranker.fuzzyScore("gco", "git checkout")!)
    }

    func testIndexMatchesExactRanking() {
        let index = HistoryIndex()
        index.batch {
            for _ in 0..<30 { index.add("git push", cwd: "/x", repo: nil, failed: false, started: 1, previous: nil, imported: false) }
            for _ in 0..<3 { index.add("git pull --rebase", cwd: "/repo", repo: nil, failed: false, started: 1, previous: nil, imported: false) }
            index.add("mkae", cwd: "/repo", repo: nil, failed: true, started: 1, previous: nil, imported: false)
        }
        let ctx = RankContext(cwd: "/repo", gitRoot: nil, previousCommand: nil)
        XCTAssertEqual(index.bestMatch("git p", ctx: ctx), "git pull --rebase")
        XCTAssertNil(index.bestMatch("mk", ctx: ctx))
        index.add("git pull --rebase --autostash", cwd: "/x", repo: nil, failed: false, started: 2, previous: nil, imported: false)
        XCTAssertEqual(index.prefixMatches("git pull", limit: 5), ["git pull --rebase", "git pull --rebase --autostash"])
        XCTAssertEqual(index.recent.last, "git pull --rebase --autostash")
        index.remove("git pull --rebase")
        XCTAssertEqual(index.prefixMatches("git pull", limit: 5), ["git pull --rebase --autostash"])
    }

    func testGhostLookupIsFast() {
        let index = HistoryIndex()
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        index.batch {
            for i in 0..<200_000 {
                index.add("cmd\(i % 40_000) --flag \(i % 97)", cwd: i % 5 == 0 ? "/a" : "/b", repo: nil, failed: false,
                          started: now - Int64(i) * 60_000, previous: nil, imported: false)
            }
        }
        let ctx = RankContext(cwd: "/a", gitRoot: nil, previousCommand: nil)
        var start = Date()
        index.prepare(ctx)
        print("rank \(index.stats.count) distinct commands for a prompt: \(String(format: "%.1f", Date().timeIntervalSince(start) * 1000)) ms")
        // Short prefixes match most of the history: the worst case.
        for prefix in ["c", "cmd", "cmd1", "cmd1999", "cmd19999 --flag 1"] {
            start = Date()
            let best = index.bestMatch(prefix, ctx: ctx)
            let ms = Date().timeIntervalSince(start) * 1000
            XCTAssertNotNil(best, prefix)
            print("ghost lookup '\(prefix)' over 200k entries: \(String(format: "%.3f", ms)) ms")
            XCTAssertLessThan(ms, 5, "specs/06-performance.md budget")
        }
    }
}

final class CompletionTests: XCTestCase {
    func testWordContext() {
        let line = "git checkout ma"
        let ctx = WordContext.parse(line, cursor: line.endIndex)
        XCTAssertEqual(ctx.words, ["git", "checkout"])
        XCTAssertEqual(ctx.current, "ma")
        let piped = "cat a.txt | gr"
        let p = WordContext.parse(piped, cursor: piped.endIndex)
        XCTAssertEqual(p.words, [])
        XCTAssertEqual(p.current, "gr")
        let escaped = "ls My\\ Fo"
        XCTAssertEqual(WordContext.parse(escaped, cursor: escaped.endIndex).current, "My\\ Fo")
    }

    func testCommonPrefix() {
        XCTAssertEqual(TerminalContentController.commonPrefix(["src/", "spec/", "scripts/"]), "s")
        XCTAssertEqual(TerminalContentController.commonPrefix(["App/", "AppKit"]), "App")
    }

    func testHotKeyParse() {
        XCTAssertNotNil(HotKey.parse("option+space"))
        XCTAssertNotNil(HotKey.parse("cmd+shift+`"))
        XCTAssertNotNil(HotKey.parse("cmd+shift+backslash"))
        XCTAssertEqual(HotKey.parse("cmd+shift+backslash")?.0, HotKey.parse("cmd+shift+\\")?.0)
        XCTAssertNil(HotKey.parse("cmd+shift"))
    }
}

/// Runs the real zsh integration with a fake `ssh` that prints what it receives.
final class ShellIntegrationTests: XCTestCase {
    private var dir: URL!

    override func setUpWithError() throws {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir.appendingPathComponent("bin"), withIntermediateDirectories: true)
        let ssh = dir.appendingPathComponent("bin/ssh")
        try "#!/bin/sh\necho \"$TERM|$#|$*\"\nexit 7\n".write(to: ssh, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: ssh.path)
    }

    override func tearDown() { try? FileManager.default.removeItem(at: dir) }

    /// Output lines of `command` in an interactive zsh whose .zshrc is `zshrc`.
    private func zsh(_ command: String, term: String = "xterm-ghostty", zshrc: String = "") throws -> [String] {
        let rc = "PATH=${ZDOTDIR}/bin:$PATH\n" + zshrc + "\n"
        try rc.write(to: dir.appendingPathComponent(".zshrc"), atomically: true, encoding: .utf8)
        let integration = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/shell-integration/zsh")
        let process = Process(), out = Pipe()
        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = ["-i", "-c", command]
        process.environment = ["HOME": dir.path, "PATH": "/usr/bin:/bin", "TERM": term,
                               "ZDOTDIR": integration.path, "ZEPH_ZSH_ZDOTDIR": dir.path, "ZEPH_SMART_INPUT": "1"]
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = out
        process.standardError = FileHandle.nullDevice
        try process.run()
        let data = out.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return String(decoding: data, as: UTF8.self).split(separator: "\n").map(String.init)
    }

    func testSSHSendsAKnownTerminalType() throws {
        // Arguments and exit code pass through; the shell keeps its own TERM.
        XCTAssertEqual(try zsh("ssh -p 22 host 'a b'; echo $?; echo $TERM"),
                       ["xterm-256color|4|-p 22 host a b", "7", "xterm-ghostty"])
    }

    func testSSHKeepsTheUsersChoices() throws {
        XCTAssertEqual(try zsh("ssh host", term: "xterm-kitty"), ["xterm-kitty|1|host"])
        XCTAssertEqual(try zsh("ssh host", zshrc: "alias ssh='ssh -A'"), ["xterm-256color|2|-A host"])
        XCTAssertEqual(try zsh("ssh host", zshrc: "ssh() { echo mine }"), ["mine"])
    }
}

final class ClaudeCodeTests: XCTestCase {
    func testDetectsFromTitle() {
        var d = ClaudeCodeDetector()
        // Another program's spinner is not Claude Code.
        for title in ["◐ Building", "⠋ Installing", "~/code", "vim", ""] {
            d.titleChanged(title)
            XCTAssertFalse(d.isRunning, title)
        }
        // The titles Claude Code 2.1.330 sends: start, work, done, exit.
        for title in ["✳ Claude Code", "◐ Claude Code", "◑ Sleep command test", "✳ Sleep command test", "✳\u{FE0F} Emoji style"] {
            d.titleChanged(title)
            XCTAssertTrue(d.isRunning, title)
        }
        d.titleChanged("/Users/me/code")
        XCTAssertFalse(d.isRunning, "libghostty turns the cleared title into the folder")
        d.titleChanged("✳ Claude Code")
        d.titleChanged("")
        XCTAssertFalse(d.isRunning)
    }

    func testNameDropsTheMark() {
        var d = ClaudeCodeDetector()
        XCTAssertEqual(d.name(fromTitle: "vim notes"), "vim notes")
        d.titleChanged("✳ Fix the login")
        XCTAssertEqual(d.name(fromTitle: "✳ Fix the login"), "Fix the login")
        XCTAssertEqual(d.name(fromTitle: "◐ Fix the login"), "Fix the login")
        XCTAssertEqual(d.name(fromTitle: "✳"), "✳")
    }

    func testPromptEndsIt() {
        var d = ClaudeCodeDetector()
        d.commandStarted("claude --resume")
        d.titleChanged("✳ Claude Code")
        d.commandEnded()
        XCTAssertFalse(d.isRunning)
        d.commandStarted("ls")
        XCTAssertFalse(d.isRunning)
    }

    func testDetectsFromCommand() {
        for c in ["claude", "claude -p 'hi'", "~/.local/bin/claude", "FOO=1 claude", "cd app && claude", "git diff | claude -p review"] {
            XCTAssertTrue(ClaudeCodeDetector.launchesClaudeCode(c), c)
        }
        for c in ["", "echo claude", "cat claude.md", "claudette", "which claude", "cd ~/claude", "FOO=claude"] {
            XCTAssertFalse(ClaudeCodeDetector.launchesClaudeCode(c), c)
        }
    }
}

final class FileDropTests: XCTestCase {
    private var pasteboard: NSPasteboard!
    private var dir: URL!

    override func setUpWithError() throws {
        pasteboard = NSPasteboard.withUniqueName()
        dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }

    override func tearDown() {
        pasteboard.releaseGlobally()
        try? FileManager.default.removeItem(at: dir)
    }

    private func drop(_ urls: [URL]) -> [String]? {
        pasteboard.clearContents()
        pasteboard.writeObjects(urls as [NSURL])
        var paths: [String]?
        XCTAssertTrue(FileDrop.canRead(pasteboard))
        XCTAssertTrue(FileDrop.read(pasteboard) { paths = $0 })
        return paths
    }

    func testEscape() {
        XCTAssertEqual(ShellPath.escape("/tmp/a.png"), "/tmp/a.png")
        XCTAssertEqual(ShellPath.escape("/tmp/Screenshot 1 (2).png"), "/tmp/Screenshot\\ 1\\ \\(2\\).png")
        XCTAssertEqual(ShellPath.escape("/tmp/été's.png"), "/tmp/été\\'s.png")
        // Control characters never reach the shell or the program as such.
        XCTAssertEqual(ShellPath.escape("/tmp/a\nb'\u{1B}.png"), "$'/tmp/a\\012b\\'\\033.png'")
    }

    func testFilesKeepTheirPathAndOrder() {
        let urls = ["b.png", "a b.png"].map { dir.appendingPathComponent($0) }
        XCTAssertEqual(drop(urls), urls.map(\.path))
    }

    func testShortLivedFileIsCopied() throws {
        // Like the floating screenshot thumbnail's file.
        let source = dir.appendingPathComponent("TemporaryItems/NSIRD_screencaptureui_x/Screenshot 1.png")
        try FileManager.default.createDirectory(at: source.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("png".utf8).write(to: source)
        let path = try XCTUnwrap(drop([source])?.first)
        try FileManager.default.removeItem(at: source)
        defer { try? FileManager.default.removeItem(atPath: (path as NSString).deletingLastPathComponent) }
        XCTAssertTrue(path.hasPrefix(FileDrop.folder.path))
        XCTAssertTrue(path.hasSuffix("/Screenshot 1.png"))
        XCTAssertEqual(FileManager.default.contents(atPath: path), Data("png".utf8))
    }

    func testTextAndLinksAreNotFiles() {
        pasteboard.clearContents()
        pasteboard.writeObjects([NSURL(string: "https://example.com/a.png")!, "text" as NSString])
        XCTAssertFalse(FileDrop.canRead(pasteboard))
        XCTAssertFalse(FileDrop.read(pasteboard) { _ in XCTFail("no file") })
    }

    func testInsertWord() {
        let view = SmartTextView()
        view.insertWord("/tmp/a.png")
        XCTAssertEqual(view.string, "/tmp/a.png ")
        view.text = "claude"
        view.insertWord("/tmp/a.png")
        XCTAssertEqual(view.string, "claude /tmp/a.png ")
    }
}

final class TabDragTests: XCTestCase {
    private let slots = TabSlots(origin: 100, stride: 50)

    func testSmallMovesStayAClick() {
        var drag = TabDrag(id: "a", pointer: 120, edge: 100)
        drag.move(to: 120 + TabDrag.threshold - 1)
        XCTAssertFalse(drag.moving)
        drag.move(to: 120 + TabDrag.threshold)
        XCTAssertTrue(drag.moving)
        // Coming back to the start is still a drag.
        drag.move(to: 120)
        XCTAssertTrue(drag.moving)
    }

    func testTabTakesTheSlotItCoversMost() {
        // Taken 20 points into the first tab.
        var drag = TabDrag(id: "a", pointer: 120, edge: 100)
        drag.move(to: 144)
        XCTAssertEqual(drag.edge(in: 0...3, slots: slots), 124)
        XCTAssertEqual(drag.slot(in: 0...3, slots: slots), 0)
        drag.move(to: 146)
        XCTAssertEqual(drag.slot(in: 0...3, slots: slots), 1)
        drag.move(to: 221)
        XCTAssertEqual(drag.slot(in: 0...3, slots: slots), 2)
    }

    func testTabStaysInItsRange() {
        var drag = TabDrag(id: "a", pointer: 120, edge: 100)
        drag.move(to: 10_000)
        XCTAssertEqual(drag.slot(in: 0...2, slots: slots), 2)
        XCTAssertEqual(drag.edge(in: 0...2, slots: slots), slots.edge(2))
        drag.move(to: -10_000)
        XCTAssertEqual(drag.slot(in: 1...2, slots: slots), 1)
        XCTAssertEqual(drag.edge(in: 1...2, slots: slots), slots.edge(1))
    }

    func testPinnedTabsAndSettingsKeepTheirPlace() {
        func shell(_ id: String, pinned: Bool = false) -> TabBarView.Item {
            .init(id: id, label: id, active: false, bell: false, pinned: pinned, hasMenu: true)
        }
        let settings = TabBarView.Item(label: "Settings", active: false, bell: false, symbol: "gearshape")
        let items = [shell("a", pinned: true), shell("b", pinned: true), shell("c"), shell("d"), shell("e"), settings]
        XCTAssertEqual(TabDrag.range(of: 1, in: items), 0...1)
        XCTAssertEqual(TabDrag.range(of: 3, in: items), 2...4)
        XCTAssertNil(TabDrag.range(of: 5, in: items))
        XCTAssertNil(TabDrag.range(of: 6, in: items))
    }
}

final class UpdateTests: XCTestCase {
    func testVersionOrder() {
        XCTAssertTrue(Version.isNewer("0.10.0", than: "0.9.3"))
        XCTAssertTrue(Version.isNewer("1.0", than: "0.99.99"))
        XCTAssertTrue(Version.isNewer("0.2.1", than: "0.2"))
        XCTAssertFalse(Version.isNewer("0.2.0", than: "0.2.0"))
        XCTAssertFalse(Version.isNewer("0.2.0-beta", than: "0.2.0"))
        XCTAssertFalse(Version.isNewer("0.1.9", than: "0.2.0"))
    }

    func testReleaseCandidates() throws {
        // An installed candidate gets its own release or a later one, nothing older.
        XCTAssertTrue(Version.isNewer("0.1.11", than: "0.1.11-rc.1"))
        XCTAssertTrue(Version.isNewer("0.1.12", than: "0.1.11-rc.1"))
        XCTAssertFalse(Version.isNewer("0.1.10", than: "0.1.11-rc.1"))
        XCTAssertFalse(Version.isNewer("0.1.11-rc.1", than: "0.1.11-rc.1"))
        // A candidate is never offered: GitHub marks it as a pre-release, and it has no signature.
        func candidate(prerelease: Bool, signed: Bool) -> Data {
            let names = ["Zeph-0.1.11-rc.1.zip"] + (signed ? ["Zeph-0.1.11-rc.1.zip.sig"] : [])
            let assets = names.map { #"{"name": "\#($0)", "browser_download_url": "https://example.com/\#($0)"}"# }
            return Data(#"{"tag_name": "v0.1.11-rc.1", "prerelease": \#(prerelease), "assets": [\#(assets.joined(separator: ","))]}"#.utf8)
        }
        XCTAssertNil(try Release.parse(candidate(prerelease: true, signed: true)))
        XCTAssertNil(try Release.parse(candidate(prerelease: false, signed: false)))
    }

    func testParseRelease() throws {
        let json = """
        {"tag_name": "v0.3.0", "body": "Notes", "draft": false, "prerelease": false, "assets": [
          {"name": "Zeph-0.3.0.zip", "browser_download_url": "https://example.com/a.zip"},
          {"name": "Zeph-0.3.0.zip.sig", "browser_download_url": "https://example.com/a.zip.sig"}
        ]}
        """
        let r = try XCTUnwrap(Release.parse(Data(json.utf8)))
        XCTAssertEqual(r.version, "0.3.0")
        XCTAssertEqual(r.zipURL.absoluteString, "https://example.com/a.zip")
        XCTAssertEqual(r.signatureURL.absoluteString, "https://example.com/a.zip.sig")
        // No signature asset: nothing to install.
        XCTAssertNil(try Release.parse(Data(#"{"tag_name": "v0.3.0", "assets": [{"name": "Zeph-0.3.0.zip", "browser_download_url": "https://x/y"}]}"#.utf8)))
    }

    func testReleaseNotesRenderMarkdown() {
        let notes = ReleaseNotes.render("""
        Built from `master`.

        ## Install

        1. Download **Zeph.zip**.
        2. Either:
           - Click **Done**; or
           - Run `xattr`.

           Then open it.

        * a change in https://example.com/pull/1
        """)
        XCTAssertEqual(notes.string, """
        Built from master.
        Install
        1.\tDownload Zeph.zip.
        2.\tEither:
        •\tClick Done; or
        •\tRun xattr.
        Then open it.
        •\ta change in https://example.com/pull/1
        """)
        func attributes(_ word: String) -> [NSAttributedString.Key: Any] {
            notes.attributes(at: (notes.string as NSString).range(of: word).location, effectiveRange: nil)
        }
        XCTAssertTrue((attributes("master")[.font] as? NSFont)?.isFixedPitch ?? false)
        XCTAssertEqual((attributes("Install")[.font] as? NSFont)?.pointSize, ReleaseNotes.Tuning.headingSize)
        XCTAssertNotEqual(attributes("Zeph.zip")[.font] as? NSFont, attributes("Download")[.font] as? NSFont)
        XCTAssertEqual(attributes("https")[.link] as? URL, URL(string: "https://example.com/pull/1"))
        XCTAssertEqual((attributes("Click")[.paragraphStyle] as? NSParagraphStyle)?.headIndent, ReleaseNotes.Tuning.listIndent * 2)
    }

    func testReleaseNotesOpenOnlyWebLinks() {
        let notes = ReleaseNotes.render("[a](file:///etc/passwd) [b](https://example.com)")
        XCTAssertNil(notes.attribute(.link, at: 0, effectiveRange: nil))
        XCTAssertNotNil(notes.attribute(.link, at: 2, effectiveRange: nil))
        XCTAssertEqual(ReleaseNotes.render(" \n").length, 0)
    }

    func testSignature() {
        let key = Curve25519.Signing.PrivateKey()
        let data = Data("release zip".utf8)
        let sig = try! key.signature(for: data).base64EncodedString()
        let pub = Updater.publicKey(base64: key.publicKey.rawRepresentation.base64EncodedString())!
        XCTAssertTrue(Updater.verify(data, signatureBase64: sig, key: pub))
        XCTAssertFalse(Updater.verify(Data("tampered".utf8), signatureBase64: sig, key: pub))
        XCTAssertFalse(Updater.verify(data, signatureBase64: "not base64!", key: pub))
    }
}
