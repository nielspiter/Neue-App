import XCTest
import Photos
import AVFoundation
import UIKit
import PhotoCore
@testable import Wiederwert

/// Paket WW-0059: ruhige Hinweise, wenn beim Teilen etwas nicht klappt. Drei Fälle, je mit eigenem Test:
/// Teilen-Menü abgebrochen, App der Plattform fehlt (Webseite öffnen), Fotozugriff fürs Sichern verweigert.
/// Alles nur mit neuer Oberfläche; mit ausgeschalteter bleibt die alte Fassung wie sie war.
final class WW0059ShareFailureTests: XCTestCase {
    private func assertReadable(_ notice: QuietNotice, file: StaticString = #filePath, line: UInt = #line) {
        for text in [notice.title, notice.body, notice.actionTitle] {
            XCTAssertFalse(text.isEmpty, file: file, line: line)
            XCTAssertFalse(text.hasPrefix("share."), "Übersetzung fehlt: \(text)", file: file, line: line)
            XCTAssertFalse(text.hasPrefix("quiet."), "Übersetzung fehlt: \(text)", file: file, line: line)
        }
    }

    // MARK: Fall 1: Teilen-Menü abgebrochen

    func testAbbruchGiltNichtAlsUebergeben() {
        let first = ShareFailure.afterShare(completed: false, surfaceOn: true, wasHandedOver: false)
        XCTAssertFalse(first.handedOver, "abgebrochen: nichts gilt als übergeben")
        XCTAssertEqual(first.failure, .cancelled)
        // Wer schon vorher übergeben hatte, bleibt bei diesem Stand (kein Rückschritt).
        let again = ShareFailure.afterShare(completed: false, surfaceOn: true, wasHandedOver: true)
        XCTAssertTrue(again.handedOver)
        XCTAssertEqual(again.failure, .cancelled)
    }

    func testDurchgefuehrtesTeilenGiltAlsUebergeben() {
        let done = ShareFailure.afterShare(completed: true, surfaceOn: true, wasHandedOver: false)
        XCTAssertTrue(done.handedOver)
        XCTAssertNil(done.failure)
    }

    func testAlteOberflaecheBleibtUnveraendert() {
        let off = ShareFailure.afterShare(completed: false, surfaceOn: false, wasHandedOver: false)
        XCTAssertTrue(off.handedOver, "alt: gilt wie bisher sofort als übergeben")
        XCTAssertNil(off.failure)
        for failure in [ShareFailure.cancelled, .appMissing, .photoDenied] {
            XCTAssertNil(failure.notice(platformName: "Vinted", surfaceOn: false))
        }
        XCTAssertNil(ShareFailure.afterSaveFailed(status: .denied, surfaceOn: false))
        XCTAssertNil(PlatformOpening.web.failure(surfaceOn: false))
    }

