// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "OpenSkydive",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "OpenSkydive"),
        .testTarget(name: "OpenSkydiveTests", dependencies: ["OpenSkydive"])
    ]
)
