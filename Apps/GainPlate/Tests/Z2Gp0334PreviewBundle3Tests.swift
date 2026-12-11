import XCTest
@testable import GainPlate

/// GP-0334 bis GP-0336 (Bündel 3 der Vorschau): Woche als Kapseln, Mahlzeiten nach Tageszeit, fünf Messstreifen.
/// Alles ab Werk aus; der Schutzfall bleibt unberührt (Karten nur, wo die Seite ohnehin Zahlen zeigt).
final class Z2Gp0334PreviewBundle3Tests: XCTestCase {
    private func fresh(_ name: String) -> UserDefaults {
        let suite = "\(name)-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    func testWeekStyleDefaultsAndLegacy() {
        let d = fresh("gp334")
        XCTAssertEqual(Z2PreviewFlags.weekStyle(defaults: d), .standard, "ab Werk bisherige Wochenleiste")
        XCTAssertFalse(Z2PreviewFlags.weekBars(defaults: d))
        d.set(true, forKey: Z2PreviewFlags.weekBarsKey)
        XCTAssertEqual(Z2PreviewFlags.weekStyle(defaults: d), .bars, "früherer Schalter zählt als Balken")
        XCTAssertTrue(Z2PreviewFlags.weekBars(defaults: d))
        d.set(Z2PreviewFlags.WeekStyle.capsules.rawValue, forKey: Z2PreviewFlags.weekStyleKey)
        XCTAssertEqual(Z2PreviewFlags.weekStyle(defaults: d), .capsules)
        XCTAssertFalse(Z2PreviewFlags.weekBars(defaults: d))
        XCTAssertEqual(Z2PreviewFlags.weekStyle(raw: "unbekannt", legacyBars: false), .standard)
        XCTAssertEqual(Z2PreviewFlags.WeekStyle.allCases.count, 3)
    }

    func testMealsRank3Tabs() {
        let d = fresh("gp335")
        XCTAssertEqual(Z2PreviewFlags.mealsVariant(defaults: d), .standard)
        d.set(Z2PreviewFlags.MealsVariant.rank3.rawValue, forKey: Z2PreviewFlags.mealsVariantKey)
        XCTAssertEqual(Z2PreviewFlags.mealsVariant(defaults: d), .rank3)
        XCTAssertTrue(Z2PreviewFlags.meals(defaults: d), "Balken je Mahlzeit auch in Platz 3")
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let morning = cal.date(from: DateComponents(year: 2026, month: 12, day: 9, hour: 8))!
        let noon = cal.date(from: DateComponents(year: 2026, month: 12, day: 9, hour: 12))!
        let meals = [Meal(date: morning, name: "Haferflocken", kcal: 420, protein: 15, origin: .own),
                     Meal(date: noon, name: "Linsensalat", kcal: 480, protein: 22, origin: .own)]
        XCTAssertEqual(Z2MealsTab.inKind(meals, kind: .breakfast, calendar: cal).map(\.name), ["Haferflocken"])
        XCTAssertEqual(Z2MealsTab.inKind(meals, kind: .lunch, calendar: cal).map(\.name), ["Linsensalat"])
        XCTAssertTrue(Z2MealsTab.inKind(meals, kind: .snack, calendar: cal).isEmpty)
        XCTAssertEqual(Set(TodayTimeGroups.Kind.allCases.map(Z2MealsTab.tabKey)).count, 4, "vier eigene Reiter-Namen")
    }

    func testMeasureStripsScales() {
        let d = fresh("gp336")
        XCTAssertFalse(Z2PreviewFlags.measureStrips(defaults: d), "ab Werk aus")
        let journey = Z2ProgressBoard.Journey(startKg: 78.3, currentKg: 79.3, goalKg: 83.3, progress: 0.2)
        XCTAssertEqual(Z2MeasureStrips.weight(journey).point, 0.2, accuracy: 0.0001)
        XCTAssertTrue(Z2MeasureStrips.change(journey).fills)
        XCTAssertFalse(Z2MeasureStrips.goalReached(journey))
        XCTAssertTrue(Z2MeasureStrips.goalReached(Z2ProgressBoard.Journey(startKg: 78.3, currentKg: 84, goalKg: 83.3, progress: 1)))
        XCTAssertTrue(Z2MeasureStrips.goalReached(Z2ProgressBoard.Journey(startKg: 90, currentKg: 84, goalKg: 85, progress: 1)),
                      "auch bei sinkendem Weg zählt die Richtung")
        // Sollbereich 2.600–2.900, Schnitt 2.430: Skala bis 2.900 × 1,25 = 3.625.
        let kcal = Z2MeasureStrips.kcal(average: 2_430, low: 2_600, high: 2_900, target: 2_840)!
        XCTAssertEqual(kcal.point, 2_430 / 3_625, accuracy: 0.0001)
        XCTAssertEqual(kcal.band!.lowerBound, 2_600 / 3_625, accuracy: 0.0001)
        XCTAssertNil(kcal.tick, "mit Band kein zusätzlicher Strich")
        let noRange = Z2MeasureStrips.kcal(average: 2_430, low: nil, high: nil, target: 2_840)!
        XCTAssertNil(noRange.band)
        XCTAssertEqual(noRange.tick!, 2_840 / 3_550, accuracy: 0.0001)
        XCTAssertNil(Z2MeasureStrips.kcal(average: 0, low: nil, high: nil, target: 2_840), "ohne Einträge kein Streifen")
        let spent = Z2MeasureStrips.spent(Z2ProgressBoard.Balance(intake: 2_430, expenditure: 2_650))
        XCTAssertEqual(spent.point, 2_650 / 3_180, accuracy: 0.0001)
        XCTAssertEqual(spent.tick!, 2_430 / 3_180, accuracy: 0.0001)
        let bmi = Z2MeasureStrips.bmi(23.4)!
        XCTAssertEqual(bmi.point, 8.4 / 20, accuracy: 0.0001)
        XCTAssertEqual(bmi.band!.upperBound, 0.5, accuracy: 0.0001)
        XCTAssertEqual(Z2MeasureStrips.bmi(50)!.point, 1, "außerhalb der Skala am Rand")
        XCTAssertNil(Z2MeasureStrips.bmi(0))
        XCTAssertFalse(Z2MeasureStripsCard.hasContent(journey: nil, averageEaten: nil, balance: nil, bmi: nil),
                       "ohne Werte keine Karte")
        XCTAssertTrue(Z2MeasureStripsCard.hasContent(journey: nil, averageEaten: nil, balance: nil, bmi: 23.4))
    }

