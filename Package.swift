// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "StorageBar",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "StorageBar"),
        .testTarget(name: "StorageBarTests", dependencies: ["StorageBar"])
    ]
)
