@_exported import EasyFeatureFlag
import PostHog

public final class EasyPostHogFeatureFlag: FeatureFlag {
    private let isFeatureEnabled: @Sendable (String, Bool) -> Bool

    public convenience init() {
        self.init { key, value in
            PostHogSDK.shared.isFeatureEnabled(key, defaultValue: value)
        }
    }

    init(isFeatureEnabled: @escaping @Sendable (String, Bool) -> Bool) {
        self.isFeatureEnabled = isFeatureEnabled
    }

    public func isOn(_ key: String, default value: Bool) -> Bool {
        isFeatureEnabled(key, value)
    }
}
