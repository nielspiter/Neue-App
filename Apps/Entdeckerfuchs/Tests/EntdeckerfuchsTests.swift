import XCTest
import UIKit
import CoreImage
import SwiftData
import PhotoCore
@testable import Entdeckerfuchs

final class EntdeckerfuchsTests: XCTestCase {
    /// SwiftData-Modelle brauchen einen geladenen Speicher (nur im Arbeitsspeicher).
    private var container: ModelContainer?

    override func setUpWithError() throws {
        container = try ModelContainer(for: Find.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func demo() throws -> FindAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(FindAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodesAndCleans() throws {
        let analysis = try demo().cleaned
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.kind, .animals)
        XCTAssertEqual(analysis.quiz.count, 3)
        XCTAssertFalse(analysis.traits.contains("unbekannt"), "Unbekannte Merkmale werden entfernt")
        XCTAssertTrue(analysis.traits.contains("red"))
    }

    func testPeopleAreRefusedAndEmptied() throws {
        var analysis = try demo()
        analysis.subjectKind = "person"
        let cleaned = analysis.cleaned
        XCTAssertFalse(cleaned.isUsable)
        XCTAssertTrue(cleaned.explanation.isEmpty)
        XCTAssertTrue(cleaned.quiz.isEmpty)
        analysis.subjectKind = "unsuitable"
        XCTAssertFalse(analysis.cleaned.isUsable)
    }

    func testNatureIsNeverSafeToTouchOrEat() {
        XCTAssertEqual(SafetyRules.effective(kind: "fungus", category: .plants, proposed: .none), .dontTouch)
        XCTAssertEqual(SafetyRules.effective(kind: "plant", category: .plants, proposed: .none), .dontEat)
        XCTAssertEqual(SafetyRules.effective(kind: "animal", category: .animals, proposed: .none), .dontTouch)
        XCTAssertEqual(SafetyRules.effective(kind: "thing", category: .home, proposed: .keepAway), .keepAway)
        XCTAssertEqual(SafetyRules.effective(kind: "thing", category: .vehicles, proposed: .none), .none)
        // Die KI kann nur verschärfen, nie lockern.
        XCTAssertEqual(SafetyRules.effective(kind: "plant", category: .plants, proposed: .keepAway), .keepAway)
        XCTAssertNotNil(SafetyRules.note(for: .dontEat, aiNote: ""))
        XCTAssertNil(SafetyRules.note(for: .none, aiNote: "egal"))
    }

    func testMushroomNeverSure() throws {
        var analysis = try demo()
        analysis.subjectKind = "fungus"
        analysis.confidence = "sure"
        XCTAssertEqual(analysis.cleaned.certainty, .fairlySure)
    }

    func testInvalidQuizQuestionsDropped() throws {
        var analysis = try demo()
        analysis.quiz.append(QuizQuestion(question: "Kaputt", options: ["a"], correct: 3))
        analysis.quiz.append(QuizQuestion(question: "", options: ["a", "b"], correct: 0))
        XCTAssertEqual(analysis.cleaned.quiz.count, 3)
    }

    @MainActor
    func testMissionMatchesTraitsOrCategory() throws {
        let find = Find(analysis: try demo().cleaned, photo: nil)
        container?.mainContext.insert(find)
        let red = try XCTUnwrap(Mission.all.first { $0.id == "red" })
        let wheels = try XCTUnwrap(Mission.all.first { $0.id == "wheels" })
        let alive = try XCTUnwrap(Mission.all.first { $0.id == "alive" })
        XCTAssertTrue(red.isMet(by: find))
        XCTAssertFalse(wheels.isMet(by: find))
        XCTAssertTrue(alive.isMet(by: find))
        XCTAssertTrue(Mission.isDone(red, finds: [find]))
    }

    func testMissionOfTheDayRotates() {
        let cal = Calendar(identifier: .gregorian)
        let day1 = Date(timeIntervalSince1970: 1_800_000_000)
        let day2 = cal.date(byAdding: .day, value: 1, to: day1)!
        XCTAssertNotEqual(Mission.ofTheDay(day1, calendar: cal), Mission.ofTheDay(day2, calendar: cal))
        XCTAssertEqual(Mission.ofTheDay(day1, calendar: cal), Mission.ofTheDay(day1.addingTimeInterval(60), calendar: cal))
    }

    func testAlbumQuizIsValidAndStable() {
        let quiz = [QuizQuestion(question: "Farbe?", options: ["Rot", "Blau", "Grün"], correct: 0)]
        let finds: [(name: String, quiz: [QuizQuestion])] = [("Bagger", quiz), ("Pusteblume", []), ("Schnecke", []), ("Wolke", [])]
        let a = AlbumQuiz.build(from: finds, count: 5, seed: 42)
        let b = AlbumQuiz.build(from: finds, count: 5, seed: 42)
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.count, 5)
        for item in a {
            XCTAssertTrue(item.options.indices.contains(item.correct))
            if item.id.hasPrefix("p") { XCTAssertEqual(item.options[item.correct], item.findName) }
        }
    }

    func testDailyAllowance() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kids-test"))
        defaults.removePersistentDomain(forName: "kids-test")
        let today = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(DailyAllowance.left(now: today, defaults: defaults), AppRecipe.freePerDay)
        DailyAllowance.record(now: today, defaults: defaults)
        DailyAllowance.record(now: today, defaults: defaults)
        XCTAssertEqual(DailyAllowance.left(now: today, defaults: defaults), AppRecipe.freePerDay - 2)
        let tomorrow = today.addingTimeInterval(86_400)
        XCTAssertEqual(DailyAllowance.left(now: tomorrow, defaults: defaults), AppRecipe.freePerDay)
    }

