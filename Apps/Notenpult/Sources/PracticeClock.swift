import Foundation

/// Zählt die Zeit am Pult. Liegt die App im Hintergrund, ohne dass etwas klickt oder aufnimmt, steht die Uhr:
/// Eine vergessene App soll keine Stunden ins Tagebuch schreiben.
struct PracticeClock: Equatable {
    private var counted: TimeInterval = 0
    private var runningSince: Date?

    init(start: Date) { runningSince = start }

    mutating func pause(at time: Date) {
        guard let since = runningSince else { return }
        counted += max(0, time.timeIntervalSince(since))
        runningSince = nil
    }

    mutating func resume(at time: Date) {
        if runningSince == nil { runningSince = time }
    }

    /// Zurück aus dem Hintergrund. Ist der Ton dort verstummt (Anruf), zählt die Zeit nur bis dahin; `nil` = es klickt oder nimmt noch auf.
    mutating func comeBack(at time: Date, silentSince: Date?) {
        if let silentSince, let since = runningSince { pause(at: min(max(silentSince, since), time)) }
        resume(at: time)
    }

    /// Wann es ohne Pausen angefangen hätte; `nil` = die Uhr steht.
    var began: Date? { runningSince?.addingTimeInterval(-counted) }

    func seconds(at time: Date) -> TimeInterval {
        counted + (runningSince.map { max(0, time.timeIntervalSince($0)) } ?? 0)
    }

    func minutes(at time: Date) -> Int { Int((seconds(at: time) / 60).rounded()) }
}

/// Ein Durchgang dieser Einheit.
struct PracticePass: Identifiable, Equatable {
    let id = UUID()
    let clean: Bool
    let bpm: Int
    let sectionID: UUID
}

/// Was am Ende einer Einheit ins Tagebuch kommt.
enum PracticeLog {
    /// `nil`, wenn nichts passiert ist (nur kurz hineingesehen).
    /// `wholeBpm`: Tempo, wenn das ganze Stück durchgespielt wurde.
    static func session(piece: Piece, passes: [PracticePass], lastSection: UUID?, minutes: Int, note: String, date: Date, wholeBpm: Int? = nil) -> PracticeSession? {
        let note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !passes.isEmpty || minutes >= 1 || !note.isEmpty else { return nil }
        if passes.isEmpty, let wholeBpm {
            return PracticeSession(date: date, minutes: max(minutes, 1), pieceID: piece.id, pieceTitle: piece.displayTitle, sectionID: nil,
                                   sectionLabel: piece.allBarsText.replacingOccurrences(of: " ", with: "\u{00A0}"), bpm: wholeBpm, note: note)
        }
        // Der meistgeübte Abschnitt, nicht der zuletzt angetippte.
        var counts: [UUID: Int] = [:]
        for pass in passes { counts[pass.sectionID, default: 0] += 1 }
        let id = piece.sections.map(\.id).max { (counts[$0] ?? 0) < (counts[$1] ?? 0) }.flatMap { (counts[$0] ?? 0) > 0 ? $0 : nil } ?? lastSection
        let section = piece.section(id)
        return PracticeSession(date: date, minutes: max(minutes, 1), pieceID: piece.id, pieceTitle: piece.displayTitle, sectionID: section?.id,
                               sectionLabel: section?.title ?? "", bpm: section?.state.currentBpm ?? 0, note: note)
    }
}