    func testProgressHidesStripsWithoutWeightNumbers() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewProgressView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("guard Z2PreviewFlags.measureStrips(), data.showsWeightNumbers else { return false }"),
                      "Schutzfall: keine Messstreifen ohne Gewichtszahlen")
    }
}

/// Vorschau-Kombinationen (Koordinator 10.12.): Profil-Reihenfolgen im Schutzfall ohne doppelte Gruppentitel.
final class Z2PreviewCombinationTests: XCTestCase {
    func testProtectionProfileOrdersShowEachTitleOnce() {
        let all: [NewProfileRows.Row] = NewProfileRows.Row.allCases
        for variant in Z2PreviewFlags.ProfileVariant.allCases {
            let rows = Z2ProfileFlat.rows(all, cardShown: true, protection: true, variant: variant)
            XCTAssertEqual(rows.first, .help, "\(variant): Hilfe vorn im Schutzfall")
            let titles: [String] = rows.compactMap { Z2ProfileFlat.previewTitleKey(variant: variant, before: $0, in: rows) }
            XCTAssertEqual(titles.count, Set(titles).count, "\(variant): jeder Gruppentitel nur einmal: \(titles)")
        }
    }
}

/// GP-0338 (Vorschau „weniger Ringe“, Paket 7).
final class Z2Gp0338FewerRingsTests: XCTestCase {
    func testOffByDefaultAndWeekStripRule() {
        let suite = "gp338-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertFalse(Z2PreviewFlags.fewerRings(defaults: d), "ab Werk aus")
        XCTAssertEqual(Z2PreviewFlags.effectiveWeekStyle(.standard, fewerRings: false), .standard)
        XCTAssertEqual(Z2PreviewFlags.effectiveWeekStyle(.standard, fewerRings: true), .bars, "Bisher wird zu Balken")
        XCTAssertEqual(Z2PreviewFlags.effectiveWeekStyle(.capsules, fewerRings: true), .capsules, "gewählte Form bleibt")
    }
}

/// GP-0339/0340 (Befund „zu nah am bekannten Vorbild“): eigener Ergebnis-Kopf und Eintragen-Blatt mit Hauptknopf.
final class Z2Gp0339ResultHeadTests: XCTestCase {
    func testOffByDefault() {
        let suite = "gp339-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertFalse(Z2PreviewFlags.resultHead(defaults: d))
        XCTAssertFalse(Z2PreviewFlags.entrySheet(defaults: d))
    }

    func testSegmentsAndBand() {
        // 30 g Eiweiß (120 kcal), 60 g Kohlenhydrate (240 kcal), 20 g Fett (180 kcal): 540 kcal.
        let parts = Z2ResultHead.segments(protein: 30, carbs: 60, fat: 20)
        XCTAssertEqual(parts.map { $0.macro }, [.protein, .carbs, .fat])
        XCTAssertEqual(parts[0].share, 120.0 / 540, accuracy: 0.0001)
        XCTAssertEqual(parts[2].share, 180.0 / 540, accuracy: 0.0001)
        XCTAssertEqual(parts.reduce(0) { $0 + $1.share }, 1, accuracy: 0.0001)
        XCTAssertTrue(Z2ResultHead.segments(protein: 0, carbs: 0, fat: 0).isEmpty, "ohne Nährwerte kein Balken")
        let band = Z2ResultHead.band(kcal: 600, low: 520, high: 640)!
        XCTAssertEqual(band.high, 640.0 / 768, accuracy: 0.0001)
        XCTAssertEqual(band.point, 600.0 / 768, accuracy: 0.0001)
        XCTAssertNil(Z2ResultHead.band(kcal: 600, low: 640, high: 520), "keine verdrehte Spanne")
        XCTAssertEqual(Z2ResultHead.band(kcal: 900, low: 520, high: 640)!.point, 900.0 / 1_080, accuracy: 0.0001)
    }

    func testEntrySheetMainButtonAndRows() {
        let tiles = Z2PlusSheet.tiles(from: NewEntryChoice.allCases)
        XCTAssertEqual(Z2PlusSheet.mainChoice(from: tiles), .photo)
        XCTAssertEqual(Z2PlusSheet.listRows(from: tiles), [.barcode, .search, .saved])
        let noPhoto = tiles.filter { $0 != .photo }
        XCTAssertNil(Z2PlusSheet.mainChoice(from: noPhoto), "ohne Foto-Weg kein Hauptknopf")
        XCTAssertEqual(Z2PlusSheet.listRows(from: noPhoto), [.barcode, .search, .saved])
        // Foto braucht Kauf oder die Tagesgrenze ist erreicht: kein Hauptknopf, Gratis-Wege zuerst, Foto am Ende.
        XCTAssertNil(Z2PlusSheet.mainChoice(from: tiles, photoAllowed: false))
        XCTAssertEqual(Z2PlusSheet.listRows(from: tiles, photoAllowed: false), [.search, .barcode, .saved, .photo])
    }
}
