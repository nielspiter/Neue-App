import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0056 (D226): Fehlerzustände der Stufe 2, Zuordnung Fehler → Text und nächster Schritt.
final class Z2ErrorStatesTests: XCTestCase {
    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    private func suite() throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: "test.z2ErrorStates.\(UUID().uuidString)"))
    }

    func testPhotoErrorsMapToOfflineOrFailed() {
        XCTAssertEqual(Z2ErrorStates.kind(for: AnalysisError.offline), .offline)
        let others: [AnalysisError] = [.server(retryable: true), .server(retryable: false),
                                       .paused, .consentMissing]
        for error in others { XCTAssertEqual(Z2ErrorStates.kind(for: error), .photoFailed, "\(error)") }
        // Nachprüfung 28.12. (N1): ohne KI-Adresse ein eigener, ehrlicher Fall statt „nochmal versuchen“.
        XCTAssertEqual(Z2ErrorStates.kind(for: AnalysisError.notConfigured), .notConfigured)
    }

    /// GP-0103 (D273): Foto unklar und Tagesgrenze sind eigene Fälle mit eigener Karte.
    func testUnclearPhotoAndDailyLimitAreOwnKinds() {
        XCTAssertEqual(Z2ErrorStates.kind(for: AnalysisError.unreadable), .photoUnclear)
        XCTAssertEqual(Z2ErrorStates.kind(for: AnalysisError.rateLimited), .dailyLimit)
        XCTAssertEqual(Z2ErrorStates.titleKey(.photoUnclear), "s2.err.photoUnclear.title")
        XCTAssertEqual(Z2ErrorStates.bodyKey(.dailyLimit), "s2.err.dailyLimit.body")
        XCTAssertEqual(Z2ErrorStates.bodyKey(.dailyLimit, barcode: true), "s2.err.dailyLimit.body")
    }

    func testNoNetworkCardOffersRetryAndOtherWay() {
        XCTAssertEqual(Z2ErrorStates.photoSteps(.offline), [.retry, .enterOtherWay])
    }

    func testUnclearPhotoOffersRetryThenByHand() {
        XCTAssertEqual(Z2ErrorStates.photoSteps(.photoUnclear), [.retry, .byHand])
        XCTAssertEqual(Z2ErrorStates.way(for: .byHand), .manual)
    }

    func testDailyLimitOffersSearchAndByHandButNoRetry() {
        let steps = Z2ErrorStates.photoSteps(.dailyLimit)
        XCTAssertEqual(steps, [.search, .byHand])
        XCTAssertFalse(steps.contains(.retry), "nochmal bringt an der Tagesgrenze nichts")
        XCTAssertEqual(Z2ErrorStates.way(for: .search), .search)
        XCTAssertNil(Z2ErrorStates.way(for: .retry))
    }

    func testBarcodeFailuresMapToKinds() {
        XCTAssertEqual(Z2ErrorStates.kind(for: NewBarcodeLogic.Failure.offline), .offline)
        XCTAssertEqual(Z2ErrorStates.kind(for: NewBarcodeLogic.Failure.unknown), .barcodeUnknown)
    }

    func testKindToKeys() {
        XCTAssertEqual(Z2ErrorStates.titleKey(.offline), "s2.err.offline.title")
        XCTAssertEqual(Z2ErrorStates.titleKey(.photoFailed), "s2.err.photoFailed.title")
        XCTAssertEqual(Z2ErrorStates.titleKey(.barcodeUnknown), "s2.err.barcodeUnknown.title")
        XCTAssertEqual(Z2ErrorStates.bodyKey(.offline), "s2.err.offline.body")
        XCTAssertEqual(Z2ErrorStates.bodyKey(.offline, barcode: true), "s2.err.offline.barcode.body")
        XCTAssertEqual(Z2ErrorStates.bodyKey(.photoFailed, barcode: true), "s2.err.photoFailed.body")
        XCTAssertEqual(Z2ErrorStates.bodyKey(.barcodeUnknown), "s2.err.barcodeUnknown.body")
    }

    func testEveryKindOffersAClearNextStep() {
        for kind in Z2ErrorKind.allCases {
            let steps = Z2ErrorStates.photoSteps(kind)
            if kind == .dailyLimit || kind == .notConfigured {
                XCTAssertTrue(steps.contains(.search) && steps.contains(.byHand), "ohne KI weiter")
                continue
            }
            XCTAssertEqual(steps.first, .retry)
            XCTAssertTrue(steps.contains(.enterOtherWay) || steps.contains(.byHand), "ohne KI und ohne Netz weiter")
        }
        // Strichcode: dieselben Wege wie bisher, nur anders beschriftet.
        for failure in [NewBarcodeLogic.Failure.unknown, .offline] {
            for camera in [true, false] {
                let options = NewBarcodeLogic.options(for: failure, cameraAvailable: camera)
                XCTAssertFalse(options.isEmpty)
                XCTAssertTrue(options.contains(.enterByHand), "von Hand geht immer")
                XCTAssertEqual(Set(options.map { Z2ErrorStates.step(for: $0) }).count, options.count)
            }
        }
    }

    func testAllKeysExistInGermanAndEnglish() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for key in Z2ErrorStates.allKeys {
                XCTAssertFalse((t[key] ?? "").isEmpty, "\(language): \(key)")
            }
        }
        // GP-0103: jede Karte hat Überschrift und Satz.
        for kind in Z2ErrorKind.allCases {
            XCTAssertTrue(Z2ErrorStates.allKeys.contains(Z2ErrorStates.titleKey(kind)), "\(kind)")
            XCTAssertTrue(Z2ErrorStates.allKeys.contains(Z2ErrorStates.bodyKey(kind)), "\(kind)")
        }
        XCTAssertEqual(Set(Z2ErrorStates.allKeys).count, Z2ErrorStates.allKeys.count)
    }

    func testTextsHaveNoCaAndNoPromises() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for key in Z2ErrorStates.allKeys {
                let text = (t[key] ?? "").lowercased()
                XCTAssertFalse(text.contains("ca."), "\(language) \(key)")
                XCTAssertFalse(text.contains("garantier") || text.contains("guarantee"), "\(language) \(key)")
            }
        }
    }

    func testOnlyInStage2OfNewSurface() throws {
        let d = try suite()
        XCTAssertFalse(Z2ErrorStates.isOn(defaults: d, fallback: false))
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2ErrorStates.isOn(defaults: d, fallback: false), "Stufe 2 ohne neue Oberfläche: nie")
        d.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertTrue(Z2ErrorStates.isOn(defaults: d, fallback: false))
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2ErrorStates.isOn(defaults: d, fallback: false), "Stufe 1: nie")
    }

    func testTestArgumentIsInertByDefaultAndNeedsShotStage() throws {
        let d = try suite()
        XCTAssertNil(Z2ErrorStates.shot(defaults: d))
        d.set("offline", forKey: Z2ErrorStates.shotKey)
        XCTAssertNil(Z2ErrorStates.shot(defaults: d), "ohne -shotStage wirkungslos")
        d.set("2", forKey: "shotStage")
        XCTAssertEqual(Z2ErrorStates.shot(defaults: d), .offline)
        XCTAssertEqual(Z2ErrorStates.shotPhotoError(defaults: d), .offline)
        XCTAssertNil(Z2ErrorStates.shotBarcodeFailure(defaults: d))
        d.set("barcode", forKey: Z2ErrorStates.shotKey)
        XCTAssertEqual(Z2ErrorStates.shotBarcodeFailure(defaults: d), .unknown)
        XCTAssertNil(Z2ErrorStates.shotPhotoError(defaults: d))
        d.set("barcodeOffline", forKey: Z2ErrorStates.shotKey)
        XCTAssertEqual(Z2ErrorStates.shotBarcodeFailure(defaults: d), .offline)
        d.set("photo", forKey: Z2ErrorStates.shotKey)
        XCTAssertEqual(Z2ErrorStates.shotPhotoError(defaults: d), .server(retryable: true))
        d.set("unsinn", forKey: Z2ErrorStates.shotKey)
        XCTAssertNil(Z2ErrorStates.shot(defaults: d))
    }
}
