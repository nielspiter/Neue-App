import SwiftData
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
}
