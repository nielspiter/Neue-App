import Foundation
import UIKit
import Vision
import PhotoCore

/// Paket WW-0111 (Soll Fassung 3, nur mit `NewSurface.isOn`): Fotostapel aus der Galerie zu Artikeln sortieren.
/// Sortiert wird auf dem Gerät mit `PhotoGrouping` (Aufnahmezeit und Bildmerkmale, nichts wird übertragen). Jede Gruppe
/// geht danach über den normalen Ablauf in die Auswertung (Kamera-Ablauf des Kerns mit vorgegebenen Fotos), mit
/// Zustimmung, fairer Grenze und Bezahlseite wie bei jedem Foto. Reine Regeln, damit Tests sie ohne Oberfläche prüfen.
enum PhotoStack {
    /// Höchstens so viele Fotos auf einmal (Galerie-Auswahl).
    static let maxPhotos = 40
    /// Der Kern wertet höchstens so viele Fotos je Teil aus.
    static let maxScanPhotos = 4

    struct Entry: Identifiable, Equatable, Codable {
        let id: UUID
        var photos: [Data]
        /// Mindestens eine Zuordnung war knapp: bitte prüfen.
        var uncertain: Bool
    }

    /// Gruppen in Einträge umsetzen (Fotos in Aufnahme-Reihenfolge).
    static func entries(photos: [Data], groups: [PhotoGrouping.Group]) -> [Entry] {
        groups.compactMap { group in
            let list = group.indices.compactMap { photos.indices.contains($0) ? photos[$0] : nil }
            return list.isEmpty ? nil : Entry(id: UUID(), photos: list, uncertain: group.uncertain)
        }
    }

    /// Mit dem folgenden Eintrag zusammenlegen (höchstens `PhotoGrouping.maxPerItem` Fotos; der Rest bleibt im folgenden).
    static func mergedWithNext(_ entries: [Entry], at index: Int) -> [Entry] {
        guard entries.indices.contains(index), entries.indices.contains(index + 1) else { return entries }
        var list = entries
        let room = max(PhotoGrouping.maxPerItem - list[index].photos.count, 0)
        let moved = Array(list[index + 1].photos.prefix(room))
        list[index].photos += moved
        list[index].uncertain = false
        list[index + 1].photos.removeFirst(moved.count)
        if list[index + 1].photos.isEmpty { list.remove(at: index + 1) }
        return list
    }

    /// Letztes Foto abtrennen: es wird ein eigener Artikel direkt danach.
    static func splitLast(_ entries: [Entry], at index: Int) -> [Entry] {
        // WW-0150: Abtrennen hebelt die Obergrenze für Artikel nicht aus.
        guard entries.indices.contains(index), entries[index].photos.count > 1, entries.count < maxEntries else { return entries }
        var list = entries
        let last = list[index].photos.removeLast()
        list[index].uncertain = false
        list.insert(Entry(id: UUID(), photos: [last], uncertain: false), at: index + 1)
        return list
    }

    /// Als geprüft markieren.
    static func confirmed(_ entries: [Entry], at index: Int) -> [Entry] {
        guard entries.indices.contains(index) else { return entries }
        var list = entries
        list[index].uncertain = false
        return list
    }

    /// Fotos für die Auswertung: die ersten vier, verkleinert wie eine Aufnahme.
    static func scanImages(_ entry: Entry) -> [UIImage] {
        entry.photos.prefix(maxScanPhotos).compactMap { ImagePrep.downsampled(data: $0, maxSide: ItemPhotos.longEdge) }
    }

    /// WW-0121: Originale aus der Galerie sofort verkleinern (wie eine Aufnahme), die Aufnahmezeit vorher lesen.
    /// So hält der Fotostapel nie 40 Originale im Speicher und speichert nur kleine Fotos.
    static func prepared(_ original: Data) -> (photo: Data, date: Date?)? {
        let date = PhotoGrouping.captureDate(of: original)
        guard let image = ImagePrep.downsampled(data: original, maxSide: ItemPhotos.longEdge),
              let jpeg = image.jpegData(compressionQuality: ItemPhotos.quality) else { return nil }
        return (jpeg, date)
    }

    /// WW-0121: Gruppen aus verkleinerten Fotos und den vorher gelesenen Aufnahmezeiten.
    static func groups(photos: [Data], dates: [Date?]) -> [PhotoGrouping.Group] {
        let prints = photos.map(PhotoGrouping.featurePrint(of:))
        return PhotoGrouping.groups(count: photos.count, dates: dates) { a, b in
            guard let x = prints[a], let y = prints[b] else { return nil }
            var value: Float = 0
            guard (try? x.computeDistance(&value, to: y)) != nil else { return nil }
            return value
        }
    }

