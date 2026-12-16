@testable import EasyPostHogFeatureFlag

import EasyFeatureFlag
import Testing

@Suite("EasyPostHogFeatureFlag")
struct EasyPostHogFeatureFlagTests {

    @Test(arguments: [true, false])
    func `should return the flag value even when the default is different`(enabled: Bool) {
        let sut = makeSut { _, _ in enabled }

        let result = sut.isOn("new-checkout", default: !enabled)

        #expect(result == enabled)
    }

    @Test
    func `should forward the original key exactly once`() {
        let key = "Checkout-V2"
        var receivedKeys: [String] = []
        let sut = makeSut { key, _ in
            receivedKeys.append(key)
            return true
        }

        _ = sut.isOn(key)

        #expect(receivedKeys == [key])
    }

    @Test(arguments: [true, false])
    func `should forward the supplied default when the flag is missing`(defaultValue: Bool) {
        let sut = makeSut { _, fallback in fallback }

        let result = sut.isOn("missing", default: defaultValue)

        #expect(result == defaultValue)
    }

    @Test
    func `should use false when no default is supplied`() {
        let sut: any FeatureFlag = makeSut { _, fallback in fallback }

        let result = sut.isOn("missing")

        #expect(result == false)
    }

    @Test
    func `should read the latest value on each call`() {
        var enabled = false
        let sut = makeSut { _, _ in enabled }

        let initialValue = sut.isOn("new-checkout")
        enabled = true
        let updatedValue = sut.isOn("new-checkout")

        #expect(initialValue == false)
        #expect(updatedValue == true)
    }

    @Test(arguments: [true, false])
    func `should return the default when PostHog is not configured`(defaultValue: Bool) {
        let sut = EasyPostHogFeatureFlag()

        let result = sut.isOn("missing", default: defaultValue)

        #expect(result == defaultValue)
    }

    private func makeSut(isFeatureEnabled: @escaping (String, Bool) -> Bool) -> EasyPostHogFeatureFlag {
        EasyPostHogFeatureFlag(isFeatureEnabled: isFeatureEnabled)
    }
}
