// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "Askit",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "Askit",
            targets: ["Askit"]
        ),
        .library(
            name: "AskitUI",
            targets: ["AskitUI"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", from: "0.57.0")
    ],
    targets: [
        .target(
            name: "Askit",
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency")
            ],
            plugins: [
                .plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")
            ]
        ),
        .target(
            name: "AskitUI",
            dependencies: ["Askit"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency")
            ],
            plugins: [
                .plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")
            ]
        ),
        .testTarget(
            name: "AskitTests",
            dependencies: ["Askit"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency")
            ],
            plugins: [
                .plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")
            ]
        )
    ]
)
