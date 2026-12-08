import Foundation

/// Paket WW-0090 (nur mit `NewSurface.isOn`): Die Auswertung liefert je Marktplatz eine eigene Fassung von Titel und Text
/// (`ResaleAnalysis.listingVariants`, Rezept `proxy/src/recipes/resale.ts`). Hier wird sie in `listing` eingesetzt, damit
/// alle bisherigen Regeln (Belegregel, Mängel, Länge, Angaben-Liste) unverändert darauf wirken. Leere Teile einer Fassung
/// fallen einzeln auf `listing` zurück; ältere Antworten ohne Fassungen bleiben, wie sie sind. Nichts wird zusätzlich gesendet.
enum ListingVariants {
    static func variant(of analysis: ResaleAnalysis, for platform: ListingPlatform) -> ListingVariant? {
        analysis.listingVariants?[platform.rawValue]
    }

    static func applied(_ analysis: ResaleAnalysis, for platform: ListingPlatform) -> ResaleAnalysis {
        guard let variant = variant(of: analysis, for: platform) else { return analysis }
        var copy = analysis
        let title = variant.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let text = variant.description.trimmingCharacters(in: .whitespacesAndNewlines)
        if !title.isEmpty { copy.listing.title = title }
        if !text.isEmpty { copy.listing.description = text }
        return copy
    }
}
