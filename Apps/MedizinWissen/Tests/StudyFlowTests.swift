import XCTest
import SwiftData
@testable import MedizinWissen

/// Termine über Mitternacht, Zeitzonen und Prüfungstag; Prüfung abgeben; Löschen; Angefangenes nach einem Neustart; ohne Adresse der Auswertung.
final class StudyFlowTests: XCTestCase {
    private var container: ModelContainer?
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory())
    private var defaults = UserDefaults.standard
    private let suite = "StudyFlowTests"

    override func setUpWithError() throws {
        container = try ModelContainer(for: Deck.self, StudyCard.self, Review.self, ExamRecord.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: folder)
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    private func calendar(_ zone: String = "Europe/Vienna") -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: zone)!
        return c
    }

    private func day(_ s: String, _ zone: String = "Europe/Vienna") -> Date {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = calendar(zone)
        f.timeZone = calendar(zone).timeZone
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f.date(from: s)!
    }

    private func question(_ right: Int = 0) -> StudyCard {
        let card = StudyCard(front: "Frage?", back: "Begründung")
        card.options = ["A", "B", "C", "D", "E"]
        card.wrongExplanations = ["", "", "", "", ""]
        card.correctIndex = right
        card.due = .distantPast
        return card
    }

    // MARK: Termine

    /// Um 23:59 gewusst: um 0:01 nicht wieder da, sondern mit dem neuen Lerntag um 4 Uhr.
    func testMidnightDoesNotBringTheCardBack() {
        let vienna = calendar()
        let card = StudyCard(front: "F", back: "A")
        Repetition.apply(.sure, to: card, now: day("2026-12-14 23:59"), calendar: vienna)
        XCTAssertEqual(card.due, day("2026-12-15 00:00"))
        XCTAssertFalse(card.isDue(day("2026-12-15 00:01"), calendar: vienna))
        XCTAssertFalse(card.isDue(day("2026-12-15 03:59"), calendar: vienna))
        XCTAssertTrue(card.isDue(day("2026-12-15 04:00"), calendar: vienna))
        // Wer um 1 Uhr lernt, ist noch im alten Lerntag.
        let night = StudyCard(front: "F", back: "A")
        Repetition.apply(.sure, to: night, now: day("2026-12-15 01:00"), calendar: vienna)
        XCTAssertFalse(night.isDue(day("2026-12-15 01:01"), calendar: vienna))
        XCTAssertTrue(night.isDue(day("2026-12-15 08:00"), calendar: vienna))
    }

    /// „In zehn Minuten nochmal“ bleibt genau, auch über Mitternacht.
    func testTenMinutesStayExact() {
        let card = StudyCard(front: "F", back: "A")
        Repetition.apply(.again, to: card, now: day("2026-12-14 23:55"), calendar: calendar())
        XCTAssertFalse(card.isDue(day("2026-12-15 00:04"), calendar: calendar()))
        XCTAssertTrue(card.isDue(day("2026-12-15 00:05"), calendar: calendar()))
    }

    /// In Wien gelernt, nach New York oder Tokio gereist: Der Kalendertag des Termins bleibt.
    func testTravelKeepsTheCalendarDay() {
        for zone in ["America/New_York", "Asia/Tokyo"] {
            let there = calendar(zone)
            let card = StudyCard(front: "F", back: "A")
            card.box = 1
            card.due = day("2026-12-14 00:00")
            Repetition.apply(.sure, to: card, now: day("2026-12-14 20:00"), calendar: calendar())
            XCTAssertEqual(card.due, day("2026-12-17 00:00"))
            XCTAssertEqual(card.dueDay(there), day("2026-12-17 00:00", zone), zone)
            XCTAssertFalse(card.isDue(day("2026-12-16 23:00", zone), calendar: there), zone)
            XCTAssertTrue(card.isDue(day("2026-12-17 04:00", zone), calendar: there), zone)
            // Neu planen auf Reisen ändert nichts.
            Repetition.replan([card], exam: nil, calendar: there)
            XCTAssertEqual(card.due, day("2026-12-17 00:00"), zone)
        }
    }

    /// Zeitumstellung am 28.3.2027 (kurzer Tag) und 25.10.2026 (langer Tag).
    func testClockChange() {
        let vienna = calendar()
        for (learned, due, open) in [("2027-03-27 20:00", "2027-03-28 00:00", "2027-03-28 04:00"), ("2026-10-24 20:00", "2026-10-25 00:00", "2026-10-25 04:00")] {
            let card = StudyCard(front: "F", back: "A")
            Repetition.apply(.sure, to: card, now: day(learned), calendar: vienna)
            XCTAssertEqual(card.due, day(due))
            XCTAssertEqual(card.dueStart(vienna), day(open))
        }
        XCTAssertEqual(Repetition.nextDue(box: 3, now: day("2027-03-25 18:00"), calendar: vienna), day("2027-04-01 00:00"))
    }

    /// Tage ausgelassen: Alles Liegengebliebene ist heute dran, nichts geht verloren.
    func testMissedDaysAreDueToday() {
        let cards = ["2026-12-01 00:00", "2026-12-05 00:00", "2026-12-14 00:00", "2026-12-16 00:00"].map { due -> StudyCard in
            let card = StudyCard(front: due, back: "A")
            card.due = day(due)
            return card
        }
        let now = day("2026-12-14 09:00")
        XCTAssertEqual(Repetition.forecast(cards, now: now, calendar: calendar()), [3, 0, 1, 0, 0, 0, 0])
        XCTAssertEqual(cards.filter { $0.isDue(now, calendar: calendar()) }.count, 3)
        Repetition.apply(.sure, to: cards[0], now: now, calendar: calendar())
        XCTAssertEqual(cards[0].due, day("2026-12-15 00:00"))
    }

    /// Nachts um 1 Uhr gehört noch zum Lerntag davor: Die Karte vom Dienstag steht im Profil unter Dienstag, nicht unter Mittwoch.
    func testForecastDayMatchesItsCountAfterMidnight() throws {
        let card = StudyCard(front: "F", back: "A")
        card.due = day("2026-12-15 00:00")
        for (now, first) in [("2026-12-14 09:00", "2026-12-14 00:00"), ("2026-12-15 01:00", "2026-12-14 00:00"), ("2026-12-15 05:00", "2026-12-15 00:00")] {
            let counts = Repetition.forecast([card], now: day(now), calendar: calendar())
            let index = try XCTUnwrap(counts.firstIndex(of: 1))
            XCTAssertEqual(Repetition.forecastDay(index, now: day(now), calendar: calendar()), day("2026-12-15 00:00"), now)
            XCTAssertEqual(Repetition.forecastDay(0, now: day(now), calendar: calendar()), day(first), now)
        }
    }

    /// Prüfung heute oder vorbei: normale Abstände, kein Lernplan.
    func testExamTodayOrPast() {
        let now = day("2026-12-14 09:00")
        for exam in ["2026-12-14 14:00", "2026-12-10 09:00"] {
            XCTAssertEqual(Repetition.nextDue(box: 3, now: now, exam: day(exam), calendar: calendar()), day("2026-12-21 00:00"), exam)
            XCTAssertTrue(PlanPhase.phases(until: day(exam), start: day("2026-12-01 09:00"), now: now, calendar: calendar()).isEmpty, exam)
        }
    }

    /// Titel und Zahl unter den Seiten zählen beide Fragen: Zwei Fragen unter einem Streifen sind zwei.
    func testTileCountsQuestions() throws {
        let deck = try XCTUnwrap(SampleDeck.analysis(language: "de")).makeDeck(photos: [Data([1])], now: .distantPast)
        let due = Repetition.dueCards(deck.cards)
        XCTAssertEqual(due.count, 8)
        XCTAssertEqual(DeckStatus.text(deck, due: due), TN("decks.due", 8))
    }

    // MARK: Lernplan

    /// „Stoff sammeln“ endet an einem festen Tag und wandert nicht jeden Tag mit.
    func testPlanKeepsItsStart() {
        let exam = day("2027-01-23 09:00")
        let start = day("2026-12-14 19:00")
        func phases(_ now: String) -> [PlanPhase] { PlanPhase.phases(until: exam, start: start, now: day(now), calendar: calendar()) }
        let first = phases("2026-12-14 19:00")
        let later = phases("2026-12-24 10:00")
        XCTAssertEqual(first.map(\.kind), [.collect, .repeating, .final])
        XCTAssertEqual(later.map(\.end), first.map(\.end))
        XCTAssertEqual(later.first?.start, day("2026-12-24 00:00"))
        XCTAssertEqual(phases("2027-01-10 10:00").map(\.kind), [.repeating, .final])
        XCTAssertEqual(phases("2027-01-20 10:00").map(\.kind), [.final])
    }

    func testPlanStartIsStoredOnce() {
        let first = day("2026-12-14 09:00")
        StudyPlan.setExam(day("2027-01-23 09:00"), defaults: defaults, now: first)
        XCTAssertEqual(StudyPlan.start(defaults), first)
        StudyPlan.setExam(day("2027-02-01 09:00"), defaults: defaults, now: day("2026-12-20 09:00"))
        XCTAssertEqual(StudyPlan.start(defaults), first)
        // Neue Prüfung nach einer vergangenen: neuer Plan.
        StudyPlan.setExam(day("2027-06-01 09:00"), defaults: defaults, now: day("2027-02-10 09:00"))
        XCTAssertEqual(StudyPlan.start(defaults), day("2027-02-10 09:00"))
        StudyPlan.setExam(nil, defaults: defaults)
        XCTAssertNil(StudyPlan.exam(defaults))
        XCTAssertNil(StudyPlan.start(defaults))
        // Prüfungstag aus einer älteren Fassung.
        defaults.set(day("2027-01-23 09:00").timeIntervalSince1970, forKey: StudyPlan.examKey)
        StudyPlan.keepStart(defaults, now: first)
        StudyPlan.keepStart(defaults, now: day("2026-12-30 09:00"))
        XCTAssertEqual(StudyPlan.start(defaults), first)
    }

    // MARK: Prüfung

    @MainActor
    func testSubmitExam() throws {
        let context = try XCTUnwrap(container).mainContext
        let cards = (0..<5).map { _ in question(1) }
        for card in cards { context.insert(card) }
        XCTAssertFalse(defaults.bool(forKey: ExamMode.freeUsedKey))
        let start = day("2026-12-14 09:00")
        // Zwei richtig, eine falsch, zwei offen; die Zeit ist längst um.
        let used = ExamMode.submit(cards, answers: [0: 1, 1: 1, 2: 3], subject: "", startedAt: start, now: day("2026-12-14 12:00"), in: context, defaults: defaults)
        XCTAssertEqual(used, ExamMode.seconds(for: 5))
        XCTAssertEqual(ExamMode.endsAt(start, count: 5).timeIntervalSince(start), 450)
        XCTAssertEqual(cards.map(\.lastAnswer), [2, 2, 0, -1, -1])
        XCTAssertEqual(cards.map(\.box), [1, 1, 0, 0, 0])
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Review>()), 3)
        let record = try XCTUnwrap(context.fetch(FetchDescriptor<ExamRecord>()).first)
        XCTAssertEqual([record.correct, record.total, record.seconds], [2, 5, 450])
        XCTAssertTrue(defaults.bool(forKey: ExamMode.freeUsedKey))
        XCTAssertEqual(ExamMode.submit(cards, answers: [:], subject: "", startedAt: start, now: day("2026-12-14 09:01"), in: context, defaults: defaults), 60)
    }

    /// „Alle Daten löschen“ schenkt keine zweite Gratis-Prüfung, entfernt aber den Lernplan.
    @MainActor
    func testDeletingKeepsTheFreeExamCounter() {
        XCTAssertFalse(ProfileScreen.ownKeys.contains(ExamMode.freeUsedKey))
        XCTAssertTrue(ProfileScreen.ownKeys.contains(StudyPlan.examKey) && ProfileScreen.ownKeys.contains(StudyPlan.startKey))
    }

    // MARK: Nach einem Neustart

    func testRunningExamSurvivesARestart() throws {
        let cards = (0..<5).map { _ in question() }
        let exam = RunningExam(cards: cards.map(\.id), subject: "internal", startedAt: day("2026-12-14 09:00"), index: 3, answers: [0: 1, 3: 4], struck: [2: [0, 1]])
        XCTAssertNil(RunningExam.load(in: folder))
        exam.save(in: folder)
        let loaded = try XCTUnwrap(RunningExam.load(in: folder))
        XCTAssertEqual(loaded, exam)
        XCTAssertEqual(loaded.resolve(cards.reversed())?.map(\.id), cards.map(\.id))
        XCTAssertNil(loaded.resolve(Array(cards.dropLast())))
        RunningExam.remove(in: folder)
        XCTAssertNil(RunningExam.load(in: folder))
        // Abgebrochen oder abgegeben: Kein Stand kommt zurück.
        exam.keep(isFinished: false, isDiscarded: true, in: folder)
        exam.keep(isFinished: true, isDiscarded: false, in: folder)
        XCTAssertNil(RunningExam.load(in: folder))
        exam.keep(isFinished: false, isDiscarded: false, in: folder)
        XCTAssertEqual(RunningExam.load(in: folder), exam)
    }

    func testUnsavedResultSurvivesARestart() throws {
        let analysis = try XCTUnwrap(SampleDeck.data(language: "de").flatMap { try? JSONDecoder().decode(StudyAnalysis.self, from: $0) })
        let pending = PendingResult(analysis: analysis, dropped: ["c1", "q0"])
        PendingResult.savePhotos([Data([1]), Data([2])], in: folder)
        pending.save(in: folder)
        let loaded = try XCTUnwrap(PendingResult.load(in: folder))
        XCTAssertEqual(loaded.result, pending)
        XCTAssertEqual(loaded.photos, [Data([1]), Data([2])])
        let fresh = URL(fileURLWithPath: folder.path, isDirectory: true)
        XCTAssertEqual(try fresh.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
        // Ein neues Ergebnis mit weniger Fotos behält kein altes.
        PendingResult.savePhotos([Data([3])], in: folder)
        XCTAssertEqual(PendingResult.load(in: folder)?.photos, [Data([3])])
        PendingResult.remove(in: folder)
        XCTAssertNil(PendingResult.load(in: folder))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: folder.path), [])
    }

    // MARK: Löschen

    @MainActor
    func testDeletingOneScriptKeepsTheOthers() throws {
        let context = try XCTUnwrap(container).mainContext
        let decks = ["Eins", "Zwei"].map { title -> Deck in
            let deck = Deck(title: title, subject: "internal", photos: [Data(title.utf8)])
            context.insert(deck)
            for i in 0..<3 { deck.add(StudyCard(front: "\(title) \(i)", back: "A")) }
            return deck
        }
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<StudyCard>()), 6)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("Text aus dem Skript".utf8).write(to: folder.appendingPathComponent("a.json"))
        StudyStore.delete(decks[0], in: context, cache: folder)
        let left = try context.fetch(FetchDescriptor<Deck>())
        XCTAssertEqual(left.map(\.title), ["Zwei"])
        XCTAssertEqual(left.first?.photos, [Data("Zwei".utf8)])
        XCTAssertEqual(try context.fetch(FetchDescriptor<StudyCard>()).map(\.front).sorted(), ["Zwei 0", "Zwei 1", "Zwei 2"])
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path))
    }

    // MARK: Ohne Adresse der Auswertung, Datenblatt

    /// Zum eigenen Foto erscheinen nie Beispielkarten.
    func testNoSampleCardsForOwnPhotos() {
        XCTAssertNil(AppRecipe.demoResult(defaults))
        defaults.set(true, forKey: "shotScan")
        XCTAssertNotNil(AppRecipe.demoResult(defaults))
        XCTAssertNotEqual(T("scan.unavailable"), "scan.unavailable")
    }

    func testPrivacyManifestNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        var reasons: [String: [String]] = [:]
        for type in types { reasons[type["NSPrivacyAccessedAPIType"] as? String ?? ""] = type["NSPrivacyAccessedAPITypeReasons"] as? [String] }
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryUserDefaults"], ["CA92.1", "1C8F.1"])
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryFileTimestamp"], ["C617.1"])
    }
}

