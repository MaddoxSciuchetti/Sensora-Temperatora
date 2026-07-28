// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "TemperatureMenuBar",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "TemperatureMenuBar",
            path: "Sources",
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ]
        )
    ]
)
