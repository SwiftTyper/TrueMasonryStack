// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "TrueMasonryStack",
    platforms: [.iOS(.v16), .macCatalyst(.v16), .macOS(.v13), .tvOS(.v16), .watchOS(.v9), .visionOS(.v1)],
    products: [
        .library(name: "TrueMasonryStack",targets: ["TrueMasonryStack"]),
    ],
    targets: [
        .target(name: "TrueMasonryStack"),
        .testTarget(name: "TrueMasonryStackTests",dependencies: ["TrueMasonryStack"]),
    ]
)
