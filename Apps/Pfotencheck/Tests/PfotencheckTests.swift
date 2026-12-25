import XCTest
import SwiftData
@testable import Pfotencheck

final class PfotencheckTests: XCTestCase {
    /// SwiftData-Objekte brauchen einen geladenen Speicher, hier nur im Arbeitsspeicher.
    private var store: ModelContainer?

    override func setUpWithError() throws {
        store = try ModelContainer(for: Pet.self, HealthCheck.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() {
        store = nil
        super.tearDown()
    }

    private func demo() throws -> PetCheckAnalysis {
        try demo("DemoCheck", in: "de")
    }

    private func demo<Value: Decodable>(_ name: String, in language: String) throws -> Value {
        let url = try XCTUnwrap(bundle(language).url(forResource: name, withExtension: "json"), "\(name) fehlt in \(language)")
        return try JSONDecoder().decode(Value.self, from: Data(contentsOf: url))
    }

    private func bundle(_ language: String) throws -> Bundle {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), "\(language).lproj fehlt")
        return try XCTUnwrap(Bundle(path: path))
    }

    /// Stellt die Sprache der App für einen Test um und danach zurück.
    private func inLanguage(_ code: String, _ work: () throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set(code, forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        try work()
    }

    private func check(_ area: BodyArea, _ urgency: Urgency, daysAgo: Int = 0, visited: Bool = false) throws -> HealthCheck {
        let date = Date().addingTimeInterval(-Double(daysAgo) * 86_400)
        let check = HealthCheck(date: date, pet: nil, area: area, urgency: urgency, analysis: try demo(), photo: nil)
        check.vetVisited = visited
        return check
    }

    private func spot(_ area: BodyArea, _ side: BodySide? = nil, _ point: CGPoint? = nil, after: UUID? = nil) -> SpotKey {
        SpotKey(id: UUID(), followUpOf: after, area: area, side: side, point: point)
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(Urgency(raw: analysis.urgency), .soon)
        XCTAssertEqual(analysis.possibleCauses.count, 3)
        XCTAssertFalse(analysis.warningSigns.isEmpty)
        XCTAssertEqual(analysis.bodyCondition.score, 0)
    }

    func testPoorPhotosAndFollowUpsDoNotCount() throws {
        var analysis = try demo()
        analysis.photoQuality = "good"
        XCTAssertTrue(Triage.countsAsCheck(analysis, isFollowUp: false))
        XCTAssertFalse(Triage.countsAsCheck(analysis, isFollowUp: true))
        analysis.photoQuality = "poor"
        XCTAssertFalse(Triage.countsAsCheck(analysis, isFollowUp: false))
        // Schlechtes Foto heißt trotzdem nie "nur beobachten".
        analysis.urgency = "watch"
        XCTAssertGreaterThanOrEqual(Triage.finalUrgency(analysis: analysis, floor: .watch), .soon)
    }

    func testAnswersTextForTheVet() {
        XCTAssertEqual(Triage.answersText(since: "", general: "", flags: ""), "")
        let text = Triage.answersText(since: "week", general: "quiet", flags: "bleeding")
        XCTAssertTrue(text.contains(T("report.since.week")))
        XCTAssertTrue(text.contains(T("report.general.quiet")))
        XCTAssertTrue(text.contains(T("flag.bleeding")))
    }

    func testRedFlagAlwaysMeansEmergency() {
        var session = CheckSession()
        session.flags = ["poison"]
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .emergency)
    }

