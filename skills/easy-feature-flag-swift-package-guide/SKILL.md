---
name: easy-feature-flag-swift-package-guide
description: Choose the EasyFeatureFlag dependency for a Swift module or an app’s composition root.
---

# EasyFeatureFlag

## Feature module or internal usage in the app

Depend only on `EasyFeatureFlag`. In this example, the `CheckoutFeature` module receives `any FeatureFlag` through the initializer.

```swift
import EasyFeatureFlag

public struct Checkout {
    private let featureFlag: any FeatureFlag

    public init(featureFlag: any FeatureFlag) {
        self.featureFlag = featureFlag
    }

    public var usesNewCheckout: Bool {
        featureFlag.isOn("new-checkout") // Defaults to false.
    }

    public var showsRecommendations: Bool {
        featureFlag.isOn("recommendations", default: true)
    }
}
```

## App composition root

Add `EasyPostHogFeatureFlag` to the app. It re-exports `FeatureFlag`.
Create the adapter here and pass it to `Checkout` and other features as `any FeatureFlag`.

```swift
import CheckoutFeature
import EasyPostHogFeatureFlag

let featureFlag: any FeatureFlag = EasyPostHogFeatureFlag() // The type annotation is optional.
let checkout = Checkout(featureFlag: featureFlag)
```
