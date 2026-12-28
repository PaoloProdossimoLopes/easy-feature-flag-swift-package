// swift-tools-version: 6.4

import PackageDescription

let swiftSettings = [SwiftSetting.enableUpcomingFeature("ApproachableConcurrency")]
let package = Package(
    name: "EasyFeatureFlag",
    platforms: [
        .iOS(.v15), .macOS(.v12), .tvOS(.v15), .watchOS(.v10), .visionOS(.v1)
    ],
    products: [
        .library(name: "EasyFeatureFlag", targets: ["EasyFeatureFlag"]),
        .library(name: "EasyPostHogFeatureFlag", targets: ["EasyPostHogFeatureFlag"])
    ],
    dependencies: [
        .package(url: "https://github.com/PaoloProdossimoLopes/easy-mock-swift-package.git", from: "0.2.0"),
        .package(url: "https://github.com/PostHog/posthog-ios.git", from: "4.5.10", traits: [])
    ],
    targets: [
        .target(name: "EasyFeatureFlag", swiftSettings: swiftSettings),
        .target(
            name: "EasyPostHogFeatureFlag",
            dependencies: [
                "EasyFeatureFlag",
                .product(name: "PostHog", package: "posthog-ios")
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "EasyPostHogFeatureFlagTests",
            dependencies: [
                "EasyFeatureFlag",
                "EasyPostHogFeatureFlag",
                .product(name: "EasyMock", package: "easy-mock-swift-package")
            ],
            swiftSettings: swiftSettings
        )
    ]
)
