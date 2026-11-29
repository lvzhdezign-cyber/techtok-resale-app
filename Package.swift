// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TechTokResale",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "TechTokResaleKit",
            targets: ["TechTokResaleKit"]
        )
    ],
    targets: [
        .target(
            name: "TechTokResaleKit",
            path: "Sources/TechTokResaleKit"
        )
    ]
)
