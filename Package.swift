// swift-tools-version:5.3
import PackageDescription

let package = Package(
    name: "Hebcal",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v10_14), .iOS(.v11), .watchOS(.v5)
    ],
    products: [
        .library(
            name: "Hebcal",
            targets: ["Hebcal"]),
    ],
    dependencies: [
        .package(url: "https://github.com/Timac/SunCalc.git", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "Hebcal",
            dependencies: ["SunCalc"]),
        .testTarget(
            name: "HebcalTests",
            dependencies: ["Hebcal"]),
    ]
)