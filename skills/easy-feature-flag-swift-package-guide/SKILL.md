---
name: easy-feature-flag-swift-package-guide
description: Use when integrating EasyFeatureFlag into a Swift feature, configuring its PostHog adapter in the app, or testing flag-dependent behavior offline.
---

# EasyFeatureFlag

## Inject the protocol into the feature

Link only `EasyFeatureFlag` to the feature target. Inject `any FeatureFlag` through the initializer, even when the feature lives in the app target. Here, `CheckoutFeature` is the consumer's module.

Choose the behavior for missing values per flag. Use `isOn(_:)` to keep the new checkout off by default. Use `default: true` to keep recommendations visible until explicitly disabled.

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

## Configure PostHog at app startup

Link `EasyPostHogFeatureFlag` to the app and `PostHog` to the target that configures the SDK. The adapter re-exports `FeatureFlag`. Reuse existing setup or configure the SDK once with the project's token and regional host. Omit `import CheckoutFeature` if checkout lives in the app target.

```swift
import CheckoutFeature
import EasyPostHogFeatureFlag
import PostHog

let config = PostHogConfig(projectToken: "YOUR_PROJECT_TOKEN", host: "https://us.i.posthog.com")
PostHogSDK.shared.setup(config)

let checkout = Checkout(featureFlag: EasyPostHogFeatureFlag())
```

## Read the flags when presenting checkout

```swift
let screen = checkout.usesNewCheckout ? "New checkout" : "Classic checkout"
print(screen)

if checkout.showsRecommendations {
    print("Show product recommendations")
}
```

Reads are synchronous. If the screen needs to refresh when flags load, observe `PostHogSDK.shared.onFeatureFlags` in the app and read the properties again.

## Use local values in tests and previews

Link the feature and `EasyFeatureFlag` to the test target. Supply explicit values to test both checkout paths and omit keys to test fallbacks. Preserve a stored `false` even when the fallback is `true`. `FeatureFlag` refines `Sendable`, so a custom provider must protect any mutable state.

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