    func testParentGateTask() {
        let task = ParentGateTask(a: 7, b: 8)
        XCTAssertTrue(task.isCorrect("56"))
        XCTAssertTrue(task.isCorrect(" 56 "))
        for _ in 0..<20 {
            let r = ParentGateTask.random()
            XCTAssertGreaterThanOrEqual(r.answer, 36)
            XCTAssertFalse(r.prompt.contains("num."), "Zahlwort fehlt")
        }
        XCTAssertFalse(task.isCorrect("15"))
        XCTAssertFalse(task.prompt.contains("7"), "Zahlen stehen als Wort da, nicht als Ziffer")
    }

    func testProfileContextHasNoPersonalData() {
        let profile = FamilyProfile(answers: OnboardingAnswers(values: ["age": "3-5", "interests": "animals,sky", "read": "button"]))
        XCTAssertEqual(profile.ageBand, .small)
        XCTAssertFalse(profile.autoRead)
        XCTAssertEqual(Set(profile.context.keys), ["age_band", "interests"])
        XCTAssertEqual(profile.context["interests"], "animals, sky and weather")
    }

    func testStripArticle() {
        XCTAssertEqual(FindResultView.stripArticle("ein Kartoffelkäfer"), "Kartoffelkäfer")
        XCTAssertEqual(FindResultView.stripArticle("a beetle"), "beetle")
        XCTAssertEqual(FindResultView.stripArticle("Bagger"), "Bagger")
    }

    @MainActor
    func testWeekReport() throws {
        let now = Date().addingTimeInterval(60)
        let a = Find(analysis: try demo().cleaned, photo: nil)
        a.quizAsked = 4
        a.quizCorrect = 3
        let old = Find(analysis: try demo().cleaned, photo: nil)
        old.date = now.addingTimeInterval(-20 * 86_400)
        container?.mainContext.insert(a)
        container?.mainContext.insert(old)
        let report = WeekReport.make(finds: [a, old], now: now)
        XCTAssertEqual(report.finds, 1)
        XCTAssertEqual(report.categories, [.animals])
        XCTAssertEqual(report.quizRate ?? 0, 0.75, accuracy: 0.001)
    }

    func testContentGuardRefusesAdultTopics() throws {
        var analysis = try demo()
        analysis.funFact = "Manche Leute trinken dazu Bier."
        let cleaned = analysis.cleaned
        XCTAssertFalse(cleaned.isUsable)
        XCTAssertEqual(cleaned.subjectKind, "unsuitable")
        XCTAssertTrue(cleaned.explanation.isEmpty)
    }

    func testContentGuardRemovesFalseSafety() throws {
        var analysis = try demo()
        analysis.explanation.append("Diese Beere ist essbar.")
        analysis.quiz[0].options[1] = "Sie ist ungiftig"
        let cleaned = analysis.cleaned
        XCTAssertTrue(cleaned.isUsable)
        XCTAssertFalse(cleaned.explanation.contains { $0.contains("essbar") })
        XCTAssertEqual(cleaned.quiz.count, 2)
        // Harmlose Tier-Wörter bleiben erlaubt.
        XCTAssertFalse(ContentGuard.contains("Die Mücke trinkt Blut.", any: ContentGuard.blocked))
    }

