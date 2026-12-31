import Foundation
import Observation
import SwiftData
import UIKit
import PhotoCore

/// Warteschlange der Serie, als kleine Dateien nur auf dem iPhone: Jedes Foto wird zuerst gesichert und erst gelöscht,
/// wenn das Teil gespeichert ist. Bricht die App ab, geht es beim nächsten Start weiter.
struct SeriesQueue {
    let directory: URL

    static var standard: SeriesQueue {
        SeriesQueue(directory: URL.applicationSupportDirectory.appending(path: "stilfaden-serie", directoryHint: .isDirectory))
    }

    struct Item: Equatable {
        let url: URL
        /// Wird zur Kennung des Teils: So entsteht es nie zweimal.
        let id: UUID
        let category: GarmentCategory
        /// Wie oft die Verarbeitung schon begonnen hat.
        var tries: Int
    }

    /// Name: Zeit_Kennung_Art_Versuche. So sortieren die Namen nach der Aufnahme.
    static func name(stamp: Date, id: UUID, category: GarmentCategory, tries: Int) -> String {
        String(format: "%015.0f", stamp.timeIntervalSince1970 * 1000) + "_\(id.uuidString)_\(category.rawValue)_\(tries)"
    }

    static func item(_ url: URL) -> Item? {
        let parts = url.lastPathComponent.split(separator: "_").map(String.init)
        guard parts.count == 4, let id = UUID(uuidString: parts[1]), let category = GarmentCategory(rawValue: parts[2]),
              let tries = Int(parts[3]) else { return nil }
        return Item(url: url, id: id, category: category, tries: tries)
    }

    /// Verkleinert; freigestellte Bilder behalten den durchsichtigen Grund.
    static func encode(_ image: UIImage) -> Data? {
        if PhotoCache.isCutout(image) { return Cutout.shrink(image, to: 1200).pngData() }
        return Cutout.shrink(image, to: 1200).jpegData(compressionQuality: 0.85)
    }

    func add(_ data: Data, category: GarmentCategory, now: Date = .now) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let name = Self.name(stamp: now, id: UUID(), category: category, tries: 0)
        try data.write(to: directory.appending(path: name), options: .atomic)
    }

    /// Was noch wartet, das älteste zuerst.
    func pending() -> [Item] {
        let urls = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        return urls.sorted { $0.lastPathComponent < $1.lastPathComponent }.compactMap(Self.item)
    }

    /// Vor der Verarbeitung: den Versuch mitzählen, damit ein Foto, bei dem die App abbricht, nicht ewig wiederkommt.
    func begin(_ item: Item) -> Item {
        let parts = item.url.lastPathComponent.split(separator: "_")
        guard parts.count == 4 else { return item }
        let url = directory.appending(path: "\(parts[0])_\(parts[1])_\(parts[2])_\(item.tries + 1)")
        guard (try? FileManager.default.moveItem(at: item.url, to: url)) != nil else { return item }
        return Item(url: url, id: item.id, category: item.category, tries: item.tries + 1)
    }

    func remove(_ item: Item) { try? FileManager.default.removeItem(at: item.url) }

    func clear() { try? FileManager.default.removeItem(at: directory) }
}

/// Arbeitet die Serie ab, immer nur ein Foto auf einmal, und speichert jedes Teil sofort.
@MainActor @Observable
final class SeriesWorker {
    static let shared = SeriesWorker(queue: .standard)

    struct Shot: Identifiable { let id = UUID(); let image: UIImage }

    /// Nach so vielen Abbrüchen wird das Foto ohne Ausschneiden übernommen.
    static let maxCuts = 2

    let queue: SeriesQueue
    private(set) var waiting = 0
    private(set) var added = 0
    private(set) var failed = 0
    private(set) var persons = 0
    /// Die letzten Teile als kleine Vorschau.
    private(set) var recent: [Shot] = []
    private var running = false

    init(queue: SeriesQueue) { self.queue = queue }

    /// Die Serien-Seite beginnt neu zu zählen.
    func beginSession() {
        added = 0
        failed = 0
        persons = 0
        recent = []
        waiting = queue.pending().count
    }

    func noteFailure() { failed += 1 }

    func add(_ image: UIImage, category: GarmentCategory) async {
        let data = await Task.detached(priority: .userInitiated) { SeriesQueue.encode(image) }.value
        do {
            guard let data else { failed += 1; return }
            try queue.add(data, category: category)
            waiting = queue.pending().count
        } catch {
            failed += 1
        }
    }

    func run(context: ModelContext, badges: BadgeStore) async {
        guard !running else { return }
        running = true
        var saved = false
        while let next = queue.pending().first {
            let item = queue.begin(next)
            guard let data = try? Data(contentsOf: item.url) else {
                // Gerade nicht lesbar: Das Foto bleibt liegen und kommt beim nächsten Mal wieder dran, aber nicht ewig.
                failed += 1
                guard item.tries > Self.maxCuts else { break }
                queue.remove(item)
                continue
            }
            guard let image = UIImage(data: data) else {
                queue.remove(item)
                failed += 1
                continue
            }
            let id = item.id
            let same = FetchDescriptor<Garment>(predicate: #Predicate { $0.uid == id })
            if ((try? context.fetchCount(same)) ?? 0) > 0 {
                queue.remove(item)
                continue
            }
            let ready: Cutout.Prepared
            if item.tries > Self.maxCuts {
                ready = Cutout.Prepared(photo: data, hex: SeriesColor.averageHex(of: image))
            } else {
                ready = await Cutout.prepare(image)
            }
            // Inzwischen „Alles löschen“: dann nichts mehr anlegen.
            guard FileManager.default.fileExists(atPath: item.url.path) else { continue }
            let garment = makeGarment(item, ready: ready, context: context)
            context.insert(garment)
            do {
                try context.save()
            } catch {
                // Das Foto bleibt liegen und kommt beim nächsten Mal wieder dran.
                context.delete(garment)
                failed += 1
                break
            }
            queue.remove(item)
            saved = true
            added += 1
            if ready.person { persons += 1 }
            waiting = queue.pending().count
            if let photo = ready.photo, let thumb = UIImage(data: photo) {
                recent = Array(([Shot(image: thumb)] + recent).prefix(4))
            }
        }
        waiting = queue.pending().count
        running = false
        if saved { Wardrobe.evaluate(context: context, badges: badges) }
    }

    private func makeGarment(_ item: SeriesQueue.Item, ready: Cutout.Prepared, context: ModelContext) -> Garment {
        let place = SeriesColor.nearest(hex: ready.hex ?? "#8E8E93", in: ManualGarmentView.palette.map(\.hex))
        let shade = ManualGarmentView.palette[place ?? 2]
        let taken = ((try? context.fetch(FetchDescriptor<Garment>())) ?? []).map(\.name)
        let name = Wardrobe.freeName(SeriesColor.name(category: item.category.title, color: T(shade.key)), taken: taken)
        let garment = Garment(name: name, category: item.category, colorName: T(shade.key), colorHex: shade.hex, photo: ready.photo)
        garment.uid = item.id
        garment.needsCheck = true
        return garment
    }
}
