public struct Entry: Hashable, Sendable {
    public enum Kind: Hashable, Sendable { case file, directory }
    public let location: Location
    public let name: String
    public let kind: Kind

    public init(at location: Location, name: String, kind: Kind = .file) throws {
        try validate(name)
        self.location = location
        self.name = name
        self.kind = kind
    }

    /// Keep dotfiles and directories intact. Only the final nonempty suffix is split.
    public var parts: (stem: String, suffix: String?) {
        guard kind == .file, !name.hasPrefix("."), let dot = name.lastIndex(of: "."),
              name.index(after: dot) != name.endIndex else { return (name, nil) }
        return (String(name[..<dot]), String(name[name.index(after: dot)...]))
    }

    public func displayName(showExtension: Bool = true) -> String {
        showExtension ? name : parts.stem
    }

    public var fullLabel: String { location.display() + " / " + name }

    /// Include enough trailing folders to distinguish identical filenames on one volume.
    /// Exact duplicates retain the same label. The input order is preserved.
    public static func compactLabels(for entries: [Entry]) -> [String] {
        let groups = Dictionary(grouping: entries) { [$0.location.volume, $0.name] }
        var labels: [Entry: String] = [:]
        for group in groups.values {
            // After sorting from the leaf up, a longest shared suffix always
            // occurs with an adjacent location. Compare only those neighbors.
            let locations = Set(group.map(\.location)).sorted {
                $0.folders.reversed().lexicographicallyPrecedes($1.folders.reversed())
            }
            var bases: [Location: String] = [:]
            for (i, location) in locations.enumerated() {
                var depth = 0
                for j in [i - 1, i + 1] where locations.indices.contains(j) {
                    let pairs = zip(location.folders.reversed(), locations[j].folders.reversed())
                    let common = pairs.prefix(while: { $0 == $1 }).count
                    depth = max(depth, common + 1)
                }
                bases[location] = depth == 0 ? location.volume : location.display(keepingLast: depth)
            }
            for entry in group {
                labels[entry] = (bases[entry.location] ?? entry.location.volume) + " / " + entry.name
            }
        }
        return entries.map { labels[$0] ?? $0.fullLabel }
    }
}
