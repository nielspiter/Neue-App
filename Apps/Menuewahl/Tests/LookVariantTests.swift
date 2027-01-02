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
        for (seite, wunsch) in [(CGFloat(375), CGFloat(28)), (CGFloat(375), CGFloat(30)), (CGFloat(420), CGFloat(30))] {
            let breite: CGFloat = (seite - 48) * 0.98
            for language in AppLanguageChoice.supported {
                let titel: String = AppLanguageChoice.text("table.scan.title", language: language)
                XCTAssertFalse(titel.contains("\n"), "\(language)")
                let groesse: CGFloat = Zeilenmass.groesse([titel], wunsch: wunsch, breite: breite, kleinste: wunsch * 0.72)
                let schrift = UIFont.systemFont(ofSize: groesse, weight: .semibold)
                let laenge: CGFloat = (titel as NSString).size(withAttributes: [.font: schrift]).width
                XCTAssertLessThanOrEqual(laenge, breite + 0.5, "\(language) \(titel)")
            }
        }
    }

    /// Je Bildschirmhöhe passen Frage, Angaben, Tuch mit Block, Allergiesatz, Knopf, PDF und Gratis-Stand über die Menüleiste. Der Kern hält dafür 72 Punkt frei.
    func testEverythingFitsAboveTheTabBar() {
        // Breite, Höhe und sichere Ränder oben und unten: SE, 13 mini, 14, Air, Pro Max.
        let geraete: [(breite: CGFloat, hoehe: CGFloat, rand: CGFloat)] = [
            (375, 667, 20), (375, 812, 84), (390, 844, 81), (420, 912, 102), (440, 956, 96)
        ]
        for geraet in geraete {
            let klein: Bool = geraet.hoehe < 750
            let platz: CGFloat = geraet.hoehe - geraet.rand - 72
            let titel: CGFloat = klein ? 34 + 6 : 36 + 14
            // Allergien neben „Ändern“, darunter bis zu drei Zeilen Angaben.
            let angaben: CGFloat = 32 + 1 + 3 * 20 + (klein ? 8 : 14)
            let satz: CGFloat = 22 + (klein ? 16 : 24)
            let knopf: CGFloat = klein ? 56 : 64 + 4
            let zeilen: CGFloat = 2 * 44
            // Kopfzeile, Gericht, Restaurant und Nachfrage, ohne den Teil über dem Tuch.
            let abstaende: CGFloat = klein ? 19 : 27
            let worte: CGFloat = 20 + 2 + (klein ? 24 : 27) + 2 * 21
            let block: CGFloat = worte + abstaende
            let tuch: CGFloat = platz - titel - angaben - satz - knopf - zeilen - block
            let mindestens: CGFloat = Tischplatz.mindesthoehe(bildschirm: geraet.hoehe)
            XCTAssertGreaterThanOrEqual(tuch, mindestens, "\(geraet.hoehe)")
            XCTAssertLessThanOrEqual(tuch, mindestens + Tischseite.dehnung, "\(geraet.hoehe)")
            // Der Kamera-Knopf liegt in der unteren Hälfte, beim Daumen.
            XCTAssertGreaterThan(titel + angaben + tuch + block + satz, platz * 0.6, "\(geraet.hoehe)")
        }
    }

    /// Teller und Besteck sind ganz im Bild, nichts liegt darauf, und unter dem Teller bleibt Platz für „Symbolbild“.
    func testTheLastDishIsWholeAndCentred() {
        let flaechen: [CGSize] = [
            CGSize(width: 375, height: 140), CGSize(width: 375, height: 170), CGSize(width: 375, height: 240),
            CGSize(width: 420, height: 300), CGSize(width: 440, height: 450)
        ]
        for flaeche in flaechen {
            for fuss in [Tischplatz.fuss, Tischplatz.fussOhneHinweis] {
                let platz = Tischplatz.gericht(in: flaeche, fuss: fuss)
                let radius: CGFloat = platz.durchmesser / 2
                // Besteck: Abstand und Breite der Gabel, siehe `Besteck`.
                let luecke: CGFloat = max(platz.durchmesser * 0.045, 9)
                XCTAssertEqual(platz.mitte.x, flaeche.width / 2, accuracy: 0.01)
                XCTAssertGreaterThan(platz.mitte.x - radius - luecke - platz.durchmesser * 0.133, 3, "\(flaeche)")
                XCTAssertGreaterThanOrEqual(platz.mitte.y - radius, 9.5, "\(flaeche)")
                XCTAssertLessThanOrEqual(platz.mitte.y + radius, flaeche.height - fuss + 0.5, "\(flaeche)")
                XCTAssertGreaterThanOrEqual(platz.durchmesser, 100, "\(flaeche)")
            }
        }
    }

    /// Vor dem ersten Besuch steht der Satz in jeder Sprache in höchstens zwei Zeilen im Block.
    func testTheEmptyTableSentenceIsShort() {
        let font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        let platz = CGSize(width: 375 - 48, height: 1000)
        for language in AppLanguageChoice.supported {
            let satz: String = AppLanguageChoice.text("table.empty", language: language)
            let rahmen: CGRect = (satz as NSString).boundingRect(with: platz, options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil)
            XCTAssertLessThanOrEqual(rahmen.height, font.lineHeight * 2.2, "\(language)")
        }
    }

    /// „So möchtest du essen“: Allergien stehen zuerst, und nichts fällt weg.
    func testWishesStartWithAllergies() {
        let alles = Esswunsch(DinerProfile(goal: .lighter, restrictions: [.vegan, .pork, .nuts], dislikes: ["Pilze"], otherAllergies: ["Kiwi"]))
        XCTAssertEqual(alles.zuerst, T("profile.without", Restriction.nuts.short + ", Kiwi").uppercasedFirst)
        XCTAssertEqual(alles.danach.count, 4)
        XCTAssertTrue(alles.danach[0].lowercased().contains(Restriction.vegan.short.lowercased()))
        XCTAssertTrue(alles.danach[1].lowercased().contains(Restriction.pork.short.lowercased()))
        XCTAssertEqual(alles.danach[2], T("profile.rather", "Pilze").uppercasedFirst)
        XCTAssertEqual(alles.danach[3], DinerGoal.lighter.title)

        let vegan = Esswunsch(DinerProfile(goal: .balanced, restrictions: [.vegan]))
        XCTAssertEqual(vegan.zuerst, Restriction.vegan.short.uppercasedFirst)
        XCTAssertEqual(vegan.danach, [DinerGoal.balanced.title])
        let ohne = Esswunsch(DinerProfile(goal: .lighter, restrictions: []))
        XCTAssertEqual(ohne.zuerst, DinerGoal.lighter.title)
        XCTAssertEqual(ohne.danach, [])
    }

    /// Die übrigen Angaben stehen als Text da: nichts fehlt, und umgebrochen wird nur zwischen ihnen.
    func testWishesBreakOnlyBetweenThem() {
        let lang = "Lieber ohne Pilze, Oliven, Kapern und Sardellen"
        let zeile: String = Esswunsch.zeile(["Lieber ohne Pilze", "Leichter essen", lang])
        XCTAssertEqual(zeile.replacingOccurrences(of: "\u{00A0}", with: " "), "Lieber ohne Pilze · Leichter essen · " + lang)
        XCTAssertTrue(zeile.hasPrefix("Lieber\u{00A0}ohne\u{00A0}Pilze\u{00A0}· Leichter\u{00A0}essen\u{00A0}· "))
        XCTAssertTrue(zeile.hasSuffix(lang), "zu lang für eine Zeile: bricht wie normaler Text")
        XCTAssertEqual(Esswunsch.zeile([]), "")
    }

    /// Jeder Besuch auf „Am Tisch“ nennt Restaurant, Gericht und, wonach zu fragen ist, auch bei selbst Eingetragenem.
    func testEveryVisitRowAsksForTheAllergy() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let analysis = try demo()
        let visit = Visit(analysis: analysis, goal: .lighter, photo: nil)
        container.mainContext.insert(visit)
        let nuts = DinerProfile(goal: .lighter, restrictions: [.nuts]), frei = DinerProfile(goal: .lighter, restrictions: [])

        let offen = Besuchseintrag(visit, profile: nuts)
        XCTAssertTrue(offen.gericht.hasPrefix(T("table.card.suggested") + ": "))
        XCTAssertFalse(offen.tellerwort.contains(T("table.card.suggested")))
        XCTAssertNotNil(offen.nachfrage)
        XCTAssertNil(offen.urteil)

        visit.choose(analysis.top[1])
        let gewaehlt = Besuchseintrag(visit, profile: nuts)
        XCTAssertEqual(gewaehlt.ort, "Trattoria da Lucia")
        XCTAssertEqual(gewaehlt.rang, analysis.top[1].rank)
        XCTAssertFalse(gewaehlt.gericht.contains(T("table.card.suggested")))
        XCTAssertNotNil(gewaehlt.nachfrage)
        XCTAssertTrue(gewaehlt.vorgelesen(tag: "Heute").contains("Trattoria da Lucia. Heute. "))
        // Ohne Vermerk, wonach damals gefragt wurde, bleibt die Rückfrage der Karte bestehen, auch ohne Allergie im Profil.
        XCTAssertNotNil(Besuchseintrag(visit, profile: frei).nachfrage)
        let vermerkt = Visit(analysis: analysis, goal: .lighter, photo: nil, askedAllergies: [.nuts])
        container.mainContext.insert(vermerkt)
        XCTAssertNil(Besuchseintrag(vermerkt, profile: frei).nachfrage)

        visit.chooseOther("Pizza")
        let anderes = Besuchseintrag(visit, profile: nuts)
        XCTAssertEqual(anderes.gericht, "Pizza")
        XCTAssertEqual(anderes.tellerwort, "Pizza")
        XCTAssertEqual(anderes.nachfrage, T("table.ask", Restriction.nuts.short))
        XCTAssertNil(anderes.urteil)
        XCTAssertFalse(anderes.zeigtHaken)
    }

    /// Die Nachfrage nennt, wonach zu fragen ist, und kein Lob steht daneben.
    func testLastMenuAsksForTheAllergyByName() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let analysis = try demo()
        let visit = Visit(analysis: analysis, goal: .lighter, photo: nil, askedAllergies: [.nuts])
        container.mainContext.insert(visit)
        let nuts = try XCTUnwrap(Kartenblatt.besuch(visit, analysis, profile: DinerProfile(goal: .lighter, restrictions: [.nuts])))
        XCTAssertFalse(nuts.istBeispiel)
        XCTAssertEqual(nuts.nachfrage, T("table.ask", Restriction.nuts.short))
        XCTAssertNil(nuts.urteil)
        XCTAssertFalse(nuts.zeigtHaken)
        XCTAssertTrue(nuts.vorgelesen.contains(T("table.ask", Restriction.nuts.short)))

        let frei = try XCTUnwrap(Kartenblatt.besuch(visit, analysis, profile: DinerProfile(goal: .lighter, restrictions: [])))
        XCTAssertNil(frei.nachfrage)
        XCTAssertEqual(frei.urteil, T("fit.great"))
        XCTAssertTrue(frei.zeigtHaken)

        // Nach dem Besuch vegan geworden: kein Lob mehr.
        let vegan = try XCTUnwrap(Kartenblatt.besuch(visit, analysis, profile: DinerProfile(goal: .lighter, restrictions: [.vegan])))
        XCTAssertNotNil(vegan.einwand)
        XCTAssertNil(vegan.urteil)
        XCTAssertNil(vegan.bild)
    }

    /// Die Karte zeigt, was gewählt wurde; ohne Wahl oder nach „Etwas anderes gegessen“ den Vorschlag, und sagt es dazu.
    func testCardShowsTheChosenDish() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let analysis = try demo()
        let visit = Visit(analysis: analysis, goal: .lighter, photo: nil)
        container.mainContext.insert(visit)
        let person = DinerProfile(goal: .lighter, restrictions: [])
        let offen = try XCTUnwrap(Kartenblatt.besuch(visit, analysis, profile: person))
        XCTAssertEqual(offen.gericht.rank, analysis.top[0].rank)
        XCTAssertEqual(offen.rolle, T("table.card.suggested"))
        visit.choose(analysis.top[1])
        let gewaehlt = try XCTUnwrap(Kartenblatt.besuch(visit, analysis, profile: person))
        XCTAssertEqual(gewaehlt.gericht.rank, analysis.top[1].rank)
        XCTAssertEqual(gewaehlt.rolle, T("table.card.chosen"))
        visit.chooseOther("Pizza")
        let anderes = try XCTUnwrap(Kartenblatt.besuch(visit, analysis, profile: person))
        XCTAssertEqual(anderes.gericht.rank, analysis.top[0].rank)
        XCTAssertEqual(anderes.rolle, T("table.card.suggested"))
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
            XCTAssertEqual(blatt.rolle, T("table.card.suggested"))
            XCTAssertNil(demo.objection(to: blatt.gericht, profile: person), "\(person.restrictions) \(blatt.gericht.dish)")
            XCTAssertEqual(blatt.nachfrage, T("table.ask", person.allergyText))
        }
        let vegan = try XCTUnwrap(Kartenblatt.beispiel(DinerProfile(goal: .balanced, restrictions: [.vegan])))
        XCTAssertEqual(vegan.bild, .curry)
        let muskeln = try XCTUnwrap(Kartenblatt.beispiel(DinerProfile(goal: .muscle, restrictions: [])))
        XCTAssertEqual(muskeln.gericht.protein, "high")
        XCTAssertNil(muskeln.nachfrage)
    }

    /// Das Tuch nimmt den freien Platz, damit der Knopf unten steht, aber nicht beliebig viel, und wird nie niedriger als sein Inhalt.
    func testClothTakesTheRemainingSpace() {
        XCTAssertEqual(Tischseite.hoehen([80, 60, 240, 100], ausschnitt: 500), [80, 60, 260, 100])
        XCTAssertEqual(Tischseite.hoehen([80, 60, 240, 100], ausschnitt: 1000), [80, 60, 240 + Tischseite.dehnung, 100])
        XCTAssertEqual(Tischseite.hoehen([80, 60, 240, 100], ausschnitt: 400), [80, 60, 240, 100])
        XCTAssertEqual(Tischseite.hoehen([80, 300, 100], ausschnitt: 700, tuch: 1, hoechstens: 16), [80, 316, 100])
        XCTAssertEqual(Tischseite.hoehen([300], ausschnitt: 400), [300])
    }
}