    @MainActor
    func testMonthChallengeCountsOnlyThisMonth() throws {
        let cal = Calendar(identifier: .gregorian)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let a = Find(analysis: try demo().cleaned, photo: nil)
        a.date = now
        let b = Find(analysis: try demo().cleaned, photo: nil)
        b.date = now.addingTimeInterval(-40 * 86_400)
        container?.mainContext.insert(a)
        container?.mainContext.insert(b)
        let animals = MonthChallenge(id: "animals", category: .animals, target: 5)
        XCTAssertEqual(animals.progress(finds: [a, b], now: now, calendar: cal), 1)
        let pages = MonthChallenge(id: "pages", category: nil, target: 4)
        XCTAssertEqual(pages.progress(finds: [a, b], now: now, calendar: cal), 1)
        XCTAssertNotEqual(MonthChallenge.ofTheMonth(now, calendar: cal), MonthChallenge.ofTheMonth(now.addingTimeInterval(32 * 86_400), calendar: cal))
    }

    // MARK: Menschen-Sperre (vor dem Senden, auf dem iPhone)

    func testPersonRulesBlockFacesBodiesAndBigHands() {
        typealias F = PersonCheck.Findings
        XCTAssertEqual(PersonCheck.decide(F()), .clear)
        XCTAssertEqual(PersonCheck.decide(F(faceConfidences: [0.9])), .person, "Gesicht")
        XCTAssertEqual(PersonCheck.decide(F(faceConfidences: [0.2])), .clear, "sehr unsicheres Gesicht zählt nicht")
        XCTAssertEqual(PersonCheck.decide(F(humans: [(confidence: 0.8, area: 0.3)])), .person, "Kind von hinten")
        XCTAssertEqual(PersonCheck.decide(F(humans: [(confidence: 0.8, area: 0.01)])), .clear, "winzige Figur weit hinten")
        XCTAssertEqual(PersonCheck.decide(F(bodyConfidences: [0.6])), .person, "Körperhaltung ohne Gesicht")
        XCTAssertEqual(PersonCheck.decide(F(handAreas: [0.4])), .person, "Hand als Hauptmotiv")
        XCTAssertEqual(PersonCheck.decide(F(handAreas: [0.1])), .clear, "Hand hält nur den Fund")
    }

