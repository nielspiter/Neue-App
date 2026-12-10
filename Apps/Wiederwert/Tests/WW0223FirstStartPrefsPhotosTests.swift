import XCTest
@testable import Wiederwert

/// WW-0223–0225: erster Start mit Weg zur Mediathek, feste Angaben je Börse nur für abweichende Felder, geänderte Fotos
/// gelten nach dem Übergeben als Änderung.
final class WW0223FirstStartPrefsPhotosTests: XCTestCase {
    private let suite = "WW0223FirstStartPrefsPhotosTests"

    private func fresh() throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    func testNurAbweichendeFelderWerdenEigen() throws {
        let defaults = try fresh()
        defaults.set(ShippingChoice.pickup.rawValue, forKey: Selling.shippingKey)
        var vinted = BoersePreferences.load(for: .vinted, defaults: defaults)
        vinted.carrier = "DHL"
        BoersePreferences.save(vinted, for: .vinted, defaults: defaults)
        XCTAssertEqual(BoersePreferences.ownFields(.vinted, defaults: defaults), [.carrier])
        // Gemeinsame Versandart ändert sich: Vinted zieht mit (vorher eingefroren), der eigene Versanddienst bleibt.
        defaults.set(ShippingChoice.both.rawValue, forKey: Selling.shippingKey)
        let loaded = BoersePreferences.load(for: .vinted, defaults: defaults)
        XCTAssertEqual(loaded.shipping, .both)
        XCTAssertEqual(loaded.carrier, "DHL")
        // Nichts abweichend: wieder ganz gemeinsam.
        BoersePreferences.save(BoersePreferences.startValue(defaults: defaults), for: .ebay, defaults: defaults)
        XCTAssertFalse(BoersePreferences.isCustom(.ebay, defaults: defaults))
        BoerseSetup.reset(defaults: defaults)
        XCTAssertNil(defaults.data(forKey: BoersePreferences.ownKey), "„Alle Daten löschen“ nimmt die Liste mit")
        defaults.removePersistentDomain(forName: suite)
    }

    func testFotosAlsAenderung() {
        let step = BoerseStep(field: .title, value: "Pullover", source: .appText, copies: true)
        var listing = BoerseListing(boerse: .vinted, status: .handedOver)
        listing.handedOverValues = [BoerseField.title.rawValue: "Pullover", BoerseChanges.photosKey: "100-0"]
        XCTAssertEqual(HandoverKnowledge.of(listing, steps: [step], photos: "100-0"), .unchanged)
        XCTAssertEqual(HandoverKnowledge.of(listing, steps: [step], photos: "120-0"), .changed(changed: [.photos], removed: []))
        XCTAssertEqual(HandoverKnowledge.of(listing, steps: [step]), .unchanged, "ohne Fingerabdruck wie bisher")
        XCTAssertEqual(BoerseChanges.removed([step], since: listing.handedOverValues), [], "Fotos nie „entfernt“")
        listing.handedOverValues = [BoerseField.title.rawValue: "Pullover"]
        XCTAssertEqual(HandoverKnowledge.of(listing, steps: [step], photos: "120-0"), .unchanged, "ältere Übergabe: unbekannt = nein")
    }

    func testErsterStartUndTexte() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let stack = try? String(contentsOf: app.appendingPathComponent("Sources/Views/StackView.swift"), encoding: .utf8),
              let assist = try? String(contentsOf: app.appendingPathComponent("Sources/Views/BoerseAssistantView.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(stack.contains("onStep: startStep, onLibrary: onPhotoStack"))
        XCTAssertTrue(stack.contains("if items.isEmpty, newSurface, !NewFlow.isOn {"))
        XCTAssertTrue(assist.contains("snapshot[BoerseChanges.photosKey] = item.photoFingerprint"))
        for key in ["flow.step.photos.library", "assist.photosChanged", "prefs.shared.note", "prefs.custom.note"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
