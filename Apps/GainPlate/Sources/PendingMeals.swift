import SwiftUI
import PhotoCore

/// Neue Oberfläche (P4): Foto-Auswertungen, die nach dem Foto im Hintergrund weiterlaufen, während „Heute“ schon
/// sichtbar ist (Branchenstandard). Der Kern liefert je Foto ein `PendingScan` (`ScanFlowView(handOff:)`); hier
/// liegen sie, bis der Nutzer das fertige Ergebnis öffnet (`ScanFlowView(resuming:)`) oder die Karte wegnimmt.
/// Nichts wird gespeichert: Beendet iOS die App, sind laufende Auswertungen weg (Grenze des Kerns).
@MainActor
@Observable
final class PendingMeals {
    private(set) var scans: [PendingScan<MealAnalysis>] = []

    func add(_ scan: PendingScan<MealAnalysis>) {
        guard !scans.contains(where: { $0.id == scan.id }) else { return }
        scans.append(scan)
    }

    /// Karte wegnehmen; eine laufende Auswertung wird abgebrochen.
    func remove(_ id: UUID) {
        scans.first(where: { $0.id == id })?.cancel()
        scans.removeAll { $0.id == id }
    }

    /// Aufnahmen, die schon eingetragen sind (nur im Arbeitsspeicher): ihre Karte öffnet nie ein zweites Mal.
    private(set) var booked: Set<UUID> = []

    func isBooked(_ id: UUID) -> Bool { booked.contains(id) }

    /// Ergebnis-Seite einer Karte geschlossen. Eingetragen: Karte weg und gesperrt. Nicht eingetragen (nur angesehen
    /// oder abgebrochen): Karte bleibt, damit die schon gezählte Auswertung nicht verloren geht.
    func finishResume(_ id: UUID, saved: Bool) {
        guard saved else { return }
        booked.insert(id)
        remove(id)
    }
}

/// Was die Karte zu einer Hintergrund-Auswertung zeigt. Ohne SwiftUI-Ansicht, damit testbar.
enum PendingCard: Equatable {
    case running
    /// Fertig: Antippen öffnet die Ergebnis-Seite.
    case ready
    /// Kein Essen erkannt o. Ä.: Tipp zeigen, Karte wegnehmen lassen.
    case rejected(tip: String)
    /// Technisch gescheitert: „Noch einmal“ anbieten.
    case failed

    static func make(_ state: PendingScan<MealAnalysis>.State) -> PendingCard {
        switch state {
        case .running: return .running
        case .done(let analysis):
            // Kein Essen: wie die Ablehnung im normalen Ablauf (`RootView`, `rejection`).
            return analysis.isFood ? .ready : .rejected(tip: T("result.notFood.body"))
        case .rejected(let rejection): return .rejected(tip: rejection.tip)
        case .failed: return .failed
        }
    }

    var titleKey: String {
        switch self {
        case .running: return "ns.pending.running"
        case .ready: return "ns.pending.ready"
        case .rejected: return "ns.pending.rejected"
        case .failed: return "ns.pending.failed"
        }
    }
}
