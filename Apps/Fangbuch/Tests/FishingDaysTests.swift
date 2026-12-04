import XCTest
import SwiftData
import PhotoCore
@testable import Fangbuch

/// Angeltage ohne Fang, Erfolgsquote, Gewässer-Übersicht und Tabellen-Export.
@MainActor
final class FishingDaysTests: XCTestCase {
    private var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private func demo() throws -> CatchAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCatch", withExtension: "json"))
        return try JSONDecoder().decode(CatchAnalysis.self, from: Data(contentsOf: url))
    }

    private func day(_ d: Int, _ m: Int, hour: Int = 10) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: m, day: d, hour: hour))!
    }

    private func container() throws -> ModelContainer {
        try ModelContainer(for: Schema(FangbuchStore.modelTypes), configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    func testSuccessRateCountsBlankDaysAndEachDayOnce() throws {
        // Behälter festhalten: sonst wird er sofort freigegeben und der Kontext stürzt ab.
        let store = try container()
        let context = store.mainContext
        let base = try demo()
        let catches = [
            Catch(analysis: base, species: .pike, name: "Hecht", region: .by, lengthCm: 60, measured: true, bait: .wobbler,
                  water: "Ammersee", released: true, photo: nil, date: day(1, 6, hour: 7)),
            Catch(analysis: base, species: .perch, name: "Barsch", region: .by, lengthCm: 25, measured: true, bait: .softbait,
                  water: "Ammersee", released: true, photo: nil, date: day(1, 6, hour: 19)),
            Catch(analysis: base, species: .perch, name: "Barsch", region: .by, lengthCm: 28, measured: true, bait: .softbait,
                  water: "Isar", released: false, photo: nil, date: day(3, 6))
        ]
        catches.forEach(context.insert)
        let blanks = [BlankDay(date: day(2, 6), water: "Isar"), BlankDay(date: day(5, 6), water: "ammersee ")]
        blanks.forEach(context.insert)

        let stats = FishingLog.dayStats(catches: catches, blanks: blanks, calendar: calendar)
        XCTAssertEqual(stats.total, 4)
        XCTAssertEqual(stats.withCatch, 2)
        XCTAssertEqual(stats.successRate ?? 0, 0.5, accuracy: 0.001)
        XCTAssertNil(FishingLog.dayStats(catches: [], blanks: [], calendar: calendar).successRate)
        XCTAssertTrue(FishingLog.hasBlank(on: day(2, 6, hour: 22), in: blanks, calendar: calendar))
        XCTAssertFalse(FishingLog.hasBlank(on: day(3, 6), in: blanks, calendar: calendar))

        // Gewässer: Schreibweise egal, zuletzt besuchtes zuerst, Tage mit und ohne Fang je Gewässer.
        let waters = FishingLog.waters(catches: catches, blanks: blanks, calendar: calendar)
        XCTAssertEqual(waters.map(\.name), ["Ammersee", "Isar"])
        XCTAssertEqual(waters[0].catches, 2)
        XCTAssertEqual(waters[0].days, 2)
        XCTAssertEqual(waters[0].withCatch, 1)
        XCTAssertEqual(waters[1].days, 2)
        XCTAssertEqual(waters[1].topSpecies, "Barsch")
    }

    func testWaterMapUsesRoundedPlaceOnlyWhenKnown() throws {
        let base = try demo()
        let located = Catch(analysis: base, species: .pike, name: "Hecht", region: .by, lengthCm: 60, measured: true, bait: .wobbler,
                            water: "Ammersee", released: true, photo: nil, date: day(1, 6))
        located.latitude = 47.987
        located.longitude = 11.123
        let unlocated = Catch(analysis: base, species: .carp, name: "Karpfen", region: .by, lengthCm: 60, measured: true, bait: .boilie,
                              water: "Weiher", released: true, photo: nil, date: day(2, 6))
        let waters = FishingLog.waters(catches: [located, unlocated], blanks: [], calendar: calendar)
        let ammersee = try XCTUnwrap(waters.first { $0.name == "Ammersee" })
        XCTAssertEqual(ammersee.latitude ?? 0, 47.99, accuracy: 0.0001)
        XCTAssertNotNil(FishingLog.mapsURL(for: ammersee))
        let weiher = try XCTUnwrap(waters.first { $0.name == "Weiher" })
        XCTAssertNil(FishingLog.mapsURL(for: weiher))
    }

    /// Tabelle: unbestätigte Art und geschätzte Länge bleiben erkennbar (Nr. 37), kein Ort, Formeln entschärft.
    func testTableKeepsUncertaintyAndNoLocation() throws {
        let base = try demo()
        let sure = Catch(analysis: base, species: .pike, name: "Hecht", region: .by, lengthCm: 64.5, measured: true, bait: .wobbler,
                         water: "Ammersee", released: false, photo: nil, date: day(1, 6))
        sure.latitude = 47.99
        sure.longitude = 11.12
        sure.note = "=SUMME(A1); \"groß\""
        let unsure = Catch(analysis: base, region: .by, lengthCm: 30, measured: false, bait: .worm,
                           water: "Isar", released: true, photo: nil, date: day(2, 6))
        XCTAssertFalse(unsure.speciesConfirmed)
        let csv = FishingLog.csv(catches: [unsure, sure], blanks: [BlankDay(date: day(3, 6), water: "Isar")], calendar: calendar)
        let lines = csv.components(separatedBy: "\r\n").filter { !$0.isEmpty }
        XCTAssertEqual(lines.count, 4)
        XCTAssertEqual(lines[0].components(separatedBy: ";").count, 12)
        // Nach Datum sortiert: sicherer Fang zuerst.
        XCTAssertTrue(lines[1].contains("Ammersee"))
        XCTAssertTrue(lines[1].contains("64"))
        XCTAssertFalse(csv.contains("47.99") || csv.contains("47,99") || csv.contains("11.12") || csv.contains("11,12"))
        XCTAssertTrue(lines[1].contains("\"'=SUMME(A1); \"\"groß\"\"\""))
        let unsureFields = lines[2].components(separatedBy: ";")
        XCTAssertEqual(unsureFields[5], T("csv.no"))   // Art bestätigt
        XCTAssertEqual(unsureFields[7], T("csv.no"))   // Länge gemessen
        XCTAssertTrue(lines[3].contains(T("csv.kind.blank")))
    }

    func testDeleteAllRemovesEveryStoredKind() throws {
        // Behälter festhalten: sonst wird er sofort freigegeben und der Kontext stürzt ab.
        let store = try container()
        let context = store.mainContext
        let base = try demo()
        context.insert(Catch(analysis: base, species: .pike, name: "Hecht", region: .by, lengthCm: 60, measured: true, bait: .wobbler,
                             water: "Ammersee", released: true, photo: nil))
        context.insert(BlankDay(water: "Isar"))
        try context.save()
        FangbuchStore.deleteAll(in: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Catch>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<BlankDay>()), 0)
    }

    /// Faire Obergrenze: nur mit Zugang, je Tag und Monat, neuer Tag beginnt bei null.
    func testQuotaLimitsPhotosPerDayAndMonth() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "fangbuch.quota.test"))
        defaults.removePersistentDomain(forName: "fangbuch.quota.test")
        let quota = CatchQuota(defaults: defaults, calendar: calendar)
        XCTAssertEqual(quota.start(hasAccess: true, now: day(1, 6)), .allowed)
        for _ in 0..<CatchQuota.dailyCap { quota.record(now: day(1, 6)) }
        XCTAssertEqual(quota.start(hasAccess: true, now: day(1, 6, hour: 20)), .dailyCapReached)
        XCTAssertEqual(quota.start(hasAccess: false, now: day(1, 6, hour: 20)), .allowed)
        XCTAssertEqual(quota.start(hasAccess: true, now: day(2, 6)), .allowed)
        var date = day(2, 6)
        while quota.usedThisMonth(now: date) < CatchQuota.monthlyCap {
            if quota.usedToday(now: date) >= CatchQuota.dailyCap { date = calendar.date(byAdding: .day, value: 1, to: date)! }
            quota.record(now: date)
        }
        XCTAssertEqual(quota.start(hasAccess: true, now: calendar.date(byAdding: .day, value: 1, to: date)!), .monthlyCapReached)
        XCTAssertEqual(quota.start(hasAccess: true, now: day(1, 7)), .allowed)
        defaults.removePersistentDomain(forName: "fangbuch.quota.test")
    }
}
