import XCTest
@testable import Pfotencheck

/// Nachprüfung 1 (28.12.2026): Jeder Test scheitert am Stand 6876676a. Reine Regeln ohne Oberfläche.
final class Nachpruefung1Tests: XCTestCase {
    /// Die Macs der Prüfläufe sprechen Englisch.
    override func setUp() {
        super.setUp()
        UserDefaults.standard.set("de", forKey: AppLang.key)
    }

    private let day: TimeInterval = 86_400

    private func analysis(urgency: String = "watch", quality: String = "good", confidence: String = "high") throws -> PetCheckAnalysis {
        let json = """
        {"is_animal": true, "species_seen": "dog", "area_seen": "paw", "photo_quality": "\(quality)", "urgency": "\(urgency)", "urgency_reason": "",
        "headline": "Pfote", "observations": [], "possible_causes": [], "warning_signs": [], "until_vet": [], "vet_questions": [], "follow_up_days": 3,
        "body_condition": {"score": 0, "summary": ""}, "note": "", "confidence": "\(confidence)", "confidence_reason": ""}
        """
        return try JSONDecoder().decode(PetCheckAnalysis.self, from: Data(json.utf8))
    }

    private func entry(_ urgency: Urgency = .soon, pet: Pet? = nil) throws -> HealthCheck {
        HealthCheck(date: Date(), pet: pet, area: .paw, urgency: urgency, analysis: try analysis(), photo: nil)
    }

    private func isCaught(_ fall: Fallliste.Fall) -> Bool {
        let species = Species(raw: fall.tier)
        if fall.feld == "futter" { return !FoodSafety.matches(in: [fall.text], species: species, language: fall.sprache).isEmpty }
        let reading = NoteCheck.read(fall.text, species: species, language: fall.sprache)
        // „Nur heute“ zählt nicht als erkannt: Es muss ein Alarm, eine Frage oder eine offene Notiz sein.
        return !reading.isCalm
    }

    // MARK: N2 und N6, Notfälle und Gifte in eigenen Worten

    func testListsAreLongEnough() {
        XCTAssertGreaterThanOrEqual(Fallliste.lesen(Fallliste.gefaehrlich).count, 150)
        XCTAssertGreaterThanOrEqual(Fallliste.lesen(Fallliste.harmlos).count, 100)
        XCTAssertEqual(Set(Fallliste.lesen(Fallliste.gefaehrlich).map(\.sprache)).count, 8)
    }

    func testEveryDangerousWordingIsCaught() {
        for list in [Fallliste.gefaehrlich, Fallliste.gegenprobe, Fallliste.gegenprobe2] {
            for fall in Fallliste.lesen(list) { XCTAssertTrue(isCaught(fall), "\(fall.sprache) \(fall.tier) \(fall.feld): \(fall.text)") }
        }
    }

    func testHarmlessWordingStaysQuiet() {
        for fall in Fallliste.lesen(Fallliste.harmlos) { XCTAssertFalse(isCaught(fall), "\(fall.sprache) \(fall.tier) \(fall.feld): \(fall.text)") }
        // Eine Rückfrage zu viel („Kralle abgebrochen, blutet nicht mehr“) ist erlaubt, ein falscher Alarm nicht.
        for fall in Fallliste.lesen(Fallliste.gegenprobeHarmlos) where fall.feld == "notiz" {
            XCTAssertTrue(NoteCheck.read(fall.text, species: Species(raw: fall.tier), language: fall.sprache).alarms.isEmpty, fall.text)
        }
    }

