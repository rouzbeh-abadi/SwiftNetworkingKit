// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "SwiftNetworkingKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .tvOS(.v15),
        .watchOS(.v8)
    ],
    products: [
        .library(
            name: "SwiftNetworkingKit",
            targets: ["SwiftNetworkingKit"]
        )
    ],
    targets: [
        .target(
            name: "SwiftNetworkingKit"
        ),
        .testTarget(
            name: "SwiftNetworkingKitTests",
            dependencies: ["SwiftNetworkingKit"]
        )
    ]
)
