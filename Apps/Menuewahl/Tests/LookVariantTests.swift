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

    // MARK: Gedeck (neue Gestaltung)

    private let gedeckFlaechen = [CGSize(width: 375, height: 286), CGSize(width: 375, height: 316), CGSize(width: 393, height: 351),
                                  CGSize(width: 420, height: 372), CGSize(width: 440, height: 372)]

    /// Jeder Teller hat rundum mindestens 44 Punkt zum Antippen, und alles bleibt samt Besteck auf dem Tuch.
    func testNestedPlatesKeepTapAreas() {
        for size in gedeckFlaechen {
            let masse = Gedeckmasse(size)
            let big: CGFloat = masse.durchmesser(.big), normal: CGFloat = masse.durchmesser(.normal), light: CGFloat = masse.durchmesser(.light)
            XCTAssertGreaterThanOrEqual((big - normal) / 2, 44, "\(size)")
            XCTAssertGreaterThanOrEqual((normal - light) / 2, 44, "\(size)")
            XCTAssertGreaterThanOrEqual(light, 80, "\(size)")
            XCTAssertLessThan(big + 20, size.height)
            // Besteck, siehe `Besteck(anteil: 0.7, luft: 7)`: Gabel 0,155 und Messer 0,109 so breit wie hoch, beide etwas nach rechts gerückt.
            let hoehe: CGFloat = big * 0.7
            let versatz: CGFloat = hoehe * 0.015
            XCTAssertGreaterThan(size.width / 2 - big / 2 - 7 - hoehe * 0.155 + versatz, 3, "\(size)")
            XCTAssertLessThan(size.width / 2 + big / 2 + 7 + hoehe * 0.109 + versatz, size.width - 3, "\(size)")
        }
    }

    /// Jede Wahlmarke steht samt Haken im freien Rand ihres Tellers und bleibt in allen Sprachen gut lesbar.
    func testNestedPlateLabelsFitInEveryLanguage() {
        for size in gedeckFlaechen {
            let masse = Gedeckmasse(size)
            for language in AppLanguageChoice.supported {
                for stufe in Hunger.allCases {
                    let wort: String = AppLanguageChoice.text("hunger.teller.\(stufe.rawValue)", language: language)
                    XCTAssertFalse(wort.contains("teller."), language)
                    let groesse: CGFloat = masse.markenschrift(wort, stufe, wunsch: 17)
                    XCTAssertGreaterThanOrEqual(groesse, 13, "\(language) \(wort) \(size)")
                    let hoehe: CGFloat = groesse * Wahlmarke.hoehe
                    let lage: CGFloat = masse.markenlage(stufe, hoehe: hoehe)
                    XCTAssertLessThan(lage + hoehe / 2, masse.durchmesser(stufe) / 2 - 3, "\(language) \(wort) \(size)")
                }
            }
            XCTAssertGreaterThan(masse.markenlage(.big, hoehe: 28) - 14, masse.durchmesser(.normal) / 2)
            XCTAssertGreaterThan(masse.markenlage(.normal, hoehe: 28) - 14, masse.durchmesser(.light) / 2)
        }
    }

    /// Das Tuch gibt nach, damit alles ohne Rollen passt; bei wenig Platz bleibt es groß genug für die Teller.
    func testClothTakesTheRemainingSpace() {
        XCTAssertEqual(Gedeckmasse.hoehen([150, 9, 62, 48], ausschnitt: 580), [150, 320, 62, 48])
        XCTAssertEqual(Gedeckmasse.hoehen([180, 9, 74, 52, 53], ausschnitt: 760), [180, 372, 74, 52, 53])
        XCTAssertEqual(Gedeckmasse.hoehen([300, 9, 74, 48], ausschnitt: 580), [300, 286, 74, 48])
        XCTAssertEqual(Gedeckmasse.hoehen([300], ausschnitt: 580), [300])
    }

    /// Der Titel passt auf dem kleinsten iPhone in eine Zeile; Hunger und Ziel gibt es in jeder Sprache.
    func testTableTitleFitsInEveryLanguage() {
        let breite: CGFloat = (375 - 48) * 0.94
        for language in AppLanguageChoice.supported {
            let titel: String = AppLanguageChoice.text("table.scan.title", language: language)
            let groesse: CGFloat = Zeilenmass.groesse([titel], wunsch: 28, breite: breite, kleinste: 28 * 0.7)
            let schrift = UIFont.systemFont(ofSize: groesse, weight: .semibold)
            XCTAssertLessThanOrEqual((titel as NSString).size(withAttributes: [.font: schrift]).width, 375 - 48, "\(language) \(titel)")
            for stufe in Hunger.allCases {
                XCTAssertFalse(AppLanguageChoice.text("hunger.satz.\(stufe.rawValue)", language: language).contains("satz."), language)
            }
            for ziel in DinerGoal.allCases {
                XCTAssertFalse(AppLanguageChoice.text("goal.satz.\(ziel.rawValue)", language: language).contains("satz."), language)
            }
        }
    }

    func testShortFreeText() {
        XCTAssertEqual(MenuInsights.freeTextShort(0), T("table.free.none.short"))
        XCTAssertEqual(MenuInsights.freeTextShort(1), T("table.free.one.short"))
        XCTAssertEqual(MenuInsights.freeTextShort(2), T("table.free.many.short", 2))
    }
}
