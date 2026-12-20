import FileDomain

let studio = try Location(volume: "Studio", folders: ["Design", "Spring", "Print"])
let fall = try studio.resolving("../../Fall/Print")
let backup = try Location(volume: "Archive", folders: studio.folders)
let entries = try [
    Entry(at: studio, name: "Cover.pdf"),
    Entry(at: fall, name: "Cover.pdf"),
    Entry(at: backup, name: "Cover.pdf"),
    Entry(at: studio, name: "Cover.png"),
    Entry(at: studio, name: ".settings.json"),
    Entry(at: studio, name: "Layouts.v2", kind: .directory)
]
for label in Entry.compactLabels(for: entries) { print(label) }
