import Foundation
import Observation
import UserNotifications
import PhotoCore

/// Persönlicher 12-Wochen-Plan aus dem Fragebogen. Wird nur auf dem iPhone gespeichert.
struct BodyPlan: Codable, Equatable {
    enum Goal: String, Codable { case muscle, recomp, defined, health }
    enum Sex: String, Codable { case male, female, other }

    static let blockWeeks = 12
    /// Der Kern rechnet nur mit dem Jahr. Erst im Jahr nach dem 18. Geburtstag ist sicher, dass niemand noch 17 ist
    /// (Körperfotos: im Zweifel strenger).
    static let minimumYears = 19

    var goal: Goal
    var sex: Sex
    var age: Int
    var heightCm: Double
    var weightKg: Double
    var experience: String
    /// Im Profil gewählt (früher im Fragebogen), sonst die Vorgabe; geplant wird mit `trainingDays` und `rhythmWeeks`.
    private var chosenTrainingDays: Int
    private var chosenRhythmWeeks: Int
    var focusWish: [String]
    var hideBodyFat: Bool
    /// Angabe "oft unzufrieden", "kämpfe damit" oder "möchte ich nicht sagen": behutsamer Ton und Hilfe-Hinweis.
    var wellbeingCaution: Bool
    var startDate: Date
    /// Fehlt in Plänen aus früheren Fassungen; dann zählt `age` ab dem Start des Plans.
    var birthYear: Int?
    /// Schwanger oder vor Kurzem entbunden. Bleibt auf dem iPhone und wird nie gesendet. Fehlt in älteren Plänen.
    var isExpecting: Bool?

    /// Dieselben Namen wie in früheren Fassungen, damit alte Pläne lesbar bleiben.
    private enum CodingKeys: String, CodingKey {
        case goal, sex, age, heightCm, weightKg, experience, focusWish, hideBodyFat, wellbeingCaution, startDate, birthYear, isExpecting
        case chosenTrainingDays = "trainingDays", chosenRhythmWeeks = "rhythmWeeks"
    }

    /// Vorgaben, bis jemand im Profil etwas anderes wählt.
    static let defaultTrainingDays = 3
    static let defaultRhythmWeeks = 2

    /// Höchstens so viele Einheiten und mindestens so viele Wochen Abstand, solange Formwerk nichts bewertet.
    static let gentleTrainingDays = 4
    static let gentleRhythmWeeks = 2

    var trainingDays: Int {
        get { pausesAssessment ? min(chosenTrainingDays, Self.gentleTrainingDays) : chosenTrainingDays }
        set { chosenTrainingDays = newValue }
    }

    var rhythmWeeks: Int {
        get { pausesAssessment ? max(chosenRhythmWeeks, Self.gentleRhythmWeeks) : chosenRhythmWeeks }
        set { chosenRhythmWeeks = newValue }
    }

    /// Wählbar im Profil.
    var trainingChoices: [Int] { Array(1...(pausesAssessment ? Self.gentleTrainingDays : 7)) }
    var rhythmChoices: [Int] { pausesAssessment ? [2, 4] : [1, 2, 4] }

    /// Alter heute (nach Kalenderjahr), nicht das vom Tag des Fragebogens.
    func currentAge(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let thisYear = calendar.component(.year, from: now)
        if let birthYear { return max(18, thisYear - birthYear) }
        return age + max(0, thisYear - calendar.component(.year, from: startDate))
    }

    /// War jemand auf einem Foto von diesem Tag vielleicht noch nicht 18? Gerechnet wie beim Alterstor, im Zweifel strenger.
    func mayBeMinor(on date: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let born = birthYear ?? calendar.component(.year, from: startDate) - age
        return calendar.component(.year, from: date) - born < Self.minimumYears
    }

    /// Zu einem Foto können mehrere Tage gehören: das Datum aus der Datei und das genannte. Einer unter der Grenze genügt.
    func mayBeMinor(onAnyOf dates: [Date], calendar: Calendar = TextLanguage.calendar) -> Bool {
        dates.contains { mayBeMinor(on: $0, calendar: calendar) }
    }

    var bmi: Double {
        let m = heightCm / 100
        return m > 0 ? weightKg / (m * m) : 0
    }

    /// Niedriger BMI: kein Abnehm-Ziel, Hinweis auf ärztliche Begleitung.
    var lowBMI: Bool { bmi > 0 && bmi < 18.5 }

