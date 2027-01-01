import Foundation
import SwiftUI
import SwiftData
import PhotoCore

// MARK: - Pflege-Tagebuch (nur auf dem iPhone)

/// Was im Tagebuch von Hand eingetragen werden kann.
enum DiaryKind: String, CaseIterable, Identifiable {
    case mow, water, feed, seed, other
    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .mow: return "scissors"
        case .water: return "drop.fill"
        case .feed: return "leaf.fill"
        case .seed: return "circle.grid.cross.fill"
        case .other: return "pencil"
        }
    }
}

/// Ein eigener Tagebuch-Eintrag: gemäht, gegossen, gedüngt, nachgesät oder eine Notiz.
@Model
final class DiaryEntry {
    var id: UUID = UUID()
    var date: Date = Date.now
    var kindRaw: String = DiaryKind.other.rawValue
    var note: String = ""
    /// Beim Düngen: Stickstoff in g je m², aus Gehalt und Menge gerechnet; 0 = nicht angegeben.
    var nitrogen: Double = 0

    init(kind: DiaryKind, date: Date, note: String, nitrogen: Double = 0) {
        self.kindRaw = kind.rawValue
        self.date = date
        self.note = note
        self.nitrogen = kind == .feed ? max(nitrogen, 0) : 0
    }

    /// Ein gelöschter Eintrag kommt genau so zurück, wie er war.
    init(_ saved: Backup.Entry) {
        id = saved.id
        date = saved.date
        kindRaw = saved.kind
        note = saved.note
        nitrogen = saved.nitrogen ?? 0
    }

    var kind: DiaryKind { DiaryKind(rawValue: kindRaw) ?? .other }
}

/// Eine Zeile im Tagebuch: abgehakte Aufgabe aus dem Kalender oder eigener Eintrag.
struct DiaryItem: Identifiable, Equatable {
    let id: String
    let date: Date
    let title: String
    let note: String
    /// Nur eigene Einträge lassen sich löschen.
    let entryID: UUID?

    static func merge(marks: [CareMark], entries: [DiaryEntry]) -> [DiaryItem] {
        let fromMarks = marks.map { mark in
            DiaryItem(id: "m-" + mark.key, date: mark.date, title: T("care.\(CareTask.textID(CareMark.taskID(of: mark.key)))"),
                      note: "", entryID: nil)
        }
        let fromEntries = entries.map { entry in
            DiaryItem(id: "e-" + entry.id.uuidString, date: entry.date, title: T("diary.kind.\(entry.kind.rawValue)"),
                      note: entry.note, entryID: entry.id)
        }
        return (fromMarks + fromEntries).sorted { $0.date > $1.date }
    }
}

extension CareMark {
    /// Aufgabe aus dem Schlüssel „feed_spring-2026“ oder „overseed-w1-2026“.
    static func taskID(of key: String) -> String {
        key.split(separator: "-").first.map(String.init) ?? key
    }
}

