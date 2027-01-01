import XCTest
import SwiftUI
@testable import Heimtunnel

/// Runde 9 der Funktionsprüfung (J3 bis J5) und die Design-Punkte dazu.
@MainActor
final class Runde10Tests: XCTestCase {
    // MARK: J3

    /// WireGuard, Notbremse an, Auto-Schutz aus: Das Zuhause fällt aus, die Erweiterung gibt frei, und die Mitteilung kommt.
    func testBescheidWoDieNotbremseNichtHaelt() {
        func haelt(_ auto: Bool, _ mobil: Bool, _ netz: NetzArt) -> Bool { Ausfallmeldung.haeltAn(notbremse: true, automatisch: auto, auchMobil: mobil, netz: netz) }
        for netz in NetzArt.allCases {
            XCTAssertFalse(haelt(false, true, netz), "ohne Auto-Schutz")
            XCTAssertFalse(Ausfallmeldung.haeltAn(notbremse: false, automatisch: true, auchMobil: true, netz: netz))
        }
        XCTAssertTrue(haelt(true, false, .wlan))
        XCTAssertFalse(haelt(true, false, .mobilfunk))
        XCTAssertTrue(haelt(true, true, .mobilfunk))
        XCTAssertFalse(haelt(true, true, .kabel), "für das Kabel gibt es keine Regel")
    }

    // MARK: J4

