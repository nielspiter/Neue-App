import Foundation
import PhotoCore

/// Die sieben festen Mappen des Haushalts (SOLL.md 1). Reihenfolge = Nummer im Aktenplan.
enum Folder: String, Codable, CaseIterable, Identifiable, Sendable {
    case ids, home, insurance, car, health, work, warranty

    var id: String { rawValue }

    /// Nummer im Aktenplan, z. B. „01“.
    var number: String { String(format: "%02d", (Folder.allCases.firstIndex(of: self) ?? 0) + 1) }

    var title: String {
        switch self {
        case .ids: return T("folder.ids")
        case .home: return T("folder.home")
        case .insurance: return T("folder.insurance")
        case .car: return T("folder.car")
        case .health: return T("folder.health")
        case .work: return T("folder.work")
        case .warranty: return T("folder.warranty")
        }
    }

    /// Papiere, die in dieser Mappe üblicherweise liegen sollten (Vollständigkeits-Check, SOLL.md V3).
    var expectedKinds: [DocKind] {
        switch self {
        case .ids: return [.idCard, .passport]
        case .home: return [.lease, .handover]
        case .insurance: return [.liability, .contents]
        case .car: return [.registration, .carInsurance]
        case .health: return [.vaccination, .livingWill, .powerOfAttorney]
        case .work: return [.employment]
        case .warranty: return []
        }
    }
}

/// Art eines Papiers. Jede Art gehört zu einer Mappe; `other` passt überall.
enum DocKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case idCard, passport, driverLicense, birthCertificate
    case lease, handover, utility
    case liability, contents, healthInsurance, carInsurance, policy
    case registration, inspectionReport
    case vaccination, livingWill, powerOfAttorney
    case employment, payslip, reference
    case receipt, warrantyCard
    case other

    var id: String { rawValue }

    var folder: Folder? {
        switch self {
        case .idCard, .passport, .driverLicense, .birthCertificate: return .ids
        case .lease, .handover, .utility: return .home
        case .liability, .contents, .healthInsurance, .policy: return .insurance
        case .carInsurance, .registration, .inspectionReport: return .car
        case .vaccination, .livingWill, .powerOfAttorney: return .health
        case .employment, .payslip, .reference: return .work
        case .receipt, .warrantyCard: return .warranty
        case .other: return nil
        }
    }

    var title: String {
        switch self {
        case .idCard: return T("kind.idCard")
        case .passport: return T("kind.passport")
        case .driverLicense: return T("kind.driverLicense")
        case .birthCertificate: return T("kind.birthCertificate")
        case .lease: return T("kind.lease")
        case .handover: return T("kind.handover")
        case .utility: return T("kind.utility")
        case .liability: return T("kind.liability")
        case .contents: return T("kind.contents")
        case .healthInsurance: return T("kind.healthInsurance")
        case .carInsurance: return T("kind.carInsurance")
        case .policy: return T("kind.policy")
        case .registration: return T("kind.registration")
        case .inspectionReport: return T("kind.inspectionReport")
        case .vaccination: return T("kind.vaccination")
        case .livingWill: return T("kind.livingWill")
        case .powerOfAttorney: return T("kind.powerOfAttorney")
        case .employment: return T("kind.employment")
        case .payslip: return T("kind.payslip")
        case .reference: return T("kind.reference")
        case .receipt: return T("kind.receipt")
        case .warrantyCard: return T("kind.warrantyCard")
        case .other: return T("kind.other")
        }
    }

    /// Welche Frist bei dieser Art am ehesten gemeint ist (für den Laufzettel, wenn der Nutzer selbst einträgt).
    var usualDeadline: Deadline.Kind {
        switch self {
        case .idCard, .passport, .driverLicense, .healthInsurance: return .expires
        case .lease, .utility, .liability, .contents, .carInsurance, .policy, .employment: return .cancelBy
        case .registration, .inspectionReport: return .inspection
        case .receipt, .warrantyCard: return .warrantyEnd
        default: return .expires
        }
    }
}

