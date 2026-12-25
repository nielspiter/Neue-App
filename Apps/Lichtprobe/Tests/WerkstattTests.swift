import XCTest
import CoreImage
import SwiftUI
@testable import Lichtprobe

final class WerkstattTests: XCTestCase {
    private func frischeDefaults() -> UserDefaults {
        let name = "lichtprobe.test.\(UUID().uuidString)"
        return UserDefaults(suiteName: name)!
    }

    private func datum(_ tag: Int) -> Date {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c.date(from: DateComponents(year: 2026, month: 12, day: tag, hour: 12))!
    }

    func testFuenfGratisProWoche() {
        let k = WochenKontingent(defaults: frischeDefaults())
        let montag = datum(14)
        XCTAssertEqual(k.uebrig(montag), 5)
        for _ in 0..<5 { k.zaehle(montag) }
        XCTAssertEqual(k.uebrig(montag), 0)
        XCTAssertEqual(k.uebrig(datum(18)), 0, "gleiche Woche")
    }

    func testNeueWocheBeginntBeiNull() {
        let k = WochenKontingent(defaults: frischeDefaults())
        for _ in 0..<5 { k.zaehle(datum(14)) }
        XCTAssertEqual(k.uebrig(datum(21)), 5)
        k.zaehle(datum(21))
        XCTAssertEqual(k.uebrig(datum(21)), 4)
    }

    func testStufenText() {
        XCTAssertEqual(0.5.stufe, "½")
        XCTAssertEqual(1.0.stufe, "1")
        XCTAssertEqual(1.5.stufe, "1½")
        XCTAssertEqual(2.0.stufe, "2")
    }

    func testProbestreifenHatFuenfStufenUmDenVorschlag() {
        let befunde = [Befund(art: .dunkel, wert: 1.5)]
        let k = Korrektur.vorschlag(fuer: befunde)
        let stufen = Korrektur.probestreifen(k, art: .dunkel)
        XCTAssertEqual(stufen.map(\.belichtung), [0.5, 1.0, 1.5, 2.0, 2.5])
    }

    /// Die Beispielfotos zeigen wirklich, wofür sie auf den Bildschirmfotos stehen: gemessen, nicht vorgegeben.
    func testBeispielfotosHabenIhrenBefund() {
        func arten(_ name: String) -> [BefundArt] { BefundRegeln.befunde(aus: Bildwerk.labor.messen(Bildwerk.beispiel(name))).map(\.art) }
        XCTAssertEqual(Set(arten("kueste")), [.horizont, .dunkel])
        XCTAssertEqual(arten("brandung"), [.horizont])
        XCTAssertEqual(arten("hell"), [.hell])
        XCTAssertEqual(arten("kuehl"), [.zuBlau])
        XCTAssertEqual(arten("see"), [], "nichts zu richten")
    }

    func testErgebnisZeileSagtNurWasPassiertIst() {
        let dunkel = Befund(art: .dunkel, wert: 1), schief = Befund(art: .horizont, wert: 2.4)
        XCTAssertTrue(BefundText.gerichtet(dunkel, Korrektur(belichtung: 1)))
        XCTAssertFalse(BefundText.gerichtet(dunkel, Korrektur(belichtung: 0)))
        XCTAssertNotEqual(BefundText.ergebnis(dunkel, korrektur: Korrektur()), BefundText.erledigt(dunkel))
        XCTAssertTrue(BefundText.gerichtet(schief, Korrektur(drehungGrad: -2.4)))
        XCTAssertFalse(BefundText.gerichtet(schief, Korrektur(drehungGrad: 1)), "noch schiefer gedreht ist nicht „gerade gerichtet“")
    }

    // MARK: Sprache und Bezahlseite

    /// Nach einem Sprachwechsel kommen auch die Texte des Kerns (Bezahlseite) in der neuen Sprache.
    func testKernTexteFolgenDerGewaehltenSprache() {
        let vorher = UserDefaults.standard.string(forKey: AppSprache.key)
        defer { UserDefaults.standard.set(vorher, forKey: AppSprache.key) }
        var gesehen = Set<String>()
        for sprache in AppSprache.supported {
            UserDefaults.standard.set(sprache, forKey: AppSprache.key)
            let texte = AppRecipe.config.texts
            XCTAssertGreaterThan(texte.count, 100, "\(sprache): Übersetzung des Kerns gefunden")
            for key in ["paywall.cta.start", "paywall.fine.plain", "plan.yearly", "plan.lifetime", "paywall.unavailable"] {
                XCTAssertFalse((texte[key] ?? "").isEmpty, "\(sprache) \(key)")
            }
            gesehen.insert(texte["paywall.fine.plain"] ?? "")
            XCTAssertEqual(AppRecipe.paywall.headline, T("paywall.headline"))
        }
        XCTAssertEqual(gesehen.count, AppSprache.supported.count, "jede Sprache hat ihren eigenen Text")
    }

    /// Der Kern sagte „Auswertungen gehören zu Premium“. Hier sind fünf je Woche gratis.
    func testPreisHinweisNenntGratisBefunde() {
        XCTAssertEqual(AppRecipe.config.texts["onboarding.price.nofree"], T("kern.preis"))
        XCTAssertTrue(T("kern.preis").contains("5"))
    }

