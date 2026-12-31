import SwiftUI
import XCTest
@testable import Heimtunnel

/// Runde 16: neue Gestaltung vor dem ersten Einrichten und bei „Zuhause antwortet nicht“.
@MainActor
final class Runde16Tests: XCTestCase {
    private func zuhause(_ art: TunnelArt) -> HomeTunnel {
        HomeTunnel(name: "Zuhause", art: art, serverAdresse: "abc.myfritz.net", konto: "anna", gruppe: "anna")
    }

    private func befund(_ sicherheit: WLANSicherheit, anmeldeseite: AnmeldeseitenBefund = .keine) -> WLANBefund {
        WLANBefund(name: "Café", sicherheit: sicherheit, anmeldeseite: anmeldeseite, zuhause: .adresseGefunden)
    }

    func testAppStoreZeigtImmerDieBisherige() {
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("unbekannt", testBuild: true), .classic)
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false))
    }

    func testAbgehaktIstNurWasDiePruefungGefundenHat() {
        let home = zuhause(.fritzIPSec)
        let gefunden = StartHilfe.keineAntwort(home, befund: .adresseGefunden)
        XCTAssertEqual(gefunden.map(\.titelKey), ["check.home.found.short", "fail.router", "fail.vpn"])
        XCTAssertEqual(StartHilfe.nummern(gefunden), [nil, 1, 2])
        for stand in [ZuhauseBefund.nichtGefunden, .nichtGeprueft, nil] as [ZuhauseBefund?] {
            let punkte = StartHilfe.keineAntwort(home, befund: stand)
            XCTAssertEqual(punkte.first?.titelKey, "fail.address")
            XCTAssertEqual(StartHilfe.nummern(punkte), [1, 2, 3])
        }
        XCTAssertEqual(StartHilfe.nummern(StartHilfe.keineAntwort(home, befund: .erreichbar)), [nil, nil, 1])
    }

    func testDerLetzteSchrittPasstZurArt() {
        XCTAssertEqual(StartHilfe.keineAntwort(zuhause(.wireGuard), befund: nil).last?.titelKey, "fail.vpn.wg")
        XCTAssertEqual(StartHilfe.keineAntwort(zuhause(.ikev2), befund: nil).last?.titelKey, "fail.vpn.ike")
        var ohneAdresse = zuhause(.wireGuard)
        ohneAdresse.serverAdresse = " "
        XCTAssertEqual(StartHilfe.keineAntwort(ohneAdresse, befund: .adresseGefunden).count, 2)
    }

    func testNurKeineAntwortBekommtDieNeueSeite() {
        func lage(_ fehler: String?, zustand: TunnelZustand = .aus, _ b: WLANBefund? = nil, netzDa: Bool = true) -> StartLage {
            StartLage(zustand: zustand, fehlerKey: fehler, netzDa: netzDa, befund: b)
        }
        let key = "error.server.noanswer"
        XCTAssertTrue(StartHilfe.zeigtKeineAntwort(lage(key, befund(.offen))))
        XCTAssertFalse(StartHilfe.zeigtKeineAntwort(lage(nil, befund(.offen))))
        XCTAssertFalse(StartHilfe.zeigtKeineAntwort(lage("error.other", befund(.offen))))
        XCTAssertFalse(StartHilfe.zeigtKeineAntwort(lage(key, zustand: .verbindet, befund(.offen))))
        XCTAssertFalse(StartHilfe.zeigtKeineAntwort(lage(key, befund(.offen, anmeldeseite: .vermutet))), "Die Anmeldeseite geht vor")
        XCTAssertFalse(StartHilfe.zeigtKeineAntwort(lage(key, befund(.offen), netzDa: false)))
    }

    func testOffenesWLANStehtAuchOhneZuhauseDa() {
        XCTAssertEqual(StartHilfe.schutzOhneZuhause(befund(.offen)), .offen)
        XCTAssertEqual(StartHilfe.schutzOhneZuhause(befund(.wep)), .schwach)
        XCTAssertNil(StartHilfe.schutzOhneZuhause(befund(.wpaPersonal)))
        XCTAssertNil(StartHilfe.schutzOhneZuhause(nil))
    }

    func testAlleTexteSindDa() {
        let arten: [HilfePunkt] = TunnelArt.allCases.flatMap { art -> [HilfePunkt] in
            StartHilfe.keineAntwort(zuhause(art), befund: nil) + StartHilfe.keineAntwort(zuhause(art), befund: .erreichbar)
        }
        for punkt in StartHilfe.ersterStart + arten {
            XCTAssertNotEqual(T(punkt.titelKey), punkt.titelKey)
            if let key = punkt.satzKey { XCTAssertNotEqual(punkt.satz, key) }
        }
    }
}