    /// WW-0139: Höchstens so viele Artikel warten in der Liste (Speicher und Übersicht).
    static let maxEntries = 40

    /// WW-0150: Höchstens so viele Fotos insgesamt (Speicher und Zeit beim Sichern, bis 10 Fotos je Artikel).
    static let maxTotalPhotos = 120

    static func photoCount(_ entries: [Entry]) -> Int { entries.reduce(0) { $0 + $1.photos.count } }

    /// WW-0150: Liste voll (Artikel oder Fotos): keine weitere Auswahl, Hinweis statt umsonst sortieren.
    static func isFull(_ entries: [Entry]) -> Bool {
        entries.count >= maxEntries || photoCount(entries) >= maxTotalPhotos
    }

    /// WW-0127/0139/0150: Neu sortierte Artikel hinten anhängen, bis zur Obergrenze für Artikel und Fotos;
    /// `dropped` = Artikel, die nicht mehr passten (immer die zuletzt sortierten).
    static func appendedLimited(_ existing: [Entry], _ new: [Entry]) -> (entries: [Entry], dropped: Int) {
        var list = existing
        var photos = photoCount(existing)
        var taken = 0
        for entry in new {
            guard list.count < maxEntries, photos + entry.photos.count <= maxTotalPhotos else { break }
            list.append(entry)
            photos += entry.photos.count
            taken += 1
        }
        return (list, new.count - taken)
    }

    /// WW-0127: wie `appendedLimited`, nur die Liste.
    static func appended(_ existing: [Entry], _ new: [Entry]) -> [Entry] {
        appendedLimited(existing, new).entries
    }

    /// WW-0124: Satz nach dem Sortieren („3 Artikel gefunden“, ggf. mit nicht geladenen Fotos).
    static func summary(found: Int, failed: Int) -> String {
        failed > 0 ? T("photoStack.summary.failed", found, failed) : T("photoStack.summary", found)
    }

    /// WW-0150: Ansage nach dem Sortieren: was in die Liste kam, plus Hinweis auf nicht Übernommenes.
    static func announcement(added: Int, failed: Int, dropped: Int) -> String {
        let base = summary(found: added, failed: failed)
        return dropped > 0 ? base + " " + T("photoStack.full", dropped) : base
    }

    /// Wie viele gewählte Fotos nicht geladen werden konnten (z. B. iCloud-Foto ohne Netz).
    static func failedCount(requested: Int, loaded: Int) -> Int { max(requested - loaded, 0) }

    /// WW-0117: Nach einem Ergebnis: der gerade ausgewertete Eintrag verlässt die Warteschlange, aber nur bei brauchbarem
    /// Ergebnis. Fehler, Abbruch, „Nicht jetzt“ oder „nicht erkannt“ lassen ihn an seiner Stelle.
    static func afterResult(_ entries: [Entry], active: UUID?, usable: Bool) -> [Entry] {
        guard usable, let active else { return entries }
        return removing(active, from: entries)
    }

    /// Eintrag aus der Warteschlange nehmen (brauchbares Ergebnis oder „Entfernen“).
    static func removing(_ id: UUID, from entries: [Entry]) -> [Entry] {
        entries.filter { $0.id != id }
    }

    /// WW-0141: Gespeicherte Liste und das, was vor Ende des Ladens schon dazukam, zusammenführen
    /// (gespeicherte vorn, nichts doppelt, Obergrenze bleibt).
    static func mergedAfterLoad(stored: [Entry], current: [Entry]) -> [Entry] {
        // WW-0156: nichts still verwerfen; über der Grenze sperrt `isFull` nur weitere Auswahl.
        let known = Set(stored.map(\.id))
        return stored + current.filter { !known.contains($0.id) }
    }

    /// WW-0140: Was zuletzt entfernt wurde, damit „Rückgängig“ es an dieselbe Stelle zurücklegt.
    struct Removed: Equatable {
        let entry: Entry
        let index: Int
    }

    /// WW-0140: Entfernen und merken, was und wo.
    static func removingWithUndo(_ id: UUID, from entries: [Entry]) -> (entries: [Entry], removed: Removed?) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return (entries, nil) }
        var list = entries
        let entry = list.remove(at: index)
        return (list, Removed(entry: entry, index: index))
    }

    /// WW-0140: Rückgängig: an die alte Stelle (oder ans Ende, wenn die Liste kürzer wurde), nie doppelt.
    static func restoring(_ removed: Removed, into entries: [Entry]) -> [Entry] {
        guard !entries.contains(where: { $0.id == removed.entry.id }) else { return entries }
        var list = entries
        list.insert(removed.entry, at: min(max(removed.index, 0), list.count))
        return list
    }
}
