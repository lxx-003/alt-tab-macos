import Foundation

/// Display-only rewrite of VS Code / Cursor window titles so the workspace comes first.
/// Raw AX titles stay untouched (search storage, exceptions, CLI); only the switcher label uses this.
enum WindowTitleDisplay {
    private static let editorBundleIds: Set<String> = [
        "com.microsoft.VSCode",
        "com.microsoft.VSCodeInsiders",
        "com.todesktop.230313mzl4w4u92",
    ]
    private static let separator = " - "

    static func displayTitle(_ title: String, bundleIdentifier: String?) -> String {
        guard applies(to: bundleIdentifier), let reordered = reorder(title) else { return title }
        return reordered
    }

    /// Maps a Character index from the raw title into `displayTitle` coordinates (for search highlights).
    static func displayIndex(_ index: Int, title: String, bundleIdentifier: String?) -> Int {
        guard applies(to: bundleIdentifier), let map = indexMap(for: title),
              index >= 0, index < map.count else { return index }
        return map[index]
    }

    private static func applies(to bundleIdentifier: String?) -> Bool {
        guard let bundleIdentifier else { return false }
        return editorBundleIds.contains(bundleIdentifier)
    }

    private static func reorder(_ title: String) -> String? {
        let parts = title.components(separatedBy: separator)
        guard parts.count >= 2, parts.allSatisfy({ !$0.isEmpty }) else { return nil }
        var reordered = parts
        reordered.swapAt(0, 1)
        return reordered.joined(separator: separator)
    }

    private static func indexMap(for title: String) -> [Int]? {
        let parts = title.components(separatedBy: separator)
        guard parts.count >= 2, parts.allSatisfy({ !$0.isEmpty }) else { return nil }
        var reorderedParts = parts
        reorderedParts.swapAt(0, 1)
        let sepLen = separator.count
        let origStarts = partStarts(parts, sepLen: sepLen)
        let dispStarts = partStarts(reorderedParts, sepLen: sepLen)
        var map = [Int](repeating: 0, count: title.count)
        for oi in 0..<parts.count {
            let di = displayPartIndex(oi)
            let oStart = origStarts[oi]
            let dStart = dispStarts[di]
            for offset in 0..<parts[oi].count {
                map[oStart + offset] = dStart + offset
            }
        }
        for si in 0..<(parts.count - 1) {
            let oSepStart = origStarts[si] + parts[si].count
            let dSepStart = dispStarts[si] + reorderedParts[si].count
            for offset in 0..<sepLen {
                map[oSepStart + offset] = dSepStart + offset
            }
        }
        return map
    }

    private static func displayPartIndex(_ originalPart: Int) -> Int {
        if originalPart == 0 { return 1 }
        if originalPart == 1 { return 0 }
        return originalPart
    }

    private static func partStarts(_ parts: [String], sepLen: Int) -> [Int] {
        var starts = [Int]()
        var cursor = 0
        for (i, part) in parts.enumerated() {
            starts.append(cursor)
            cursor += part.count
            if i < parts.count - 1 { cursor += sepLen }
        }
        return starts
    }
}