    /// Vom WLAN zu Hause ins Café: Bis die neue Prüfung fertig ist, steht nichts mehr von zu Hause da.
    func testVonWLANZuWLAN() {
        let daten = AppDaten(ablage: Ablage(ordner: FileManager.default.temporaryDirectory.appendingPathComponent("ht-\(UUID().uuidString)")))
        daten.letzterBefund = WLANBefund(name: "Daheim", sicherheit: .wpaPersonal, anmeldeseite: .keine, zuhause: .adresseGefunden, vertraut: true, netz: .wlan)
        daten.netzGewechselt(.wlan, neuerOrt: false)
        XCTAssertEqual(daten.letzterBefund?.name, "Daheim", "dasselbe Netz")
        daten.netzGewechselt(.wlan, neuerOrt: true)
        XCTAssertNil(daten.letzterBefund?.name)
        XCTAssertEqual(daten.letzterBefund?.sicherheit, .unbekannt)
        XCTAssertEqual(daten.letzterBefund?.vertraut, false)
        let auto = TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: UUID(), regelnAktiv: true, pausiert: false, zustand: .aus, befund: daten.letzterBefund)
        let lage = StartLage(zustand: .aus, befund: daten.letzterBefund, auto: auto)
        XCTAssertFalse(lage.alleKeys.contains("start.sentence.trusted"))
        XCTAssertEqual(lage.titelKey, "start.title.off")
    }

    func testWannEsEinAndererOrtIst() {
        XCTAssertTrue(NetzKennung.andererOrt(vorher: ["192.168.178.1", "fe80::1"], jetzt: ["10.0.0.1"]))
        XCTAssertFalse(NetzKennung.andererOrt(vorher: ["10.0.0.1"], jetzt: ["10.0.0.1", "10.8.0.1"]), "nur der Tunnel kam dazu")
        XCTAssertFalse(NetzKennung.andererOrt(vorher: ["10.0.0.1"], jetzt: []), "die Notbremse hält an oder das Netz ist kurz weg")
        XCTAssertFalse(NetzKennung.andererOrt(vorher: [], jetzt: ["10.0.0.1"]), "erste Messung")
    }

    // MARK: J5

    /// Ein Tunnel, der vor der Notbremse begann, belegt noch keinen Schutz; erst der nächste.
    func testNotbremseGiltErstFuerDieNaechsteVerbindung() {
        let an = Date(timeIntervalSince1970: 1_800_000_000)
        func gilt(_ aktiv: Bool, _ seit: Date?, _ verbunden: Date?) -> Bool { TunnelController.bremseGilt(aktiv: aktiv, seit: seit, verbundenSeit: verbunden) }
        XCTAssertFalse(gilt(true, an, an.addingTimeInterval(-60)))
        XCTAssertTrue(gilt(true, an, an.addingTimeInterval(5)))
        XCTAssertTrue(gilt(true, nil, an), "war schon immer an")
        XCTAssertTrue(gilt(true, an, nil), "kein Tunnel: Der nächste beginnt mit ihr")
        XCTAssertFalse(gilt(false, nil, an))
        let fritz = HomeTunnel(name: "Wien", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
        func satz(_ belegt: Bool) -> String? { StartLage(zustand: .verbunden, belegt: belegt, notbremse: true, auto: .an).satzKey }
        XCTAssertEqual(satz(StartAnsicht.istBelegt(fritz, notbremseAktiv: gilt(true, an, an.addingTimeInterval(-60)))), "start.sentence.tunnel")
        XCTAssertEqual(satz(StartAnsicht.istBelegt(fritz, notbremseAktiv: gilt(true, an, an.addingTimeInterval(5)))), "start.sentence.on")
    }

    // MARK: Design

    /// Die Röhre steht mittig: Über und unter ihr ist auf jedem iPhone fast gleich viel Luft, nirgends mehr als 95 pt.
    func testKeinLochUnterDerRoehre() {
        for (breite, hoehe) in [(375.0, 589.0), (375, 679), (390, 702), (393, 710), (402, 729), (430, 790), (440, 811)] as [(CGFloat, CGFloat)] {
            let platz = StartAnsicht.platz(CGSize(width: breite, height: hoehe)), m = RoehrenGroesse.start(platz, gross: false, mehrDarunter: false, steht: false).masse
            let luft = StartAnsicht.luftUeber(platz, hoehe: hoehe, mass: 1), wo = "\(breite) × \(hoehe)"
            // Text bis zur Wand (zwei Zeilen), Namen bis zur Haarlinie.
            let oben = (platz.klein ? 24 : 28) + luft + m.luft
            let unten = hoehe - StartAnsicht.kopfUndFuss(platz) - StartAnsicht.textHoehe(platz, mass: 1) - luft - m.hoehe - 30
            XCTAssertLessThanOrEqual(max(oben, unten), 95, wo)
            XCTAssertGreaterThanOrEqual(unten, 40, wo)
            XCTAssertLessThanOrEqual(abs(oben - unten), 24, wo)
            // Mit einem zweiten Knopf darunter (Fehlversuch) passt es ohne Rollen.
            XCTAssertGreaterThanOrEqual(unten - 38, 8, wo)
        }
        XCTAssertEqual(StartAnsicht.luftUeber(HTPlatz(klein: true, schmal: true), hoehe: 490, mass: 1), 0)
    }

    /// Größte Schrift: WLAN und Ziel stehen in einer Zeile, der Pfeil bleibt beim Ziel.
    func testWegBeiGroessterSchrift() {
        let weg = StreckeAnsicht.weg(von: "Café Lindeneck", nach: "FRITZ!Box Wien")
        XCTAssertEqual(weg.replacingOccurrences(of: "\u{2060}", with: ""), "Café Lindeneck →\u{00A0}FRITZ!Box Wien")
    }

    /// „Ferienwohnung“ passt auch auf 320 Breite in eine Zeile, und die Zeitwahl der Pause nennt keine leeren Minuten.
    func testLangesWortUndRundeStunden() {
        for breite in [280.0, 335, 362] as [CGFloat] {
            let schrift = HTRolle.name.schrift(HTPlatz(klein: breite < 340, schmal: breite < 300), gross: false, faktor: 1)
            let wort = HTMessung.laengstesWort("Ferienwohnung Attersee Südufer", punkt: schrift.punkt, gewicht: .semibold) + 1
            XCTAssertGreaterThanOrEqual(NamenReihe.zielPlatz(breite: breite, pfeil: 12, wort: wort), wort.rounded(.down), "\(breite)")
            XCTAssertLessThanOrEqual(NamenReihe.zielPlatz(breite: breite, pfeil: 12, wort: 500), breite / 2)
        }
        for dauer in AutoPause.wahl.dropFirst() {
            XCTAssertEqual(dauer.dauerText.filter(\.isNumber), String(Int(dauer / 3_600)))
        }
        XCTAssertEqual(TimeInterval(80 * 60).dauerText.filter(\.isNumber), "120", "1 Stunde und 20 Minuten")
        XCTAssertEqual(TimeInterval(30).dauerText.filter(\.isNumber), "1", "mindestens eine Minute")
    }

    /// Kein Stück ragt über den Umriss, auch nicht kurz vor Mitternacht; jedes ist gut zu sehen.
    func testMarkenBleibenInDerRoehre() {
        for breite in [280.0, 335, 362, 400] as [CGFloat] {
            for von in [0, 0.001, 0.5, 0.9972, 1] {
                for geschuetzt in [true, false] {
                    let (x, laenge) = Tagesstrahl.lage(TagesAbschnitt(von: von, bis: min(1, von + 0.0028), geschuetzt: geschuetzt), breite: breite)
                    XCTAssertGreaterThanOrEqual(x, Tagesstrahl.rand)
                    XCTAssertLessThanOrEqual(x + laenge, breite - Tagesstrahl.rand + 0.001)
                    XCTAssertGreaterThanOrEqual(laenge, geschuetzt ? 6 : 8)
                }
            }
            let ganz = Tagesstrahl.lage(TagesAbschnitt(von: 0, bis: 1, geschuetzt: true), breite: breite)
            XCTAssertEqual(ganz.x + ganz.laenge, breite - Tagesstrahl.rand, accuracy: 0.001)
        }
    }
}
