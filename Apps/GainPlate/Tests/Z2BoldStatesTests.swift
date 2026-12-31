import XCTest
import PhotoCore
@testable import GainPlate

/// Neue Gestaltung (`LookVariant`): Karte „Foto noch nicht eingetragen“ und Seite „Strichcode unbekannt“.
@MainActor
final class Z2BoldStatesTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func notice(_ card: PendingCard, _ error: AnalysisError? = nil, camera: Bool = true) -> Z2PhotoNotice? {
        Z2PhotoNotice.make(card: card, error: error, canTakePhoto: camera)
    }

    func testRunningAndReadyPhotosKeepTheirCard() {
        XCTAssertNil(notice(.running))
        XCTAssertNil(notice(.ready))
    }

    func testRetryStaysFirstWhereItHelps() throws {
        for error in [AnalysisError.offline, .server(retryable: true), .unreadable] {
            let card = try XCTUnwrap(notice(.failed, error))
            XCTAssertEqual(card.primary, .retry)
            XCTAssertEqual(card.secondary, .enterOtherWay)
            XCTAssertTrue(card.warnsPhotoIsLost)
            XCTAssertNil(card.detail)
        }
        XCTAssertEqual(notice(.failed), notice(.failed, .server(retryable: true)))
    }

    func testLimitExplainsAndOffersOnlyTheOtherWay() throws {
        for error in [AnalysisError.rateLimited, .notConfigured] {
            let card = try XCTUnwrap(notice(.failed, error))
            XCTAssertEqual(card.primary, .enterOtherWay)
            XCTAssertNil(card.secondary)
            XCTAssertNotNil(card.detail)
            XCTAssertFalse(card.warnsPhotoIsLost)
        }
    }

    func testRejectedPhotoKeepsItsTipAndGetsANextStep() throws {
        let card = try XCTUnwrap(notice(.rejected(tip: "Tipp")))
        XCTAssertEqual(card.reason, "Tipp")
        XCTAssertEqual(card.primary, .newPhoto)
        XCTAssertEqual(card.secondary, .enterOtherWay)
        let without = try XCTUnwrap(notice(.rejected(tip: "Tipp"), camera: false))
        XCTAssertEqual(without.primary, .enterOtherWay)
        XCTAssertNil(without.secondary)
    }

    func testBarsFollowTheDigits() throws {
        let expected = "10100011010100111001100100100110100001001110101010100111010100001000100100100011101001110010101"
        XCTAssertEqual(Z2BarcodeBars.modules("4001234567890"), expected)
        XCTAssertEqual(Z2BarcodeBars.modules("012345678905"), Z2BarcodeBars.modules("0012345678905"))
        XCTAssertEqual(try XCTUnwrap(Z2BarcodeBars.modules("96385074")).count, 67)
        for other in ["", "123", "14001234567897", "40012345678x0"] { XCTAssertNil(Z2BarcodeBars.modules(other)) }
    }

    func testStepsMatchTheMainButton() {
        func first(_ failure: NewBarcodeLogic.Failure, camera: Bool) -> String? {
            Z2BarcodeSteps.keys(for: NewBarcodeLogic.options(for: failure, cameraAvailable: camera).first).first
        }
        XCTAssertEqual(first(.unknown, camera: true), "z2b.code.step.camera")
        XCTAssertEqual(first(.unknown, camera: false), "z2b.code.step.write")
        XCTAssertNil(first(.offline, camera: true))
    }

    func testWordsInEveryLanguage() throws {
        let keys: [String] = ["photo.title", "photo.note", "photo.new", "code.check", "code.body", "code.step.camera", "code.step.write",
                              "code.step.name", "code.step.amount"].map { "z2b." + $0 }
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let url = root.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
            let words: [String: String] = try String(contentsOf: url, encoding: .utf8).propertyListFromStringsFileFormat()
            for key in keys {
                let text: String = try XCTUnwrap(words[key], "\(language) \(key)")
                XCTAssertFalse(text.isEmpty || text.contains("–") || text.contains("—"), "\(language) \(key)")
            }
        }
    }

    func testTodaysPagesStayWithoutTheSwitch() throws {
        let today = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewTodayView.swift"), encoding: .utf8)
        XCTAssertTrue(today.contains("guard isBold, Z2ErrorStates.isOn() else { return nil }"))
        let barcode = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewBarcodeFlowView.swift"), encoding: .utf8)
        XCTAssertTrue(barcode.contains("if LookVariant.isBold(lookVariant), Z2ErrorStates.isOn() {"))
    }
}
