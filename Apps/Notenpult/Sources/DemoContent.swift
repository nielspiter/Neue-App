import Foundation

/// Beispielinhalt für den leeren Zustand und für Bildschirmfotos:
/// Muzio Clementi, Sonatine op. 36 Nr. 1, 1. Satz (C-Dur, 4/4, Allegro ♩ = 120, 38 Takte, gemeinfrei).
/// Abschnitte und Hinweise sind von Hand geschrieben (keine KI-Auswertung) und als „Beispiel“ gekennzeichnet.
enum DemoContent {
    static let insertedKey = "demo.exampleInserted"

    private struct Part {
        let from: Int, to: Int, label: String, difficulty: Int, start: Int, tip: String
    }

    static func clementi(now: Date, practiced: Bool, calendar: Calendar = .current) -> Piece {
        let parts = [
            Part(from: 1, to: 8, label: T("demo.s1"), difficulty: 2, start: 72, tip: T("demo.s1.tip")),
            Part(from: 9, to: 15, label: T("demo.s2"), difficulty: 4, start: 64, tip: T("demo.s2.tip")),
            Part(from: 16, to: 23, label: T("demo.s3"), difficulty: 3, start: 68, tip: T("demo.s3.tip")),
            Part(from: 24, to: 31, label: T("demo.s4"), difficulty: 2, start: 72, tip: T("demo.s4.tip")),
            Part(from: 32, to: 38, label: T("demo.s5"), difficulty: 3, start: 68, tip: T("demo.s5.tip"))
        ]
        // Übe-Stand für Bildschirmfotos: Thema sauber, Läufe wackelig bei 76, Mittelteil wackelig, Rest offen.
        let states: [SectionState] = practiced
            ? [
                SectionState(status: .clean, currentBpm: 120, againInRow: 0, cleanPasses: 12, lastPracticed: day(-2, now, calendar)),
                SectionState(status: .shaky, currentBpm: 76, againInRow: 1, cleanPasses: 3, lastPracticed: day(-1, now, calendar)),
                SectionState(status: .shaky, currentBpm: 88, againInRow: 0, cleanPasses: 5, lastPracticed: day(-1, now, calendar)),
                SectionState(currentBpm: 72),
                SectionState(currentBpm: 68)
            ]
            : parts.map { SectionState(currentBpm: $0.start) }
        let sections = zip(parts, states).map { part, state in
            PieceSection(fromBar: part.from, toBar: part.to, label: part.label, difficulty: part.difficulty,
                         startBpm: part.start, tip: part.tip, state: state)
        }
        return Piece(
            title: T("demo.title"), composer: "Muzio Clementi", instrument: T("demo.instrument"), key: T("demo.key"),
            timeSignature: "4/4", tempoMarking: "Allegro ♩ = 120", printedBpm: 120, totalBars: 38, level: "elementary",
            sections: sections,
            hardSpots: [
                HardSpot(bar: 11, kind: "fast_run", what: T("demo.h1.what"), howToPractice: T("demo.h1.how")),
                HardSpot(bar: 18, kind: "rhythm", what: T("demo.h2.what"), howToPractice: T("demo.h2.how")),
                HardSpot(bar: 36, kind: "chords", what: T("demo.h3.what"), howToPractice: T("demo.h3.how"))
            ],
            targetBpm: 120,
            performanceDate: practiced ? day(12, now, calendar) : nil,
            firstStep: T("demo.first"),
            createdAt: day(practiced ? -9 : 0, now, calendar),
            isExample: true
        )
    }

    /// Eine Woche Tagebuch zum Beispielstück, dazu eine Notiz vom Lehrer.
    static func sessions(for piece: Piece, now: Date, calendar: Calendar = .current) -> [PracticeSession] {
        let s = piece.sections
        guard s.count >= 3 else { return [] }
        let entries: [(Int, Int, Int, Int, String)] = [
            (-6, 20, 0, 100, ""),
            (-5, 15, 0, 112, ""),
            (-4, 25, 1, 68, T("demo.note1")),
            (-2, 30, 0, 120, ""),
            (-1, 20, 1, 76, ""),
            (-1, 10, 2, 88, T("demo.note2"))
        ]
        var result = entries.map { offset, minutes, index, bpm, note in
            PracticeSession(date: moment(offset, hour: 18, now, calendar), minutes: minutes, pieceID: piece.id,
                            pieceTitle: piece.displayTitle, sectionID: s[index].id, sectionLabel: s[index].title,
                            bpm: bpm, note: note)
        }
        result.append(PracticeSession(date: moment(-3, hour: 16, now, calendar), minutes: 0, pieceID: piece.id,
                                      pieceTitle: piece.displayTitle, sectionID: s[1].id, sectionLabel: s[1].title,
                                      bpm: 0, note: T("demo.teacher"), isTeacherNote: true))
        return result.sorted { $0.date > $1.date }
    }

    private static func day(_ offset: Int, _ now: Date, _ calendar: Calendar) -> Date {
        calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now)) ?? now
    }

    private static func moment(_ offset: Int, hour: Int, _ now: Date, _ calendar: Calendar) -> Date {
        calendar.date(byAdding: .hour, value: hour, to: day(offset, now, calendar)) ?? now
    }
}
