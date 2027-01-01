import UIKit
import SwiftData
import UserNotifications
import PhotoCore

/// Vollständige Sicherungsdatei mit allen Räumen, Einträgen, Fotos und Belegen.
/// Der Nutzer legt sie selbst ab (z. B. in "Dateien" oder iCloud Drive), Habgut hat keinen Server.
/// Das Format ist versioniert und wird getestet, damit kein Update alte Sicherungen unlesbar macht.
struct BackupFile: Codable, Equatable {
    static let currentVersion = 1
    static let fileExtension = "habgut"

    var version: Int
    var createdAt: Date
    var livingArea: Double
    var insuredSum: Double
    var rooms: [RoomRecord]
    /// Offene Schadensakte; ältere Sicherungen haben das Feld nicht.
    var claim: ClaimDraft? = nil

    struct RoomRecord: Codable, Equatable {
        var id: UUID
        var kind: String
        var name: String
        var createdAt: Date
        var lastScanAt: Date?
        var items: [ItemRecord]
        /// Raumfotos; ältere Sicherungen haben das Feld nicht.
        var photos: [Data]? = nil
        /// Aufnahmezeit je Raumfoto; ältere Sicherungen haben das Feld nicht.
        var photoDates: [Date]? = nil
    }

    struct ItemRecord: Codable, Equatable {
        var id: UUID
        var name: String
        var category: String
        var brandModel: String
        var serial: String
        var serialHint: String
        var quantity: Int
        var condition: String
        var aiLow: Double
        var aiHigh: Double
        var aiConfidence: String
        var aiReason: String
        var aiValuable: Bool
        var ownNewValue: Double?
        var purchasePrice: Double?
        var purchaseDate: Date?
        /// Seit Fassung 1 optional ergänzt; ältere Sicherungen haben das Feld nicht.
        var warrantyUntil: Date?
        var note: String
        var photo: Data?
        /// Weitere Fotos; ältere Sicherungen haben das Feld nicht.
        var morePhotos: [Data]?
        var receipt: Data?
        var createdAt: Date
        /// false, wenn die Anzahl nur aus dem Foto gezählt ist; fehlt (nil) bei bestätigter Anzahl und in älteren Sicherungen.
        var quantityConfirmed: Bool? = nil
        /// true, wenn es den Beleg nicht mehr gibt; sonst nicht in der Datei.
        var receiptUnavailable: Bool? = nil
        /// Form und Lage im Modell der Wohnung; ältere Sicherungen haben beides nicht.
        var shape: String? = nil
        var spotX: Int? = nil
        /// Alles ab hier ist später dazugekommen und fehlt, wenn es nicht zutrifft.
        /// Betrag vom Beleg für alle Stücke; fehlt, wenn der Preis von Hand kommt.
        var receiptTotal: Double? = nil
        var foreignPrice: Double? = nil
        var foreignCurrency: String? = nil
        var warrantySuggested: Bool? = nil
        /// Weitere Seiten einer PDF-Rechnung; auch leer vorhanden, wenn sie nur eine Seite hat.
        var receiptMore: [Data]? = nil
        /// true, wenn die Garantie-Erinnerung für dieses Stück abgestellt ist.
        var warrantyReminderOff: Bool? = nil
    }

    enum Failure: Error { case unreadable, newerVersion }