    /// Schwangerschaft, Zeit nach der Geburt und niedriges Gewicht: keine Schätzung, keine Zahlen, keine Veränderung.
    var pausesAssessment: Bool { isExpecting == true || lowBMI }

    /// Vom Nutzer ausgeblendet oder zum Schutz.
    var hidesNumbers: Bool { hideBodyFat || pausesAssessment }

    /// Ziel, nach dem Formwerk wirklich plant. Schwanger oder kurz nach der Geburt: immer „Fit bleiben“.
    /// Bei niedrigem Gewicht, und wenn jemand mit seinem Körperbild kämpft und Zahlen ausblendet, plant die App kein Abnehmen,
    /// auch wenn das im Fragebogen gewählt wurde.
    var effectiveGoal: Goal {
        if isExpecting == true { return .health }
        guard goal == .recomp || goal == .defined else { return goal }
        return lowBMI || (hideBodyFat && wellbeingCaution) ? .health : goal
    }

    /// Unterhalb dieser Körperfett-Schätzung rät die App von weiterem Definieren ab.
    var leanFloor: Double {
        switch sex {
        case .male: return 10
        case .female: return 18
        case .other: return 14
        }
    }

    /// Eiweiß-Empfehlung für Krafttraining (allgemeine Orientierung, 1,6–2,0 g je kg).
    var proteinLow: Double { (weightKg * 1.6 / 5).rounded() * 5 }
    var proteinHigh: Double { (weightKg * 2.0 / 5).rounded() * 5 }

