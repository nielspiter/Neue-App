import Foundation
import Observation
import UIKit

/// Speichert alle Daten als eine JSON-Datei im Ordner „Application Support“ der App, mit Dateischutz
/// „complete“ (nur lesbar, solange das iPhone entsperrt ist). Kein iCloud: Der Ordner wird von der
/// Geräte-Sicherung ausgenommen; gesichert wird nur über die eigene Datensicherung (Datei zum Selbst-Speichern).
@MainActor
@Observable
final class DataStore {
    private(set) var data: AppData
    private let folder: URL
    let holidayFile: SchoolHolidayFile?

    /// - Parameter folder: Ordner für die Daten; nil = Application Support/Pendelplan. Tests geben einen eigenen Ordner.
    init(folder: URL? = nil, holidayFile: SchoolHolidayFile? = SchoolHolidayFile.load()) {
        let base = folder ?? DataStore.defaultFolder
        self.folder = base
        self.holidayFile = holidayFile
        DataStore.prepare(base)
        if let raw = try? Data(contentsOf: base.appendingPathComponent(DataStore.fileName)),
           let decoded = try? JSONDecoder.store.decode(AppData.self, from: raw) {
            data = decoded
        } else {
            data = AppData()
        }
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

    /// Ändern und sofort speichern.
    func update(_ change: (inout AppData) -> Void) {
        change(&data)
        save()
    }

    /// Alles ersetzen (Datensicherung einlesen).
    func replace(with newData: AppData) {
        data = newData
        save()
    }

    func save() {
        guard let encoded = try? JSONEncoder.store.encode(data) else { return }
        try? encoded.write(to: fileURL, options: [.atomic, .completeFileProtection])
    }

    /// Löscht alle Daten und Belegfotos.
    func deleteAll() {
        data = AppData()
        let manager = FileManager.default
        try? manager.removeItem(at: folder.appendingPathComponent("Belege", isDirectory: true))
        DataStore.prepare(folder)
        save()
    }

    // MARK: Belegfotos

    func saveReceipt(_ image: UIImage) -> String? {
        guard let jpeg = image.jpegData(compressionQuality: 0.7) else { return nil }
        let name = UUID().uuidString + ".jpg"
        let url = folder.appendingPathComponent("Belege", isDirectory: true).appendingPathComponent(name)
        do {
            try jpeg.write(to: url, options: [.atomic, .completeFileProtection])
            return name
        } catch {
            return nil
        }
    }

    func receiptImage(_ name: String?) -> UIImage? {
        guard let name else { return nil }
        let url = folder.appendingPathComponent("Belege", isDirectory: true).appendingPathComponent(name)
        return (try? Data(contentsOf: url)).flatMap(UIImage.init(data:))
    }

    // MARK: Abgeleitete Werte

    /// Ferienzeiten für die Aufteilung: aus der Daten-Datei (Bundesland) und eigene.
    var holidayRanges: [DayRange] {
        var ranges = data.ownHolidays
        if let state = data.state, let file = holidayFile { ranges += file.ranges(for: state) }
        return ranges
    }

    var calculator: PlanCalculator? {
        guard let plan = data.plan else { return nil }
        return PlanCalculator(plan: plan, swaps: data.swaps, holidays: holidayRanges, split: data.holidaySplit)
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

    var balance: ExpenseBalance { ExpenseBalance(data.expenses) }

    /// Mitgabe-Liste für Übergaben.
    var packItems: [PackItem] { data.packList ?? [] }

    var pendingSwaps: [SwapRequest] { data.swaps.filter { $0.response == .pending } }
    var openExpenses: [Expense] { data.expenses.filter { $0.status == .open } }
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