    func testAnswersCanOnlyRaiseUrgency() throws {
        var analysis = try demo()
        analysis.urgency = "watch"
        var session = CheckSession()
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: Triage.floor(session: session, species: .dog, ageGroup: .adult)), .watch)
        session.general = "ill"
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: Triage.floor(session: session, species: .dog, ageGroup: .adult)), .today)
        analysis.urgency = "emergency"
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: .watch), .emergency)
    }

    func testFragileAnimalsAreRatedStricter() {
        var session = CheckSession()
        session.general = "quiet"
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .soon)
        XCTAssertEqual(Triage.floor(session: session, species: .rabbit, ageGroup: .adult), .today)
        XCTAssertEqual(Triage.floor(session: session, species: .cat, ageGroup: .senior), .today)
    }

    func testLongLastingProblemAndPoorPhotoAreNeverJustWatch() throws {
        var analysis = try demo()
        analysis.urgency = "watch"
        var session = CheckSession()
        session.since = "week"
        XCTAssertEqual(Triage.floor(session: session, species: .cat, ageGroup: .adult), .soon)
        analysis.photoQuality = "poor"
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: .watch), .soon)
    }

    func testUnknownUrgencyIsTreatedCarefully() {
        XCTAssertEqual(Urgency(raw: "irgendwas"), .soon)
        XCTAssertTrue(Urgency.emergency > .today && Urgency.today > .soon && Urgency.soon > .watch)
    }

    func testFollowUpDate() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertNil(Triage.followUpDate(from: start, days: 3, urgency: .emergency))
        XCTAssertNil(Triage.followUpDate(from: start, days: 0, urgency: .watch))
        let date = try? XCTUnwrap(Triage.followUpDate(from: start, days: 3, urgency: .soon))
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: start, to: date ?? start).day, 3)
    }

    func testCheckupInterval() {
        let now = Date()
        XCTAssertNil(Triage.estimatedLastCheckup(answer: "unknown", now: now))
        let last = Triage.estimatedLastCheckup(answer: "lt12", now: now)
        let next = Triage.nextCheckup(last: last, ageGroup: .adult)
        XCTAssertNotNil(next)
        XCTAssertGreaterThan(next ?? now, now)
        XCTAssertEqual(Triage.checkupIntervalMonths(.senior), 6)
    }

    func testSpeciesSpecificRedFlags() {
        XCTAssertTrue(Triage.redFlags(for: .dog).contains { $0.id == "belly" })
        XCTAssertTrue(Triage.redFlags(for: .rabbit).contains { $0.id == "rabbit_food" })
        XCTAssertFalse(Triage.redFlags(for: .cat).contains { $0.id == "belly" })
    }

    func testToxinListFindsWholeAndCompoundWords() {
        XCTAssertEqual(FoodSafety.matches(in: ["Weintrauben, kernlos"], species: .dog).first?.id, "grapes")
        XCTAssertTrue(FoodSafety.matches(in: ["Zutaten: Traubenzucker, Schweinefleisch, Reis"], species: .dog).isEmpty)
        XCTAssertEqual(FoodSafety.matches(in: ["Kaugummi mit Xylitol"], species: .dog).first?.urgency, .emergency)
        XCTAssertEqual(FoodSafety.matches(in: ["Taglilie im Strauß"], species: .cat).map(\.id), ["lily"])
        XCTAssertTrue(FoodSafety.matches(in: ["Taglilie im Strauß"], species: .dog).isEmpty)
        XCTAssertEqual(FoodSafety.matches(in: ["Rotwein"], species: .dog).first?.id, "alcohol")
        XCTAssertTrue(FoodSafety.matches(in: ["Weinstein, Rumpsteak"], species: .dog).isEmpty, "kurze Wörter nur als ganzes Wort")
        XCTAssertEqual(FoodSafety.matches(in: ["ein Glas Wein"], species: .dog).first?.id, "alcohol")
    }

    func testListOnlyTightensTheAIVerdict() throws {
        let json = #"{"is_readable": true, "product": "Keks", "item_type": "human_food", "ingredients_read": ["Mehl", "Rosinen"], "dangers": [], "verdict": "fine", "summary": "", "note": ""}"#
        let result = try JSONDecoder().decode(FoodCheckResult.self, from: Data(json.utf8))
        let verdict = FoodVerdict.make(result: result, typed: "", species: .dog)
        XCTAssertEqual(verdict.level, .dangerous)
        XCTAssertEqual(verdict.urgency, .emergency)
        let typedOnly = FoodVerdict.make(result: nil, typed: "Gurke", species: .dog)
        XCTAssertEqual(typedOnly.level, .unclear, "Die Liste allein sagt nie „unbedenklich“")
    }

    func testDemoFilesDecodeInAllLanguages() throws {
        for code in AppLang.codes {
            let check: PetCheckAnalysis = try demo("DemoCheck", in: code)
            XCTAssertTrue(check.isUsable, code)
            XCTAssertEqual(check.possibleCauses.count, 3, code)
            let food: FoodCheckResult = try demo("DemoFood", in: code)
            XCTAssertEqual(FoodVerdict.make(result: food, typed: "", species: .dog).level, .dangerous, code)
        }
    }

    func testMonthlyCheckFindsChangesAgainstOwnHistory() {
        let day: TimeInterval = 24 * 3600
        let created = Date(timeIntervalSince1970: 0)
        XCTAssertFalse(MonthlyCheck.isDue([], petCreated: created, now: created.addingTimeInterval(3 * day)))
        XCTAssertTrue(MonthlyCheck.isDue([], petCreated: created, now: created.addingTimeInterval(8 * day)))

        let first = CheckIn(date: created, appetite: "less", drinking: "normal", energy: "normal", weightKg: 10)
        XCTAssertTrue(MonthlyCheck.findings([first]).isEmpty, "einmal weniger Appetit ist noch kein Muster")
        XCTAssertFalse(MonthlyCheck.isDue([first], petCreated: created, now: created.addingTimeInterval(20 * day)))

        let second = CheckIn(date: created.addingTimeInterval(31 * day), appetite: "less", drinking: "more", energy: "normal", weightKg: 8.8)
        let findings = MonthlyCheck.findings([first, second])
        XCTAssertEqual(findings.first, "checkin.find.drinking")
        XCTAssertTrue(findings.contains("checkin.find.appetite"))
        XCTAssertTrue(findings.contains("checkin.find.weightDown"))
    }

    // MARK: - Sprachen

    func testEveryLanguageHasTheSameTexts() throws {
        func table(_ code: String) throws -> [String: String] {
            let url = try XCTUnwrap(bundle(code).url(forResource: "Localizable", withExtension: "strings"))
            let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
            return try XCTUnwrap(plist as? [String: String])
        }
        let german = try table("de")
        XCTAssertGreaterThan(german.count, 300)
        for code in AppLang.codes {
            let other = try table(code)
            XCTAssertEqual(Set(other.keys), Set(german.keys), code)
            for (key, value) in other { XCTAssertFalse(value.trimmingCharacters(in: .whitespaces).isEmpty, "\(code): \(key)") }
        }
    }

    func testComposedTextKeysExist() {
        var keys: [String] = []
        for species in Species.allCases {
            keys.append("species.\(species.rawValue)")
            keys += Triage.redFlags(for: species).map { "flag.\($0.id)" }
        }
        keys += AgeGroup.allCases.map { "age.\($0.rawValue)" }
        for area in BodyArea.allCases { keys += ["area.\(area.rawValue)", "area.\(area.rawValue).hint"] }
        keys += ["area.coat.bird", "area.mouth.bird", "area.paw.bird", "area.coat.bird.hint"]
        for urgency in Urgency.allCases {
            keys += ["urgency.\(urgency.rawValue)", "urgency.\(urgency.rawValue).advice", "urgency.\(urgency.rawValue).short"]
        }
        for toxin in FoodSafety.toxins { keys += ["toxin.\(toxin.id)", "toxin.\(toxin.id).why"] }
        func add(_ prefix: String, _ names: [String]) {
            for name in names { keys.append(prefix + "." + name) }
        }
        add("region", ["head", "tail", "leg", "neck", "chest", "back", "hind", "belly", "flank", "wing"])
        add("coat", Coat.allCases.map(\.rawValue))
        add("side", BodySide.allCases.map(\.rawValue))
        add("report.since", ["today", "days", "week"])
        add("report.general", ["normal", "quiet", "ill"])
        add("checkin.amount", ["less", "normal", "more"])
        add("checkin.energy", ["calmer", "normal", "restless"])
        add("likelihood", ["likely", "possible", "less_likely"])
        add("emergency.way", ["1", "2", "3", "4"])
        add("food.ate", ["emergency", "today", "unclear", "watch"])
        add("food.verdict", ["fine", "unclear", "caution", "dangerous"])
        for key in keys { XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)") }
    }

    func testLanguageSwitchAndSingular() {
        inLanguage("de") {
            XCTAssertEqual(T("date.ago", 4), "vor 4 Tagen")
            XCTAssertEqual(T("date.ago", 1), "gestern")
        }
        inLanguage("fr") {
            XCTAssertEqual(AppLang.current, "fr")
            XCTAssertEqual(T("date.today"), "aujourd’hui")
        }
        XCTAssertEqual(AppLang.nativeName("fr"), "Français")
    }

    func testDaysAreCalendarDays() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        let evening = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 22)))
        let morning = evening.addingTimeInterval(10 * 3600)
        XCTAssertEqual(Dates.days(from: evening, to: morning, calendar: calendar), 1)
        XCTAssertEqual(Dates.days(from: morning, to: evening, calendar: calendar), -1)
    }

    // MARK: - Stellen am Tier

    func testTapFindsAreaAndRegion() {
        for species in Species.allCases where species != .other {
            for area in [BodyArea.eye, .ear, .mouth, .paw] {
                XCTAssertEqual(Spots.hit(Spots.anchor(area, species), species: species, current: .skin).area, area, "\(species) \(area)")
            }
        }
        let flank = Spots.hit(CGPoint(x: 190, y: 118), species: .dog, current: .eye)
        XCTAssertEqual(flank.area, .skin)
        XCTAssertEqual(Spots.region(flank.point, species: .dog), "flank")
        XCTAssertEqual(Spots.hit(CGPoint(x: 190, y: 118), species: .dog, current: .coat).area, .coat)
        XCTAssertEqual(Spots.region(CGPoint(x: 190, y: 90), species: .dog), "back")
        XCTAssertEqual(Spots.region(CGPoint(x: 180, y: 120), species: .bird), "wing")
        XCTAssertNil(Spots.region(CGPoint(x: 160, y: 120), species: .other))
        XCTAssertEqual(Spots.hit(CGPoint(x: -50, y: 900), species: .other, current: .skin).point, CGPoint(x: 12, y: 218))
    }

    func testSpotNames() {
        XCTAssertEqual(Spots.name(area: .ear, side: .right, point: nil, species: .dog), "\(T("area.ear")) · \(T("side.right"))")
        XCTAssertEqual(Spots.name(area: .skin, side: nil, point: CGPoint(x: 190, y: 118), species: .cat), "\(T("area.skin")) · \(T("region.flank"))")
        XCTAssertEqual(Spots.areaName(.paw, .bird), T("area.paw.bird"))
    }

    func testOnlyTheSameSpotIsCompared() {
        XCTAssertFalse(Spots.same(spot(.ear, .left), spot(.ear, .right)))
        XCTAssertTrue(Spots.same(spot(.ear, .left), spot(.ear, .left)))
        XCTAssertFalse(Spots.same(spot(.skin), spot(.skin)), "Haut ohne Punkt kann überall sein")
        XCTAssertTrue(Spots.same(spot(.skin, nil, CGPoint(x: 200, y: 110)), spot(.skin, nil, CGPoint(x: 215, y: 120))))
        XCTAssertFalse(Spots.same(spot(.skin, nil, CGPoint(x: 200, y: 110)), spot(.skin, nil, CGPoint(x: 120, y: 150))))
    }

    func testChecksAreGroupedBySpot() {
        let first = spot(.skin, nil, CGPoint(x: 200, y: 110))
        let ear = spot(.ear, .left)
        let control = spot(.skin, after: first.id)
        XCTAssertEqual(Spots.group([control, ear, first]), [[control.id, first.id], [ear.id]])
        XCTAssertTrue(Spots.group([]).isEmpty)
    }

    // MARK: - Nächster Schritt und Sicherheitsregeln

    func testNextStepPutsUrgentThingsFirst() throws {
        let soon = try check(.skin, .soon, daysAgo: 1)
        let today = try check(.eye, .today, daysAgo: 2)
        XCTAssertEqual(NextStep.of([soon, today], concerns: [], species: .dog), .vet(today.id))
        today.vetVisited = true
        today.followUpDone = true
        XCTAssertEqual(NextStep.of([soon, today], concerns: [], species: .dog), .appointment(soon.id))
        let due = try check(.paw, .watch, daysAgo: 5)
        XCTAssertEqual(NextStep.of([soon, due], concerns: [], species: .dog), .followUp(due.id))
        XCTAssertEqual(NextStep.of([], concerns: [.mouth], species: .dog), .look(.mouth))
    }

    func testSuggestedAreaIsTheLongestUnseen() throws {
        let checks = [try check(.eye, .watch), try check(.ear, .watch, daysAgo: 3)]
        XCTAssertEqual(NextStep.suggestedArea(checks, concerns: [], species: .dog), .mouth)
        XCTAssertEqual(NextStep.suggestedArea([], concerns: [.ear, .eye], species: .bird), .eye, "Vogelohren schaut man nicht wöchentlich an")
    }

    func testEmergencyPhotosAreAlwaysFree() {
        var session = CheckSession()
        XCTAssertFalse(Triage.isFree(session))
        session.flags = ["bleeding"]
        XCTAssertTrue(Triage.isFree(session))
        session.flags = []
        session.followUpOf = UUID()
        XCTAssertTrue(Triage.isFree(session))
    }

    func testHarmlessPhotoDoesNotCancelAVetVisit() {
        XCTAssertFalse(Triage.supersedes(earlier: .today, vetVisited: false))
        XCTAssertFalse(Triage.supersedes(earlier: .emergency, vetVisited: false))
        XCTAssertTrue(Triage.supersedes(earlier: .today, vetVisited: true))
        XCTAssertTrue(Triage.supersedes(earlier: .soon, vetVisited: false))
    }

    func testReasonNamesTheOwnAnswersOnlyWhenTheyCount() throws {
        var analysis = try demo()
        analysis.urgency = "soon"
        XCTAssertTrue(Triage.raisedByAnswers(analysis: analysis, floor: .today))
        XCTAssertFalse(Triage.raisedByAnswers(analysis: analysis, floor: .watch))
        analysis.urgency = "watch"
        analysis.photoQuality = "poor"
        XCTAssertFalse(Triage.raisedByAnswers(analysis: analysis, floor: .watch))
    }

    func testBodyScoreOnlyForDogsAndCats() {
        XCTAssertEqual(BodyCondition(score: 5, summary: "").valid(for: .cat), 5)
        XCTAssertEqual(BodyCondition(score: 5, summary: "").valid(for: .rabbit), 0)
        XCTAssertEqual(BodyCondition(score: 12, summary: "").valid(for: .dog), 0)
    }

    func testTrendComparesWithTheEarlierPhoto() {
        XCTAssertEqual(CompareView.trend(from: .today, to: .watch), T("result.trend.better"))
        XCTAssertEqual(CompareView.trend(from: .watch, to: .today), T("result.trend.worse"))
        XCTAssertEqual(CompareView.trend(from: .soon, to: .soon), T("result.trend.same"))
        XCTAssertEqual(CausesView.likelihood("unbekannt"), T("likelihood.possible"))
    }

    // MARK: - Futter

    func testToxinsAreFoundInEveryLanguage() {
        let samples: [(String, String, String)] = [
            ("de", "Schokokekse", "chocolate"), ("de", "Schmerzmittel", "painkiller"), ("de", "Schneckengift", "bait"),
            ("en", "oat cookies with raisins", "grapes"), ("en", "birch sugar", "xylitol"), ("en", "painkiller tablet", "painkiller"),
            ("fr", "Biscuits, raisins secs", "grapes"), ("fr", "soupe à l’oignon", "onion"), ("fr", "antigel", "antifreeze"),
            ("es", "galletas con pasas", "grapes"), ("es", "cebolla frita", "onion"), ("es", "té verde", "caffeine"),
            ("it", "biscotti con uvetta", "grapes"), ("it", "cioccolato fondente", "chocolate"), ("it", "aglio", "onion"),
            ("pt", "bolo com passas", "grapes"), ("pt", "alho", "onion"), ("pt", "álcool", "alcohol"),
            ("nl", "soep met prei", "onion"), ("nl", "drop met xylitol", "xylitol"), ("nl", "ui", "onion"),
            ("pl", "ciastka z rodzynkami", "grapes"), ("pl", "por", "onion"), ("pl", "gorzka czekolada", "chocolate")
        ]
        for (language, text, id) in samples {
            let found = FoodSafety.matches(in: [text], species: .dog, language: language).map(\.id)
            XCTAssertTrue(found.contains(id), "\(language): \(text) -> \(found)")
        }
        XCTAssertTrue(FoodSafety.matches(in: ["por favor, arroz con pollo"], species: .dog, language: "es").isEmpty)
        XCTAssertTrue(FoodSafety.matches(in: ["looks good, chicken and rice"], species: .dog, language: "en").isEmpty)
    }

    func testNamedDangerIsNeverFine() throws {
        let json = #"{"is_readable": true, "product": "Snack", "item_type": "human_food", "ingredients_read": ["Salz"], "dangers": [{"ingredient": "Salz", "why": "", "urgency": "quatsch"}], "verdict": "fine", "summary": "", "note": ""}"#
        let result = try JSONDecoder().decode(FoodCheckResult.self, from: Data(json.utf8))
        let verdict = FoodVerdict.make(result: result, typed: "", species: .dog)
        XCTAssertEqual(verdict.level, .caution)
        XCTAssertEqual(verdict.adviceKey, "today", "unbekannte Stufe gilt als heute")
    }

    func testAdviceAfterEating() {
        XCTAssertEqual(FoodVerdict(level: .fine, urgency: nil, listHits: []).adviceKey, "watch")
        XCTAssertEqual(FoodVerdict(level: .unclear, urgency: nil, listHits: []).adviceKey, "unclear")
        XCTAssertEqual(FoodVerdict(level: .dangerous, urgency: .emergency, listHits: []).adviceKey, "emergency")
        XCTAssertEqual(FoodVerdict(level: .fine, urgency: .today, listHits: []).adviceKey, "today")
    }

    // MARK: - Monatsblick, Erinnerungen, Eingaben

    func testMonthlyCheckForFragileAnimals() {
        let now = Date()
        let entry = CheckIn(date: now, appetite: "less", drinking: "normal", energy: "calmer", weightKg: 0)
        XCTAssertEqual(MonthlyCheck.findings([entry], fragile: true), ["checkin.find.fragile"])
        XCTAssertEqual(MonthlyCheck.findings([entry]), ["checkin.find.both"])
        XCTAssertEqual(MonthlyCheck.nextDue([entry], petCreated: now), now.addingTimeInterval(MonthlyCheck.interval))
    }

    func testAnsweringTwiceIsNotTwoMonths() {
        let now = Date()
        let first = CheckIn(date: now, appetite: "less", drinking: "normal", energy: "normal", weightKg: 10)
        let again = CheckIn(date: now.addingTimeInterval(3600), appetite: "less", drinking: "normal", energy: "normal", weightKg: 0)
        let sameDay = MonthlyCheck.adding(again, to: [first])
        XCTAssertEqual(sameDay.count, 1)
        XCTAssertEqual(sameDay.first?.weightKg, 10)
        XCTAssertTrue(MonthlyCheck.findings(sameDay).isEmpty)
        let nextMonth = CheckIn(date: now.addingTimeInterval(30 * 86_400), appetite: "less", drinking: "normal", energy: "normal", weightKg: 0)
        XCTAssertEqual(MonthlyCheck.findings(MonthlyCheck.adding(nextMonth, to: sameDay)), ["checkin.find.appetite"])
    }

    func testReminderPlan() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 12)))
        let day: TimeInterval = 86_400
        let pet = CareReminders.PetFacts(id: UUID(), name: "Bello", nextCheckup: now.addingTimeInterval(10 * day), nextMonthly: now.addingTimeInterval(5 * day))
        let open = CareReminders.FollowUp(id: UUID(), petName: "Bello", place: "Ohr", date: now.addingTimeInterval(3 * day))
        let past = CareReminders.FollowUp(id: UUID(), petName: "Bello", place: "Auge", date: now.addingTimeInterval(-3 * day))
        let all = CareReminders.plan(pets: [pet], followUps: [open, past], checkup: true, monthly: true, now: now, calendar: calendar)
        XCTAssertEqual(all.map(\.id), ["pfote.followup.\(open.id.uuidString)", "pfote.monthly.\(pet.id.uuidString)", "pfote.checkup.\(pet.id.uuidString)"])
        let first = try XCTUnwrap(all.first)
        XCTAssertEqual(calendar.component(.hour, from: first.date), 18)
        XCTAssertTrue(all.allSatisfy { $0.body.contains("Bello") })
        XCTAssertTrue(CareReminders.plan(pets: [pet], followUps: [], checkup: false, monthly: false, now: now, calendar: calendar).isEmpty)
    }

    func testPhoneNumbers() {
        XCTAssertEqual(Contact.clean("+49 (0) 221 / 123-45"), "+4922112345")
        XCTAssertEqual(Contact.clean(" 0221 123 45 "), "022112345")
        XCTAssertEqual(Contact.phoneURL("0221 12345")?.absoluteString, "tel:022112345")
        XCTAssertNil(Contact.phoneURL("Praxis"))
        XCTAssertNil(Contact.phoneURL("12"))
    }

    func testWeightInput() {
        XCTAssertEqual(Weight.parse("12,5"), 12.5)
        XCTAssertEqual(Weight.parse(" 4.2 kg "), 4.2)
        XCTAssertEqual(Weight.parse("0,04"), 0.04, "Hamster und Wellensittich wiegen nur ein paar Gramm")
        XCTAssertEqual(Weight.plain(0.04), "0.040")
        XCTAssertEqual(Weight.plain(12.5), "12.5")
        inLanguage("de") {
            XCTAssertEqual(Weight.text(0.04), "0,04")
            XCTAssertEqual(Weight.text(12), "12")
        }
        for text in ["", "0", "-3", "999", "viel", "nan"] { XCTAssertNil(Weight.parse(text), text) }
    }

    func testSetupNeverAddsAPetTwice() {
        XCTAssertTrue(PetSetup.addsPet(name: "", species: .dog, existing: []))
        XCTAssertFalse(PetSetup.addsPet(name: "Bello", species: .dog, existing: [("Bello", .dog)]))
        XCTAssertFalse(PetSetup.addsPet(name: "", species: .cat, existing: [("Bello", .dog)]))
        XCTAssertTrue(PetSetup.addsPet(name: "Mia", species: .cat, existing: [("Bello", .dog)]))
    }

    // MARK: - Bericht für die Praxis

    func testReportPagesNeverCutABlock() {
        XCTAssertEqual(PetReportPDF.paginate(heights: [40, 40, 40], room: 100, gap: 10), [[0, 1], [2]])
        XCTAssertEqual(PetReportPDF.paginate(heights: [300, 20], room: 100, gap: 10), [[0], [1]], "zu hohe Blöcke stehen allein")
        XCTAssertTrue(PetReportPDF.paginate(heights: [], room: 100, gap: 10).isEmpty)
    }

    func testReportNamesWhatThePracticeNeeds() throws {
        let pet = Pet(name: "Bello", species: .dog, ageGroup: .adult)
        pet.weightKg = 12.5
        pet.conditions = "Allergie"
        let entry = try check(.ear, .soon)
        entry.sideRaw = "right"
        entry.flagsRaw = "bleeding"
        entry.note = "Tropfen bekommen"
        let text = Triage.vetReport(pet: pet, checks: [entry])
        for part in ["Bello", "Allergie", T("side.right"), T("flag.bleeding"), "Tropfen bekommen", T("report.footer")] {
            XCTAssertTrue(text.contains(part), part)
        }
    }
}
