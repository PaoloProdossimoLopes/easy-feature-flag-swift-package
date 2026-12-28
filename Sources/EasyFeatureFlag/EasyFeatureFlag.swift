/// Reads the current Boolean state of a feature flag.
///
/// Inject a value conforming to `FeatureFlag` into a feature to keep the provider
/// and its configuration outside the feature. Reads are synchronous. If a value
/// becomes available later, call the method again to read it.
///
/// Conforming types must be `Sendable`, so a provider can be shared across
/// concurrency domains. Protect any mutable state they hold.
///
/// ## Quick Example
/// ```swift
/// func shouldShowCheckout(flags: any FeatureFlag) -> Bool {
///     flags.isOn("new-checkout")
/// }
/// ```
///
/// ## Complete Example
/// ```swift
/// struct LocalFlags: FeatureFlag {
///     let values: [String: Bool]
///
///     func isOn(_ key: String, default value: Bool) -> Bool {
///         values[key] ?? value
///     }
/// }
///
/// let flags = LocalFlags(values: ["new-checkout": false])
/// flags.isOn("new-checkout", default: true) // false
/// flags.isOn("recommendations", default: true) // true
/// flags.isOn("early-access") // false
/// ```
public protocol FeatureFlag: Sendable {

    /// Returns whether the feature is enabled, using a fallback when its value is unavailable.
    ///
    /// A known value always takes precedence, including `false` when the fallback is `true`.
    ///
    /// - Parameters:
    ///   - key: The identifier of the feature flag.
    ///   - value: The fallback to use if the flag is missing or has not loaded yet.
    /// - Returns: The current flag value, or `value` if unavailable.
    func isOn(_ key: String, default value: Bool) -> Bool
}

public extension FeatureFlag {

    /// Returns whether the feature is enabled, defaulting to `false`.
    ///
    /// Equivalent to calling ``isOn(_:default:)`` with `false` as the fallback.
    ///
    /// - Parameter key: The identifier of the feature flag.
    /// - Returns: `true` if the flag is enabled, or `false` if it is disabled or unavailable.
    func isOn(_ key: String) -> Bool {
        isOn(key, default: false)
    }
}
