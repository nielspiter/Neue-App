import SwiftUI

/// Eine Foto-Auswertung, die weiterläuft, während die App schon wieder ihre Startseite zeigt (z. B. „Heute" mit
/// einer Karte „Wird ausgewertet …"). Entsteht nur, wenn die App `ScanFlowView(handOff:)` angibt; die App hält das
/// Objekt (z. B. in einer Liste) und zeigt je nach `state` Platzhalter, Ergebnis oder Fehler mit „Noch einmal".
/// Ist sie fertig (`.done`), zeigt `ScanFlowView(config:resuming:onClose:result:)` die Ergebnis-Seite der App mit
/// vollem `ScanResult` (Neu auswerten, Rückfrage, neues Foto), ohne ein zweites Mal auszuwerten.
/// Gratis-Zählung, Zustimmung, Foto-Prüfung und Schwärzen laufen wie im normalen Ablauf vorher bzw. hier drin.
/// Nichts wird gespeichert: Beendet iOS die App, ist die laufende Auswertung weg (die App kann die Fotos selbst sichern).
@MainActor
@Observable
public final class PendingScan<Output: Decodable>: Identifiable {
    public enum State {
        case running
        case done(Output)
        case rejected(ScanRejection)
        case failed(AnalysisError)
    }

    /// Gleiche Kennung wie `ScanResult.captureID` und `ScanFailure.captureID` dieser Aufnahme.
    public let id: UUID
    public let images: [UIImage]
    /// Entfernungs-Messung des Hauptfotos (wie `ScanResult.depth`).
    public let depth: DepthReading?
    /// Was der Nutzer in der Kamera dazugeschrieben hat (wie `ScanResult.userDescription`); `nil` = nichts. Nur im Speicher.
    public let userDescription: String?
    /// Aufnahmezeit des Hauptfotos (wie `ScanResult.capturedAt`).
    public let capturedAt: Date?
    public let started: Date
    public private(set) var state: State = .running

    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let work: @MainActor () async -> State

    init(id: UUID, images: [UIImage], depth: DepthReading? = nil, userDescription: String? = nil, capturedAt: Date? = nil, started: Date = Date(),
         work: @escaping @MainActor () async -> State) {
        self.id = id
        self.images = images
        self.depth = depth
        self.userDescription = userDescription
        self.capturedAt = capturedAt
        self.started = started
        self.work = work
    }

    /// Eine früher fertige Auswertung, die die App selbst lokal gesichert hat (z. B. nach einem Neustart der App).
    /// Zustand `.done`, ohne Arbeit: nichts wird gezählt oder verschickt, `retry()` tut nichts.
    /// `capturedAt` fehlt in älteren Sicherungen der App: dann `nil` lassen.
    /// Öffnen wie gewohnt mit `ScanFlowView(config:resuming:onClose:result:)`.
    public static func restored(id: UUID, images: [UIImage], depth: DepthReading? = nil, capturedAt: Date? = nil, started: Date,
                                output: Output) -> PendingScan<Output> {
        let scan = PendingScan(id: id, images: images, depth: depth, capturedAt: capturedAt, started: started) { .done(output) }
        scan.state = .done(output)
        return scan
    }

    public var isRunning: Bool {
        if case .running = state { return true }
        return false
    }

    /// Nach einem Fehler dieselben Fotos noch einmal auswerten.
    public func retry() {
        guard case .failed = state else { return }
        start()
    }

    /// Auswertung abbrechen (z. B. wenn der Nutzer die Karte löscht). Der Zustand bleibt, wie er war.
    public func cancel() {
        task?.cancel()
        task = nil
    }

    func start() {
        task?.cancel()
        state = .running
        task = Task { @MainActor [weak self] in
            guard let self else { return }
            // Wechselt der Nutzer kurz die App, darf die Auswertung noch zu Ende laufen.
            let grace = BackgroundGrace(name: "pending-analysis")
            defer { grace.end() }
            let result = await work()
            guard !Task.isCancelled else { return }
            state = result
        }
    }

    /// Wartet, bis die Auswertung fertig ist (für Tests und Apps, die auf das Ende warten wollen).
    public func finished() async {
        await task?.value
    }
}