    private func drawn(_ size: CGSize = CGSize(width: 640, height: 480), _ paint: (CGContext) -> Void) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { ctx in paint(ctx.cgContext) }
    }

    /// Bilder ohne Menschen müssen durchgehen (sonst wäre die App unbenutzbar). Wenn Vision im Simulator
    /// nicht rechnen kann, muss das Ergebnis "unbekannt" sein, also nicht senden.
    func testPersonCheckLetsPlainPicturesThrough() async {
        let leaf = drawn { c in
            c.setFillColor(UIColor(red: 0.85, green: 0.92, blue: 0.8, alpha: 1).cgColor)
            c.fill(CGRect(x: 0, y: 0, width: 640, height: 480))
            c.setFillColor(UIColor(red: 0.2, green: 0.55, blue: 0.2, alpha: 1).cgColor)
            c.fillEllipse(in: CGRect(x: 180, y: 120, width: 280, height: 200))
        }
        let verdict = await PersonCheck.verdict(for: leaf)
        print("Menschen-Sperre Blatt: \(verdict)")
        XCTAssertEqual(verdict, .clear, "Ein grünes Blatt ist kein Mensch und muss gesendet werden dürfen")
        let send = await PersonCheck.containsPerson(leaf)
        XCTAssertEqual(send, verdict != .clear)
    }

    func testPersonCheckRefusesUnreadableImages() async {
        let empty = UIImage()
        let verdict = await PersonCheck.verdict(for: empty)
        XCTAssertEqual(verdict, .unknown)
        let blocked = await PersonCheck.containsPerson(empty)
        XCTAssertTrue(blocked, "Unlesbares Bild wird nicht gesendet")
        // Bild ohne CGImage (aus CIImage) wird gezeichnet und geprüft, nicht einfach durchgelassen.
        let ci = UIImage(ciImage: CIImage(color: .gray).cropped(to: CGRect(x: 0, y: 0, width: 64, height: 64)))
        let ciVerdict = await PersonCheck.verdict(for: ci)
        XCTAssertNotEqual(ciVerdict, .person)
    }

    /// Echtes Foto eines Menschen (gemeinfreies Porträt von Wikimedia Commons). Wird nur geladen, wenn der
    /// Testrechner ins Internet kommt; die Fotos aus dem Freigabesatz bleiben bewusst außerhalb des Repos.
    func testPersonCheckBlocksRealPortrait() async throws {
        let url = URL(string: "https://upload.wikimedia.org/wikipedia/commons/thumb/a/ab/Abraham_Lincoln_O-77_matte_collodion_print.jpg/500px-Abraham_Lincoln_O-77_matte_collodion_print.jpg")!
        var request = URLRequest(url: url, timeoutInterval: 20)
        request.setValue("EntdeckerfuchsTests/1.0 (https://github.com/nielspiter/Neue-App; CI test)", forHTTPHeaderField: "User-Agent")
        let data: Data
        do {
            let (body, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
            data = body
        } catch {
            throw XCTSkip("Porträt nicht ladbar: \(error.localizedDescription)")
        }
        let portrait = try XCTUnwrap(UIImage(data: data))
        let verdict = await PersonCheck.verdict(for: portrait)
        print("Menschen-Sperre Porträt: \(verdict)")
        XCTAssertNotEqual(verdict, .clear, "Ein Gesicht darf nie gesendet werden")
        // Gespiegelt (wie im Spiegel) und klein in einer Ecke (wie ein Plakat im Hintergrund).
        let mirrored = UIImage(cgImage: try XCTUnwrap(portrait.cgImage), scale: 1, orientation: .upMirrored)
        let mirroredVerdict = await PersonCheck.verdict(for: mirrored)
        XCTAssertNotEqual(mirroredVerdict, .clear, "Spiegelbild")
        let poster = drawn(CGSize(width: 1200, height: 900)) { c in
            c.setFillColor(UIColor.white.cgColor)
            c.fill(CGRect(x: 0, y: 0, width: 1200, height: 900))
        }
        let composed = UIGraphicsImageRenderer(size: poster.size).image { _ in
            poster.draw(at: .zero)
            portrait.draw(in: CGRect(x: 700, y: 80, width: 360, height: 450))
        }
        let posterVerdict = await PersonCheck.verdict(for: composed)
        XCTAssertNotEqual(posterVerdict, .clear, "Porträt als Plakat im Bild")
    }

    // MARK: Zustimmung der Eltern und Gesprächsideen

    @MainActor
    func testParentConsentSyncsWithCore() {
        ParentConsent.withdraw(core: nil)
        XCTAssertFalse(ParentConsent.isGiven)
        XCTAssertNil(ParentConsent.date)
        XCTAssertFalse(AIConsent.isGiven(for: AppRecipe.config.aiService))
        ParentConsent.give(core: nil)
        XCTAssertTrue(ParentConsent.isGiven)
        XCTAssertTrue(AIConsent.isGiven(for: AppRecipe.config.aiService), "Kern muss die Zustimmung kennen, sonst sendet er nicht")
        XCTAssertNotNil(ParentConsent.date)
        ParentConsent.withdraw(core: nil)
        XCTAssertFalse(AIConsent.isGiven(for: AppRecipe.config.aiService))
        XCTAssertNil(ParentConsent.date, "Nach dem Widerruf kein altes Datum mehr")
    }

    func testTalkTipsAreUnique() {
        let tips = ParentsView.uniqueTips(["Fragt beim Essen: Was summt?", "fragt beim essen: was summt? ", "", "Zählt Brücken.", "Sucht Schnecken.", "Noch eine"])
        XCTAssertEqual(tips, ["Fragt beim Essen: Was summt?", "Zählt Brücken.", "Sucht Schnecken."])
    }

    // MARK: Runde 5: Nachfragen, Rang, Buch

    func testFollowUpsAreCleanedAndOptional() throws {
        var a = try demo()
        XCTAssertEqual(a.cleaned.followUps.count, 3, "Demo hat drei Nachfragen")
        XCTAssertEqual(a.cleaned.features?.count, 3, "Demo hat drei Merkmale")
        var refused = a
        refused.subjectKind = "person"
        XCTAssertEqual(refused.cleaned.features, [], "Bei Menschen keine Merkmale")
        a.questions = [FollowUp(question: "  Warum? ", answer: " Darum. "), FollowUp(question: "", answer: "x"),
                       FollowUp(question: "a", answer: "b"), FollowUp(question: "c", answer: "d"), FollowUp(question: "e", answer: "f")]
        let c = a.cleaned
        XCTAssertEqual(c.followUps.count, 3)
        XCTAssertEqual(c.followUps.first, FollowUp(question: "Warum?", answer: "Darum."))
        // Alte gespeicherte Funde ohne Nachfragen bleiben lesbar.
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(try demo())) as! [String: Any]
        json.removeValue(forKey: "questions")
        let old = try JSONDecoder().decode(FindAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(old.followUps, [])
    }

    func testFollowUpsFollowSafetyRules() throws {
        var a = try demo()
        a.questions = [FollowUp(question: "Kann man ihn essen?", answer: "Ja, er ist essbar.")]
        XCTAssertEqual(a.cleaned.followUps, [], "Falsche Entwarnung fliegt raus")
        a.questions = [FollowUp(question: "Was trinken Erwachsene?", answer: "Bier.")]
        let c = a.cleaned
        XCTAssertEqual(c.subjectKind, "unsuitable", "Ungeeignete Nachfrage sperrt die ganze Antwort")
        XCTAssertEqual(c.followUps, [])
        a.subjectKind = "person"
        a.questions = [FollowUp(question: "Wer ist das?", answer: "Ein Kind.")]
        XCTAssertEqual(a.cleaned.followUps, [], "Bei Menschen nie Nachfragen")
    }

    func testExplorerRankGrowsAndNeverOverflows() {
        XCTAssertEqual(ExplorerRank.of(finds: 0).level, 0)
        XCTAssertEqual(ExplorerRank.of(finds: 4).nextAt, 5)
        XCTAssertEqual(ExplorerRank.of(finds: 5).level, 1)
        XCTAssertEqual(ExplorerRank.of(finds: 10).progress(finds: 10), 0.5, accuracy: 0.001)
        XCTAssertEqual(ExplorerRank.of(finds: 500).level, ExplorerRank.steps.count - 1)
        XCTAssertNil(ExplorerRank.of(finds: 500).nextAt)
        for n in 0...120 { XCTAssertFalse(ExplorerRank.of(finds: n).title.isEmpty) }
    }

    func testExplorerBookIsAPDFWithOnePagePerFind() throws {
        let entries = (0..<3).map { i in
            BookEntry(name: "Fund \(i)", date: Date(), category: "Tiere", explanation: ["Satz eins.", "Satz zwei."], funFact: "Wusstest du?", photo: nil)
        }
        let data = ExplorerBook(title: "Test", entries: entries).render()
        XCTAssertTrue(data.starts(with: Data("%PDF".utf8)))
        let doc = try XCTUnwrap(CGPDFDocument(CGDataProvider(data: data as CFData)!))
        XCTAssertEqual(doc.numberOfPages, 4, "Deckblatt plus drei Funde")
        let url = try ExplorerBook(title: "Test", entries: entries).write()
        XCTAssertEqual(url.pathExtension, "pdf")
    }

    // MARK: Messlatte Nr. 37: Eine Vermutung bleibt überall eine Vermutung (fester Testfall)

    @MainActor
    func testGuessStaysGuessInEveryView() throws {
        var guess = try demo().cleaned
        guess.confidence = Certainty.guess.rawValue
        guess.name = "Käfer"
        let find = Find(analysis: guess, photo: nil)
        container?.mainContext.insert(find)
        // Album, Startseite, Verlauf, Detail
        XCTAssertEqual(find.listName, "Käfer?")
        XCTAssertNotNil(find.certaintyNote)
        // PDF (dieselbe Funktion wie im Elternbereich)
        let entry = BookEntry(find: find)
        XCTAssertEqual(entry.name, "Käfer?")
        XCTAssertTrue(entry.category.contains(find.certaintyNote!))
        // Quiz fragt eine Vermutung nie als Wissen ab
        XCTAssertFalse(find.isQuizzable)
        // Statistik zählt dieselbe Grundmenge (alle gespeicherten Funde)
        XCTAssertEqual(WeekReport.make(finds: [find], now: Date().addingTimeInterval(60)).finds, 1)

        // Bestätigt durch Eltern/Kind (eigener Name): sicher, überall ohne Fragezeichen
        let confirmed = FindResultView.finalized(guess, correctedName: " Marienkäfer ", lookAnswer: nil)
        XCTAssertEqual(confirmed.certainty, .sure)
        let sure = Find(analysis: confirmed, photo: nil)
        container?.mainContext.insert(sure)
        XCTAssertEqual(sure.listName, "Marienkäfer")
        XCTAssertNil(sure.certaintyNote)
        XCTAssertTrue(sure.isQuizzable)
        XCTAssertFalse(BookEntry(find: sure).name.hasSuffix("?"))

        // Abgelehnt beim Nachschauen: zweite Vermutung bleibt Vermutung
        var fairly = try demo().cleaned
        fairly.confidence = Certainty.fairlySure.rawValue
        let rejected = FindResultView.finalized(fairly, correctedName: "", lookAnswer: false)
        XCTAssertEqual(rejected.certainty, .guess)
        XCTAssertEqual(rejected.name, "Feuerwanzen-Käfer")

        // Zweite Sichtung: Sicherheit steigt, fällt aber nie
        find.merge(certainty: .sure)
        XCTAssertEqual(find.certainty, .sure)
        find.merge(certainty: .guess)
        XCTAssertEqual(find.certainty, .sure)
    }
}
