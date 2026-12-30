import CoreGraphics
import Foundation
import PhotoCore

/// Ein Warnzeichen, bei dem man nicht auf ein Foto wartet, sondern sofort zum Tierarzt fährt.
struct RedFlag: Identifiable, Hashable {
    let id: String
    /// Mit Tierart steht nur da, was zu ihr passt: Teflon-Dämpfe beim Vogel, Flohmittel für Hunde bei der Katze.
    var species: Species?

    var title: String { T("flag.\(textID)") }
    /// Stichwort im Satz, das in der Liste fett steht.
    var key: String { T("flag.key.\(textID == "poison.cat" || textID == "poison.bird" ? id : textID)") }

    private var textID: String {
        switch species {
        case .cat where id == "poison": return id + ".cat"
        case .rabbit where Self.rabbit.contains(id), .small_pet where Self.rabbit.contains(id): return id + ".rabbit"
        case .bird where Self.bird.contains(id): return id + ".bird"
        case .other where id == "birth": return id + ".other"
        default: return id
        }
    }

    private static let rabbit: Set<String> = ["ask_belly", "vomit"]
    private static let bird: Set<String> = ["ask_breath", "ask_event", "ask_belly", "poison", "fracture", "birth"]
}

/// Angaben vor dem Foto (Kurz-Abfrage).
struct CheckSession: Equatable {
    var petID: UUID?
    var area: BodyArea = .skin
    /// Seite, Gegend (Punkt im Feld 320 x 230) und Punkt auf dem Foto des Tiers; alles bleibt auf dem iPhone.
    var side: BodySide?
    var spot: CGPoint?
    var photoSpot: PhotoSpot?
    /// "today", "days", "week"
    var since: String = "days"
    /// "normal", "quiet", "ill"
    var general: String = "normal"
    var flags: Set<String> = []
    /// Eigene Worte vor dem Foto. Werden auf dem iPhone geprüft, bevor sie mit dem Foto verschickt werden.
    var note: String = ""
    /// Dieses Zeichen aus der Notiz trifft nicht zu (Nachfrage mit „Nein“ beantwortet).
    var denied: Set<String> = []
    /// Nachfragen zu Wörtern der Notiz sind alle mit „Nein“ beantwortet, oder es gab keine.
    var noteAnswered = false
    /// Kontrollfoto zu diesem früheren Check.
    var followUpOf: UUID?
}

/// Sicherheitsregeln der App. Sie gelten zusätzlich zur Einschätzung der KI und können sie nur
/// dringender machen, nie harmloser.
enum Triage {
    /// Quellen, Stand 24.12.2026: AVMA „13 animal emergencies that require immediate veterinary consultation and/or care“;
    /// Kaninchen: PDSA „Reduced appetite in a rabbit“ und Rabbit Welfare Association „Recognising emergencies“;
    /// Vögel: MSD Veterinary Manual „Signs of illness in pet birds“. Tierärztliche Durchsicht steht aus.
    static let sourceURL = URL(string: "https://www.avma.org/resources/pet-owners/emergencycare")!

    static func redFlags(for species: Species) -> [RedFlag] {
        var ids = ["breathing", "collapse", "bleeding", "poison", "blood", "eye_injury", "heat", "urine", "fracture", "vomit", "birth"]
        if species == .bird {
            // Ein Vogel presst nicht am Urin, sondern an einem Ei: Dafür gilt der Satz der Frage zum Bauch.
            ids = ids.map { $0 == "urine" ? "ask_belly" : $0 }
        } else {
            // Ein dicker, harter Bauch ist auch bei Katze, Kaninchen und Kleintier ein Notfall (PetMD „Bloat in Rabbits“), nicht nur beim Hund.
            ids.insert("belly", at: 3)
        }
        switch species {
        case .cat:
            ids.insert("cat_food", at: 7)
        case .rabbit, .small_pet:
            ids.insert("rabbit_food", at: 0)
        case .bird:
            ids.insert("bird_fluffed", at: 0)
        case .other:
            ids.insert("other_food", at: 0)
        case .dog:
            break
        }
        return ids.map { RedFlag(id: $0, species: species) }
    }

    /// Vier Ja/Nein-Fragen, bei jedem Check, mit oder ohne Notiz: Atmung und Zahnfleisch; plötzlich viel schlechter; Unfall, verschluckt, überhitzt;
    /// Bauch, Würgen, Pressen, kein Urin (beim Vogel: kein Ei). Ein „Ja“ ist ein Notfall. Nur ein „Nein“ auf alle vier macht ein ruhiges Ergebnis möglich (Quellen: APP.md).
    static let firstQuestions = ["ask_breath", "ask_worse", "ask_event", "ask_belly"]
    /// Steckt in den vier Fragen und steht deshalb nicht noch einmal darunter.
    private static let asked: Set<String> = ["breathing", "collapse", "belly", "heat", "urine", "ask_belly"]

