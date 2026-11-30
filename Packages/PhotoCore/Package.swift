// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "PhotoCore",
    defaultLocalization: "de",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "PhotoCore", targets: ["PhotoCore"]),
        // Kleine Ablage für App und Widget (App-Gruppe). Eigenes Modul, damit ein Widget es einbinden kann.
        .library(name: "PhotoCoreShared", targets: ["PhotoCoreShared"]),
        // Lesen aus Apple Health. Eigenes Modul: Nur Apps, die Health nutzen, binden es ein.
        .library(name: "PhotoCoreHealth", targets: ["PhotoCoreHealth"])
    ],
    targets: [
        .target(
            name: "PhotoCore",
            resources: [.process("Resources")]
        ),
        .target(name: "PhotoCoreShared"),
        .target(name: "PhotoCoreHealth"),
        .testTarget(name: "PhotoCoreTests", dependencies: ["PhotoCore", "PhotoCoreShared"])
    ]
)
