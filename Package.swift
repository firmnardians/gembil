// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Gembil",
    platforms: [.macOS("27.0")],
    dependencies: [
        // Installs new versions of the app. Pinned, because it replaces the app on people's Macs.
        .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.11.1"),
    ],
    targets: [
        .target(name: "GembilCore"),
        .target(name: "MenuBarPrivate"),
        .executableTarget(name: "Gembil", dependencies: ["GembilCore", "MenuBarPrivate", .product(name: "Sparkle", package: "Sparkle")]),
        .testTarget(name: "GembilTests", dependencies: ["Gembil", "GembilCore"]),
    ],
    swiftLanguageModes: [.v5]
)
