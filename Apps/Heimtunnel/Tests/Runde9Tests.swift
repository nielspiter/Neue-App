import XCTest
import SwiftUI
@testable import Heimtunnel

/// Neue Regeln der Oberfläche H2.
@MainActor
final class Runde9Tests: XCTestCase {
    private var wien: Calendar {
        var k = Calendar(identifier: .gregorian)
        k.timeZone = TimeZone(identifier: "Europe/Vienna") ?? .current
        return k
    }

    private func zeit(_ tag: Int, _ stunde: Int, _ minute: Int = 0) throws -> Date {
        try XCTUnwrap(wien.date(from: DateComponents(year: 2026, month: 12, day: tag, hour: stunde, minute: minute)))
    }

    private func befund(_ s: WLANSicherheit, portal: AnmeldeseitenBefund = .keine) -> WLANBefund {
        WLANBefund(name: "Café", sicherheit: s, anmeldeseite: portal, zuhause: .adresseGefunden, vertraut: false)
    }

    // MARK: Tagebuch, eine Quelle

    /// 23:56 + 150 Minuten = 4 + 146. Die Summe ist die Addition der Zeilen, und jede Zeile hat genau ein Stück im Bild.
    func testTagebuchLaesstSichNachrechnen() throws {
        let zug = TagebuchEintrag(beginn: try zeit(23, 23, 56), wlanName: "ÖBB Railjet", dauer: 9_000, geschuetzt: true, automatisch: false)
        let bib = TagebuchEintrag(beginn: try zeit(24, 7, 40), wlanName: "Bibliothek", dauer: 2_700, geschuetzt: true, automatisch: true)
        let cafe = TagebuchEintrag(beginn: try zeit(23, 19, 5), wlanName: "Café", dauer: 5_400, geschuetzt: true, automatisch: true)
        let hotel = TagebuchEintrag(beginn: try zeit(23, 14, 10), wlanName: "Hotel", dauer: 0, geschuetzt: false)
        let g = Tagebuch(eintraege: [zug, bib, cafe, hotel]).nachTagen(kalender: wien)
        XCTAssertEqual(g.map { $0.eintraege.map(\.minuten) }, [[45, 146], [4, 90, 0]])
        XCTAssertEqual(g.map(\.summe), [191 * 60, 94 * 60])
        for tag in g {
            XCTAssertEqual(tag.summe, TimeInterval(tag.eintraege.filter(\.geschuetzt).map(\.minuten).reduce(0, +) * 60))
            XCTAssertEqual(tag.abschnitte(kalender: wien).count, tag.eintraege.count)
        }
        // „seit gestern“ heute, „über Mitternacht“ gestern statt der Startart.
        let heute = g[0].eintraege[1], gestern = g[1].eintraege[0]
        XCTAssertEqual(TagebuchAnsicht.zusaetze(heute, in: g[0], heute: true, mitZiel: false), [T("diary.mode.manual"), T("diary.since")])
        XCTAssertEqual(TagebuchAnsicht.zusaetze(heute, in: g[0], heute: false, mitZiel: false).last, T("diary.since.before"))
        XCTAssertEqual(TagebuchAnsicht.zusaetze(gestern, in: g[1], heute: false, mitZiel: false), [T("diary.goeson")])
        XCTAssertEqual(TagebuchAnsicht.zusaetze(hotel, in: g[1], heute: false, mitZiel: false), [])
    }

    /// Auch mit krummen Sekunden ergeben die gezeigten Zeilen die gezeigte Summe.
    func testSummeMitSekunden() throws {
        let a = TagebuchEintrag(beginn: try zeit(22, 8), wlanName: "A", dauer: 44 * 60 + 40, geschuetzt: true)
        let b = TagebuchEintrag(beginn: try zeit(22, 10), wlanName: "B", dauer: 26 * 60 + 40, geschuetzt: true)
        let c = TagebuchEintrag(beginn: try zeit(22, 12), wlanName: "C", dauer: 20, geschuetzt: true)
        let g = try XCTUnwrap(Tagebuch(eintraege: [a, b, c]).nachTagen(kalender: wien).first)
        XCTAssertEqual(g.eintraege.map(\.minuten), [1, 26, 44])
        XCTAssertEqual(g.summe, 71 * 60)
    }