    /// Die übrigen Warnzeichen auf derselben Seite, je Tierart.
    static func questions(for species: Species) -> [RedFlag] { firstQuestions.map { RedFlag(id: $0, species: species) } }
    static func otherSigns(for species: Species) -> [RedFlag] { redFlags(for: species).filter { !asked.contains($0.id) } }

    /// Weitere Zeichen, die nur die Prüfung der Notiz meldet; die Liste zum Ankreuzen bleibt dadurch kurz.
    static let noteFlags = ["accident", "swallowed", "allergy", "gums", "maggots", "black_stool", "discharge", "yellow", "blind", "bruises", "drool", "pupils"]

    /// Was die Notiz für das Ergebnis bedeutet.
    enum NoteState {
        case none
        /// Verstanden: alltäglich, oder die Stufe ist schon „heute“ (Schmerz).
        case calm
        /// Ohne Gefahrenwort, aber nicht oder nicht ganz verstanden (bei viel Durst kann mehr dahinterstecken): nie grün, dazu der Satz
        /// „Deine Notiz hat die App nicht bewertet. Ist das neu, …“ und der Knopf zum Anrufen.
        case unrated
        /// Ein Gefahrenwort steht da, auch wenn die Nachfrage „Nein“ ergab: „Weiter beobachten“ gibt es dann nicht.
        case open
    }

