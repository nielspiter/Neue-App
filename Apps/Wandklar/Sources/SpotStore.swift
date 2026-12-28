import Foundation
import SwiftData
import UIKit
import PhotoCore

/// Einzige Stelle, die ein Foto in den Verlauf einer Stelle schreibt: mit Befund, ohne Befund (kein Netz) und beim Nachholen.
@MainActor
enum SpotStore {
    /// - Parameters:
    ///   - analysis: `nil` = Foto ohne Auswertung ablegen.
    ///   - replacing: schon gespeichertes Foto, dessen Auswertung nachgeholt wird.
    ///   - nextCheck: Tag des nächsten Kontrollfotos; gilt nur, wenn dieses Foto das neueste der Stelle ist.
    @discardableResult
    static func add(_ analysis: MoldAnalysis?, photo: Data?, outline: Outline? = nil, date: PhotoDate, to spot: Spot,
                    replacing: SpotCheck? = nil, nextCheck: Date, context: ModelContext) -> SpotCheck {
        var analysis = analysis
        if analysis?.languageRaw == nil { analysis?.languageRaw = AppLanguage.currentCode }
        let check: SpotCheck
        if let replacing {
            check = replacing
            check.photoDate = date
            if let photo { check.photo = photo }
            check.outline = outline ?? check.outline
            if let analysis { check.rate(analysis) }
        } else if let analysis {
            check = SpotCheck(analysis: analysis, photo: photo, date: date.date, outline: outline, dateSource: date.source)
            context.insert(check)
            check.spot = spot
        } else {
            check = SpotCheck(unrated: photo, date: date)
            check.outline = outline
            context.insert(check)
            check.spot = spot
        }
        try? context.save()
        if let kind = spot.latestAnalysis?.kind { spot.kindRaw = kind.rawValue }
        // Ein nachgereichtes altes Foto ändert weder Termin noch Stand der Stelle.
        guard spot.latest?.id == check.id else {
            try? context.save()
            return check
        }
        if spot.isResolved {
            spot.reopen()
        } else if analysis != nil, spot.kind != .crack, spot.strictest?.comparison.trend == .returned {
            spot.markReturned()
        } else if analysis != nil, spot.growsAgain(with: check.sample, replacing: check) {
            // Seit die Fachleute da waren, ist die Stelle gewachsen: Der Schritt steht neu an.
            spot.doneSteps.remove("pro")
        }
        spot.nextCheckAt = nextCheck
        try? context.save()
        return check
    }
}

/// Foto, dessen Auswertung gescheitert ist und das die App deshalb behält, bis der Nutzer entscheidet.
struct KeptPhoto: Identifiable {
    let id: UUID
    var image: UIImage
    var target: Spot?
    var room: Room?
    var date: PhotoDate?
    /// Befund zu demselben Foto, wenn nur eine Rückfrage gescheitert ist.
    var analysis: MoldAnalysis?
    var outline: Outline?
}
