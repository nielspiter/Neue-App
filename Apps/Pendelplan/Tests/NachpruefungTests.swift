import XCTest
import PhotoCore
@testable import Pendelplan

/// Nachprüfung vom 27.12.2026, Ablauf: Datenschutz-Angaben, Auswertung ohne Dienst, Weitergabe, Hinweise.
final class NachpruefungTests: XCTestCase {
    private let monday = CivilDay(2027, 3, 1)

    private var weekly: CarePlan { CarePlan(model: .weekly, start: monday, starter: .me, handoverMinutes: 990) }

    private func everyLanguage(_ check: (String) throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: LanguageSettings.storageKey) ?? ""
        defer {
            LanguageSettings.select(before)
            AppRecipe.applyLanguage()
        }
        for code in LanguageSettings.codes {
            LanguageSettings.select(code)
            AppRecipe.applyLanguage()
            try check(code)
        }
    }

    // MARK: N1

    func testPrivacyManifestNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        func reasons(_ category: String) -> [String]? {
            types.first { $0["NSPrivacyAccessedAPIType"] as? String == category }?["NSPrivacyAccessedAPITypeReasons"] as? [String]
        }
        XCTAssertEqual(reasons("NSPrivacyAccessedAPICategoryUserDefaults"), ["CA92.1"])
        XCTAssertEqual(reasons("NSPrivacyAccessedAPICategoryFileTimestamp"), ["C617.1"])
    }

    // MARK: N2

    /// Ohne Adresse des Dienstes gibt es kein Beispiel zum eigenen Foto, sondern eine Meldung in jeder Sprache.
    func testWithoutServiceThereIsNoSampleResult() async {
        XCTAssertNil(ScreenshotSupport.sampleLetter)
        let client = AnalysisClient(appID: AppRecipe.appID, proxy: ProxyConfig(baseURL: nil, sharedSecret: ""),
                                    demoResult: ScreenshotSupport.sampleLetter)
        do {
            _ = try await client.analyze(DocumentAnalysis.self, imagesJPEG: [Data([1])], context: [:])
            XCTFail("ohne Dienst darf nichts herauskommen")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .notConfigured)
        }
        var texts: Set<String> = []
        everyLanguage { code in
            XCTAssertEqual(AnalysisError.notConfigured.errorDescription, T("scan.unavailable"), code)
            texts.insert(T("scan.unavailable"))
        }
        XCTAssertEqual(texts.count, LanguageSettings.codes.count)
    }

    /// Der Satz zur Übertragung steht nur da, wenn das Foto wirklich hinausging.
    func testTransferNoteOnlyAfterTransfer() {
        XCTAssertNil(PhotoSheet.transferNote(wasSent: false))
        XCTAssertEqual(PhotoSheet.transferNote(wasSent: true), T("review.privacy"))
    }

    // MARK: N3 im Speicher

    /// Rückfrage nur, wenn vergangene Nächte betroffen sind; die Zahl stimmt mit dem Kalender überein.
    @MainActor
    func testEarlierPlanAsksFirst() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = DataStore(folder: folder, holidayFile: nil)
        let today = store.today
        var old = weekly
        old.start = today.adding(days: -100)
        old.validFrom = old.start
        XCTAssertNil(PlanDraft.pastChange(store, adopting: old), "erster Plan: nichts zu ändern")
        store.update { $0.adopt(old) }
        var new = old
        new.model = .twoTwoThree
        new.start = today
        new.validFrom = today
        XCTAssertNil(PlanDraft.pastChange(store, adopting: new), "ab heute bleibt die Vergangenheit")
        new.start = today.adding(days: -20)
        new.validFrom = new.start
        let expected = (1...20).filter { old.baseCaretaker(on: today.adding(days: -$0)) != new.baseCaretaker(on: today.adding(days: -$0)) }.count
        XCTAssertGreaterThan(expected, 0)
        XCTAssertEqual(PlanDraft.pastChange(store, adopting: new), expected)
    }

    // MARK: N4 Notizen

    private func report(handoverNotes: Bool, swapNotes: Bool) -> String {
        var data = AppData()
        data.otherParentName = "Jana"
        data.plan = weekly
        data.handoverNotes = [HandoverNote(day: CivilDay(2027, 3, 8), outcome: .late, minutesLate: 45, text: "GEHEIM-A"),
                              HandoverNote(day: CivilDay(2027, 3, 10), outcome: .late, minutesLate: 45, text: "GEHEIM-B")]
        data.swaps = [SwapRequest(day: CivilDay(2027, 3, 3), newCaretaker: .other, note: "GEHEIM-C", response: .accepted)]
        let report = CareReport(range: .month(2027, 3), sections: Set(CareReport.Section.allCases), data: data,
                                calculator: PlanCalculator(plan: weekly, swaps: data.swaps), names: ParentNames(me: "Alex", other: "Jana"),
                                created: Date(timeIntervalSince1970: 0), includesHandoverNotes: handoverNotes, includesSwapNotes: swapNotes)
        return report.lines().map(\.text).joined(separator: "\n")
    }

    func testNotesOnlyLeaveWhenChosen() {
        let plain = report(handoverNotes: false, swapNotes: false)
        XCTAssertFalse(plain.contains("GEHEIM"), plain)
        XCTAssertFalse(plain.contains("45"), "auch die Verspätung ist eine Notiz")
        let handovers = report(handoverNotes: true, swapNotes: false)
        XCTAssertTrue(handovers.contains("GEHEIM-A") && handovers.contains("GEHEIM-B"))
        XCTAssertFalse(handovers.contains("GEHEIM-C"))
        let swaps = report(handoverNotes: false, swapNotes: true)
        XCTAssertTrue(swaps.contains("GEHEIM-C"))
        XCTAssertFalse(swaps.contains("GEHEIM-A"))
    }

    /// Die Kalenderdatei nennt nur Übergaben: Zeit, Namen und den Ort des Plans, der an dem Tag gilt.
    func testCalendarFileUsesThePlaceOfTheDay() {
        var old = weekly
        old.handoverPlace = "Kita"
        var new = weekly
        new.start = CivilDay(2027, 3, 15)
        new.validFrom = new.start
        new.handoverPlace = "Bahnhof"
        let calculator = PlanCalculator(plan: new, past: [PastPlan(plan: old, until: new.start)])
        let text = CalendarExport.ics(changeovers: calculator.changeovers(in: .month(2027, 3)), names: ParentNames(me: "Alex", other: "Jana"),
                                      place: new.handoverPlace, placeOn: { calculator.plan(on: $0).handoverPlace })
        let places = text.components(separatedBy: "\r\n").filter { $0.hasPrefix("LOCATION:") }
        XCTAssertEqual(places, ["LOCATION:Kita", "LOCATION:Bahnhof", "LOCATION:Bahnhof", "LOCATION:Bahnhof"])
        XCTAssertFalse(text.contains("DESCRIPTION"))
    }

    // MARK: K7 Bericht

    func testReportSaysThatTheBalanceCoversThePeriod() {
        var data = AppData()
        data.expenses = [Expense(title: "Jacke", amountCents: 1000, day: monday, category: .clothing),
                         Expense(title: "Kurs", amountCents: 9000, day: CivilDay(2027, 2, 1), category: .activities)]
        everyLanguage { code in
            let report = CareReport(range: .month(2027, 3), sections: [.expenses], data: data, calculator: nil,
                                    names: ParentNames(me: "Alex", other: "Jana"))
            let texts = report.lines().map(\.text)
            XCTAssertTrue(texts.contains(T("report.balance.scope")), code)
            XCTAssertNotEqual(T("report.balance.scope"), "report.balance.scope", code)
        }
    }

    // MARK: K6 und K9 Hinweise

    func testHintsAreClearInEveryLanguage() {
        let file = ["de": "Sicherungsdatei", "en": "backup file", "fr": "fichier de sauvegarde", "es": "archivo de copia", "it": "file di backup",
                    "pt": "cópia em ficheiro", "nl": "back-upbestand", "pl": "pliku kopii"]
        everyLanguage { code in
            let protection = T("me.protection.footer")
            XCTAssertTrue(protection.contains(file[code] ?? "?"), "\(code): \(protection)")
            XCTAssertTrue(protection.contains("iCloud"), code)
            for key in ["ics.update.note", "swap.nights.none", "plan.split.fromtoday", "wizard.past.none", "report.notes.hint"] {
                XCTAssertNotEqual(T(key), key, code)
            }
            for count in [1, 3, 7] {
                XCTAssertTrue(TN("wizard.past.nights", count).contains("\(count)"), code)
                XCTAssertTrue(TN("swap.nights", count).contains("\(count)"), code)
            }
        }
    }

    // MARK: K8 Mehrere Tage

    @MainActor
    func testEventCoversAllItsDays() {
        let source = DocumentAnalysis.Event(title: "Schulfrei bis 5.2.", date: "2027-02-01", startTime: "", endTime: "", allDay: true,
                                            kind: "day_off", bring: [], cost: 0, currency: "", quote: "", uncertain: false, uncertainReason: "")
        let draft = EventDraft(source, today: monday)
        XCTAssertEqual(draft.event.range, DayRange(CivilDay(2027, 2, 1), CivilDay(2027, 2, 5)))
        var deadline = source
        deadline.kind = "deadline"
        XCTAssertEqual(EventDraft(deadline, today: monday).event.range.count, 1, "eine Frist ist ein Tag")

        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = DataStore(folder: folder, holidayFile: nil)
        var running = FamilyEvent(title: "Klassenfahrt", day: store.today.adding(days: -2))
        running.endDay = store.today.adding(days: 2)
        store.update { $0.events = [draft.event, running] }
        for day in draft.event.range.days { XCTAssertEqual(store.events(on: day).map(\.title), ["Schulfrei bis 5.2."], day.iso) }
        XCTAssertTrue(store.events(on: CivilDay(2027, 2, 6)).isEmpty)
        XCTAssertTrue(store.upcomingEvents.contains { $0.title == "Klassenfahrt" }, "läuft noch")
        XCTAssertEqual(store.events(on: store.today).last?.title, "Klassenfahrt")
    }

    // MARK: K10 Store-Texte

    func testStoreTextsMatchTheApp() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("STORE.md")
        let text = try String(contentsOf: url, encoding: .utf8)
        for old in ["Zeitband", "schedule strip", "bande de garde", "franja de turnos", "striscia dei turni", "faixa de turnos", "wisselbalk",
                    "asek zmian", "Wochenende, Nestmodell", "weekend, nesting"] {
            XCTAssertFalse(text.contains(old), old)
        }
        let limits = ["Name": 30, "Untertitel": 30, "Werbetext": 170, "Beschreibung": 4000, "Stichwörter": 100]
        var checked = 0
        for part in text.components(separatedBy: "\n### ").dropFirst() {
            let title = part.prefix { $0 != "\n" && $0 != " " }
            guard let limit = limits[String(title)] else { continue }
            let blocks = part.components(separatedBy: "```")
            guard blocks.count > 1 else { continue }
            let body = blocks[1].dropFirst("text\n".count).trimmingCharacters(in: .whitespacesAndNewlines)
            XCTAssertLessThanOrEqual(body.count, limit, "\(title): \(body.prefix(40))")
            checked += 1
        }
        XCTAssertEqual(checked, limits.count * 8)
    }
}
