// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "PVZManager",
    platforms: [.macOS(.v26)],
    products: [
        .executable(name: "PVZManager", targets: ["PVZManager"])
    ],
    targets: [
        .executableTarget(name: "PVZManager"),
        .testTarget(name: "PVZManagerTests", dependencies: ["PVZManager"])
    ]
)
