import SwiftData
import XCTest
import PhotoCore
@testable import Laechelcheck

/// Regeln aus dem Spitzenplan (30.12.2026).
@MainActor
final class SpitzeTests: XCTestCase {
    private var containers: [ModelContainer] = []

    private func makeContext() throws -> ModelContext {
        let container = try ModelContainer(for: SmileCheck.self, StainEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        containers.append(container)
        return ModelContext(container)
    }

    private func analysis() throws -> SmileAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSmile", withExtension: "json"))
        return try JSONDecoder().decode(SmileAnalysis.self, from: Data(contentsOf: url))
    }

    func testDatesStayGregorianOnIslamicDevices() {
        let date = Date(timeIntervalSince1970: 1_765_000_000)
        let calendar = TextLanguage.calendar(device: Calendar(identifier: .islamicUmmAlQura))
        let text = date.formatted(Day.style(.dateTime.year(), locale: Locale(identifier: "de_SA"), calendar: calendar))
        XCTAssertTrue(text.contains("2025"), text)
    }

    func testOlderDiaryEntriesNameTheDate() throws {
        let calendar = Calendar(identifier: .gregorian)
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 12)))
        let recent = try XCTUnwrap(calendar.date(byAdding: .day, value: -6, to: now))
        let old = try XCTUnwrap(calendar.date(byAdding: .day, value: -7, to: now))
        let weekday = recent.formatted(Day.style(.dateTime.weekday(.wide), calendar: calendar))
        XCTAssertTrue(Day.entry(recent, now: now, calendar: calendar).contains(weekday))
        XCTAssertTrue(Day.entry(old, now: now, calendar: calendar).contains("13"))
    }

    func testDeletedDiaryEntryComesBack() throws {
        let context = try makeContext()
        let date = Date(timeIntervalSince1970: 1_765_000_000)
        DiaryUndo(kind: .redWine, date: date).restore(in: context)
        let entries = try context.fetch(FetchDescriptor<StainEntry>())
        XCTAssertEqual(entries.map(\.kind), [.redWine])
        XCTAssertEqual(entries.first?.date, date)
    }

    func testEndedWhiteningKeepsItsStart() {
        let saved = OnboardingStore.load()
        defer {
            WhiteningPlan.reset()
            OnboardingStore.save(saved)
        }
        OnboardingStore.save(OnboardingAnswers(values: ["birthYear": "1990"]))
        let start = Date(timeIntervalSince1970: 1_765_000_000)
        WhiteningPlan.method = .homeKit
        WhiteningPlan.start = start
        let undo = WhiteningUndo(method: .homeKit, start: start)
        WhiteningPlan.choose(.none)
        XCTAssertNil(WhiteningPlan.start)
        undo.restore()
        WhiteningPlan.choose(.homeKit, keepsStart: true)
        XCTAssertEqual(WhiteningPlan.method, .homeKit)
        XCTAssertEqual(WhiteningPlan.start, start)
    }

    func testFailedSaveLeavesNothingBehind() throws {
        struct Full: Error {}
        let context = try makeContext()
        let id = SmileSaver.save(try analysis(), photo: nil, light: nil, captureID: UUID(), in: context) { _ in throw Full() }
        XCTAssertNil(id)
        XCTAssertTrue(try context.fetch(FetchDescriptor<SmileCheck>()).isEmpty)
    }

    /// Lässt sich das Löschen oder Zurückholen nicht sichern, ist alles wie davor und gilt nicht als erledigt.
    func testFailedDeleteAndUndoChangeNothing() throws {
        struct Full: Error {}
        let context = try makeContext(), old = UserDefaults.standard.object(forKey: Restorations.key)
        defer { UserDefaults.standard.set(old, forKey: Restorations.key) }
        context.insert(StainEntry(kind: .coffee))
        XCTAssertTrue(context.sichern())
        XCTAssertFalse(DiaryUndo(kind: .tea, date: .now).restore(in: context) { _ in throw Full() })
        Restorations.note = "Krone"
        XCTAssertFalse(AppReset.wipe(context: context, badges: BadgeStore(badges: AppRecipe.badges)) { _ in throw Full() })
        XCTAssertEqual(try context.fetch(FetchDescriptor<StainEntry>()).map(\.kind), [.coffee])
        XCTAssertEqual(Restorations.note, "Krone")
    }

    func testOnlyAnUnsavedCountingResultAsksBeforeClosing() {
        XCTAssertTrue(ShadeResultView.asksBeforeClosing(isSaved: false, isMisleading: false))
        XCTAssertFalse(ShadeResultView.asksBeforeClosing(isSaved: true, isMisleading: false))
        XCTAssertFalse(ShadeResultView.asksBeforeClosing(isSaved: false, isMisleading: true))
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}
