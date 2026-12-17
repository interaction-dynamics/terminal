import AppKit

/// Reads the files of a drag (specs/04-smart-input.md, "Dropping files"):
/// real files, and files the other app only writes once they are dropped.
enum FileDrop {
    static let types: [NSPasteboard.PasteboardType] =
        [.fileURL] + NSFilePromiseReceiver.readableDraggedTypes.map { NSPasteboard.PasteboardType($0) }

    /// Where promised and short-lived files go; macOS empties its temporary directory.
    static let folder = FileManager.default.temporaryDirectory.appendingPathComponent("zeph-drops", isDirectory: true)
    /// Folder of files macOS may delete after the drop (the floating screenshot thumbnail).
    private static let shortLivedFolder = "TemporaryItems"

    private static let filesOnly: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
    private static let queue: OperationQueue = {
        let q = OperationQueue()
        q.maxConcurrentOperationCount = 1
        q.qualityOfService = .userInitiated
        return q
    }()

    static func canRead(_ pasteboard: NSPasteboard) -> Bool {
        pasteboard.canReadObject(forClasses: [NSURL.self], options: filesOnly)
            || pasteboard.canReadObject(forClasses: [NSFilePromiseReceiver.self], options: nil)
    }

    /// Hands over the dropped paths, on the main thread: at once for real
    /// files, when the other app has written them for promised ones.
    /// Returns false when the drag holds no file.
    static func read(_ pasteboard: NSPasteboard, deliver: @escaping ([String]) -> Void) -> Bool {
        if let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: filesOnly) as? [URL], !urls.isEmpty {
            deliver(urls.map { keep($0).path })
            return true
        }
        guard let promises = pasteboard.readObjects(forClasses: [NSFilePromiseReceiver.self], options: nil) as? [NSFilePromiseReceiver],
              !promises.isEmpty, let destination = newFolder() else { return false }
        // Each promise calls back once per file, in any order: keep the drag's order.
        var paths = [String?](repeating: nil, count: promises.count)
        var answered = Set<Int>()
        for (i, promise) in promises.enumerated() {
            promise.receivePromisedFiles(atDestination: destination, options: [:], operationQueue: queue) { url, error in
                DispatchQueue.main.async {
                    guard answered.insert(i).inserted else { return }
                    if let error {
                        Debug.log("dropped file not received: \(error)")
                    } else {
                        paths[i] = url.path
                    }
                    guard answered.count == promises.count else { return }
                    let received = paths.compactMap { $0 }
                    if received.isEmpty { NSSound.beep() } else { deliver(received) }
                }
            }
        }
        return true
    }

    /// Copies a file that may disappear right after the drop (a clone on APFS, so instant).
    private static func keep(_ url: URL) -> URL {
        guard url.pathComponents.contains(shortLivedFolder), let destination = newFolder() else { return url }
        let copy = destination.appendingPathComponent(url.lastPathComponent)
        do {
            try FileManager.default.copyItem(at: url, to: copy)
            return copy
        } catch {
            Debug.log("dropped file not copied: \(error)")
            return url
        }
    }

    /// One folder per drop, so files keep their names.
    private static func newFolder() -> URL? {
        let url = folder.appendingPathComponent(UUID().uuidString, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            return url
        } catch {
            Debug.log("no folder for dropped files: \(error)")
            return nil
        }
    }
}
