import Foundation
import SwiftData
import PhotoCore
import UserNotifications

/// Eigener Ordner für Dateien zum Teilen (PDF, Tabelle, Sicherung). Nach dem Teilen und beim Löschen aller Daten wird er geleert,
/// damit keine Kopie der Sammlung liegen bleibt.
enum Ablage {
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("Ausgabe", isDirectory: true) }

    static func file(_ name: String) throws -> URL {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent(name.replacingOccurrences(of: "/", with: "-"))
    }

    static func clear() { try? FileManager.default.removeItem(at: folder) }
}

/// „Alle Daten löschen“: Stücke, Möbel, Personen der Aufteilung, Fragen, Fotos, Regale, Abzeichen, eigene Einstellungen und Dateien zum Teilen.
/// Bleiben: Sprache, Abo und die schon verbrauchten Gratis-Einschätzungen (steht in der Rückfrage).
@MainActor
enum Loeschen {
    static let ownKeys = ["fundwert.collectionMode", "fundwert.sort", "fundwert.shelf", "fundwert.group", "fundwert.shelfRead", Erstangebot.key,
                          LookVariant.storageKey]

    /// Alles oder nichts: Scheitert es, sind alle Stücke noch da. `write` gibt es nur für Tests.
    static func alles(context: ModelContext, badges: BadgeStore, defaults: UserDefaults = .standard,
                      write: ((ModelContext) throws -> Void)? = nil) throws {
        var mitteilungen: [String] = []
        do {
            for find in try context.fetch(FetchDescriptor<Find>()) { context.delete(find) }
            for piece in try context.fetch(FetchDescriptor<Piece>()) {
                mitteilungen.append("listed-" + piece.id.uuidString)
                context.delete(piece)
            }
            for heir in try context.fetch(FetchDescriptor<Heir>()) { context.delete(heir) }
            if let write { try write(context) } else { try context.save() }
        } catch {
            context.rollback()
            throw error
        }
        Reminders.cancel(mitteilungen)
        // Auch eine schon zugestellte Mitteilung nennt das Möbel mit Namen.
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: mitteilungen)
        badges.reset()
        ownKeys.forEach { defaults.removeObject(forKey: $0) }
        Ablage.clear()
        Bildlager.leeren()
    }
}

/// Sicherung der Sammlung als eine Datei (kostenlos). Die Datei bleibt beim Nutzer: er legt sie selbst ab,
/// z. B. in „Dateien“ oder iCloud Drive. Estimaro lädt sie nirgends hoch.
enum Backup {
    struct Entry: Codable {
        var id: UUID
        var createdAt: Date
        var title: String
        var analysisData: Data?
        var photo: Data?
        var evidenceData: Data?
        var checkedRaw: String
        var stageRaw: Int
        var decisionRaw: String
        var inCollection: Bool
        var askingPrice: Double
        var paidPrice: Double
        var appraisedValue: Double
        var notes: String
        var ownerFacts: String
        var questionsData: Data?
        /// Ab Fassung 2: selbst nachgesehener Wert (fehlt in älteren Dateien).
        var checkedValue: Double?
        /// Ab 4.12.: eigenes Regal (fehlt in älteren Dateien).
        var shelf: String?
        /// Ab 22.12.: eigene Rückmeldung zur Spanne (fehlt in älteren Dateien).
        var valueFeedback: String?
        /// Ab 24.12.: Nachlass aufteilen (fehlt in älteren Dateien).
        var heirRaw: String?
        var wishRaw: String?
        /// Ab 28.12.: weitere Fotos und Kennzeichen für ein Beispiel (fehlen in älteren Dateien).
        var morePhotosData: Data?
        var beispiel: Bool?
        var klaerungRaw: String?
    }

    /// Person aus „Nachlass aufteilen“.
    struct HeirEntry: Codable {
        var id: UUID
        var createdAt: Date
        var name: String
        var weight: Int
    }

