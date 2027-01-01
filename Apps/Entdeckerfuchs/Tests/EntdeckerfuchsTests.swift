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
        let analysis = try demo().tidied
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
        XCTAssertEqual(SafetyRules.effective(kind: "fungus", category: .plants, proposed: .none), .askAdult, "Pilz: immer das Schild (S1)")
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
        XCTAssertEqual(analysis.tidied.quiz.count, 3)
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

    /// „Noch einmal“ und jedes neue Foto fragen dieselbe Grenze: nach drei Entdeckungen ist heute Schluss, mit Abo nie.
    func testDailyLimitIsReachedAfterThreeFinds() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kids-test-limit"))
        defaults.removePersistentDomain(forName: "kids-test-limit")
        let today = Date(timeIntervalSince1970: 1_800_000_000)
        for _ in 0..<AppRecipe.freePerDay {
            XCTAssertFalse(DailyAllowance.isUsedUp(hasAccess: false, now: today, defaults: defaults))
            DailyAllowance.record(now: today, defaults: defaults)
        }
        XCTAssertTrue(DailyAllowance.isUsedUp(hasAccess: false, now: today, defaults: defaults))
        XCTAssertFalse(DailyAllowance.isUsedUp(hasAccess: true, now: today, defaults: defaults))
        let tomorrow = today.addingTimeInterval(86_400)
        XCTAssertFalse(DailyAllowance.isUsedUp(hasAccess: false, now: tomorrow, defaults: defaults))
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
        XCTAssertEqual(profile.interests, [.animals, .sky])
        XCTAssertEqual(profile.context, ["lexicon": "1"], "Alter und Lieblingsthemen bleiben auf dem iPhone")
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
        let cleaned = analysis.tidied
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

    // MARK: Ehrlich unsicher, eigene Funde

    func testGuessShowsNoNameUntilConfirmed() throws {
        var a = try demo()
        a.confidence = Certainty.guess.rawValue
        XCTAssertFalse(a.effectiveSafety.isAlarm, "Der Demo-Fund trägt kein Schild")
        XCTAssertTrue(a.hidesName(confirmed: false))
        XCTAssertFalse(a.hidesName(confirmed: true), "Passt das Merkmal, steht der Name da")
        a.confidence = Certainty.sure.rawValue
        XCTAssertFalse(a.hidesName(confirmed: false))
    }

    func testGuessUnderShieldKeepsName() throws {
        var a = try demo()
        a.confidence = Certainty.guess.rawValue
        a.safety = SafetyLevel.keepAway.rawValue
        XCTAssertTrue(a.effectiveSafety.isAlarm)
        XCTAssertFalse(a.hidesName(confirmed: false), "Die Warnung sagt weiter, wovor")
    }

    @MainActor
    func testPaywallShelfPrefersOwnFinds() {
        XCTAssertEqual(FamilyPlanView.shelf(own: [Int](), examples: [1, 2, 3]), [1, 2, 3])
        XCTAssertEqual(FamilyPlanView.shelf(own: [7], examples: [1, 2, 3]), [7])
        XCTAssertEqual(FamilyPlanView.shelf(own: [7, 8, 9, 10], examples: [1]), [7, 8, 9])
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
        XCTAssertEqual(a.tidied.followUps.count, 3, "Demo hat drei Nachfragen")
        XCTAssertEqual(a.tidied.features?.count, 3, "Demo hat drei Merkmale")
        var refused = a
        refused.subjectKind = "person"
        XCTAssertEqual(refused.cleaned.features, [], "Bei Menschen keine Merkmale")
        a.questions = [FollowUp(question: "  Warum? ", answer: " Darum. "), FollowUp(question: "", answer: "x"),
                       FollowUp(question: "a", answer: "b"), FollowUp(question: "c", answer: "d"), FollowUp(question: "e", answer: "f")]
        let c = a.tidied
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
        XCTAssertEqual(a.tidied.followUps, [], "Falsche Entwarnung fliegt raus")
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

    // MARK: Acht Sprachen

    private func table(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), "Sprache \(code) fehlt")
        return try XCTUnwrap(NSDictionary(contentsOfFile: path + "/Localizable.strings") as? [String: String])
    }

    func testEveryLanguageHasAllTexts() throws {
        let german = Set(try table("de").keys)
        XCTAssertGreaterThan(german.count, 300)
        // Schlüssel, die erst zur Laufzeit zusammengesetzt werden.
        var needed: Set<String> = ["guard.refusal", "badge.done", "badge.open",
                                   "result.lead.sure", "result.lead.fairly_sure", "result.lead.guess"]
        for band in AgeBand.allCases { needed.formUnion(["age.\(band.word)", "q.age.\(band.word).sub"]) }
        needed.formUnion(Interest.allCases.map { "interest.\($0.rawValue)" })
        needed.formUnion(FindCategory.allCases.map { "cat.\($0.rawValue)" })
        needed.formUnion([Certainty.sure, .fairlySure, .guess].map { "certainty.\($0.rawValue)" })
        for level in SafetyLevel.allCases where level != .none { needed.formUnion(["safety.\(level.rawValue)", "safety.\(level.rawValue).note"]) }
        needed.formUnion(Mission.all.map { "mission.\($0.id)" })
        needed.formUnion(MonthChallenge.all.map { "month.\($0.id)" })
        needed.formUnion(FindTask.allIDs.map { "task.\($0)" })
        needed.formUnion(FindFacts.allKeys.map { "facts.\($0)" })
        needed.formUnion(["task.adult", "guard.sentence", "find.unknown", "find.maybe", "result.wrong.noteDen", "unavailable.title", "unavailable.body"])
        needed.formUnion(KidColor.allCases.map { "color.\($0.rawValue)" })
        needed.formUnion((0..<ExplorerRank.steps.count).map { "rank.\($0)" })
        needed.formUnion((Array(3...8) + Array(12...19)).map { "num.\($0)" })
        needed.formUnion(AlbumView.Mode.allCases.map { "album.mode.\($0.rawValue)" })
        needed.formUnion(RootView.Tab.allCases.map { "tab.\($0.rawValue)" })
        for badge in AppRecipe.badges { needed.formUnion(["badge.\(badge.id)", "badge.\(badge.id).d"]) }
        for (code, _) in AppLang.options {
            let texts = try table(code)
            XCTAssertEqual(Set(texts.keys), german, code)
            for key in needed { XCTAssertFalse((texts[key] ?? "").isEmpty, "\(code): \(key)") }
        }
    }

    func testCoreTextsComeInEveryLanguage() {
        for (code, _) in AppLang.options {
            let texts = CoreTexts.all(for: code)
            for key in ["plan.yearly", "paywall.cta.trial", "paywall.fine.trialDate", "paywall.privacy", "settings.cancel"] {
                XCTAssertFalse((texts[key] ?? "").isEmpty, "Kern-Text \(key) fehlt in \(code)")
            }
        }
        XCTAssertNotEqual(CoreTexts.all(for: "pl")["plan.yearly"], CoreTexts.all(for: "de")["plan.yearly"])
    }

    func testLanguageChoiceWinsOverTheIPhone() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("pl", forKey: AppLang.key)
        XCTAssertEqual(AppLang.effective, "pl")
        XCTAssertEqual(T("tab.parents"), "Rodzice")
        XCTAssertTrue(AppLang.locale.identifier.hasPrefix("pl"))
        XCTAssertEqual(AppRecipe.config.texts["plan.yearly"], CoreTexts.all(for: "pl")["plan.yearly"])
        XCTAssertEqual(AppLang.speechCode(for: "pl", preferred: ["de-DE"]), "pl-PL")
        XCTAssertEqual(AppLang.speechCode(for: "en", preferred: ["de-DE", "en-US"]), "en-US")
        XCTAssertFalse(ParentGateTask(a: 13, b: 7).prompt.contains(where: \.isNumber), "Auch auf Polnisch stehen Wörter statt Ziffern da")
    }

    func testDemoExistsInEveryLanguage() throws {
        var names = Set<String>()
        for (code, _) in AppLang.options {
            let shown = try XCTUnwrap(DemoData.find(for: code), code)
            XCTAssertEqual(shown.explanation, Lexicon.book(for: code)["ladybird"]?.explanation(for: .current), "\(code): Beim Käfer spricht die App, nicht die KI")
            let find = try JSONDecoder().decode(FindAnalysis.self, from: try XCTUnwrap(DemoData.result(for: code), code)).tidied
            XCTAssertTrue(find.isUsable, code)
            XCTAssertEqual(find.textLanguage, code)
            XCTAssertEqual(find.quiz.count, 3, "\(code): die Wortprüfung darf nichts Harmloses streichen")
            XCTAssertEqual(find.followUps.count, 3, code)
            XCTAssertEqual(find.features?.count, 3, code)
            XCTAssertEqual(find.quiz.filter { KidColor.all($0.options, language: code) != nil }.count, 1, "\(code): Farbfrage wird erkannt")
            names.insert(find.name)
        }
        XCTAssertEqual(names.count, AppLang.options.count)
    }

    func testContentGuardWorksInEveryLanguage() {
        for (code, _) in AppLang.options {
            XCTAssertFalse(ContentGuard.blockedList(for: code).isEmpty, code)
            XCTAssertFalse(ContentGuard.falseSafetyList(for: code).isEmpty, code)
        }
        XCTAssertTrue(ContentGuard.contains("Ten grzyb jest jadalny.", any: ContentGuard.falseSafetyList(for: "pl")))
        XCTAssertTrue(ContentGuard.contains("Ce champignon est comestible.", any: ContentGuard.falseSafetyList(for: "fr")))
        XCTAssertFalse(ContentGuard.contains("Dat is een grote beer.", any: ContentGuard.blockedList(for: "nl")), "Ein Bär ist kein Bier")
    }

    // MARK: Schutz

    func testBerriesFromTheBushAreNeverJustFood() {
        XCTAssertGreaterThanOrEqual(SafetyRules.effective(kind: "food", category: .food, proposed: .none, traits: ["grows"]), .dontEat)
        XCTAssertGreaterThanOrEqual(SafetyRules.effective(kind: "food", category: .food, proposed: .none, traits: ["outdoors"]), .dontEat)
        XCTAssertGreaterThanOrEqual(SafetyRules.effective(kind: "thing", category: .home, proposed: .none, traits: ["alive"]), .dontTouch)
        XCTAssertEqual(SafetyRules.effective(kind: "food", category: .food, proposed: .none, traits: ["indoors"]), .none)
    }

    func testAIWarningNeverReplacesTheFixedSentence() throws {
        var animal = try demo()
        animal.safetyNote = "Du darfst ihn ruhig streicheln."
        let text = try XCTUnwrap(animal.cleaned.safetyText)
        XCTAssertEqual(text, T("safety.dont_touch.note"), "Bei Natur zählt nur der feste Satz")
        XCTAssertEqual(animal.cleaned.safetyLine, T("safety.dont_touch"))
        let tool = try XCTUnwrap(SafetyRules.note(for: .askAdult, aiNote: "Die Schere ist scharf."))
        XCTAssertTrue(tool.hasPrefix(T("safety.ask_adult.note")))
        XCTAssertTrue(tool.hasSuffix("Die Schere ist scharf."))
    }

    func testRenamedFindKeepsProtectionAndDropsWrongTexts() throws {
        let renamed = try demo().cleaned.renamed(to: "Feuerwanze")
        XCTAssertEqual(renamed.name, "Feuerwanze")
        XCTAssertTrue(renamed.explanation.isEmpty)
        XCTAssertTrue(renamed.quiz.isEmpty)
        XCTAssertTrue(renamed.followUps.isEmpty)
        XCTAssertTrue(renamed.funFact.isEmpty)
        XCTAssertEqual(renamed.certainty, .guess)
        XCTAssertEqual(renamed.effectiveSafety, .askFirst, "Umbenannt heißt unbekannt: strenger als „nicht anfassen“")
    }

    // MARK: Bau und Quiz

    @MainActor
    func testSameThingIsCountedInsteadOfDoubled() throws {
        let context = try XCTUnwrap(container).mainContext
        let analysis = try demo().cleaned
        let monday = Date(timeIntervalSince1970: 1_800_000_000)
        let first = FindResultView.stick(analysis, picture: nil, context: context, now: monday)
        let again = FindResultView.stick(analysis, picture: Data([1]), context: context, now: monday.addingTimeInterval(86_400))
        XCTAssertEqual(first.persistentModelID, again.persistentModelID)
        XCTAssertEqual(again.timesFound, 2)
        XCTAssertEqual(again.firstDate, monday, "Der erste Tag bleibt")
        XCTAssertNotNil(again.photo)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Find>()), 1)
        // Nur umbenannt auf einen bekannten Namen: vorhandene Erklärung bleibt stehen.
        _ = FindResultView.stick(analysis.renamed(to: analysis.name), picture: nil, context: context, now: monday)
        XCTAssertFalse(again.analysis?.explanation.isEmpty ?? true)
    }

    /// Jedes Thema hat genau eine Kammer; volle stehen oben. Der Fuchs hat eine eigene Kammer und belegt kein Thema.
    func testRoomsShowEveryThemeOnce() {
        let counts: [FindCategory: Int] = [.animals: 3, .plants: 1, .tech: 5, .toys: 2]
        for single in [false, true] {
            let plan = RoomPlan.make(counts: counts, singleColumn: single)
            let themes = plan.rows.flatMap(\.themes)
            XCTAssertEqual(themes.count, FindCategory.allCases.count)
            XCTAssertEqual(Set(themes), Set(FindCategory.allCases))
            XCTAssertEqual(Array(themes.prefix(4)), [.animals, .tech, .plants, .toys])
            XCTAssertEqual(plan.foxRow, 1, "Unter der vollsten Kammer")
            XCTAssertTrue(plan.rows.allSatisfy { $0.themes.count <= (single ? 1 : 2) })
            XCTAssertTrue(plan.rows[0].isWide)
        }
        XCTAssertEqual(RoomPlan.make(counts: [:]).foxRow, 0, "Im leeren Bau ganz oben")
        let full = Dictionary(uniqueKeysWithValues: FindCategory.allCases.map { ($0, 1) })
        XCTAssertEqual(RoomPlan.make(counts: full).foxRow, 1, "Auch im vollen Bau hat er seinen Platz")
    }

    /// Falsche Antworten kommen zuerst aus derselben Gruppe: Neben dem Hasen steht der Igel, nicht der Stuhl.
    func testQuizPrefersAnswersFromTheSameTheme() throws {
        func thing(_ name: String, _ theme: FindCategory, picture: Bool = false) -> QuizSource {
            QuizSource(name: name, quiz: [], hasPicture: picture, traits: [], language: "de", category: theme)
        }
        let finds = [thing("Stuhl", .home), thing("Hase", .animals, picture: true), thing("Uhr", .tech), thing("Igel", .animals), thing("Fuchs", .animals)]
        for seed in 0..<10 {
            let item = try XCTUnwrap(AlbumQuiz.build(from: finds, count: 5, seed: UInt64(seed)).first { $0.kind == .name })
            XCTAssertEqual(Set(item.options), ["Hase", "Igel", "Fuchs"])
            XCTAssertEqual(item.options[item.correct], "Hase")
        }
    }

    func testQuizAsksNothingWithoutAPicture() {
        let quiz = [QuizQuestion(question: "Was frisst er?", options: ["Gras", "Heu", "Laub"], correct: 0)]
        let hidden = ["Hase", "Igel", "Fuchs"].map { QuizSource(name: $0, quiz: quiz, hasPicture: false, traits: ["red"], language: "de") }
        XCTAssertTrue(AlbumQuiz.build(from: hidden, count: 9, seed: 7).allSatisfy { $0.kind == .knowledge })
        let shown = ["Hase", "Igel", "Fuchs"].map { QuizSource(name: $0, quiz: quiz, hasPicture: true, traits: ["red"], language: "de") }
        let items = AlbumQuiz.build(from: shown, count: 9, seed: 7)
        XCTAssertEqual(items.filter { $0.kind == .name }.count, 3)
        let colors = items.filter { $0.kind == .color }
        XCTAssertEqual(colors.count, 3)
        for item in colors {
            XCTAssertEqual(KidColor.match(item.options[item.correct], language: item.language), .red)
            XCTAssertEqual(Set(item.options).count, 3)
        }
        let mixed = QuizSource(name: "Ball", quiz: [], hasPicture: true, traits: ["red", "blue"], language: "de")
        XCTAssertTrue(AlbumQuiz.build(from: [mixed], count: 9, seed: 7).isEmpty, "Bei zwei Farben wären zwei Antworten richtig")
    }

    func testColorWords() {
        XCTAssertEqual(KidColor.match("Rot", language: "de"), .red)
        XCTAssertEqual(KidColor.match("violett.", language: "de"), .purple)
        XCTAssertEqual(KidColor.match("Czerwony", language: "pl"), .red)
        XCTAssertNil(KidColor.match("Apfel", language: "de"))
        XCTAssertNil(KidColor.all(["Rot", "Apfel"], language: "de"))
    }

    func testQuizLogCountsPerDay() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kids-quizlog"))
        defaults.removePersistentDomain(forName: "kids-quizlog")
        let now = Date()
        QuizLog.record(right: true, now: now, defaults: defaults)
        QuizLog.record(right: false, now: now, defaults: defaults)
        QuizLog.record(right: true, now: now.addingTimeInterval(-10 * 86_400), defaults: defaults)
        let report = WeekReport.make(finds: [], quiz: QuizLog.load(defaults: defaults), now: now)
        XCTAssertEqual(report.quizRate ?? 0, 0.5, accuracy: 0.001, "Nur die letzten sieben Tage zählen")
        QuizLog.clear(defaults: defaults)
        XCTAssertTrue(QuizLog.load(defaults: defaults).isEmpty)
    }

    // MARK: Ausschnitte und wartende Fotos

    func testStickerShapes() async throws {
        let photo = drawn { c in
            c.setFillColor(UIColor.systemTeal.cgColor)
            c.fill(CGRect(x: 0, y: 0, width: 640, height: 480))
        }
        let round = StickerMaker.round(photo)
        XCTAssertEqual(round.size, CGSize(width: StickerMaker.side, height: StickerMaker.side))
        XCTAssertEqual(alpha(of: round, x: 2, y: 2), 0, "Ecken sind durchsichtig")
        XCTAssertEqual(alpha(of: round, x: 320, y: 320), 255)
        let subject = drawn(CGSize(width: 100, height: 50)) { c in
            c.setFillColor(UIColor.red.cgColor)
            c.fill(CGRect(x: 0, y: 0, width: 100, height: 50))
        }
        let sticker = StickerMaker.fitted(subject)
        XCTAssertEqual(max(sticker.size.width, sticker.size.height), StickerMaker.side, accuracy: 1)
        XCTAssertEqual(sticker.size.width, sticker.size.height * 2, accuracy: 2, "Form des Motivs bleibt, kein Rand kommt dazu")
        XCTAssertTrue(StickerMaker.isClean(subject: CGSize(width: 300, height: 400), photo: CGSize(width: 900, height: 1200)))
        XCTAssertFalse(StickerMaker.isClean(subject: CGSize(width: 900, height: 1200), photo: CGSize(width: 900, height: 1200)))
        XCTAssertFalse(StickerMaker.isClean(subject: CGSize(width: 20, height: 20), photo: CGSize(width: 900, height: 1200)))
        // Auch ohne Motiv (oder wenn der Simulator nicht freistellen kann) kommt immer ein Sticker heraus.
        let made = await StickerMaker.make(from: photo)
        XCTAssertGreaterThan(made.image.size.width, 0)
        for seed in 0..<40 { XCTAssertTrue((2.0...6.0).contains(abs(StickerMaker.tilt(seed: seed)))) }
    }

    /// Nur ganze, ruhige Motive werden ausgeschnitten, sonst liegt das Foto in der runden Öffnung.
    func testUncleanSubjectsStayInTheRoundOpening() {
        func form(_ inside: (Int, Int) -> Bool) -> SubjectForm {
            SubjectForm(cells: (0..<10_000).map { inside($0 % 100, $0 / 100) }, width: 100, height: 100)
        }
        XCTAssertTrue(form { x, y in (30..<70).contains(x) && (30..<70).contains(y) }.isWhole)
        XCTAssertFalse(form { x, y in (10..<90).contains(x) && y >= 30 }.isWhole, "unten breit angeschnitten")
        XCTAssertFalse(form { x, y in (30..<70).contains(y) && ((10..<40).contains(x) || (60..<90).contains(x)) }.isWhole, "zwei Stücke")
        XCTAssertFalse(form { x, y in (10..<90).contains(x) && (10..<90).contains(y) && (y == 50 || x % 2 == 0) }.isWhole, "ausgefranst")
        XCTAssertFalse(form { _, _ in false }.isWhole)
    }

    private func alpha(of image: UIImage, x: Int, y: Int) -> Int {
        guard let cg = image.cgImage, let dot = cg.cropping(to: CGRect(x: x, y: y, width: 1, height: 1)),
              let context = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return -1 }
        context.draw(dot, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        guard let data = context.data else { return -1 }
        return Int(data.load(fromByteOffset: 3, as: UInt8.self))
    }

    func testWaitingPhotosAreLimitedAndDeletable() {
        PendingPhotos.clear()
        defer { PendingPhotos.clear() }
        let photo = drawn { c in
            c.setFillColor(UIColor.orange.cgColor)
            c.fill(CGRect(x: 0, y: 0, width: 640, height: 480))
        }
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        for index in 0..<PendingPhotos.limit { XCTAssertTrue(PendingPhotos.add(photo, now: start.addingTimeInterval(Double(index)))) }
        XCTAssertFalse(PendingPhotos.add(photo, now: start.addingTimeInterval(99)), "Mehr als fünf Fotos warten nie")
        XCTAssertEqual(PendingPhotos.all().count, PendingPhotos.limit)
        PendingPhotos.remove(PendingPhotos.all()[0])
        XCTAssertEqual(PendingPhotos.all().count, PendingPhotos.limit - 1)
        PendingPhotos.clear()
        XCTAssertTrue(PendingPhotos.all().isEmpty)
    }

    /// Im Fragebogen kann ein Kind dabei sein: Dort steht kein Preis, erst hinter der Elternsperre.
    func testNoPriceBeforeTheParentGate() {
        for key in ["onboarding.price", "onboarding.price.trial", "onboarding.price.free"] {
            let text = AppRecipe.config.texts[key] ?? ""
            XCTAssertTrue(text.contains("%d"), key)
            XCTAssertFalse(text.contains("%@") || text.contains("€"), key)
        }
    }

    // MARK: Schutz und Ehrlichkeit, Dezember 2026

    func testGatePausesAfterTooManyWrongAnswers() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kids-gate"))
        defaults.removePersistentDomain(forName: "kids-gate")
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(ParentGatePause.isActive(now: now, defaults: defaults))
        ParentGatePause.start(now: now, defaults: defaults)
        XCTAssertTrue(ParentGatePause.isActive(now: now.addingTimeInterval(59), defaults: defaults))
        XCTAssertFalse(ParentGatePause.isActive(now: now.addingTimeInterval(60), defaults: defaults))
        XCTAssertFalse(ParentGatePause.isActive(now: now.addingTimeInterval(-3600), defaults: defaults), "Zurückgestellte Uhr sperrt nicht aus")
        ParentGatePause.clear(defaults: defaults)
        XCTAssertFalse(ParentGatePause.isActive(now: now, defaults: defaults))
    }

    func testGateTaskIsNeverSmall() {
        for _ in 0..<50 { XCTAssertGreaterThanOrEqual(ParentGateTask.random().answer, 72) }
    }

    /// Freier Text eines Kindes verlässt das iPhone nur mit einem Erwachsenen; die Vermutung des Fuchses ist kein freier Text.
    func testTypedNamesNeedAGrownUp() {
        XCTAssertFalse(WrongNameSheet.needsGrownUp("Kartoffelkäfer", alternative: "ein Kartoffelkäfer"))
        XCTAssertFalse(WrongNameSheet.needsGrownUp("kartoffelkäfer", alternative: "ein Kartoffelkäfer"))
        XCTAssertTrue(WrongNameSheet.needsGrownUp("Mia Muster", alternative: "ein Kartoffelkäfer"))
        XCTAssertTrue(WrongNameSheet.needsGrownUp("Käfer", alternative: ""))
    }

    /// Wiedergefunden bekommt ein Fund ein neues Datum; die Aufgabe von damals bleibt trotzdem geschafft.
    @MainActor
    func testFinishedTaskSurvivesFindingAgain() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kids-missions"))
        defaults.removePersistentDomain(forName: "kids-missions")
        let now = Date()
        let twoDaysAgo = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -2, to: now))
        MissionLog.record(now: twoDaysAgo, defaults: defaults)
        MissionLog.record(now: twoDaysAgo, defaults: defaults)
        XCTAssertEqual(MissionLog.load(defaults: defaults).count, 1)
        XCTAssertEqual(WeekReport.make(finds: [], quiz: [:], missions: MissionLog.load(defaults: defaults), now: now).missionsDone, 1)
        MissionLog.record(now: try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 45, to: now)), defaults: defaults)
        XCTAssertEqual(MissionLog.load(defaults: defaults).count, 1, "Alte Tage verschwinden")
        MissionLog.clear(defaults: defaults)
        XCTAssertTrue(MissionLog.load(defaults: defaults).isEmpty)
    }

    /// Die Sicherheit steht als Satzanfang über dem Namen; ohne bekannten Artikel nur die Sicherheit.
    func testCertaintyLeadsIntoTheName() {
        XCTAssertEqual(Certainty.article(name: "Marienkäfer", displayName: "ein Marienkäfer"), "ein")
        XCTAssertEqual(Certainty.article(name: "beetle", displayName: "A beetle"), "a")
        XCTAssertNil(Certainty.article(name: "Marienkäfer", displayName: "Marienkäfer"))
        XCTAssertNil(Certainty.article(name: "Käfer", displayName: "ein roter Käfer"))
        XCTAssertNil(Certainty.article(name: "Käfer", displayName: "Marienkäfer"))
        for certainty in [Certainty.sure, .fairlySure, .guess] {
            XCTAssertEqual(certainty.lead(name: "Bagger", displayName: "Bagger"), certainty.title)
            XCTAssertTrue(certainty.lead(name: "Bagger", displayName: "ein Bagger").contains("ein"))
        }
    }

    /// Über der Knopfleiste steht beim Öffnen nie ein halber Block.
    func testNoBlockIsCutAtTheButtons() {
        XCTAssertEqual(FoldStack.tops(heights: [100, 100, 50], spacing: 10, fold: 250), [0, 110, 274], "Der dritte Block rutscht ganz darunter")
        XCTAssertEqual(FoldStack.tops(heights: [100, 100, 50], spacing: 10, fold: nil), [0, 110, 220])
        XCTAssertEqual(FoldStack.tops(heights: [40, 400], spacing: 10, fold: 250), [0, 50], "Zu hoch für jede Seite: bleibt")
        XCTAssertEqual(FoldStack.tops(heights: [245, 50], spacing: 10, fold: 250), [0, 274], "Im weichen Rand beginnt kein Block")
    }

    /// Was nicht über die Knöpfe passt, liegt in einer zweiten Kammer; die erste schließt genau darüber.
    func testRoomClosesAboveTheButtons() {
        let plan = FoldRoomsLayout.plan(heights: [100, 100, 50], spacing: 10, fold: 290, top: 20, bottom: 20)
        XCTAssertEqual(plan.tops, [20, 130, 330])
        XCTAssertEqual(plan.firstHeight, 290)
        XCTAssertEqual(plan.secondTop, 310)
        XCTAssertEqual(plan.height, 400)
        let whole = FoldRoomsLayout.plan(heights: [100, 100, 50], spacing: 10, fold: nil, top: 20, bottom: 20)
        XCTAssertNil(whole.secondTop)
        XCTAssertEqual(whole.height, 310)
    }

    @MainActor
    func testWeekTitleKnowsOneAndNone() {
        XCTAssertEqual(ParentsView.weekTitle(0), T("parents.week.count.none"))
        XCTAssertEqual(ParentsView.weekTitle(1), T("parents.week.count.one"))
        XCTAssertTrue(ParentsView.weekTitle(5).contains("5"))
    }

    /// Die Mitteilung vor dem Testende kommt früh genug zum Kündigen und nennt keinen Preis: Auch ein Kind kann sie sehen.
    func testTrialReminderIsEarlyAndWithoutPrice() throws {
        XCTAssertEqual(Reminders.trialReminderDay(trialDays: AppRecipe.subscriptions.trialDays), 5)
        for (code, _) in AppLang.options {
            let texts = try table(code)
            let text = (texts["trial.title"] ?? "") + (texts["trial.body"] ?? "")
            XCTAssertTrue(text.contains("24"), code)
            XCTAssertFalse(text.contains("%") || text.contains("€"), code)
        }
    }

    /// Auch der Kern (und damit die Sprache der KI-Antworten) folgt sofort der Wahl in der App.
    @MainActor
    func testCoreFollowsTheChosenLanguage() {
        defer { CoreText.apply(language: AppLang.effective) }
        CoreText.apply(language: "pl")
        XCTAssertEqual(AppLang.answerLanguage, "pl")
        CoreText.apply(language: "fr")
        XCTAssertEqual(AppLang.answerLanguage, "fr")
    }
}
