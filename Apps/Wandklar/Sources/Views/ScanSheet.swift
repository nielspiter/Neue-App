import SwiftUI
import PhotoCore

/// Was fotografiert wird: neue Stelle, Kontrollfoto oder ein gespeichertes Foto, dessen Auswertung nachgeholt wird.
struct ScanRequest: Identifiable {
    let id = UUID()
    /// Stelle, die gerade erneut fotografiert wird.
    var target: Spot?
    /// Foto aus der Mediathek oder aus dem Verlauf, mit dem die Prüfung sofort beginnt.
    var photo: UIImage?
    var date: PhotoDate?
    /// Raum, der beim ersten Start vor dem Foto gewählt wurde (geht als Angabe mit und ist beim Speichern vorgewählt).
    var room: Room?
    var rating: SpotCheck?
}

/// Eine Prüfung von der Kamera bis zum Befund.
struct ScanSheet: View {
    let request: ScanRequest
    /// Foto behalten, dessen Auswertung nicht geklappt hat; `nil`, sobald ein Ergebnis da ist.
    let onKeep: (KeptPhoto?) -> Void
    let onLetter: (Spot) -> Void
    let onOpen: (Spot) -> Void
    let onClose: () -> Void
    /// Kringel und Messung der laufenden Prüfung: überstehen eine Rückfrage, nicht aber ein neues Foto.
    @State private var draft = FindingDraft()
    /// Vor dem Auslösen gewählt: Nahaufnahme und Überblick dazu.
    @State private var morePhotos = false
    @Environment(\.scenePhase) private var scenePhase
    /// Befund, der gerade offen und noch nicht gespeichert ist.
    @State private var unsaved: (id: UUID, image: UIImage)?

    var body: some View {
        ScanFlowView<MoldAnalysis, AnyView>(
            config: AppRecipe.scanConfig(spot: request.target, room: request.room, note: draft.note,
                                         morePhotos: morePhotos, onMorePhotos: { morePhotos.toggle() }),
            presetImages: request.photo.map { [$0] } ?? [],
            // Nachkontrollen sind über `isFreeOfCharge` in der ScanFlowConfig frei (siehe Recipe.scanConfig).
            countsAsScan: { $0.isUsable },
            onFailure: { failure in
                // Ohne eingerichteten Dienst wird von selbst nichts aufgehoben; der Knopf „behalten“ steht trotzdem da.
                guard failure.reason != .analysis(.notConfigured) else { return }
                onKeep(kept(failure))
            },
            fallback: request.rating != nil ? nil : ScanFallback(title: request.target == nil ? T("keep.new") : T("keep.spot")) { failure in
                onKeep(kept(failure))
                onClose()
            },
            onClose: onClose
        ) { scan in
            AnyView(FindingResultView(
                images: scan.images, analysis: ScreenshotSupport.adapted(scan.output, isDemo: scan.isDemo, target: request.target),
                isDemo: scan.isDemo, target: request.target, presetRoom: request.room,
                photoDate: scan.isDemo ? PhotoDate(date: .now, source: .camera) : (scan.image === request.photo ? request.date : nil),
                rating: scan.image === request.photo ? request.rating : nil,
                draft: draft, captureID: scan.captureID, onRetake: scan.retake,
                question: scan.question, asksLeft: scan.reanalysesLeft, onAsk: scan.ask,
                onLetter: onLetter,
                onDone: { spot in
                    unsaved = nil
                    onKeep(nil)
                    scan.close()
                    if let spot { onOpen(spot) }
                }
            )
            .onAppear {
                onKeep(nil)
                let counts = scan.output.isUsable && !scan.isDemo && request.rating == nil
                if counts { unsaved = (id: scan.captureID, image: scan.image) } else { unsaved = nil }
            }
            .id("\(scan.captureID)\(scan.question ?? "")"))
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        // Beendet iOS die App im Hintergrund, wäre ein offener Befund samt Gratis-Prüfung weg. Beim nächsten Start fragt sie, wohin er soll.
        .onChange(of: scenePhase) { _, phase in
            guard phase == .background, let unsaved else { return }
            onKeep(kept(id: unsaved.id, image: unsaved.image))
        }
    }

    private func kept(_ failure: ScanFailure) -> KeptPhoto? {
        request.rating == nil ? kept(id: failure.captureID, image: failure.image) : nil
    }

    private func kept(id: UUID, image: UIImage) -> KeptPhoto {
        KeptPhoto(id: id, image: image, target: request.target, room: request.room, date: image === request.photo ? request.date : nil,
                  analysis: draft.analysis(for: id), outline: draft.outline(for: id))
    }
}

/// Das eine Folgefoto, um das die Auswertung gebeten hat: kostet nichts, führt nie auf die Bezahlseite. Der bisherige Befund bleibt
/// darunter offen, bis der neue da ist, und zählt für die Schutzregeln weiter.
struct FollowUpSheet: View {
    let first: MoldAnalysis
    let target: Spot?
    let room: Room?
    /// Das erste Foto lag schon ohne Auswertung im Verlauf: Mit dem Folgefoto bekommt es seinen Befund.
    var completing: SpotStore.Rated?
    let onLetter: (Spot) -> Void
    /// Folgefoto, dessen Auswertung gescheitert ist; `nil`, sobald ein Ergebnis da ist.
    let onKeep: (UIImage?) -> Void
    /// Ein brauchbares Ergebnis ist da: Damit ist das freie Folgefoto verbraucht.
    let onResult: () -> Void
    let onSaved: (Spot) -> Void
    let onClose: () -> Void
    @State private var draft = FindingDraft()
    /// Vor dem Auslösen gewählt: Nahaufnahme und Überblick dazu.
    @State private var morePhotos = false

    var body: some View {
        ScanFlowView<MoldAnalysis, AnyView>(
            config: AppRecipe.scanConfig(spot: target, room: room, isFollowUp: true, note: draft.note,
                                         morePhotos: morePhotos, onMorePhotos: { morePhotos.toggle() }),
            countsAsScan: { $0.isUsable },
            onFailure: { failure in
                guard failure.reason != .analysis(.notConfigured) else { return }
                onKeep(failure.image)
            },
            fallback: ScanFallback(title: T("keep.spot")) { failure in
                onKeep(failure.image)
                onClose()
            },
            onClose: onClose
        ) { scan in
            AnyView(FindingResultView(
                images: scan.images, analysis: Self.linked(scan.output, to: first), isDemo: scan.isDemo, target: target, presetRoom: room,
                completing: completing, isFollowUp: true, draft: draft, captureID: scan.captureID, onRetake: scan.retake,
                question: scan.question, asksLeft: scan.reanalysesLeft, onAsk: scan.ask, onLetter: onLetter,
                onDone: { spot in if let spot { onSaved(spot) } else { onClose() } }
            )
            .onAppear {
                onKeep(nil)
                if scan.output.isUsable { onResult() }
            }
            .id("\(scan.captureID)\(scan.question ?? "")"))
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    static func linked(_ now: MoldAnalysis, to first: MoldAnalysis) -> MoldAnalysis {
        var now = now
        var old = first
        old.earlierInScanRaw = nil
        now.earlierInScanRaw = first.earlierInScan + [old]
        return now
    }
}
