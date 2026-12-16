**English** · [Português (Brasil)](i18n/README.pt-BR.md) · [Español](i18n/README.es.md)

[![Swift Package Manager](https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package/actions/workflows/build_and_test_packages.yml/badge.svg?branch=main)](https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package/actions/workflows/build_and_test_packages.yml)

# EasyFeatureFlag

Read Boolean feature flags in Swift and test both paths with local values.

```swift
let useNewCheckout = flags.isOn("new-checkout")
let showRecommendations = flags.isOn("recommendations", default: true)
```

## Overview

**EasyFeatureFlag** defines the `FeatureFlag` protocol. **EasyPostHogFeatureFlag** reads flags from the shared [PostHog SDK](https://github.com/PostHog/posthog-ios). Your app chooses the implementation and injects it into each feature.

### ✨ Features

- Synchronous reads of the latest available value, including cached flags.
- A separate fallback for each flag, with `false` as the default.
- Offline tests and previews with an in-memory implementation.

## Why use EasyFeatureFlag?

### Direct SDK access

```swift
import PostHog

struct Checkout {
    var usesNewCheckout: Bool {
        PostHogSDK.shared.isFeatureEnabled("new-checkout", defaultValue: false)
    }
}
```

### With EasyFeatureFlag

```swift
import EasyFeatureFlag

struct Checkout {
    let flags: any FeatureFlag

    var usesNewCheckout: Bool {
        flags.isOn("new-checkout")
    }
}
```

The feature now depends only on the protocol. A test can choose the checkout experience without configuring a global SDK.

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

```swift
.executableTarget(
    name: "App",
    dependencies: [
        .product(name: "EasyFeatureFlag", package: "easy-feature-flag-swift-package"),
        .product(name: "EasyPostHogFeatureFlag", package: "easy-feature-flag-swift-package"),
        .product(name: "PostHog", package: "posthog-ios")
    ]
)
```

### Coding agents

The [agent guide](skills/easy-feature-flag-swift-package-guide/SKILL.md) explains which dependency to use in feature modules and in the app’s composition root. From the consumer project, run

```sh
npx skills add PaoloProdossimoLopes/easy-feature-flag-swift-package --skill easy-feature-flag-swift-package-guide
```

For manual installation, copy the [skill folder](skills/easy-feature-flag-swift-package-guide/) into `.agents/skills/`. Install the Swift package separately.

## Examples

### App startup

Configure PostHog once with your project token and regional host. Skip the setup call if the app already configures the SDK.

```swift
import EasyFeatureFlag
import EasyPostHogFeatureFlag
import PostHog

let config = PostHogConfig(projectToken: "YOUR_PROJECT_TOKEN", host: "https://us.i.posthog.com")
PostHogSDK.shared.setup(config)

let flags: any FeatureFlag = EasyPostHogFeatureFlag()
let checkout = Checkout(flags: flags)
```

### Choosing a fallback

| Current value | `isOn(key)` | `isOn(key, default: true)` |
| --- | --- | --- |
| `true` | `true` | `true` |
| `false` | `false` | `false` |
| Unavailable | `false` | `true` |

The fallback applies when the SDK is unconfigured, the key is missing or no value has loaded yet. PostHog treats a nonempty variant as enabled. Reads return immediately. To update the UI after loading, observe `PostHogSDK.shared.onFeatureFlags` in the app and read the flag again.

### Offline tests

```swift
import EasyFeatureFlag
import Testing

struct LocalFlags: FeatureFlag {
    let values: [String: Bool]

    func isOn(_ key: String, default value: Bool) -> Bool {
        values[key] ?? value
    }
}

@Test func checkoutUsesTheConfiguredFlag() {
    let flags = LocalFlags(values: ["new-checkout": true])
    let sut = Checkout(flags: flags)

    #expect(sut.usesNewCheckout == true)
}
```

Import the module that defines `Checkout` in your test target. Run `swift test` from the package root. The tests require no PostHog credentials.

## Supported platforms

- iOS 15+, macOS 12+, tvOS 15+, watchOS 10+, visionOS 1+
- Swift 6.4+

## Author

Created by [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes)