    var blockEnd: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: Self.blockWeeks, to: startDate) ?? startDate
    }

    /// Geplante Check-in-Termine im 12-Wochen-Block (erster Termin = Startbild).
    var checkInDates: [Date] {
        let step = max(rhythmWeeks, 1)
        return stride(from: 0, through: Self.blockWeeks, by: step).compactMap {
            Calendar.current.date(byAdding: .weekOfYear, value: $0, to: startDate)
        }
    }

    /// Welche Termine schon einen Check-in haben (höchstens 3 Tage davor, sonst bis zum nächsten Termin).
    func doneDates(checkIns: [Date], calendar: Calendar = TextLanguage.calendar) -> [Bool] {
        let dates = checkInDates
        return dates.indices.map { index in
            let from = calendar.date(byAdding: .day, value: -3, to: dates[index]) ?? dates[index]
            let until = index + 1 < dates.count ? (calendar.date(byAdding: .day, value: -3, to: dates[index + 1]) ?? dates[index]) : Date.distantFuture
            return checkIns.contains { $0 >= from && $0 < until }
        }
    }

    /// Laufende Woche des Blocks, ab 1.
    func week(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: startDate), to: calendar.startOfDay(for: now)).day ?? 0
        return max(days, 0) / 7 + 1
    }

    /// Die 12 Wochen sind vorbei.
    func isOver(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        calendar.startOfDay(for: now) >= calendar.startOfDay(for: blockEnd)
    }

    /// Anteil der 12 Wochen, der hinter uns liegt (0 bis 1).
    func share(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Double {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: startDate), to: calendar.startOfDay(for: now)).day ?? 0
        return min(max(Double(days) / Double(Self.blockWeeks * 7), 0), 1)
    }

    /// Neuer 12-Wochen-Block ab heute, mit denselben Angaben.
    func nextBlock(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> BodyPlan {
        var plan = self
        plan.age = currentAge(now: now, calendar: calendar)
        plan.startDate = now
        return plan
    }

    /// Nächster Check-in: Rhythmus ab dem letzten Check-in, sonst sofort.
    func nextCheckIn(after last: Date?) -> Date {
        guard let last else { return startDate }
        return Calendar.current.date(byAdding: .day, value: rhythmWeeks * 7, to: last) ?? last
    }

    /// Schutz: Bei Hinweisen auf Untergewicht oder sehr wenig Körperfett kein weiteres Definieren empfehlen.
    func needsCare(bodyFat: BodyFatRange?) -> Bool {
        if lowBMI { return true }
        guard let bodyFat, bodyFat.high > 0 else { return false }
        return bodyFat.mid < leanFloor
    }

    static func make(from answers: OnboardingAnswers, now: Date = .now) -> BodyPlan {
        let goal = Goal(rawValue: answers["goal"] ?? "") ?? .recomp
        let sex = Sex(rawValue: answers["sex"] ?? "") ?? .other
        let year = answers.int("birthYear") ?? TextLanguage.calendar.component(.year, from: now) - 25
        let feel = answers["bodyFeel"] ?? "good"
        let rhythm = answers.int("rhythm") ?? defaultRhythmWeeks
        var plan = BodyPlan(
            goal: goal,
            sex: sex,
            age: max(18, AgeGate.age(birthYear: year, now: now)),
            heightCm: answers.double("height") ?? 175,
            weightKg: answers.double("weight") ?? 75,
            experience: answers["experience"] ?? "beginner",
            chosenTrainingDays: min(max(answers.int("trainingDays") ?? defaultTrainingDays, 1), 7),
            chosenRhythmWeeks: [1, 2, 4].contains(rhythm) ? rhythm : defaultRhythmWeeks,
            focusWish: answers.list("focusWish"),
            hideBodyFat: feel == "struggle" || answers["numbers"] == "hide",
            wellbeingCaution: feel != "good",
            startDate: now,
            birthYear: year
        )
        plan.isExpecting = sex != .male && answers["expecting"] == "yes"
        return plan
    }

    /// Plan aus gesicherten Antworten, z. B. nach dem Umzug auf ein neues iPhone. `nil`, wenn eine Angabe für den Schutz fehlt:
    /// Dann fragt die App neu, statt etwas anzunehmen.
    static func restored(from answers: OnboardingAnswers, now: Date = .now) -> BodyPlan? {
        guard let sex = answers["sex"].flatMap(Sex.init(rawValue:)), let year = answers.int("birthYear"),
              AgeGate.isOldEnough(birthYear: year, minimumAge: minimumYears, now: now),
              answers.double("height") != nil, answers.double("weight") != nil, let feel = answers["bodyFeel"] else { return nil }
        if sex != .male, answers["expecting"] == nil { return nil }
        if feel != "struggle", answers["numbers"] == nil { return nil }
        return make(from: answers, now: now)
    }

    /// Schreibt spätere Änderungen aus dem Profil in die Antworten: So überstehen sie Sicherung und erneuten Fragebogen.
    func written(into answers: OnboardingAnswers) -> OnboardingAnswers {
        var result = answers
        // Was nie beantwortet wurde, bleibt offen: Ein angenommener Wert sähe sonst wie eine Antwort aus.
        if let isExpecting, sex != .male, isExpecting || answers["expecting"] != nil { result["expecting"] = isExpecting ? "yes" : "no" }
        if let old = answers.double("weight"), old != weightKg { result["weight"] = String(weightKg) }
        if hideBodyFat || answers["numbers"] != nil { result["numbers"] = hideBodyFat ? "hide" : "show" }
        // Diese drei stehen nur noch im Profil: Ein neuer Fragebogen setzt sie nicht zurück.
        if (answers.int("trainingDays") ?? Self.defaultTrainingDays) != chosenTrainingDays { result["trainingDays"] = String(chosenTrainingDays) }
        if (answers.int("rhythm") ?? Self.defaultRhythmWeeks) != chosenRhythmWeeks { result["rhythm"] = String(chosenRhythmWeeks) }
        if answers.list("focusWish") != focusWish { result["focusWish"] = focusWish.isEmpty ? nil : focusWish.joined(separator: ",") }
        return result
    }

    /// Pläne aus früheren Fassungen kennen die Frage nach einer Schwangerschaft nicht.
    var lacksAnswers: Bool { isExpecting == nil && sex != .male }
}

/// Schutz: eine Entscheidung für alle Seiten, damit der Hinweis nirgends fehlt.
struct Care: Equatable {
    let text: String
    /// Zusätzlich keine Auswertung durch die KI (Schwangerschaft, nach der Geburt, niedriges Gewicht).
    /// Zahlen und Veränderungen bleiben bei jedem Hinweis weg.
    let pauses: Bool

    /// Ohne Plan kennt Formwerk keine Angabe zum Schutz: Bis er wieder da ist, gilt der strengste.
    /// - Parameter analysis: letzte Auswertung. Auffällig wenig Körperfett oder ein Hinweis der KI: Zahlen und Veränderungen bleiben weg.
    static func needed(plan: BodyPlan?, analysis: PhysiqueAnalysis?) -> Care? {
        guard let plan else { return Care(text: T("care.missing"), pauses: true) }
        if plan.isExpecting == true { return Care(text: T("care.expecting"), pauses: true) }
        if plan.lowBMI { return Care(text: T("care.lowbmi"), pauses: true) }
        if analysis?.wellbeingFlag == true || plan.needsCare(bodyFat: analysis?.bodyFat) { return Care(text: T("care.home"), pauses: false) }
        return nil
    }

