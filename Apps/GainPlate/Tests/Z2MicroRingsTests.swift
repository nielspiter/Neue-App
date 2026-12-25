import XCTest
@testable import GainPlate

/// GP-0049 (D219): drei kleine Ringe für Ballaststoffe, Zucker und Natrium. Reine Werte, Schutzfall, Kontrast, Vorlesetext.
final class Z2MicroRingsTests: XCTestCase {
    private func meal(_ micros: [String: Double]) -> Meal {
        let m = Meal(date: .now, name: "Essen", kcal: 100, protein: 5, carbs: 10, fat: 3)
        m.micros = micros
        return m
    }

    private func rings(_ micros: [String: Double], targets: Bool = true) -> [Z2MicroRings.Ring] {
        Z2MicroRings.rings(from: NewTodayMicros.make(meals: [meal(micros)]), showsTargets: targets)
    }

    func testThreeRingsInOrder() {
        XCTAssertEqual(rings([:]).map(\.key), ["fiber", "sugars", "sodium"])
    }

    func testFillIsShareOfReference() throws {
        let r = rings(["fiber": 15, "sugars": 25, "sodium": 600])
        XCTAssertEqual(try XCTUnwrap(r[0].fill), 0.5, accuracy: 0.0001)
        XCTAssertNil(r[1].fill)
        XCTAssertNil(r[1].reference)
        XCTAssertEqual(r[1].referenceText, "")
        XCTAssertEqual(r[1].valueText, "25 g")
        XCTAssertEqual(try XCTUnwrap(r[2].fill), 0.25, accuracy: 0.0001)
        XCTAssertEqual(r[0].percent, 50)
    }

    func testOverReferenceStaysFullWithoutJudgement() throws {
        let r = rings(["fiber": 90])
        XCTAssertEqual(try XCTUnwrap(r[0].fill), 1, accuracy: 0.0001)
        XCTAssertEqual(r[0].percent, 300)
    }

    func testUnknownIsNotZero() {
        let r = rings([:])
        XCTAssertTrue(r.allSatisfy { $0.fill == nil && $0.amount == nil && $0.valueText == "–" })
    }

    func testSugarHasNoReferenceEvenOutsideProtection() {
        let sugar = rings(["sugars": 80])[1]
        XCTAssertNil(sugar.fill)
        XCTAssertNil(sugar.percent)
        let text = Z2MicroRings.spokenText(sugar).lowercased()
        XCTAssertFalse(text.contains("prozent") || text.contains("percent") || text.contains("%"))
    }

    func testProtectionHasNoTargets() {
        let r = rings(["fiber": 15, "sugars": 25, "sodium": 600], targets: false)
        for ring in r {
            XCTAssertNil(ring.fill)
            XCTAssertNil(ring.reference)
            XCTAssertNil(ring.percent)
            XCTAssertEqual(ring.referenceText, "")
        }
        XCTAssertEqual(r[0].valueText, "15 g")
        XCTAssertEqual(r[2].valueText, "600 mg")
    }

    func testSpokenTextHasNoJudgementWords() {
        let all = rings(["fiber": 15, "sugars": 120]) + rings([:]) + rings(["fiber": 3], targets: false)
        for ring in all {
            let text = Z2MicroRings.spokenText(ring).lowercased()
            XCTAssertFalse(text.isEmpty)
            for word in ["zu viel", "too much", "schlecht", "bad", "warnung"] { XCTAssertFalse(text.contains(word)) }
        }
        let protected = Z2MicroRings.spokenText(rings(["fiber": 3], targets: false)[0])
        XCTAssertFalse(protected.contains("%"))
        XCTAssertFalse(protected.lowercased().contains("prozent") || protected.lowercased().contains("percent"))
    }

    func testRingsOnlyInStage2() throws {
        let suite = "GP0049-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertFalse(Z2MicroRings.isOn(defaults: defaults, fallback: false))
        XCTAssertTrue(Z2MicroRings.isOn(defaults: defaults, fallback: true))
        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2MicroRings.isOn(defaults: defaults, fallback: true))
    }

    // MARK: Kontrast (wie GP-0032: Ring gegen Restspur mindestens 3:1, hell und dunkel)

    private func linear(_ channel: UInt32) -> Double {
        let value = Double(channel) / 255
        return value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }

    private func luminance(_ hex: UInt32) -> Double {
        0.2126 * linear((hex >> 16) & 0xFF) + 0.7152 * linear((hex >> 8) & 0xFF) + 0.0722 * linear(hex & 0xFF)
    }

    private func ratio(_ first: UInt32, _ second: UInt32) -> Double {
        let high = max(luminance(first), luminance(second))
        let low = min(luminance(first), luminance(second))
        return (high + 0.05) / (low + 0.05)
    }

    func testRingAgainstTrackAndCardAtLeast3to1() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            for key in ["fiber", "sugars", "sodium"] {
                let ring = Z2MicroRings.accent(for: key)
                let track = Z2MicroRings.track(for: key, style: style)
                XCTAssertGreaterThanOrEqual(ratio(ring.light, track.light), 3.0, "\(key) hell")
                XCTAssertGreaterThanOrEqual(ratio(ring.dark, track.dark), 3.0, "\(key) dunkel")
                XCTAssertGreaterThanOrEqual(ratio(ring.light, style.card.light), 3.0, "\(key) auf Karte hell")
                XCTAssertGreaterThanOrEqual(ratio(ring.dark, style.card.dark), 3.0, "\(key) auf Karte dunkel")
            }
        }
    }
}
