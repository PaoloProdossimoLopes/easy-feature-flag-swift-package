**English** · [Português (Brasil)](i18n/README.pt-BR.md) · [Español](i18n/README.es.md)

[![Swift Package Manager](https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package/actions/workflows/build_and_test_packages.yml/badge.svg?branch=main)](https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package/actions/workflows/build_and_test_packages.yml)

# EasyFeatureFlag

Read Boolean feature flags in Swift and test both paths with local values.

If your app already configures PostHog, you can read a flag immediately.

```swift
import EasyPostHogFeatureFlag

let featureFlag = EasyPostHogFeatureFlag()
print(featureFlag.isOn("new-checkout") ? "New checkout" : "Classic checkout")
```

## Overview

**EasyFeatureFlag** defines the `FeatureFlag` protocol. **EasyPostHogFeatureFlag** reads flags from the shared [PostHog SDK](https://github.com/PostHog/posthog-ios). Your app chooses the implementation and injects it into each feature.

### ✨ Features

- Synchronous reads of the latest available value, including cached flags.
- A separate fallback for each flag, with `false` as the default.
- Offline tests and previews with an in-memory implementation.

## Why use EasyFeatureFlag?

Calling `PostHogSDK.shared` inside checkout ties every test to the shared SDK. Pass `any FeatureFlag` into checkout instead. The app supplies PostHog, and each test can supply its own values. The [checkout example](#examples) shows both paths.

## Installation

### Swift Package Manager

In Xcode, add `https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package.git` as a package dependency starting at `0.1.0`. Link `EasyFeatureFlag` to feature targets and add `EasyPostHogFeatureFlag` to the app. Link `PostHog` to the target that configures the SDK.

For Swift Package Manager, add these dependencies to `Package.swift`.

```swift
dependencies: [
    .package(url: "https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package.git", from: "0.1.0"),
    .package(url: "https://github.com/PostHog/posthog-ios.git", from: "4.5.10", traits: [])
]
```

If the app already uses PostHog, reuse its dependency on a compatible 4.x version starting at 4.5.10. Keep any enabled traits. The example skips optional SDK features.

Connect the targets in your package. Here, `CheckoutFeature` is a module you create in your app.

```swift
targets: [
    .target(
        name: "CheckoutFeature",
        dependencies: [
            .product(name: "EasyFeatureFlag", package: "easy-feature-flag-swift-package")
        ]
    ),
    .executableTarget(
        name: "App",
        dependencies: [
            "CheckoutFeature",
            .product(name: "EasyPostHogFeatureFlag", package: "easy-feature-flag-swift-package"),
            .product(name: "PostHog", package: "posthog-ios")
        ]
    ),
    .testTarget(
        name: "CheckoutFeatureTests",
        dependencies: [
            "CheckoutFeature",
            .product(name: "EasyFeatureFlag", package: "easy-feature-flag-swift-package")
        ]
    )
]
```

### Coding agents

The [agent guide](skills/easy-feature-flag-swift-package-guide/SKILL.md) explains which dependency to use in feature modules and in the app’s composition root. From the consumer project, run

```sh
npx skills add PaoloProdossimoLopes/easy-feature-flag-swift-package --skill easy-feature-flag-swift-package-guide
```

For manual installation, copy the [skill folder](skills/easy-feature-flag-swift-package-guide/) into `.agents/skills/`. Install the Swift package separately.

## Examples

### 1. Define the checkout behavior in `CheckoutFeature`

Keep the classic checkout until `new-checkout` is enabled. Keep showing recommendations unless `recommendations` is explicitly disabled.

```swift
import EasyFeatureFlag

public struct Checkout {
    private let featureFlag: any FeatureFlag

    public init(featureFlag: any FeatureFlag) {
        self.featureFlag = featureFlag
    }

    public var usesNewCheckout: Bool {
        featureFlag.isOn("new-checkout")
    }

    public var showsRecommendations: Bool {
        featureFlag.isOn("recommendations", default: true)
    }
}
```

### 2. Configure PostHog and inject the adapter in `App`

Configure PostHog once with your project token and regional host. Skip the setup call if the app already configures the SDK.

```swift
import CheckoutFeature
import EasyPostHogFeatureFlag
import PostHog

let config = PostHogConfig(projectToken: "YOUR_PROJECT_TOKEN", host: "https://us.i.posthog.com")
PostHogSDK.shared.setup(config)

let checkout = Checkout(featureFlag: EasyPostHogFeatureFlag())
```

### 3. Choose what to show

When the user opens checkout, read both properties on the same `checkout` instance.

```swift
let screen = checkout.usesNewCheckout ? "New checkout" : "Classic checkout"
print(screen)

if checkout.showsRecommendations {
    print("Show product recommendations")
}
```

Each flag has its own fallback. A known value always wins, even when it is `false`.

| Value of each flag | `new-checkout` | `recommendations` |
| --- | --- | --- |
| `true` | New checkout | Show |
| `false` | Classic checkout | Hide |
| Unavailable | Classic checkout | Show |

If the SDK is unconfigured, the key is missing or no value has loaded yet, `isOn(_:)` defaults to `false` and `isOn(_:default:)` uses the supplied value. PostHog treats a nonempty variant as enabled.

Reads return immediately. To refresh an open screen after loading, observe `PostHogSDK.shared.onFeatureFlags` in the app and read the properties again.

### 4. Test checkout offline in `CheckoutFeatureTests`

Use a dictionary to supply known values. Leave a key out to exercise its fallback. You can reuse `LocalFlags` in previews.

```swift
import CheckoutFeature
import EasyFeatureFlag
import Testing

struct LocalFlags: FeatureFlag {
    let values: [String: Bool]

    func isOn(_ key: String, default value: Bool) -> Bool {
        values[key] ?? value
    }
}

@Test(arguments: [true, false])
func checkoutFollowsTheFlag(enabled: Bool) {
    let flags = LocalFlags(values: ["new-checkout": enabled, "recommendations": false])
    let checkout = Checkout(featureFlag: flags)

    #expect(checkout.usesNewCheckout == enabled)
    #expect(!checkout.showsRecommendations)
}

@Test func missingFlagsKeepTheClassicExperience() {
    let checkout = Checkout(featureFlag: LocalFlags(values: [:]))

    #expect(!checkout.usesNewCheckout)
    #expect(checkout.showsRecommendations)
}
```

Run `swift test` from your package root. The tests require no PostHog credentials.

## Supported platforms

- iOS 15+, macOS 12+, tvOS 15+, watchOS 10+, visionOS 1+
- Swift 6.4+

## Author

Created by [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes)