    /// Wird dieser Mensch zurzeit ausgewertet? Sonst verkauft die App kein Abo, denn es brächte ihm nichts.
    static func allowsAssessment(plan: BodyPlan?) -> Bool { needed(plan: plan, analysis: nil)?.pauses != true }

    static func needed(plan: BodyPlan?, checkIns: [CheckIn]) -> Care? {
        needed(plan: plan, analysis: checkIns.filter { $0.analysisData != nil }.max { $0.date < $1.date }?.analysis)
    }
}

extension BodyPlan.Goal {
    var title: String {
        switch self {
        case .muscle: return T("q.goal.muscle")
        case .recomp: return T("q.goal.recomp")
        case .defined: return T("q.goal.defined")
        case .health: return T("q.goal.health")
        }
    }

    /// Ziel in einfachen englischen Worten für die KI.
    var promptText: String {
        switch self {
        case .muscle: return "build muscle"
        case .recomp: return "lose some fat and build muscle"
        case .defined: return "moderate definition, not extreme leanness"
        case .health: return "general fitness and health"
        }
    }
}

/// Lädt und speichert den Plan.
@MainActor
@Observable
final class PlanStore {
    private static let key = "formwerk.plan"
    /// Steigt nach „Alle Daten löschen“: Der Fragebogen beginnt dann wirklich leer.
    private(set) var resets = 0
    var plan: BodyPlan? {
        didSet {
            save()
            guard let plan else { return }
            // Änderungen im Profil gehören auch in die Antworten: Sie kommen mit der iPhone-Sicherung zurück, der Plan nicht immer.
            let answers = loadAnswers()
            guard !answers.values.isEmpty else { return }
            let updated = plan.written(into: answers)
            if updated != answers { saveAnswers(updated) }
        }
    }

    /// Fragebogen fertig, aber es fehlt eine Angabe für den Schutz: Er wird noch einmal gezeigt.
    var needsQuestions: Bool { plan?.lacksAnswers ?? true }

    /// Gewicht, Geburtsjahr und Körperbild liegen im geschützten Ordner des Verlaufs, nicht in den App-Einstellungen:
    /// Die wären immer in der iPhone-Sicherung.
    @ObservationIgnored private let file: URL
    @ObservationIgnored private let defaults: UserDefaults

    @ObservationIgnored private let loadAnswers: () -> OnboardingAnswers
    @ObservationIgnored private let saveAnswers: (OnboardingAnswers) -> Void

    /// - Parameter isSetUp: Der Fragebogen ist laut Einstellungen schon fertig. Fehlt dann der Plan, kam er nicht aus der Sicherung mit.
    init(folder: URL = PhotoVault.storeFolder, defaults: UserDefaults = .standard, isSetUp: Bool = false,
         loadAnswers: @escaping () -> OnboardingAnswers = OnboardingStore.load,
         saveAnswers: @escaping (OnboardingAnswers) -> Void = OnboardingStore.save) {
        file = folder.appendingPathComponent("Plan.json")
        self.defaults = defaults
        self.loadAnswers = loadAnswers
        self.saveAnswers = saveAnswers
        if let data = try? Data(contentsOf: file) {
            plan = try? JSONDecoder().decode(BodyPlan.self, from: data)
        } else if let data = defaults.data(forKey: Self.key) {
            // Frühere Fassungen: einmal umziehen.
            plan = try? JSONDecoder().decode(BodyPlan.self, from: data)
            save()
        }
        if plan == nil, isSetUp, let restored = BodyPlan.restored(from: loadAnswers()) {
            plan = restored
            save()
        }
    }

    /// Nächste 12 Wochen mit denselben Angaben. Check-ins und Verlauf bleiben.
    func startNextBlock(now: Date = .now) {
        plan = plan?.nextBlock(now: now)
    }

    func reset() {
        plan = nil
        resets += 1
    }

    /// Fragebogen noch einmal zeigen, mit den Antworten von heute als Vorauswahl (auch den im Profil geänderten).
    func askAgain() {
        let answers = loadAnswers()
        OnboardingStore.reset()
        saveAnswers(plan?.written(into: answers) ?? answers)
        resets += 1
    }