/// Eintrag von Hand ins Tagebuch.
struct DiaryEntrySheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var kind: DiaryKind = .mow
    @State private var date: Date
    /// Zustand, nicht nur Wert: Baut die Seite dahinter das Blatt neu auf, bleibt der Anfang derselbe.
    @State private var opened: Date
    @State private var note: String = ""
    @State private var knowsAmount = true
    @State private var amount = FeedAmount()
    @State private var notSaved = false
    /// Gesichert: Ein zweiter Tipp, während das Blatt zugeht, trägt nichts doppelt ein.
    @State private var isDone = false

    init() {
        let now = Heute.now
        _opened = State(initialValue: now)
        _date = State(initialValue: now)
    }

    private var hasChanges: Bool {
        !isDone && (kind != .mow || date != opened || !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }
    private var nitrogen: Double { kind == .feed && knowsAmount ? amount.nitrogen : 0 }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("diary.what"), selection: $kind) {
                        ForEach(DiaryKind.allCases) { kind in
                            Label(T("diary.kind.\(kind.rawValue)"), systemImage: kind.symbol).tag(kind)
                        }
                    }
                    DatePicker(T("diary.date"), selection: $date, in: ...Heute.now, displayedComponents: .date)
                    TextField(T("diary.note.placeholder"), text: $note, axis: .vertical)
                        .lineLimit(1...4)
                } footer: {
                    Text(T("diary.footer"))
                }
                if kind == .feed { amountSection }
            }
            .navigationTitle(T("diary.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save"), action: save) }
            }
            .keepsDraft(hasChanges)
            .saveAlert($notSaved)
        }
        .presentationDetents([.medium, .large])
        .onAppear {
            #if DEBUG
            // Nur für Bildschirmfotos (`-shotFeedEntry YES`).
            if UserDefaults.standard.bool(forKey: "shotFeedEntry") { kind = .feed }
            #endif
        }
        .onChange(of: kind) { _, new in
            // Vorbelegt mit der eigenen Packung, sonst mit einer üblichen Menge.
            if new == .feed { amount = FeedAmount.start(date, packs: FeedPacks.packs, southern: Hemisphere.isSouthern()) }
        }
    }

    private func save() {
        guard !isDone else { return }
        context.insert(DiaryEntry(kind: kind, date: date, note: note.trimmingCharacters(in: .whitespacesAndNewlines), nitrogen: nitrogen))
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        isDone = true
        Haptics.success()
        dismiss()
    }

    /// Gehalt und Menge zählen für die Jahresgrenze; ohne Angabe schätzt die App eine übliche Gabe.
    private var amountSection: some View {
        Section {
            Toggle(T("diary.feed.knows"), isOn: $knowsAmount)
                .accessibilityIdentifier("diary.feed.knows")
            if knowsAmount {
                FeedAmountFields(amount: $amount)
            }
        } footer: {
            Text(knowsAmount ? T("feed.nitrogen", FeedSettings.number(nitrogen)).capitalizedFirst
                 : T("diary.feed.unknown", FeedSettings.number(FeedEvent.unknown)))
        }
    }
}

/// Gehalt der Packung und Menge je m².
struct FeedAmountFields: View {
    @Binding var amount: FeedAmount

    var body: some View {
        Stepper(T("feed.percent", Int(amount.percent)), value: $amount.percent, in: Nitrogen.percentRange, step: 1)
        Stepper(T("plan.per.grams", Int(amount.grams)), value: $amount.grams, in: 5...300, step: 5)
    }
}

/// Knopf unter der Nachfrage: fehlende Mengen nachtragen.
struct FeedEstimateButton: View {
    let estimates: [FeedEstimate]
    @State private var isOpen = false

    var body: some View {
        if !estimates.isEmpty {
            Button { isOpen = true } label: { Text(T("diary.feed.knows")) }
                .buttonStyle(PillStyle(kind: .soft, height: 48))
                .accessibilityIdentifier("feed.estimate")
                .sheet(isPresented: $isOpen) { FeedEstimateSheet(estimates: estimates) }
        }
    }
}