    /// Möbelstück aus dem Bereich Möbel (alle eigenen Angaben, Foto, Einschätzung).
    struct PieceEntry: Codable {
        var id: UUID
        var createdAt: Date
        var title: String
        var analysisData: Data?
        var photo: Data?
        var photoCount: Int
        var decisionRaw: String
        var planRaw: String
        var doItYourself: Bool
        var width: Double
        var height: Double
        var depth: Double
        var ownMaker: String
        var ownEra: String
        var ownNote: String
        var askingPrice: Double
        var channel: String
        var listedAt: Date?
        var soldPrice: Double
        var soldAt: Date?
        var workDone: Bool
        var ownCondition: String
        var ownCost: Double
        var listingEdited: String
        var purchasePrice: Double
        var purchaseDate: Date?
        /// Ab 24.12.: Nachlass aufteilen (fehlt in älteren Dateien).
        var heirRaw: String?
        var wishRaw: String?
        /// Ab 28.12.: weitere Fotos und Kennzeichen für ein Beispiel (fehlen in älteren Dateien).
        var morePhotosData: Data?
        var beispiel: Bool?
        var klaerungRaw: String?
        var checkedValue: Double?
    }

    struct File: Codable {
        var app = "Fundwert"
        var version = 2
        var exportedAt: Date
        var finds: [Entry]
        /// Ab Version 2; fehlt in älteren Sicherungen.
        var pieces: [PieceEntry]?
        /// Ab 24.12.: Personen der Aufteilung; fehlt in älteren Sicherungen.
        var heirs: [HeirEntry]?
        /// Beim Lesen: Einträge, die sich nicht lesen ließen. Steht nicht in der Datei.
        var unlesbar = 0

        enum CodingKeys: String, CodingKey { case app, version, exportedAt, finds, pieces, heirs }

        init(exportedAt: Date, finds: [Entry], pieces: [PieceEntry]? = nil, heirs: [HeirEntry]? = nil) {
            self.exportedAt = exportedAt
            self.finds = finds
            self.pieces = pieces
            self.heirs = heirs
        }

        /// Ein beschädigter Eintrag macht nicht die ganze Sicherung unbrauchbar: Er wird übersprungen und gezählt.
        init(from decoder: Decoder) throws {
            let box = try decoder.container(keyedBy: CodingKeys.self)
            app = try box.decode(String.self, forKey: .app)
            version = try box.decode(Int.self, forKey: .version)
            exportedAt = try box.decode(Date.self, forKey: .exportedAt)
            let findList = try box.decode([Einzeln<Entry>].self, forKey: .finds)
            let pieceList = try box.decodeIfPresent([Einzeln<PieceEntry>].self, forKey: .pieces)
            let heirList = try box.decodeIfPresent([Einzeln<HeirEntry>].self, forKey: .heirs)
            finds = findList.compactMap(\.wert)
            pieces = pieceList?.compactMap(\.wert)
            heirs = heirList?.compactMap(\.wert)
            let findsLost: Int = findList.count - finds.count
            let piecesLost: Int = (pieceList?.count ?? 0) - (pieces?.count ?? 0)
            let heirsLost: Int = (heirList?.count ?? 0) - (heirs?.count ?? 0)
            unlesbar = findsLost + piecesLost + heirsLost
        }
    }

    /// Ein Eintrag, der beim Lesen scheitern darf.
    private struct Einzeln<Wert: Decodable>: Decodable {
        let wert: Wert?
        init(from decoder: Decoder) throws { wert = try? Wert(from: decoder) }
    }

    /// Was beim Einspielen passiert ist.
    struct Ergebnis: Equatable {
        var neu = 0
        /// Einträge, die sich nicht lesen ließen.
        var unlesbar = 0
        /// Möbel, die noch zum Verkauf stehen und deren Erinnerung in der Zukunft liegt.
        var erinnerungen: [Erinnerung] = []

        var meldung: String {
            let first = neu == 0 ? (unlesbar == 0 ? T("backup.restored.none") : "") : TZ("backup.restored", neu, neu)
            return [first, unlesbar == 0 ? "" : TZ("backup.unreadable", unlesbar, unlesbar)].filter { !$0.isEmpty }.joined(separator: " ")
        }
    }

    struct Erinnerung: Equatable {
        let id: String
        let name: String
        let am: Date
    }

