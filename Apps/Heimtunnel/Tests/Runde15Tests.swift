import AVFoundation
import StoreKit
import XCTest
@testable import Heimtunnel

/// Runde 15: andere Kalender, nichts Eingegebenes geht verloren, Sichern scheitert nie still, kein ewiges „Preis wird geladen“.
@MainActor
final class Runde15Tests: XCTestCase {
    private func ordner() -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ht-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func speicher() throws -> UserDefaults {
        let name = "test.runde15.\(UUID().uuidString)"
        addTeardownBlock { UserDefaults.standard.removePersistentDomain(forName: name) }
        return try XCTUnwrap(UserDefaults(suiteName: name))
    }

    private func zuhause() -> HomeTunnel {
        HomeTunnel(name: "FRITZ!Box", art: .fritzIPSec, serverAdresse: "abc123.myfritz.net", konto: "anna", gruppe: "anna")
    }

    // MARK: Kalender des iPhones

    func testDatumIstUeberallGregorianisch() throws {
        let wien = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        for art in [Calendar.Identifier.gregorian, .islamicUmmAlQura, .buddhist, .japanese] {
            var geraet = Calendar(identifier: art)
            geraet.timeZone = wien
            geraet.firstWeekday = 2
            let kalender = Calendar.gregorianisch(geraet: geraet)
            XCTAssertEqual(kalender.identifier, .gregorian)
            XCTAssertEqual(kalender.timeZone, wien)
            XCTAssertEqual(kalender.firstWeekday, 2)
            // 30.12.2026, 12 Uhr in Wien.
            let teile = kalender.dateComponents([.year, .month, .day], from: Date(timeIntervalSince1970: 1_798_628_400))
            XCTAssertEqual([teile.year, teile.month, teile.day], [2026, 12, 30], "\(art)")
        }
        XCTAssertEqual(Date.FormatStyle.dateTime.day().inApp.calendar.identifier, .gregorian)
    }

    // MARK: Einrichten

    func testAngefangenesEinrichtenBleibtOhneGeheimnisse() throws {
        let d = try speicher()
        XCTAssertNil(EinrichtungsEntwurf.laden(d))
        let e = EinrichtungsEingabe(name: "FRITZ!Box", art: .fritzIPSec, serverAdresse: "abc123.myfritz.net", konto: "anna",
                                    kennwort: "Beispiel27", gruppe: "", geheimnis: "Beispiel27Muster")
        EinrichtungsEntwurf(e, erledigt: ["adresse", "konto"]).sichern(d)
        let entwurf = try XCTUnwrap(EinrichtungsEntwurf.laden(d))
        XCTAssertEqual([entwurf.eingabe.name, entwurf.eingabe.serverAdresse, entwurf.eingabe.konto], ["FRITZ!Box", "abc123.myfritz.net", "anna"])
        XCTAssertEqual(entwurf.erledigt, ["adresse", "konto"])
        XCTAssertEqual([entwurf.eingabe.kennwort, entwurf.eingabe.geheimnis], ["", ""])
        // Kennwort und Schlüssel stehen auch nicht versteckt in den Einstellungen.
        let text = String(decoding: try XCTUnwrap(d.data(forKey: EinrichtungsEntwurf.schluessel)), as: UTF8.self)
        XCTAssertFalse(text.contains("Beispiel27"))
        // Alles wieder leer: Dann bleibt auch kein Entwurf.
        EinrichtungsEntwurf(EinrichtungsEingabe(), erledigt: []).sichern(d)
        XCTAssertNil(EinrichtungsEntwurf.laden(d))
    }

    func testAbbrechenFragtNurWennEtwasVerlorenGinge() {
        typealias Anfang = EinrichtenAnsicht.Anfang
        var neu = Anfang()
        XCTAssertFalse(EinrichtenAnsicht.istOffen(neu, anfang: Anfang(), bearbeiten: false))
        neu.eingabe.serverAdresse = "abc123.myfritz.net"
        XCTAssertFalse(EinrichtenAnsicht.istOffen(neu, anfang: Anfang(), bearbeiten: false), "Die Adresse merkt sich der Entwurf")
        neu.eingabe.kennwort = "Beispiel27"
        XCTAssertTrue(EinrichtenAnsicht.istOffen(neu, anfang: Anfang(), bearbeiten: false))
        XCTAssertTrue(EinrichtenAnsicht.istOffen(Anfang(wireGuard: "[Interface]"), anfang: Anfang(), bearbeiten: false))
        // Beim Ändern zählt jede Abweichung, ein bloßes Öffnen nicht.
        XCTAssertFalse(EinrichtenAnsicht.istOffen(neu, anfang: neu, bearbeiten: true))
        var anders = neu
        anders.eingabe.name = "Ferienhaus"
        XCTAssertTrue(EinrichtenAnsicht.istOffen(anders, anfang: neu, bearbeiten: true))
    }

    // MARK: Sichern