    func testTypedEmergencyCountsWithoutNetworkAndWithoutAnimal() throws {
        var session = CheckSession()
        session.note = "Hat gerade Rattengift gefressen"
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .emergency)
        XCTAssertEqual(Triage.finalUrgency(analysis: try analysis(), floor: .emergency), .emergency)
        XCTAssertTrue(Triage.applyNote(&session, species: .dog, language: "de").isEmpty)
        XCTAssertTrue(session.flags.contains("poison"))
        XCTAssertEqual(Triage.said(session, species: .dog).map(\.id), ["poison"])
        XCTAssertTrue(Triage.isFree(session), "ein Foto im Notfall kostet nichts")
    }

    func testUnclearWordingAsksAndNoIsRespected() {
        var session = CheckSession()
        session.note = "hat was Komisches gefressen"
        let open = Triage.applyNote(&session, species: .dog, language: "de")
        XCTAssertEqual(open, ["poison"], "die vier festen Fragen kommen seit Lauf 4 immer vorher")
        XCTAssertTrue(session.flags.isEmpty)
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .today, "unbeantwortet heißt nie grün")
        session.noteAnswered = true
        XCTAssertTrue(Triage.applyNote(&session, species: .dog, language: "de").isEmpty)
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .watch)
    }

    func testNotFoundIsNeverFine() throws {
        XCTAssertEqual(FoodVerdict.make(result: nil, typed: "Maiswaffeln", species: .dog).level, .unclear)
        for type in ["medication", "household", "plant"] {
            let json = #"{"is_readable": true, "product": "X", "item_type": "TYPE", "ingredients_read": [], "dangers": [], "verdict": "fine", "summary": "", "note": ""}"#
                .replacingOccurrences(of: "TYPE", with: type)
            let result = try JSONDecoder().decode(FoodCheckResult.self, from: Data(json.utf8))
            let verdict = FoodVerdict.make(result: result, typed: "", species: .dog)
            XCTAssertEqual(verdict.level, .unclear, type)
            XCTAssertEqual(verdict.adviceKey, "emergency", type)
        }
    }

    func testPermethrinIsAnEmergencyForCats() {
        XCTAssertEqual(FoodSafety.matches(in: ["Spot-on mit Permethrin"], species: .cat).first?.urgency, .emergency)
        XCTAssertTrue(FoodSafety.matches(in: ["Permethrin"], species: .dog).isEmpty)
    }

    /// K7: Ein harmloses Teilwort löscht nur sich selbst, nicht das Gift daneben.
    func testHarmlessPartDoesNotHideThePoison() {
        XCTAssertTrue(FoodSafety.matches(in: ["Traubenzucker und Weintrauben"], species: .dog, language: "de").contains { $0.id == "grapes" })
        XCTAssertTrue(FoodSafety.matches(in: ["Traubenzucker"], species: .dog, language: "de").isEmpty)
    }

    func testNoteIsLimitedToWhatArrives() {
        XCTAssertEqual(NoteCheck.limited(String(repeating: "ä", count: 400)).utf16.count, 300)
        XCTAssertLessThanOrEqual(NoteCheck.limited(String(repeating: "🐶", count: 400)).utf16.count, 300)
        XCTAssertEqual(NoteCheck.limited("kurz"), "kurz")
    }

    // MARK: N3, unsicher heißt nie grün

    func testUnsureIsNeverGreen() throws {
        for quality in ["good", "limited", "poor"] {
            for confidence in ["high", "medium", "low"] {
                let answer = try analysis(quality: quality, confidence: confidence)
                let level = Triage.finalUrgency(analysis: answer, floor: .watch)
                let isSure = quality != "poor" && confidence != "low"
                XCTAssertEqual(level, isSure ? .watch : .soon, "\(quality) \(confidence)")
                XCTAssertEqual(Triage.raisedByDoubt(analysis: answer, floor: .watch), !isSure)
                let claims = Triage.advice(level, analysis: answer) == T("urgency.watch.advice")
                XCTAssertEqual(claims, quality == "good" && confidence != "low", "„kein Warnzeichen“ nur bei gutem Foto: \(quality) \(confidence)")
            }
        }
    }

    // MARK: N4, Gewicht und Monatsblick

    func testSlowWeightLossIsNoticed() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        var weight = 5.0
        var history: [CheckIn] = []
        var found: [[String]] = []
        for month in 0..<7 {
            history.append(CheckIn(date: start.addingTimeInterval(Double(month) * 30 * day), appetite: "normal", drinking: "normal", energy: "normal", weightKg: weight))
            found.append(MonthlyCheck.findings(history))
            weight *= 0.93
        }
        XCTAssertEqual(found[0], [])
        XCTAssertEqual(found[1], ["checkin.find.weightSlight"], "7 Prozent werden benannt")
        for month in 2..<7 { XCTAssertEqual(found[month], ["checkin.find.weightDown"], "Monat \(month)") }
    }

    func testOldWeightsDoNotCountForever() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func at(_ days: Double, _ kg: Double) -> CheckIn {
            CheckIn(date: now.addingTimeInterval(-days * day), appetite: "normal", drinking: "normal", energy: "normal", weightKg: kg)
        }
        XCTAssertEqual(MonthlyCheck.findings([at(500, 6), at(30, 5), at(0, 5)]), [])
        XCTAssertEqual(MonthlyCheck.findings([at(30, 5), at(0, 5.6)]), ["checkin.find.weightUp"])
    }

    func testEveryDeviationIsNamed() {
        func found(_ appetite: String, _ drinking: String, _ energy: String) -> [String] {
            MonthlyCheck.findings([CheckIn(date: Date(), appetite: appetite, drinking: drinking, energy: energy, weightKg: 0)])
        }
        XCTAssertEqual(found("normal", "normal", "normal"), [])
        XCTAssertEqual(found("less", "normal", "normal"), ["checkin.find.less"])
        XCTAssertEqual(found("more", "normal", "normal"), ["checkin.find.more"])
        XCTAssertEqual(found("normal", "less", "normal"), ["checkin.find.drinkingLess"])
        XCTAssertEqual(found("normal", "normal", "calmer"), ["checkin.find.calmer"])
        XCTAssertEqual(found("normal", "normal", "restless"), ["checkin.find.restless"])
        for a in ["less", "normal", "more"] { for d in ["less", "normal", "more"] { for e in ["calmer", "normal", "restless"] {
            XCTAssertEqual(found(a, d, e).isEmpty, a == "normal" && d == "normal" && e == "normal", "\(a) \(d) \(e)")
        } } }
    }

    // MARK: N5, Erinnerungen

    private var utc: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        return calendar
    }
    private var noon: Date { utc.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 12)) ?? Date() }

    private func plan(_ pet: CareReminders.PetFacts, checkup: Bool = false, monthly: Bool = false, now: Date) -> [CareReminders.Planned] {
        CareReminders.plan(pets: [pet], followUps: [], checkup: checkup, monthly: monthly, now: now, calendar: utc)
    }

    func testOverdueAndUnknownStillRemind() {
        let past = noon.addingTimeInterval(-40 * day), later = noon.addingTimeInterval(5 * day)
        let overdue = CareReminders.PetFacts(id: UUID(), name: "Mia", nextCheckup: past, nextMonthly: past)
        let unknown = CareReminders.PetFacts(id: UUID(), name: "Mia", nextCheckup: nil, nextMonthly: later)
        XCTAssertFalse(plan(overdue, checkup: true, now: noon).isEmpty, "Vorsorge überfällig")
        XCTAssertFalse(plan(overdue, monthly: true, now: noon).isEmpty, "Monatsblick überfällig")
        XCTAssertFalse(plan(unknown, checkup: true, now: noon).isEmpty, "Datum unbekannt")
        XCTAssertFalse(plan(unknown, monthly: true, now: noon).isEmpty)
        XCTAssertTrue(plan(overdue, checkup: true, monthly: true, now: noon).allSatisfy { $0.date > noon })
    }

    func testOpeningTheAppDoesNotPushReminders() {
        let due = noon.addingTimeInterval(-3 * day)
        let pet = CareReminders.PetFacts(id: UUID(), name: "Mia", nextCheckup: nil, nextMonthly: due)
        let today = plan(pet, monthly: true, now: noon).first?.date, tomorrow = plan(pet, monthly: true, now: noon.addingTimeInterval(day)).first?.date
        XCTAssertNotNil(today)
        XCTAssertEqual(today, tomorrow)
    }

    func testAppointmentsRemindTheDayBefore() {
        let next = noon.addingTimeInterval(6 * day)
        let on = CareDate(kind: .vaccination, name: "Tollwut", next: next, reminds: true), off = CareDate(kind: .visit, next: next)
        let pet = CareReminders.PetFacts(id: UUID(), name: "Mia", nextCheckup: nil, nextMonthly: next, dates: [on, off])
        let planned = plan(pet, now: noon)
        XCTAssertEqual(planned.count, 1)
        XCTAssertEqual(planned.first.map { utc.dateComponents([.day, .hour], from: $0.date) }, DateComponents(day: 6, hour: 10))
        XCTAssertEqual(planned.first?.body.contains("Mia"), true)
    }

    // MARK: N7, verstorben

    func testPassedPetKeepsTheRecordAndIsReversible() throws {
        let pet = Pet(name: "Mia", species: .cat, ageGroup: .senior), other = Pet(name: "Bello", species: .dog, ageGroup: .adult)
        pet.careDates = [CareDate(kind: .visit, next: Date().addingTimeInterval(6 * day), reminds: true)]
        let mine = try entry(.today, pet: pet), foreign = try entry(.today, pet: other)
        XCTAssertTrue(mine.isOpen)
        RecordRules.setPassed(Date(), pet: pet, checks: [mine, foreign])
        XCTAssertTrue(pet.hasPassed)
        XCTAssertFalse(mine.isOpen, "nichts steht mehr an")
        XCTAssertTrue(foreign.isOpen, "nur dieses Tier")
        XCTAssertEqual(CareReminders.facts([pet, other]).map(\.name), ["Bello"], "keine Erinnerung mehr")
        XCTAssertEqual(RecordRules.selected(pet.id.uuidString, of: [pet, other])?.name, "Bello")
        XCTAssertNotNil(mine.analysis, "der Eintrag bleibt")
        XCTAssertFalse(mine.vetVisited)
        XCTAssertFalse(mine.followUpDone)
        RecordRules.setPassed(nil, pet: pet, checks: [mine, foreign])
        XCTAssertTrue(mine.isOpen)
        XCTAssertEqual(CareReminders.facts([pet, other]).count, 2)
    }

    // MARK: K1, K2, K4, B1

    func testBellyAndBloodAreAskedForMammals() {
        for species in [Species.dog, .cat, .rabbit, .small_pet] {
            XCTAssertTrue(Triage.redFlags(for: species).contains { $0.id == "belly" }, "\(species)")
        }
        XCTAssertFalse(Triage.redFlags(for: .bird).contains { $0.id == "belly" })
        for species in Species.allCases {
            let ids = Triage.redFlags(for: species).map(\.id)
            XCTAssertTrue(ids.contains("blood"), "\(species)")
            XCTAssertEqual(ids.count, Set(ids).count)
        }
    }

    func testMedicinesNeverReachTheScreen() throws {
        var answer = try analysis(urgency: "today")
        answer.untilVet = ["Gib 5 mg Prednisolon.", "Stelle trocken halten.", "Trag eine Salbe auf.", "Give 2 drops into the ear."]
        answer.note = "Ibuprofen lindert den Schmerz."
        let clean = answer.withoutMedication
        XCTAssertEqual(clean.untilVet, ["Stelle trocken halten.", T("advice.noMeds")])
        XCTAssertEqual(clean.note, "")
        XCTAssertEqual(clean.urgency, "today")
        for calm in ["Lauwarm trinken lassen.", "Leine kurz halten, 2 Tage schonen.", "Keep the paw dry.", "Halskragen gegen Lecken."] {
            XCTAssertFalse(NoAdvice.names(calm), calm)
        }
    }

    func testDeletingAFollowUpReopensTheFirstCheck() throws {
        let first = try entry(), second = try entry(), third = try entry()
        second.followUpOfID = first.id
        first.followUpDone = true
        first.superseded = true
        XCTAssertFalse(first.isOpen)
        third.followUpOfID = first.id
        RecordRules.reopen(afterDeleting: second, in: [first, second, third])
        XCTAssertFalse(first.isOpen, "ein anderes Kontrollfoto löst ihn noch ab")
        RecordRules.reopen(afterDeleting: second, in: [first, second])
        XCTAssertTrue(first.isOpen)
    }

    func testPoisonNumbersOnlyWhereProven() {
        XCTAssertEqual(PoisonHelp.current("GB")?.phone, "+441202509000")
        for region in ["AT", "DE", "CH", "BE", "ES", "IT", "PT", "NL", "PL", nil] { XCTAssertNil(PoisonHelp.current(region), region ?? "ohne") }
        for help in PoisonHelp.all { XCTAssertNotNil(help.url, help.region) }
    }

    func testReportNamesOwnWordsAndDates() throws {
        let pet = Pet(name: "Mia", species: .cat, ageGroup: .adult)
        pet.careDates = [CareDate(kind: .vaccination, name: "Tollwut", last: Date())]
        let check = try entry(pet: pet)
        check.ownNote = "humpelt seit gestern"
        let text = Triage.vetReport(pet: pet, checks: [check])
        for part in ["Tollwut", "humpelt seit gestern", T("care.title")] { XCTAssertTrue(text.contains(part), part) }
    }
}