extension DocKind {
    /// Diese Papiere haben üblicherweise eine Frist; fehlt sie, fragt die App danach.
    var expectsDeadline: Bool {
        switch self {
        case .idCard, .passport, .lease, .liability, .contents, .carInsurance, .registration, .warrantyCard, .utility:
            return true
        default:
            return false
        }
    }
}

/// Wie sicher eine Erkennung ist (sichtbar auf Laufzettel und Deckblatt, SOLL.md 4).
enum Certainty: String, Codable, Sendable {
    /// `checked`: erkannt, unklar und dann vom Nutzer bestätigt.
    case sure, likely, manual, checked
}

/// Eine Frist aus dem Papier. Erkannte Fristen tragen immer die Textstelle, aus der sie stammen.
struct Deadline: Codable, Hashable, Sendable {
    enum Kind: String, Codable, CaseIterable, Sendable {
        case expires, cancelBy, contractEnd, inspection, warrantyEnd

        var label: String {
            switch self {
            case .expires: return T("deadline.expires")
            case .cancelBy: return T("deadline.cancelBy")
            case .contractEnd: return T("deadline.contractEnd")
            case .inspection: return T("deadline.inspection")
            case .warrantyEnd: return T("deadline.warrantyEnd")
            }
        }

        /// Kurz hinter einem Titel, der die Sache schon nennt: „Garantie Waschmaschine“ „endet“.
        var shortLabel: String {
            switch self {
            case .inspection: return T("deadline.inspection.short")
            case .warrantyEnd: return T("deadline.warrantyEnd.short")
            default: return label
            }
        }

        /// Der Knopf daneben antwortet auf die Frage.
        var overdueAnswer: String { self == .cancelBy ? T("deadline.setCancelled") : T("overdue.yes") }

        /// Was nach dem Ablauf zu klären ist, als Frage unter dem roten Datum.
        var overdueQuestion: String {
            switch self {
            case .expires: return T("overdue.ask.expires")
            case .cancelBy: return T("overdue.ask.cancelBy")
            case .contractEnd: return T("overdue.ask.contractEnd")
            case .inspection: return T("overdue.ask.inspection")
            case .warrantyEnd: return T("overdue.ask.warrantyEnd")
            }
        }

        /// Wie viele Tage vorher erinnert wird (Vorschlag, änderbar).
        var defaultLeadDays: Int {
            switch self {
            case .expires: return 90
            case .cancelBy: return 28
            case .contractEnd: return 60
            case .inspection: return 30
            case .warrantyEnd: return 28
            }
        }
    }

    var kind: Kind
    var date: Date
    /// Wörtliche Textstelle aus dem Papier; `nil` nur bei selbst eingetragenen Fristen.
    var quote: String?
    /// Seite (ab 1) und Zeile (ab 1) der Textstelle.
    var page: Int?
    var line: Int?
    var certainty: Certainty
    var leadDays: Int
    var remind: Bool
    /// Wann der Nutzer die Frist als erledigt abgehakt hat (z. B. gekündigt, TÜV gemacht). `nil` = offen.
    var doneAt: Date?
    /// Woraus das Datum gerechnet wurde; `nil`, wenn es wörtlich im Papier steht oder selbst eingetragen ist.
    var reckoning: Reckoning?

    var isDone: Bool { doneAt != nil }

    init(kind: Kind, date: Date, quote: String? = nil, page: Int? = nil, line: Int? = nil,
         certainty: Certainty, leadDays: Int? = nil, remind: Bool = true, reckoning: Reckoning? = nil) {
        self.kind = kind
        self.date = DateScan.calendar.startOfDay(for: date)
        self.quote = quote
        self.page = page
        self.line = line
        self.certainty = certainty
        self.leadDays = leadDays ?? kind.defaultLeadDays
        self.remind = remind
        self.reckoning = reckoning
    }

    /// Die Seite mit der Textstelle gibt es nicht mehr: Das Datum bleibt, gilt aber wie selbst eingetragen.
    mutating func loseQuote() {
        quote = nil
        page = nil
        line = nil
        certainty = .manual
    }

