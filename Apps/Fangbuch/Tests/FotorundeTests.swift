import XCTest
import UIKit
import PhotoCore
@testable import Fangbuch

/// Designprüfung und kleine Punkte der Funktionsprüfung vom 28.12.2026. Jeder Test scheitert am Stand davor.
@MainActor
final class FotorundeTests: XCTestCase {
    /// Diese Tests prüfen das Verhalten ohne Beleg; die ausgelieferten Belege hält `LieferstandTests` fest.
    override func setUp() {
        super.setUp()
        useUnprovenTables()
    }
    private let calendar = WaterTime.central
    private let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    private func day(_ d: Int, _ m: Int, _ y: Int = 2026) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    private func judge(_ species: FishSpecies, _ confidence: String, _ region: FishingRegion, _ date: Date, _ length: LengthInfo = .measured(40),
                       alternatives: [FishSpecies] = []) -> RuleOutcome {
        RuleCheck.evaluate(species: species, confidence: confidence, alternatives: alternatives, region: region, date: date, length: length,
                           calendar: calendar)
    }

    // MARK: Verwechslungsarten

    /// Bayern im Mai: Der Huchen hat nur im Donau-Gebiet Schonzeit. Bei Bach- und Regenbogenforelle steht das trotzdem als Hinweis da.
    func testHuchenIsNamedForBothTrouts() {
        for species in [FishSpecies.brown_trout, .rainbow_trout, .lake_trout] {
            for confidence in ["low", "medium", "high", ""] {
                let result = judge(species, confidence, .by, day(10, 5), .measured(70))
                XCTAssertTrue(result.closedInArea.contains(.huchen), "\(species) \(confidence)")
                XCTAssertTrue(result.needsSpecies)
                let text = VerdictText(outcome: result, species: species, region: .by, length: .measured(70), date: day(10, 5), now: day(10, 5))
                XCTAssertTrue(text.notes.contains { $0.contains(FishSpecies.huchen.title) }, "\(species) \(confidence)")
                XCTAssertFalse(text.folds)
            }
            XCTAssertFalse(judge(species, "low", .by, day(10, 8), .measured(70)).closedInArea.contains(.huchen), "im August hat er keine Schonzeit")
            XCTAssertTrue(judge(species, "confirmed", .by, day(10, 5), .measured(70)).closedInArea.isEmpty)
        }
    }

    /// Lachs und Meerforelle sind in vielen Ländern das ganze Jahr geschont. Über jeder Forelle stand darum „Ganzjährig geschont“. Jetzt heißt
    /// es „Art bestätigen“, die geschonte Art steht direkt darunter, und eine Entwarnung gibt es nie.
    func testTroutAsksForTheSpeciesInsteadOfCallingItProtected() {
        for region in [FishingRegion.bw, .he, .ni, .nw] {
            for species in [FishSpecies.brown_trout, .rainbow_trout] {
                for confidence in ["medium", "low"] {
                    let result = judge(species, confidence, region, day(15, 7), .measured(40))
                    let label = "\(region) \(species) \(confidence)"
                    XCTAssertEqual(result.verdict, .confirmSpecies, label)
                    XCTAssertNotNil(result.mayBeClosed, label)
                    XCTAssertTrue(CatchResultView.asksForSpecies(result), label)
                    XCTAssertFalse(VerdictText.isClear(result, length: .measured(40)), label)
                    let text = VerdictText(outcome: result, species: species, region: region, length: .measured(40), date: day(15, 7), now: day(15, 7))
                    XCTAssertEqual(text.under, T("verdict.lookalike.closed", result.mayBeClosed!.title), label)
                    XCTAssertEqual(text.mark, .care, label)
                }
            }
        }
        // Nennt die Auswertung den Lachs selbst, gilt weiter dessen Regel.
        let named = judge(.brown_trout, "medium", .nw, day(15, 7), alternatives: [.salmon])
        XCTAssertEqual(named.verdict, .protected)
        XCTAssertEqual(named.lookalike, .salmon)
        // Ein eigenes Verbot bleibt stehen.
        XCTAssertTrue(judge(.brown_trout, "medium", .nw, day(15, 7), .measured(10)).verdict.suggestsRelease)
    }

    /// Mitgenommen, ohne dass die Art bestätigt ist: Das steht auch in der Liste.
    func testUnconfirmedTakenFishIsMarkedInTheList() {
        XCTAssertEqual(CatchTable.note(.confirmSpecies, released: false), Verdict.confirmSpecies.title)
        XCTAssertNil(CatchTable.note(.confirmSpecies, released: true))
    }

    func testMissingCommonNames() {
        let names: [(String, FishSpecies)] = [("Lote de rivière", .burbot), ("Troć jeziorowa", .lake_trout), ("Palia", .char),
                                              ("Carpe prussienne", .prussian_carp), ("Cacho plateado", .chub)]
        for (name, species) in names { XCTAssertEqual(FishNames.species(named: name), species, name) }
    }

    // MARK: Nichts speichern, bevor alles da ist

