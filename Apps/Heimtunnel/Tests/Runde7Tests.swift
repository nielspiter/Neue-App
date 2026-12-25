import XCTest
import SwiftUI
import NetworkExtension
@testable import Heimtunnel

/// H7: Endet der Schutz, ohne dass jemand hinsieht, sagt es eine Mitteilung.
final class AusfallmeldungTests: XCTestCase {
    private final class Attrappe: MeldeZentrale {
        var gezeigt: [Ausfallmeldung.Text] = []
        var weg = 0
        func zeigen(_ text: Ausfallmeldung.Text) { gezeigt.append(text) }
        func zurueckziehen() { weg += 1 }
    }

    private let echt = Ausfallmeldung.zentrale
    private let zentrale = Attrappe()
    private let text = Ausfallmeldung.Text(titel: "Tunnel beendet", satz: "Dein Zuhause antwortet nicht.")

    override func setUp() {
        VerbindungsProtokoll.testAblage = [:]
        Ausfallmeldung.zentrale = zentrale
    }

    override func tearDown() {
        VerbindungsProtokoll.testAblage = nil
        Ausfallmeldung.zentrale = echt
    }

    func testEineMitteilungJeAusfall() {
        Ausfallmeldung.einschalten(text)
        Ausfallmeldung.beendet(.aufgegeben, angehalten: false)
        Ausfallmeldung.beendet(.aufgegeben, angehalten: false)
        XCTAssertEqual(zentrale.gezeigt, [text])
        XCTAssertEqual(zentrale.weg, 0)
        // Das Zuhause antwortet wieder: Die Mitteilung verschwindet, der nächste Ausfall ist ein neuer.
        Ausfallmeldung.vergessen()
        Ausfallmeldung.vergessen()
        XCTAssertEqual(zentrale.weg, 1)
        Ausfallmeldung.beendet(.aufgegeben, angehalten: false)
        XCTAssertEqual(zentrale.gezeigt.count, 2)
    }

    func testKeineBeiTrennenVonHandMitNotbremseOderOhneJa() {
        Ausfallmeldung.beendet(.aufgegeben, angehalten: false)
        XCTAssertTrue(zentrale.gezeigt.isEmpty, "ohne Ja kommt nichts")
        Ausfallmeldung.einschalten(text)
        Ausfallmeldung.beendet(.getrennt, angehalten: false)
        Ausfallmeldung.beendet(.aufgegeben, angehalten: true)
        XCTAssertTrue(zentrale.gezeigt.isEmpty)
        // Nichts davon verbraucht die eine Mitteilung des nächsten Ausfalls.
        Ausfallmeldung.beendet(.aufgegeben, angehalten: false)
        XCTAssertEqual(zentrale.gezeigt.count, 1)
        Ausfallmeldung.ausschalten()
        XCTAssertFalse(Ausfallmeldung.istAn)
        XCTAssertEqual(zentrale.weg, 1)
        XCTAssertEqual(VerbindungsProtokoll.testAblage?.isEmpty, true)
    }

    /// „Tagebuch leeren“ nimmt die Mitteilung und ihren Merker mit. Der Wunsch nach Mitteilungen ist eine Einstellung und bleibt.
    func testTagebuchLeerenRaeumtDieMitteilungAuf() {
        Ausfallmeldung.einschalten(text)
        Ausfallmeldung.beendet(.aufgegeben, angehalten: false)
        VerbindungsProtokoll.leeren(laeuft: false)
        XCTAssertEqual(zentrale.weg, 1)
        XCTAssertEqual(VerbindungsProtokoll.testAblage.map { Array($0.keys) }, [Ausfallmeldung.textKonto])
        XCTAssertTrue(Ausfallmeldung.istAn)
    }

    /// Steht der Tunnel wieder, zieht auch die App die Mitteilung zurück.
    @MainActor
    func testHandschlagZiehtZurueck() {
        Ausfallmeldung.einschalten(text)
        Ausfallmeldung.beendet(.aufgegeben, angehalten: false)
        TunnelController().zustandSetzen(.verbunden, seit: Date())
        XCTAssertEqual(zentrale.weg, 1)
    }