    private func save() {
        guard let plan, let data = try? JSONEncoder().encode(plan) else {
            try? FileManager.default.removeItem(at: file)
            defaults.removeObject(forKey: Self.key)
            return
        }
        do {
            try PhotoVault.prepare(file.deletingLastPathComponent(), protection: .completeUnlessOpen)
            try data.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            defaults.removeObject(forKey: Self.key)
        } catch {
            // Voller Speicher: lieber in den Einstellungen als verloren.
            defaults.set(data, forKey: Self.key)
        }
    }
}

/// Erinnerung an den nächsten Check-in, passend zum gewählten Rhythmus (1, 2 oder 4 Wochen).
/// Eine einzige Mitteilung am Termin um 9 Uhr; nach jedem Check-in wird sie neu gesetzt.
enum CheckInReminder {
    /// Schon zugestellte Mitteilungen aus der Mitteilungszentrale nehmen (nach „Alle Daten löschen“).
    static func clearDelivered() { UNUserNotificationCenter.current().removeAllDeliveredNotifications() }

    static let id = "formwerk.checkin"
    static let storageKey = "formwerk.reminders.checkin"

    static var isOn: Bool { UserDefaults.standard.bool(forKey: storageKey) }

    /// Termin der Mitteilung: Tag des nächsten Check-ins, 9 Uhr; ist der vorbei, das nächste Mal 9 Uhr.
    static func date(plan: BodyPlan, last: Date?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
        func nine(_ day: Date) -> Date { calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day }
        let planned = nine(plan.nextCheckIn(after: last))
        if planned > now { return planned }
        let today = nine(now)
        return today > now ? today : nine(calendar.date(byAdding: .day, value: 1, to: now) ?? now)
    }

    /// Für welchen Termin schon eine Mitteilung gesetzt wurde und wann sie kommt.
    struct Planned: Codable, Equatable {
        var due: Date
        var at: Date
    }

    static let plannedKey = "formwerk.reminders.planned"

    /// Je Termin genau eine Mitteilung: Ein neuer Start der App verschiebt sie nicht, und nach der Zustellung kommt keine zweite.
    /// `nil` = für diesen Termin wurde schon erinnert.
    static func next(plan: BodyPlan, last: Date?, planned: Planned?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Planned? {
        let due = calendar.startOfDay(for: plan.nextCheckIn(after: last))
        if let planned, planned.due == due { return planned.at > now ? planned : nil }
        return Planned(due: due, at: date(plan: plan, last: last, now: now, calendar: calendar))
    }

    private static var planned: Planned? {
        get { UserDefaults.standard.data(forKey: plannedKey).flatMap { try? JSONDecoder().decode(Planned.self, from: $0) } }
        set { UserDefaults.standard.set(newValue.flatMap { try? JSONEncoder().encode($0) }, forKey: plannedKey) }
    }

    /// Setzt die Mitteilung neu, wenn Erinnerungen an sind. Gibt `false` zurück, wenn der Nutzer Mitteilungen verbietet.
    /// - Parameter asks: `false` = nicht nach der Erlaubnis fragen (z. B. beim Start der App).
    @MainActor @discardableResult
    static func reschedule(plan: BodyPlan?, last: Date?, asks: Bool = true) async -> Bool {
        Reminders.cancel([id])
        guard isOn, let plan else {
            planned = nil
            return true
        }
        let allowed = asks ? await Reminders.requestPermission() : await Reminders.isAuthorized()
        guard allowed else {
            planned = nil
            return false
        }
        guard let upcoming = next(plan: plan, last: last, planned: planned) else { return true }
        planned = upcoming
        await Reminders.scheduleOnce(id: id, at: upcoming.at, title: "Formwerk", body: T("rem.checkin"))
        return true
    }

    /// Wann iOS die Mitteilung wirklich zeigt. `nil` = es ist keine geplant.
    static func scheduledDate() async -> Date? {
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()
        let trigger = pending.first { $0.identifier == id }?.trigger as? UNCalendarNotificationTrigger
        return trigger?.nextTriggerDate()
    }
}

/// Erinnerung ans Training um 18 Uhr, an so vielen Tagen der Woche, wie der Plan vorsieht.
enum TrainingReminder {
    /// Frühere Fassungen erinnerten täglich unter dieser Kennung.
    static let id = "formwerk.training"
    static let storageKey = "formwerk.reminders.training"
    static let hour = 18
    static var isOn: Bool { UserDefaults.standard.bool(forKey: storageKey) }
    static var allIDs: [String] { [id] + (1...7).map { "\(id).\($0)" } }

