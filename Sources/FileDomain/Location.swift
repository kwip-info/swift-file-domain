/// Presentation values only. No filesystem access or permission decisions.
public enum LabelError: Error, Equatable {
    case invalidComponent, aboveRoot, absolutePath
}

func validate(_ name: String) throws {
    guard !name.isEmpty, name != ".", name != "..",
          !name.utf8.contains(47), !name.utf8.contains(0)
    else { throw LabelError.invalidComponent }
}

/// A volume and a sequence of directory names. The volume label is the display identity.
public struct Location: Hashable, Sendable {
    public let volume: String
    public private(set) var folders: [String]

    public init(volume: String, folders: [String] = []) throws {
        try validate(volume)
        try folders.forEach(validate)
        self.volume = volume
        self.folders = folders
    }

    public var parent: Location? {
        guard !folders.isEmpty else { return nil }
        var copy = self
        copy.folders.removeLast()
        return copy
    }

    /// Resolve a relative, slash-separated display path without touching a drive.
    public func resolving(_ relative: String) throws -> Location {
        guard relative.utf8.first != 47 else { throw LabelError.absolutePath }
        var result = self
        for part in relative.split(separator: "/") {
            switch part {
            case ".": continue
            case "..":
                guard !result.folders.isEmpty else { throw LabelError.aboveRoot }
                result.folders.removeLast()
            default:
                let name = String(part)
                try validate(name)
                result.folders.append(name)
            }
        }
        return result
    }

    /// Each breadcrumb carries a complete navigation target, even for repeated names.
    public var breadcrumbs: [Location] {
        var current = self
        current.folders.removeAll()
        var result = [current]
        for folder in folders {
            current.folders.append(folder)
            result.append(current)
        }
        return result
    }

    public var title: String { folders.last ?? volume }

    /// Preserve the drive and the requested number of trailing folders.
    public func display(keepingLast limit: Int = .max) -> String {
        let count = max(0, limit)
        let gap = folders.count > count ? ["…"] : []
        return ([volume] + gap + folders.suffix(count)).joined(separator: " / ")
    }
}