    func testVerbindungUeberDreiTage() throws {
        let lang = TagebuchEintrag(beginn: try zeit(20, 22), wlanName: nil, dauer: 28 * 3_600, geschuetzt: true)
        let g = Tagebuch(eintraege: [lang]).nachTagen(kalender: wien)
        XCTAssertEqual(g.map(\.summe), [2 * 3_600, 24 * 3_600, 2 * 3_600])
        XCTAssertEqual(g.map { $0.seitGestern.count }, [1, 1, 0])
        XCTAssertEqual(g.map { $0.ueberMitternacht.count }, [0, 1, 1])
    }

    /// Die „12“ steht genau unter der Mitte der Röhre, Zahlen und Stücke haben denselben Maßstab.
    func testAchseDesTages() throws {
        let g = TagesGruppe(tag: try zeit(22, 0), eintraege: [])
        for breite in [280.0, 335, 353] as [CGFloat] {
            let uhren = Tagesstrahl.uhrzeiten(g, kalender: wien)
            XCTAssertEqual(uhren.map(\.stunde), [0, 6, 12, 18, 24])
            XCTAssertEqual(Tagesstrahl.mitte(uhren[2], breite: breite), breite / 2, accuracy: 0.5)
            XCTAssertEqual(Tagesstrahl.mitte(uhren[1], breite: breite), breite / 4, accuracy: 0.5)
            let mittag = TagebuchEintrag(beginn: try zeit(22, 12), wlanName: nil, dauer: 3_600, geschuetzt: true)
            XCTAssertEqual(Tagesstrahl.lage(g.abschnitt(mittag, kalender: wien), breite: breite).x, breite / 2, accuracy: 0.01)
        }
        XCTAssertEqual(Tagesstrahl.stelle(try zeit(22, 18), kalender: wien), 0.75, accuracy: 0.0001)
    }

    /// Uhrzeiten wie in der Statusleiste: „7:40“, Mitternacht „0:00“, zweistellige Stunden unverändert.
    func testUhrzeitOhneFuehrendeNull() throws {
        for (stunde, minute) in [(0, 0), (7, 40), (9, 5), (19, 5)] {
            let d = try XCTUnwrap(Calendar.current.date(bySettingHour: stunde, minute: minute, second: 0, of: Date()))
            let text = d.uhrzeit
            XCTAssertFalse(text.hasPrefix("0") && text.dropFirst().first?.isNumber == true, text)
            XCTAssertTrue(text.contains(String(format: "%02d", minute)), text)
        }
    }

    // MARK: Unterwegs

    /// Grün und „Tunnel steht“ nur, wenn auch das Internet hindurchläuft.
    func testWertDerPruefzeile() {
        func wert(_ b: WLANBefund, _ verbunden: Bool = false, _ nur: Bool = false) -> String { StartAnsicht.pruefWert(b, verbunden: verbunden, nurHeimnetz: nur).key }
        XCTAssertEqual(wert(befund(.offen)), "check.val.open")
        XCTAssertEqual(wert(befund(.wep)), "check.val.weak")
        XCTAssertEqual(wert(befund(.wpaPersonal)), "check.val.locked")
        XCTAssertEqual(wert(befund(.unbekannt)), "check.val.unknown")
        XCTAssertEqual(wert(befund(.keinWLAN)), "check.val.none")
        XCTAssertEqual(wert(befund(.offen, portal: .vermutet)), "check.val.portal")
        XCTAssertEqual(wert(befund(.offen), true), "check.val.on")
        XCTAssertEqual(wert(befund(.offen), true, true), "check.val.open")
        XCTAssertTrue(StartAnsicht.pruefWert(befund(.offen), verbunden: true, nurHeimnetz: false).gruen)
        XCTAssertFalse(StartAnsicht.pruefWert(befund(.offen), verbunden: true, nurHeimnetz: true).gruen)
        for key in ["check.val.open", "check.val.weak", "check.val.locked", "check.val.unknown", "check.val.none", "check.val.portal", "check.val.on"] {
            XCTAssertNotEqual(T(key), key)
        }
    }

