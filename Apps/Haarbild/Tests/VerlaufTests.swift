import XCTest
import SwiftData
import UIKit
import PhotoCore
import PhotoCoreShared
@testable import Haarbild

/// Haarfeld, Vergleich, Termine, Erinnerungen, Sprache und Bericht.
@MainActor
final class VerlaufTests: XCTestCase {
    private let calendar = Calendar.current

    private func analysis(_ density: Double = 6, comparable: String = "yes") -> HairAnalysis {
        HairAnalysis(usable: true, issue: "none", confidence: "medium", scale: "norwood", stageLow: 2, stageHigh: 3,
                     densityIndex: density,
                     zones: HairZone.allCases.map { ZoneRating(zone: $0.rawValue, density: density, comment: "") },
                     pattern: "", hairType: "", scalp: "healthy", scalpNote: "", carePlan: [], changeVsPrevious: "",
                     comparable: comparable, comparableNote: "", seeDoctor: false, doctorReason: "", summary: "", note: "")
    }

    private func day(_ offset: Int, from date: Date = .now) -> Date {
        calendar.date(byAdding: .day, value: offset, to: date) ?? date
    }

    private func photo() -> Data {
        UIGraphicsImageRenderer(size: CGSize(width: 30, height: 40)).image { context in
            UIColor.brown.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 30, height: 40))
        }.jpegData(compressionQuality: 0.8) ?? Data([1])
    }

    private func check(_ offset: Int, _ density: Double = 6, comparable: String = "yes", zones: Int = 3) -> HairCheck {
        HairCheck(date: day(offset), photo: photo(), extraPhotos: (1..<max(zones, 1)).map { _ in photo() },
                  analysis: analysis(density, comparable: comparable))
    }

    private func store() throws -> (ModelContainer, ModelContext) {
        let container = try ModelContainer(for: HairCheck.self, Treatment.self, CareLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return (container, container.mainContext)
    }

    private func plan(_ values: [String: String] = [:], start: Date = .now) -> HairPlan {
        HairPlan.make(from: OnboardingAnswers(values: values), now: start)
    }

    // MARK: Haarfeld

    func testHaarfeldShowsMoreStrokesForDenserHair() {
        XCTAssertEqual(DensityLevel.allCases.map(HaarfeldMath.count), [12, 24, 42, 68])
        for zone in HairZone.allCases {
            let size = CGSize(width: 110, height: 200)
            for index in 0..<68 {
                let stroke = HaarfeldMath.stroke(index, zone: zone, size: size, length: 34)
                XCTAssertEqual(stroke, HaarfeldMath.stroke(index, zone: zone, size: size, length: 34), "jeder Strich hat seinen festen Platz")
                XCTAssertTrue(CGRect(origin: .zero, size: size).insetBy(dx: -12, dy: -6).contains(stroke.start))
                XCTAssertTrue(CGRect(origin: .zero, size: size).insetBy(dx: -12, dy: -6).contains(stroke.end))
            }
        }
    }

    func testHaarfeldMarksOnlyTheChange() {
        XCTAssertTrue(HaarfeldMath.kinds(level: .thin, previous: nil).allSatisfy { $0 == .standing })
        XCTAssertTrue(HaarfeldMath.kinds(level: .thin, previous: .thin).allSatisfy { $0 == .standing })
        let more = HaarfeldMath.kinds(level: .medium, previous: .thin)
        XCTAssertEqual(more.count, 42)
        XCTAssertEqual(more.filter { $0 == .added }.count, 18)
        let less = HaarfeldMath.kinds(level: .thin, previous: .medium)
        XCTAssertEqual(less.filter { $0 == .missing }.count, 18)
        XCTAssertEqual(less.filter { $0 == .standing }.count, 24)
    }

    // MARK: Urteil und Vergleich

    func testStoryNeverComparesACheckWithItself() throws {
        let (container, context) = try store()
        let only = check(-1)
        context.insert(only)
        let story = try XCTUnwrap(HairMath.story(of: only, in: [only]))
        XCTAssertEqual(story.verdict, .first)
        XCTAssertNil(story.previousDate)
        XCTAssertTrue(story.previous.isEmpty)
        withExtendedLifetime(container) {}
    }

    func testStoryNamesTheChangeAndTheCheckBefore() throws {
        let (container, context) = try store()
        let first = check(-60, 4)
        let second = check(-30, 7)
        [first, second].forEach { context.insert($0) }
        let story = try XCTUnwrap(HairMath.story(of: second, in: [second, first]))
        XCTAssertEqual(story.verdict, .denser)
        XCTAssertEqual(story.previousDate, first.date)
        XCTAssertEqual(story.previous[.hairline], .thin)
        XCTAssertEqual(story.levels[.hairline], .medium)

        let fresh = HairMath.story(new: analysis(7.2), date: .now, history: [first, second])
        XCTAssertEqual(fresh.verdict, .unchanged)
        XCTAssertEqual(fresh.previousDate, second.date)

        // Nicht vergleichbare Fotos dürfen keine Veränderung zeigen.
        let wet = HairMath.story(new: analysis(2, comparable: "no"), date: .now, history: [first, second])
        XCTAssertEqual(wet.verdict, .notComparable)
        XCTAssertTrue(wet.previous.isEmpty)
        withExtendedLifetime(container) {}
    }

    func testComparePairIsOldestAndNewestOfOneZone() throws {
        let (container, context) = try store()
        let a = check(-90), b = check(-60, zones: 1), c = check(-30), wet = check(-1, comparable: "no")
        [a, b, c, wet].forEach { context.insert($0) }
        XCTAssertNil(HairMath.comparePair([a], zone: .hairline))
        let hairline = try XCTUnwrap(HairMath.comparePair([c, wet, a, b], zone: .hairline))
        XCTAssertTrue(hairline.before === a && hairline.after === c, "nicht vergleichbare Fotos sind nicht der Vorschlag")
        XCTAssertNil(HairMath.comparePair([a, b], zone: .crown), "nur ein Foto vom Wirbel")
        withExtendedLifetime(container) {}
    }

    func testImportedPhotosDoNotMoveTheNextCheck() throws {
        let (container, context) = try store()
        let real = check(-20)
        let imported = HairCheck(importedOn: day(-2), photos: [.hairline: photo()])
        [real, imported].forEach { context.insert($0) }
        XCTAssertTrue(HairMath.lastCheck([imported, real]) === real)
        XCTAssertNil(HairMath.lastCheck([imported]))
        withExtendedLifetime(container) {}
    }

    // MARK: Plan und Termine

    func testNewAnswersKeepStartRhythmAndSuggestions() {
        var old = plan(["washes": "3"], start: day(-50))
        old.rhythmWeeks = 6
        old.adopt([CareSuggestion(title: "Neu", detail: "d", reason: "", frequency: "weekly")])
        let kept = plan(["washes": "5", "hairType": "curly"]).keeping(old)
        XCTAssertEqual(kept.startDate, old.startDate)
        XCTAssertEqual(kept.rhythmWeeks, 6)
        XCTAssertEqual(kept.washesPerWeek, 5)
        XCTAssertEqual(kept.routine.filter(\.fromCheck).map(\.title), ["Neu"])
        XCTAssertLessThanOrEqual(kept.routine.count, HairPlan.maxRoutine)
    }

    func testANewHalfYearFollowsTheFirst() {
        let start = Date(timeIntervalSince1970: 1_790_000_000)
        let p = plan(start: start)
        XCTAssertEqual(p.currentDates(now: start), p.checkDates)
        XCTAssertEqual(p.currentDates(now: day(168, from: start)), p.checkDates, "der letzte Termin gehört noch dazu")
        let next = p.currentDates(now: day(170, from: start))
        XCTAssertEqual(next.first, p.checkDates.last)
        XCTAssertEqual(next.count, 7)
        XCTAssertGreaterThan(p.currentEnd(now: day(400, from: start)), day(400, from: start))
    }

    func testDatesAreDoneOnlyWithARealCheck() {
        let start = day(-56)
        let dates = plan(start: start).currentDates()
        XCTAssertEqual(HairPlan.doneDates(dates, checks: []), [])
        let done = HairPlan.doneDates(dates, checks: [start, day(29, from: start)])
        XCTAssertTrue(done.contains(0))
        XCTAssertTrue(done.contains(1), "einen Tag später zählt auch")
        XCTAssertFalse(done.contains(dates.count - 1))
    }

    // MARK: Erinnerungen

    func testCheckReminderIsInTheMorningOfTheNextCheck() throws {
        let last = try XCTUnwrap(calendar.date(bySettingHour: 20, minute: 30, second: 0, of: .now))
        let p = plan()
        let date = try XCTUnwrap(CheckReminder.date(plan: p, lastCheck: last, now: last))
        XCTAssertEqual(calendar.component(.hour, from: date), 10)
        XCTAssertEqual(HairMath.daysUntil(date, now: last), 28)
        XCTAssertNil(CheckReminder.date(plan: p, lastCheck: nil))
        XCTAssertNil(CheckReminder.date(plan: nil, lastCheck: last))
        XCTAssertNil(CheckReminder.date(plan: p, lastCheck: day(-40)), "kein Termin in der Vergangenheit")
    }

    func testCareReminderSkipsTodayWhenDone() throws {
        let noon = try XCTUnwrap(calendar.date(bySettingHour: 12, minute: 0, second: 0, of: .now))
        let open = CareReminder.evenings(doneToday: false, now: noon)
        XCTAssertEqual(open.map(\.0), Array(0..<7))
        XCTAssertTrue(open.allSatisfy { calendar.component(.hour, from: $0.1) == 21 })
        XCTAssertEqual(CareReminder.evenings(doneToday: true, now: noon).map(\.0), Array(1..<7))
        let late = try XCTUnwrap(calendar.date(bySettingHour: 22, minute: 0, second: 0, of: .now))
        XCTAssertEqual(CareReminder.evenings(doneToday: false, now: late).first?.0, 1)
    }

    // MARK: Löschen, Bericht, Nachfragen

    func testDeleteAllResetsTheReminderSwitches() throws {
        let name = "haarbild.test.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(false, forKey: CheckReminder.enabledKey)
        defaults.set(true, forKey: CareReminder.enabledKey)
        defaults.set("fr", forKey: AppLang.key)
        LocalData.clearSettings(defaults)
        XCTAssertNil(defaults.object(forKey: CheckReminder.enabledKey))
        XCTAssertNil(defaults.object(forKey: CareReminder.enabledKey))
        XCTAssertEqual(defaults.string(forKey: AppLang.key), "fr", "die Sprache bleibt")
    }

    func testReportHasRoomForEveryCheckAndNote() {
        for checks in 1...15 {
            for treatments in [0, 3, 10, 11, 60] {
                let pages = HairReport.pages(checks: checks, treatments: treatments)
                XCTAssertEqual(pages.flatMap { Array($0.checks) }, Array(0..<checks))
                XCTAssertEqual(pages.flatMap { Array($0.treatments) }, Array(0..<treatments))
                XCTAssertEqual(pages.filter(\.isFirst).count, 1)
            }
        }
    }

    func testReportIsWrittenAndCleanedUp() throws {
        let (container, context) = try store()
        let checks = [check(-60), check(-30), check(-1)]
        checks.forEach { context.insert($0) }
        XCTAssertNil(HairReport.makePDF(checks: [], treatments: []))
        let url = try XCTUnwrap(HairReport.makePDF(checks: checks, treatments: []))
        let document = try XCTUnwrap(CGPDFDocument(url as CFURL))
        XCTAssertEqual(document.numberOfPages, 2)
        HairReport.removeOldFiles()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path), "Berichte mit Fotos bleiben nicht liegen")
        withExtendedLifetime(container) {}
    }

    func testAskSheetSendsOnlyWhatWasTyped() {
        XCTAssertTrue(AskSheet.additions(question: "  ", fact: "\n").isEmpty)
        let sent = AskSheet.additions(question: " Schuppen? ", fact: "")
        XCTAssertEqual(Array(sent.values), ["Schuppen?"])
        XCTAssertEqual(AskSheet.additions(question: "a", fact: "b").count, 2)
    }

    func testSteadyBadgeNeedsNoThinnerZone() {
        XCTAssertFalse(Achievements.isSteady(from: [:], to: [:]))
        XCTAssertFalse(Achievements.isSteady(from: [.top: .thin], to: [.crown: .dense]), "keine gemeinsame Zone")
        XCTAssertTrue(Achievements.isSteady(from: [.top: .thin, .crown: .dense], to: [.top: .medium]))
        XCTAssertFalse(Achievements.isSteady(from: [.top: .medium, .crown: .thin], to: [.top: .thin, .crown: .dense]))
    }

    // MARK: Kamera

    func testCameraHasATemplateForEveryShotAndNoQuestionField() throws {
        let (container, context) = try store()
        let hairlineOnly = check(-30, zones: 1)
        context.insert(hairlineOnly)
        let config = AppRecipe.scanConfig(plan: nil, previous: nil)
        XCTAssertNil(config.descriptionPrompt)
        XCTAssertEqual(config.referenceImages.count, 1 + config.extraShots.count)
        let own = AppRecipe.templates(hairlineOnly)
        XCTAssertEqual(own.count, 3, "eigenes Foto, danach gezeichnete Umrisse")
        withExtendedLifetime(container) {}
    }

    // MARK: Sprache und Widget

    func testEveryLanguageHasEveryText() throws {
        let german = try strings("de")
        for code in AppLang.codes {
            let table = try strings(code)
            XCTAssertEqual(Set(table.keys), Set(german.keys), code)
            XCTAssertFalse(table.values.contains { $0.trimmingCharacters(in: .whitespaces).isEmpty }, code)
        }
    }

    private func strings(_ code: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: code))
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
    }

    func testLanguageSwitchAndSingular() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer {
            UserDefaults.standard.set(before, forKey: AppLang.key)
            AppLang.applyToCore()
        }
        AppLang.choose("pl")
        XCTAssertEqual(T("tab.today"), "Dziś")
        AppLang.choose("de")
        XCTAssertEqual(T("tab.today"), "Heute")
        XCTAssertEqual(T("timeline.weeks", 1), "Dazwischen liegt 1 Woche.")
        XCTAssertEqual(T("timeline.weeks", 4), "Dazwischen liegen 4 Wochen.")
        XCTAssertEqual(T("today.free", 1), "Gratis-Checks übrig: 1", "ohne eigene Einzahl bleibt der Text")
        let wash = HairPlan.baseRoutine(hairType: "straight", washes: 1, concern: "top", currentCare: [], sex: .male)
        AppLang.choose("en")
        XCTAssertEqual(wash.first?.shownTitle, "Scalp massage", "die Grund-Routine folgt der Sprache")
    }

    func testWidgetFollowsTheLanguageAndClears() {
        let store = HairWidget.store
        let before = store.string(HairWidget.Key.language)
        defer { store.set(before, for: HairWidget.Key.language) }
        HairWidget.shareLanguage("nl")
        // Ohne App-Gruppe (unsignierter Testlauf) gibt es keine Ablage; dann ist hier nichts zu prüfen.
        guard store.string(HairWidget.Key.language) != nil else { return }
        XCTAssertEqual(store.string(HairWidget.Key.language), "nl")
        HairWidgetValues(nextCheck: day(3), routineDone: 1, routineTotal: 2).write(to: store)
        XCTAssertEqual(HairWidgetValues.read(from: store)?.daysLeft(), 3)
        HairWidgetValues.clear(store)
        XCTAssertNil(HairWidgetValues.read(from: store))
    }
}
