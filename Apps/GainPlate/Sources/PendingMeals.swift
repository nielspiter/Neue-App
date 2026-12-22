import SwiftUI
import PhotoCore

/// Neue Oberfläche (P4): Foto-Auswertungen, die nach dem Foto im Hintergrund weiterlaufen, während „Heute“ schon
/// sichtbar ist (Branchenstandard). Der Kern liefert je Foto ein `PendingScan` (`ScanFlowView(handOff:)`); hier
/// liegen sie, bis der Nutzer das fertige Ergebnis öffnet (`ScanFlowView(resuming:)`) oder die Karte wegnimmt.
/// Fertige Ergebnisse mit Essen sichert `PendingStore` auf dem iPhone, damit eine schon gezählte Auswertung ein
/// Beenden der App übersteht (`restore`). Eine noch laufende Auswertung ist beim Beenden weg; sie hat nicht gezählt.
@MainActor
@Observable
final class PendingMeals {
    /// Eine Liste für die ganze App, damit „Alle Daten löschen“ auch offene Karten wegnimmt.
    static let shared = PendingMeals()

    private(set) var scans: [PendingScan<MealAnalysis>] = []
    /// Beim Start weggefallene, zu alte Karten (ruhiger Hinweis auf „Heute“, bis weggetippt).
    var expiredCount = 0
    /// GP-0371 (P12): Tag und Platz, für die das Foto gemacht wurde; ohne Eintrag gilt heute. Je Karte, damit ein Foto für
    /// gestern nie eine andere Karte verschiebt. Übersteht mit dem Ergebnis einen Neustart (`PendingStore`).
    private(set) var targets: [UUID: PendingStore.Target] = [:]
    @ObservationIgnored private let store: PendingStore
    @ObservationIgnored private var restored = false

    init(store: PendingStore = .standard) {
        self.store = store
    }

    func add(_ scan: PendingScan<MealAnalysis>, target: PendingStore.Target? = nil) {
        guard !scans.contains(where: { $0.id == scan.id }) else { return }
        targets[scan.id] = target
        scans.append(scan)
        keepWhenDone(scan)
    }

    func target(for id: UUID) -> PendingStore.Target? { targets[id] }

    /// Nach einem Fehler noch einmal; ein dann fertiges Ergebnis wird ebenfalls gesichert.
    func retry(_ id: UUID) {
        guard let scan = scans.first(where: { $0.id == id }) else { return }
        scan.retry()
        keepWhenDone(scan)
    }

    /// Karte wegnehmen; eine laufende Auswertung wird abgebrochen, die Sicherung gelöscht.
    func remove(_ id: UUID) {
        scans.first(where: { $0.id == id })?.cancel()
        scans.removeAll { $0.id == id }
        targets[id] = nil
        store.remove(id)
    }

    /// „Alle Daten löschen“: alle Karten und Sicherungen weg.
    func removeAll() {
        scans.forEach { $0.cancel() }
        scans = []
        targets = [:]
        expiredCount = 0
        store.removeAll()
    }

    /// Gesicherte fertige Ergebnisse nach einem Neustart wieder als Karten zeigen (einmal je App-Lauf).
    func restore(now: Date = .now) {
        guard !restored else { return }
        restored = true
        let loaded = store.load(now: now)
        expiredCount += loaded.expired
        for entry in loaded.kept where !scans.contains(where: { $0.id == entry.saved.id }) {
            let images: [UIImage] = entry.jpegs.compactMap { UIImage(data: $0) }
            guard !images.isEmpty else { store.remove(entry.saved.id); continue }
            targets[entry.saved.id] = entry.saved.target
            scans.append(PendingScan<MealAnalysis>.restored(id: entry.saved.id, images: images,
                                                             started: entry.saved.started, output: entry.saved.output))
        }
    }

    private func keepWhenDone(_ scan: PendingScan<MealAnalysis>) {
        let store = self.store
        Task { @MainActor [weak self] in
            await scan.finished()
            guard let self, self.scans.contains(where: { $0.id == scan.id }) else { return }
            guard case .done(let output) = scan.state, output.isFood else { return }
            let jpegs: [Data] = scan.images.compactMap { $0.jpegData(compressionQuality: 0.8) }
            store.save(id: scan.id, started: scan.started, output: output, jpegs: jpegs, target: self.targets[scan.id])
        }
    }

    /// Aufnahmen, die schon eingetragen sind (nur im Arbeitsspeicher): ihre Karte öffnet nie ein zweites Mal.
    private(set) var booked: Set<UUID> = []

    func isBooked(_ id: UUID) -> Bool { booked.contains(id) }

    /// Ergebnis-Seite einer Karte geschlossen. Eingetragen: Karte weg, Sicherung gelöscht, gesperrt. Nicht eingetragen
    /// (nur angesehen oder abgebrochen): Karte bleibt, damit die schon gezählte Auswertung nicht verloren geht.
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