    /// Jede Störung hat ihr eigenes Bild; ein Deckel nur, wo die Notbremse wirklich hält.
    func testBilderDerNotbremse() {
        XCTAssertEqual(RoehrenArt.von(.verbindet, fehler: false, unterbrochen: true, bremse: true), .gesperrt)
        XCTAssertEqual(RoehrenArt.von(.verbindet, fehler: false, unterbrochen: true, still: true), .still)
        XCTAssertEqual(RoehrenArt.von(.aus, fehler: true, bremse: true), .hotel)
        XCTAssertEqual(RoehrenArt.von(.aus, fehler: false, bremse: true), .gesperrt)
        XCTAssertEqual(RoehrenArt.von(.verbunden, fehler: false, bremse: true), .steht)
        XCTAssertEqual(RoehrenArt.von(.verbindet, fehler: false, bremse: true), .baut, "beim ersten Aufbau wächst die Röhre")
        XCTAssertEqual(RoehrenArt.allCases.filter(\.hatDeckel), [.gesperrt, .hotel])
    }

    /// Vor der Anmeldeseite widersprechen sich Kopf und Satz nicht; ausgeschaltet bleibt ausgeschaltet.
    func testKopfVorDerAnmeldeseite() {
        let portal = befund(.offen, portal: .vermutet)
        func kopf(_ auto: TunnelBedienung.AutoStand, _ weg: TunnelController.AnmeldeWeg) -> String {
            StartLage(zustand: .aus, befund: portal, auto: auto, weg: weg).kopfKey
        }
        XCTAssertEqual(kopf(.startetGleich, .ruht(ueberall: false, notbremse: false)), "route.phone.autopaused")
        XCTAssertEqual(kopf(.ruht, .ruht(ueberall: false, notbremse: true)), "route.phone.autopaused")
        XCTAssertEqual(kopf(.startetGleich, .wartet), "route.phone.autopaused")
        XCTAssertEqual(kopf(.aus, .frei), "route.phone.autooff")
        XCTAssertEqual(kopf(.nochAn, .wartet), "route.phone.autostill")
        XCTAssertEqual(StartLage(zustand: .aus, befund: befund(.offen), auto: .startetGleich).kopfKey, "route.phone.autoon")
    }

    /// Namen unter der Röhre: kein Überlappen, nichts über dem Rand, der Ort so nah an der Mitte wie möglich.
    func testNamenUnterDerRoehre() {
        for breite in [280.0, 335, 353] as [CGFloat] {
            for (telefon, ziel, eine) in [(43.0, 100.0, 86.0), (43, 128, 240), (43, 60, 200), (43, 128, 30)] as [(CGFloat, CGFloat, CGFloat)] {
                let links = telefon + 12, rechts = breite - 12 - min(ziel, breite * 0.4 - 12) - 12
                let b = NamenReihe.mitte(breite: breite, links: links, rechts: rechts, eine: eine)
                XCTAssertGreaterThan(b, 0)
                // Er liegt zwischen den Nachbarn; ist es dort eng, mitten im freien Platz statt dicht an einem.
                let m = NamenReihe.ortMitte(breite: breite, links: links, rechts: rechts, weite: b)
                XCTAssertGreaterThanOrEqual(m - b / 2, links - 0.01)
                XCTAssertLessThanOrEqual(m + b / 2, rechts + 0.01)
                if m != breite / 2 { XCTAssertEqual(m - b / 2 - links, rechts - m - b / 2, accuracy: 0.01) }
                XCTAssertLessThanOrEqual(b, rechts - links + 0.01)
                XCTAssertLessThanOrEqual(b, breite * 0.4 + 0.01)
            }
        }
        XCTAssertEqual("WIFIonICE-Gastzugang_Bibliothek-Nord".unterRoehre.filter { $0 == "\u{200B}" }.count, 3)
        XCTAssertEqual("Café Hawelka".unterRoehre, "Café Hawelka".nurAmLeerzeichen)
        XCTAssertEqual("Donaudampfschifffahrtsgesellschaft".unterRoehre, "Donaudampfschifffahrtsgesellschaft", "bricht notfalls im Wort")
    }