/// Trägt zu Düngungen ohne Menge den Gehalt und die Menge nach. Sie stehen danach mit Menge im Tagebuch.
struct FeedEstimateSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var entries: [DiaryEntry]
    let estimates: [FeedEstimate]
    @State private var amounts: [String: FeedAmount]
    @State private var notSaved = false
    @State private var isDone = false
    @State private var proposed: [String: FeedAmount]

    init(estimates: [FeedEstimate]) {
        self.estimates = estimates
        let packs = FeedPacks.packs, southern = Hemisphere.isSouthern()
        let start = Dictionary(estimates.map { ($0.id, FeedAmount.start($0.date, packs: packs, southern: southern)) },
                               uniquingKeysWith: { first, _ in first })
        _proposed = State(initialValue: start)
        _amounts = State(initialValue: start)
    }

    var body: some View {
        NavigationStack {
            Form {
                ForEach(estimates) { item in
                    Section {
                        FeedAmountFields(amount: amount(item))
                    } header: {
                        Text(item.date.shortDay)
                    } footer: {
                        Text(T("feed.nitrogen", FeedSettings.number(amount(item).wrappedValue.nitrogen)).capitalizedFirst)
                    }
                }
            }
            .navigationTitle(T("diary.feed.knows"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save"), action: save) }
            }
            .keepsDraft(!isDone && amounts != proposed)
            .saveAlert($notSaved)
        }
        .presentationDetents([.medium, .large])
    }

    private func amount(_ item: FeedEstimate) -> Binding<FeedAmount> {
        Binding(get: { amounts[item.id] ?? FeedAmount() }, set: { amounts[item.id] = $0 })
    }

    private func save() {
        guard !isDone else { return }
        for item in estimates {
            let nitrogen = amount(item).wrappedValue.nitrogen
            if let id = item.entryID {
                for entry in entries where entry.id == id { entry.nitrogen = nitrogen }
            } else {
                context.insert(DiaryEntry(kind: .feed, date: item.date, note: "", nitrogen: nitrogen))
            }
        }
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        isDone = true
        Stand.bump()
        Haptics.success()
        dismiss()
    }
}

// MARK: - Eigener Packungswert

/// Der Wert von der eigenen Packung (g je m²) wird je Material gemerkt; Plan und Rechner nehmen ihn.
enum PackValue {
    private static func key(_ material: Material) -> String { "rasen.pack.\(material.rawValue)" }

    static func own(_ material: Material) -> Double? {
        let value = UserDefaults.standard.double(forKey: key(material))
        return value > 0 ? value : nil
    }

    static func value(_ material: Material) -> Double { own(material) ?? material.perSquareMeter }

    static func save(_ value: Double, for material: Material) {
        if abs(value - material.perSquareMeter) < 0.5 {
            UserDefaults.standard.removeObject(forKey: key(material))
        } else {
            UserDefaults.standard.set(min(max(value, material.range.lowerBound), material.range.upperBound), forKey: key(material))
        }
    }

    static var all: [String: Double] {
        Dictionary(uniqueKeysWithValues: Material.allCases.compactMap { m in own(m).map { (m.rawValue, $0) } })
    }

    static func restore(_ values: [String: Double]) {
        for (raw, value) in values {
            // Ein eigener Wert auf diesem iPhone bleibt, wie bei Flächen und Dünger-Packungen.
            if let material = Material(rawValue: raw), own(material) == nil { save(value, for: material) }
        }
    }

    static func reset() {
        for material in Material.allCases { UserDefaults.standard.removeObject(forKey: key(material)) }
        FeedPacks.reset()
    }
}

// MARK: - Sicherung als Datei

/// Alles, was die App speichert, als eine Datei. Bleibt beim Nutzer; die App lädt sie nirgends hoch.
struct Backup: Codable, Equatable {
    struct Check: Codable, Equatable {
        var id: UUID
        var date: Date
        var mode: String
        var spot: String
        var headline: String
        var analysis: Data?
        var photo: Data?
        /// Antwort auf die Frage zu gelben Stellen; fehlt in älteren Sicherungen.
        var answer: String?
        /// Weitere Düngung bestätigt; fehlt in älteren Sicherungen.
        var fedAgain: Bool?
    }
    struct Mark: Codable, Equatable {
        var key: String
        var date: Date
        /// Gemerkter Stickstoff einer Düngung; fehlt in älteren Sicherungen.
        var nitrogen: Double?
    }
    struct Entry: Codable, Equatable {
        var id: UUID
        var date: Date
        var kind: String
        var note: String
        /// Stickstoff einer Düngung; fehlt in älteren Sicherungen.
        var nitrogen: Double?
    }

    var app = "rasenrat"
    var version = 1
    var created = Date.now
    var answers: [String: String] = [:]
    var checks: [Check] = []
    var marks: [Mark] = []
    var entries: [Entry] = []
    var packValues: [String: Double] = [:]
    /// Größe der Stellen; fehlt in älteren Sicherungen.
    var spotAreas: [String: Double]?
    /// Angaben von der Dünger-Packung; fehlen in älteren Sicherungen.
    var feedPacks: [String: Double]?