    /// Zehn Tage nach dem Inserieren, 18 Uhr, wie `Reminders.scheduleOnce(afterDays:)`; `nil`, wenn nichts mehr zu erinnern ist.
    static func erinnerung(_ piece: Piece, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Erinnerung? {
        guard piece.decision == .sell, !piece.beispiel, let listed = piece.listedAt,
              let day = calendar.date(byAdding: .day, value: 10, to: listed),
              let date = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day), date > now else { return nil }
        return Erinnerung(id: "listed-" + piece.id.uuidString, name: piece.title, am: date)
    }

    /// Erinnerungen ans Inserat stecken nicht in der Sicherung und werden deshalb neu gesetzt.
    static func setze(_ erinnerungen: [Erinnerung]) async {
        guard !erinnerungen.isEmpty, await Reminders.requestPermission() else { return }
        for item in erinnerungen {
            await Reminders.scheduleOnce(id: item.id, at: item.am, title: T("mw.reminder.title"), body: T("mw.reminder.body", item.name))
        }
    }

    static func entry(_ p: Piece) -> PieceEntry {
        PieceEntry(id: p.id, createdAt: p.createdAt, title: p.title, analysisData: p.analysisData, photo: p.photo,
                   photoCount: p.photoCount, decisionRaw: p.decisionRaw, planRaw: p.planRaw, doItYourself: p.doItYourself,
                   width: p.width, height: p.height, depth: p.depth, ownMaker: p.ownMaker, ownEra: p.ownEra,
                   ownNote: p.ownNote, askingPrice: p.askingPrice, channel: p.channel, listedAt: p.listedAt,
                   soldPrice: p.soldPrice, soldAt: p.soldAt, workDone: p.workDone, ownCondition: p.ownCondition,
                   ownCost: p.ownCost, listingEdited: p.listingEdited, purchasePrice: p.purchasePrice,
                   purchaseDate: p.purchaseDate, heirRaw: p.heirRaw, wishRaw: p.wishRaw,
                   morePhotosData: p.morePhotosData, beispiel: p.beispiel, klaerungRaw: p.klaerungRaw, checkedValue: p.checkedValue)
    }

    static func entry(_ find: Find) -> Entry {
        Entry(id: find.id, createdAt: find.createdAt, title: find.title, analysisData: find.analysisData,
              photo: find.photo, evidenceData: find.evidenceData, checkedRaw: find.checkedRaw, stageRaw: find.stageRaw,
              decisionRaw: find.decisionRaw, inCollection: find.inCollection, askingPrice: find.askingPrice,
              paidPrice: find.paidPrice, appraisedValue: find.appraisedValue, notes: find.notes, ownerFacts: find.ownerFacts,
              questionsData: find.questionsData, checkedValue: find.checkedValue, shelf: find.shelf,
              valueFeedback: find.valueFeedback, heirRaw: find.heirRaw, wishRaw: find.wishRaw,
              morePhotosData: find.morePhotosData, beispiel: find.beispiel, klaerungRaw: find.klaerungRaw)
    }