    // MARK: Einrichten, Ich, Prüfung

    func testSchritteBeimEinrichten() throws {
        XCTAssertNil(EinrichtenAnsicht.stand(.frage, bearbeiten: false))
        let neu: [EinrichtenAnsicht.Seite] = [.anleitung, .adresse, .zugang], drei: [EinrichtenAnsicht.Seite] = [.adresse, .zugang, .name]
        for (nr, seite) in neu.enumerated() {
            let s = try XCTUnwrap(EinrichtenAnsicht.stand(seite, bearbeiten: false))
            XCTAssertEqual([s.fertig, s.von], [nr, 3])
        }
        XCTAssertNil(EinrichtenAnsicht.stand(.name, bearbeiten: false), "neu wird nach keinem Namen gefragt")
        for (nr, seite) in drei.enumerated() {
            let s = try XCTUnwrap(EinrichtenAnsicht.stand(seite, bearbeiten: true))
            XCTAssertEqual([s.fertig, s.von], [nr, 3])
        }
        XCTAssertEqual(EinrichtenAnsicht.stand(.gelesen, bearbeiten: false)?.fertig, 1)
        XCTAssertTrue(T("setup.step", 2, 3).contains("2") && T("setup.step", 2, 3).contains("3"))
    }

    func testWannDerAutoSchutzNichtGreift() {
        let alle = GrenzenBlatt.faelle(mobilfunk: false, kommtVonSelbst: false)
        XCTAssertEqual(alle.map(\.titel), ["limit.home", "limit.portal", "profile.trusted", "profile.cellular.row", "limit.pause"])
        XCTAssertFalse(GrenzenBlatt.faelle(mobilfunk: true, kommtVonSelbst: false).map(\.titel).contains("profile.cellular.row"))
        XCTAssertEqual(GrenzenBlatt.faelle(mobilfunk: true, kommtVonSelbst: true)[1].satz, "limit.portal.sub.wg")
        for fall in alle { XCTAssertNotEqual(T(fall.titel), fall.titel); XCTAssertNotEqual(T(fall.satz), fall.satz) }
    }

    func testRatInDerPruefung() {
        XCTAssertEqual(WLANAnsicht.ratKey(befund(.offen)), "check.advice.bank")
        XCTAssertEqual(WLANAnsicht.ratKey(befund(.offen, portal: .vermutet)), "check.advice.portal")
        XCTAssertEqual(WLANAnsicht.ratKey(befund(.wpaPersonal)), "check.advice.tunnel")
        // K3: Kommt der Tunnel von selbst, verlangt der Rat keinen Tipp. Was vorher zu lösen ist, bleibt.
        XCTAssertEqual(WLANAnsicht.ratKey(befund(.wpaPersonal), startetVonSelbst: true), "start.auto.soon")
        XCTAssertEqual(WLANAnsicht.ratKey(befund(.offen, portal: .vermutet), startetVonSelbst: true), "check.advice.portal")
        XCTAssertEqual(WLANAnsicht.ratKey(befund(.offen), startetVonSelbst: true), "check.advice.bank")
    }

    /// Feste Wörter brechen nie in sich, der Text selbst bleibt gleich.
    func testFesteWoerter() {
        let s = "Der Auto-Schutz mit FRITZ!Box und Wi-Fi zu Hause".fest
        XCTAssertFalse(s.contains("Auto-S") || s.contains("FRITZ!B") || s.contains("Wi-F"))
        XCTAssertEqual(s.replacingOccurrences(of: "\u{2060}", with: "").replacingOccurrences(of: "\u{00A0}", with: " "), "Der Auto-Schutz mit FRITZ!Box und Wi-Fi zu Hause")
    }
}
