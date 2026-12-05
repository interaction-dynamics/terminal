import Foundation

/// The app was called "Terminal" until 0.1.x. On the first launch as Zeph, carry
/// over what the old name left behind, so nothing is lost: the config file, the
/// history database and the preferences (onboarding done, last update check).
/// Each piece moves only when Zeph has none of its own yet.
enum RenameMigration {
    static let oldBundleID = "io.interaction-dynamics.terminal"

    static func run() {
        let fm = FileManager.default

        let configDir = AppConfig.fileURL.deletingLastPathComponent()
        let oldConfigDir = configDir.deletingLastPathComponent().appendingPathComponent("terminal", isDirectory: true)
        move(oldConfigDir, to: configDir, fm)

        let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        move(support.appendingPathComponent("Terminal", isDirectory: true),
             to: support.appendingPathComponent("Zeph", isDirectory: true), fm)

        let defaults = UserDefaults.standard
        if let bundleID = Bundle.main.bundleIdentifier, bundleID != oldBundleID,
           defaults.persistentDomain(forName: bundleID)?.isEmpty ?? true,
           let old = defaults.persistentDomain(forName: oldBundleID), !old.isEmpty {
            defaults.setPersistentDomain(old, forName: bundleID)
        }
    }

    private static func move(_ old: URL, to new: URL, _ fm: FileManager) {
        guard fm.fileExists(atPath: old.path), !fm.fileExists(atPath: new.path) else { return }
        try? fm.createDirectory(at: new.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? fm.moveItem(at: old, to: new)
    }
}