    func testBeispielpreiseSindStimmig() {
        let abo = AppRecipe.config.subscriptions
        XCTAssertLessThan(abo.sampleYearlyPrice, AppRecipe.beispielFuerImmer, "ein Jahr kostet weniger als für immer")
        XCTAssertLessThan(abo.sampleMonthlyPrice, abo.sampleYearlyPrice)
        XCTAssertLessThan(abo.sampleYearlyPrice / 12, abo.sampleMonthlyPrice)
    }

    func testErsparnisIstNachgerechnet() {
        XCTAssertEqual(Tarif.ersparnis(jahr: 24.99, monat: 3.99), 47, "24,99 statt 47,88: 47,8 %, abgerundet")
        XCTAssertEqual(Tarif.ersparnis(jahr: 30, monat: 5), 50)
        XCTAssertNil(Tarif.ersparnis(jahr: 48, monat: 4), "gleich teuer")
        XCTAssertNil(Tarif.ersparnis(jahr: 60, monat: 4))
        XCTAssertNil(Tarif.ersparnis(jahr: 10, monat: 0))
        XCTAssertEqual(Tarif.beispiele(AppRecipe.config.subscriptions).map(\.art), [.jahr, .immer, .monat])
    }

    func testKleingedrucktesNenntBetragUndTag() {
        let jahr = Tarif(art: .jahr, preis: "24,99 €"), immer = Tarif(art: .immer, preis: "49,99 €")
        XCTAssertEqual(jahr.kleingedrucktes(), T("voll.fein.abo", jahr.zeile))
        XCTAssertTrue(immer.kleingedrucktes().contains("49,99 €"))
        let mitTest = Tarif(art: .jahr, preis: "24,99 €", testTage: 7).kleingedrucktes(heute: datum(1))
        XCTAssertTrue(mitTest.contains(datum(8).local(date: .long, time: .omitted)), mitTest)
    }

    func testWiederherstellenOhneVerbindungBehauptetNichts() {
        XCTAssertEqual(AppRecipe.wiederhergestellt(.unreachable), T("profil.offline"))
        XCTAssertEqual(AppRecipe.wiederhergestellt(.notFound), T("profil.nichtsGefunden"))
        XCTAssertNil(AppRecipe.wiederhergestellt(.cancelled))
    }

    // MARK: Serie

    /// Jedes Foto, das einen Blick braucht, nennt seinen Grund.
    func testSerieNenntDenGrund() {
        func grund(_ b: [Befund]) -> SerienBild.Grund? {
            SerienBild(item: nil, vorschau: CIImage(color: .gray), vorher: UIImage(), nachher: UIImage(), befunde: b, korrektur: Korrektur()).grund
        }
        XCTAssertEqual(grund([Befund(art: .unscharf, wert: 2)]), .unscharf)
        XCTAssertEqual(grund([Befund(art: .horizont, wert: -4.3)]), .schief)
        XCTAssertEqual(grund([Befund(art: .hell, wert: 2, ausgebrannt: true)]), .ausgebrannt)
        XCTAssertNil(grund([Befund(art: .hell, wert: 2)]))
        for g in ["unscharf", "schief", "ausgebrannt"] {
            XCTAssertNotEqual(T("serie.kurz.\(g)"), "serie.kurz.\(g)")
            XCTAssertNotEqual(T("serie.grund.\(g)"), "serie.grund.\(g)")
        }
    }

    @MainActor
    func testSerienZahlenErgebenAlleFotos() {
        let bild = Bildwerk.verkleinert(Bildwerk.beispiel(), kante: 40), ui = UIImage()
        func foto(_ befunde: [Befund], _ k: Korrektur = Korrektur(), _ e: SerienBild.Entscheidung = .offen, gesichert: Bool = false) -> SerienBild {
            SerienBild(item: nil, vorschau: bild, vorher: ui, nachher: ui, befunde: befunde, korrektur: k, entscheidung: e, gesichert: gesichert)
        }
        let unscharf = [Befund(art: .unscharf, wert: 2)], dunkel = [Befund(art: .dunkel, wert: 1)]
        let serie = Serie()
        serie.bilder = [foto([]), foto([]), foto(unscharf), foto(dunkel, Korrektur(belichtung: 1)), foto(unscharf, Korrektur(), .weglassen),
                        foto(dunkel, Korrektur(belichtung: 1), .offen, gesichert: true)]
        let gruppen = Serie.gruppen(serie.bilder)
        XCTAssertEqual(gruppen.map(\.zahl).reduce(0, +), serie.bilder.count)
        XCTAssertEqual(gruppen.first { $0.lage == .gut }?.zahl, 2)
        XCTAssertTrue(serie.stand.contains(T("serie.stand.gut", 2)), serie.stand)
    }

    func testDeutlichSchiefesFotoWirdNichtUngesehenGedreht() {
        func braucht(_ grad: Double) -> Bool {
            SerienBild(item: nil, vorschau: CIImage(color: .gray), vorher: UIImage(), nachher: UIImage(),
                       befunde: [Befund(art: .horizont, wert: grad)], korrektur: Korrektur(drehungGrad: -grad)).brauchtBlick
        }
        XCTAssertTrue(braucht(3))
        XCTAssertTrue(braucht(-4.4))
        XCTAssertFalse(braucht(1.5))
    }
}