    static func encode(_ finds: [Find], pieces: [Piece] = [], heirs: [Heir] = [], now: Date = .now) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let people = heirs.map { HeirEntry(id: $0.id, createdAt: $0.createdAt, name: $0.name, weight: $0.weight) }
        let file = File(exportedAt: now, finds: finds.map { entry($0) }, pieces: pieces.map { entry($0) }, heirs: people)
        return try encoder.encode(file)
    }

    static func decode(_ data: Data) throws -> File {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let file = try decoder.decode(File.self, from: data)
        guard file.app == "Fundwert" else { throw CocoaError(.fileReadCorruptFile) }
        return file
    }

    /// Schreibt die Sicherung in eine Datei zum Teilen oder Ablegen.
    static func write(_ finds: [Find], pieces: [Piece] = [], heirs: [Heir] = [], now: Date = .now) throws -> URL {
        let day = now.formatted(.iso8601.year().month().day())
        let url = try Ablage.file("Estimaro-Sicherung-\(day).json")
        try encode(finds, pieces: pieces, heirs: heirs, now: now).write(to: url, options: .atomic)
        return url
    }

    /// Fügt Stücke (Fundstücke und Möbel) aus einer Sicherung hinzu, die es noch nicht gibt.
    /// Gibt die Zahl der neuen Stücke zurück.
    @discardableResult
    static func restore(_ file: File, existing: Set<UUID>, into context: ModelContext) -> Int {
        spieleEin(file, existing: existing, into: context).neu
    }

    static func spieleEin(_ file: File, existing: Set<UUID>, into context: ModelContext, now: Date = .now) -> Ergebnis {
        var ergebnis = Ergebnis(unlesbar: file.unlesbar)
        // Personen zuerst, ohne Doppelte; sie zählen nicht als Stücke.
        let known = Set(((try? context.fetch(FetchDescriptor<Heir>())) ?? []).map(\.id))
        for person in file.heirs ?? [] where !known.contains(person.id) {
            let heir = Heir(name: person.name, weight: person.weight)
            heir.id = person.id
            heir.createdAt = person.createdAt
            context.insert(heir)
        }
        for e in file.pieces ?? [] where !existing.contains(e.id) {
            guard let data = e.analysisData,
                  let analysis = try? JSONDecoder().decode(FurnitureAppraisal.self, from: data) else {
                ergebnis.unlesbar += 1
                continue
            }
            let p = Piece(analysis: analysis, photo: e.photo, photoCount: e.photoCount)
            p.id = e.id; p.createdAt = e.createdAt; p.title = e.title; p.decisionRaw = e.decisionRaw
            p.planRaw = e.planRaw; p.doItYourself = e.doItYourself; p.width = e.width; p.height = e.height
            p.depth = e.depth; p.ownMaker = e.ownMaker; p.ownEra = e.ownEra; p.ownNote = e.ownNote
            p.askingPrice = e.askingPrice; p.channel = e.channel; p.listedAt = e.listedAt; p.soldPrice = e.soldPrice
            p.soldAt = e.soldAt; p.workDone = e.workDone; p.ownCondition = e.ownCondition; p.ownCost = e.ownCost
            p.listingEdited = e.listingEdited; p.purchasePrice = e.purchasePrice; p.purchaseDate = e.purchaseDate
            p.heirRaw = e.heirRaw ?? ""; p.wishRaw = e.wishRaw ?? ""
            p.morePhotosData = e.morePhotosData; p.beispiel = e.beispiel ?? false
            p.klaerungRaw = e.klaerungRaw ?? ""
            p.checkedValue = e.checkedValue ?? 0
            context.insert(p)
            ergebnis.neu += 1
            if let item = erinnerung(p, now: now) { ergebnis.erinnerungen.append(item) }
        }
        for entry in file.finds where !existing.contains(entry.id) {
            guard let data = entry.analysisData,
                  let analysis = try? JSONDecoder().decode(AntiqueAnalysis.self, from: data) else {
                ergebnis.unlesbar += 1
                continue
            }
            let find = Find(analysis: analysis, photo: entry.photo, askingPrice: entry.askingPrice)
            find.id = entry.id
            find.createdAt = entry.createdAt
            find.title = entry.title
            find.evidenceData = entry.evidenceData
            find.checkedRaw = entry.checkedRaw
            find.stageRaw = entry.stageRaw
            find.decisionRaw = entry.decisionRaw
            find.inCollection = entry.inCollection
            find.paidPrice = entry.paidPrice
            find.appraisedValue = entry.appraisedValue
            find.notes = entry.notes
            find.ownerFacts = entry.ownerFacts
            find.questionsData = entry.questionsData
            find.checkedValue = entry.checkedValue ?? 0
            find.shelf = entry.shelf ?? ""
            find.valueFeedback = entry.valueFeedback ?? ""
            find.heirRaw = entry.heirRaw ?? ""
            find.wishRaw = entry.wishRaw ?? ""
            find.morePhotosData = entry.morePhotosData
            find.beispiel = entry.beispiel ?? false
            find.klaerungRaw = entry.klaerungRaw ?? ""
            context.insert(find)
            ergebnis.neu += 1
        }
        return ergebnis
    }
}
