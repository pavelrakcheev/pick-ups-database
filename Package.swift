// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "PVZManager",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "PVZManager", targets: ["PVZManager"])
    ],
    targets: [
        .executableTarget(name: "PVZManager"),
        .testTarget(name: "PVZManagerTests", dependencies: ["PVZManager"])
    ]
)