    /// Gefragt wird nach dem ersten gelungenen Verbinden, nur bei WireGuard, und nach einer Antwort nie wieder.
    @MainActor
    func testWannGefragtWird() {
        XCTAssertTrue(TunnelController.fragtNachBescheid(.verbunden, wireGuard: true, gefragt: false, an: false))
        for z in [TunnelZustand.aus, .verbindet, .trennt, .nichtEingerichtet] {
            XCTAssertFalse(TunnelController.fragtNachBescheid(z, wireGuard: true, gefragt: false, an: false))
        }
        XCTAssertFalse(TunnelController.fragtNachBescheid(.verbunden, wireGuard: false, gefragt: false, an: false), "iOS sagt keiner App Bescheid")
        XCTAssertFalse(TunnelController.fragtNachBescheid(.verbunden, wireGuard: true, gefragt: true, an: false), "Nein heißt nein")
        XCTAssertFalse(TunnelController.fragtNachBescheid(.verbunden, wireGuard: true, gefragt: false, an: true))
    }

    @MainActor
    func testNeinFragtNichtBeiIOSNach() async {
        let werte = UserDefaults.standard, vorher = werte.object(forKey: TunnelController.bescheidSchluessel)
        defer { werte.set(vorher, forKey: TunnelController.bescheidSchluessel) }
        let tunnel = TunnelController()
        await tunnel.bescheidSetzen(false)
        XCTAssertTrue(tunnel.bescheidGefragt)
        XCTAssertFalse(tunnel.bescheidAn)
        XCTAssertFalse(tunnel.bescheidGesperrt)
        XCTAssertTrue(TunnelController().bescheidGefragt, "bleibt nach einem Neustart")
        tunnel.bescheidVergessen()
        XCTAssertFalse(TunnelController().bescheidGefragt)
        for key in ["lost.notif.title", "lost.notif.body", "lost.ask.title", "lost.ask.text", "lost.row"] { XCTAssertNotEqual(T(key), key) }
    }
}

/// H8 bis H11 und die Anmeldeseite.
@MainActor
final class Runde7Tests: XCTestCase {
    private func um(_ s: Double) -> Date { Date(timeIntervalSince1970: 1_800_000_000 + s) }

    private func befund(_ s: WLANSicherheit, portal: AnmeldeseitenBefund = .keine) -> WLANBefund {
        WLANBefund(name: "Café", sicherheit: s, anmeldeseite: portal, zuhause: .adresseGefunden, vertraut: false)
    }

    /// H10: Nie länger als zwei Minuten.
    func testPausenHoechstensZweiMinuten() {
        XCTAssertEqual(Versuchspause.stufen.max(), 120)
        XCTAssertEqual(Versuchspause.stufen, Versuchspause.stufen.sorted())
    }

    /// H8: Ohne Regeln des Auto-Schutzes gibt es keine Pause. Der Merker folgt jedem Umschalten, die Kennung des Zuhauses bleibt.
    func testMerkerFuerDieErweiterung() {
        let an = TunnelController.mitAutoMerker(["id": "A"], an: true), aus = TunnelController.mitAutoMerker(an, an: false)
        XCTAssertEqual(an["id"] as? String, "A")
        XCTAssertEqual((an[Versuchspause.autoMerker] as? NSNumber)?.boolValue, true)
        XCTAssertEqual(aus["id"] as? String, "A")
        XCTAssertEqual((aus[Versuchspause.autoMerker] as? NSNumber)?.boolValue, false)
        XCTAssertEqual((TunnelController.mitAutoMerker(nil, an: true)[Versuchspause.autoMerker] as? NSNumber)?.boolValue, true)
        // Der Schalter in den iOS-Einstellungen gilt dann wie ein Tipp.
        let pause = Versuchspause(fehlversuche: 5, zuletzt: um(0), netz: "cafe")
        XCTAssertTrue(Versuchspause.ablehnen(pause, netz: "cafe", vonHand: false, notbremse: false, jetzt: um(30)))
        XCTAssertFalse(Versuchspause.ablehnen(pause, netz: "cafe", vonHand: false, notbremse: false, automatisch: false, jetzt: um(30)))
    }

    /// H9: Der Ausweg im Hotel steht da, wo er gebraucht wird.
    func testNotbremseImHotel() {
        XCTAssertTrue(Schutzlage.fragtNachHotel(.angehalten, gescheitert: true, befund: befund(.offen)))
        XCTAssertTrue(Schutzlage.fragtNachHotel(.angehalten, gescheitert: true, befund: befund(.unbekannt)))
        XCTAssertTrue(Schutzlage.fragtNachHotel(.angehalten, gescheitert: true, befund: nil))
        XCTAssertFalse(Schutzlage.fragtNachHotel(.angehalten, gescheitert: true, befund: befund(.keinWLAN)))
        XCTAssertFalse(Schutzlage.fragtNachHotel(.angehalten, gescheitert: false, befund: befund(.offen)))
        XCTAssertFalse(Schutzlage.fragtNachHotel(.offen, gescheitert: true, befund: befund(.offen)))
    }