    /// Der Stand des Teils (Stapel) ändert sich durch einen Abbruch nicht: weder die Stufe noch „Inserat fertig“.
    func testAbbruchLaesstStandDesTeilsUnveraendert() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: Data([1]), strategy: .fair)
        item.stage = .priced
        let before = item.listingReadyAt
        XCTAssertNil(before)
        // Das Teilen setzt „Inserat fertig“; der Abbruch nimmt es zurück.
        item.listingReadyAt = .now
        item.listingReadyAt = ShareFailure.readyAt(previous: before, current: item.listingReadyAt, completed: false, surfaceOn: true)
        XCTAssertNil(item.listingReadyAt)
        XCTAssertEqual(item.stage, .priced, "nichts gilt als übergeben oder online")
        // Hatte das Teil das Datum schon, bleibt genau dieses.
        let earlier = Date(timeIntervalSince1970: 1_000)
        XCTAssertEqual(ShareFailure.readyAt(previous: earlier, current: .now, completed: false, surfaceOn: true), earlier)
        // Durchgeführt oder alte Oberfläche: der jetzige Wert gilt.
        let now = Date()
        XCTAssertEqual(ShareFailure.readyAt(previous: nil, current: now, completed: true, surfaceOn: true), now)
        XCTAssertEqual(ShareFailure.readyAt(previous: nil, current: now, completed: false, surfaceOn: false), now)
    }

    func testAbbruchHinweisIstRuhigUndHatEinenSchliessenKnopf() {
        let notice = ShareFailure.cancelled.notice(platformName: "Vinted", surfaceOn: true)
        XCTAssertNotNil(notice)
        guard let notice else { return }
        assertReadable(notice)
        XCTAssertEqual(notice.action, .dismiss)
        XCTAssertFalse(notice.body.localizedCaseInsensitiveContains("online"), "nichts behaupten, was nicht stimmt")
    }

    // MARK: Fall 2: App der Plattform fehlt

    func testFehlendeAppOeffnetDieWebseite() async {
        var calls: [(URL, Bool)] = []
        let result = await PlatformOpening.open(.vinted) { url, appOnly in
            calls.append((url, appOnly))
            return !appOnly   // nur die Webseite lässt sich öffnen
        }
        XCTAssertEqual(result, .web)
        XCTAssertEqual(calls.count, 2)
        XCTAssertEqual(calls[0].0, ListingPlatform.vinted.sellURL, "immer die feste Adresse der Plattform")
        XCTAssertTrue(calls[0].1, "erst nur die App")
        XCTAssertEqual(calls[1].0, ListingPlatform.vinted.sellURL)
        XCTAssertFalse(calls[1].1, "dann die Webseite")
    }

    func testVorhandeneAppOeffnetNurDieApp() async {
        var calls = 0
        let result = await PlatformOpening.open(.ebay) { _, _ in calls += 1; return true }
        XCTAssertEqual(result, .app)
        XCTAssertEqual(calls, 1)
        XCTAssertNil(result.failure(surfaceOn: true), "kein Hinweis, wenn die App aufgeht")
    }

    func testNichtsOeffnetSichMeldetFehlgeschlagen() async {
        let result = await PlatformOpening.open(.kleinanzeigen) { _, _ in false }
        XCTAssertEqual(result, .failed)
        // WW-0165: nicht mehr still, eigener Hinweis.
        XCTAssertEqual(result.failure(surfaceOn: true), .openFailed)
    }

    func testFehlendeAppZeigtRuhigenHinweisMitPlattformname() {
        XCTAssertEqual(PlatformOpening.web.failure(surfaceOn: true), .appMissing)
        let notice = ShareFailure.appMissing.notice(platformName: "Vinted", surfaceOn: true)
        XCTAssertNotNil(notice)
        guard let notice else { return }
        assertReadable(notice)
        XCTAssertTrue(notice.title.contains("Vinted"))
        XCTAssertTrue(notice.body.contains("Vinted"))
        XCTAssertEqual(notice.action, .dismiss)
    }

    // MARK: Fall 3: Fotozugriff verweigert

    func testVerweigerterFotozugriffZeigtHinweisMitWegZuDenEinstellungen() {
        for status in [PHAuthorizationStatus.denied, .restricted] {
            XCTAssertEqual(ShareFailure.afterSaveFailed(status: status, surfaceOn: true), .photoDenied)
        }
        let notice = ShareFailure.photoDenied.notice(platformName: "eBay", surfaceOn: true)
        XCTAssertNotNil(notice)
        guard let notice else { return }
        assertReadable(notice)
        XCTAssertEqual(notice.action, .openSettings)
        XCTAssertTrue(notice.body.contains("eBay"))
    }

    func testErlaubterFotozugriffMeldetKeinenZugriffsHinweis() {
        for status in [PHAuthorizationStatus.authorized, .limited, .notDetermined] {
            XCTAssertNil(ShareFailure.afterSaveFailed(status: status, surfaceOn: true), "anderer Grund: bisheriger Hinweis bleibt")
        }
    }

    func testEinstellungenWegFuehrtNichtZuUnbekanntenAdressen() {
        XCTAssertFalse(UIApplication.openSettingsURLString.isEmpty)
        XCTAssertNotNil(URL(string: UIApplication.openSettingsURLString))
    }

    // MARK: Kamera

    /// Nur eine verweigerte Kamera zeigt den Hinweis statt der schwarzen Systemkamera; beim ersten Mal fragt iOS.
    @MainActor
    func testVerweigerteKameraBleibtNichtSchwarz() {
        XCTAssertTrue(RetakeCamera.isBlocked(.denied))
        XCTAssertTrue(RetakeCamera.isBlocked(.restricted))
        XCTAssertFalse(RetakeCamera.isBlocked(.notDetermined))
        XCTAssertFalse(RetakeCamera.isBlocked(.authorized))
        XCTAssertNotEqual(CoreText.current("capture.denied"), "capture.denied")
    }

    /// Der Hinweis nennt die Mediathek: Ihr Knopf steht darunter und liefert ein lesbares Foto, ein kaputtes meldet er.
    @MainActor
    func testVerweigerteKameraBietetDieMediathek() throws {
        XCTAssertNotEqual(T("flow.step.photos.library"), "flow.step.photos.library")
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 30), format: format)
        let data = renderer.jpegData(withCompressionQuality: 0.9) { $0.fill(CGRect(x: 0, y: 0, width: 40, height: 30)) }
        let image = try XCTUnwrap(RetakeCamera.libraryImage(data))
        XCTAssertGreaterThan(image.size.width, 0)
        XCTAssertNil(RetakeCamera.libraryImage(Data([1, 2, 3])))
        XCTAssertNil(RetakeCamera.libraryImage(nil))
    }

    // MARK: Texte

    func testAlleTexteSindUebersetzt() {
        for key in ["share.cancelled.title", "share.cancelled.body", "share.appMissing.title", "share.appMissing.body",
                    "share.photoDenied.title", "share.photoDenied.body", "share.photoDenied.action"] {
            XCTAssertNotEqual(T(key, "Vinted"), key, key)
        }
    }
}
