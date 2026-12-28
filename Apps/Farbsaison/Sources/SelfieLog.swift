import Foundation
import SwiftData

/// Ein Selfie in den Verlauf aufnehmen, wieder herausnehmen und das Tücher-Foto behalten (getestet).
@MainActor
enum SelfieLog {
    struct Entry {
        let reading: TypeReading
        /// Typ, der vor diesem Selfie galt.
        let previous: SeasonType?
        /// Dasselbe Foto mit denselben Angaben war schon da: das Ergebnis von damals.
        let stored: ColorAnalysis?
        /// `false`: Das Foto war schon im Verlauf (dasselbe Selfie, auch nach berichtigten Angaben).
        let isNew: Bool
    }

    /// `readings` ist nach Datum sortiert, neueste zuerst. `nil`: Das Foto war nicht brauchbar, nichts wird gespeichert.
    static func record(_ analysis: ColorAnalysis, photoHash: String, imageHash: String, readings: [TypeReading], context: ModelContext) -> Entry? {
        if let known = ColorInsights.sameImage(photoHash, in: readings), let old = known.analysis {
            return Entry(reading: known, previous: nil, stored: old, isNew: false)
        }
        guard analysis.isUsable, let detected = analysis.type else { return nil }
        if let known = ColorInsights.samePicture(imageHash, in: readings) {
            // Dasselbe Foto mit berichtigten Angaben: ersetzt den alten Eintrag und zählt nicht doppelt.
            let previous = readings.first { $0 !== known && $0.date < known.date }?.type
            // Was man selbst gewählt hat, bleibt gewählt. Nur beim allerersten Selfie ohne eigene Wahl gilt das neue Ergebnis.
            let valid = previous == nil && !known.differs ? nil : known.type
            known.replace(with: analysis, photoHash: photoHash, previous: valid)
            try? context.save()
            return Entry(reading: known, previous: previous, stored: nil, isNew: false)
        }
        let previous = readings.first?.type
        let new = TypeReading(analysis: analysis, photoHash: photoHash, imageHash: imageHash)
        new.chosenRaw = ColorInsights.lockedChoice(previous: previous, detected: detected)?.rawValue ?? ""
        context.insert(new)
        try? context.save()
        return Entry(reading: new, previous: previous, stored: nil, isNew: true)
    }

    /// „Das bin nicht ich“: Der Eintrag verschwindet; Typ, Zähler und eigenes Tücher-Foto sind wie vor dem Selfie.
    /// `selfie` ist das Foto dieses Eintrags: Wurde genau dieses als Tücher-Foto behalten, geht es mit weg.
    static func remove(_ entry: Entry, selfie: Data?, readings: [TypeReading], context: ModelContext) {
        let reading = entry.reading
        if let previous = entry.previous, reading.type != previous { reading.choose(previous) }
        if let photo = reading.photo, photo == selfie { reading.photo = nil }
        ColorInsights.prepareDeletion(of: reading, in: readings)
        context.delete(reading)
        try? context.save()
    }

    /// Erst beim Schließen des Ergebnisses: Vorher ersetzt oder löscht der Schalter nichts.
    static func keep(_ wanted: Bool, wasKept: Bool, photo: Data?, on reading: TypeReading, readings: [TypeReading], context: ModelContext) {
        guard wanted != wasKept else { return }
        if wanted {
            guard let photo else { return }
            readings.forEach { $0.photo = nil }
            reading.photo = photo
        } else {
            reading.photo = nil
        }
        try? context.save()
    }
}