    struct Counts: Equatable {
        var checks = 0
        var marks = 0
        var entries = 0
        /// Befunde, die in der Datei stehen, sich aber nicht lesen lassen. Sie fehlen danach, also sagt die App es.
        var unreadable = 0
        var total: Int { checks + marks + entries }

        /// Was nach dem Wiederherstellen zu sagen ist.
        var message: String {
            var parts: [String] = []
            if total > 0 {
                parts.append(T("backup.done", checks, marks + entries))
            } else if unreadable == 0 {
                parts.append(T("backup.nothing"))
            }
            if unreadable > 0 { parts.append(T("backup.unreadable", unreadable)) }
            return parts.joined(separator: " ")
        }
    }

    enum Failure: Error { case notOurs }

    static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()

    static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    /// Lässt sich etwas nicht lesen, entsteht keine Sicherung: Eine leere Datei sähe sonst wie eine gute aus.
    @MainActor
    static func make(context: ModelContext) throws -> Backup {
        var backup = Backup()
        backup.answers = OnboardingStore.load().values
        backup.checks = try context.fetch(FetchDescriptor<LawnCheck>()).map { Check($0) }
        backup.marks = try context.fetch(FetchDescriptor<CareMark>()).map { Mark($0) }
        backup.entries = try context.fetch(FetchDescriptor<DiaryEntry>()).map { Entry($0) }
        backup.packValues = PackValue.all
        backup.spotAreas = SpotArea.all
        backup.feedPacks = FeedPacks.all
        return backup
    }

    /// „Rasenrat-2027-09-11.json“ mit dem Tag am Ort des Nutzers, nicht dem in Greenwich.
    static func fileName(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let day = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "Rasenrat-%04d-%02d-%02d.json", day.year ?? 0, day.month ?? 0, day.day ?? 0)
    }

    /// Schreibt die Sicherung in eine Datei zum Teilen oder Ablegen in „Dateien“.
    @MainActor
    static func writeFile(context: ModelContext) throws -> URL {
        let data = try encoder.encode(try make(context: context))
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName(.now))
        try data.write(to: url, options: .atomic)
        return url
    }

    /// Alle Sicherungen im Zwischenordner, auch von früheren Tagen.
    static func removeFiles() {
        let files = FileManager.default
        let folder: URL = files.temporaryDirectory
        let names: [String] = (try? files.contentsOfDirectory(atPath: folder.path)) ?? []
        for name in names where name.hasPrefix("Rasenrat-") && name.hasSuffix(".json") {
            try? files.removeItem(at: folder.appendingPathComponent(name))
        }
    }

    static func decode(_ data: Data) throws -> Backup {
        let backup = try decoder.decode(Backup.self, from: data)
        guard backup.app == "rasenrat" else { throw Failure.notOurs }
        return backup
    }

    /// Auf einem neuen iPhone (noch keine Befunde, Haken oder Einträge) gelten Fläche und Angaben aus der Sicherung,
    /// nicht die Antworten, die man beim ersten Start schnell angetippt hat. Sonst bleibt Eigenes.
    static func merged(own: [String: String], backup: [String: String], isFresh: Bool) -> [String: String] {
        own.merging(backup) { mine, saved in isFresh ? saved : mine }
    }

    /// Fügt hinzu, was noch fehlt. Vorhandenes bleibt, nichts wird doppelt angelegt. Ganz oder gar nicht: Klappt das Sichern nicht,
    /// ist nichts geändert, auch nicht Fläche und Angaben.
    @MainActor
    @discardableResult
    func restore(into context: ModelContext) throws -> Counts {
        var counts = Counts()
        let haveChecks = Set(try context.fetch(FetchDescriptor<LawnCheck>()).map(\.id))
        let haveMarks = Set(try context.fetch(FetchDescriptor<CareMark>()).map(\.key))
        let haveEntries = Set(try context.fetch(FetchDescriptor<DiaryEntry>()).map(\.id))
        for item in checks where !haveChecks.contains(item.id) {
            guard let data = item.analysis, var analysis = try? JSONDecoder().decode(LawnAnalysis.self, from: data) else {
                counts.unreadable += 1
                continue
            }
            // Eine Datei kann von überall kommen: immer neu aufräumen.
            analysis.checkedBy = nil
            let check = LawnCheck(analysis: analysis, mode: CheckMode(rawValue: item.mode) ?? .lawn, spot: item.spot, photo: item.photo)
            check.id = item.id
            check.date = item.date
            check.answerRaw = item.answer ?? ""
            check.fedAgain = item.fedAgain ?? false
            context.insert(check)
            counts.checks += 1
        }
        for item in marks where !haveMarks.contains(item.key) {
            context.insert(CareMark(key: item.key, date: item.date, nitrogen: item.nitrogen ?? 0))
            counts.marks += 1
        }
        for item in entries where !haveEntries.contains(item.id) {
            let entry = DiaryEntry(kind: DiaryKind(rawValue: item.kind) ?? .other, date: item.date, note: item.note, nitrogen: item.nitrogen ?? 0)
            entry.id = item.id
            context.insert(entry)
            counts.entries += 1
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        if !answers.isEmpty {
            let isFresh = haveChecks.isEmpty && haveMarks.isEmpty && haveEntries.isEmpty
            OnboardingStore.save(OnboardingAnswers(values: Self.merged(own: OnboardingStore.load().values, backup: answers, isFresh: isFresh)))
        }
        PackValue.restore(packValues)
        SpotArea.restore(spotAreas ?? [:])
        FeedPacks.restore(feedPacks ?? [:])
        Stand.bump()
        return counts
    }
}

