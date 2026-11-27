// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "PhotoCore",
    defaultLocalization: "de",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "PhotoCore", targets: ["PhotoCore"])
    ],
    targets: [
        .target(
            name: "PhotoCore",
            resources: [.process("Resources")]
        ),
        .testTarget(name: "PhotoCoreTests", dependencies: ["PhotoCore"])
    ]
)
