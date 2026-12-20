// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SwiftFileDomain",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "FileDomain", targets: ["FileDomain"]),
        .executable(name: "file-labels", targets: ["Example"])
    ],
    targets: [
        .target(name: "FileDomain"),
        .executableTarget(name: "Example", dependencies: ["FileDomain"]),
        .testTarget(name: "FileDomainTests", dependencies: ["FileDomain"])
    ]
)