    /// Gewünschter Tag der Erinnerung (9 Uhr). Liegt er schon zurück, holt `ReminderPlanner` sie am nächsten Tag nach.
    func reminderDate(calendar: Calendar = TextLanguage.calendar) -> Date {
        let day = calendar.date(byAdding: .day, value: -leadDays, to: calendar.startOfDay(for: date)) ?? date
        return calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day
    }
}

extension Deadline {
    /// Zeile zwischen dem großen Datum und der Zeile aus dem Papier, wenn dort ein anderes Datum steht: „3 Monate vor dem 15.05.2027“. Ist
    /// die Stelle unklar gelesen oder passt die Rechnung nicht zum Datum, nur „Im Papier:“. `nil`, wenn das Datum wörtlich im Papier steht.
    var origin: String? {
        guard quote != nil, reckoning != nil else { return nil }
        return explanation ?? T("found.label")
    }

    /// Nur die Rechnung, wenn sie sicher gelesen ist und zum Datum passt; sonst `nil`.
    var explanation: String? {
        guard quote != nil, certainty != .likely, let reckoning, reckoning.result == date else { return nil }
        return reckoning.text
    }

    /// Dieselbe Rechnung mit ausgeschriebenem Monat, so wie das große Datum darüber: „3 Monate vor dem 15. Mai“.
    func plainExplanation(from now: Date = AppClock.now) -> String? {
        explanation == nil ? nil : reckoning?.plainText(from: now)
    }
}

/// Rechenweg einer Frist: „3 Monate vor dem 15.05.2027“ oder „24 Monate ab 19.03.2025“.
struct Reckoning: Codable, Hashable, Sendable {
    enum Unit: String, Codable, Sendable { case day, week, month, year }
    var value: Int
    var unit: Unit
    /// Bezugsdatum als Kalendertag, z. B. „2027-05-15“.
    var base: String
    /// `true`: ab dem Bezugsdatum gezählt (Garantie), sonst davor (Kündigung).
    var isAfter: Bool

    var text: String? {
        guard let date = DayCode.date(base) else { return nil }
        return T(isAfter ? "reckon.from" : "reckon.before", span, date.numeric)
    }

    /// Wie `text`, der Monat ausgeschrieben.
    func plainText(from now: Date = AppClock.now) -> String? {
        guard let date = DayCode.date(base) else { return nil }
        return T(isAfter ? "reckon.from" : "reckon.before", span, date.plainDay(from: now))
    }

    /// Das Ergebnis der Rechnung.
    var result: Date? {
        guard let start = DayCode.date(base) else { return nil }
        let count = isAfter ? value : -value
        switch unit {
        case .day: return DateScan.calendar.date(byAdding: .day, value: count, to: start)
        case .week: return DateScan.calendar.date(byAdding: .day, value: 7 * count, to: start)
        case .month: return DateScan.calendar.date(byAdding: .month, value: count, to: start)
        case .year: return DateScan.calendar.date(byAdding: .year, value: count, to: start)
        }
    }

    /// Die Rechnung als kurze Zeile unter dem Datum: „15. Mai minus 3 Monate“. Nur aus den gespeicherten Feldern.
    func sum(from now: Date = AppClock.now) -> String? {
        guard let date = DayCode.date(base) else { return nil }
        return T(isAfter ? "reckon.plus" : "reckon.minus", date.plainDay(from: now), span)
    }

    private var span: String {
        switch unit {
        case .day: return T("span.days", count: value)
        case .week: return T("span.weeks", count: value)
        case .month: return T("span.months", count: value)
        case .year: return T("span.years", count: value)
        }
    }
}

