[![KWIP · SimpliFile · A drive-first file browser for Mac](docs/simplifile.png)](https://kwip.info/work/simplifile/)

# Swift File Domain

**Three files are named `Cover.pdf`. Which one are you opening?**

This Swift package turns a list of file and folder names into readable labels. It keeps the drive and filename visible, then reveals enough parent folders to distinguish repeated names. It also builds breadcrumbs and separates filename extensions for display.

I built this standalone example around a design question from SimpliFile. The package works on strings supplied by the caller. Its example uses fictional drives and has no filesystem or application dependencies.

[SimpliFile on kwip.info](https://kwip.info/work/simplifile/) · [Trevor Ewert on LinkedIn](https://www.linkedin.com/in/trevor-ewert/) · [MIT license](LICENSE)

## Run the example

Use Swift 6.0 or newer. Tested with Apple Swift 6.1.2 on macOS. The package declares macOS 13 as its minimum Mac deployment target.

```sh
git clone https://github.com/kwip-info/swift-file-domain.git
cd swift-file-domain
swift test
swift run file-labels
```

The [example](Sources/Example/main.swift) prints these six labels in the original input order.

```text
Studio / … / Spring / Print / Cover.pdf
Studio / … / Fall / Print / Cover.pdf
Archive / Cover.pdf
Studio / Cover.png
Studio / .settings.json
Studio / Layouts.v2
```

The first two files are both in a folder named Print on the Studio drive. The season distinguishes them. The third copy is on Archive, so the drive alone provides enough context.

## Use the library

In Xcode, add the repository as a Swift package dependency and link the `FileDomain` product. For a SwiftPM package, add `.package(url: "https://github.com/kwip-info/swift-file-domain.git", branch: "main")` to its dependencies and `.product(name: "FileDomain", package: "swift-file-domain")` to the consuming target. Pin a reviewed revision for reproducible builds.

```swift
import FileDomain

let root = try Location(volume: "Studio")
let folder = try root.resolving("Design/Spring/Print")
let item = try Entry(at: folder, name: "Cover.final.pdf")

print(folder.breadcrumbs.map(\.title))     // ["Studio", "Design", "Spring", "Print"]
print(folder.display(keepingLast: 1))     // Studio / … / Print
print(item.displayName(showExtension: false))  // Cover.final
print(item.fullLabel)                     // Studio / Design / Spring / Print / Cover.final.pdf
```

Each breadcrumb is a complete [Location](Sources/FileDomain/Location.swift). A UI can navigate to the selected value even if two folders in the chain have identical titles. The drive root has no parent. Relative paths accept repeated separators, `.` and `..`. Moving above the root or passing an absolute path throws an error.

## How labels stay distinct

[Entry.compactLabels](Sources/FileDomain/Entry.swift) groups entries by volume label and full filename. Within a group it sorts distinct folder paths from the leaf toward the root. Paths sharing the longest suffix are adjacent, so each location only needs to inspect its two neighbors. It keeps one additional folder when available. Exact duplicates share a label. For a fixed path depth, sorting takes O(n log n) comparisons even if all filenames match.

| Input | Kind | Display with extension hidden | Suffix |
| --- | --- | --- | --- |
| `notes.tar.GZ` | File | `notes.tar` | `GZ` |
| `.env.local` | File | `.env.local` | None |
| `Drafts.v2` | Folder | `Drafts.v2` | None |
| `README` | File | `README` | None |
| `notes.` | File | `notes.` | None |

## Boundaries

Use unique volume labels for drives you want to distinguish. Comparisons use Swift string equality, including case sensitivity and canonical Unicode equivalence. The extension helper uses the final dot and keeps dotfiles intact. The caller supplies the entry kind.

Treat the output as display text. Keep actual file identities, permission checks, symlink resolution and file operations in the host application. Labels omit context and may change when the comparison set changes. Never use them to open a file or authorize access.

[Tests](Tests/FileDomainTests/DomainTests.swift) cover root boundaries, relative paths, repeated folder names, dotfiles, Unicode, different drives and 1,000 identically named files.

Copyright © 2026 KWIP LLC. Released under the [MIT license](LICENSE).
