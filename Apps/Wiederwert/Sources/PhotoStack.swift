import Foundation
import UIKit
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
        guard entries.indices.contains(index), entries[index].photos.count > 1 else { return entries }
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
}