    func testSichernScheitertNieStillUndWirdNachgeholt() throws {
        let ort = ordner()
        // Wo der Ordner stehen soll, liegt eine Datei: Schreiben ist unmöglich.
        try Data().write(to: ort)
        let daten = AppDaten(ablage: Ablage(ordner: ort))
        XCTAssertFalse(daten.sichernGescheitert)
        daten.aufnehmen(zuhause())
        XCTAssertTrue(daten.sichernGescheitert)
        // Einmal gesagt genügt, solange es dieselbe Lage ist.
        daten.sichernGescheitert = false
        daten.vertrautHinzufuegen("Zuhause-WLAN")
        XCTAssertFalse(daten.sichernGescheitert)
        // Wieder Platz: Beim Zurückkommen ist alles da.
        try FileManager.default.removeItem(at: ort)
        daten.nachsichern()
        let wieder = AppDaten(ablage: Ablage(ordner: ort))
        XCTAssertEqual(wieder.zuhause.map(\.name), ["FRITZ!Box"])
        XCTAssertEqual(wieder.autoSchutz.vertrauteWLANs, ["Zuhause-WLAN"])
    }

    func testUnlesbareDateiBleibtAlsKopie() throws {
        let ort = ordner()
        try FileManager.default.createDirectory(at: ort, withIntermediateDirectories: true)
        let kaputt = Data("{\"zuhause\": 7}".utf8)
        try kaputt.write(to: ort.appendingPathComponent("daten.json"))
        let daten = AppDaten(ablage: Ablage(ordner: ort))
        XCTAssertTrue(daten.zuhause.isEmpty)
        daten.aufnehmen(zuhause())
        XCTAssertEqual(try Data(contentsOf: ort.appendingPathComponent("daten-beschaedigt.json")), kaputt)
        XCTAssertEqual(AppDaten(ablage: Ablage(ordner: ort)).zuhause.count, 1)
    }

    /// Nach dem Neustart ist die Datei gesperrt, bis das iPhone einmal entsperrt ist: Ein leerer Stand überschreibt sie nie.
    func testGesperrteDateiWirdNieUeberschrieben() throws {
        let ort = ordner()
        AppDaten(ablage: Ablage(ordner: ort)).aufnehmen(zuhause())
        let datei = ort.appendingPathComponent("daten.json").path
        try FileManager.default.setAttributes([.posixPermissions: 0o000], ofItemAtPath: datei)
        let daten = AppDaten(ablage: Ablage(ordner: ort))
        XCTAssertTrue(daten.zuhause.isEmpty)
        daten.vertrautHinzufuegen("Zuhause-WLAN")
        daten.aufnehmen(HomeTunnel(name: "Ferien", art: .ikev2, serverAdresse: "x.dyndns.org", konto: "a", gruppe: ""))
        XCTAssertTrue(daten.sichernGescheitert)
        try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: datei)
        daten.nachsichern()
        XCTAssertEqual(daten.zuhause.map(\.name), ["FRITZ!Box", "Ferien"])
        let wieder = AppDaten(ablage: Ablage(ordner: ort))
        XCTAssertEqual(wieder.zuhause.map(\.name), ["FRITZ!Box", "Ferien"])
        XCTAssertEqual(wieder.autoSchutz.vertrauteWLANs, ["Zuhause-WLAN"])
    }

    // MARK: Kauf, Kamera

    func testAbgebrocheneAnmeldungIstKeinFehler() {
        XCTAssertNil(PlusStore.hinweis(nach: StoreKitError.userCancelled))
        XCTAssertEqual(PlusStore.hinweis(nach: StoreKitError.unknown), "pay.restore.failed")
        XCTAssertEqual(PlusStore.hinweis(nach: URLError(.notConnectedToInternet)), "pay.restore.failed")
    }

    func testGesperrteKameraWirdErklaert() {
        XCTAssertTrue(WireGuardQRSucher.istAus(.denied))
        XCTAssertTrue(WireGuardQRSucher.istAus(.restricted))
        XCTAssertFalse(WireGuardQRSucher.istAus(.notDetermined))
        XCTAssertFalse(WireGuardQRSucher.istAus(.authorized))
    }

    func testNeueTexteInAllenSprachen() {
        let vorher = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
        defer { UserDefaults.standard.set(vorher, forKey: AppLanguageChoice.storageKey) }
        for sprache in AppLanguageChoice.supported {
            UserDefaults.standard.set(sprache, forKey: AppLanguageChoice.storageKey)
            for key in ["save.failed.title", "save.failed.text", "setup.discard.title", "setup.discard.confirm", "setup.discard.keep", "pay.retry",
                        "pay.price.missing", "wg.camera.off", "wg.camera.settings"] { XCTAssertNotEqual(T(key), key, sprache) }
            XCTAssertTrue(T("profile.trusted.undo", "Café").contains("Café"), sprache)
        }
    }
}
