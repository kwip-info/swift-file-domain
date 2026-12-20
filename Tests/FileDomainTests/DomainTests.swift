import FileDomain
import Testing

@Test func volumeBoundary() throws {
    let root = try Location(volume: "Studio")
    #expect(root.parent == nil)
    #expect(throws: LabelError.aboveRoot) { try root.resolving("A/../..") }
    #expect(throws: LabelError.absolutePath) { try root.resolving("/A") }
}

@Test func pathRoundTrip() throws {
    let start = try Location(volume: "Studio", folders: ["Projects", "A"])
    let result = try start.resolving("../B//./Drafts/")
    #expect(result.folders == ["Projects", "B", "Drafts"])
    #expect(result.parent == (try start.resolving("../B")))
    #expect(start.display() == "Studio / Projects / A")
}

@Test func breadcrumbs() throws {
    let folder = try Location(volume: "Drive", folders: ["A", "A", "B"])
    #expect(folder.breadcrumbs.map(\.title) == ["Drive", "A", "A", "B"])
    #expect(folder.breadcrumbs[2] == folder.parent)
    #expect(folder.display(keepingLast: 1) == "Drive / … / B")
    #expect(folder.display(keepingLast: 0) == "Drive / …")
}

@Test func extensions() throws {
    let root = try Location(volume: "Drive")
    let file = try Entry(at: root, name: "notes.tar.GZ")
    #expect(file.parts.suffix == "GZ")
    #expect(file.displayName(showExtension: false) == "notes.tar")
    #expect(file.displayName() == "notes.tar.GZ")
    for name in [".gitignore", ".env.local", "folder.", "README"] {
        let e = try Entry(at: root, name: name)
        #expect(e.parts.suffix == nil)
        #expect(e.displayName(showExtension: false) == name)
    }
    let folder = try Entry(at: root, name: "Drafts.v2", kind: .directory)
    #expect(folder.parts.suffix == nil)
}

@Test func invalidNames() throws {
    let root = try Location(volume: "A")
    for name in [".", "..", "", "a/b", "a\0b", "a/\u{301}b"] {
        #expect(throws: LabelError.invalidComponent) { try Entry(at: root, name: name) }
        #expect(throws: LabelError.invalidComponent) { try Location(volume: name) }
    }
}

@Test func duplicateFilenames() throws {
    let drive = try Location(volume: "A")
    let paths = try ["Work/One/Art", "Work/Two/Art", "Art", ""].map { try drive.resolving($0) }
    let items = try paths.map { try Entry(at: $0, name: "a.pdf") }
    let labels = Entry.compactLabels(for: items)
    #expect(labels == ["A / … / One / Art / a.pdf", "A / … / Two / Art / a.pdf",
                       "A / Art / a.pdf", "A / a.pdf"])
    #expect(Entry.compactLabels(for: items.reversed()) == Array(labels.reversed()))
}

@Test func distinctDrives() throws {
    let a = try Entry(at: Location(volume: "Studio", folders: ["A"]), name: "Cover.pdf")
    let b = try Entry(at: Location(volume: "Archive", folders: ["A"]), name: "Cover.pdf")
    #expect(Entry.compactLabels(for: [a, b, a]) == ["Studio / Cover.pdf", "Archive / Cover.pdf", "Studio / Cover.pdf"])
    #expect(a.fullLabel == "Studio / A / Cover.pdf")
}

@Test func literalUnicode() throws {
    let folder = try Location(volume: "資料").resolving("Été/🌱")
    let item = try Entry(at: folder, name: "résumé.表")
    #expect(item.parts.suffix == "表")
    #expect(item.fullLabel == "資料 / Été / 🌱 / résumé.表")
}

@Test func manyRepeatedNames() throws {
    let drive = try Location(volume: "Studio")
    let entries = try (0..<1_000).map { i in
        try Entry(at: drive.resolving("Projects/Set-\(i)/Print"), name: "Cover.pdf")
    }
    let labels = Entry.compactLabels(for: entries)
    #expect(Set(labels).count == entries.count)
    #expect(labels[300] == "Studio / … / Set-300 / Print / Cover.pdf")
}