/// Eine Frist ist ein Kalendertag, kein Zeitpunkt: Gespeichert wird „2027-09-30“. Als Zeitpunkt gespeichert, stünde auf einer
/// Reise nach Westen der Vortag da. Ältere Verzeichnisse mit Zeitpunkt (`date`) bleiben lesbar.
extension Deadline {
    private enum CodingKeys: String, CodingKey {
        case kind, date, day, quote, page, line, certainty, leadDays, remind, doneAt, reckoning
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let stored: Date
        if let code = try c.decodeIfPresent(String.self, forKey: .day) {
            guard let day = DayCode.date(code) else {
                throw DecodingError.dataCorruptedError(forKey: .day, in: c, debugDescription: "Kein Kalendertag: " + code)
            }
            stored = day
        } else {
            stored = try c.decode(Date.self, forKey: .date)
        }
        self.init(kind: try c.decode(Kind.self, forKey: .kind), date: stored,
                  quote: try c.decodeIfPresent(String.self, forKey: .quote),
                  page: try c.decodeIfPresent(Int.self, forKey: .page), line: try c.decodeIfPresent(Int.self, forKey: .line),
                  certainty: try c.decode(Certainty.self, forKey: .certainty),
                  leadDays: try c.decodeIfPresent(Int.self, forKey: .leadDays),
                  remind: try c.decodeIfPresent(Bool.self, forKey: .remind) ?? true)
        doneAt = try c.decodeIfPresent(Date.self, forKey: .doneAt)
        reckoning = try c.decodeIfPresent(Reckoning.self, forKey: .reckoning)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(kind, forKey: .kind)
        try c.encode(DayCode.string(date), forKey: .day)
        try c.encodeIfPresent(quote, forKey: .quote)
        try c.encodeIfPresent(page, forKey: .page)
        try c.encodeIfPresent(line, forKey: .line)
        try c.encode(certainty, forKey: .certainty)
        try c.encode(leadDays, forKey: .leadDays)
        try c.encode(remind, forKey: .remind)
        try c.encodeIfPresent(doneAt, forKey: .doneAt)
        try c.encodeIfPresent(reckoning, forKey: .reckoning)
    }
}

