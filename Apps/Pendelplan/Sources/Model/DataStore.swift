import Foundation
import Observation
import UIKit

/// Speichert alle Daten als eine JSON-Datei im Ordner „Application Support“ der App, mit Dateischutz
/// „complete“ (nur lesbar, solange das iPhone entsperrt ist). Kein iCloud: Der Ordner wird von der
/// Geräte-Sicherung ausgenommen; gesichert wird nur über die eigene Datensicherung (Datei zum Selbst-Speichern).
@MainActor
@Observable
final class DataStore {
    enum LoadState: Equatable {
        case ready
        /// Datei vorhanden, aber gerade nicht lesbar (iPhone gesperrt). Es wird nichts geschrieben, bis sie gelesen ist.
        case waiting
    }

    private(set) var data = AppData()
    private(set) var loadState: LoadState = .ready
    /// Die Datei war beschädigt. Sie liegt unverändert daneben, die App beginnt leer.
    var foundDamagedFile = false
    /// Das letzte Speichern ist fehlgeschlagen (z. B. Speicher voll).
    var saveFailed = false
    /// Der Stand im Speicher ist noch nicht in der Datei. Anders als `saveFailed` bleibt das, wenn der Hinweis weggetippt ist.
    @ObservationIgnored private var isUnsaved = false
    /// Nach dem Löschen steht „Rückgängig“ da, bis es jemand nutzt, schließt oder etwas anderes ändert.
    private(set) var undoOffer: UndoOffer?

    struct UndoOffer: Identifiable {
        let id = UUID()
        let text: String
        /// Der Stand davor.
        let before: AppData
    }
    /// „Jetzt“ für alle Ansichten: `tick()` stellt sie weiter, damit Heute auch über Mitternacht stimmt.
    private(set) var now = Date()
    private let folder: URL
    let holidayFile: SchoolHolidayFile?

    /// - Parameter folder: Ordner für die Daten; nil = Application Support/Pendelplan. Tests geben einen eigenen Ordner.
    init(folder: URL? = nil, holidayFile: SchoolHolidayFile? = SchoolHolidayFile.load()) {
        let base = folder ?? DataStore.defaultFolder
        self.folder = base
        self.holidayFile = holidayFile
        DataStore.prepare(base)
        load()
    }

    static let fileName = "pendelplan.json"

