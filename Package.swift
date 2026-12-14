// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "Solmark",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Solmark", targets: ["Solmark"]),
    ],
    targets: [
        // Pure Foundation logic: Tamil text, Hunspell files, personal words, installing. Unit-tested.
        .target(name: "SolmarkCore", path: "Sources/SolmarkCore"),
        // The SwiftUI macOS app.
        .executableTarget(
            name: "Solmark",
            dependencies: ["SolmarkCore"],
            path: "Sources/Solmark"
        ),
        .testTarget(
            name: "SolmarkCoreTests",
            dependencies: ["SolmarkCore"],
            path: "Tests/SolmarkCoreTests"
        ),
    ]
)