    /// H11: Im Mobilfunk, den der Auto-Schutz auslässt, gibt der Tunnel das Internet nach einer Minute frei. „Angehalten“ wäre falsch.
    func testNotbremseOhneRegelHaeltNicht() {
        func lage(_ auto: TunnelBedienung.AutoStand) -> Schutzlage? {
            let haelt = Schutzlage.haelt(notbremse: true, nurHeimnetz: false, zustand: .verbindet, auto: auto)
            return Schutzlage.von(.verbindet, unterbrochen: true, gescheitert: false, haelt: haelt, belegt: true, nurHeimnetz: false, netzDa: true, befund: befund(.keinWLAN))
        }
        for auto in [TunnelBedienung.AutoStand.nurWLAN, .vertraut, .pausiert, .aus, .nichtEingerichtet] { XCTAssertEqual(lage(auto), .still, "\(auto)") }
        for auto in [TunnelBedienung.AutoStand.bereit, .versucht, .startetGleich, .nochAn] { XCTAssertEqual(lage(auto), .angehalten, "\(auto)") }
        let mobil = TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: UUID(), regelnAktiv: true, pausiert: false, zustand: .verbindet,
                                              befund: befund(.keinWLAN), mobilfunk: false)
        XCTAssertEqual(lage(mobil), .still)
        XCTAssertEqual(StartAnsicht.unterbrochenKey(netzDa: true, haelt: false, wireGuard: true, nurHeimnetz: false), "start.lost.release")
    }

    // MARK: D1: Anmeldeseite

    /// Während der Anmeldung darf nichts die Seite festhalten, und der Satz verspricht nur, was danach wirklich passiert.
    func testWegZurAnmeldeseite() {
        XCTAssertEqual(TunnelController.anmeldeWeg(regelnAktiv: false, wireGuard: true, notbremse: false), .frei)
        XCTAssertEqual(TunnelController.anmeldeWeg(regelnAktiv: true, wireGuard: true, notbremse: false), .wartet)
        // Runde 8, I1: Es ruht nicht mehr alles, sondern nur dieses WLAN. Der Weg sagt darum dazu, was ruht (mehr in `AnmeldeAusnahmeTests`).
        XCTAssertEqual(TunnelController.anmeldeWeg(regelnAktiv: true, wireGuard: true, notbremse: true), .ruht(ueberall: false, notbremse: true), "die Notbremse sperrt auch Safari")
        XCTAssertEqual(TunnelController.anmeldeWeg(regelnAktiv: true, wireGuard: false, notbremse: false), .ruht(ueberall: false, notbremse: false), "iOS hält sich an keine Pause")
        XCTAssertTrue(T("start.portal.free").contains(T("start.portal.done")), "der Satz nennt den Knopf beim Namen")
        // Die Erweiterung lehnt Starts des Auto-Schutzes in diesem Netz zwei Minuten lang ab, danach nicht mehr; ein Tipp gilt sofort.
        let pause = Versuchspause.fuerAnmeldung(netz: "hotel", jetzt: um(0))
        XCTAssertTrue(Versuchspause.ablehnen(pause, netz: "hotel", vonHand: false, notbremse: false, jetzt: um(110)))
        XCTAssertFalse(Versuchspause.ablehnen(pause, netz: "hotel", vonHand: false, notbremse: false, jetzt: um(121)))
        XCTAssertFalse(Versuchspause.ablehnen(pause, netz: "hotel", vonHand: true, notbremse: false, jetzt: um(5)))
        XCTAssertFalse(Versuchspause.ablehnen(pause, netz: "daheim", vonHand: false, notbremse: false, jetzt: um(5)))
        // Unverschlüsselt, sonst kann das WLAN seine Seite nicht zeigen.
        XCTAssertEqual(WLANPruefung.pruefSeite?.scheme, "http")
        XCTAssertEqual(WLANPruefung.pruefSeite?.host, "captive.apple.com")
    }

    /// Runde 8, I1: Die Anmeldung ist keine Pause mehr, sondern eine eigene Ausnahme. Eine selbst gewählte Pause bleibt davon unberührt, und
    /// ein Neustart der App vergisst die Ausnahme nicht (sonst bliebe sie bei iOS stehen).
    func testAnmeldungUndPauseSindZweiDinge() {
        let werte = UserDefaults.standard
        defer {
            AnmeldeAusnahme.loeschen()
            werte.removeObject(forKey: AutoPause.speicherSchluessel)
        }
        let ausnahme = AnmeldeAusnahme(wlan: "Hotel", jetzt: Date(), notbremse: true)
        ausnahme.sichern()
        let tunnel = TunnelController()
        XCTAssertEqual(tunnel.anmeldung, ausnahme)
        tunnel.pauseAbgleichen(regelnVorhanden: true, eingeschaltet: true)
        XCTAssertFalse(tunnel.autoPausiert)
        XCTAssertEqual(AnmeldeAusnahme.laden(), ausnahme)
    }

    func testTuerIstEinEigenesBild() {
        XCTAssertEqual(RoehrenArt.von(.aus, fehler: true, anmelden: true), .tuer)
        XCTAssertEqual(RoehrenArt.von(.verbunden, fehler: false, anmelden: true), .steht)
        XCTAssertEqual(RoehrenArt.von(.verbindet, fehler: false, anmelden: true), .baut)
        XCTAssertFalse(RoehrenArt.tuer.istGruen)
        for breite in [320.0, 375, 440] as [CGFloat] {
            for groesse in [RoehrenGroesse.gross, .halbgross, .mittel, .kompakt, .klein, .winzig] {
                let m = groesse.masse, feld = breite - 2 * HTStyle.Mass.rand, tuer = feld / 2 - m.tuerBreite / 2
                XCTAssertGreaterThan(tuer, m.links + m.halbBreit + 10, "\(breite) \(groesse)")
                XCTAssertLessThan(tuer + m.tuerBreite, m.rechts(feld) - m.halbBreit - 10, "\(breite) \(groesse)")
            }
        }
    }

    // MARK: D2: Der Tag als Tunnel

    func testTippFindetDenEintrag() throws {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        let tag = try XCTUnwrap(utc.date(from: DateComponents(year: 2026, month: 12, day: 22)))
        func eintrag(_ stunde: Double, _ dauer: Double, _ geschuetzt: Bool) -> TagebuchEintrag {
            TagebuchEintrag(beginn: tag.addingTimeInterval(stunde * 3_600), wlanName: "X", dauer: dauer * 3_600, geschuetzt: geschuetzt)
        }
        let frueh = eintrag(6, 2, true), mittag = eintrag(12, 0, false), nacht = eintrag(23.9, 0, false)
        let gruppe = TagesGruppe(tag: tag, eintraege: [nacht, mittag, frueh])
        func treffer(_ x: CGFloat) -> UUID? { Tagesstrahl.eintrag(bei: CGPoint(x: x, y: 240), in: gruppe, kalender: utc) }
        XCTAssertEqual(treffer(70), frueh.id)
        XCTAssertEqual(treffer(50), frueh.id, "etwas daneben genügt")
        XCTAssertEqual(treffer(135), mittag.id)
        XCTAssertEqual(treffer(238), nacht.id)
        XCTAssertNil(treffer(5))
        XCTAssertNil(treffer(180))
        // Runde 9 (Design D6): Ohne Tunnel ist es ein Punkt von 8 pt in der Röhre, seine Mitte auf der Uhrzeit, statt eines Strichs darüber hinaus.
        let teil = TagesAbschnitt(von: 0.5, bis: 0.5007, geschuetzt: false)
        XCTAssertEqual(Tagesstrahl.lage(teil, breite: 320).laenge, 8)
        XCTAssertEqual(Tagesstrahl.lage(teil, breite: 320).x + 4, 160)
        XCTAssertEqual(Tagesstrahl.ueberstand, 4)
        XCTAssertGreaterThanOrEqual(22 + 2 * Tagesstrahl.ueberstand + 2 * 7, 44, "Tippfläche")
    }

    // MARK: D3: größte Schrift

    /// Die Röhre ist in jedem Zustand gleich niedrig, mit Luft über der Wand.
    func testRoehreBeiGroessterSchrift() {
        // H2: 138 statt 84 (kleines iPhone 74), weil die Zeilen darunter jetzt fest über dem Knopf stehen und der Rat kürzer ist.
        for klein in [false, true] {
            let groesse = RoehrenGroesse.start(HTPlatz(klein: klein), gross: true, mehrDarunter: false, steht: false)
            XCTAssertLessThanOrEqual(groesse.hoehe, klein ? 84 : 140)
            XCTAssertGreaterThanOrEqual(groesse.masse.oben, 12)
        }
    }
}