    static func noteState(_ session: CheckSession, species: Species) -> NoteState {
        guard !session.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return .none }
        let reading = NoteCheck.read(session.note, species: species)
        if !reading.alarms.isEmpty || !reading.questions.isEmpty { return .open }
        return reading.isCalm || reading.raisesToday ? .calm : .unrated
    }

    /// Der Satz mit dem Rat anzurufen, wenn die App die Notiz nicht versteht oder ein Gefahrenwort offen bleibt. Beim Notfall steht schon „sofort“ da.
    static func noteAdvice(_ level: Urgency, note: NoteState) -> String? {
        (note == .unrated || note == .open) && level < .emergency ? T("urgency.noted.advice") : nil
    }

    /// Steht unten der Knopf „Praxis anrufen“? Beim Notfall stehen dafür die Notfallknöpfe oben.
    static func offersCall(_ level: Urgency) -> Bool { level != .watch && level != .emergency }

    /// Ist der Anruf der Hauptknopf? Bei einer nur nicht verstandenen Notiz ist es „Fertig“, und der Anruf steht sichtbar darunter.
    static func callsFirst(_ level: Urgency) -> Bool { offersCall(level) && level != .noted }

    /// Warum es laut Foto so dringend ist. Ohne Text, wenn die Angaben oder ein Gefahrenwort die Stufe bestimmen; eine nicht verstandene Notiz entwertet das Foto nicht.
    static func photoReason(_ level: Urgency, analysis: PetCheckAnalysis, floor: Urgency, note: NoteState) -> String {
        level == .unsure || raisedByAnswers(analysis: analysis, floor: floor, note: note) ? "" : analysis.urgencyReason
    }

    /// Prüft die Notiz auf dem iPhone. Klares landet als Warnzeichen in der Sitzung, unklare Gefahrenwörter kommen als Fragen zurück.
    static func applyNote(_ session: inout CheckSession, species: Species, language: String = AppLang.current) -> [String] {
        let reading = NoteCheck.read(session.note, species: species, language: language)
        session.flags.formUnion(Set(reading.alarms).subtracting(session.denied))
        guard session.flags.isEmpty, !session.noteAnswered else { return [] }
        return reading.questions.filter { !session.denied.contains($0) }
    }

    /// Alle Angaben auf dem Weg zum Notfall, Angekreuztes zuerst, in fester Reihenfolge.
    static func said(_ session: CheckSession, species: Species) -> [RedFlag] {
        let asked = questions(for: species)
        let listed = (asked + redFlags(for: species).filter { !asked.contains($0) }).filter { session.flags.contains($0.id) }
        let others = session.flags.subtracting(listed.map(\.id)).sorted()
        return listed + others.map { RedFlag(id: $0, species: species) }
    }

    /// Mindest-Dringlichkeit aus den eigenen Angaben, unabhängig vom Foto.
    static func floor(session: CheckSession, species: Species, ageGroup: AgeGroup) -> Urgency {
        if !session.flags.isEmpty { return .emergency }
        var level: Urgency = .watch
        switch session.general {
        case "ill": level = .today
        case "quiet": level = (species.isFragile || ageGroup != .adult) ? .today : .soon
        default: break
        }
        if session.since == "week" { level = max(level, .soon) }
        // Eigene Worte zählen wie ein Kreuz, auch ohne Netz und auch, wenn auf dem Foto kein Tier zu sehen ist.
        if !session.note.isEmpty {
            let reading = NoteCheck.read(session.note, species: species)
            if !Set(reading.alarms).subtracting(session.denied).isEmpty { return .emergency }
            if reading.raisesSoon { level = max(level, .soon) }
            if reading.raisesToday || (noteState(session, species: species) == .open && !session.noteAnswered) { level = max(level, .today) }
        }
        return level
    }

    /// Für den Satz „heute noch anrufen“ beim Ausfüllen: ohne die Nachfragen, die erst nach „Weiter zum Foto“ kommen.
    static func callsToday(_ session: CheckSession, species: Species, ageGroup: AgeGroup) -> Bool {
        var answered = session
        answered.noteAnswered = true
        return floor(session: answered, species: species, ageGroup: ageGroup) >= .today
    }

    /// Endgültige Dringlichkeit: das Strengere aus KI und eigenen Angaben. Die Antwort der KI zur Notiz darf nur anheben (ABLAUF Nr. 23):
    /// „yes“ gilt als Notfall, jede andere, auch „no“, ändert nichts. „Weiter beobachten“ gibt es nur ohne Notiz oder mit einer verstandenen
    /// alltäglichen Notiz, und nur, weil alle vier Fragen der App mit „Nein“ beantwortet sind, nicht wegen der KI.
    /// Ist das Foto schlecht oder die Einschätzung unsicher, gibt es kein "nur beobachten".
    static func finalUrgency(analysis: PetCheckAnalysis, floor: Urgency, note: NoteState = .none) -> Urgency {
        if note != .none, analysis.noteEmergency == "yes" { return .emergency }
        var level = max(Urgency(raw: analysis.urgency), floor)
        if note == .unrated { level = max(level, .noted) }
        if note == .open { level = max(level, .unsure) }
        if analysis.photoQuality == "poor" || analysis.confidenceLevel == .low { level = max(level, .soon) }
        return level
    }

    /// Wurde aus „beobachten“ nur deshalb „in den nächsten Tagen“, weil die Einschätzung unsicher ist?
    static func raisedByDoubt(analysis: PetCheckAnalysis, floor: Urgency) -> Bool {
        Urgency(raw: analysis.urgency) == .watch && floor == .watch && finalUrgency(analysis: analysis, floor: floor) == .soon
    }

    /// Rat unter der Stufe. „Kein Warnzeichen zu sehen“ steht nur da, wenn das Foto gut und die Einschätzung nicht unsicher ist.
    static func advice(_ level: Urgency, analysis: PetCheckAnalysis) -> String {
        level == .watch && analysis.photoQuality != "good" ? T("urgency.watch.advice.limited") : level.advice
    }

    static func followUpDate(from date: Date, days: Int, urgency: Urgency, calendar: Calendar = TextLanguage.calendar) -> Date? {
        guard urgency != .emergency, days > 0 else { return nil }
        return calendar.date(byAdding: .day, value: min(days, 30), to: date)
    }

    /// Empfohlener Abstand der Vorsorge: jährlich, bei älteren Tieren halbjährlich.
    static func checkupIntervalMonths(_ ageGroup: AgeGroup) -> Int {
        ageGroup == .senior ? 6 : 12
    }

    static func nextCheckup(last: Date?, ageGroup: AgeGroup, calendar: Calendar = TextLanguage.calendar) -> Date? {
        guard let last else { return nil }
        return calendar.date(byAdding: .month, value: checkupIntervalMonths(ageGroup), to: last)
    }

    /// Ungefähres Datum der letzten Vorsorge aus der Antwort im Fragebogen früherer Fassungen (wer beim Update gerade sein Tier anlegt).
    static func estimatedLastCheckup(answer: String?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        switch answer {
        case "lt6": return calendar.date(byAdding: .month, value: -3, to: now)
        case "lt12": return calendar.date(byAdding: .month, value: -9, to: now)
        case "gt12": return calendar.date(byAdding: .month, value: -15, to: now)
        default: return nil
        }
    }

    /// Wurde die Stufe wegen der eigenen Angaben angehoben (und nicht nur wegen eines schlechten Fotos)?
    static func raisedByAnswers(analysis: PetCheckAnalysis, floor: Urgency, note: NoteState = .none) -> Bool {
        if note != .none, analysis.noteEmergency == "yes", Urgency(raw: analysis.urgency) < .emergency { return true }
        return floor > Urgency(raw: analysis.urgency) && floor == finalUrgency(analysis: analysis, floor: floor)
    }

    /// Kontrollfotos und Fotos bei einem Warnzeichen sind immer frei: Im Notfall kommt nie eine Bezahlseite.
    static func isFree(_ session: CheckSession) -> Bool { session.followUpOf != nil || !session.flags.isEmpty }

    /// Löst ein neuer Check den früheren ab? Eine Empfehlung „heute“ oder „sofort“ bleibt offen, bis das Tier beim
    /// Tierarzt war; ein harmloseres Foto hebt sie nicht auf.
    static func supersedes(earlier: Urgency, vetVisited: Bool) -> Bool { earlier < .today || vetVisited }

    /// Zählt diese Auswertung als Gratis-Check? Nicht bei unbrauchbarem Foto und nicht beim Kontrollfoto,
    /// sonst stimmt der Satz der Bezahlseite ("Kontrollfotos bleiben frei") nicht.
    static func countsAsCheck(_ analysis: PetCheckAnalysis, isFollowUp: Bool) -> Bool {
        analysis.isUsable && analysis.photoQuality != "poor" && !isFollowUp
    }

    /// Antworten der Kurz-Abfrage als lesbarer Satz für die Praxis, z. B. "Seit ein paar Tagen · wirkt ruhiger".
    static func answersText(since: String, general: String, flags: String, species: Species? = nil) -> String {
        var parts: [String] = []
        if ["today", "days", "week"].contains(since) { parts.append(T("report.since.\(since)")) }
        if ["normal", "quiet", "ill"].contains(general) { parts.append(T("report.general.\(general)")) }
        let signs = flags.split(separator: ",").map { RedFlag(id: String($0), species: species).title }
        if !signs.isEmpty { parts.append(T("report.signs", signs.joined(separator: ", "))) }
        return parts.joined(separator: " · ")
    }

    /// Eine Zeile je Monatsblick für die Praxis, z. B. „12. Dez. 2026: Appetit weniger, Trinken wie sonst …“.
    static func checkInText(_ entry: CheckIn) -> String {
        var parts = [
            T("checkin.appetite") + ": " + T("checkin.amount.\(entry.appetite)"),
            T("checkin.drinking") + ": " + T("checkin.amount.\(entry.drinking)"),
            T("checkin.energy") + ": " + T("checkin.energy.\(entry.energy)")
        ]
        if entry.weightKg > 0 { parts.append(Weight.text(entry.weightKg) + " kg") }
        return Dates.medium(entry.date) + " · " + parts.joined(separator: ", ")
    }

    /// Text zum Teilen mit der Tierarztpraxis.
    static func vetReport(pet: Pet, checks: [HealthCheck]) -> String {
        var lines = [T("report.title", pet.name, T("species.\(pet.speciesRaw)"))]
        if pet.weightKg > 0 { lines.append(T("report.weight", Weight.text(pet.weightKg))) }
        if !pet.conditions.isEmpty { lines.append(T("report.conditions", pet.conditions)) }
        lines.append("")
        for check in checks.sorted(by: { $0.date > $1.date }) {
            let place = Spots.name(check, species: pet.species)
            lines.append("• \(Dates.medium(check.date)) · \(place) · \(check.urgency.short)")
            lines.append("  \(check.headline)")
            let answers = answersText(since: check.sinceRaw, general: check.generalRaw, flags: check.flagsRaw, species: pet.species)
            if !answers.isEmpty { lines.append("  " + answers) }
            for observation in check.analysis?.observations ?? [] { lines.append("  – \(observation)") }
            if check.bodyScore > 0 { lines.append("  " + T("report.body", check.bodyScore)) }
            if !check.ownNote.isEmpty { lines.append("  " + T("report.ownNote", check.ownNote)) }
            if !check.note.isEmpty { lines.append("  " + T("report.note", check.note)) }
        }
        let checkIns = pet.checkIns
        if !checkIns.isEmpty {
            lines.append("")
            lines.append(T("report.monthly"))
            for entry in checkIns.suffix(6).reversed() { lines.append("• " + checkInText(entry)) }
        }
        let dates = pet.careDates
        if !dates.isEmpty {
            lines.append("")
            lines.append(T("care.title"))
            for entry in dates { lines.append("• " + entry.line) }
        }
        lines.append("")
        lines.append(T("report.footer"))
        return lines.joined(separator: "\n")
    }
}