/// „Zuletzt sicher gewusst“ je Fach: Zahlen wie die Antworten, das schwächste Fach zuerst.
final class SubjectStandingTests: XCTestCase {
    @MainActor
    func testCountsFollowTheAnswersAndWeakestComesFirst() throws {
        let container = try ModelContainer(for: Deck.self, StudyCard.self, Review.self, ExamRecord.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        var cards: [StudyCard] = []
        func deck(_ subject: String, answers: [Int]) {
            let deck = Deck(title: subject, subject: subject)
            context.insert(deck)
            for answer in answers {
                let card = StudyCard(front: "F", back: "A")
                card.lastAnswer = answer
                deck.add(card)
                cards.append(card)
            }
        }
        deck("anatomy", answers: [2, 2, 0])
        deck("pharmacology", answers: [0, 0, 1, 2])
        deck("surgery", answers: [-1])

        let rows = Repetition.subjectStanding(cards)
        XCTAssertEqual(rows.map(\.subject), ["pharmacology", "anatomy"])
        XCTAssertEqual(rows.map(\.sure), [1, 2])
        XCTAssertEqual(rows.map(\.total), [4, 3])
        XCTAssertEqual(Repetition.focusSubject(cards)?.subject, "pharmacology")
    }
}

/// Vorschläge ohne Stelle werden abgewählt, und aus einem PDF bleibt die Seitennummer an der Karte.
final class SourcePageTests: XCTestCase {
    private func card(place: Place?, photo: Int = 1) -> StudyAnalysis.CardDraft {
        var card = StudyAnalysis.CardDraft(front: "F", back: "A", sourcePhoto: photo, sourceHint: "", sourceQuote: "",
                                           fromMaterial: true, certainty: "sure")
        card.place = place
        return card
    }

