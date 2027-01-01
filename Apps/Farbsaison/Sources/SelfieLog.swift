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

    /// `readings` ist nach Datum sortiert, neueste zuerst. `nil`: Das Foto war nicht brauchbar oder ließ sich nicht sichern, nichts ist gespeichert.
    /// `write` hier und unten nur für Tests.
    static func record(_ analysis: ColorAnalysis, photoHash: String, imageHash: String, readings: [TypeReading], context: ModelContext,
                       write: ((ModelContext) throws -> Void)? = nil) -> Entry? {
        if let known = ColorInsights.sameImage(photoHash, in: readings), let old = known.analysis {
            return Entry(reading: known, previous: nil, stored: old, isNew: false)
        }
        guard analysis.isUsable, let detected = analysis.type else { return nil }
        if let known = ColorInsights.samePicture(imageHash, in: readings) {
            // Dasselbe Foto mit berichtigten Angaben: ersetzt den alten Eintrag und zählt nicht doppelt.
            let previous = readings.first { $0 !== known && $0.date < known.date }?.type
            // Berichtigt und dann abgebrochen: Es ist noch das alte Ergebnis. Unter den neuen Angaben gespeichert, würde es deren echte
            // Auswertung später verdrängen.
            if known.analysis == analysis { return Entry(reading: known, previous: previous, stored: nil, isNew: false) }
            // Was man selbst gewählt hat, bleibt gewählt. Nur beim allerersten Selfie ohne eigene Wahl gilt das neue Ergebnis.
            let valid = previous == nil && !known.differs ? nil : known.type
            known.replace(with: analysis, photoHash: photoHash, previous: valid)
            guard context.keep(by: write) else { return nil }
            return Entry(reading: known, previous: previous, stored: nil, isNew: false)
        }
        let previous = readings.first?.type
        let new = TypeReading(analysis: analysis, photoHash: photoHash, imageHash: imageHash)
        new.chosenRaw = ColorInsights.lockedChoice(previous: previous, detected: detected)?.rawValue ?? ""
        context.insert(new)
        guard context.keep(by: write) else { return nil }
        return Entry(reading: new, previous: previous, stored: nil, isNew: true)
    }

    /// „Das bin nicht ich“: Der Eintrag verschwindet; Typ, Zähler und eigenes Tücher-Foto sind wie vor dem Selfie.
    /// `selfie` ist das Foto dieses Eintrags: Wurde genau dieses als Tücher-Foto behalten, geht es mit weg.
    /// War es das einzige Selfie, gibt es nichts mehr zu bestätigen: Die Erinnerung an das zweite geht mit.
    /// `false`: Es ließ sich nicht sichern, der Eintrag ist noch da. `cancelReminder` nur für Tests.
    @discardableResult
    static func remove(_ entry: Entry, selfie: Data?, readings: [TypeReading], context: ModelContext,
                       write: ((ModelContext) throws -> Void)? = nil, cancelReminder: () -> Void = { ConfirmReminder.cancel() }) -> Bool {
        let reading = entry.reading
        if let previous = entry.previous, reading.type != previous { reading.choose(previous) }
        if let photo = reading.photo, photo == selfie { reading.photo = nil }
        ColorInsights.prepareDeletion(of: reading, in: readings)
        let isLast = readings.allSatisfy { $0 === reading }
        context.delete(reading)
        guard context.keep(by: write) else { return false }
        if isLast { cancelReminder() }
        return true
    }

    /// Erst beim Schließen des Ergebnisses: Vorher ersetzt oder löscht der Schalter nichts. `false`: Es ließ sich nicht sichern, das Foto ist wie vorher.
    @discardableResult
    static func keep(_ wanted: Bool, wasKept: Bool, photo: Data?, on reading: TypeReading, readings: [TypeReading], context: ModelContext,
                     write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        guard wanted != wasKept else { return true }
        if wanted {
            guard let photo else { return true }
            readings.forEach { $0.photo = nil }
            reading.photo = photo
        } else {
            reading.photo = nil
        }
        return context.keep(by: write)
    }
}
