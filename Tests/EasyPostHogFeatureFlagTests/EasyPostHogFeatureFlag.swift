@testable import EasyPostHogFeatureFlag

import EasyFeatureFlag
import EasyMock
import Testing

@Suite("EasyPostHogFeatureFlag")
struct EasyPostHogFeatureFlagTests {

    @Test(arguments: [true, false])
    func `should return the flag value even when the default is different`(enabled: Bool) {
        let (sut, _) = makeSut(returning: enabled)

        let result = sut.isOn("new-checkout", default: !enabled)

        #expect(result == enabled)
    }

    @Test
    func `should forward the original key exactly once`() {
        let key = "Checkout-V2"
        let (sut, lookup) = makeSut()

        _ = sut.isOn(key)

        #expect(lookup.spies.map(\.key) == [key])
    }

    @Test(arguments: [true, false])
    func `should forward the supplied default when the flag is missing`(defaultValue: Bool) {
        let (sut, lookup) = makeSut(returning: defaultValue)

        let result = sut.isOn("missing", default: defaultValue)

        #expect(lookup.spies.map(\.fallback) == [defaultValue])
        #expect(result == defaultValue)
    }

    @Test
    func `should use false when no default is supplied`() {
        let (sut, lookup) = makeSut()

        let result = sut.isOn("missing")

        #expect(lookup.spies.map(\.fallback) == [false])
        #expect(result == false)
    }

    @Test
    func `should read the latest value on each call`() {
        let (sut, lookup) = makeSut()

        let initialValue = sut.isOn("new-checkout")
        lookup.mock(returning: true)
        let updatedValue = sut.isOn("new-checkout")

        #expect(lookup.spies.map(\.key) == ["new-checkout", "new-checkout"])
        #expect(initialValue == false)
        #expect(updatedValue == true)
    }

    @Test(arguments: [true, false])
    func `should return the default when PostHog is not configured`(defaultValue: Bool) {
        let sut = EasyPostHogFeatureFlag()

        let result = sut.isOn("missing", default: defaultValue)

        #expect(result == defaultValue)
    }

    private typealias Lookup = Mock<(key: String, fallback: Bool), Bool>

    private func makeSut(returning value: Bool = false) -> (sut: any FeatureFlag, lookup: Lookup) {
        let lookup = Lookup(value)
        let sut = EasyPostHogFeatureFlag { key, fallback in
            lookup.synchronize((key, fallback))
        }
        return (sut, lookup)
    }
}