    static func make(rooms: [Room], livingArea: Double, insuredSum: Double, claim: ClaimDraft? = nil) -> BackupFile {
        BackupFile(
            version: currentVersion, createdAt: .now, livingArea: livingArea, insuredSum: insuredSum,
            rooms: rooms.map { room in
                RoomRecord(
                    id: room.id, kind: room.kindRaw, name: room.name, createdAt: room.createdAt, lastScanAt: room.lastScanAt,
                    items: room.items.sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }.map { ItemRecord($0) },
                    photos: room.photos.isEmpty ? nil : room.overviewPhotos,
                    photoDates: room.photos.isEmpty ? nil : room.orderedPhotos.map(\.createdAt)
                )
            },
            claim: claim
        )
    }

    func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(self)
    }

    static func decode(_ data: Data) throws -> BackupFile {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        // Erst die Fassung lesen: Eine neuere Datei kann Felder haben, die diese App nicht kennt.
        struct Head: Decodable { var version: Int }
        guard let head = try? decoder.decode(Head.self, from: data) else { throw Failure.unreadable }
        guard head.version <= currentVersion else { throw Failure.newerVersion }
        guard let file = try? decoder.decode(BackupFile.self, from: data) else { throw Failure.unreadable }
        return file
    }

    /// Vom Nutzer gewählte Datei.
    static func open(_ url: URL) throws -> BackupFile {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        return try decode(Data(contentsOf: url))
    }

    static func message(for error: Error) -> String {
        switch error as? Failure {
        case .newerVersion: return T("export.restore.newer")
        case .unreadable: return T("export.restore.failed")
        // Die Datei selbst war nicht zu lesen, etwa weil sie noch in iCloud liegt: Beschädigt ist sie deshalb nicht.
        case nil: return T("file.unopened")
        }
    }

    /// Datei zum Teilen. Als gesichert gilt die Liste erst, wenn das Teilen wirklich abgeschlossen ist (`noteSaved`).
    static func write(rooms: [Room]) -> URL? {
        let file = make(rooms: rooms, livingArea: Household.area, insuredSum: Household.insured, claim: ClaimBook.load())
        let url = Export.fileURL(T("file.backup"), ext: fileExtension)
        do {
            try file.encoded().write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    static func noteSaved() { UserDefaults.standard.set(Date.now, forKey: lastBackupKey) }

    static let lastBackupKey = "habgut.lastBackup"
    static var lastBackup: Date? { UserDefaults.standard.object(forKey: lastBackupKey) as? Date }

    /// Was das Einlesen ändern würde, ohne etwas zu ändern. `other`: Räume, Raumfotos, Versicherungssumme oder Schadensakte weichen ab.
    func preview(existing: [Room], insured: Double = Household.insured, claim current: ClaimDraft? = ClaimBook.load())
        -> (added: Int, updated: Int, other: Bool) {
        let known = Dictionary(existing.flatMap(\.items).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var added = 0
        var updated = 0
        for record in rooms {
            for entry in record.items {
                if let found = known[entry.id] {
                    if !entry.matches(found) || found.room?.id != record.id { updated += 1 }
                } else {
                    added += 1
                }
            }
        }
        let knownRooms = Dictionary(existing.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let roomsDiffer = rooms.contains { record in
            guard let room = knownRooms[record.id] else { return false }
            return room.name != record.name || room.kindRaw != record.kind || record.hasOtherPhotos(than: room)
        }
        let sumDiffers = insuredSum > 0 && insured > 0 && insuredSum != insured
        let claimDiffers = claim != nil && current != nil && claim != current
        return (added, updated, roomsDiffer || sumDiffers || claimDiffers)
    }

    /// Fotos, die nur auf dem iPhone sind und beim Ersetzen wegfielen: vom Raum, von Sachen und von Belegen.
    /// Sachen fallen nie weg; was in der Datei fehlt, bleibt.
    func lostPhotos(existing: [Room]) -> Int {
        let knownRooms = Dictionary(existing.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let known = Dictionary(existing.flatMap(\.items).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var lost = 0
        for record in rooms {
            if let room = knownRooms[record.id], record.hasOtherPhotos(than: room) {
                let kept = Set(record.photos ?? [])
                lost += room.overviewPhotos.filter { !kept.contains($0) }.count
            }
            for entry in record.items {
                guard let item = known[entry.id], !entry.matches(item) else { continue }
                let kept = Set([entry.photo, entry.receipt].compactMap { $0 } + (entry.morePhotos ?? []) + (entry.receiptMore ?? []))
                lost += (item.allPhotos + item.receiptPages).filter { !kept.contains($0) }.count
            }
        }
        return lost
    }

    /// Text der Rückfrage: was dazukäme, was anders ist und was beim Ersetzen verloren ginge.
    func question(existing: [Room]) -> String {
        let change = preview(existing: existing)
        let lost = lostPhotos(existing: existing)
        var parts = [T("restore.message", "\(change.added)", "\(change.updated)", createdAt.longText)]
        if change.other { parts.append(T("restore.other")) }
        parts.append(lost > 0 ? T("restore.loss", "\(lost)") : T("restore.loss.none"))
        return parts.joined(separator: " ")
    }

    /// Liest eine Sicherung ein, z. B. auf einem zweiten iPhone. Neue Einträge werden angelegt. Einträge mit gleicher
    /// Kennung bekommen den Stand der Sicherung, wenn `overwriting` gesetzt ist, ebenso Räume, Raumfotos und Versicherungssumme;
    /// sonst bleibt der Stand auf dem iPhone. Was in der Datei fehlt, wird nie gelöscht. `saved` ist falsch, wenn das iPhone
    /// nicht speichern konnte (z. B. kein Platz): Dann ist alles wie vorher.
    @discardableResult
    func restore(into context: ModelContext, existing: [Room], overwriting: Bool = true) -> (added: Int, updated: Int, saved: Bool) {
        var added = 0
        var updated = 0
        var knownRooms = Dictionary(existing.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let knownItems = Dictionary(existing.flatMap(\.items).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let fileIDs = Set(rooms.map(\.id))
        // Leere Räume aus der Begrüßung: Der gleiche Raum aus der Sicherung füllt sie, statt doppelt zu erscheinen.
        var emptyRooms = existing.filter { $0.items.isEmpty && !fileIDs.contains($0.id) }
        for record in rooms {
            let room: Room
            if let found = knownRooms[record.id] {
                room = found
                if overwriting {
                    room.name = record.name
                    room.kindRaw = record.kind
                    room.lastScanAt = record.lastScanAt
                }
            } else if let index = emptyRooms.firstIndex(where: { $0.kindRaw == record.kind }) {
                room = emptyRooms.remove(at: index)
                room.id = record.id
                room.name = record.name
                room.createdAt = record.createdAt
                room.lastScanAt = record.lastScanAt
                knownRooms[record.id] = room
            } else {
                room = Room(kind: RoomKind(rawValue: record.kind) ?? .other, name: record.name)
                room.id = record.id
                room.kindRaw = record.kind
                room.createdAt = record.createdAt
                room.lastScanAt = record.lastScanAt
                context.insert(room)
                knownRooms[record.id] = room
            }
            if room.photos.isEmpty || (overwriting && record.hasOtherPhotos(than: room)) {
                for old in room.photos { context.delete(old) }
                room.photos = []
                for (index, data) in (record.photos ?? []).enumerated() {
                    let photo = RoomPhoto(data: data)
                    let dates = record.photoDates ?? []
                    // Die Datei kennt nur ganze Sekunden; der kleine Zusatz hält die Reihenfolge.
                    photo.createdAt = dates.indices.contains(index) ? dates[index].addingTimeInterval(Double(index) / 1_000)
                        : record.createdAt.addingTimeInterval(Double(index + 1))
                    context.insert(photo)
                    photo.room = room
                }
            }
            for entry in record.items {
                if let found = knownItems[entry.id] {
                    guard overwriting, !entry.matches(found) || found.room !== room else { continue }
                    updated += 1
                    entry.apply(to: found)
                    found.room = room
                } else {
                    let item = Item(name: entry.name, category: .other)
                    item.id = entry.id
                    context.insert(item)
                    added += 1
                    entry.apply(to: item)
                    item.room = room
                }
            }
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            return (0, 0, false)
        }
        if overwriting || Household.area <= 0, livingArea > 0 { Household.area = livingArea }
        if overwriting || Household.insured <= 0, insuredSum > 0 { Household.insured = insuredSum }
        return (added, updated, true)
    }
}

extension BackupFile.RoomRecord {
    /// Hat die Sicherung andere Raumfotos als das iPhone? Ohne Fotos in der Datei bleibt es bei denen auf dem iPhone.
    func hasOtherPhotos(than room: Room) -> Bool {
        guard let photos, !photos.isEmpty else { return false }
        return photos != room.overviewPhotos
    }
}

extension BackupFile.ItemRecord {
    /// „Rückgängig“: Die gelöschte Sache kommt mit derselben Kennung, allen Fotos und Belegen zurück in ihren Raum.
    @MainActor @discardableResult
    func reinsert(into room: Room, context: ModelContext) -> Item {
        let item = Item(name: name, category: .other)
        item.id = id
        context.insert(item)
        apply(to: item)
        item.room = room
        return item
    }

    init(_ item: Item) {
        self.init(
            id: item.id, name: item.name, category: item.categoryRaw, brandModel: item.brandModel,
            serial: item.serial, serialHint: item.serialHint, quantity: item.quantity,
            condition: item.conditionRaw, aiLow: item.aiLow, aiHigh: item.aiHigh,
            aiConfidence: item.aiConfidence, aiReason: item.aiReason, aiValuable: item.aiValuable,
            ownNewValue: item.ownNewValue, purchasePrice: item.unitPrice, purchaseDate: item.purchaseDate,
            warrantyUntil: item.warrantyUntil, note: item.note, photo: item.photo,
            morePhotos: item.morePhotos.isEmpty ? nil : item.morePhotos, receipt: item.receipt, createdAt: item.createdAt,
            quantityConfirmed: item.quantityConfirmed ? nil : false,
            receiptUnavailable: item.receiptUnavailable ? true : nil,
            shape: item.shapeRaw, spotX: item.spotX,
            receiptTotal: item.receiptTotal,
            foreignPrice: item.foreignPrice, foreignCurrency: item.foreignCurrency,
            warrantySuggested: item.warrantySuggested ? true : nil,
            receiptMore: item.receiptMore.map(ReceiptPages.decode),
            warrantyReminderOff: item.warrantyReminderOff ? true : nil
        )
    }

    /// Alle Felder übernehmen (Kennung bleibt).
    func apply(to item: Item) {
        item.name = name
        item.categoryRaw = category
        item.brandModel = brandModel
        item.serial = serial
        item.serialHint = serialHint
        item.quantity = max(quantity, 1)
        item.quantityConfirmed = quantityConfirmed ?? true
        item.receiptUnavailable = receiptUnavailable ?? false
        item.shapeRaw = shape
        item.spotX = spotX
        item.conditionRaw = condition
        item.aiLow = aiLow
        item.aiHigh = aiHigh
        item.aiConfidence = aiConfidence
        item.aiReason = aiReason
        item.aiValuable = aiValuable
        item.ownNewValue = ownNewValue
        item.purchasePrice = purchasePrice
        item.purchaseDate = purchaseDate
        item.warrantyUntil = warrantyUntil
        item.note = note
        item.photo = photo
        item.receipt = receipt
        item.receiptMore = receiptMore.flatMap(ReceiptPages.encode)
        item.receiptTotal = receiptTotal
        item.foreignPrice = foreignPrice
        item.foreignCurrency = foreignCurrency
        item.warrantySuggested = warrantySuggested ?? false
        item.warrantyReminderOff = warrantyReminderOff ?? false
        item.createdAt = createdAt
        let wanted = morePhotos ?? []
        if item.morePhotos != wanted {
            for old in item.extraPhotos { item.modelContext?.delete(old) }
            item.extraPhotos = []
            for (index, data) in wanted.enumerated() {
                let extra = ItemPhoto(data: data)
                // Reihenfolge bleibt erhalten.
                extra.createdAt = createdAt.addingTimeInterval(Double(index + 1))
                item.modelContext?.insert(extra)
                extra.item = item
            }
        }
    }

    /// Gleicher Stand wie der Eintrag auf dem Gerät?
    /// Die Datei speichert Zeiten auf die Sekunde genau, deshalb wird auf ganze Sekunden verglichen.
    func matches(_ item: Item) -> Bool { BackupFile.ItemRecord(item).toSeconds == toSeconds }

    var toSeconds: Self {
        func cut(_ date: Date?) -> Date? { date.map { Date(timeIntervalSince1970: $0.timeIntervalSince1970.rounded(.down)) } }
        var copy = self
        copy.purchaseDate = cut(purchaseDate)
        copy.warrantyUntil = cut(warrantyUntil)
        copy.createdAt = cut(createdAt) ?? createdAt
        return copy
    }
}

/// Stille Sicherung in den Ordner der App (in der Dateien-App unter „Auf meinem iPhone“ sichtbar).
/// Schützt vor Fehlern in der App, nicht vor Verlust des iPhones; dafür die Sicherungsdatei außer Haus ablegen.
enum AutoBackup {
    static let fileName = "Habgut-Sicherung.habgut"
    static let lastKey = "habgut.autoBackup"
    static var last: Date? { UserDefaults.standard.object(forKey: lastKey) as? Date }

    static var url: URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent(fileName)
    }

    /// Beim Verlassen der App. Die Datei entsteht nebenbei, damit das Wechseln nicht ruckelt; iOS gibt dafür kurz Zeit.
    @MainActor
    static func write(context: ModelContext) {
        guard let url else { return }
        let exists = FileManager.default.fileExists(atPath: url.path)
        guard isDue(last: last, change: ChangeLog.last, exists: exists), let rooms = try? context.fetch(FetchDescriptor<Room>(sortBy: [SortDescriptor(\.createdAt)])) else { return }
        guard rooms.contains(where: { !$0.items.isEmpty }) else {
            // Liste ist leer (z. B. alles gelöscht): keine alte Kopie zurücklassen.
            remove()
            return
        }
        let file = BackupFile.make(rooms: rooms, livingArea: Household.area, insuredSum: Household.insured, claim: ClaimBook.load())
        // Stand von jetzt: Was sich ändert, während die Datei entsteht, zählt beim nächsten Mal.
        let started = Date.now
        let task = UIApplication.shared.beginBackgroundTask(withName: "habgut.autobackup")
        Task.detached(priority: .utility) {
            var saved = false
            if let data = try? file.encoded() {
                saved = (try? data.write(to: url, options: [.atomic, .completeFileProtectionUnlessOpen])) != nil
            }
            await MainActor.run { [saved] in
                if saved { UserDefaults.standard.set(started, forKey: lastKey) }
                if task != .invalid { UIApplication.shared.endBackgroundTask(task) }
            }
        }
    }

    /// Nur nach einer Änderung, sonst höchstens einmal am Tag: Bei 1.500 Fotos wäre jedes Verlassen der App spürbar.
    static func isDue(last: Date?, change: Date?, exists: Bool, now: Date = .now) -> Bool {
        guard exists, let last else { return true }
        return (change ?? .distantPast) > last || now.timeIntervalSince(last) > 86_400
    }

    static func remove() {
        if let url { try? FileManager.default.removeItem(at: url) }
        UserDefaults.standard.removeObject(forKey: lastKey)
    }
}

/// „Alle Daten löschen“: Liste, Fotos, Belege, Schadensakte, automatische Sicherung, Erinnerungen und Einstellungen.
/// Dateien, die der Nutzer selbst geteilt oder abgelegt hat, gehören ihm und bleiben.
enum DataWipe {
    static let keys = [Household.areaKey, Household.insuredKey, BackupFile.lastBackupKey, AutoBackup.lastKey, Yearly.key,
                       Yearly.askedKey, ChangeLog.key, ClaimBook.key, ClaimBook.brokenKey, RoomSetup.createdKey, WelcomeView.seenKey,
                       LookVariant.storageKey]

    /// Räume, Sachen, Fotos und Belege. Alles oder nichts: `false` heißt, es ist noch alles da. `write` gibt es nur für Tests.
    static func removeEntries(context: ModelContext, write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            // Über die Räume löschen, damit alles Zugehörige (Fotos, Belege) sicher mitgeht; danach, was ohne Raum übrig ist.
            for room in try context.fetch(FetchDescriptor<Room>()) { context.delete(room) }
            for item in try context.fetch(FetchDescriptor<Item>()) { context.delete(item) }
            for photo in try context.fetch(FetchDescriptor<ItemPhoto>()) { context.delete(photo) }
            for photo in try context.fetch(FetchDescriptor<RoomPhoto>()) { context.delete(photo) }
        } catch {
            context.rollback()
            return false
        }
        return context.sichern(write)
    }

    /// Der Rest, wenn die Einträge gelöscht sind (`removeEntries`).
    @MainActor
    static func finish(defaults: UserDefaults = .standard) async {
        AutoBackup.remove()
        for key in keys { defaults.removeObject(forKey: key) }
        clearExports()
        Reminders.cancel([Yearly.id])
        await WarrantyReminder.cancelAll()
    }

    /// Dateien, die nur zum Teilen erzeugt wurden (PDF, Tabelle, ZIP, Sicherung).
    static func clearExports() {
        let manager = FileManager.default
        let endings = ["pdf", "csv", "zip", BackupFile.fileExtension]
        let files = (try? manager.contentsOfDirectory(at: manager.temporaryDirectory, includingPropertiesForKeys: nil)) ?? []
        for file in files where endings.contains(file.pathExtension) { try? manager.removeItem(at: file) }
    }
}

/// Einmal im Jahr: „Neues dazugekommen?“ Beim Öffnen der App wird die nächste Erinnerung vorgemerkt, falls keine mehr aussteht.
enum Yearly {
    static let key = "habgut.yearly"
    static let id = "habgut.yearly"
    /// Das Angebot auf der Startseite wurde beantwortet.
    static let askedKey = "habgut.yearlyAsked"

    static var isOn: Bool { UserDefaults.standard.bool(forKey: key) }
    static var isAsked: Bool { isOn || UserDefaults.standard.bool(forKey: askedKey) }

    /// Gibt zurück, ob die Erinnerung danach an ist (aus, wenn iOS keine Mitteilungen erlaubt).
    @discardableResult
    static func set(_ on: Bool) async -> Bool {
        UserDefaults.standard.set(true, forKey: askedKey)
        guard on else {
            Reminders.cancel([id])
            UserDefaults.standard.set(false, forKey: key)
            return false
        }
        guard await Reminders.requestPermission() else {
            UserDefaults.standard.set(false, forKey: key)
            return false
        }
        await schedule()
        UserDefaults.standard.set(true, forKey: key)
        return true
    }

    static func refresh() async {
        guard isOn, await Reminders.isAuthorized() else { return }
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier)
        if !pending.contains(id) { await schedule() }
    }

    private static func schedule() async {
        await Reminders.scheduleOnce(id: id, afterDays: 365, hour: 18, title: T("yearly.title"), body: T("yearly.body"))
    }
}
