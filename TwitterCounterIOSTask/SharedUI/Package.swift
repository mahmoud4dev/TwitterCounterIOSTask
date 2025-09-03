// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SharedUI",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "SharedUI",
            targets: ["SharedUI"]
        ),
    ],
    targets: [
        .target(
            name: "SharedUI",
            resources: [
                .process("Resources/SharedUIAssets.xcassets")
            ]
        ),
        .testTarget(
            name: "SharedUITests",
            dependencies: ["SharedUI"]
        ),
    ]
)

