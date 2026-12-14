// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "pushnotification",
    platforms: [
        .iOS("15.0"),
    ],
    products: [
        .library(name: "pushnotification", targets: ["pushnotification"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "pushnotification",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
