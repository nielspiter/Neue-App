import CoreGraphics
import CoreImage
import SwiftUI
import XCTest
@testable import Lichtprobe

/// Neue Gestaltung des Starts (`LookVariant.bold`): der Schalter, der Vergleich mit dem Beispiel und die Wörter im Befund.
final class LookVariantTests: XCTestCase {
    func testNeueGestaltungNurInTestversionen() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("", testBuild: true), .classic, "voreingestellt bleibt Bisher")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
    }

    func testGrosseSchriftRollt() {
        XCTAssertFalse(VergleichStart.rollt(.large, niedrig: true))
        XCTAssertTrue(VergleichStart.rollt(.xLarge, niedrig: true))
        XCTAssertFalse(VergleichStart.rollt(.xLarge, niedrig: false))
        XCTAssertTrue(VergleichStart.rollt(.accessibility5, niedrig: false))
    }

    /// Was im Beispiel steht („Zu dunkel, schief“, „Hell, gerade“), ist auch das, was die App dort misst und richtet.
    func testBeispielSagtWasDieAppMisst() throws {
        let anfang = VergleichStart.Stand.anfang, gemessen = VergleichStart.Stand.gemessen()
        XCTAssertEqual(Set(anfang.fehler), [.horizont, .dunkel])
        XCTAssertEqual(Set(gemessen.fehler), [.horizont, .dunkel])
        XCTAssertFalse(anfang.eigen, "trägt die Marke „Beispiel“")
        let bild = Bildwerk.beispiel(AppRecipe.beispielFotoNeu)
        let messung = Bildwerk.labor.messen(bild)
        let befunde: [Befund] = BefundRegeln.befunde(aus: messung).filter { !$0.art.istFarbe }
        let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
        XCTAssertEqual(BefundText.ergebnisSatz(befunde, korrektur: k), T("jetzt.dunkel.horizont"))
        let vorher = try XCTUnwrap(anfang.vorher), nachher = try XCTUnwrap(anfang.nachher)
        XCTAssertTrue(VergleichFoto.gleicheForm(vorher.size, nachher.size), "sonst passen die Hälften nicht aneinander")
        XCTAssertTrue(VergleichFoto.gleicheForm(vorher.size, bild.extent.size), "sonst springt das Foto, wenn es scharf wird")
        let horizont = try XCTUnwrap(messung.horizont)
        XCTAssertEqual(horizont.grad, 7, accuracy: 0.5, "auf der halben Breite muss man die Schieflage sofort sehen")
    }

    /// Das Beispiel der neuen Gestaltung ist dunkel, aber nicht grau: gleicher Befund wie bisher, tiefere Schatten. Nach dem Richten ist alles weg.
    func testNeuesBeispielIstDunkelAberNichtFlau() throws {
        func tiefe(_ bild: CIImage) -> Double { Raster.anteil(Bildwerk.labor.raster(bild).leuchtdichten(), 0.1) }
        let alt = Bildwerk.beispiel(AppRecipe.beispielFoto), neu = Bildwerk.beispiel(AppRecipe.beispielFotoNeu)
        let befunde: [Befund] = BefundRegeln.befunde(aus: Bildwerk.labor.messen(neu))
        XCTAssertEqual(Set(befunde.map(\.art)), [.horizont, .dunkel])
        XCTAssertLessThan(tiefe(neu), tiefe(alt) * 0.6)
        let gerichtet = Bildwerk.labor.anwenden(Korrektur.vorschlag(fuer: befunde, mitFarbe: false), auf: neu)
        XCTAssertFalse(BefundRegeln.befunde(aus: Bildwerk.labor.messen(gerichtet)).contains { $0.reparierbar })
        // Das fertige Paar zeigt, was die App rechnet.
        let fertig = try XCTUnwrap(Bildwerk.fertigesPaar(AppRecipe.beispielFotoNeu))
        let gerechnet = try XCTUnwrap(Bildwerk.beispielPaar(AppRecipe.beispielFotoNeu, licht: 0, kante: 1200))
        for (a, b) in [(fertig.vorher, gerechnet.vorher), (fertig.nachher, gerechnet.nachher)] {
            let links = CIImage(cgImage: try XCTUnwrap(a.cgImage)), rechts = CIImage(cgImage: try XCTUnwrap(b.cgImage))
            XCTAssertEqual(tiefe(links), tiefe(rechts), accuracy: 0.02)
            XCTAssertEqual(LichtMass(Bildwerk.labor.raster(links)).median, LichtMass(Bildwerk.labor.raster(rechts)).median, accuracy: 0.03)
        }
    }

    /// Je Hälfte genau eine Aussage; vom eigenen Foto wird rechts nichts behauptet.
    func testAussageJeHaelfte() {
        var stand = VergleichStart.Stand.anfang
        XCTAssertEqual(stand.links, T("start.beispiel.vorher"))
        XCTAssertEqual(stand.rechts, T("start.beispiel.nachher"))
        XCTAssertNotEqual(stand.links, "start.beispiel.vorher", "Text fehlt")
        XCTAssertNotEqual(stand.links, stand.rechts)
        stand.eigen = true
        XCTAssertEqual(stand.links, BefundText.satz([.horizont, .dunkel]))
        XCTAssertEqual(stand.rechts, T("ergebnis.nachher"), "die Restneigung ist nicht gespeichert")
        stand.fehler = []
        XCTAssertEqual(stand.links, T("ergebnis.vorher"), "nur von Hand geändert: nicht „Alles gut“")
    }

    /// Linie unter der Uhr, Griff mittig zwischen Uhr und weißer Fläche, Aussagen in ihrer Hälfte.
    func testPlatzImTitelbild() {
        let t = Titelbild(links: "a", rechts: "b", uhr: 59, verdeckt: 28)
        XCTAssertGreaterThan(t.linieAb, 59)
        XCTAssertEqual(t.griffMitte(489), 260, accuracy: 0.01)
        XCTAssertGreaterThanOrEqual(t.griffMitte(0), 59, "auch ohne Platz nicht über der Uhr")
        XCTAssertEqual(Titelbild.hoechstens(0), 0)
        let hoechstens: CGFloat = Titelbild.hoechstens(375)
        let lang: CGFloat = Titelbild.breite("Person im Schatten, Horizont schief", hoechstens: hoechstens)
        XCTAssertLessThanOrEqual(lang, hoechstens)
        XCTAssertTrue(Titelbild.sichtbar(platz: 375 / 2, text: hoechstens), "in der Mitte steht jede Aussage da")
        XCTAssertFalse(Titelbild.sichtbar(platz: 375 * 0.15, text: lang))
    }

    /// Auf dem kleinen iPhone bleibt über der weißen Fläche in jeder Sprache genug Foto, auch mit dem Satz zum Wochen-Rest.
    @MainActor
    func testWeisseFlaechePasstAufsKleineIPhone() {
        let alt = UserDefaults.standard.string(forKey: AppSprache.key)
        defer { UserDefaults.standard.set(alt, forKey: AppSprache.key) }
        let reste: [Int?] = [nil, 0, 2]
        for sprache in AppSprache.supported {
            UserDefaults.standard.set(sprache, forKey: AppSprache.key)
            for rest in reste {
                let blatt = StartBlatt(niedrig: true, rest: rest, pruefen: {}, beispiel: {})
                let host = UIHostingController(rootView: blatt.environment(\.dynamicTypeSize, .large))
                let hoehe: CGFloat = host.sizeThatFits(in: CGSize(width: 375, height: 2000)).height
                XCTAssertGreaterThan(hoehe, 180, sprache)
                // 667 hoch, davon 83 Menüleiste.
                let foto: CGFloat = 667 - 83 - hoehe
                XCTAssertGreaterThan(foto, 290, sprache)
            }
        }
    }

    /// Rollt die Seite, bleibt neben dem Foto Platz für die Frage.
    func testRollendesFotoLaesstPlatz() {
        for ganz in [CGFloat(667), 812, 956] {
            let niedrig = FotoMass.niedrig(ganz)
            let normal: CGFloat = VergleichStart.rollHoehe(ganz, niedrig: niedrig, gross: false)
            let gross: CGFloat = VergleichStart.rollHoehe(ganz, niedrig: niedrig, gross: true)
            XCTAssertLessThan(gross, normal)
            XCTAssertLessThan(normal, ganz * 0.5)
            XCTAssertGreaterThan(gross, 150)
        }
    }

    /// Neue Befundzeilen: beim Licht Worte statt Stufen, beim Horizont der Winkel; in jeder Sprache.
    func testBefundzeileSagtDieStaerkeInWorten() {
        let alt = UserDefaults.standard.string(forKey: AppSprache.key)
        defer { UserDefaults.standard.set(alt, forKey: AppSprache.key) }
        for sprache in AppSprache.supported {
            UserDefaults.standard.set(sprache, forKey: AppSprache.key)
            for art in [BefundArt.dunkel, .hell, .gesichtImSchatten] {
                let wenig = Befund(art: art, wert: 1), viel = Befund(art: art, wert: 2)
                XCTAssertEqual(BefundText.wirkung(wenig), BefundText.handlung(art), sprache)
                XCTAssertNotEqual(BefundText.wirkung(viel), BefundText.handlung(art), sprache)
                XCTAssertFalse(BefundText.wirkung(viel).hasPrefix("handlung."), "\(sprache): Text fehlt")
                XCTAssertEqual(BefundText.wertKurz(viel), "", sprache)
            }
            let schief = Befund(art: .horizont, wert: 7)
            XCTAssertEqual(BefundText.wirkung(schief), BefundText.handlung(.horizont), sprache)
            XCTAssertEqual(BefundText.wertKurz(schief), BefundText.wert(schief), sprache)
        }
    }

    /// „Schräg richten“ klang wie das Gegenteil von „Gerade drehen“.
    func testPerspektiveHeisstNichtWieGeradeDrehen() {
        for key in ["entzerren.knopf.neu", "entzerren.knopf.kurz"] {
            XCTAssertNotEqual(T(key), key)
            XCTAssertNotEqual(T(key), BefundText.handlung(.horizont))
        }
    }
}
