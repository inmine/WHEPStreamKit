// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "WHEPStreamKit",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "WHEPStreamKit",
            targets: ["WHEPStreamKit"]
        )
    ],
    targets: [
        .binaryTarget(
            name: "WebRTC",
            path: "Frameworks/WebRTC.xcframework"
        ),
        .target(
            name: "WHEPStreamKitCore",
            dependencies: ["WebRTC"],
            path: "WHEPStreamKit/Core"
        ),
        .target(
            name: "WHEPStreamKit",
            dependencies: ["WHEPStreamKitCore"],
            path: "WHEPStreamKit/Swift"
        )
    ]
)
