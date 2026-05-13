// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Recalibrator",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "Recalibrator"
        )
    ]
)