    /// Wochentage (1 = Sonntag), mit Pausen verteilt.
    static func weekdays(for count: Int) -> [Int] {
        switch count {
        case ...1: return [2]
        case 2: return [2, 5]
        case 3: return [2, 4, 6]
        case 4: return [2, 3, 5, 6]
        case 5: return [2, 3, 4, 5, 6]
        case 6: return [2, 3, 4, 5, 6, 7]
        default: return [2, 3, 4, 5, 6, 7, 1]
        }
    }

    /// „Mo, Mi, Fr“ in der gewählten Sprache.
    static func dayNames(for count: Int, locale: Locale = FormLanguage.locale) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        let names = calendar.shortStandaloneWeekdaySymbols
        return weekdays(for: count).map { names[$0 - 1] }.joined(separator: ", ")
    }

    @MainActor @discardableResult
    static func reschedule(plan: BodyPlan?, asks: Bool = true) async -> Bool {
        Reminders.cancel(allIDs)
        guard isOn, let plan else { return true }
        let allowed = asks ? await Reminders.requestPermission() : await Reminders.isAuthorized()
        guard allowed else { return false }
        for day in weekdays(for: plan.trainingDays) {
            await Reminders.scheduleWeekly(id: "\(id).\(day)", weekday: day, hour: hour, title: "Formwerk", body: T("rem.training"))
        }
        return true
    }
}

/// Reine Rechenlogik rund um Check-ins (testbar ohne Ansichten).
enum CheckInMath {
    /// Veränderung je Bereich zwischen zwei Check-ins (nur Bereiche, die beide Male sichtbar waren).
    static func regionDeltas(from before: PhysiqueAnalysis, to after: PhysiqueAnalysis) -> [RegionDelta] {
        after.visibleRegions.compactMap { rating in
            guard let old = before.visibleRegions.first(where: { $0.region == rating.region }) else { return nil }
            return RegionDelta(region: rating.region, before: old.score, after: rating.score)
        }
    }

    /// Tage bis zum nächsten Check-in (negativ = überfällig).
    static func daysUntil(_ date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day ?? 0
    }

    /// Ein neuer Check-in so kurz nach dem letzten zeigt kaum Veränderung.
    static func isTooSoon(last: Date?, now: Date = .now) -> Bool {
        guard let last else { return false }
        return now.timeIntervalSince(last) < 3 * 24 * 3600
    }
}

extension CheckInMath {
    /// Sind beide Fotos gleich genug aufgenommen? Nur dann nennt die App eine Entwicklung von Muskeln oder Körperfett.
    static func areComparable(_ before: BodyOutline?, _ after: BodyOutline?) -> Bool {
        OutlineComparison(before: before, after: after).isComparable
    }

    /// Ein Satz, was sich verändert hat. Nennt nur Stufen, keine Noten.
    static func summary(of deltas: [RegionDelta]) -> String? {
        guard !deltas.isEmpty else { return nil }
        func names(_ trend: Trend) -> String {
            deltas.filter { Trend(before: $0.before, after: $0.after) == trend }.map { BodyRegion.title(for: $0.region) }.joined(separator: ", ")
        }
        let up = names(.up), down = names(.down)
        if up.isEmpty, down.isEmpty { return T("compare.sum.same") }
        var parts: [String] = []
        if !up.isEmpty { parts.append(T("compare.sum.up", up)) }
        if !down.isEmpty { parts.append(T("compare.sum.down", down)) }
        return parts.joined(separator: " ")
    }

    /// Gewicht aus Check-ins und Einträgen von Hand, nach Datum.
    static func weights(checkIns: [CheckIn], measures: [BodyMeasure]) -> [(date: Date, kg: Double)] {
        let fromCheckIns = checkIns.filter { $0.weightKg > 0 }.map { (date: $0.date, kg: $0.weightKg) }
        let fromHand = measures.filter { $0.weightKg > 0 }.map { (date: $0.date, kg: $0.weightKg) }
        return (fromCheckIns + fromHand).sorted { $0.date < $1.date }
    }
}

struct RegionDelta: Identifiable, Equatable {
    var id: String { region }
    let region: String
    let before: Double
    let after: Double
}