extension Backup.Check {
    init(_ check: LawnCheck) {
        self.init(id: check.id, date: check.date, mode: check.modeRaw, spot: check.spot, headline: check.headline,
                  analysis: check.analysisData, photo: check.photo, answer: check.answerRaw, fedAgain: check.fedAgain)
    }
}

extension Backup.Mark {
    init(_ mark: CareMark) { self.init(key: mark.key, date: mark.date, nitrogen: mark.nitrogen) }
}

extension Backup.Entry {
    init(_ entry: DiaryEntry) {
        self.init(id: entry.id, date: entry.date, kind: entry.kindRaw, note: entry.note, nitrogen: entry.nitrogen)
    }
}

// MARK: - Befund als Text

/// Der Befund zum Weitergeben (Nachbar, Gärtner, Notiz). Ohne Foto, ohne Mengen, ohne Mittel.
enum FindingText {
    static func make(_ analysis: LawnAnalysis, date: Date, spot: String, context: [String] = []) -> String {
        var lines = [T("share.finding.title", date.shortDay)]
        if !spot.isEmpty { lines.append(T("share.finding.spot", spot)) }
        lines.append("")
        lines.append(analysis.headline)
        lines += context
        for problem in analysis.problems {
            lines.append("")
            lines.append(problem.title.capitalizedFirst)
            for cause in problem.causes {
                lines.append("• " + cause.name.capitalizedFirst + " (" + T("likelihood.\(cause.level.rawValue)") + ")")
                if !cause.check.isEmpty { lines.append("  " + T("share.finding.check") + " " + cause.check) }
            }
        }
        if !analysis.weeds.isEmpty {
            lines.append("")
            lines.append(T("share.finding.weeds") + " " + analysis.weeds.map { weed in
                [weed.name, T("confidence.\(weed.confidence)"), weed.warning.short].compactMap { $0 }.joined(separator: ", ")
            }.joined(separator: "; "))
            if let note = StepNotes.plants(analysis.weeds, digs: false) { lines.append(note) }
            lines.append(T("safety.never"))
        }
        if analysis.showsFungus { lines.append(T("safety.fungus")) }
        if analysis.mayBePoisonous == true { lines.append(T("safety.possible")) }
        lines.append("")
        lines.append(T("share.finding.footer"))
        return lines.joined(separator: "\n")
    }
}
