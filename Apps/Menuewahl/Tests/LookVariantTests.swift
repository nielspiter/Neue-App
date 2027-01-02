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

    /// Die Frage steht in jeder Sprache in genau zwei Zeilen, auch auf dem kleinsten iPhone in voller Größe.
    func testQuestionFitsOnTwoLinesInEveryLanguage() {
        let breite: CGFloat = (375 - 48) * 0.94
        for language in AppLanguageChoice.supported {
            let titel: String = AppLanguageChoice.text("table.question", language: language)
            let zeilen: [String] = titel.components(separatedBy: "\n")
            XCTAssertEqual(zeilen.count, 2, "\(language) \(titel)")
            XCTAssertEqual(Zeilenmass.groesse(zeilen, wunsch: 28, breite: breite), 28, accuracy: 0.1, "\(language) \(titel)")
            let einzeilig: String = AppLanguageChoice.text("table.scan.title", language: language)
            XCTAssertEqual(zeilen.joined(separator: " "), einzeilig, "in größter Schrift dieselbe Frage")
        }
    }

    /// Je Bildschirmhöhe passen Frage, Angaben, Tuch, Allergiesatz, Knöpfe und Gratis-Stand über die Menüleiste. Der Kern hält dafür 72 Punkt frei.
    func testEverythingFitsAboveTheTabBar() {
        // Breite, Höhe und sichere Ränder oben und unten: SE, 13 mini, 14, Air, Pro Max.
        let geraete: [(breite: CGFloat, hoehe: CGFloat, rand: CGFloat)] = [
            (375, 667, 20), (375, 812, 84), (390, 844, 81), (420, 912, 102), (440, 956, 96)
        ]
        for geraet in geraete {
            let klein: Bool = geraet.hoehe < 750
            let platz: CGFloat = geraet.hoehe - geraet.rand - 72
            let titel: CGFloat = klein ? 2 * 34 + 8 : 2 * 41 + 16
            // Allergien in einer Zeile, darunter bis zu drei Zeilen Angaben.
            let angaben: CGFloat = 22 + 2 + 3 * 20 + (klein ? 10 : 14)
            let satz: CGFloat = 22 + (klein ? 16 : 22)
            let knoepfe: CGFloat = (klein ? 58 : 64) + 44
            let gratis: CGFloat = 44
            let tuch: CGFloat = platz - titel - angaben - satz - knoepfe - gratis
            let mindestens: CGFloat = Tischplatz.mindesthoehe(bildschirm: geraet.hoehe)
            XCTAssertGreaterThanOrEqual(tuch, mindestens, "\(geraet.hoehe)")
            XCTAssertLessThanOrEqual(tuch, mindestens + Tischseite.dehnung, "\(geraet.hoehe)")
            // Der Kamera-Knopf liegt in der unteren Hälfte, beim Daumen.
            XCTAssertGreaterThan(titel + angaben + tuch + satz, platz * 0.6, "\(geraet.hoehe)")
            // Das Schild mit vier Zeilen und „Alle Besuche“ stehen untereinander auf dem Tuch.
            let schild: CGFloat = 20 + 18 + 24 + 20 + 20 + 6
            XCTAssertLessThanOrEqual(14 + schild + 44 + 8, mindestens)
        }
    }

    /// Der große Teller ist rechts nur leicht angeschnitten, seine Mitte liegt neben dem Schild, und darunter bleibt Platz für „Symbolbild“.
    func testTheLastDishIsLargeAndHardlyCut() {
        for flaeche in [CGSize(width: 375, height: 200), CGSize(width: 375, height: 260), CGSize(width: 420, height: 360), CGSize(width: 440, height: 460)] {
            let platz = Tischplatz.gericht(in: flaeche)
            let radius: CGFloat = platz.durchmesser / 2
            let verdeckt: CGFloat = platz.mitte.x + radius - flaeche.width
            XCTAssertGreaterThan(verdeckt, 0)
            XCTAssertLessThan(verdeckt, platz.durchmesser * 0.15, "\(flaeche)")
            XCTAssertGreaterThan(platz.mitte.x, 24 + Tischplatz.schildbreite(flaeche.width), "\(flaeche)")
            XCTAssertGreaterThanOrEqual(platz.mitte.y - radius, 0)
            XCTAssertLessThanOrEqual(platz.mitte.y + radius, flaeche.height - Tischplatz.fuss + 0.5, "\(flaeche)")
        }
    }

    /// Vor dem ersten Besuch: Teller und Besteck sind ganz im Bild, und der Satz passt in jeder Sprache in vier Zeilen auf den Teller.
    func testTheEmptyPlateFitsWithItsSentence() {
        for flaeche in [CGSize(width: 375, height: 200), CGSize(width: 375, height: 240), CGSize(width: 420, height: 366), CGSize(width: 440, height: 460)] {
            let platz = Tischplatz.leer(in: flaeche)
            let radius: CGFloat = platz.durchmesser / 2
            let luecke: CGFloat = max(platz.durchmesser * 0.045, 9)
            XCTAssertGreaterThan(platz.mitte.x - radius - luecke - platz.durchmesser * 0.133, 3, "\(flaeche)")
            XCTAssertLessThanOrEqual(platz.mitte.y + radius, flaeche.height - 17)
            let schrift: CGFloat = LeererTisch.schrift(platz.durchmesser, mass: 1)
            XCTAssertGreaterThanOrEqual(schrift, 16)
            let breite = CGSize(width: platz.durchmesser * 0.72, height: 1000)
            let font = UIFont.systemFont(ofSize: schrift, weight: .semibold)
            for language in AppLanguageChoice.supported {
                let satz: String = AppLanguageChoice.text("table.empty", language: language)
                let rahmen: CGRect = (satz as NSString).boundingRect(with: breite, options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil)
                XCTAssertLessThanOrEqual(rahmen.height, font.lineHeight * 4.2, "\(language) \(flaeche)")
            }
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
