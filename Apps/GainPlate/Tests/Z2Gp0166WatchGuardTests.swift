import XCTest
import PhotoCoreShared
@testable import GainPlate

/// GP-0166: Uhr im Schutzfall, Rest. (a) kcal-Schnellwert und Gewicht sind im Schutzfall auf der Uhr nicht erreichbar,
/// auch kein Vorschlag „70 kg“. (b) Fehlt `numberFree` im Stand (ältere iPhone-App), gilt er als gesetzt; Namen,
/// Favoriten, Gläserzahl und Zahleneingabe beachten zusätzlich `calm`. Fester Zeitpunkt und feste Zeitzone.
/// Der Uhr-Code selbst (Watch/) wird in der CI nicht übersetzt; seine Weichen prüft hier ein Blick in den Quelltext.
final class Z2Gp0166WatchGuardTests: XCTestCase {
    /// 30.11.2026, 11:33 UTC (Montag), fest.
    private let now = Date(timeIntervalSince1970: 1_796_038_400)
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? TimeZone(secondsFromGMT: 3600)!
        return c
    }

    private func snapshot(calm: Bool, numberFree: Bool) -> WatchDaySnapshot {
        WatchDaySnapshot(day: calendar.startOfDay(for: now), kcal: 2100, kcalLow: 2100, kcalHigh: 2100, estimated: false,
                         protein: 110, proteinLow: 110, proteinHigh: 110, kcalTarget: 0, proteinTarget: 0, calm: calm,
                         lastWeightKg: 70,
                         meals: [WatchMeal(id: "a", name: "Pasta", date: now, kcal: 800, low: 800, high: 800)],
                         favorites: [WatchFavorite(id: "f", name: "Brot", kcal: 300, low: 300, high: 300, protein: 10)],
                         numberFree: numberFree)
    }

    // MARK: (b) Fehlender Merker = Schutz

    func testMissingNumberFreeCountsAsProtected() throws {
        for json in [#"{"day":0,"kcal":900,"calm":false}"#, #"{"day":0}"#] {
            let day = try XCTUnwrap(WatchDaySnapshot.decode(Data(json.utf8)), json)
            XCTAssertTrue(day.numberFree, json)
            XCTAssertTrue(day.isGuarded, json)
            XCTAssertFalse(day.showsMealNames, json)
            XCTAssertFalse(day.showsFavorites, json)
            XCTAssertFalse(day.showsGlassCount, json)
            XCTAssertFalse(day.showsNumberEntry, json)
            XCTAssertFalse(day.complicationShowsNumbers, json)
        }
    }

    func testExplicitNoProtectionStillShowsEverything() throws {
        let json = #"{"day":0,"kcal":900,"calm":false,"numberFree":false}"#
        let day = try XCTUnwrap(WatchDaySnapshot.decode(Data(json.utf8)))
        XCTAssertFalse(day.isGuarded)
        XCTAssertTrue(day.showsMealNames && day.showsFavorites && day.showsGlassCount && day.showsNumberEntry)
    }

    func testCalmAloneAlsoGuards() throws {
        // Unstimmiger Stand (z. B. ältere iPhone-App): Schutzfall gemeldet, zahlenarm nicht. Im Zweifel Schutz.
        let day = snapshot(calm: true, numberFree: false)
        XCTAssertTrue(day.isGuarded)
        XCTAssertFalse(day.showsMealNames)
        XCTAssertFalse(day.showsFavorites)
        XCTAssertFalse(day.showsGlassCount)
        XCTAssertFalse(day.showsNumberEntry)
        // Auch nach dem Weg über die Uhr-Ablage (kodieren, lesen) bleibt der Schutz.
        let back = try XCTUnwrap(WatchDaySnapshot.decode(day.encoded()))
        XCTAssertTrue(back.isGuarded)
        XCTAssertFalse(back.showsNumberEntry)
        // Eine Gläserzahl geht dann gar nicht erst zur Uhr.
        let water = day.withWater(allowed: true, glasses: 4, countedIDs: ["w"])
        XCTAssertEqual(water.glasses, 0)
        XCTAssertTrue(water.countedWaterIDs.isEmpty)
    }

    func testAllFourCombinations() {
        for calm in [false, true] {
            for numberFree in [false, true] {
                let day = snapshot(calm: calm, numberFree: numberFree)
                let open: Bool = !calm && !numberFree
                let label = "calm=\(calm) numberFree=\(numberFree)"
                XCTAssertEqual(day.isGuarded, !open, label)
                XCTAssertEqual(day.showsMealNames, open, label)
                XCTAssertEqual(day.showsFavorites, open, label)
                XCTAssertEqual(day.showsGlassCount, open, label)
                XCTAssertEqual(day.showsNumberEntry, open, label)
                XCTAssertEqual(day.showsDayNumbers, open, label)
            }
        }
    }

    // MARK: Komplikation

    func testComplicationShowsNoNumbersWhenCalmEvenWithSwitchOn() throws {
        var day = snapshot(calm: true, numberFree: false)
        day.lockNumbers = true
        XCTAssertFalse(day.complicationShowsNumbers)
        XCTAssertFalse(day.showsDayNumbers)
        let back = try XCTUnwrap(WatchDaySnapshot.decode(day.encoded()))
        XCTAssertFalse(back.complicationShowsNumbers)
        // Ohne Schutz und mit Schalter: Zahlen wie bisher.
        var open = snapshot(calm: false, numberFree: false)
        open.lockNumbers = true
        XCTAssertTrue(open.complicationShowsNumbers)
        XCTAssertTrue(open.showsDayNumbers)
        // Älteres iPhone ohne Merker `numberFree`, aber mit Schalter: keine Zahlen.
        let old = #"{"day":0,"kcal":900,"calm":false,"lockNumbers":true}"#
        XCTAssertFalse(try XCTUnwrap(WatchDaySnapshot.decode(Data(old.utf8))).complicationShowsNumbers)
    }

    func testComplicationViewUsesTheGuardedRule() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("WatchWidget").appendingPathComponent("GainPlateWatchWidget.swift")
        let text = squeezed(codeLines(try String(contentsOf: url, encoding: .utf8)).joined(separator: "\n"))
        XCTAssertTrue(text.contains(squeezed("if let day = entry.day, !day.complicationShowsNumbers {")))
        XCTAssertFalse(text.contains("numberFree"))
    }

    // MARK: (a) Zahleneingabe auf der Uhr nach der Schutzprüfung des iPhones

    func testNumberEntryFollowsTheGateOfThePhone() throws {
        for gate in GateState.fourStates {
            let day = WatchDaySnapshot.make(todayMeals: [], favorites: [], weights: [WeightEntry(kg: 70)], plan: nil,
                                            gate: gate, now: now, calendar: calendar)
            let back = try XCTUnwrap(WatchDaySnapshot.decode(day.encoded()), "\(gate)")
            XCTAssertEqual(back.showsNumberEntry, !gate.numberFree, "\(gate)")
            if gate.protection {
                XCTAssertFalse(back.showsNumberEntry, "\(gate)")
                XCTAssertNil(back.lastWeightKg, "kein Gewicht als Vorschlag: \(gate)")
            }
        }
    }

    // MARK: Uhr-Quelltext (nicht in der CI übersetzt)

    private func watchViews() throws -> String {
        // …/Apps/GainPlate/Tests/<Datei> -> …/Apps/GainPlate/Watch/WatchViews.swift
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Watch").appendingPathComponent("WatchViews.swift")
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// Zeilen ohne reine Kommentarzeilen, jede ohne Leerraum am Rand.
    private func codeLines(_ text: String) -> [String] {
        text.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.hasPrefix("//") }
    }

    /// Ohne jeden Leerraum, damit Einrückung und Umbrüche den Vergleich nicht stören.
    private func squeezed(_ text: String) -> String {
        text.components(separatedBy: .whitespacesAndNewlines).joined()
    }

    func testWatchHomeOffersQuickKcalAndWeightOnlyWithoutProtection() throws {
        let lines = codeLines(try watchViews())
        for view in ["WatchQuickKcalView()", "WatchWeightView()"] {
            let index = try XCTUnwrap(lines.firstIndex { $0.contains(view) }, view)
            // Der Weg dorthin steht direkt in `if showsNumberEntry { NavigationLink { … } }`.
            let before = squeezed(lines[max(index - 3, 0)..<index].joined(separator: "\n"))
            XCTAssertTrue(before.contains(squeezed("if showsNumberEntry {")), view)
        }
        let text = squeezed(lines.joined(separator: "\n"))
        XCTAssertTrue(text.contains(squeezed("private var showsNumberEntry: Bool { store.today?.showsNumberEntry ?? false }")))
    }

    func testEntryViewsShowNoInputAndNoSuggestionInProtection() throws {
        let lines = codeLines(try watchViews())
        let text = squeezed(lines.joined(separator: "\n"))
        for view in ["WatchQuickKcalView", "WatchWeightView"] {
            let start = try XCTUnwrap(text.range(of: "struct" + view + ":View{"), view)
            let rest = String(text[start.upperBound...])
            let body = rest.components(separatedBy: "struct").first ?? rest
            XCTAssertTrue(body.contains(squeezed("} else if !(store.today?.showsNumberEntry ?? false) { WatchGuardedNote()")), view)
        }
        // Kein „70 kg“-Vorschlag ohne Freigabe.
        XCTAssertTrue(text.contains(squeezed("guard value == 0, store.today?.showsNumberEntry ?? false else { return }")))
        // Tageskarte mit Zahlen nur ohne Schutz.
        XCTAssertTrue(text.contains(squeezed("if !day.showsDayNumbers {")))
        // Fehlender Stand = Schutz: keine Weiche fällt bei fehlendem Stand auf „zeigen“.
        for loose in ["showsFavorites ?? true", "showsMealNames ?? true", "showsGlassCount ?? true", "showsNumberEntry ?? true",
                      "numberFree ?? false", "isGuarded ?? false", "day.numberFree"] {
            XCTAssertFalse(text.contains(squeezed(loose)), loose)
        }
    }
}