    /// Foto aus der Mediathek ohne Aufnahmezeit: Bis zur Antwort ist die Zeit offen, und offen lässt sich nichts speichern.
    func testNothingIsSavedWhileTheTimeIsUnknown() throws {
        let good = try JSONDecoder().decode(CatchAnalysis.self, from: XCTUnwrap(AppRecipe.demoResult())).cleaned
        XCTAssertNil(CatchMoment.known(.library(.none), now: day(1, 7)))
        let open = CatchMoment.open(day(1, 7))
        XCTAssertTrue(open.isOpen)
        XCTAssertFalse(open.isHere, "kein Standort und kein Wetter von jetzt")
        XCTAssertFalse(CatchResultView.canSave(good, isDemo: false, isShot: false, moment: open))
        for source in [CatchMoment.Source.camera, .justNow, .photo, .user] {
            XCTAssertTrue(CatchResultView.canSave(good, isDemo: false, isShot: false, moment: CatchMoment(date: day(1, 7), source: source)))
        }
    }

    /// „Ohne Foto eintragen“: Lädt das Bild noch aus iCloud, fehlten Foto und Aufnahmezeit.
    func testManualEntryWaitsForThePhoto() {
        XCTAssertTrue(ManualEntryView.canSave(.pike, photoLoading: false, asksWhen: false))
        XCTAssertFalse(ManualEntryView.canSave(.pike, photoLoading: true, asksWhen: false))
        XCTAssertFalse(ManualEntryView.canSave(.pike, photoLoading: false, asksWhen: true))
        XCTAssertFalse(ManualEntryView.canSave(nil, photoLoading: false, asksWhen: false))
    }

    // MARK: Nachmessen

    /// Der Fisch hängt an der Mitte der Schätzung, aber der Vorschlag ist nie ein Messwert: Ohne eigene Eingabe bleibt es eine Schätzung,
    /// kein Rekord und kein Vergleich mit dem Schonmaß.
    func testSuggestionIsNeverAMeasurement() throws {
        let estimate = LengthInfo.estimated(low: 49, mid: 52.3, high: 55)
        XCTAssertEqual(MeasurePage.suggestion(estimate), 52.5)
        XCTAssertEqual(MeasurePage.suggestion(.unknown), 0)
        XCTAssertEqual(MeasurePage.suggestion(.measured(40)), 0)
        XCTAssertEqual(CatchResultView.measureStart(MeasureDraft()), 0, "der Hauptknopf bleibt gesperrt")
        XCTAssertEqual(LengthEntry.next(0, suggestion: 52.5, up: true), 53)
        XCTAssertEqual(LengthEntry.next(0, suggestion: 52.5, up: false), 52)
        XCTAssertEqual(LengthEntry.next(60, suggestion: 52.5, up: true), 60.5, "die eigene Zahl gilt vor dem Vorschlag")
        XCTAssertEqual(LengthEntry.next(0, suggestion: 0, up: true), 0)
        var analysis = try JSONDecoder().decode(CatchAnalysis.self, from: XCTUnwrap(AppRecipe.demoResult())).cleaned
        analysis.species.confidence = "high"
        let item = CatchResultView.makeCatch(analysis: analysis, chosen: analysis.fishSpecies, name: analysis.speciesName, region: .by,
                                             measure: MeasureDraft(), bait: .worm, rig: "", water: "", note: "", released: true, photo: nil,
                                             date: day(1, 7))
        XCTAssertFalse(item.lengthMeasured)
        XCTAssertFalse(item.countsAsRecord)
        XCTAssertFalse(VerdictText.isClear(judge(.brown_trout, "confirmed", .by, day(1, 7), estimate), length: estimate))
    }

    // MARK: Bezahlseite

    /// Mengen nur so, wie sie gelten: im Abo 25 und 150, in der Testzeit steht deren kleinere Grenze dabei.
    func testPaywallNamesTheRealLimits() throws {
        let paid = FangPaywall.limitsText(hasTrial: false), trial = FangPaywall.limitsText(hasTrial: true)
        XCTAssertTrue(paid.contains("25") && paid.contains("150"))
        XCTAssertFalse(paid.contains("30"))
        XCTAssertTrue(trial.hasPrefix(paid))
        XCTAssertTrue(trial.contains("10") && trial.contains("30"))
        let defaults = UserDefaults.standard, before = defaults.string(forKey: FangLanguage.key)
        defer { defaults.set(before, forKey: FangLanguage.key) }
        for language in languages {
            defaults.set(language, forKey: FangLanguage.key)
            XCTAssertTrue(T("paywall.large", FairCap.subscriptionDaily).contains("25"), language)
            XCTAssertNotEqual(T("paywall.free"), "paywall.free", language)
            XCTAssertNotEqual(T("species.notAll"), "species.notAll", language)
        }
    }

    /// Bildschirmfotos für das kleinste iPhone: ganz auf dem Bildschirm, mit dessen schmaler Statusleiste.
    func testSmallPhoneForScreenshots() {
        let frame = FangScreen.smallFrame(in: CGSize(width: 402, height: 874), safeTop: 62)
        XCTAssertEqual(frame, CGRect(x: 14, y: 42, width: 375, height: 667))
        XCTAssertFalse(FangScreen.isSmall)
        XCTAssertEqual(FangScreen.bounds, UIScreen.main.bounds)
    }
}