/// Kalendertag als Text, z. B. „2027-09-30“, unabhängig von der Zeitzone.
enum DayCode {
    static func string(_ date: Date, calendar: Calendar = DateScan.calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func date(_ code: String, calendar: Calendar = DateScan.calendar) -> Date? {
        let parts = code.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}

/// Ein abgelegtes Papier. Die PDF liegt als eigene Datei neben dem Verzeichnis (`DocStore`).
struct Doc: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var title: String
    var kind: DocKind
    var folder: Folder
    /// Person im Haushalt; `nil` = ganzer Haushalt.
    var personID: UUID?
    var created: Date
    var pageCount: Int
    /// Erkannter Text je Seite (auf dem Gerät erkannt).
    var pageTexts: [String]
    var deadline: Deadline?
    /// Laufende Nummer in der Mappe (für das Aktenzeichen).
    var serial: Int
    /// Felder, die die Texterkennung noch setzen darf (vor ihrem Ende abgelegt); `nil` = nichts offen.
    var openFields: [OpenField]?
    /// Der Nutzer hat gesagt, dass dieses Papier keine Frist hat (z. B. unbefristeter Mietvertrag): nicht weiter nachfragen.
    var noDeadline: Bool?
    /// Zählt die Fassungen der PDF nach „Seiten bearbeiten“; `nil` = wie abgelegt. Jede Fassung ist eine eigene Datei.
    var revision: Int?
    /// Die Fassung vor der letzten Änderung der Seiten. Sie bleibt liegen, bis der Nutzer sie löscht oder erneut ändert.
    var previous: Version?

    struct Version: Codable, Hashable, Sendable {
        var revision: Int?
        var pageCount: Int
        var pageTexts: [String]
        var deadline: Deadline?
    }

    enum OpenField: String, Codable, CaseIterable, Sendable { case title, kind, folder, person, deadline }

    init(id: UUID = UUID(), title: String, kind: DocKind, folder: Folder, personID: UUID? = nil, created: Date = .now,
         pageCount: Int, pageTexts: [String], deadline: Deadline? = nil, serial: Int = 0,
         openFields: [OpenField]? = nil) {
        self.id = id
        self.title = title
        self.kind = kind
        self.folder = folder
        self.personID = personID
        self.created = created
        self.pageCount = pageCount
        self.pageTexts = pageTexts
        self.deadline = deadline
        self.serial = serial
        self.openFields = openFields
    }

    /// Frist eintragen, ändern oder mit `nil` ausdrücklich „keine Frist“ festhalten.
    mutating func setDeadline(_ new: Deadline?) {
        deadline = new
        noDeadline = new == nil ? true : nil
    }

    var fileName: String { Self.fileName(id, revision) }

    /// „<Kennung>.pdf“, nach „Seiten bearbeiten“ „<Kennung>.r1.pdf“ und so fort.
    static func fileName(_ id: UUID, _ revision: Int?) -> String { id.uuidString + (revision.map { ".r\($0)" } ?? "") + ".pdf" }

    /// Diese Fassung, wie sie jetzt ist.
    var version: Version { Version(revision: revision, pageCount: pageCount, pageTexts: pageTexts, deadline: deadline) }

    /// Text noch nicht gelesen (App vor dem Ende der Erkennung beendet)? Dann wird das beim Start nachgeholt.
    var needsText: Bool { openFields != nil || pageTexts.isEmpty }

    /// Keine Frist eingetragen, aber der Text wird noch (oder nach „Neu aufbauen“ wieder) gelesen: Es kann noch eine kommen.
    var awaitsDeadline: Bool { deadline == nil && noDeadline != true && needsText }

    var fullText: String { pageTexts.joined(separator: "\n") }

    /// Aktenzeichen, z. B. „03-07“ (Mappe 03, Papier 7).
    var reference: String { folder.number + "-" + String(format: "%02d", serial) }

    /// Was dieses Papier abdeckt: seine Art, dazu die Versicherungen, die sein Titel nennt. Heißt es nur allgemein
    /// „Versicherungsschein“, zählt auch der Text.
    var covers: Set<DocKind> {
        guard [.policy, .other, .contents, .liability].contains(kind) else { return [kind] }
        let source = kind == .policy ? title + "\n" + fullText : title
        var found = Classifier.named(in: source, among: Classifier.insuranceKinds)
        if found.isEmpty {
            // Selbst geschriebener Titel mit genau den Worten der App, z. B. „Haftpflicht“.
            let words = TextFold.fold(title)
            found = Set(Classifier.insuranceKinds.filter { words.contains(TextFold.fold($0.title)) })
        }
        return found.union([kind])
    }

    /// Braucht dieses Papier eine Frist, die nicht erkannt wurde? (Fristen-Bildschirm: „nicht erkannt – bitte eintragen“)
    var missingDeadline: Bool {
        deadline == nil && noDeadline != true && kind.expectsDeadline
    }
}

extension Doc {
    /// Name in Listen: nur der erste Teil („Haftpflicht“ statt „Haftpflicht, Kornau Versicherung AG“). Der ganze Titel, wenn sonst zwei
    /// Papiere gleich hießen.
    func listTitle(among docs: [Doc]) -> String {
        let short = shortTitle
        return docs.contains { $0.id != id && $0.shortTitle == short } ? title : short
    }

    var shortTitle: String {
        let first = title.components(separatedBy: ", ").first ?? title
        return first.isEmpty ? title : first
    }
}

/// Eine Person im Haushalt (Haushaltsblatt).
struct Person: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var name: String

    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}

/// Alles, was im Verzeichnis gespeichert wird (eine JSON-Datei, nur auf dem Gerät).
struct ArchiveIndex: Codable, Sendable {
    var version: Int = 1
    var household: String = ""
    var people: [Person] = []
    var docs: [Doc] = []
    /// Erwartete Papiere, die der Nutzer als „brauche ich nicht“ markiert hat (Vollständigkeits-Check).
    var dismissedKinds: [DocKind] = []
    /// Notfall-Kontakte (freier Text, eine Zeile je Kontakt) für das Kontaktblatt der Notfallmappe.
    var contacts: [String] = []
    /// Gelöschte Papiere, deren PDF noch entfernt werden muss.
    var trashed: [UUID]?
}