    private func analysis(_ cards: [StudyAnalysis.CardDraft]) -> StudyAnalysis {
        StudyAnalysis(isStudyMaterial: true, refusal: "none", subject: "other", topic: "T", sourceTitle: "", cards: cards,
                      questions: [], keyTerms: [], note: "")
    }

    func testOnlyEntriesWithoutPlaceAreLeftOut() {
        let box = CGRect(x: 0, y: 0, width: 1, height: 0.1)
        let found = Place(line: box, answer: [box])
        XCTAssertEqual(analysis([card(place: found), card(place: nil), card(place: nil)]).idsWithoutPlace(), ["c1", "c2"])
        XCTAssertEqual(analysis([card(place: found)]).idsWithoutPlace(), [])
        // Nichts gefunden: Es bleibt alles gewählt.
        XCTAssertEqual(analysis([card(place: nil), card(place: nil)]).idsWithoutPlace(), [])
        XCTAssertEqual(analysis([]).idsWithoutPlace(), [])
    }

    @MainActor
    func testPdfPageNumberStaysWithTheCard() throws {
        let container = try ModelContainer(for: Deck.self, StudyCard.self, Review.self, ExamRecord.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let deck = analysis([card(place: nil, photo: 2), card(place: nil, photo: 9)]).makeDeck(photos: [Data([1]), Data([2])], pdfPages: [7, 12])
        container.mainContext.insert(deck)
        XCTAssertEqual(deck.cards.map(\.pdfPage).sorted(), [0, 12])
        analysis([card(place: nil)]).append(to: deck, photos: [Data([3])])
        XCTAssertEqual(deck.cards.map(\.pdfPage).sorted(), [0, 0, 12])
    }

    func testPageNumbersOnlyForThePdfImages() {
        let page = CGSize(width: 1448, height: 2048), photo = CGSize(width: 3024, height: 4032)
        XCTAssertEqual(ScriptScanView.pageNumbers([3, 4], presets: [page, page], shown: [page, page]), [3, 4])
        XCTAssertEqual(ScriptScanView.pageNumbers([3], presets: [page], shown: [photo]), [])
        XCTAssertEqual(ScriptScanView.pageNumbers([3], presets: [page], shown: [page, photo]), [])
        XCTAssertEqual(ScriptScanView.pageNumbers([], presets: [], shown: [photo]), [])
    }

    func testOlderPendingResultWithoutPagesStillLoads() throws {
        let old = try JSONEncoder().encode(PendingResult(analysis: analysis([]), dropped: ["c0"]))
        let loaded = try JSONDecoder().decode(PendingResult.self, from: old)
        XCTAssertEqual(loaded.dropped, ["c0"])
        XCTAssertNil(loaded.pdfPages)
    }
}
