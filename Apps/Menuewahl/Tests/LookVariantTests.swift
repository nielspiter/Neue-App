import SwiftData
import UIKit
import XCTest
@testable import Menuewahl

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, wann „Noch nichts gewählt“ erscheint, und die Teller auf dem Tisch.
@MainActor
final class LookVariantTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_797_000_000)

    private func demo() throws -> MenuAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: DemoMenu.file(for: "de"), withExtension: "json"))
        return try JSONDecoder().decode(MenuAnalysis.self, from: Data(contentsOf: url)).cleaned
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let suite = "mw.look"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        defaults.set("big", forKey: Hunger.storageKey)
        ProfileScreen.resetSettings(defaults)
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
        XCTAssertNil(defaults.object(forKey: Hunger.storageKey))
    }

    func testOpenMenuOnlyWhileFreshAndUndecided() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let analysis = try demo()
        let visit = Visit(analysis: analysis, goal: .lighter, photo: nil)
        container.mainContext.insert(visit)
        visit.date = now.addingTimeInterval(-3600)
        XCTAssertNil(OffeneKarte.offen(nil, now: now))
        XCTAssertTrue(OffeneKarte.offen(visit, now: now) === visit)
        XCTAssertNil(OffeneKarte.offen(visit, now: now.addingTimeInterval(6 * 3600)), "nach dem Essen nicht mehr")
        visit.choose(analysis.top[0])
        XCTAssertNil(OffeneKarte.offen(visit, now: now))
        visit.clearChoice()
        XCTAssertNotNil(OffeneKarte.offen(visit, now: now), "Wahl zurückgenommen")
    }

    /// Mit Allergie nennt die Seite sie, und „Passt“ steht bei keinem Gericht allein.
    func testOpenMenuAlwaysAsksAboutAllergies() throws {
        let analysis = try demo()
        let person = DinerProfile(goal: .lighter, restrictions: [.nuts])
        XCTAssertTrue(analysis.warnung(person)?.lowercased().contains(Restriction.nuts.short.lowercased()) ?? false)
        for dish in analysis.top {
            XCTAssertTrue(dish.shortReason(analysis.person(person, fuer: dish)).contains(T("result.askfirst")), dish.dish)
        }
        XCTAssertNil(analysis.warnung(DinerProfile(goal: .lighter, restrictions: [])), "dann steht der allgemeine Satz da")
    }

    func testLimitsNameAllergiesAndDislikes() {
        let nuts = T("profile.without", Restriction.nuts.short)
        let rather = T("profile.rather", "Pilze")
        XCTAssertEqual(DinerProfile(goal: .lighter, restrictions: [.nuts], dislikes: ["Pilze"]).limitText, nuts + ", " + rather)
        XCTAssertEqual(DinerProfile(goal: .lighter, restrictions: [], dislikes: ["Pilze"]).limitText, rather)
        XCTAssertEqual(DinerProfile(goal: .lighter, restrictions: []).limitText, "")
    }

    /// SE: Zeilen, zwei Knöpfe und Kopf (Warnung zweizeilig, 114 Punkt) passen über die Leiste.
    func testOpenMenuFitsOnSmallPhones() {
        let klein = OffeneKarte.Masse.fuer(hoehe: 667)
        let liste: CGFloat = klein.ersteZeile + 2 * klein.zeile + 2 * klein.luft
        XCTAssertLessThanOrEqual(114 + liste + 108, 667 - 20 - 72)
        for masse in [klein, OffeneKarte.Masse.fuer(hoehe: 912)] {
            XCTAssertLessThan(masse.ersterTeller, masse.ersteZeile)
            XCTAssertLessThan(masse.teller, masse.zeile)
            XCTAssertLessThan(masse.ersterTeller, masse.tuch)
            XCTAssertGreaterThan(masse.ersterTeller, masse.teller)
        }
    }

    // MARK: Teller nach Hunger

    /// Klein, normal, groß; kein Teller berührt einen anderen, und mit Ring und Besteck ist jeder ganz im Bild.
    func testPlatesAreOrderedAndFit() {
        for size in [CGSize(width: 375, height: 276), CGSize(width: 375, height: 292), CGSize(width: 393, height: 352), CGSize(width: 420, height: 368)] {
            let plates: [Tellerplatz] = [.light, .normal, .big].map { Tellerplatz($0, in: size) }
            XCTAssertLessThan(plates[0].durchmesser * 1.15, plates[1].durchmesser)
            XCTAssertLessThan(plates[1].durchmesser * 1.15, plates[2].durchmesser)
            XCTAssertGreaterThan(plates[0].durchmesser, 44)
            for plate in plates {
                let half: CGFloat = plate.durchmesser / 2
                // Besteck: Abstand und Breite von Gabel (links) und Messer (rechts), siehe `Besteck`.
                let gap: CGFloat = max(plate.durchmesser * 0.045, 9)
                XCTAssertGreaterThan(plate.mitte.x - half - gap - plate.durchmesser * 0.133, 3)
                XCTAssertLessThan(plate.mitte.x + half + gap + plate.durchmesser * 0.093, size.width - 3)
                XCTAssertGreaterThan(plate.mitte.y - half - 6.5, 0)
                XCTAssertLessThan(plate.mitte.y + half + 6.5, size.height)
            }
            for (first, second) in [(0, 1), (0, 2), (1, 2)] {
                let a = plates[first], b = plates[second]
                let distance: CGFloat = hypot(a.mitte.x - b.mitte.x, a.mitte.y - b.mitte.y)
                XCTAssertGreaterThan(distance, (a.durchmesser + b.durchmesser) / 2 + 12, "\(size)")
            }
        }
    }

    // MARK: Die gelesene Karte auf dem Tuch (neue Gestaltung)

    /// Die Frage steht in jeder Sprache in einer Zeile, auch auf dem kleinsten iPhone.
    func testQuestionFitsOnOneLineInEveryLanguage() {
        let breite: CGFloat = (375 - 48) * 0.94
        for language in AppLanguageChoice.supported {
            let titel: String = AppLanguageChoice.text("table.scan.title", language: language)
            XCTAssertGreaterThanOrEqual(Zeilenmass.groesse([titel], wunsch: 28, breite: breite), 20, "\(language) \(titel)")
        }
    }

    /// Je Bildschirmhöhe passen Titel, Karte, Allergiesatz, Knopf und beide Zeilen über die Menüleiste. Der Kern hält dafür 72 Punkt frei.
    func testEverythingFitsAboveTheTabBar() {
        // Höhe und sichere Ränder oben und unten: SE, 13 mini, 14, Air.
        let geraete: [(hoehe: CGFloat, rand: CGFloat)] = [(667, 20), (812, 84), (844, 81), (912, 102)]
        for geraet in geraete {
            let klein: Bool = geraet.hoehe < 750
            let masse = Kartenmasse.fuer(hoehe: geraet.hoehe)
            let titel: CGFloat = klein ? 46 : 59
            let kopf: CGFloat = masse.innen * 0.7 + 24 + 8 + 1
            // Andere Gerichte über und unter dem Balken, darunter „und 7 weitere“.
            let zeilen: CGFloat = CGFloat(masse.gerichte + 1) * masse.zeile + 24
            let gericht: CGFloat = masse.teller + 36 + 4
            let tuch: CGFloat = kopf + zeilen + gericht + 2 * masse.oben
            // Allergiesatz in zwei Zeilen, Knopf, PDF und Gratis, Vorlieben in zwei Zeilen.
            let unten: CGFloat = (klein ? 18 : 22) + 42 + 60 + 44 + 63
            XCTAssertLessThanOrEqual(titel + tuch + unten, geraet.hoehe - geraet.rand - 72, "\(geraet.hoehe)")
        }
    }

    func testNeighboursOnTheCard() {
        let karte: [String] = (0..<12).map { "G\($0)" }
        let mitte = Kartenblatt.nachbarn(karte, stelle: 2, zeilen: 4)
        XCTAssertEqual(mitte, Kartenblatt.Nachbarn(vorher: ["G0", "G1"], nachher: ["G3", "G4"], weitere: 7))
        XCTAssertEqual(Kartenblatt.nachbarn(karte, stelle: 0, zeilen: 2), Kartenblatt.Nachbarn(vorher: [], nachher: ["G1", "G2"], weitere: 9))
        XCTAssertEqual(Kartenblatt.nachbarn(karte, stelle: 11, zeilen: 2), Kartenblatt.Nachbarn(vorher: ["G9", "G10"], nachher: [], weitere: 9))
        XCTAssertEqual(Kartenblatt.nachbarn(["A"], stelle: 0, zeilen: 4), Kartenblatt.Nachbarn(vorher: [], nachher: [], weitere: 0))
        // „und 1 weitere“ gibt es nicht.
        XCTAssertEqual(Kartenblatt.nachbarn(["A", "B", "C", "D"], stelle: 0, zeilen: 2).nachher, ["B", "C", "D"])
    }

    /// Die Nachfrage nennt, wonach zu fragen ist, und kein Lob steht daneben.
    func testLastMenuAsksForTheAllergyByName() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let analysis = try demo()
        let visit = Visit(analysis: analysis, goal: .lighter, photo: nil, askedAllergies: [.nuts])
        container.mainContext.insert(visit)
        let nuts = try XCTUnwrap(Kartenblatt.zuletzt(visit, analysis, profile: DinerProfile(goal: .lighter, restrictions: [.nuts])))
        XCTAssertFalse(nuts.istBeispiel)
        XCTAssertEqual(nuts.nachfrage, T("table.ask", Restriction.nuts.short))
        XCTAssertNil(nuts.urteil)
        XCTAssertFalse(nuts.zeigtHaken)
        XCTAssertEqual(nuts.herkunft, T("table.last", "Trattoria da Lucia"))
        XCTAssertEqual(nuts.namen[nuts.stelle], analysis.top[0].originalName)

        let frei = try XCTUnwrap(Kartenblatt.zuletzt(visit, analysis, profile: DinerProfile(goal: .lighter, restrictions: [])))
        XCTAssertNil(frei.nachfrage)
        XCTAssertEqual(frei.urteil, T("fit.great"))
        XCTAssertTrue(frei.zeigtHaken)

        // Nach dem Besuch vegan geworden: kein Lob mehr.
        let vegan = try XCTUnwrap(Kartenblatt.zuletzt(visit, analysis, profile: DinerProfile(goal: .lighter, restrictions: [.vegan])))
        XCTAssertNotNil(vegan.einwand)
        XCTAssertNil(vegan.urteil)
        XCTAssertNil(vegan.bild)
    }

    func testSingleDishHasNoNeighbours() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var analysis = try demo()
        analysis.top = [analysis.top[0]]
        analysis.dishesRead = [analysis.top[0].originalName]
        let visit = Visit(analysis: analysis, goal: .lighter, photo: nil)
        container.mainContext.insert(visit)
        let blatt = try XCTUnwrap(Kartenblatt.zuletzt(visit, analysis, profile: DinerProfile(goal: .lighter, restrictions: [])))
        XCTAssertEqual(blatt.nachbarn(4), Kartenblatt.Nachbarn(vorher: [], nachher: [], weitere: 0))
    }

    /// Das Beispiel widerspricht keiner Angabe, und wonach zu fragen ist, steht auch dort.
    func testExampleFitsEveryProfile() throws {
        let demo = try demo()
        var profile: [DinerProfile] = Restriction.allCases.map { DinerProfile(goal: .balanced, restrictions: [$0]) }
        profile.append(DinerProfile(goal: .lighter, restrictions: [.vegan, .gluten, .nuts, .celery]))
        profile.append(DinerProfile(goal: .lighter, restrictions: [.vegan], dislikes: [T("bild.curry")]))
        for person in profile {
            let blatt = try XCTUnwrap(Kartenblatt.beispiel(person))
            XCTAssertTrue(blatt.istBeispiel)
            XCTAssertEqual(blatt.herkunft, blatt.ort)
            XCTAssertNil(demo.objection(to: blatt.gericht, profile: person), "\(person.restrictions) \(blatt.gericht.dish)")
            XCTAssertEqual(blatt.nachfrage, T("table.ask", person.allergyText))
        }
        let vegan = try XCTUnwrap(Kartenblatt.beispiel(DinerProfile(goal: .balanced, restrictions: [.vegan])))
        XCTAssertEqual(vegan.bild, .curry)
        let muskeln = try XCTUnwrap(Kartenblatt.beispiel(DinerProfile(goal: .muscle, restrictions: [])))
        XCTAssertEqual(muskeln.gericht.protein, "high")
        XCTAssertNil(muskeln.nachfrage)
    }

    /// Das Tuch nimmt freien Platz, aber nicht beliebig viel, und wird nie niedriger als die Karte.
    func testClothTakesSomeOfTheRemainingSpace() {
        XCTAssertEqual(Tischseite.hoehen([80, 300, 100], ausschnitt: 500), [80, 320, 100])
        XCTAssertEqual(Tischseite.hoehen([80, 300, 100], ausschnitt: 700), [80, 360, 100])
        XCTAssertEqual(Tischseite.hoehen([80, 300, 100], ausschnitt: 400), [80, 300, 100])
        XCTAssertEqual(Tischseite.hoehen([300], ausschnitt: 400), [300])
    }

    func testShortFreeText() {
        XCTAssertEqual(MenuInsights.freeTextShort(0), T("table.free.none.short"))
        XCTAssertEqual(MenuInsights.freeTextShort(1), T("table.free.one.short"))
        XCTAssertEqual(MenuInsights.freeTextShort(2), T("table.free.many.short", 2))
    }
}
