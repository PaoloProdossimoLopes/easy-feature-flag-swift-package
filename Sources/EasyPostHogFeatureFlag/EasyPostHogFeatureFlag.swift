@_exported import EasyFeatureFlag
import PostHog

public final class EasyPostHogFeatureFlag: FeatureFlag {
    private let isFeatureEnabled: (String, Bool) -> Bool

    public convenience init() {
        self.init(isFeatureEnabled: PostHogSDK.shared.isFeatureEnabled(_:defaultValue:))
    }

    init(isFeatureEnabled: @escaping (String, Bool) -> Bool) {
        self.isFeatureEnabled = isFeatureEnabled
    }

    public func isOn(_ key: String, default value: Bool) -> Bool {
        isFeatureEnabled(key, value)
    }
}