    static var defaultFolder: URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return support.appendingPathComponent("Pendelplan", isDirectory: true)
    }

    private static func prepare(_ folder: URL) {
        let manager = FileManager.default
        try? manager.createDirectory(at: folder, withIntermediateDirectories: true,
                                     attributes: [.protectionKey: FileProtectionType.complete])
        try? manager.createDirectory(at: folder.appendingPathComponent("Belege", isDirectory: true),
                                     withIntermediateDirectories: true,
                                     attributes: [.protectionKey: FileProtectionType.complete])
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var url = folder
        try? url.setResourceValues(values)
    }

    var fileURL: URL { folder.appendingPathComponent(DataStore.fileName) }
    private var receiptFolder: URL { folder.appendingPathComponent("Belege", isDirectory: true) }

    // MARK: Laden und Sichern

    /// Liest die Datei. iOS startet Apps manchmal im Voraus, während das iPhone gesperrt ist; die Datei ist dann nicht
    /// lesbar. Das darf nie wie „keine Daten“ aussehen, sonst würde der nächste Eintrag alles überschreiben.
    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            loadState = .ready
            return
        }
        guard let raw = try? Data(contentsOf: fileURL) else {
            loadState = .waiting
            return
        }
        if let decoded = try? JSONDecoder.store.decode(AppData.self, from: raw) {
            data = decoded
        } else {
            let copy = folder.appendingPathComponent("beschaedigt-\(CivilDay(Date()).iso)-\(UUID().uuidString.prefix(6)).json")
            // Umbenennen braucht keinen freien Speicher. Geht selbst das nicht, wird nichts darüber geschrieben.
            do {
                try FileManager.default.moveItem(at: fileURL, to: copy)
            } catch {
                loadState = .waiting
                return
            }
            foundDamagedFile = true
            // Die Belegfotos gehören zur beschädigten Datei: beiseitelegen, sonst räumt die nächste Ausgabe sie als verwaist weg.
            let kept = folder.appendingPathComponent("Belege-zu-\(copy.deletingPathExtension().lastPathComponent)", isDirectory: true)
            try? FileManager.default.moveItem(at: receiptFolder, to: kept)
            DataStore.prepare(folder)
        }
        loadState = .ready
        Money2.currency = data.currency ?? "EUR"
    }

    /// Beim Öffnen der App aufrufen: holt ein Laden nach, das vorher nicht ging.
    func loadIfWaiting() {
        if loadState == .waiting { load() }
    }

    /// Uhr weiterstellen (jede Minute, beim Öffnen und um Mitternacht).
    func tick(_ date: Date = Date()) {
        if !isFrozen { now = date }
    }

    /// Beispieldaten für Bildschirmfotos und Tests haben ein festes Datum; die Uhr bleibt dann stehen.
    private(set) var isFrozen = false
    func freeze(at date: Date) {
        now = date
        isFrozen = true
    }

    var today: CivilDay { CivilDay(now) }
    var nowMinutes: Int {
        let parts = CivilDay.calendar.dateComponents([.hour, .minute], from: now)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    /// Ändern und sofort speichern. Dabei wird festgehalten, wann Einträge angelegt und geändert wurden.
    func update(_ change: (inout AppData) -> Void) {
        apply(change, recordsTimes: true)
    }

    private func apply(_ change: (inout AppData) -> Void, recordsTimes: Bool) {
        loadIfWaiting()
        guard loadState == .ready else {
            saveFailed = true
            return
        }
        undoOffer = nil
        let before = data
        change(&data)
        if recordsTimes { data.recordTimes(since: before, at: isFrozen ? now : Date()) }
        Money2.currency = data.currency ?? "EUR"
        save()
    }

    /// Löschen oder eine Anfrage beantworten, mit „Rückgängig“ statt Nachfrage.
    func remove(_ text: String, _ change: (inout AppData) -> Void) {
        let before = data
        update(change)
        if loadState == .ready { undoOffer = UndoOffer(text: text, before: before) }
    }

    /// Holt das zuletzt Gelöschte zurück, an seinen alten Platz.
    func undo() {
        guard let offer = undoOffer else { return }
        apply({ $0 = offer.before }, recordsTimes: false)
    }

    func dismissUndo() {
        undoOffer = nil
        removeOrphanReceipts()
    }

    /// Ferienaufteilung, Bundesland oder eigene Ferien ändern: gilt ab heute, vergangene Nächte bleiben.
    func changeHolidays(_ change: (inout AppData) -> Void) {
        let today = self.today
        update { $0.changeHolidays(on: today, change) }
    }

    /// Alles ersetzen (Datensicherung einlesen). Belegfotos sind nicht in der Sicherung: Verweise ohne Foto fallen weg,
    /// Fotos ohne Ausgabe werden gelöscht.
    func replace(with newData: AppData) {
        // Die Sicherung bringt ihre eigenen Zeiten mit: Nichts davon gilt als heute angelegt oder geändert.
        apply({ data in
            data = newData
            for index in data.expenses.indices {
                guard let name = data.expenses[index].receiptFile else { continue }
                let file = receiptFolder.appendingPathComponent(name).path
                if !FileManager.default.fileExists(atPath: file) { data.expenses[index].receiptFile = nil }
            }
        }, recordsTimes: false)
        removeOrphanReceipts()
    }

    private func save() {
        do {
            let encoded = try JSONEncoder.store.encode(data)
            try encoded.write(to: fileURL, options: [.atomic, .completeFileProtection])
            saveFailed = false
            isUnsaved = false
        } catch {
            saveFailed = true
            isUnsaved = true
        }
    }

    /// Löscht den ganzen Ordner: Daten, Belegfotos und eine beiseitegelegte beschädigte Datei.
    func deleteAll() {
        try? FileManager.default.removeItem(at: folder)
        DataStore.prepare(folder)
        data = AppData()
        undoOffer = nil
        loadState = .ready
        foundDamagedFile = false
        Money2.currency = "EUR"
        save()
    }

    // MARK: Belegfotos

    func saveReceipt(_ image: UIImage) -> String? {
        guard let jpeg = image.jpegData(compressionQuality: 0.7) else { return nil }
        let name = UUID().uuidString + ".jpg"
        do {
            try jpeg.write(to: receiptFolder.appendingPathComponent(name), options: [.atomic, .completeFileProtection])
            return name
        } catch {
            saveFailed = true
            return nil
        }
    }

    func receiptImage(_ name: String?) -> UIImage? {
        guard let name else { return nil }
        return (try? Data(contentsOf: receiptFolder.appendingPathComponent(name))).flatMap(UIImage.init(data:))
    }

    /// Ausgabe samt Belegfoto sichern. false = das Foto ließ sich nicht schreiben: Dann bleibt alles, wie es war,
    /// und das Blatt bleibt offen.
    func saveExpense(_ expense: Expense, photo: UIImage?) -> Bool {
        var saved = expense
        if let photo {
            guard let name = saveReceipt(photo) else {
                saveFailed = false // Die Meldung zeigt das offene Blatt selbst.
                return false
            }
            saved.receiptFile = name
        }
        update { data in
            if let index = data.expenses.firstIndex(where: { $0.id == saved.id }) {
                data.expenses[index] = saved
            } else {
                data.expenses.append(saved)
            }
        }
        removeOrphanReceipts()
        return true
    }

    func deleteExpense(_ id: UUID) {
        update { $0.expenses.removeAll { $0.id == id } }
        removeOrphanReceipts()
    }

    /// Entfernt Belegfotos, zu denen es keine Ausgabe mehr gibt.
    func removeOrphanReceipts() {
        // Solange die Datei den alten Stand hat, gehören seine Fotos noch dazu.
        guard loadState == .ready, !saveFailed, !isUnsaved else { return }
        // Was „Rückgängig“ zurückholen kann, behält sein Foto.
        let used = Set((data.expenses + (undoOffer?.before.expenses ?? [])).compactMap(\.receiptFile))
        let files = (try? FileManager.default.contentsOfDirectory(at: receiptFolder, includingPropertiesForKeys: nil)) ?? []
        for file in files where !used.contains(file.lastPathComponent) {
            try? FileManager.default.removeItem(at: file)
        }
    }

    // MARK: Abgeleitete Werte

    /// Ferienzeiten für die Aufteilung: eigene zuerst (sie gehen vor), dann die aus der Daten-Datei (Bundesland).
    private func ranges(_ rule: HolidayRule) -> [DayRange] {
        var ranges = rule.own
        if let state = rule.state, let file = holidayFile { ranges += file.ranges(for: state) }
        return ranges
    }

    var calculator: PlanCalculator? { calculator(for: data) }

    /// Rechnung für einen Stand der Daten, auch für einen, der noch nicht gesichert ist (Vorschau).
    func calculator(for data: AppData) -> PlanCalculator? {
        guard let plan = data.plan else { return nil }
        let past = (data.pastHolidays ?? []).map { PastHolidays(split: $0.rule.split, holidays: ranges($0.rule), until: $0.until) }
        return PlanCalculator(plan: plan, swaps: data.swaps, holidays: ranges(data.holidayRule), split: data.holidaySplit,
                              past: data.pastPlans ?? [], pastHolidays: past)
    }

    func name(_ role: ParentRole) -> String {
        switch role {
        case .me: return T("parent.me")
        case .other:
            let name = data.otherParentName.trimmingCharacters(in: .whitespacesAndNewlines)
            return name.isEmpty ? T("parent.other") : name
        }
    }

    var names: ParentNames { ParentNames(me: name(.me), other: name(.other)) }

    /// „Du“ und „Jana“: Beschriftung der Häuser.
    var houseNames: ParentNames { ParentNames(me: T("bar.me"), other: name(.other)) }

    /// Eigener Name, falls eingetragen.
    var ownName: String { (data.ownName ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Namen für alles, was Dritte lesen (Bericht, Kalenderdatei): nie „ich“ oder „mir“.
    var publicNames: ParentNames {
        ParentNames(me: ownName.isEmpty ? T("report.parent.me") : ownName, other: name(.other))
    }

    /// Eingetragene Vornamen.
    var childNames: [String] {
        data.children.map { $0.name.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    /// „bei dir“ / „bei Jana“
    func place(_ role: ParentRole) -> String { role == .me ? T("at.you") : T("at.other", name(.other)) }
    /// „zu dir“ / „zu Jana“
    func destination(_ role: ParentRole) -> String { role == .me ? T("to.you") : T("to.other", name(.other)) }

    var balance: ExpenseBalance { ExpenseBalance(data.expenses) }

    /// Mitgabe-Liste für Übergaben.
    var packItems: [PackItem] { data.packList ?? [] }

    /// Wünsche ohne Antwort, die noch nicht vorbei sind.
    var pendingSwaps: [SwapRequest] {
        data.swaps.filter { $0.response == .pending && $0.range.end >= today }.sorted { $0.day < $1.day }
    }
    var openExpenses: [Expense] { data.expenses.filter { $0.status == .open } }

    func events(on day: CivilDay) -> [FamilyEvent] {
        data.events.flatMap { $0.occurrences(in: DayRange(day, day)) }.sorted { ($0.startMinutes ?? -1) < ($1.startMinutes ?? -1) }
    }

    /// Kommende Termine; von einer Reihe nur der nächste.
    var upcomingEvents: [FamilyEvent] {
        data.events.compactMap { $0.next(from: today) }
            .sorted { ($0.day, $0.startMinutes ?? -1) < ($1.day, $1.startMinutes ?? -1) }
    }
}

extension JSONEncoder {
    static var store: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }
}

extension JSONDecoder {
    static var store: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
